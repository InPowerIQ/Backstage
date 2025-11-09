'=====================================================================================
'' Purpose : injury Pre Auth Queue

''   Who                    When                    What  
'' ----------              -----------             -------
'' Jeyashree               10-Sep-2015             Initial
''
'' Balkis                  17-Sep-2015             Modified sdsPreAuthQueue and sdsOrgUsr
''
'' Jeyashree               18-Sep-2015             Modified sdsPreAuthQueue query, added filter, added injury details button
''
'' Balkis                  21-Sep-2015             Modified sdsPreAuthQueue and add injury date as additonal parameter for ucPreAuthCueCard user control.            
''
'' Jeyashree               22-Sep-2015             Removed Show Check box,  
''                                                 Added distribute button, Added forward to option
''
'' Jeyashree               22-Sep-2015             Added User Drop Down and changed sdsPreAuthQueue query
''
'' Jeyashree               23-Sep-2015             Removed ShowAccMngrItem function and showed alert using CheckAccMgrUser function
''                                                 Showed confirm message while clicking forward to
''
'' Balkis                  23-Sep-2015             Order By for sdsPreAuthQueue, Remove gerLoginUserID function.
''
'' Jeyashree               24-Sep-2015             Added close action to close insurance
''
'' Jeyashree               24-Sep-2015             Added rcbSDesc_OnClientKeyPressing for drop down
''
'' Balkis                  24-Sep-2015             Modified sdsUserFilter Datasource's Query.
''
'' Balkis                  24-Sep-2015             Added Export To Excel Option.        
''
'' Jeyashree               25-Sep-2015             Changed distribute and forward to procedure 
''
'' Vigneshwari             25-Sep-2015             Added billing options
''
'' Jeyashree               02-Oct-2015             Row Select Option is done
''
'' Prasanna                09-Oct-2015             Added Page_Unload Event  
''
'' Jeyashree               09-Oct-2015             Export with Manager Reminder Option
''
'' Jeyashree               29-Oct-2015             Added filter for showing followup records
''
'' Jeyashree               13-Nov-2015             Delete flag = 'N' records alone shown for InsuranceDetails.
''
'' Vigneshwari             02-Dec-2015             Added Carrier Address columns
''
'' Jaiyanthi               17-Feb-2016             Query Changed in sdsPreAuthQueue,for getting Carrier Name
''
'' Jeyashree               26-Feb-2016             Changed size of error message parameter.
''
'' Jeyashree               04-Apr-2016             Changed query to respect ADS Bill Pay Method. 
''
'' Jeyashree               07-Apr-2016             Changed query to respect pre auth flag  
''
'' R.MANOHARAN             15-Sep-2016             Added New record status NO INS MAPPING in sdsPreAuthQueue
''                                                  and added style sheet link BackStage_CommonStyles.css
''
'' Sridevi K R             08-Nov-2016            Removed ads_biling_method where condtion in sdsPreAuthQueue
''
'' Poorna K                10-Nov-2017            Client side conversion.
''
'' P.Rajaganapathy,                               Modified Queries for PreAuth Changes.
'' K.Jusmitha              25-Dec-2018            Modified Queries for PreAuth Changes.
''                                                Added F8 Option, New column(Policy Number),Query Change In GetUsers,GetPreAuthQueue. 
'' 
'' P.RajaGanapathy        18-Feb-2019             Added Fax,Mail and Attachments option.
''
'' P.RajaGanapathy        09-Apr-2019             Added Report calling function for Outstanding_Pre_Auth report.
''
'' Poorna K               09-Dec-2019             Save attachments for each response.
''
'' Poorna K               19-Dec-2019             Removed Ajax for rbSave to fix downloading PDF in Preview click.
''
'' Poorna K               09-Apr-2020             Changed the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                                To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
'=========================================================================================================================================================
Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports System.Web.Services
Imports Telerik.Web.UI.GridExcelBuilder
Imports System.Collections.Generic
Imports ReportsWS

