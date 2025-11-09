'=====================================================================================
'' Purpose : To Manage Pre Authorization
''   Who                    When                What  
'' ------------            -----------         -------
'' K.Jusmitha              26-Dec-2018          Initial
''  ,Poorna K             
''===============================================================================================================
Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI

Partial Class PM_ManagePreAuth
    Inherits System.Web.UI.Page
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPreAuthQueue.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function BindMngPreAuths(ByVal inj_inc_id As String, ByVal stu_id As String, ByVal grp_id As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PreAuths)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim l_PreAuths As PreAuths
        Dim PreAuthsList As New System.Collections.Generic.List(Of PreAuths)
        Dim daMngPreAuth As New OracleDataAdapter
        Dim dsMngPreAuth As New DataSet()
        Dim fromRecNo, toRecNo As Integer
        Dim whereCond As String = ""
        Dim l_inj_inc_id As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PreAuths = New PreAuths
            l_PreAuths.ErrMsg = "Session Expired"
            PreAuthsList.Add(l_PreAuths)
            Return PreAuthsList
        End If

        If inj_inc_id <> "" Then
            l_inj_inc_id = " AND apq.inj_inc_id = " & inj_inc_id
        End If

        whereCond = " AND EXISTS (SELECT  " &
                                            " 1   " &
                                        " FROM  " &
                                            " ads_pre_auth_queue_txns apq  " &
                                        " WHERE   " &
                                            " apq.ads_pre_auth_id = apa.ads_pre_auth_id " &
                                            " AND apq.stu_ins_info_id = sii.stu_ins_info_id " &
                                             l_inj_inc_id &
                                        " ) "

        If stu_id <> "" Then
            whereCond = whereCond + " AND apa.stu_id = " & stu_id
        End If

        If grp_id <> "" Then
            whereCond = whereCond + " AND g.grp_id = " & grp_id
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpression
            If expression.ColumnUniqueName = "effective_date" Or expression.ColumnUniqueName = "termination_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If

            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, "car_address_1", "UPPER(car_address_1)")
                l_filterExpression = Replace(l_filterExpression, "car_address_2", "UPPER(car_address_2)")
                l_filterExpression = Replace(l_filterExpression, "car_city", "UPPER(car_city)")
            End If
        Next

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "effective_date DESC, termination_date DESC", sortExpression)

        Try
            query = " SELECT * FROM ( " &
                                  " SELECT " &
                                           " q.* " &
                                           " , COUNT(*) OVER() RowCount " &
                                               " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                               " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                " FROM ( " &
                                         " SELECT " &
                                                 "  apa.ads_pre_auth_id " &
                                                 " , g.name					                        schoolname   " &
                                                 " , NVL(pic.vivature_payer_desc, ic.carrier_name)  PriCarrierName  " &
                                                 " , NVL(pic.address_1, ic.address_1)		        car_address_1  " &
                                                 " , NVL(pic.address_2, ic.address_2)		        car_address_2  " &
                                                 " , NVL(pic.city, ic.city)		        	        car_city  " &
                                                 " , NVL(pic.addr_state, ic.state)		            car_state  " &
                                                 " , NVL(pic.zip, ic.zip)		            	    car_zip  " &
                                                 " , sii.stu_ins_info_id			                priinsid  " &
                                                 " , sii.ins_car_id			           	            pri_ins_car_id  " &
                                                 " , sii.pm_ins_car_id 			                    pri_pm_ins_car_id  " &
                                                 " , sii.policy_number 			                    policy_number  " &
                                                 " , g.grp_id  " &
                                                 " , s.stu_id  " &
                                                 " , apa.authorization_number " &
                                                 " , apa.effective_date " &
                                                 " , apa.termination_date" &
                                             " FROM " &
                                                 " ads_pre_auths                    apa " &
                                                 " JOIN student_insurance_info      sii      ON ( sii.policy_number = apa.policy_number AND sii.stu_id = apa.stu_id ) " &
                                                 " JOIN students        		    s        ON ( s.stu_id = apa.stu_id ) " &
                                                 " JOIN groups            		    g        ON ( g.grp_id = s.grp_id ) " &
                                                 " JOIN group_amd_billing_info      gabi     ON ( g.grp_id = gabi.grp_id ) " &
                                                 " LEFT JOIN insurance_carriers     ic       ON ( ic.ins_car_id = sii.ins_car_id ) " &
                                                 " LEFT JOIN pm_insurance_carriers  pic      ON ( pic.pm_ins_car_id = sii.pm_ins_car_id AND gabi.bill_through_amd_flag = 'N' ) " &
                                             " WHERE " &
                                                    " apa.status = 'APPROVED' " &
                                                    whereCond &
                                " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper &
                          " ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            con.Open()
            cmd = New OracleCommand(query, con)
            daMngPreAuth.SelectCommand = cmd
            daMngPreAuth.Fill(dsMngPreAuth)

            For Each drPreAuths As DataRow In dsMngPreAuth.Tables(0).Rows
                l_PreAuths = New PreAuths
                l_PreAuths.ads_pre_auth_id = drPreAuths("ads_pre_auth_id").ToString
                l_PreAuths.schoolname = drPreAuths("schoolname").ToString
                l_PreAuths.PriCarrierName = drPreAuths("PriCarrierName").ToString
                l_PreAuths.car_address_1 = drPreAuths("car_address_1").ToString
                l_PreAuths.car_address_2 = drPreAuths("car_address_2").ToString
                l_PreAuths.car_city = drPreAuths("car_city").ToString
                l_PreAuths.car_state = drPreAuths("car_state").ToString
                l_PreAuths.car_zip = drPreAuths("car_zip").ToString
                l_PreAuths.priinsid = drPreAuths("priinsid").ToString
                l_PreAuths.pri_pm_ins_car_id = drPreAuths("pri_pm_ins_car_id").ToString
                l_PreAuths.policy_number = drPreAuths("policy_number").ToString
                l_PreAuths.stu_id = drPreAuths("stu_id").ToString
                l_PreAuths.authorization_number = drPreAuths("authorization_number").ToString
                If drPreAuths("effective_date").ToString <> "" Then
                    l_PreAuths.effective_date = Format(drPreAuths("effective_date"), "MM-dd-yyyy")
                End If
                If drPreAuths("termination_date").ToString <> "" Then
                    l_PreAuths.termination_date = Format(drPreAuths("termination_date"), "MM-dd-yyyy")
                End If
                l_PreAuths.grp_id = drPreAuths("grp_id").ToString
                l_PreAuths.RowCount = drPreAuths("RowCount").ToString
                l_PreAuths.ErrMsg = "SUCCESS"
                PreAuthsList.Add(l_PreAuths)
            Next

        Catch ex As Exception
            l_PreAuths = New PreAuths
            l_PreAuths.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PreAuthsList.Add(l_PreAuths)
        Finally
            daMngPreAuth.Dispose()
            dsMngPreAuth.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return PreAuthsList
    End Function
    Public Class PreAuths
        Private _ads_pre_auth_id As String
        Private _schoolname As String
        Private _PriCarrierName As String
        Private _car_address_1 As String
        Private _car_address_2 As String
        Private _car_city As String
        Private _car_state As String
        Private _car_zip As String
        Private _stu_id As String
        Private _grp_id As String
        Private _priinsid As String
        Private _pri_ins_car_id As String
        Private _pri_pm_ins_car_id As String
        Private _policy_number As String
        Private _authorization_number As String
        Private _effective_date As String
        Private _termination_date As String
        Private _RowCount As Int32
        Private _ErrMsg As String

        Public Property ads_pre_auth_id As String
            Get
                Return Me._ads_pre_auth_id
            End Get
            Set(ByVal value As String)
                If Me._ads_pre_auth_id <> value Then
                    Me._ads_pre_auth_id = value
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

        Public Property pri_ins_car_id As String
            Get
                Return Me._pri_ins_car_id
            End Get
            Set(ByVal value As String)
                If Me._pri_ins_car_id <> value Then
                    Me._pri_ins_car_id = value
                End If
            End Set
        End Property

        Public Property pri_pm_ins_car_id As String
            Get
                Return Me._pri_pm_ins_car_id
            End Get
            Set(ByVal value As String)
                If Me._pri_pm_ins_car_id <> value Then
                    Me._pri_pm_ins_car_id = value
                End If
            End Set
        End Property

        Public Property policy_number As String
            Get
                Return Me._policy_number
            End Get
            Set(ByVal value As String)
                If Me._policy_number <> value Then
                    Me._policy_number = value
                End If
            End Set
        End Property

        Public Property authorization_number As String
            Get
                Return Me._authorization_number
            End Get
            Set(ByVal value As String)
                If Me._authorization_number <> value Then
                    Me._authorization_number = value
                End If
            End Set
        End Property

        Public Property effective_date As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property termination_date As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetInjuries(ByVal pageIndex As Int16, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.List(Of Injuries)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daInjuries As New OracleDataAdapter
        Dim dsInjuries As New DataSet()
        Dim l_sortExpression As String
        Dim query As String
        Dim InjuryList As New System.Collections.Generic.List(Of Injuries)
        Dim l_Injuries As New Injuries
        Dim fromRecNo, toRecNo As Integer
        Dim wherCond As String = ""

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Injuries = New Injuries
            l_Injuries.ErrMsg = "Session Expired"
            InjuryList.Add(l_Injuries)
            Return InjuryList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY injuryId" & ""
        End If

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9

        Try
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() InjCount" &
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                                " SELECT " &
                                                    " grp.grp_id " &
                                                    " , stu.student_id " &
                                                    " , stu.stu_id " &
                                                    " , grp.grp_num " &
                                                    " , grp.name " &
                                                    " , ii.inj_inc_id			       		            InjuryID " &
                                                    " , ii.injury_date                             		InjuryDate  " &
                                                    " , ss.description                                  Sport " &
                                                    " , ( " &
                                                        " SELECT " &
                                                            " pty.name || ', ' || pty.first_name " &
                                                        " FROM " &
                                                            " parties 	pty " &
                                                        " WHERE " &
                                                            " pty.pty_id = stu.pty_id " &
                                                    " )						                            StudentName " &
                                                    " , pty.name                                        LastName " &
                                                    " , pty.first_name                                  FirstName" &
                                                    " , ba.description 					                BodyArea " &
                                                    " , bp.description 					                BodyPart " &
                                                    " , ii.injury_side                                  InjurySide " &
                                                    " , ii.status                                       InjuryStatus " &
                                                    " , ps.description 					                PlayStatus " &
                                                " FROM " &
                                                    " groups 			            grp " &
                                                    " JOIN students	 	            stu  ON ( stu.grp_id = grp.grp_id ) " &
                                                    " JOIN group_amd_billing_info   gabi ON ( gabi.grp_id = grp.grp_id ) " &
                                                    " JOIN parties		            pty	 ON ( pty.pty_id = stu.pty_id ) " &
                                                    " JOIN injury_incidents 	    ii 	 ON ( ii.stu_id = stu.stu_id ) " &
                                                    " JOIN student_sports           ss   ON ( ss.sport_id = ii.sport_id ) " &
                                                    " JOIN body_areas               ba   ON ( ba.body_area_id = ii.body_area_id ) " &
                                                    " JOIN body_parts               bp   ON ( bp.body_part_id = ii.body_part_id ) " &
                                                    " JOIN play_status              ps   ON ( ps.play_stat_id = ii.play_stat_id ) " &
                                                " WHERE " &
                                                    " gabi.pre_auth_start_date <= ii.injury_date " &
                                        " ) q WHERE  1 = 1 " & filterExpression &
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daInjuries.SelectCommand = cmd
            daInjuries.Fill(dsInjuries)

            For Each drInjuries As DataRow In dsInjuries.Tables(0).Rows
                l_Injuries = New Injuries
                l_Injuries.GrpID = drInjuries("grp_id").ToString
                l_Injuries.StudentID = drInjuries("student_id").ToString
                l_Injuries.StuID = drInjuries("stu_id").ToString
                l_Injuries.GrpNum = drInjuries("grp_num").ToString
                l_Injuries.GrpName = drInjuries("name").ToString
                l_Injuries.InjuryID = drInjuries("InjuryID").ToString
                l_Injuries.InjuryDate = Format(drInjuries("InjuryDate"), "MM-dd-yyyy").ToString
                l_Injuries.Sport = drInjuries("Sport").ToString
                l_Injuries.StudentName = drInjuries("StudentName").ToString
                l_Injuries.LastName = drInjuries("LastName").ToString
                l_Injuries.FirstName = drInjuries("FirstName".ToString)
                l_Injuries.BodyArea = drInjuries("BodyArea").ToString
                l_Injuries.BodyPart = drInjuries("BodyPart").ToString
                l_Injuries.InjurySide = drInjuries("InjurySide").ToString
                l_Injuries.InjuryStatus = drInjuries("InjuryStatus").ToString
                l_Injuries.PlayStatus = drInjuries("PlayStatus").ToString
                l_Injuries.RowCount = drInjuries("InjCount").ToString
                l_Injuries.ErrMsg = "SUCCESS"
                InjuryList.Add(l_Injuries)
            Next

        Catch ex As Exception
            l_Injuries = New Injuries
            l_Injuries.ErrMsg = ex.Message.ToString.Replace("""", "'")
            InjuryList.Add(l_Injuries)
        Finally
            dsInjuries.Clear()
            daInjuries.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return InjuryList
    End Function
    Public Class Injuries
        Private _grpID As String
        Private _studentID As String
        Private _stuID As String
        Private _grpNum As String
        Private _grpName As String
        Private _injuryID As String
        Private _injuryDate As String
        Private _sport As String
        Private _studentName As String
        Private _lastName As String
        Private _firstName As String
        Private _bodyArea As String
        Private _bodyPart As String
        Private _injurySide As String
        Private _injuryStatus As String
        Private _playStatus As String
        Private _rowCount As String
        Private _errMsg As String

        Public Property GrpID As String
            Get
                Return _grpID
            End Get
            Set(ByVal value As String)
                If Me._grpID <> value Then
                    Me._grpID = value
                End If
            End Set
        End Property

        Public Property StudentID As String
            Get
                Return _studentID
            End Get
            Set(ByVal value As String)
                If Me._studentID <> value Then
                    Me._studentID = value
                End If
            End Set
        End Property

        Public Property StuID As String
            Get
                Return _stuID
            End Get
            Set(ByVal value As String)
                If Me._stuID <> value Then
                    Me._stuID = value
                End If
            End Set
        End Property

        Public Property GrpNum As String
            Get
                Return _grpNum
            End Get
            Set(ByVal value As String)
                If Me._grpNum <> value Then
                    Me._grpNum = value
                End If
            End Set
        End Property

        Public Property GrpName As String
            Get
                Return _grpName
            End Get
            Set(ByVal value As String)
                If Me._grpName <> value Then
                    Me._grpName = value
                End If
            End Set
        End Property

        Public Property InjuryID As String
            Get
                Return _injuryID
            End Get
            Set(ByVal value As String)
                If Me._injuryID <> value Then
                    Me._injuryID = value
                End If
            End Set
        End Property

        Public Property InjuryDate As String
            Get
                Return _injuryDate
            End Get
            Set(ByVal value As String)
                If Me._injuryDate <> value Then
                    Me._injuryDate = value
                End If
            End Set
        End Property

        Public Property Sport As String
            Get
                Return _sport
            End Get
            Set(ByVal value As String)
                If Me._sport <> value Then
                    Me._sport = value
                End If
            End Set
        End Property

        Public Property StudentName As String
            Get
                Return _studentName
            End Get
            Set(ByVal value As String)
                If Me._studentName <> value Then
                    Me._studentName = value
                End If
            End Set
        End Property

        Public Property LastName As String
            Get
                Return _lastName
            End Get
            Set(ByVal value As String)
                If Me._lastName <> value Then
                    Me._lastName = value
                End If
            End Set
        End Property

        Public Property FirstName As String
            Get
                Return _firstName
            End Get
            Set(ByVal value As String)
                If Me._firstName <> value Then
                    Me._firstName = value
                End If
            End Set
        End Property

        Public Property BodyArea As String
            Get
                Return _bodyArea
            End Get
            Set(ByVal value As String)
                If Me._bodyArea <> value Then
                    Me._bodyArea = value
                End If
            End Set
        End Property

        Public Property BodyPart As String
            Get
                Return _bodyPart
            End Get
            Set(ByVal value As String)
                If Me._bodyPart <> value Then
                    Me._bodyPart = value
                End If
            End Set
        End Property

        Public Property InjurySide As String
            Get
                Return _injurySide
            End Get
            Set(ByVal value As String)
                If Me._injurySide <> value Then
                    Me._injurySide = value
                End If
            End Set
        End Property

        Public Property InjuryStatus As String
            Get
                Return _injuryStatus
            End Get
            Set(ByVal value As String)
                If Me._injuryStatus <> value Then
                    Me._injuryStatus = value
                End If
            End Set
        End Property

        Public Property PlayStatus As String
            Get
                Return _playStatus
            End Get
            Set(ByVal value As String)
                If Me._playStatus <> value Then
                    Me._playStatus = value
                End If
            End Set
        End Property

        Public Property RowCount As String
            Get
                Return _rowCount
            End Get
            Set(ByVal value As String)
                If Me._rowCount <> value Then
                    Me._rowCount = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( g.grp_num LIKE '{0}' OR g.name LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                                " g.grp_id " &
                                " , g.grp_num " &
                                " , g.name " &
                    " FROM " &
                                " groups g " &
                    " WHERE " &
                                EnterKeyCond &
                               " AND g.school_flag = 'Y' " &
                      " ORDER BY " &
                                " g.grp_num "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGrps As New OracleDataAdapter(cmd)
            Dim dtGrps As New DataTable()
            Try
                con.Open()
                daGrps.Fill(dtGrps)
                For Each dtRow As DataRow In dtGrps.Rows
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
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtGrps.Dispose()
                daGrps.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetStudents(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_ConnStr As New ConnString
        Dim query As String
        Dim matchStr As String = ""

        If context("matchStr").ToString <> "" Then
            If Not context("matchStr").ToString = "" Then
                matchStr = context("matchStr").ToString.ToUpper & "%"

                query = " SELECT " &
                                    " vpss.stud_last_name || ', ' || vpss.stud_first_name || ' (' || vpss.student_id || ') ' name " &
                                    " , vpss.stu_id " &
                                    " , vpss.student_id " &
                        " FROM " &
                                    " vw_portal_select_stu vpss " &
                        " WHERE " &
                                    " vpss.grp_id = " & context("GrpID").ToString &
                                   "  AND " &
                                    " (vpss.stud_last_name LIKE '" & matchStr & "'" &
                                    "      OR vpss.student_id LIKE '" & matchStr & "'" &
                                    "      OR vpss.stud_first_name LIKE '" & matchStr & "')" &
                        " ORDER BY " &
                                    " 1 "
            End If

            Dim con As New OracleConnection
            con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)()
                con.Open()
                daStud.Fill(dtStud)

                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("name").ToString()
                    itemData.Value = dtRow("stu_id").ToString()
                    itemData.Attributes("student_id") = dtRow("student_id").ToString()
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
    Public Sub CloseAction(ByVal result As String)
        If result = "CLOSE" Then
            hfBind.Value = "Y"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "script", String.Format("<script type = 'text/javascript'> $find('{0}').close(); </script>", rwMngInsurance.ClientID), False)
        End If
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
