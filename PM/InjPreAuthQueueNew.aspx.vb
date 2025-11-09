'=====================================================================================
'' Purpose : Injury Pre Auth Queue

''   Who                When            What  
'' ----------      --------------   ------------
'' Poorna K         10-Nov-2017       Initial
'' Poorna K         15-Jun-2018       Added ucPreAuthReturn function.
'=========================================================================================================================================================
Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports System.Web.Services
Imports Telerik.Web.UI.GridExcelBuilder
Imports System.Collections.Generic

Partial Class PM_InjPreAuthQueueNew
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPreAuthQueue.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetUsers(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("username") <> "" Then
            query = " SELECT " & _
                        " ou.username username " & _
                        " , ou.org_usr_id " & _
                    " FROM " & _
                        " organization_users ou " & _
                    " WHERE " & _
                        " ou.username IN ( 'ECS', '" & context("username").ToString() & "' ) " & _
                        " OR EXISTS ( " & _
                                    " SELECT " & _
                                        " 1 " & _
                                    " FROM " & _
                                        " group_amd_billing_info gabi " & _
                                    " WHERE " & _
                                        " ou.org_usr_id = gabi.acc_mgr_org_usr_id  " & _
                                " ) " & _
                        " OR EXISTS ( " & _
                                    " SELECT " & _
                                        " 1 " & _
                                    " FROM " & _
                                        " amd_routing_rules  arr " & _
                                    " WHERE " & _
                                        " arr.org_usr_id = ou.org_usr_id " & _
                                        " AND arr.ads_pre_auth_flag = 'Y'  " & _
                                " ) " & _
                    " ORDER BY " & _
                        " ou.username "
        End If

        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daUsers As New OracleDataAdapter(cmd)
        Dim dtUsers As New DataTable()

        Try
            con.Open()
            daUsers.Fill(dtUsers)
            For Each dtRow As DataRow In dtUsers.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("username").ToString()
                itemData.Value = dtRow("org_usr_id").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrMsg") = ex.Message.ToString.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtUsers.Dispose()
            daUsers.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPreAuthQueue(ByVal userID As String, ByVal cbShowFollowUpFlag As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of InjPreAuth)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query, filterExpressionVal, l_sortExpression As String
        Dim InjPreAuthList As New System.Collections.Generic.List(Of InjPreAuth)
        Dim daInjPreAuth As New OracleDataAdapter
        Dim dsInjPreAuth As New DataSet
        Dim l_InjPreAuth As New InjPreAuth
        Dim fromRecNo, toRecNo As Integer
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_InjPreAuth = New InjPreAuth
            l_InjPreAuth.ErrMsg = "Session Expired"
            InjPreAuthList.Add(l_InjPreAuth)
            Return InjPreAuthList
        End If

        l_sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "preAuthFollowDate,injurydate,injuryid", sortExpression) & ",org_usr_id"

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpList
            expression.FieldValue = expression.FieldValue.Trim
            If expression.FieldName = "injurydate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If

            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, "car_address_1", "UPPER(car_address_1)")
                l_filterExpression = Replace(l_filterExpression, "car_address_2", "UPPER(car_address_2)")
                l_filterExpression = Replace(l_filterExpression, "car_city", "UPPER(car_city)")
            End If
        Next

        query = " SELECT * FROM ( " & _
                        " SELECT " & _
                                        " q.* " & _
                                        " , Count(*) OVER() RowCount" & _
                                            " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                        " FROM ( " & _
                            " WITH stu_prim_ins AS ( " & _
                                    " SELECT " & _
                                        " sii.insurance_carrier " & _
                                        " , sii.ins_car_id " & _
                                        " , sii.pm_ins_car_id " & _
                                        " , sii.stu_ins_info_id " & _
                                        " , sii.policy_number " & _
                                        " , sii.effective_date " & _
                                        " , ii.inj_inc_id " & _
                                        " , sii.pre_auth_req_flag " & _
                                    " FROM " & _
                                        " injury_incidents		ii " & _
                                        " JOIN student_insurance_info	sii	ON ( ii.stu_id = sii.stu_id AND sii.counseling_carrier_flag = 'N' AND sii.insurance_category = 'PRIMARY' ) " & _
                                    " WHERE " & _
                                        " ii.injury_date BETWEEN NVL(sii.effective_date, ii.injury_date) AND NVL(sii.expiration_date, ii.injury_date) " & _
                                        " AND sii.delete_flag = 'N' " & _
                                    " ) " & _
                                " SELECT " & _
                                    " ii.injury_date 				                    injurydate " & _
                                    " , ou.org_usr_id " & _
                                    " , ou.username				                        Owner " & _
                                    " , pty.name || ', ' || pty.first_name		        studentname " & _
                                    " , g.name					schoolname  " & _
                                    " , NVL(pic.vivature_payer_desc, ic.carrier_name)	PriCarrierName " & _
                                    " , NVL(pic.address_1, ic.address_1)		        car_address_1 " & _
                                    " , NVL(pic.address_2, ic.address_2)		        car_address_2 " & _
                                    " , NVL(pic.city, ic.city)		        	        car_city " & _
                                    " , NVL(pic.addr_state, ic.state)		            car_state " & _
                                    " , NVL(pic.zip, ic.zip)		            	    car_zip " & _
                                    " , ii.pre_auth_req_flag			                inj_pre_auth_req_flag " & _
                                    " , ii.pre_auth_org_usr_id " & _
                                    " , ii.inj_inc_id 			           	            injuryid " & _
                                    " , spi.stu_ins_info_id			                    priinsid " & _
                                    " , spi.ins_car_id			           	            pri_ins_car_id " & _
                                    " , spi.pm_ins_car_id 			                    pri_pm_ins_car_id " & _
                                    " , gabi.bill_through_amd_flag " & _
                                    " , ii.pre_auth_req_flag                   		    PreAuthFlag " & _
                                    " , CASE 				 " & _
                                        " WHEN ii.pre_auth_followup_date IS NOT NULL THEN  " & _
                                            " NVL( " & _
                                                " (SELECT REPLACE(apacr.comments,CHR(10), '<br>') FROM ads_pre_auth_call_response apacr JOIN response_types rt ON (rt.res_typ_id = apacr.res_typ_id) WHERE apacr.inj_inc_id = ii.inj_inc_id AND rt.res_typ_code = 'REMINDER' AND rownum < 2) " & _
                                                " , 'FOLLOW UP ON ' || TO_CHAR(ii.pre_auth_followup_date, 'MM-DD-YYYY') " & _
                                            " ) " & _
                                        " WHEN spi.stu_ins_info_id IS NULL THEN  " & _
                                            " 'NO ACTIVE PRIMARY INSURANCE' " & _
                                        " WHEN TRIM(spi.policy_number) IS NULL THEN " & _
                                            " 'POLICY NUMBER MISSING' " & _
                                        " WHEN spi.effective_date IS NULL THEN " & _
                                            " 'INSURANCE EFF DATE MISSING' " & _
                                        " WHEN spi.stu_ins_info_id IS NOT NULL AND spi.pm_ins_car_id IS NULL THEN " & _
                                            " 'NO INS MAPPING' " & _
                                        " ELSE " & _
                                            " NULL  " & _
                                    " END record_status " & _
                                    " , ii.pre_auth_followup_date preAuthFollowDate " & _
                                    " , g.grp_id " & _
                                    " , s.stu_id " & _
                                " FROM " & _
                                    " organization_users		ou " & _
                                    " JOIN injury_incidents	ii	ON ( ou.org_usr_id = ii.pre_auth_org_usr_id AND ii.incident_type = 'INJURY' ) " & _
                                    " JOIN students		s	ON ( ii.stu_id = s.stu_id ) " & _
                                    " JOIN parties		pty	ON ( s.pty_id = pty.pty_id ) " & _
                                    " JOIN groups		g	ON ( s.grp_id = g.grp_id ) " & _
                                    " JOIN group_amd_billing_info  gabi	ON ( g.grp_id = gabi.grp_id  )	 " & _
                                    " LEFT JOIN stu_prim_ins	spi	ON ( ii.inj_inc_id = spi.inj_inc_id ) " & _
                                    " LEFT JOIN insurance_carriers ic	ON ( ic.ins_car_id = spi.ins_car_id  ) " & _
                                    " LEFT JOIN pm_insurance_carriers pic 	ON ( pic.pm_ins_car_id = spi.pm_ins_car_id AND gabi.bill_through_amd_flag = 'N' ) " & _
                                " WHERE " & _
                                    " ( ou.org_usr_id = " & userID & " OR " & userID & " = 0 ) " & _
                                    " AND  " & _
                                    " ( " & _
                                        " ( '" & cbShowFollowUpFlag & "' = 'N' AND NVL(ii.pre_auth_followup_date, TRUNC(SYSDATE)) <= TRUNC(SYSDATE)) " & _
                                        " OR '" &
                                        cbShowFollowUpFlag & "' = 'Y' " & _
                                    " ) " & _
                                    " AND ii.pre_auth_req_flag = 'Y' " & _
                                    " AND ii.ads_pre_auth_id IS NULL " & _
                                    " AND s.ads_bill_pay_option = 'INSURANCE'  " & _
                                    " AND NVL(spi.pre_auth_req_flag, 'Y') = 'Y' " & _
                                    " AND gabi.pre_auth_start_date <= ii.injury_date " & _
                    " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            daInjPreAuth.SelectCommand = cmd
            daInjPreAuth.Fill(dsInjPreAuth)
            For Each drRecBatch As DataRow In dsInjPreAuth.Tables(0).Rows
                l_InjPreAuth = New InjPreAuth
                l_InjPreAuth.Owner = drRecBatch("Owner").ToString
                l_InjPreAuth.org_usr_id = drRecBatch("org_usr_id").ToString
                l_InjPreAuth.PreAuthFlag = drRecBatch("PreAuthFlag").ToString
                l_InjPreAuth.injurydate = Format(drRecBatch("injurydate"), "MM-dd-yyyy").ToString
                l_InjPreAuth.injuryid = drRecBatch("injuryid").ToString
                l_InjPreAuth.studentname = drRecBatch("studentname").ToString
                l_InjPreAuth.schoolname = drRecBatch("schoolname").ToString
                l_InjPreAuth.PriCarrierName = drRecBatch("PriCarrierName").ToString
                l_InjPreAuth.record_status = drRecBatch("record_status").ToString
                l_InjPreAuth.car_address_1 = drRecBatch("car_address_1").ToString
                l_InjPreAuth.car_address_2 = drRecBatch("car_address_2").ToString
                l_InjPreAuth.car_city = drRecBatch("car_city").ToString
                l_InjPreAuth.car_state = drRecBatch("car_state").ToString
                l_InjPreAuth.car_zip = drRecBatch("car_zip").ToString
                l_InjPreAuth.stu_id = drRecBatch("stu_id").ToString
                l_InjPreAuth.grp_id = drRecBatch("grp_id").ToString
                l_InjPreAuth.priinsid = drRecBatch("priinsid").ToString
                l_InjPreAuth.preAuthFollowDate = drRecBatch("preAuthFollowDate").ToString
                l_InjPreAuth.RowCount = drRecBatch("RowCount").ToString
                l_InjPreAuth.ErrMsg = "SUCCESS"
                InjPreAuthList.Add(l_InjPreAuth)
            Next
        Catch ex As Exception
            l_InjPreAuth = New InjPreAuth
            l_InjPreAuth.ErrMsg = ex.Message.ToString.Replace("""", "'")
            InjPreAuthList.Add(l_InjPreAuth)
        Finally
            daInjPreAuth.Dispose()
            dsInjPreAuth.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return InjPreAuthList
    End Function

    Public Class InjPreAuth
        Private _Owner As String
        Private _org_usr_id As String
        Private _PreAuthFlag As String
        Private _injurydate As String
        Private _injuryid As String
        Private _studentname As String
        Private _schoolname As String
        Private _PriCarrierName As String
        Private _record_status As String
        Private _car_address_1 As String
        Private _car_address_2 As String
        Private _car_city As String
        Private _car_state As String
        Private _car_zip As String
        Private _stu_id As String
        Private _grp_id As String
        Private _priinsid As String
        Private _preAuthFollowDate As String
        Private _RowCount As Int32
        Private _ErrMsg As String

        Public Property Owner As String
            Get
                Return Me._Owner
            End Get
            Set(ByVal value As String)
                If Me._Owner <> value Then
                    Me._Owner = value
                End If
            End Set
        End Property

        Public Property org_usr_id As String
            Get
                Return Me._org_usr_id
            End Get
            Set(ByVal value As String)
                If Me._org_usr_id <> value Then
                    Me._org_usr_id = value
                End If
            End Set
        End Property

        Public Property PreAuthFlag As String
            Get
                Return Me._PreAuthFlag
            End Get
            Set(ByVal value As String)
                If Me._PreAuthFlag <> value Then
                    Me._PreAuthFlag = value
                End If
            End Set
        End Property

        Public Property injurydate As String
            Get
                Return Me._injurydate
            End Get
            Set(ByVal value As String)
                If Me._injurydate <> value Then
                    Me._injurydate = value
                End If
            End Set
        End Property

        Public Property injuryid As String
            Get
                Return Me._injuryid
            End Get
            Set(ByVal value As String)
                If Me._injuryid <> value Then
                    Me._injuryid = value
                End If
            End Set
        End Property

        Public Property studentname As String
            Get
                Return Me._studentname
            End Get
            Set(ByVal value As String)
                If Me._studentname <> value Then
                    Me._studentname = value
                End If
            End Set
        End Property

        Public Property schoolname As String
            Get
                Return Me._schoolname
            End Get
            Set(ByVal value As String)
                If Me._schoolname <> value Then
                    Me._schoolname = value
                End If
            End Set
        End Property

        Public Property PriCarrierName As String
            Get
                Return Me._PriCarrierName
            End Get
            Set(ByVal value As String)
                If Me._PriCarrierName <> value Then
                    Me._PriCarrierName = value
                End If
            End Set
        End Property

        Public Property record_status As String
            Get
                Return Me._record_status
            End Get
            Set(ByVal value As String)
                If Me._record_status <> value Then
                    Me._record_status = value
                End If
            End Set
        End Property

        Public Property car_address_1 As String
            Get
                Return Me._car_address_1
            End Get
            Set(ByVal value As String)
                If Me._car_address_1 <> value Then
                    Me._car_address_1 = value
                End If
            End Set
        End Property

        Public Property car_address_2 As String
            Get
                Return Me._car_address_2
            End Get
            Set(ByVal value As String)
                If Me._car_address_2 <> value Then
                    Me._car_address_2 = value
                End If
            End Set
        End Property

        Public Property car_city As String
            Get
                Return Me._car_city
            End Get
            Set(ByVal value As String)
                If Me._car_city <> value Then
                    Me._car_city = value
                End If
            End Set
        End Property

        Public Property car_state As String
            Get
                Return Me._car_state
            End Get
            Set(ByVal value As String)
                If Me._car_state <> value Then
                    Me._car_state = value
                End If
            End Set
        End Property

        Public Property car_zip As String
            Get
                Return Me._car_zip
            End Get
            Set(ByVal value As String)
                If Me._car_zip <> value Then
                    Me._car_zip = value
                End If
            End Set
        End Property

        Public Property stu_id As String
            Get
                Return Me._stu_id
            End Get
            Set(ByVal value As String)
                If Me._stu_id <> value Then
                    Me._stu_id = value
                End If
            End Set
        End Property

        Public Property grp_id As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property priinsid As String
            Get
                Return Me._priinsid
            End Get
            Set(ByVal value As String)
                If Me._priinsid <> value Then
                    Me._priinsid = value
                End If
            End Set
        End Property

        Public Property preAuthFollowDate As String
            Get
                Return Me._preAuthFollowDate
            End Get
            Set(ByVal value As String)
                If Me._preAuthFollowDate <> value Then
                    Me._preAuthFollowDate = value
                End If
            End Set
        End Property

        Public Property RowCount() As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetOwner(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("inj_inc_id") <> "" Then
            query = " SELECT DISTINCT " & _
                        " ou.org_usr_id, " & _
                        " ou.username " & _
                    " FROM " & _
                        " organization_users ou " & _
                        " LEFT JOIN amd_routing_rules arr ON (arr.org_usr_id = ou.org_usr_id) " & _
                    " WHERE  " & _
                        " arr.ads_pre_auth_flag = 'Y'  " & _
                        " OR ou.username = 'ECS' " & _
                        " OR EXISTS ( " & _
                            " SELECT " & _
                                " 1  " & _
                            " FROM  " & _
                                " injury_incidents ii " & _
                                " JOIN students stu ON ( stu.stu_id = ii.stu_id ) " & _
                                " JOIN group_amd_billing_info gabi ON ( gabi.grp_id = stu.grp_id ) " & _
                            " WHERE  " & _
                                " ii.inj_inc_id = " & context("inj_inc_id").ToString() & _
                                " AND ou.org_usr_id = gabi.acc_mgr_org_usr_id  " & _
                        " ) " & _
                    " ORDER BY " & _
                        " ou.username "
        End If

        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daOwner As New OracleDataAdapter(cmd)
        Dim dtOwner As New DataTable()

        Try
            con.Open()
            daOwner.Fill(dtOwner)
            For Each dtRow As DataRow In dtOwner.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("username").ToString()
                itemData.Value = dtRow("org_usr_id").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtOwner.Dispose()
            daOwner.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function savePreAuth(ByVal P_PRE_AUTH_XML As String) As String
        Dim ErrMsg As OracleParameter
        Dim con As New OracleConnection
        Dim l_SqlConnStr As New ConnString
        Dim Cmd As New OracleCommand
        Dim Result As String = "SUCCESS|"
        Dim Query As String = ""
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            Result = "Session Expired"
            Return Result
        End If

        Try
            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction
            Cmd = con.CreateCommand()
            Cmd.Transaction = trans
            Cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            Cmd.CommandType = CommandType.Text
            Cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            Cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(Cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(P_PRE_AUTH_XML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            Cmd.Dispose()

            Cmd = New OracleCommand("ads_pre_auth_pkg.mng_injury_pre_auth", con)
            Cmd.CommandType = Data.CommandType.StoredProcedure
            Cmd.Parameters.Add("P_PREAUTH_XML", OracleType.Clob).Value = templob
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)
            Cmd.ExecuteNonQuery()

            If ErrMsg.Value <> "SUCCESS" Then
                Result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            Cmd.Dispose()
            con.Close()
        End Try
        Return Result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}' OR g.amd_office_key LIKE '{0}' ) ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT DISTINCT " & _
                             " g.grp_num || ' (' || g.name || ') '  grpName " & _
                             " , g.grp_id " & _
                             " , g.grp_num " & _
                             " , g.name " & _
                             " , g.amd_office_key " & _
                             " , g.aca_report_basis" & _
                    " FROM " & _
                             " injury_incidents		        ii " & _
                             " JOIN students			    s	    ON	( ii.stu_id = s.stu_id ) " & _
                             " JOIN groups			        g	    ON	( s.grp_id = g.grp_id ) " & _
                             " JOIN group_amd_billing_info	gabi	ON 	( g.grp_id = gabi.grp_id )	 " & _
                    "WHERE " & _
                             " ( ii.pre_auth_org_usr_id = " & HttpContext.Current.Session("org_usr_id") & " OR " & HttpContext.Current.Session("org_usr_id") & " = 0 ) " & _
                             " AND ii.incident_type = 'INJURY' " & _
                             " AND NVL(ii.pre_auth_followup_date, TRUNC(SYSDATE)) <= TRUNC(SYSDATE) " & _
                             " AND ii.pre_auth_req_flag = 'Y' " & _
                             " AND ii.ads_pre_auth_id IS NULL " & _
                             " AND " & EnterKeyCond & _
                             " AND g.school_flag='Y'" & _
                             " AND gabi.pre_auth_start_date <= ii.injury_date " & _
                  " ORDER BY " & _
                             " g.grp_num "


            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ExpReminder(ByVal rcbGroup As String, ByVal OrgUsrID As String, ByVal reminderDate As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS|"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If

        Try
            con.Open()
            cmd = New OracleCommand("ads_pre_auth_pkg.create_pre_auth_rem", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = rcbGroup
            cmd.Parameters.Add("P_MGR_ORG_USR_ID", OracleType.Number, 10).Value = OrgUsrID
            cmd.Parameters.Add("P_FOLLOWUP_DATE", OracleType.DateTime).Value = reminderDate
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub btnExport_Click(sender As Object, e As System.EventArgs) Handles btnExport.Click
        getWOReminder()
    End Sub

    Private Sub getWOReminder()
        Dim dtExcel As New Data.DataTable
        Dim tw As New System.IO.StringWriter()
        Dim hw As New System.Web.UI.HtmlTextWriter(tw)
        Dim style As String = "<style>.text {mso-number-format:\@; } </style>"

        Try
            con.Open()

            Dim l_InjuryQuery As String = "   SELECT " & _
                                                 " 	    ou.username                             ""Owner"" " & _
                                                 "      , TO_CHAR(ii.injury_date,'MM-dd-yyyy')  ""Injury Date""    " & _
                                                 "      , ii.inj_inc_id                         ""Injury ID""    " & _
                                                 "      , pty.name || ', ' || pty.first_name    ""Student Name"" " & _
                                                 "      , grp.name                              ""School Name"" " & _
                                                 " 	    , sii.insurance_carrier                 ""Carrier Name""    " & _
                                                 " 	    , CASE                                            " & _
                                                 "              WHEN sii.stu_ins_info_id IS NULL THEN  " & _
                                                 "                           'NO ACTIVE PRIMARY INSURANCE' " & _
                                                 "      	WHEN TRIM(sii.policy_number) IS NULL THEN " & _
                                                 "              	      'POLICY NUMBER MISSING' " & _
                                                 "  		WHEN TRIM(sii.effective_date) IS NULL THEN " & _
                                                 "              	      'INS EFF DATE IS MISSING' " & _
                                                 "              END                             ""Record Status"" " & _
                                                 " FROM " & _
                                                 "           injury_incidents                                                                   ii  " & _
                                                 "        	 JOIN organization_users ou ON ( ou.org_usr_id = ii.pre_auth_org_usr_id )          " & _
                                                 "           JOIN students                                                  stu ON         ( stu.stu_id = ii.stu_id )  " & _
                                                 "           JOIN parties       pty ON ( pty.pty_id = stu.pty_id ) " & _
                                                 "           JOIN groups grp ON ( grp.grp_id = stu.grp_id )  " & _
                                                 "           LEFT JOIN student_insurance_info    sii          ON         ( sii.stu_id = stu.stu_id AND ii.injury_date BETWEEN NVL(sii.effective_date, ii.injury_date) AND NVL(sii.expiration_date, ii.injury_date)" & _
                                                "                   AND sii.counseling_carrier_flag = 'N' " & _
                                                "                   AND sii.insurance_category = 'PRIMARY' " & _
                                                "                   AND sii.delete_flag = 'N' )" & _
                                                    "     WHERE " & _
                                                      "           ii.pre_auth_org_usr_id = " & Session("org_usr_id") & " " & _
                                                        "         AND stu.grp_id = " & rcbGroup.SelectedValue & " " & _
                                                          "       AND ii.pre_auth_req_flag = 'Y' " & _
                                                            "     AND ii.ads_pre_auth_id IS NULL " & _
                                                              "   AND  " & _
                                                                " ( " & _
                                                                "       sii.stu_ins_info_id IS NULL " & _
                                                                "       OR TRIM(sii.policy_number) IS NULL " & _
                                                                "       OR TRIM(sii.effective_date) IS NULL " & _
                                                                " ) " & _
                                                                " AND ii.pre_auth_followup_date = '" & Format(rdpReminderDate.SelectedDate, "dd-MMM-yy") & "' "



            cmd = New OracleCommand(l_InjuryQuery, con)
            dtExcel.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
            cmd.ExecuteNonQuery()

            Dim dgExcelGrid As New DataGrid()

            dgExcelGrid.DataSource = dtExcel
            '   Get the HTML for the control.
            dgExcelGrid.HeaderStyle.Font.Bold = True
            dgExcelGrid.BackColor = Drawing.Color.White
            dgExcelGrid.Font.Size = 10
            dgExcelGrid.Caption = "<div align='center' style='font-size: 12pt'><b> </b></div><div align='center' style='font-size: 10pt'><b>" + rcbGroup.Text + "</b></div>" + "<div align='center' style='font-size: 10pt'><b>" + rtbGroupName.Text + "</b></div>" + "<div align='center' style='font-size: 9pt'><b> Reminder Date : </b>" + rdpReminderDate.SelectedDate
            dgExcelGrid.HeaderStyle.HorizontalAlign = HorizontalAlign.Center
            dgExcelGrid.DataBind()
            dgExcelGrid.RenderControl(hw)

            '   Write the HTML back to the browser.
            Response.AddHeader("content-disposition", "attachment; filename=Injury_PreAuth_with_Reminder.xls")
            Response.ContentType = "application/excel"
            Me.EnableViewState = False
            Response.Write(style.ToString)
            Response.Write(tw.ToString())
            Response.End()

        Catch ex As Exception
            lblError.Text = ex.Message.ToString()
        Finally
            If CBool(con.State) Then
                dtExcel.Clear()
                cmd.Dispose()
                con.Close()
            End If
        End Try
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function UpdDistributeForwto(ByVal inj_inc_id As String, ByVal Acc_mgr_Distribute_flag As String, ByVal Org_usr_id As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS|"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If

        Try
            con.Open()
            cmd = New OracleCommand("ads_pre_auth_pkg.mng_dist_fwd_usr_inj", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_DIST_USER_INJ_TO_OTH_FLAG", OracleType.VarChar, 10).Value = Acc_mgr_Distribute_flag
            cmd.Parameters.Add("P_DIST_ORG_USR_ID", OracleType.Number, 10).Value = IIf(Org_usr_id <> "", Org_usr_id, DBNull.Value)
            cmd.Parameters.Add("P_INJ_INC_ID", OracleType.Number, 10).Value = IIf(inj_inc_id <> "", inj_inc_id, DBNull.Value)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR" + "|" + "Problem in distributing Pre-Auth records. Please contact Administrator."
            End If

        Catch ex As Exception
            result = "ERROR" + "|" + "Problem in distributing Pre-Auth records. Please contact Administrator."
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Public Sub CloseAction(ByVal result As String)
        If result = "CLOSE" Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "script", String.Format("<script type = 'text/javascript'> $find('{0}').close(); </script>", rwInsurance.ClientID), False)
        End If
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