Partial Class PM_InjPreAuthQueueNew
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim wsBackStage As New wsBackStage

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
            query = " SELECT " &
                        " ou.username username " &
                        " , ou.org_usr_id " &
                    " FROM " &
                        " organization_users ou " &
                    " WHERE " &
                        " ou.username = '" & context("username").ToString() & "' " &
                        " OR ou.org_usr_id IN (" &
                                            " SELECT " &
                                                 " ou.org_usr_id  " &
                                             " FROM " &
                                                 " organization_users		    ou " &
                                                 " JOIN ads_pre_auth_queue_txns	apaqt	ON	( apaqt.pre_auth_org_usr_id = ou.org_usr_id ) " &
                                                 " JOIN injury_incidents		ii	    ON	( ii.inj_inc_id = apaqt.inj_inc_id ) " &
                                                 " JOIN students			    s	    ON	( s.stu_id = ii.stu_id ) " &
                                                 " JOIN groups			        g	    ON	( g.grp_id = s.grp_id ) " &
                                                 " JOIN group_amd_billing_info	gabi	ON	( g.grp_id = gabi.grp_id ) " &
                                                 " JOIN student_insurance_info	sii	    ON	( sii.stu_ins_info_id = apaqt.stu_ins_info_id ) " &
                                             " WHERE " &
                                                 " ( " &
                                                     " ( 'N' = '" & context("cbShowFollowUp") & "'  AND NVL( apaqt.pre_auth_followup_date, TRUNC(SYSDATE)) <= TRUNC(SYSDATE)  ) " &
                                                     " OR '" &
                                                     context("cbShowFollowUp") & "' = 'Y' " &
                                                 " ) " &
                                                 " AND apaqt.ads_pre_auth_id IS NULL " &
                                                 " AND " &
                                                 "    ( " &
                                                 "          apaqt.curr_res_typ_id IS NULL" &
                                                 "          OR " &
                                                 " apaqt.curr_res_typ_id IS NOT NULL And apaqt.curr_res_typ_id  IN ( SELECT res_typ_id FROM response_types WHERE res_typ_code  IN ('FOLLOWUP', 'MED_REC') ) " &
                                                 "    ) " &
                                                 " AND apaqt.pre_auth_req_flag = 'Y' " &
                                                 " AND ii.pre_auth_req_flag = 'Y' " &
                                                 " AND sii.pre_auth_req_flag = 'Y' " &
                                                 " AND gabi.pre_auth_start_date <= ii.injury_date " &
                                    " ) " &
                    " ORDER BY " &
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

    <WebMethod(EnableSession:=True)>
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


        query = " SELECT * FROM ( " &
                                  " SELECT " &
                                           " q.* " &
                                           " , COUNT(*) OVER() RowCount " &
                                               " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                               " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                " FROM ( " &
                                         " SELECT   " &
                                                    "  ii.injury_date 				                    injurydate    " &
                                                    " , ou.org_usr_id  " &
                                                    " , ou.username				                        Owner   " &
                                                    " , pty.name || ', ' || pty.first_name		        studentname   " &
                                                    " , g.name					                        schoolname   " &
                                                    " , NVL(pic.vivature_payer_desc, ic.carrier_name)	PriCarrierName    " &
                                                    " , NVL(pic.address_1, ic.address_1)		        car_address_1  " &
                                                    " , NVL(pic.address_2, ic.address_2)		        car_address_2   " &
                                                    " , NVL(pic.city, ic.city)		        	        car_city     " &
                                                    " , NVL(pic.addr_state, ic.state)		            car_state    " &
                                                    " , NVL(pic.zip, ic.zip)		            	    car_zip  " &
                                                    " , apaqt.pre_auth_req_flag			                inj_pre_auth_req_flag    " &
                                                    " , apaqt.pre_auth_org_usr_id  " &
                                                    " , ii.inj_inc_id 			           	            injuryid   " &
                                                    " , sii.stu_ins_info_id			                    priinsid    " &
                                                    " , sii.ins_car_id			           	            pri_ins_car_id    " &
                                                    " , sii.pm_ins_car_id 			                    pripminscarid   " &
                                                    " , sii.policy_number 			                    policy_number    " &
                                                    " , gabi.bill_through_amd_flag   " &
                                                    " , apaqt.pre_auth_req_flag                   		PreAuthFlag    " &
                                                    " , apaqt.ads_pre_aut_que_txn_id                    adspreautquetxnid    " &
                                                    " , CASE  " &
                                                     " WHEN apaqt.pre_auth_followup_date IS NOT NULL THEN " &
                                                        " DECODE(apaqt.renew_flag, 'Y' " &
                                                        "  , 'RENEW - FOLLOW UP ON ' || TO_CHAR(apaqt.pre_auth_followup_date, 'MM-DD-YYYY') " &
                                                        "  , 'NEW - FOLLOW UP ON ' || TO_CHAR(apaqt.pre_auth_followup_date, 'MM-DD-YYYY' ) " &
                                                        "  ) " &
                                                            " WHEN apaqt.pre_auth_followup_date IS NULL THEN " &
                                                            " DECODE(apaqt.renew_flag, 'Y', 'RENEW', 'NEW')   " &
                                                            " ELSE " &
                                                            " NULL " &
                                                                    " END                               record_status  " &
                                                 "    , apaqt.pre_auth_followup_date preAuthFollowDate    " &
                                                 "    , g.grp_id    " &
                                                 "    , s.stu_id    " &
                                              " FROM   " &
                                                  " organization_users		          ou   " &
                                                  " JOIN ads_pre_auth_queue_txns	  apaqt	    ON	( apaqt.pre_auth_org_usr_id = ou.org_usr_id )   " &
                                                  " JOIN injury_incidents		      ii	    ON	( ii.inj_inc_id = apaqt.inj_inc_id )   " &
                                                  " JOIN students			          s	        ON	( s.stu_id = ii.stu_id )   " &
                                                  " JOIN parties			          pty 	    ON	( pty.pty_id = s.pty_id )   " &
                                                  " JOIN groups			              g	        ON	( g.grp_id = s.grp_id )   " &
                                                  " JOIN group_amd_billing_info	      gabi	    ON	( g.grp_id = gabi.grp_id )   " &
                                                  " JOIN student_insurance_info	      sii	    ON	( sii.stu_ins_info_id = apaqt.stu_ins_info_id )   " &
                                                  " LEFT JOIN insurance_carriers	  ic	    ON	( ic.ins_car_id = sii.ins_car_id  )   " &
                                                  " LEFT JOIN pm_insurance_carriers   pic 	    ON	( pic.pm_ins_car_id = sii.pm_ins_car_id AND gabi.bill_through_amd_flag = 'N' )   " &
                                             "  WHERE   " &
                                                  " ( ou.org_usr_id = " & userID & " OR " & userID & " = 0 )   " &
                                                  "  AND   " &
                                                  "  (     " &
                                                           "   ( 'N' = '" & cbShowFollowUpFlag & "'  AND NVL( apaqt.pre_auth_followup_date, TRUNC(SYSDATE)) <= TRUNC(SYSDATE)  )   " &
                                                           "   OR '" &
                                                       cbShowFollowUpFlag & " ' = 'Y'   " &
                                                 "  )   " &
                                                 " AND apaqt.ads_pre_auth_id IS NULL " &
                                                 " AND (  " &
                                                    "  apaqt.curr_res_typ_id IS NULL " &
                                                     " OR  " &
                                                     " apaqt.curr_res_typ_id IS NOT NULL And apaqt.curr_res_typ_id  IN ( SELECT res_typ_id FROM response_types WHERE res_typ_code  IN ('FOLLOWUP', 'MED_REC') ) " &
                                                   " ) " &
                                                    " AND apaqt.pre_auth_req_flag = 'Y'   " &
                                                    " AND ii.pre_auth_req_flag = 'Y'   " &
                                                    " AND sii.pre_auth_req_flag = 'Y'   " &
                                                    " AND gabi.pre_auth_start_date <= ii.injury_date  " &
                                                 " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper &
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
                l_InjPreAuth.adspreautquetxnid = drRecBatch("adspreautquetxnid").ToString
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
                l_InjPreAuth.pripminscarid = drRecBatch("pripminscarid").ToString
                l_InjPreAuth.preAuthFollowDate = drRecBatch("preAuthFollowDate").ToString
                l_InjPreAuth.policy_number = drRecBatch("policy_number").ToString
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
        Private _adspreautquetxnid As String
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
        Private _pripminscarid As String
        Private _policy_number As String
        Private _preAuthFollowDate As String
        Private _RowCount As Int32
        Private _ErrMsg As String
        Public Property pripminscarid As String
            Get
                Return Me._pripminscarid
            End Get
            Set(ByVal value As String)
                If Me._pripminscarid <> value Then
                    Me._pripminscarid = value
                End If
            End Set
        End Property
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
        Public Property adspreautquetxnid As String
            Get
                Return Me._adspreautquetxnid
            End Get
            Set(ByVal value As String)
                If Me._adspreautquetxnid <> value Then
                    Me._adspreautquetxnid = value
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
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)
            Cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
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

    <WebMethod(EnableSession:=True)>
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

            query = " SELECT DISTINCT " &
                             " g.grp_num || ' (' || g.name || ') '  grpName " &
                             " , g.grp_id " &
                             " , g.grp_num " &
                             " , g.name " &
                             " , g.amd_office_key " &
                             " , g.aca_report_basis" &
                    " FROM " &
                             " ads_pre_auth_queue_txns      apaqt" &
                             " JOIN injury_incidents	    ii      ON  ( ii.inj_inc_id = apaqt.inj_inc_id ) " &
                             " JOIN students			    s	    ON	( ii.stu_id = s.stu_id ) " &
                             " JOIN groups			        g	    ON	( s.grp_id = g.grp_id ) " &
                             " JOIN group_amd_billing_info	gabi	ON 	( g.grp_id = gabi.grp_id )	 " &
                    "WHERE " &
                             " ( apaqt.pre_auth_org_usr_id = " & HttpContext.Current.Session("org_usr_id") & " OR " & HttpContext.Current.Session("org_usr_id") & " = 0 ) " &
                             " AND NVL(apaqt.pre_auth_followup_date, TRUNC(SYSDATE)) <= TRUNC(SYSDATE) " &
                             " AND apaqt.pre_auth_req_flag = 'Y' " &
                             " AND " & EnterKeyCond &
                             " AND g.school_flag='Y'" &
                             " AND gabi.pre_auth_start_date <= ii.injury_date " &
                  " ORDER BY " &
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function UpdDistributeForwto(ByVal Ads_Pre_Aut_Que_Txn_Id As String, ByVal Acc_mgr_Distribute_flag As String, ByVal Org_usr_id As String) As String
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
            cmd.Parameters.Add("P_ADS_PRE_AUT_QUE_TXN_ID", OracleType.Number, 10).Value = IIf(Ads_Pre_Aut_Que_Txn_Id <> "", Ads_Pre_Aut_Que_Txn_Id, DBNull.Value)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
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
            hfBindCall.Value = "Y"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "script", String.Format("<script type = 'text/javascript'> $find('{0}').close(); </script>", rwInsurance.ClientID), False)
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunReportExcel(ByVal paramlist As String, ByVal reportname As String, ByVal destformat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportname, paramlist, destformat)
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfparam.Value)
    End Sub
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
