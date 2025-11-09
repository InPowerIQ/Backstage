'================================================================================================================================
' Purpose : Creating Transactions for group 
' ---------------------------------------------------------
' Who                           When           What
''--------                    --------        -------
''Revathi.G                   04-Nov-15        Intial

''Vijaya Vaishnavi.J.M        10-Oct-16        Revisit

''Vijaya Vaishnavi.J.M        07-Dec-16        Changed PayrollDate should automatically get populated.

''Vijaya Vaishnavi.J.M        23-Jan-17        Changed EntityDataSource into ServerSide function for GroupPayrollHdr
''                                             and changed EntityDataSource into SqlDataSource for HdrHistory,TxnHistory.
'' 
''Vijaya Vaishnavi.J.M        26-Oct-17        Client Side conversion
'-------------------------------------------------------------------------------------------------------------------------------------
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.Data.OracleClient
Imports System.IO
Imports System.Collections.Generic

Partial Class ASO_GroupPayrollTxn
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbFindGroups.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbHistory.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        ''wsBackstage is called for Attachment 
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroups(ByVal sortExpressions As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of GrpList)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daGrps As New OracleDataAdapter
        Dim dsGrps As New DataSet()
        Dim GrpList As New System.Collections.Generic.List(Of GrpList)
        Dim Grps As New GrpList
        Dim query As String = String.Empty
        Dim l_connstr As New ConnString

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "grp_num", sortExpressions)

        If HttpContext.Current.Session("username") Is Nothing Then
            Grps = New GrpList
            Grps.ErrMsg = "Session Expired"
            GrpList.Add(Grps)
            Return GrpList
        End If

        con.Open()

        If filterExpression <> "" Then

            Try
                query = " SELECT " & _
                                    "  gash.grp_aso_hdr_id                       grp_aso_hdr_id " & _
                                    " , gash.grp_id                              grp_id " & _
                                    " , grp.name                                 name  " & _
                                    " , grp.grp_num                              grp_num  " & _
                                    " , gash.payroll_date                        payroll_date" & _
                                    " , gash.status                              status " & _
                                    " , gash.edas_fee_method                     edas_fee_method " & _
                                    " , gash.headcount_percentage                headcount_percentage " & _
                                    " , gash.edas_draft_date                     edas_draft_date " & _
                                    " , gash.pay_prov_draft_date                 pay_prov_draft_date " & _
                                    " , gash.description                         description " & _
                         " FROM " & _
                                    " group_aso_service_hdrs gash " & _
                                    " JOIN groups grp ON ( grp.grp_id = gash.grp_id) " & _
                         " WHERE 1=1 " &
                                    filterExpression.ToUpper() & _
                                    sortExpressions

                cmd = New OracleCommand(query, con)
                daGrps.SelectCommand = cmd
                daGrps.Fill(dsGrps)

                For Each drGrps As DataRow In dsGrps.Tables(0).Rows
                    Grps = New GrpList
                    Grps.grp_aso_hdr_id = drGrps("grp_aso_hdr_id").ToString
                    Grps.grp_id = drGrps("grp_id").ToString
                    Grps.name = drGrps("name").ToString
                    Grps.grp_num = drGrps("grp_num").ToString

                    If drGrps("payroll_date").ToString <> "" Then
                        Grps.payroll_date = Format(drGrps("payroll_date"), "dd-MMM-yy").ToUpper
                    End If

                    Grps.status = drGrps("status").ToString
                    Grps.edas_fee_method = drGrps("edas_fee_method").ToString
                    Grps.headcount_percentage = drGrps("headcount_percentage").ToString
                    Grps.edas_draft_date = drGrps("edas_draft_date").ToString
                    Grps.pay_prov_draft_date = drGrps("pay_prov_draft_date").ToString
                    Grps.description = drGrps("description").ToString
                    Grps.errMsg = "SUCCESS"
                    GrpList.Add(Grps)
                Next
            Catch ex As Exception
                Grps = New GrpList
                Grps.ErrMsg = ex.Message.ToString.Replace("""", "'")
                GrpList.Add(Grps)
            Finally
                dsGrps.Dispose()
                daGrps.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return GrpList
    End Function

    Public Class GrpList
        Private _grp_aso_hdr_id As String
        Private _name As String
        Private _grp_num As String
        Private _grp_id As String
        Private _payroll_date As String
        Private _status As String
        Private _edas_fee_method As String
        Private _headcount_percentage As String
        Private _edas_draft_date As String
        Private _pay_prov_draft_date As String
        Private _description As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property grp_aso_hdr_id As String
            Get
                Return Me._grp_aso_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._grp_aso_hdr_id <> value Then
                    Me._grp_aso_hdr_id = value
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

        Public Property name As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property grp_num As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property payroll_date As String
            Get
                Return Me._payroll_date
            End Get
            Set(ByVal value As String)
                If Me._payroll_date <> value Then
                    Me._payroll_date = value
                End If
            End Set
        End Property

        Public Property status As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property

        Public Property edas_fee_method As String
            Get
                Return Me._edas_fee_method
            End Get
            Set(ByVal value As String)
                If Me._edas_fee_method <> value Then
                    Me._edas_fee_method = value
                End If
            End Set
        End Property

        Public Property headcount_percentage As String
            Get
                Return Me._headcount_percentage
            End Get
            Set(ByVal value As String)
                If Me._headcount_percentage <> value Then
                    Me._headcount_percentage = value
                End If
            End Set
        End Property

        Public Property edas_draft_date As String
            Get
                Return Me._edas_draft_date
            End Get
            Set(ByVal value As String)
                If Me._edas_draft_date <> value Then
                    Me._edas_draft_date = value
                End If
            End Set
        End Property

        Public Property pay_prov_draft_date As String
            Get
                Return Me._pay_prov_draft_date
            End Get
            Set(ByVal value As String)
                If Me._pay_prov_draft_date <> value Then
                    Me._pay_prov_draft_date = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property errMsg As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

    End Class

    'Header Section - Start

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGrp(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""
        Dim l_connStr As New ConnString

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" ( grp.grp_num like '{0}' OR grp.name LIKE '{0}' ) ", matchStr)

        If context("matchStr").ToString <> "" Then
            query = " SELECT " & _
                            "  grp.name              NAME " & _
                            ", grp.grp_num           GRP_NUM " & _
                            ", grp.grp_id            GRP_ID " & _
                    " FROM " & _
                            " groups grp " & _
                    " WHERE " & _
                            EnterKeyCond &
                            " AND grp.grp_id IN (SELECT grp_id FROM group_aso_payrolls) " & _
                    " ORDER BY " & _
                            " grp.name, grp.grp_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPayroll As New OracleDataAdapter(cmd)
            Dim dtPayroll As New DataTable()

            Try
                con.Open()
                daPayroll.Fill(dtPayroll)
                For Each dtRow As DataRow In dtPayroll.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("NAME").ToString()
                    itemData.Value = dtRow("GRP_ID").ToString()
                    itemData.Attributes("NAME") = dtRow("NAME").ToString()
                    itemData.Attributes("GRP_NUM") = dtRow("GRP_NUM").ToString()
                    itemData.Attributes("GRP_ID") = dtRow("GRP_ID").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                cmd.Dispose()
                dtPayroll.Dispose()
                daPayroll.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPayrollDate(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_connstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim EnterKeyCond As String = ""
        Dim matchStr As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray
            Return comboData
        End If

        If context("matchStr") <> "" Then
            matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
        Else
            matchStr = "%"
        End If

        EnterKeyCond = String.Format(" ( TO_CHAR(gaps.schedule_date, 'Day') LIKE '{0}' OR TO_CHAR (gaps.schedule_date,'MM-dd-yyyy')  LIKE '{0}' OR ct.cyc_typ_code LIKE '{0}' ) ", matchStr)

        If context("GrpID").ToString <> "" Then

            query = " SELECT " & _
                            "   gaps.aso_pay_sch_id                                 aso_pay_sch_id" & _
                            " , TO_CHAR(gaps.schedule_date, 'Day')                  schedule_date " & _
                            " , TO_CHAR (gaps.schedule_date,'MM-dd-yyyy')           PayrollDate" & _
                            " , ct.cyc_typ_code                                     CycleType" & _
                    " FROM " & _
                            "  group_aso_pay_schedules		                        gaps " & _
                            "  JOIN group_aso_payrolls		                        gap ON ( gap.grp_aso_pay_id = gaps.grp_aso_pay_id ) " & _
                            "  JOIN cycle_types		                                ct  ON ( ct.cyc_typ_id = gap.cyc_typ_id) " & _
                    "  WHERE " & _
                             EnterKeyCond &
                            " AND gaps.grp_aso_pay_id IN ( " & _
                                                            "SELECT " & _
                                                                    " gapl.grp_aso_pay_id" & _
                                                            " FROM " & _
                                                                    " group_aso_payrolls      gapl" & _
                                                            " WHERE " & _
                                                                    " gapl.grp_id = " & context("GrpID") &
                                                        " ) " & _
                            " AND gaps.schedule_date > TRUNC(sysdate) " & _
                    " ORDER BY " & _
                            " gaps.schedule_date ASC "


            Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daPayrollDate As New OracleDataAdapter(cmd)
            Dim dtPayrollDate As New DataTable()

            Try
                con.Open()
                daPayrollDate.Fill(dtPayrollDate)
                For Each dtRow As DataRow In dtPayrollDate.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("aso_pay_sch_id").ToString()
                    itemData.Text = dtRow("PayrollDate").ToString()
                    itemData.Attributes("PayrollDate") = dtRow("PayrollDate").ToString()
                    itemData.Attributes("schedule_date") = dtRow("schedule_date").ToString()
                    itemData.Attributes("CycleType") = dtRow("CycleType").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtPayrollDate.Dispose()
                daPayrollDate.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPayrollDetails(ByVal p_aso_pay_sch_id As Integer) As String
        Dim l_Msg, l_payroll_date, l_edas_draft_date, l_pay_prov_draft_date, l_edas_fee_method, l_headcount_percent As OracleParameter
        Dim l_ConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim returnvalue As String = ""

        Try
            Dim Query As String = " DECLARE " & _
                                             " l_edas_fee_method            VARCHAR2(10);                                                           " & _
                                             " l_headcount_percentage       NUMBER  ;                                                               " & _
                                             " l_payroll_date		        VARCHAR2(10) ;                                                          " & _
                                             " l_edas_draft_date            VARCHAR2(10)  ;                                                         " & _
                                             " l_pay_prov_draft_date        VARCHAR2(10)  ;                                                         " & _
                                    " BEGIN                                                                                                         " & _
                                    " /*--Validate */                                                                                               " & _
                                         " aso_pkg.validate_aso_payroll(:P_ASO_PAY_SCH_ID) ;                                                        " & _
                                    " SELECT                                                                                                        " & _
                                                "   edas_fee_method                                                                                 " & _
                                                " , headcount_percentage                                                                            " & _
                                                " , TO_CHAR (gaps.schedule_date,'MM-DD-YYYY')          payroll_date                                 " & _
                                                " , TO_CHAR (aso_pkg.get_edas_draft_date(:P_ASO_PAY_SCH_ID),'MM-DD-YYYY')      edas_draft_date      " & _
                                                " , TO_CHAR (gaps.schedule_date -1 ,'MM-DD-YYYY')      pay_prov_draft_date                          " & _
                                    "  INTO                                                                                                         " & _
                                                "  l_edas_fee_method                                                                                " & _
                                                " , l_headcount_percentage                                                                          " & _
                                                " , l_payroll_date                                                                                  " & _
                                                " , l_edas_draft_date                                                                               " & _
                                                " , l_pay_prov_draft_date                                                                           " & _
                                    "  FROM                                                                                                         " & _
                                                " group_aso_pay_schedules  gaps                                                                     " & _
                                                " , group_aso_payrolls gap                                                                          " & _
                                    " WHERE                                                                                                         " & _
                                                " gaps.aso_pay_sch_id       = :P_ASO_PAY_SCH_ID                                                     " & _
                                                " AND gaps.grp_aso_pay_id   = gap.grp_aso_pay_id ;                                                  " & _
                                                " IF l_edas_fee_method      = 'HEADCOUNT' THEN                                                      " & _
                                                " l_headcount_percentage    := NULL ;                                                               " & _
                                    " END IF ;                                                                                                      " & _
                                                " :P_PAYROLL_DATE       := l_payroll_date;                                                          " & _
                                                " :P_EDAS_DRAFT         := l_edas_draft_date;                                                       " & _
                                                " :P_PAY_DRAFT          := l_pay_prov_draft_date;                                                   " & _
                                                " :P_EDAS_FEE_METHOD    := l_edas_fee_method;                                                       " & _
                                                " :P_HEADCOUNT_PERCENT  := l_headcount_percentage;                                                  " & _
                                                "	:P_MESSAGE          := 'SUCCESS' ;                                                              " & _
                                    "   EXCEPTION                                                                                                   " & _
                                                " WHEN OTHERS THEN                                                                                  " & _
                                         "	:P_MESSAGE := 'ERROR - ' || SQLERRM ;                                                                   " & _
                                    "END ; "

            con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_ASO_PAY_SCH_ID", OracleType.Number, 10).Value = p_aso_pay_sch_id
            l_payroll_date = New OracleParameter("P_PAYROLL_DATE", OracleType.VarChar, 10)
            l_payroll_date.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_payroll_date)
            l_edas_draft_date = New OracleParameter("P_EDAS_DRAFT", OracleType.VarChar, 10)
            l_edas_draft_date.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_edas_draft_date)
            l_pay_prov_draft_date = New OracleParameter("P_PAY_DRAFT", OracleType.VarChar, 10)
            l_pay_prov_draft_date.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_pay_prov_draft_date)
            l_edas_fee_method = New OracleParameter("P_EDAS_FEE_METHOD", OracleType.VarChar, 10)
            l_edas_fee_method.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_edas_fee_method)
            l_headcount_percent = New OracleParameter("P_HEADCOUNT_PERCENT", OracleType.VarChar, 10)
            l_headcount_percent.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_headcount_percent)
            l_Msg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            l_Msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_Msg)
            cmd.ExecuteNonQuery()

            If l_Msg.Value = "SUCCESS" Then
                returnvalue = "SUCCESS|" + l_payroll_date.Value + "|" + l_edas_draft_date.Value + "|" + l_pay_prov_draft_date.Value + "|" + l_edas_fee_method.Value + "|" + l_headcount_percent.Value
            Else
                returnvalue = "ERROR|" + l_Msg.Value
            End If
        Catch ex As Exception
            returnvalue = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return returnvalue
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetASOGroup(ByVal Grp_id As String, ByVal GrpASOHdrId As String) As System.Collections.Generic.IList(Of ASOGroup)
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim dr As OracleDataReader
        Dim returnASOGroup As String = ""
        Dim ASOGroup As New ASOGroup
        Dim ASOGroupList As New System.Collections.Generic.List(Of ASOGroup)

        If Grp_id <> "" Then
            Try
                Dim query As String = " SELECT " & _
                                            " gash.grp_aso_hdr_id                                       grp_aso_hdr_id " & _
                                            " , gash.grp_id                                             grp_id " & _
                                            " , gash.aso_pay_sch_id                                     aso_pay_sch_id " & _
                                            " , gash.status		                                        status " & _
                                            " , gash.edas_fee_method	                                edas_fee_method	" & _
                                            " , gash.headcount_percentage	                            headcount_percentage " & _
                                            " , gash.edas_draft_date	                                edas_draft_date	" & _
                                            " , gash.pay_prov_draft_date	                            pay_prov_draft_date " & _
                                            " , gash.description		                                description " & _
                                            " , gash.remarks		                                    remarks" & _
                                            " , g.name			                                        name " & _
                                            " , g.grp_num		                                        grp_num " & _
                                            " , gaps.schedule_date                                      payroll_date " & _
                                            " , ct.cyc_typ_code		                                    cycle " & _
                                    " FROM " & _
                                            " group_aso_service_hdrs                                    gash" & _
                                            " JOIN groups 		                                        g       ON (g.grp_id = gash.grp_id)" & _
                                            " JOIN group_aso_pay_schedules	                            gaps    ON (gaps.aso_pay_sch_id = gash.aso_pay_sch_id)" & _
                                            " JOIN group_aso_payrolls                                   gap	    ON (gap.grp_aso_pay_id = gaps.grp_aso_pay_id )" & _
                                            " JOIN cycle_types		                                    ct	    ON (ct.cyc_typ_id = gap.cyc_typ_id)" & _
                                    " WHERE " & _
                                        " GRP_ASO_HDR_ID = " & GrpASOHdrId
                con.Open()
                cmd = New OracleCommand(query, con)
                dr = cmd.ExecuteReader()
                If dr.HasRows Then
                    dr.Read()
                    ASOGroup.grp_aso_hdr_id = dr("grp_aso_hdr_id").ToString
                    ASOGroup.grp_id = dr("grp_id").ToString
                    ASOGroup.aso_pay_sch_id = dr("aso_pay_sch_id").ToString
                    ASOGroup.status = dr("status").ToString
                    ASOGroup.edas_fee_method = dr("edas_fee_method").ToString
                    ASOGroup.headcount_percentage = dr("headcount_percentage").ToString
                    ASOGroup.edas_draft_date = dr("edas_draft_date").ToString
                    ASOGroup.pay_prov_draft_date = dr("pay_prov_draft_date").ToString
                    ASOGroup.description = dr("description").ToString
                    ASOGroup.remarks = dr("remarks").ToString
                    ASOGroup.name = dr("name").ToString
                    ASOGroup.grp_num = dr("grp_num").ToString
                    ASOGroup.payroll_date = dr("payroll_date").ToString
                    ASOGroup.cycle = dr("cycle").ToString
                    ASOGroup.ErrMsg = "SUCCESS"
                    ASOGroupList.Add(ASOGroup)
                End If
            Catch ex As Exception
                returnASOGroup = ex.Message.ToString.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return ASOGroupList
    End Function

    Public Class ASOGroup
        Private _grp_aso_hdr_id As String
        Private _grp_id As String
        Private _aso_pay_sch_id As String
        Private _status As String
        Private _edas_fee_method As String
        Private _headcount_percentage As String
        Private _edas_draft_date As String
        Private _pay_prov_draft_date As String
        Private _description As String
        Private _remarks As String
        Private _name As String
        Private _grp_num As String
        Private _payroll_date As String
        Private _cycle As String
        Private _grp_aso_id As String
        Private _ErrMsg As String

        Public Property grp_aso_hdr_id() As String
            Get
                Return Me._grp_aso_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._grp_aso_hdr_id <> value Then
                    Me._grp_aso_hdr_id = value
                End If
            End Set
        End Property

        Public Property grp_id() As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property aso_pay_sch_id() As String
            Get
                Return Me._aso_pay_sch_id
            End Get
            Set(ByVal value As String)
                If Me._aso_pay_sch_id <> value Then
                    Me._aso_pay_sch_id = value
                End If
            End Set
        End Property

        Public Property status() As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property

        Public Property edas_fee_method() As String
            Get
                Return Me._edas_fee_method
            End Get
            Set(ByVal value As String)
                If Me._edas_fee_method <> value Then
                    Me._edas_fee_method = value
                End If
            End Set
        End Property

        Public Property headcount_percentage() As String
            Get
                Return Me._headcount_percentage
            End Get
            Set(ByVal value As String)
                If Me._headcount_percentage <> value Then
                    Me._headcount_percentage = value
                End If
            End Set
        End Property

        Public Property edas_draft_date() As String
            Get
                Return Me._edas_draft_date
            End Get
            Set(ByVal value As String)
                If Me._edas_draft_date <> value Then
                    Me._edas_draft_date = value
                End If
            End Set
        End Property

        Public Property pay_prov_draft_date() As String
            Get
                Return Me._pay_prov_draft_date
            End Get
            Set(ByVal value As String)
                If Me._pay_prov_draft_date <> value Then
                    Me._pay_prov_draft_date = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property remarks() As String
            Get
                Return Me._remarks
            End Get
            Set(ByVal value As String)
                If Me._remarks <> value Then
                    Me._remarks = value
                End If
            End Set
        End Property

        Public Property name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property grp_num() As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property payroll_date() As String
            Get
                Return Me._payroll_date
            End Get
            Set(ByVal value As String)
                If Me._payroll_date <> value Then
                    Me._payroll_date = value
                End If
            End Set
        End Property

        Public Property cycle() As String
            Get
                Return Me._cycle
            End Get
            Set(ByVal value As String)
                If Me._cycle <> value Then
                    Me._cycle = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsertUpdateHdr(ByVal l_GrpasohdrId As String, ByVal l_grp_id As String, ByVal l_aso_pay_sch_id As String, ByVal l_payrolldate As String, ByVal l_status As String, ByVal l_headcount As String, ByVal l_description As String, ByVal l_edas_draft_date As String, ByVal l_pay_prov_draft_date As String, ByVal l_edas_fee_method As String, ByVal l_mode As String) As String
        Dim l_ConnStr As New ConnString
        Dim con As New OracleConnection
        Dim AsoHdrId, errMsg As New OracleParameter
        Dim cmd As New OracleCommand
        Dim returnvalue As String = ""

        Try
            Dim Query As String = " BEGIN " & _
                                            " IF :P_MODE = 'INSERT' THEN " & _
                                                " INSERT INTO " & _
                                                    " group_aso_service_hdrs " & _
                                                    " ( " & _
                                                    "  payroll_date " & _
                                                    " , status  " & _
                                                    " , grp_id  " & _
                                                    " , headcount_percentage " & _
                                                    " , description " & _
                                                    " , edas_draft_date " & _
                                                    " , pay_prov_draft_date " & _
                                                    " , edas_fee_method " & _
                                                    " , aso_pay_sch_id " & _
                                                    " ) " & _
                                               " VALUES " & _
                                                    "(" & _
                                                    " :P_PAYROLL_DATE " & _
                                                    "  , :P_STATUS " & _
                                                    "  , :P_GRP_ID " & _
                                                    "  , :P_HEADCOUNT_PERCENTAGE " & _
                                                    "  , :P_DESCRIPTION" & _
                                                    "  , :P_EDAS_DRAFT_DATE " & _
                                                    "  , :P_PAY_PROV_DRAFT_DATE " & _
                                                    "  , :P_EDAS_FEE_METHOD " & _
                                                    "  , :P_ASO_PAY_SCH_ID " & _
                                                    ")" & _
                                            " RETURNING grp_aso_hdr_id INTO :P_GRP_ASO_HDR_ID ; " & _
                                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                            " UPDATE " & _
                                                    " group_aso_service_hdrs " & _
                                            " SET " & _
                                                    " payroll_date           = :P_PAYROLL_DATE " & _
                                                    " , status               = :P_STATUS " & _
                                                    " , headcount_percentage = :P_HEADCOUNT_PERCENTAGE " & _
                                                    " , description          = :P_DESCRIPTION " & _
                                            " WHERE " & _
                                                    " grp_aso_hdr_id = :P_GRP_ASO_HDR_ID ; " & _
                                            " END IF ; " & _
                                            " :P_MESSAGE  := 'SUCCESS' ;" & _
                                            " EXCEPTION " & _
                        " WHEN OTHERS THEN " & _
                        " :P_MESSAGE := SQLERRM ; " & _
                    " ROLLBACK ; " & _
                " END ; "

            con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            AsoHdrId = New OracleParameter("P_GRP_ASO_HDR_ID", OracleType.Number, 10)
            AsoHdrId.Direction = ParameterDirection.InputOutput

            If l_GrpasohdrId = "" Then
                AsoHdrId.Value = DBNull.Value
            Else
                AsoHdrId.Value = l_GrpasohdrId
            End If
            cmd.Parameters.Add(AsoHdrId)
            cmd.Parameters.Add("P_PAYROLL_DATE", OracleType.DateTime).Value = l_payrolldate
            cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = l_status
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(l_grp_id <> "", l_grp_id, DBNull.Value)
            cmd.Parameters.Add("P_HEADCOUNT_PERCENTAGE", OracleType.Number, 7).Value = l_headcount
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 80).Value = l_description
            cmd.Parameters.Add("P_EDAS_DRAFT_DATE", OracleType.DateTime).Value = IIf(l_edas_draft_date <> "", l_edas_draft_date, DBNull.Value)
            cmd.Parameters.Add("P_PAY_PROV_DRAFT_DATE", OracleType.DateTime).Value = IIf(l_pay_prov_draft_date <> "", l_pay_prov_draft_date, DBNull.Value)
            cmd.Parameters.Add("P_EDAS_FEE_METHOD", OracleType.VarChar, 10).Value = l_edas_fee_method
            cmd.Parameters.Add("P_ASO_PAY_SCH_ID", OracleType.Number, 10).Value = IIf(l_aso_pay_sch_id <> "", l_aso_pay_sch_id, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_mode
            errMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            errMsg.Direction = Data.ParameterDirection.InputOutput
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()

            If errMsg.Value.ToString = "SUCCESS" Then
                returnvalue = "SUCCESS|" + AsoHdrId.Value.ToString
            Else
                returnvalue = "ERROR|" + errMsg.Value
            End If

        Catch ex As Exception
            returnvalue = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return returnvalue
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function Aso_Payroll_Pkg(ByVal AsoHdrId As String) As String
        Dim l_ConnStr As New ConnString
        Dim con As New OracleConnection
        Dim errMsg As New OracleParameter
        Dim cmd As New OracleCommand
        Dim returnvalue As String = "SUCCESS|"

        Try
            Dim Query As String = " BEGIN " & _
                                            "  aso_pkg.pop_aso_payroll(" & AsoHdrId & ") ;  " & _
                                            "  :P_MESSAGE := 'SUCCESS' ;                    " & _
                                       " EXCEPTION " & _
                                            " WHEN OTHERS THEN   " & _
                                            " :P_MESSAGE := 'ERROR - ' || SQLERRM ; " & _
                                   " END ; "

            con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = CommandType.Text
            errMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()

            If errMsg.Value.ToString <> "SUCCESS" Then
                returnvalue = "ERROR|" + errMsg.Value
            End If

        Catch ex As Exception
            returnvalue = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return returnvalue
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPayrollHistory(ByVal P_GRP_ASO_HDR_ID As String, ByVal sortExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PayrollHistory)
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim query As String
        Dim PayrollHistory As New PayrollHistory
        Dim PayrollHistoryList As New System.Collections.Generic.List(Of PayrollHistory)
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If expression.ColumnUniqueName = "txn_datetime" Then
                If expression.FieldValue <> "" Then
                    'expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "MM-dd-yyyy hh:mm:ss tt")
                End If
            End If

            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpressions = " ORDER BY grp_srv_hist_id"
        End If

        Try
            query = " SELECT " & _
                            " q.*     " & _
                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                    " FROM  " & _
                            " (   " & _
                                    " SELECT " & _
                                            " grp_srv_hist_id             grp_srv_hist_id " & _
                                            " , TO_CHAR(txn_datetime,'MM-DD-YYYY HH:MI:SS am')              txn_datetime " & _
                                            " , status                    status " & _
                                            " , created_by                created_by " & _
                                            " , grp_aso_hdr_id            grp_aso_hdr_id	" & _
                                    " FROM " & _
                                            " group_aso_serv_hdr_hist " & _
                                    " WHERE " & _
                                            " GRP_ASO_HDR_ID = " & P_GRP_ASO_HDR_ID & _
                              " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper
            con.Open()
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                PayrollHistory = New PayrollHistory
                PayrollHistory.grp_srv_hist_id = dr("grp_srv_hist_id").ToString
                'If dr("txn_datetime").ToString <> "" Then
                '    PayrollHistory.txn_datetime = Format(dr("txn_datetime"), "MM-dd-yyyy hh:mm:ss tt")
                'End If
                PayrollHistory.txn_datetime = dr("txn_datetime").ToString
                PayrollHistory.status = dr("status").ToString
                PayrollHistory.created_by = dr("created_by").ToString
                PayrollHistory.ErrMsg = "SUCCESS"
                PayrollHistoryList.Add(PayrollHistory)
            Next
        Catch ex As Exception
            da.Dispose()
            ds.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return PayrollHistoryList
    End Function

    Public Class PayrollHistory
        Private _grp_srv_hist_id As String
        Private _txn_datetime As String
        Private _status As String
        Private _created_by As String
        Private _ErrMsg As String

        Public Property grp_srv_hist_id() As String
            Get
                Return Me._grp_srv_hist_id
            End Get
            Set(ByVal value As String)
                If Me._grp_srv_hist_id <> value Then
                    Me._grp_srv_hist_id = value
                End If
            End Set
        End Property

        Public Property txn_datetime() As String
            Get
                Return Me._txn_datetime
            End Get
            Set(ByVal value As String)
                If Me._txn_datetime <> value Then
                    Me._txn_datetime = value
                End If
            End Set
        End Property

        Public Property status() As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property

        Public Property created_by() As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If Me._created_by <> value Then
                    Me._created_by = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    'Header Section - End

    'rgASOService - Start

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetASOService(ByVal P_GRP_ASO_HDR_ID As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ASOServices)

        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim ASOServices As New ASOServices
        Dim query As String = String.Empty
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim ASOServicesList As New System.Collections.Generic.List(Of ASOServices)

        l_sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "seq_number", sortExpressions)

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        Try
            con.Open()
            query = " SELECT " & _
                            " q.*  " & _
                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " & _
                            " , MAX(ROWNUM)OVER( PARTITION BY 1 )   rows_count " & _
                            " , SUM(q.aso_amt)OVER()		            aso_amount " & _
                            " , SUM(q.pay_amt)OVER()		            pay_amount" & _
                            " , SUM(q.TotalSer)OVER()		            TotalService " & _
                    " FROM " & _
                            " (  " & _
                                    " SELECT " & _
                                        " gast.grp_aso_txn_id " & _
                                        " , gast.grp_aso_id " & _
                                        " , gast.grp_aso_hdr_id " & _
                                        " , gast.service_amount                                                                 ServiceAmount " & _
                                        " , gast.remarks                                                                        Remarks " & _
                                        " , ass.aso_status_code                                                                 status " & _
                                        " , (SELECT p.pty_num FROM parties p WHERE gast.pty_id = p.pty_id )                     recipient " & _
                                        " , gas.support_doc_required                                                            DocReq " & _
                                        " , gas.draft_by_edas                                                                   ASODraft " & _
                                        " , gas.draft_by_payroll_provider                                                       PayDraft " & _
                                        " , gas.paid_out                                                                        Paid " & _
                                        " , gas.payment_sch_days                                                                SchDays " & _
                                        " , gas.payment_method                                                                  PaymentMethod " & _
                                        " , ast.aso_code                                                                        Service " & _
                                        " , clm_pkg.get_address(gast.add_id)                                                    Address " & _
                                        " , gast.add_id                                                                         add_id " & _
                                        " , gas.seq_number                                                                      seq_number " & _
                                        " , DECODE(gas.draft_by_edas,  'Y', gast.service_amount,0)                              aso_amt  " & _
                                        " , DECODE(gas.draft_by_payroll_provider,  'Y', gast.service_amount, 0)                 pay_amt  " & _
                                        " , gast.service_amount                                                                 TotalSer " & _
                                    " FROM " & _
                                        " group_aso_service_txns  gast " & _
                                        " JOIN group_aso_services gas      ON  ( gas.grp_aso_id = gast.grp_aso_id ) " & _
                                        " JOIN aso_service_status ass      ON  ( ass.aso_srv_sta_id = gast.aso_srv_sta_id ) " & _
                                        " JOIN aso_service_types  ast      ON  ( ast.ast_id = gas.ast_id  ) " & _
                                    " WHERE " & _
                                        " gast.grp_aso_hdr_id= " & P_GRP_ASO_HDR_ID & _
                            " ) q " & _
                    " WHERE 1= 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                ASOServices = New ASOServices
                ASOServices.grp_aso_txn_id = dr("grp_aso_txn_id").ToString
                ASOServices.grp_aso_id = dr("grp_aso_id").ToString
                ASOServices.grp_aso_hdr_id = dr("grp_aso_hdr_id").ToString
                ASOServices.ServiceAmount = String.Format("{0:n2}", dr("ServiceAmount"))
                ASOServices.Remarks = dr("Remarks").ToString
                ASOServices.status = dr("status").ToString
                ASOServices.recipient = dr("recipient").ToString
                ASOServices.DocReq = dr("DocReq").ToString
                ASOServices.ASODraft = dr("ASODraft").ToString
                ASOServices.PayDraft = dr("PayDraft").ToString
                ASOServices.Paid = dr("Paid").ToString
                ASOServices.SchDays = dr("SchDays").ToString
                ASOServices.PaymentMethod = dr("PaymentMethod").ToString
                ASOServices.Service = dr("Service").ToString
                ASOServices.Address = dr("Address").ToString
                ASOServices.add_id = dr("add_id").ToString
                ASOServices.seq_number = dr("seq_number").ToString
                ASOServices.aso_amount = dr("aso_amount").ToString
                ASOServices.pay_amount = dr("pay_amount").ToString
                ASOServices.TotalService = dr("TotalService").ToString
                ASOServices.RowCount = dr("rows_count").ToString
                ASOServices.ErrMsg = "SUCCESS"
                ASOServicesList.Add(ASOServices)
            Next
        Catch ex As Exception
            ASOServices = New ASOServices
            ASOServices.ErrMsg = ex.Message.ToString
            ASOServicesList.Add(ASOServices)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ASOServicesList
    End Function

    Public Class ASOServices
        Private _grp_aso_txn_id As String
        Private _grp_aso_id As String
        Private _grp_aso_hdr_id As String
        Private _ServiceAmount As String
        Private _Remarks As String
        Private _status As String
        Private _recipient As String
        Private _DocReq As String
        Private _ASODraft As String
        Private _PayDraft As String
        Private _Paid As String
        Private _SchDays As String
        Private _PaymentMethod As String
        Private _Service As String
        Private _Address As String
        Private _add_id As String
        Private _seq_number As String
        Private _aso_amount As String
        Private _pay_amount As String
        Private _TotalService As String
        Private _RowCount As String
        Private _errMsg As String

        Public Property grp_aso_txn_id() As String
            Get
                Return Me._grp_aso_txn_id
            End Get
            Set(ByVal value As String)
                If Me._grp_aso_txn_id <> value Then
                    Me._grp_aso_txn_id = value
                End If
            End Set
        End Property

        Public Property grp_aso_id() As String
            Get
                Return Me._grp_aso_id
            End Get
            Set(ByVal value As String)
                If Me._grp_aso_id <> value Then
                    Me._grp_aso_id = value
                End If
            End Set
        End Property

        Public Property grp_aso_hdr_id() As String
            Get
                Return Me._grp_aso_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._grp_aso_hdr_id <> value Then
                    Me._grp_aso_hdr_id = value
                End If
            End Set
        End Property

        Public Property ServiceAmount() As String
            Get
                Return Me._ServiceAmount
            End Get
            Set(ByVal value As String)
                If Me._ServiceAmount <> value Then
                    Me._ServiceAmount = value
                End If
            End Set
        End Property

        Public Property Remarks() As String
            Get
                Return Me._Remarks
            End Get
            Set(ByVal value As String)
                If Me._Remarks <> value Then
                    Me._Remarks = value
                End If
            End Set
        End Property

        Public Property status() As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property

        Public Property recipient() As String
            Get
                Return Me._recipient
            End Get
            Set(ByVal value As String)
                If Me._recipient <> value Then
                    Me._recipient = value
                End If
            End Set
        End Property

        Public Property DocReq() As String
            Get
                Return Me._DocReq
            End Get
            Set(ByVal value As String)
                If Me._DocReq <> value Then
                    Me._DocReq = value
                End If
            End Set
        End Property

        Public Property ASODraft() As String
            Get
                Return Me._ASODraft
            End Get
            Set(ByVal value As String)
                If Me._ASODraft <> value Then
                    Me._ASODraft = value
                End If
            End Set
        End Property

        Public Property PayDraft() As String
            Get
                Return Me._PayDraft
            End Get
            Set(ByVal value As String)
                If Me._PayDraft <> value Then
                    Me._PayDraft = value
                End If
            End Set
        End Property

        Public Property Paid() As String
            Get
                Return Me._Paid
            End Get
            Set(ByVal value As String)
                If Me._Paid <> value Then
                    Me._Paid = value
                End If
            End Set
        End Property

        Public Property SchDays() As String
            Get
                Return Me._SchDays
            End Get
            Set(ByVal value As String)
                If Me._SchDays <> value Then
                    Me._SchDays = value
                End If
            End Set
        End Property

        Public Property PaymentMethod() As String
            Get
                Return Me._PaymentMethod
            End Get
            Set(ByVal value As String)
                If Me._PaymentMethod <> value Then
                    Me._PaymentMethod = value
                End If
            End Set
        End Property

        Public Property Service() As String
            Get
                Return Me._Service
            End Get
            Set(ByVal value As String)
                If Me._Service <> value Then
                    Me._Service = value
                End If
            End Set
        End Property

        Public Property Address() As String
            Get
                Return Me._Address
            End Get
            Set(ByVal value As String)
                If Me._Address <> value Then
                    Me._Address = value
                End If
            End Set
        End Property

        Public Property add_id() As String
            Get
                Return Me._add_id
            End Get
            Set(ByVal value As String)
                If Me._add_id <> value Then
                    Me._add_id = value
                End If
            End Set
        End Property

        Public Property aso_amount() As String
            Get
                Return Me._aso_amount
            End Get
            Set(ByVal value As String)
                If Me._aso_amount <> value Then
                    Me._aso_amount = value
                End If
            End Set
        End Property

        Public Property seq_number() As String
            Get
                Return Me._seq_number
            End Get
            Set(ByVal value As String)
                If Me._seq_number <> value Then
                    Me._seq_number = value
                End If
            End Set
        End Property


        Public Property pay_amount() As String
            Get
                Return Me._pay_amount
            End Get
            Set(ByVal value As String)
                If Me._pay_amount <> value Then
                    Me._pay_amount = value
                End If
            End Set
        End Property

        Public Property TotalService() As String
            Get
                Return Me._TotalService
            End Get
            Set(ByVal value As String)
                If Me._TotalService <> value Then
                    Me._TotalService = value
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
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod()> _
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim DateVal As String = ""
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.DoesNotContain
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.StartsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EndsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.Between
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.NotBetween
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.IsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.IsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                    Exit Select
                End If
        End Select

        Return New String(filterExpressionVal)
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetTotalAmt(ByVal p_grp_aso_hdr_id As String, ByVal p_grp_aso_id As String) As String

        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim returntotalvalue As String = ""
        Dim dr As OracleDataReader

        Try
            con.Open()
            query = " SELECT " & _
                                " TO_CHAR(NVL(aso_amount,0), '999,999.99')      aso_amount " & _
                                " , TO_CHAR(NVL(pay_amount,0), '999,999.99')    pay_amount " & _
                                " , TO_CHAR(NVL(TotalService,0), '999,999.99')  TotalService " & _
                    " FROM " & _
                            " (SELECT " & _
                                        " SUM(CASE " & _
                                        " WHEN gas.draft_by_edas = 'Y' THEN " & _
                                        " SUM(gast.service_amount) " & _
                                        " END )	aso_amount    " & _
                                        " , SUM( CASE " & _
                                        " WHEN gas.draft_by_payroll_provider = 'Y' THEN " & _
                                        " SUM(gast.service_amount) " & _
                                        " END ) pay_amount " & _
                                        " , SUM(gast.service_amount)  TotalService            " & _
                            " FROM " & _
                                        " group_aso_services  gas " & _
                                        " JOIN group_aso_service_txns gast ON (gast.grp_aso_id = gas.grp_aso_id) " & _
                            " WHERE " & _
                                        " gast.grp_aso_hdr_id = " & p_grp_aso_hdr_id & _
                                        " AND gast.grp_aso_id IN ( " & p_grp_aso_id & " ) " & _
                            " GROUP BY " & _
                                        " gas.draft_by_edas " & _
                                        " , gas.draft_by_payroll_provider " & _
                                        " , gast.service_amount " & _
                                        " , gast.grp_aso_id " & _
                            "  ) "


            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader()
            returntotalvalue = "SUCCESS|" + dr("aso_amount").ToString + "|" + dr("pay_amount").ToString + "|" + dr("TotalService").ToString

        Catch ex As Exception
            returntotalvalue = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return returntotalvalue
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function UptASOService(ByVal ASOSevice_XML As String) As String
        Dim l_ConnStr As New ConnString
        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim Txnmsg As OracleParameter
        Dim cmd As New OracleCommand
        Dim returnvalue As String = "SUCCESS|"

        Try
            con.Open()
            Dim Query As String = "     DECLARE                                                                                                                     " & _
                                  "                  l_approv_rec_cnt    NUMBER  :=  0 ;                                                                            " & _
                                  "                  l_aso_srv_sta_id    NUMBER ;                                                                                   " & _
                                  "     BEGIN                                                                                                                       " & _
                                  "           FOR rec IN                                                                                                            " & _
                                  "               (                                                                                                                 " & _
                                  "                    SELECT                                                                                                       " & _
                                  "                                 TRIM(EXTRACTVALUE(VALUE(X), '/ASO_SERVICE/GRP_ASO_HDR_ID'))      grp_aso_hdr_id                 " & _
                                  "                               , TRIM(EXTRACTVALUE(VALUE(X), '/ASO_SERVICE/GRP_ASO_TXN_ID'))      grp_aso_txn_id                 " & _
                                  "                               , TRIM(EXTRACTVALUE(VALUE(X), '/ASO_SERVICE/SERVICE_AMOUNT'))      service_amount                 " & _
                                  "                               , TRIM(EXTRACTVALUE(VALUE(X), '/ASO_SERVICE/ASO_STATUS_CODE'))     aso_status_code                " & _
                                  "                               , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X), '/ASO_SERVICE/REMARKS'))) remarks    " & _
                                  "                     FROM                                                                                                        " & _
                                  "                                TABLE(XMLSEQUENCE(XMLTYPE(:P_ASO_SER_XML).extract('/ASO_SERVICES/ASO_SERVICE'))) X               " & _
                                  "               )                                                                                                                 " & _
                                  "          LOOP                                                                                                                   " & _
                                  "                 SELECT                                                                                                          " & _
                                  "                            aso_srv_sta_id                                                                                       " & _
                                  "                 INTO                                                                                                            " & _
                                  "                            l_aso_srv_sta_id                                                                                     " & _
                                  "                 FROM                                                                                                            " & _
                                  "                            aso_service_status                                                                                   " & _
                                  "                 WHERE                                                                                                           " & _
                                  "                            aso_status_code = rec.aso_status_code ;                                                              " & _
                                  "                 IF l_approv_rec_cnt > 0 THEN                                                                                    " & _
                                  "                    	/*	-- Update the status in hdrs */                                                                         " & _
                                  "                     UPDATE                                                                                                      " & _
                                  "                            group_aso_service_hdrs                                                                               " & _
                                  "                     SET                                                                                                         " & _
                                  "                            status = 'IN-PROCESS'                                                                                " & _
                                  "                     WHERE                                                                                                       " & _
                                  "                            grp_aso_hdr_id = rec.grp_aso_hdr_id ;                                                                " & _
                                  "                END IF ;                                                                                                         " & _
                                  "               /*	-- Update the service_amount, remarks in txns */                                                            " & _
                                  "                 UPDATE                                                                                                          " & _
                                  "                          group_aso_service_txns                                                                                 " & _
                                  "                 SET                                                                                                             " & _
                                  "                            service_amount   = rec.service_amount                                                                " & _
                                  "                          , aso_srv_sta_id   = l_aso_srv_sta_id                                                                  " & _
                                  "                          , remarks          = rec.remarks                                                                       " & _
                                  "                 WHERE                                                                                                           " & _
                                  "                          grp_aso_txn_id     = rec.grp_aso_txn_id ;                                                              " & _
                                  "           END LOOP ;                                                                                                            " & _
                                  "                  :P_MESSAGE := 'SUCCESS' ;                                                                                      " & _
                                  "   EXCEPTION                                                                                                                     " & _
                                  "       WHEN OTHERS THEN                                                                                                          " & _
                                  "            :P_MESSAGE := 'ERROR -' || SQLERRM ;                                                                                 " & _
                                  "            ROLLBACK ;                                                                                                           " & _
                                  "            RETURN ;                                                                                                             " & _
                                  "   END ; "

            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_ASO_SER_XML", OracleType.Clob).Value = ASOSevice_XML
            Txnmsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            Txnmsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(Txnmsg)
            cmd.ExecuteNonQuery()

            If Txnmsg.Value <> "SUCCESS" Then
                returnvalue = "ERROR|" + Txnmsg.Value
            End If

        Catch ex As Exception
            returnvalue = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return returnvalue
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetStatus(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_connstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray
            Return comboData
        End If

        query = " SELECT " & _
                        "  aso_srv_sta_id " & _
                        " , aso_status_code " & _
                        " , description" & _
                " FROM " & _
                        " aso_service_status  " & _
                "  WHERE " & _
                        " aso_status_code IN ('NEW', 'VERIFIED', 'APPROVED')"


        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)
            For Each drRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = drRow("aso_srv_sta_id").ToString()
                itemData.Text = drRow("aso_status_code").ToString()
                itemData.Attributes("aso_status_code") = drRow("aso_status_code").ToString()
                itemData.Attributes("description") = drRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "ERROR"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetTxnHistory(ByVal P_GRP_ASO_TXN_ID As String, ByVal sortExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of TxnHistory)
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim query As String
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim TxnHistory As New TxnHistory
        Dim TxnHistoryList As New System.Collections.Generic.List(Of TxnHistory)

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpressions = " ORDER BY txnhis_datetime "
        End If

        Try
            query = " SELECT     " & _
                            " q.*     " & _
                                  " , ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                                  " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                    " FROM  " & _
                                " (   " & _
                                            " SELECT " & _
                                                  " TO_CHAR(txn_datetime,'MM-dd-YYYY HH:MI:SS am')              txnhis_datetime" & _
                                                  " ,asth.created_by                Txncreated_by " & _
                                                  " ,asth.aso_txn_hist_id           aso_txn_hist_id " & _
                                                  " ,asth.aso_srv_sta_id            aso_srv_sta_id " & _
                                                  " ,asth.grp_aso_txn_id            grp_aso_txn_id	" & _
                                                  " ,ass.aso_status_code            aso_status_code	" & _
                                            " FROM " & _
                                                  " ASO_SERVICE_TXN_HISTORY  asth " & _
                                                  " JOIN ASO_SERVICE_STATUS ass ON (ASS.ASO_SRV_STA_ID = ASTH.ASO_SRV_STA_ID)" & _
                                            " WHERE " & _
                                                  " GRP_ASO_TXN_ID = " & P_GRP_ASO_TXN_ID & _
                                " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            con.Open()
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                TxnHistory = New TxnHistory
                TxnHistory.aso_srv_sta_id = dr("aso_srv_sta_id").ToString
                TxnHistory.aso_txn_hist_id = dr("aso_txn_hist_id").ToString
                TxnHistory.grp_aso_txn_id = dr("grp_aso_txn_id").ToString
                TxnHistory.txnhis_datetime = dr("txnhis_datetime").ToString
                TxnHistory.aso_status_code = dr("aso_status_code").ToString
                TxnHistory.Txncreated_by = dr("Txncreated_by").ToString
                TxnHistory.ErrMsg = "SUCCESS"
                TxnHistoryList.Add(TxnHistory)
            Next
        Catch ex As Exception
            con.Close()
            cmd.Dispose()
        End Try
        Return TxnHistoryList
    End Function

    Public Class TxnHistory
        Private _aso_srv_sta_id As String
        Private _aso_txn_hist_id As String
        Private _grp_aso_txn_id As String
        Private _txnhis_datetime As String
        Private _aso_status_code As String
        Private _Txncreated_by As String
        Private _ErrMsg As String

        Public Property aso_srv_sta_id() As String
            Get
                Return Me._aso_srv_sta_id
            End Get
            Set(ByVal value As String)
                If Me._aso_srv_sta_id <> value Then
                    Me._aso_srv_sta_id = value
                End If
            End Set
        End Property

        Public Property aso_txn_hist_id() As String
            Get
                Return Me._aso_txn_hist_id
            End Get
            Set(ByVal value As String)
                If Me._aso_txn_hist_id <> value Then
                    Me._aso_txn_hist_id = value
                End If
            End Set
        End Property

        Public Property grp_aso_txn_id() As String
            Get
                Return Me._grp_aso_txn_id
            End Get
            Set(ByVal value As String)
                If Me._grp_aso_txn_id <> value Then
                    Me._grp_aso_txn_id = value
                End If
            End Set
        End Property

        Public Property txnhis_datetime() As String
            Get
                Return Me._txnhis_datetime
            End Get
            Set(ByVal value As String)
                If Me._txnhis_datetime <> value Then
                    Me._txnhis_datetime = value
                End If
            End Set
        End Property

        Public Property aso_status_code() As String
            Get
                Return Me._aso_status_code
            End Get
            Set(ByVal value As String)
                If Me._aso_status_code <> value Then
                    Me._aso_status_code = value
                End If
            End Set
        End Property

        Public Property Txncreated_by() As String
            Get
                Return Me._Txncreated_by
            End Get
            Set(ByVal value As String)
                If Me._Txncreated_by <> value Then
                    Me._Txncreated_by = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    'rgASOService - End

End Class
