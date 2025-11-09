'=====================================================================================
'' Purpose : AR Queue Claim List

''   Who                    When                    What  
'' ----------              -----------             -------
'' Balkis                25-Sep-2017             Initial
''
'' Nandhinidevi          04-Jan-2018             Fixed the Paging Issuse
''
'' Nandhinidevi,        09-Jan-2018              Fixed the Issue in EmptyGrid and Increase PageSize.
''   Priyanka               
''
'' Kavitha              12-Jun-2018              Added new function GetAOBAttachment
'' 
'' Kavitha              06-Sep-2018              Retain the PageIndex after close the transaction.
''
'' Deepika G            02-Aug-2018              To add NUTRITION as application name for Nutrition Claims
''
'' M.Ushanandhini       07-Jan-2019              Added code for sending email while getting missing expression error 
''
'' M.Ushanandhini       09-Jan-2019              Added User RequestItems in School DropDown
''
'' M.Ushanandhini       09-Jan-2019              Added code for sending email subject with exception message in GetARQueue
''
'' M.Ushanandhini       17-Jan-2019              To check grp_id, org_usr_id not null condition in GetARQueue function
''
'' D.Pavithra           28-Jan-2019              Done calling trdx report to ReportsWs web service call
''
'' M.Ushanandhini       01-Feb-2019              Delete getPreAuthDetails function (related to PreAuthInfo icon) 
''
'' Deepika G            28-Jun-2019              Assigned empty value instead of ADS for the hfClaimSource in imgbtnInsurance_OnClientClick 
''                                                  and ucShowInsuranceInfo to show all the Billing Options.
'' Gowtham RK           06-Feb-2020              In GetARQueue function added INSURANCE NOT MAPPED for pricarriername column (CARRIER NAME IS NULL issue)
''
'' BalaBhuvana          09-Jan-2020              Added a new column in rgEdiClaimHistories and added a new function called ExportAttachment for PWk Attachment.
''
'' Poorna K             31-Mar-2020              Change the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                               To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''
'' Karthika R,          11-Dec-2020              Added hfDefaulttoTrdx hidden field for Rdf-Trdx conversion(hcfa_claim_paper)
'' Vijaya Vaishnavi J M
''
'' KKSri                13-Sep-2021             Removed Ashok Email id from the exception email list
''
'' Premalatha R         04-Aug-2022             Added Covid Claim Flag column in rgARQue grid
''
'==========================================================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports Telerik.Web.UI.GridExcelBuilder
Imports System.Collections.Generic
Imports System.IO
Imports Telerik.ReportViewer
Imports Telerik.Reporting
Imports Telerik.ReportViewer.WebForms

Partial Class PM_ARQueueNew
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim sdr As OracleDataReader
    Dim errmsg As OracleParameter
    Dim report As New wsBackStage
    Dim dtEdiInfo As New Data.DataTable
    Dim Report_file_name As New OracleParameter
    Dim Attachcon As New OracleConnection
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '   sdsARQueue.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        ' sdsGroups.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        'sdsUserFilter.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPreAuthQueue.asmx"))
        If Not Page.IsPostBack Then
            rgARQue.DataSource = String.Empty
            rgARQue.Rebind()
            'rcbUsers.DataBind()
            'rcbUsers.SelectedValue = Session("org_usr_id")
            'sdsARQueue.SelectParameters("P_USER_ID").DefaultValue = Session("org_usr_id")
            'sdsARQueue.SelectParameters("P_SHOW_FUTURE_FOLLOWUPS").DefaultValue = IIf(cbShowFollowUp.Checked, "Y", "N")
            'rgARQue.Rebind()

            TryCast(ucARQueueNew.FindControl("rwARQueueTxns").Controls(0).FindControl("rgClaimDetail"), RadGrid).DataSource = String.Empty
            TryCast(ucARQueueNew.FindControl("rwARQueueTxns").Controls(0).FindControl("rgClaimDetail"), RadGrid).Rebind()

            TryCast(ucARQueueNew.FindControl("rwARQueueTxns").Controls(0).FindControl("rwARHistory").Controls(0).FindControl("rgClmDetailHist"), RadGrid).DataSource = String.Empty
            TryCast(ucARQueueNew.FindControl("rwARQueueTxns").Controls(0).FindControl("rwARHistory").Controls(0).FindControl("rgClmDetailHist"), RadGrid).Rebind()

            TryCast(ucARQueueNew.FindControl("rwARQueueTxns").Controls(0).FindControl("rwEdiClaimHistories").Controls(0).FindControl("rgEdiClaimHistories"), RadGrid).DataSource = String.Empty
            TryCast(ucARQueueNew.FindControl("rwARQueueTxns").Controls(0).FindControl("rwEdiClaimHistories").Controls(0).FindControl("rgEdiClaimHistories"), RadGrid).Rebind()

            TryCast(ucARQueueNew.FindControl("rwPostedClaimDetails").Controls(0).FindControl("rgPostedClaimDetails"), RadGrid).DataSource = String.Empty
            TryCast(ucARQueueNew.FindControl("rwPostedClaimDetails").Controls(0).FindControl("rgPostedClaimDetails"), RadGrid).Rebind()

            TryCast(ucARQueueNew.FindControl("rwWebSiteAddress").Controls(0).FindControl("rgUrlWebsite"), RadGrid).DataSource = String.Empty
            TryCast(ucARQueueNew.FindControl("rwWebSiteAddress").Controls(0).FindControl("rgUrlWebsite"), RadGrid).Rebind()

        End If
        TryCast(ucARQueueNew.FindControl("hfDefaultToTrdx"), HiddenField).Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_connStr As New ConnString
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)

        Dim query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " & _
                            " g.name grp_name " & _
                            " , g.grp_id " & _
                " FROM " & _
                            "  groups g " & _
                 " WHERE " & _
                           " g.school_flag = 'Y' " & _
                  " ORDER BY " & _
                            " g.name "

        Dim con As New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("grp_name").ToString()
                itemData.Value = dtRow("grp_id").ToString()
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
            dt.Dispose()
            da.Dispose()
            con.Close()
        End Try


        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetUsers(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_connStr As New ConnString
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)

        Dim query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " & _
                            " ou.username User_Name " & _
                            " , ou.org_usr_id " & _
                " FROM " & _
                            " organization_users ou " & _
                " WHERE " & _
                         " ou.org_usr_id IN ( " & _
                                              " SELECT " & _
                                                        " t.org_usr_id " & _
                                              " FROM " & _
                                                        " pm_ar_queue_txns	t " & _
                                              " WHERE " & _
                                                        " t.ar_resp_id Is NULL " & _
                                               " AND t.system_closed_flag = 'N' " & _
                                      " ) " & _
                     " OR ou.username IN user " & _
                " ORDER BY " & _
                        " ou.username "

        Dim con As New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("User_Name").ToString()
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
            dt.Dispose()
            da.Dispose()
            con.Close()
        End Try


        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetARQueue(ByVal org_usr_id As String, ByVal grp_id As String, ByVal showFutrueFollowup As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal SortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ARQueue)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim ARQueue As New ARQueue
        Dim query As String = String.Empty
        Dim ARQueueList As New System.Collections.Generic.List(Of ARQueue)
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            ARQueue = New ARQueue
            ARQueue.ErrMsg = "Session Expired"
            ARQueueList.Add(ARQueue)
            Return ARQueueList
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        SortExpression = " ORDER BY " & If(SortExpression = String.Empty, "ar_age DESC,ar_balance DESC,ClaimCount DESC,studentname", SortExpression) & ",pm_ar_queue_txn_id"

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "Followup_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "MM-dd-yyyy")
                End If
            End If

            If expression.FieldName = "Category" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(Category)"
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        If grp_id <> "" And org_usr_id <> "" Then
            Try
                con.Open()

                query = " SELECT * FROM (" &
                                         " SELECT " &
                                                     " q.*  " &
                                                     " , Count(*) OVER() RowCount " &
                                                     " , ROW_NUMBER() OVER (" & SortExpression & ") rnum " &
                                                     " , SUM(q.ClaimCount) OVER ()  Clm_Cnt" &
                                                     " , SUM(q.ar_balance)  OVER ()  Tot_Ar_Bal" &
                                         " FROM ( " &
                                                     " SELECT " &
                                                             " ROUND(TRUNC(SYSDATE) - paqt.first_edi_sent_out_date)                                      ar_age " &
                                                             " , paqt.ar_balance " &
                                                             " , paqt.open_claims                                                                ClaimCount " &
                                                             " , pty.name || ' ' || pty.suffix || ', ' || pty.first_name || ' ' || pty.middle_initial                                           studentname " &
                                                             " , sii.stu_id  " &
                                                             " , g.name                                                                          schoolname " &
                                                             " , COALESCE(pic.vivature_payer_desc, ic.carrier_name, 'INSURANCE NOT MAPPED')		 pricarriername " &
                                                             " , TO_CHAR(paqt.followup_date, 'MM-dd-yyyy')                                       Followup_date  " &
                                                             " , DECODE(paqt.application_name, 'PM', 'HEALTH','ADS', " &
                                                             "  DECODE( paqt.nutrition_flag , 'N', 'ATHLETIC', 'NUTRITION') , paqt.application_name )               application_name " &
                                                             " , pac.description                                                                 Category " &
                                                             " , pac.Category_code                                                               Category_code " &
                                                             " , paqt.stu_ins_info_id  " &
                                                             " , ou.username                                                                     Owner " &
                                                             " , stu.grp_id " &
                                                             " , paqt.org_usr_id " &
                                                             " , paqt.pm_ar_cat_id " &
                                                             " , paqt.application_name                                                           claimsource " &
                                                             " , (SELECT count(a.att_id) FROM attachments a where a.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id ) att_count " &
                                                             " , paqt.UTAB_completed_flag                                                        usercompleteFlag " &
                                                             " , paqt.pm_ar_queue_txn_id " &
                                                             " , ROUND(TRUNC(SYSDATE) - paqt.followup_date)                                      Category_Age " &
                                                             " , (SELECT SUM(ar_balance) FROM pm_ar_queue_txns WHERE pm_Ar_queue_txn_id = paqt.pm_Ar_queue_txn_id ) sum_ar_bal " &
                                                             " , (SELECT SUM(open_claims) FROM pm_ar_queue_txns WHERE pm_Ar_queue_txn_id = paqt.pm_Ar_queue_txn_id ) sum_clm_cnt " &
                                                             " , paqt.covid_claim_flag " &
                                                     " FROM " &
                                                             " pm_ar_queue_txns paqt " &
                                                             " JOIN student_insurance_info           sii         ON      ( sii.stu_ins_info_id = paqt.stu_ins_info_id )  " &
                                                             " JOIN students                         stu         ON      ( stu.stu_id = sii.stu_id) " &
                                                             " JOIN pm_ar_categories                 pac         ON      ( pac.pm_ar_cat_id = paqt.pm_ar_cat_id) " &
                                                             " JOIN groups                           g           ON      ( stu.grp_id = g.grp_id ) " &
                                                             " JOIN organization_users               ou          ON      ( paqt.org_usr_id = ou.org_usr_id ) " &
                                                             " JOIN parties                          pty         ON      ( stu.pty_id = pty.pty_id ) " &
                                                             " LEFT JOIN insurance_carriers	        ic 		    ON	    ( sii.ins_car_id = ic.ins_car_id ) " &
                                                             " LEFT JOIN pm_insurance_carriers	    pic 	    ON	    ( sii.pm_ins_car_id = pic.pm_ins_car_id ) " &
                                                     " WHERE " &
                                                             " paqt.ar_resp_id IS NULL " &
                                                             " AND paqt.system_closed_flag = 'N' " &
                                                             " AND (paqt.org_usr_id = " & org_usr_id & " or 0 = " & org_usr_id & ")" &
                                                             " AND (stu.grp_id = " & grp_id & " or 0 = " & grp_id & ")" &
                                                             " AND " &
                                                             " ( " &
                                                                     " ( '" & showFutrueFollowup & "' = 'N' AND paqt.followup_date <= TRUNC(SYSDATE)) " &
                                                                     " OR " &
                                                                     "'" & showFutrueFollowup & "' = 'Y' " &
                                                             " ) " &
                                                 ") q WHERE 1 = 1" & l_filterExpression.ToUpper &
                                         " )  WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

                cmd = New OracleCommand(query, con)
                da.SelectCommand = cmd
                da.Fill(ds)

                For Each dr As DataRow In ds.Tables(0).Rows
                    ARQueue = New ARQueue
                    If dr("ar_age").ToString = "" Then
                        ARQueue.AR_Age = " "
                    Else
                        ARQueue.AR_Age = dr("ar_age")
                    End If

                    ARQueue.AR_Balance = String.Format("{0:n2}", dr("ar_balance"))
                    ARQueue.ClaimCount = dr("ClaimCount").ToString
                    ARQueue.covid_claim_flag = dr("covid_claim_flag").ToString
                    ARQueue.studentname = dr("studentname").ToString
                    ARQueue.stu_id = dr("stu_id").ToString
                    ARQueue.schoolname = dr("schoolname").ToString
                    ARQueue.pricarriername = dr("pricarriername").ToString
                    ARQueue.Followup_date = dr("Followup_date").ToString
                    ARQueue.application_name = dr("application_name").ToString
                    ARQueue.Category = dr("Category").ToString
                    ARQueue.Category_code = dr("Category_code").ToString
                    ARQueue.stu_ins_info_id = dr("stu_ins_info_id").ToString
                    ARQueue.Owner = dr("Owner").ToString
                    ARQueue.grp_id = dr("grp_id").ToString
                    ARQueue.org_usr_id = dr("org_usr_id").ToString
                    ARQueue.pm_ar_cat_id = dr("pm_ar_cat_id").ToString
                    ARQueue.claimsource = dr("claimsource").ToString
                    ARQueue.att_count = dr("att_count").ToString
                    ARQueue.UTAB_completed_flag = dr("usercompleteFlag").ToString
                    ARQueue.pm_ar_queue_txn_id = dr("pm_ar_queue_txn_id").ToString
                    ARQueue.Category_Age = dr("Category_Age").ToString
                    ARQueue.RowCount = dr("RowCount").ToString
                    ARQueue.Clm_Cnt = dr("Clm_Cnt").ToString
                    ARQueue.Tot_Ar_Bal = String.Format("{0:n2}", dr("Tot_Ar_Bal"))
                    ARQueue.ErrMsg = "SUCCESS"
                    ARQueueList.Add(ARQueue)
                Next
            Catch ex As Exception
                ARQueue = New ARQueue
                ARQueue.ErrMsg = ex.Message.Replace("""", "'")
                ARQueueList.Add(ARQueue)
                cmd = New OracleCommand("ecs_pkg.ecs_email", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_SENDER", OracleType.VarChar, 45).Value = "no_reply@inpoweriq.com"
                cmd.Parameters.Add("P_RECIPIENT", OracleType.VarChar, 250).Value = "ContactPerson@inpoweriq.com"
                cmd.Parameters.Add("P_SUBJECT", OracleType.VarChar, 520).Value = "AR Queue - " + ex.Message.Replace("""", "'") + " - User Name: " + HttpContext.Current.Session("UserName") + " & DateTime: " + Format(Date.Now, "MM-dd-yyyy hh:mm:ss tt")
                cmd.Parameters.Add("P_MSG", OracleType.Clob).Value = query
                cmd.ExecuteNonQuery()
            Finally
                ds.Clear()
                da.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        Else
            ARQueue = New ARQueue
            ARQueue.ErrMsg = IIf(grp_id = "", "Please select School", "Please select User")
            ARQueueList.Add(ARQueue)
            Return ARQueueList
        End If
        Return ARQueueList
    End Function

    Public Class ARQueue
        Private _AR_Age As String
        Private _Covid_Claim_Flag As String
        Private _AR_Balance As String
        Private _ClaimCount As String
        Private _studentname As String
        Private _stu_id As String
        Private _schoolname As String
        Private _pricarriername As String
        Private _Followup_date As String
        Private _application_name As String
        Private _Category As String
        Private _Category_code As String
        Private _stu_ins_info_id As String
        Private _Owner As String
        Private _grp_id As String
        Private _org_usr_id As String
        Private _pm_ar_cat_id As String
        Private _claimsource As String
        Private _att_count As String
        Private _usercompleteFlag As String
        Private _UTAB_completed_flag As String
        Private _RowCount As String
        Private _pm_ar_queue_txn_id As String
        Private _Category_Age As String
        Private _Clm_Cnt As String
        Private _Tot_Ar_Bal As String
        Private _ErrMsg As String

        Public Property covid_claim_flag As String
            Get
                Return _Covid_Claim_Flag
            End Get
            Set(ByVal value As String)
                If Me._Covid_Claim_Flag <> value Then
                    Me._Covid_Claim_Flag = value
                End If
            End Set
        End Property
        Public Property AR_Age As String
            Get
                Return _AR_Age
            End Get
            Set(ByVal value As String)
                If Me._AR_Age <> value Then
                    Me._AR_Age = value
                End If
            End Set
        End Property
        Public Property AR_Balance As String
            Get
                Return _AR_Balance
            End Get
            Set(ByVal value As String)
                If Me._AR_Balance <> value Then
                    Me._AR_Balance = value
                End If
            End Set
        End Property

        Public Property ClaimCount As String
            Get
                Return _ClaimCount
            End Get
            Set(ByVal value As String)
                If Me._ClaimCount <> value Then
                    Me._ClaimCount = value
                End If
            End Set
        End Property

        Public Property studentname As String
            Get
                Return _studentname
            End Get
            Set(ByVal value As String)
                If Me._studentname <> value Then
                    Me._studentname = value
                End If
            End Set
        End Property

        Public Property stu_id As String
            Get
                Return _stu_id
            End Get
            Set(ByVal value As String)
                If Me._stu_id <> value Then
                    Me._stu_id = value
                End If
            End Set
        End Property

        Public Property schoolname As String
            Get
                Return _schoolname
            End Get
            Set(ByVal value As String)
                If Me._schoolname <> value Then
                    Me._schoolname = value
                End If
            End Set
        End Property

        Public Property pricarriername As String
            Get
                Return _pricarriername
            End Get
            Set(ByVal value As String)
                If Me._pricarriername <> value Then
                    Me._pricarriername = value
                End If
            End Set
        End Property

        Public Property Followup_date As String
            Get
                Return _Followup_date
            End Get
            Set(ByVal value As String)
                If Me._Followup_date <> value Then
                    Me._Followup_date = value
                End If
            End Set
        End Property

        Public Property application_name As String
            Get
                Return _application_name
            End Get
            Set(ByVal value As String)
                If Me._application_name <> value Then
                    Me._application_name = value
                End If
            End Set
        End Property

        Public Property Category As String
            Get
                Return _Category
            End Get
            Set(ByVal value As String)
                If Me._Category <> value Then
                    Me._Category = value
                End If
            End Set
        End Property

        Public Property Category_code As String
            Get
                Return _Category_code
            End Get
            Set(ByVal value As String)
                If Me._Category_code <> value Then
                    Me._Category_code = value
                End If
            End Set
        End Property

        Public Property stu_ins_info_id As String
            Get
                Return _stu_ins_info_id
            End Get
            Set(ByVal value As String)
                If Me._stu_ins_info_id <> value Then
                    Me._stu_ins_info_id = value
                End If
            End Set
        End Property

        Public Property Owner As String
            Get
                Return _Owner
            End Get
            Set(ByVal value As String)
                If Me._Owner <> value Then
                    Me._Owner = value
                End If
            End Set
        End Property

        Public Property grp_id As String
            Get
                Return _grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property org_usr_id As String
            Get
                Return _org_usr_id
            End Get
            Set(ByVal value As String)
                If Me._org_usr_id <> value Then
                    Me._org_usr_id = value
                End If
            End Set
        End Property

        Public Property pm_ar_cat_id As String
            Get
                Return _pm_ar_cat_id
            End Get
            Set(ByVal value As String)
                If Me._pm_ar_cat_id <> value Then
                    Me._pm_ar_cat_id = value
                End If
            End Set
        End Property

        Public Property claimsource As String
            Get
                Return _claimsource
            End Get
            Set(ByVal value As String)
                If Me._claimsource <> value Then
                    Me._claimsource = value
                End If
            End Set
        End Property

        Public Property att_count As String
            Get
                Return _att_count
            End Get
            Set(ByVal value As String)
                If Me._att_count <> value Then
                    Me._att_count = value
                End If
            End Set
        End Property

        Public Property usercompleteFlag As String
            Get
                Return _usercompleteFlag
            End Get
            Set(ByVal value As String)
                If Me._usercompleteFlag <> value Then
                    Me._usercompleteFlag = value
                End If
            End Set
        End Property

        Public Property UTAB_completed_flag As String
            Get
                Return _UTAB_completed_flag
            End Get
            Set(ByVal value As String)
                If Me._UTAB_completed_flag <> value Then
                    Me._UTAB_completed_flag = value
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

        Public Property pm_ar_queue_txn_id() As String
            Get
                Return Me._pm_ar_queue_txn_id
            End Get
            Set(ByVal value As String)
                If Me._pm_ar_queue_txn_id <> value Then
                    Me._pm_ar_queue_txn_id = value
                End If
            End Set
        End Property

        Public Property Category_Age() As String
            Get
                Return Me._Category_Age
            End Get
            Set(ByVal value As String)
                If Me._Category_Age <> value Then
                    Me._Category_Age = value
                End If
            End Set
        End Property

        Public Property Tot_Ar_Bal As Int64
            Get
                Return _Tot_Ar_Bal
            End Get
            Set(ByVal value As Int64)
                If Me._Tot_Ar_Bal <> value Then
                    Me._Tot_Ar_Bal = value
                End If
            End Set
        End Property

        Public Property Clm_Cnt As Int64
            Get
                Return _Clm_Cnt
            End Get
            Set(ByVal value As Int64)
                If Me._Clm_Cnt <> value Then
                    Me._Clm_Cnt = value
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

    Public Sub CloseAction(ByVal result As String)
        If result = "CLOSE" Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "script", String.Format("<script type = 'text/javascript'> $find('{0}').close(); </script>", rwInsurance.ClientID), False)
        End If
    End Sub

    Public Sub RefreshGrid(ByVal result As String)

        Dim ucBillingCodes As UserControl = TryCast(ucARQueueNew.FindControl("rwARQueueTxns").Controls(0).FindControl("ucBillingCodes"), UserControl)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "Windowscript", String.Format("<script type = 'text/javascript'> $find('{0}_rwARQueueTxns').close(); </script>", ucARQueueNew.ClientID), False)
        If result = "BIllRefresh" Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "script", String.Format("<script type = 'text/javascript'> $find('{0}_rwBillingCodes').close(); </script>", ucBillingCodes.ClientID), False)
        End If
        rgARQue.Rebind()
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getPostedClmDetails(ByVal l_amdClmDetID As String) As Generic.List(Of PostedClaimLineDetails)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim clmList As New System.Collections.Generic.List(Of PostedClaimLineDetails)
        Dim daclmList As New OracleDataAdapter
        Dim dsClmList As New DataSet
        Dim l_claim As New PostedClaimLineDetails
        Try
            query = "    SELECT " & _
                                                              " arcd.amd_rec_clm_det_id " & _
                                                              " , arcd.allocation_code " & _
                                                              " , TO_CHAR(arcd.allocation_date, 'MM-DD-YYYY') allocation_date " & _
                                                              " , cac.description   alloc_description" & _
                                                              " , arcd.allocation_type " & _
                                                              " , arcd.amount " & _
                                                              " , arcd.txn_type " & _
                                                              " , arcd.orig_amd_rec_clm_det_id " & _
                                                              " , arcd.memo " & _
                                                              " , arcd.ar_flag " & _
                                                              " , NVL(pr.document_num, arcd.check_number) document_num" & _
                                                              " , TO_CHAR(prb.pm_rec_bch_date, 'MM-DD-YYYY')    ReceiptDate " & _
                                             " FROM " & _
                                                              " amd_claim_details acd " & _
                                                              " JOIN amd_receipt_claim_details arcd ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " & _
                                                              " JOIN claim_allocation_codes    cac ON  ( cac.allocation_code = arcd.allocation_code ) " & _
                                                              " LEFT JOIN pm_receipts pr ON ( pr.pm_rec_id = arcd.pm_rec_id ) " & _
                                                              " LEFT JOIN pm_receipt_batches  prb     ON  (prb.pm_rec_bch_id = pr.pm_rec_bch_id) " & _
                                             " WHERE " & _
                                                             " acd.amd_clm_det_id = " & l_amdClmDetID & _
                                                             " AND arcd.allocation_Type IN ('PAYMENT','WRITEOFF') " & _
                                             " ORDER BY " & _
                                                             "allocation_date, allocation_type, txn_type "
            con.Open()
            cmd = New OracleCommand(query, con)
            daclmList.SelectCommand = cmd
            daclmList.Fill(dsClmList)
            For Each drclmList As DataRow In dsClmList.Tables(0).Rows
                l_claim = New PostedClaimLineDetails
                l_claim.amd_rec_clm_det_id = drclmList("amd_rec_clm_det_id").ToString
                l_claim.allocation_code = drclmList("allocation_code").ToString
                l_claim.allocation_date = drclmList("allocation_date").ToString
                l_claim.allocation_type = drclmList("allocation_type").ToString
                l_claim.alloc_description = drclmList("alloc_description").ToString
                l_claim.document_num = drclmList("document_num").ToString
                l_claim.ReceiptDate = drclmList("ReceiptDate").ToString
                l_claim.amount = String.Format("{0:n2}", drclmList("amount"))
                l_claim.txn_type = drclmList("txn_type").ToString
                l_claim.memo = drclmList("memo").ToString
                l_claim.ErrMsg = "SUCCESS"
                clmList.Add(l_claim)
            Next
        Catch ex As Exception
            l_claim = New PostedClaimLineDetails
            l_claim.ErrMsg = ex.Message.ToString.Replace("""", "'")
            clmList.Add(l_claim)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return clmList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCarrierWebsite(ByVal stu_ins_info_id As String) As System.Collections.Generic.IList(Of CarrierWebsite)
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daCarrierUrl As New OracleDataAdapter
        Dim dsCarrierUrl As New Data.DataSet
        Dim CarrierWebsite As New System.Collections.Generic.List(Of CarrierWebsite)
        Dim CarrierWeb As New CarrierWebsite
        Dim l_connstr As New ConnString
        Dim l_sortExpressions As String = ""
        Dim Query As String
        Dim drCarrierUrl As Data.DataRow
        Try
            con.Open()
            Query = " SELECT " & _
                         " coa.url_name URL  " & _
                         " , coa.user_id UserID  " & _
                         " , coa.Password  " & _
                    " FROM " & _
                        " carrier_online_access_url coa " & _
                    " WHERE  " & _
                         " coa.ins_car_id = (select ins_car_id from student_insurance_info where stu_ins_info_id =" & stu_ins_info_id & " )  " & _
                         " or coa.pm_ins_car_id = (select pm_ins_car_id from student_insurance_info where stu_ins_info_id  =" & stu_ins_info_id & " )  "

            cmd = New OracleCommand(Query, con)
            daCarrierUrl.SelectCommand = cmd
            daCarrierUrl.Fill(dsCarrierUrl)

            For Each drCarrierUrl In dsCarrierUrl.Tables(0).Rows
                CarrierWeb = New CarrierWebsite
                CarrierWeb.URL = drCarrierUrl("URL").ToString
                CarrierWeb.UserID = drCarrierUrl("UserID").ToString
                CarrierWeb.Password = drCarrierUrl("Password").ToString
                CarrierWeb.ErrMsg = "SUCCESS"
                CarrierWebsite.Add(CarrierWeb)
            Next
        Catch ex As Exception
            CarrierWeb = New CarrierWebsite
            CarrierWeb.ErrMsg = " Problem in retrieving Carrier Website. Please Contact Administrator. " & ex.Message.ToString.Replace("""", "'")
            CarrierWebsite.Add(CarrierWeb)
        Finally
            dsCarrierUrl.Clear()
            dsCarrierUrl.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return CarrierWebsite

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getEdiClam(ByVal amd_clm_hdr_id As String) As System.Collections.Generic.IList(Of EdiClaimDtls)
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daEdiClam As New OracleDataAdapter
        Dim dsEdiClam As New Data.DataSet
        Dim EdiClam As New System.Collections.Generic.List(Of EdiClaimDtls)
        Dim EdiClamDet As New EdiClaimDtls
        Dim l_connstr As New ConnString
        Dim l_sortExpressions As String = ""
        Dim Query As String

        Try
            con.Open()
            Query = " SELECT " & _
                      " ebhdr.edi_clm_hdr_id " & _
                      " , ebhdr.edi_clm_bat_id  " & _
                      " , ebcb.date_submitted " & _
                      " ,  ebhdr.amd_clm_hdr_id ClaimNo " & _
                 " FROM  " & _
                      " edi_billing_claim_hdrs 		ebhdr " & _
                      " JOIN edi_billing_claim_batches  ebcb	ON ( ebcb.edi_clm_bat_id = ebhdr.edi_clm_bat_id ) " & _
                 " WHERE  " & _
                      " ebhdr.amd_clm_hdr_id = " & amd_clm_hdr_id & " " & _
                 " ORDER BY " & _
                      " ebcb.date_submitted DESC "

            cmd = New OracleCommand(Query, con)
            daEdiClam.SelectCommand = cmd
            daEdiClam.Fill(dsEdiClam)

            For Each drClaimBat As DataRow In dsEdiClam.Tables(0).Rows
                EdiClamDet = New EdiClaimDtls
                EdiClamDet.edi_clm_hdr_id = drClaimBat("edi_clm_hdr_id").ToString
                EdiClamDet.edi_clm_bat_id = drClaimBat("edi_clm_bat_id").ToString
                EdiClamDet.date_submitted = drClaimBat("date_submitted").ToString
                EdiClamDet.ClaimNo = drClaimBat("ClaimNo").ToString
                EdiClamDet.ErrMsg = "SUCCESS"
                EdiClam.Add(EdiClamDet)
            Next
        Catch ex As Exception
            EdiClamDet = New EdiClaimDtls
            EdiClamDet.ErrMsg = " Problem in retrieving EDI Claim Details. Please Contact Administrator. " & ex.Message.ToString.Replace("""", "'")
            EdiClam.Add(EdiClamDet)
        Finally
            dsEdiClam.Clear()
            dsEdiClam.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return EdiClam

    End Function
    '' Added by BalaBhuvana on 09-Jan-2020 - For PWK Attachment.
    <WebMethod(EnableSession:=True)>
    Public Shared Function ExportAttachment(ByVal pwk_out_txn_id As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_fileName As String = ""
        Dim Query As String
        Dim Report_file_name As OracleParameter
        Dim lPwkAtt As String
        Try
            'Open Database Connecton
            con.Open()

            Query = " SELECT " &
                        " a.att_id " &
                    " FROM " &
                        "  attachments a " &
                    " WHERE " &
                       " a.pwk_out_txn_id = :P_PWK_OUT_TXN_ID "
            cmd = New OracleCommand(Query, con)
            cmd.Parameters.Add("P_PWK_OUT_TXN_ID", OracleType.Number, 10).Value = IIf(String.IsNullOrEmpty(pwk_out_txn_id), DBNull.Value, pwk_out_txn_id)
            Query = cmd.ExecuteScalar()
            lPwkAtt = Query

            'Call Oracle Store Procedure to retrieve attachments

            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            'Set the INPUT and OUTPUT Parameters
            cmd.Parameters.Add("P_ATT_ID", OracleType.Number, 10).Value = lPwkAtt
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)
            cmd.ExecuteNonQuery()

            l_fileName = Report_file_name.Value.ToString().Trim()
        Catch ex As Exception
            Throw ex
        Finally
            cmd.Dispose()
            'Close database connections
            con.Close()
        End Try

        Return l_fileName
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEDIClaimHistories(ByVal clmHdrID As String) As Generic.IList(Of EDIClaimHistories)
        Dim l_ConnStr As New ConnString
        Dim conError As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim daError As New OracleDataAdapter
        Dim cmdError As New OracleCommand
        Dim dsError As New Data.DataSet
        Dim errorList As New Generic.List(Of EDIClaimHistories)()
        Dim l_error As EDIClaimHistories
        Try
            conError.Open()


            Dim query As String = String.Format(" SELECT " &
                                                     " ebch.edi_clm_hdr_id " &
                                                     " , TO_CHAR(ebch.status_datetime, 'MM-dd-yyyy') StatusDate " &
                                                     " , ebch.source " &
                                                     " , ebch.doc_type " &
                                                     " , ebch.status " &
                                                     " , ebch.message " &
                                                     " , (SELECT ebhdr.edi_clm_bat_id FROM edi_billing_claim_hdrs ebhdr WHERE ebhdr.edi_clm_hdr_id = ebch.edi_clm_hdr_id ) EDIClmBatID  " &
                                                     " , ebch.ch_claim_status  " &
                                                     " , ebch.payer_claim_ctrl_no " &
                                                     " , ebch.clm_pat_acct_num " &
                                                     " , ( SELECT pot.pwk_out_txn_id FROM pwk_outbound_txns pot WHERE pot.edi_clm_hdr_Id = ebh.edi_clm_hdr_id  ) PWKOutTxnID " &
                                                     " , ( SELECT count(pot.pwk_out_txn_id) FROM pwk_outbound_txns pot WHERE pot.edi_clm_hdr_Id = ebh.edi_clm_hdr_id  ) PWKOutTxnIDCnt " &
                                                " FROM " &
                                                     " edi_billing_claim_histories ebch" &
                                                     " JOIN edi_billing_claim_hdrs ebh ON (ebh.edi_clm_hdr_id  = ebch.edi_clm_hdr_id)" &
                                                " WHERE " &
                                                     " ebch.amd_clm_hdr_id = {0} " &
                                                " ORDER BY " &
                                                     " ebch.status_datetime desc ", clmHdrID)

            cmdError = New OracleCommand(query, conError)
            daError.SelectCommand = cmdError
            daError.Fill(dsError)

            For Each row As DataRow In dsError.Tables(0).Rows
                l_error = New EDIClaimHistories
                l_error.EdiClmHdrID = row("edi_clm_hdr_id").ToString
                l_error.PWKOutTxnID = row("PWKOutTxnID").ToString
                l_error.PWKOutTxnIDCnt = row("PWKOutTxnIDCnt").ToString
                l_error.StatusDate = row("StatusDate").ToString
                l_error.Source = row("source").ToString
                l_error.DocType = row("doc_type").ToString
                l_error.Status = row("status").ToString
                l_error.ClaimStatus = row("ch_claim_status").ToString
                l_error.Message = row("message").ToString
                l_error.EDIClmBatID = row("EDIClmBatID").ToString
                l_error.PayerClmID = row("payer_claim_ctrl_no").ToString
                l_error.ClaimPatAcctNum = row("clm_pat_acct_num").ToString
                l_error.ErrorMsg = "SUCCESS"
                errorList.Add(l_error)
            Next

        Catch ex As Exception
            l_error = New EDIClaimHistories
            l_error.ErrorMsg = ex.Message.Replace("""", "'")
            errorList.Add(l_error)
        Finally
            dsError.Dispose()
            daError.Dispose()
            cmdError.Dispose()
            conError.Close()
        End Try

        Return errorList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getClmDetailsHistory(ByVal pm_ar_queue_txn_id As String, ByVal amd_clm_hdr_id As String) As Generic.List(Of ClaimDetailsHistory)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim clmList As New System.Collections.Generic.List(Of ClaimDetailsHistory)
        Dim daclmList As New OracleDataAdapter
        Dim dsClmList As New DataSet
        Dim l_claim As New ClaimDetailsHistory
        Try
            query = " SELECT   " & _
                                  " paqt.pm_ar_queue_txn_id        " & _
                                  " , paqt.source_pm_ar_queue_txn_id        " & _
                                  " , TO_CHAR(paqc.resolved_on, 'MM-DD-YYYY HH:MI AM')                                          last_update_date  " & _
                                  " , (SELECT ou.username FROM  organization_users  ou WHERE ou.org_usr_id = paqt.org_usr_id )  user_name " & _
                                  " , pac.description                                                                           category " & _
                                  " , ar.description                                                                            response   " & _
                                  " , pu.username                                                                               PortalUser   " & _
                                  " , paqc.notes  " & _
                                  " , (SELECT count(a.att_id) FROM attachments a where a.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id)  att_count" & _
                                  " , (SELECT org_usr.username FROM organization_users org_usr WHERE org_usr.org_usr_id = paqc.resolved_org_usr_id )    resolver" & _
                                  " , paqc.system_closed_flag  sys_closed " & _
                                  " , paqc.this_claim_notes   this_claim_notes " & _
                            " FROM        " & _
                                  " pm_ar_queue_txns                    paqt  " & _
                                  " JOIN pm_ar_queue_claims             paqc    ON  (paqc.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id AND paqc.amd_clm_hdr_id=" & amd_clm_hdr_id & "  )" & _
                                  " JOIN pm_ar_categories               pac     ON  (pac.pm_ar_cat_id = paqt.pm_ar_cat_id) " & _
                                  " LEFT JOIN ar_responses              ar      ON  (ar.ar_resp_id = paqt.ar_resp_id)" & _
                                  " LEFT JOIN portal_users              pu      ON  (pu.port_user_id = paqt.port_user_id)" & _
                            " WHERE        " & _
                                  " EXISTS (SELECT " & _
                                              "  1 " & _
                                        " FROM " & _
                                                     " pm_ar_queue_claims paqc " & _
                                              " WHERE " & _
                                                 " paqc.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id " & _
                                                 " AND paqc.amd_clm_hdr_id = " & amd_clm_hdr_id & " )       " & _
                            " AND paqt.pm_ar_queue_txn_id <> " & pm_ar_queue_txn_id & "  " & _
                            " ORDER BY  paqc.resolved_on desc "

            con.Open()
            cmd = New OracleCommand(query, con)
            daclmList.SelectCommand = cmd
            daclmList.Fill(dsClmList)
            For Each drclmList As DataRow In dsClmList.Tables(0).Rows
                l_claim = New ClaimDetailsHistory
                l_claim.pm_ar_queue_txn_id = drclmList("pm_ar_queue_txn_id").ToString
                l_claim.last_updated_date = drclmList("last_update_date").ToString
                l_claim.user_name = drclmList("user_name").ToString
                l_claim.category = drclmList("category").ToString
                l_claim.response = drclmList("response").ToString
                l_claim.notes = drclmList("notes").ToString
                l_claim.att_count = drclmList("att_count").ToString
                l_claim.resolver = drclmList("resolver").ToString
                l_claim.sys_closed = (drclmList("sys_closed").ToString = "Y")
                l_claim.PortalUser = drclmList("PortalUser").ToString
                l_claim.ThisClaimNotes = drclmList("this_claim_notes").ToString
                l_claim.ErrMsg = "SUCCESS"
                clmList.Add(l_claim)
            Next
        Catch ex As Exception
            l_claim = New ClaimDetailsHistory
            l_claim.ErrMsg = ex.Message.ToString.Replace("""", "'")
            clmList.Add(l_claim)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return clmList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetStudentInfo(ByVal stu_id As String, ByVal stu_ins_info_id As String, ByVal pm_ar_queue_txn_id As String) As Generic.List(Of StudentInfo)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim Validateds As New Data.DataSet
        Dim StudentInfoList As New System.Collections.Generic.List(Of StudentInfo)
        Dim daInfoList As New OracleDataAdapter
        Dim dsInfoLis As New Data.DataSet
        Dim l_StudentInfo As New StudentInfo
        Try
            Dim counter As Integer = 0
            Dim Query As String

            Query = " WITH ar_att AS (  " & _
                    "                 SELECT " & _
                    "                                 att.pm_ar_queue_txn_id " & _
                    "                                 , att.stu_ins_info_id " & _
                    "                                 , att.att_id " & _
                    "                                 , att_typ.att_typ_code " & _
                    "                 FROM " & _
                    "                                 attachments att " & _
                    "                                 JOIN attachment_types att_typ ON ( att_typ.att_typ_id = att.att_typ_id ) " & _
                    "                 WHERE " & _
                    "                                 att.pm_ar_queue_txn_id = " & pm_ar_queue_txn_id & "" & _
                    "                                 OR att.stu_ins_info_id = " & stu_ins_info_id & _
                    " ) " & _
                    " SELECT                   " & _
                    "                 s.stu_id                  " & _
                    "                 , sii.group_number                                                                GRPNUM                   " & _
                    "                 , sii.policy_number                                                               policyNum                              " & _
                    "                 , sii.primary_insured_name||', '|| sii.primary_insured_first_name                 SubscriberName                 " & _
                    "                 , ( SELECT COUNT(*) FROM ar_att WHERE pm_ar_queue_txn_id = " & pm_ar_queue_txn_id & "  )                                      AR_Out_att_count " & _
                    "                 , ( SELECT MAX(att_id) FROM ar_att WHERE stu_ins_info_id = " & stu_ins_info_id & " AND att_typ_code = 'INS_FRONT' )           ins_front_att_id " & _
                    "                 , ( SELECT MAX(att_id) FROM ar_att WHERE stu_ins_info_id = " & stu_ins_info_id & " AND att_typ_code = 'INS_BACK' )            ins_back_att_id                " & _
                    "                 , ROUND(TRUNC(SYSDATE) - paqt.followup_date)                                                                                  ar_age " & _
                    "                 , TO_CHAR(paqt.followup_date, 'MM-dd-yyyy')                                                                                   Followup_date  " & _
                    "                 , pac.description                                                                 Category " & _
                    "                 , TO_CHAR(pty.birth_date, 'MM-DD-YYYY')                                           student_dob                    " & _
                    " FROM                 " & _
                    "                 students s " & _
                    "                 JOIN parties                          pty         ON      ( pty.pty_id = s.pty_id )                 " & _
                    "                 JOIN student_insurance_info           sii         ON      ( sii.stu_id = s.stu_id )                  " & _
                    "                 JOIN pm_ar_queue_txns                 paqt        ON      ( paqt.stu_ins_info_id = sii.stu_ins_info_id) " & _
                    "                 JOIN pm_ar_categories                 pac         ON      ( pac.pm_ar_cat_id = paqt.pm_ar_cat_id) " & _
                    "                 LEFT JOIN pm_insurance_carriers       pic         ON      ( sii.pm_ins_car_id = pic.pm_ins_car_id )                 " & _
                    "                 LEFT JOIN insurance_carriers          ic          ON      ( sii.ins_car_id = ic.ins_car_id )   " & _
                    " WHERE                  " & _
                    "                 s.stu_id =" & stu_id & _
                    "                 and sii.stu_ins_info_id = " & stu_ins_info_id & _
                    "                 and paqt.pm_ar_queue_txn_id = " & pm_ar_queue_txn_id


            con.Open()
            cmd = New OracleCommand(Query, con)
            daInfoList.SelectCommand = cmd
            daInfoList.Fill(dsInfoLis)

            For Each drStuInfo As DataRow In dsInfoLis.Tables(0).Rows
                l_StudentInfo = New StudentInfo
                l_StudentInfo.policyNum = drStuInfo("policyNum").ToString
                l_StudentInfo.SubscriberName = drStuInfo("SubscriberName").ToString
                l_StudentInfo.GRPNUM = drStuInfo("GRPNUM").ToString
                l_StudentInfo.ins_front_att_id = drStuInfo("ins_front_att_id").ToString
                l_StudentInfo.ins_back_att_id = drStuInfo("ins_back_att_id").ToString
                l_StudentInfo.AR_Out_att_count = drStuInfo("AR_Out_att_count").ToString
                l_StudentInfo.ar_age = drStuInfo("ar_age").ToString
                l_StudentInfo.Followup_date = drStuInfo("Followup_date").ToString
                l_StudentInfo.Category = drStuInfo("Category").ToString
                l_StudentInfo.student_dob = drStuInfo("student_dob").ToString
                l_StudentInfo.ErrMsg = "SUCCESS"
                StudentInfoList.Add(l_StudentInfo)
            Next

        Catch ex As Exception
            l_StudentInfo = New StudentInfo
            l_StudentInfo.ErrMsg = ex.Message.ToString.Replace("""", "'")
            StudentInfoList.Add(l_StudentInfo)
            If CBool(con.State) Then
                dsInfoLis.Dispose()
                cmd.Dispose()
                con.Close()
            End If

        Finally
            If CBool(con.State) Then
                dsInfoLis.Dispose()
                cmd.Dispose()
                con.Close()
            End If
        End Try
        Return StudentInfoList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function saveAssignToMe(ByVal MainARTxnID As String, ByVal ClaimXml As String) As String
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim Cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim retMsg As String = "SUCCESS"

        Try
            con.Open()
            Cmd = New OracleCommand("pm_ar_pkg.append_ar_claims", con)
            Cmd.CommandType = Data.CommandType.StoredProcedure
            Cmd.Parameters.Add("P_PM_AR_Q_TXN_ID", OracleType.Number).Value = MainARTxnID
            Cmd.Parameters.Add("P_CLM_HDRS", OracleType.VarChar, 4000).Value = ClaimXml
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)
            Cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                retMsg = ErrMsg.Value
            Else
                retMsg = "SUCCESS"
            End If

        Catch ex As Exception
            retMsg = "Problem in assigning claims. Please contact Administrator."
            If CBool(con.State) Then
                Cmd.Dispose()
                con.Close()
            End If

        Finally
            If CBool(con.State) Then
                Cmd.Dispose()
                con.Close()
            End If
        End Try

        Return retMsg

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetVwClmDetails(ByVal pm_ar_queue_txn_id As String) As Generic.List(Of VwClaimDetails)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim clmList As New System.Collections.Generic.List(Of VwClaimDetails)
        Dim daclmList As New OracleDataAdapter
        Dim dsClmList As New DataSet
        Dim l_claim As New VwClaimDetails
        Try
            query = " SELECT " & _
                                                            " ach.amd_clm_hdr_id                                    claimNo " & _
                                                            " , acr.billed  amtCharge " & _
                                                            " , pm_inv_pkg.get_clm_open_amt( ach.amd_clm_hdr_id )	clm_open_amt " & _
                                                            " , pm_pkg.get_resource_name( ach.orig_pm_res_id )	    provName " & _
                                                            " , TO_CHAR(ach.dos, 'MM-dd-yyyy')                      DateOfService " & _
                                                            " , aqc.pm_ar_queue_txn_id" & _
                                                            " , aqc.ar_amount                                       AR_amt" & _
                                                          " , min(ach.dos) OVER ()                                  MinDOS " & _
                                                          " , max(ach.dos) OVER ()                                  MaxDOS " & _
                                                          " , ( SELECT COUNT(*) FROM edi_billing_claim_hdrs ebhdr WHERE ebhdr.amd_clm_hdr_id = ach.amd_clm_hdr_id )  EdiClmCnt " & _
                                                          " , aqc.this_claim_notes                                  this_claim_notes" & _
                                                          " , ach.clm_payer_ctrl_num                                payer_ctrl_num" & _
                                                          " , TO_CHAR(ach.edi_last_sent_date, 'MM-dd-yyyy')         Last_billed_date " & _
                                                          " , hc.hc_npi " & _
                                                          " , hc.hc_tin " & _
                                                          " , ach.Claim_source                                       ClaimSource " & _
                                                          " , ach.amd_trmt_hdr_id                                   amd_trmt_hdr_id " & _
                                                          " , ach.ext_clm_hdr_id                                    ext_clm_hdr_id " & _
                                                          " , ach.appt_id                                           appt_id " & _
                                                          " , ach.coun_visit_id                                     coun_visit_id " & _
                                                          " , ach.pm_visit_id                                       pm_visit_id " & _
                                                     " FROM " & _
                                                            " pm_ar_queue_claims aqc " & _
                                                            " JOIN amd_claim_hdrs ach ON (ach.amd_clm_hdr_id = aqc.amd_clm_hdr_id) " & _
                                                            " JOIN amd_claim_recons acr ON ( acr.amd_clm_hdr_id = ach.amd_clm_hdr_id ) " & _
                                                            " JOIN health_centers hc ON ( hc.hc_id = ach.hc_id ) " & _
                                                   " WHERE " & _
                                                            " aqc.pm_ar_queue_txn_id =" & pm_ar_queue_txn_id & _
                                                            " AND aqc.resolved_org_usr_id IS NULL " & _
                                                   " ORDER BY " & _
                                                            " ach.dos "
            con.Open()
            cmd = New OracleCommand(query, con)
            daclmList.SelectCommand = cmd
            daclmList.Fill(dsClmList)
            For Each drclmList As DataRow In dsClmList.Tables(0).Rows
                l_claim = New VwClaimDetails
                l_claim.claimNo = drclmList("claimNo").ToString
                l_claim.amtCharge = String.Format("{0:n2}", drclmList("amtCharge"))
                l_claim.clm_open_amt = String.Format("{0:n2}", drclmList("clm_open_amt"))
                l_claim.dos = drclmList("DateOfService").ToString
                l_claim.Last_billed_date = drclmList("Last_billed_date").ToString
                l_claim.provName = drclmList("provName").ToString
                l_claim.EdiClmCnt = drclmList("EdiClmCnt").ToString
                l_claim.pm_ar_queue_txn_id = drclmList("pm_ar_queue_txn_id").ToString
                l_claim.AR_amt = String.Format("{0:n2}", drclmList("AR_amt"))
                l_claim.MinDOS = Format(drclmList("MinDOS"), "dd-MMM-yy")
                l_claim.MaxDOS = Format(drclmList("MaxDOS"), "dd-MMM-yy")
                l_claim.PayerCtrlNumber = drclmList("payer_ctrl_num").ToString
                l_claim.ThisClaimNotes = drclmList("this_claim_notes").ToString
                l_claim.hc_tin = drclmList("hc_tin").ToString
                l_claim.hc_npi = drclmList("hc_npi").ToString
                l_claim.ClaimSource = drclmList("ClaimSource").ToString
                l_claim.amd_trmt_hdr_id = drclmList("amd_trmt_hdr_id").ToString
                l_claim.ext_clm_hdr_id = drclmList("ext_clm_hdr_id").ToString
                l_claim.appt_id = drclmList("appt_id").ToString
                l_claim.coun_visit_id = drclmList("coun_visit_id").ToString
                l_claim.pm_visit_id = drclmList("pm_visit_id").ToString
                l_claim.ErrMsg = "SUCCESS"
                clmList.Add(l_claim)
            Next
        Catch ex As Exception
            l_claim = New VwClaimDetails
            l_claim.ErrMsg = ex.Message.ToString.Replace("""", "'")
            clmList.Add(l_claim)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return clmList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getReceiptDetails(ByVal amd_clm_hdr_id As String) As System.Collections.Generic.IList(Of EdiClaimRecDtls)
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daEdiClamRec As New OracleDataAdapter
        Dim dsEdiClamRec As New Data.DataSet
        Dim EdiClamRec As New System.Collections.Generic.List(Of EdiClaimRecDtls)
        Dim EdiClamRecDet As New EdiClaimRecDtls
        Dim l_connstr As New ConnString
        Dim l_sortExpressions As String = ""
        Dim Query As String
        Try
            con.Open()
            Query = " SELECT " & _
                         " pr.pm_rec_id " & _
                         " , pr.document_num " & _
                         " , pr.amount " & _
                         " , pr.era_flag " & _
                         " , ee.edi_era_id " & _
                         " , ( SELECT count(*) FROM attachments a WHERE a.pm_rec_id = pr.pm_rec_id)         att_cnt " & _
                         " , TO_CHAR(prb.pm_rec_bch_date, 'MM-DD-YYYY')    ReceiptDate" & _
                    " FROM " & _
                         " pm_receipts		        pr " & _
                         " JOIN pm_receipt_batches  prb         ON  (prb.pm_rec_bch_id = pr.pm_rec_bch_id) " & _
                         " LEFT JOIN edi_eras       ee          ON  (ee.pm_rec_id = pr.pm_rec_id)" & _
                    " WHERE " & _
                         " EXISTS ( " & _
                                    " SELECT " & _
                                                "  1 " & _
                                    " FROM " & _
                                                   " amd_claim_details		        acd " & _
                                                   " JOIN amd_receipt_claim_details	arcd	ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " & _
                                    " WHERE " & _
                                                   " acd.amd_clm_hdr_id = " & amd_clm_hdr_id & " " & _
                                                   " AND arcd.pm_rec_id = pr.pm_rec_id " & _
                                    " ) "

            cmd = New OracleCommand(Query, con)
            daEdiClamRec.SelectCommand = cmd
            daEdiClamRec.Fill(dsEdiClamRec)

            For Each drClaimBat As DataRow In dsEdiClamRec.Tables(0).Rows
                EdiClamRecDet = New EdiClaimRecDtls
                EdiClamRecDet.pm_rec_id = drClaimBat("pm_rec_id").ToString
                EdiClamRecDet.document_num = drClaimBat("document_num").ToString
                EdiClamRecDet.amount = String.Format("{0:n2}", drClaimBat("amount"))
                EdiClamRecDet.era_flag = drClaimBat("era_flag").ToString
                EdiClamRecDet.att_cnt = drClaimBat("att_cnt").ToString
                EdiClamRecDet.edi_era_id = drClaimBat("edi_era_id").ToString
                EdiClamRecDet.ReceiptDate = drClaimBat("ReceiptDate").ToString
                EdiClamRecDet.ErrMsg = "SUCCESS"
                EdiClamRec.Add(EdiClamRecDet)
            Next
        Catch ex As Exception
            EdiClamRecDet = New EdiClaimRecDtls
            EdiClamRecDet.ErrMsg = " Problem in retrieving EDI Claim Receipt Details. Please Contact Administrator. " & ex.Message.ToString.Replace("""", "'")
            EdiClamRec.Add(EdiClamRecDet)
        Finally
            dsEdiClamRec.Clear()
            dsEdiClamRec.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return EdiClamRec

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getClmLineDetails(ByVal l_amdClmHdrID As String) As Generic.List(Of ClaimLineDetails)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim clmList As New System.Collections.Generic.List(Of ClaimLineDetails)
        Dim daclmList As New OracleDataAdapter
        Dim dsClmList As New DataSet
        Dim l_claim As New ClaimLineDetails
        Try
            query = " SELECT " & _
                                                     "  acd.amd_clm_det_id                                   claimdetno " & _
                                                     " , ach.dos                                             dos " & _
                                                     " , (acd.amount_charged * acd.units)                    amtCharge " & _
                                                     " , acd.entered_prc_code                                procCode " & _
                                                     " , NVL2(acd.entered_mod_code,acd.entered_mod_code,NULL) || NVL2(acd.entered_mod_code_2, ', ' || acd.entered_mod_code_2, NULL) || NVL2(acd.entered_mod_code_3, ', ' || acd.entered_mod_code_3, NULL) || NVL2(acd.entered_mod_code_4, ', ' || acd.entered_mod_code_4, NULL) Modifier " & _
                                                                                                          " , acd.dx_sequence " & _
                                                     " , RTRIM( " & _
                                                      " CASE WHEN INSTR(REPLACE(REPLACE(REPLACE(acd.dx_sequence, '10', 'TEN'), '11', 'ELEVEN'), '12', 'TWELVE'), '1') > 0 THEN " & _
                                                      " 	acdc.dx_code || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(REPLACE(acd.dx_sequence, '12', 'TWELVE'), '2') > 0 THEN " & _
                                                      " 	acdc.dx_code_2 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '3') > 0 THEN " & _
                                                      " 	acdc.dx_code_3 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '4') > 0 THEN " & _
                                                      " 	acdc.dx_code_4 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '5') > 0 THEN " & _
                                                      " 	acdc.dx_code_5 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '6') > 0 THEN " & _
                                                      " 	acdc.dx_code_6 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '7') > 0 THEN " & _
                                                      " 	acdc.dx_code_7 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '8') > 0 THEN " & _
                                                      " 	acdc.dx_code_8 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '9') > 0 THEN " & _
                                                      " 	acdc.dx_code_9 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '10') > 0 THEN " & _
                                                      " 	acdc.dx_code_10 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '11') > 0 THEN " & _
                                                      " 	acdc.dx_code_11 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '12') > 0 THEN " & _
                                                      " 	acdc.dx_code_12 " & _
                                                      " END " & _
                                                     " , ', ')	DX_Code	 " & _
                                                     " , ( SELECT pc.description from procedure_codes pc where pc.prc_code = TO_CHAR(acd.entered_prc_code)) cpt_desc " & _
                                                     " , ( SELECT NVL(SUM(arcd_p.amount), 0) FROM amd_receipt_claim_details arcd_p WHERE arcd_p.amd_clm_det_id = acd.amd_clm_det_id AND arcd_p.allocation_type='PAYMENT')  paid_amt " & _
                                                     " , ( SELECT NVL(SUM(arcd_a.amount), 0) FROM amd_receipt_claim_details arcd_a WHERE arcd_a.amd_clm_det_id = acd.amd_clm_det_id AND arcd_a.allocation_type='WRITEOFF')  adj_amt " & _
                                                     " , pm_inv_pkg.get_clm_det_open_amt(acd.amd_clm_det_id) clmDetOpenAmt " & _
                                                     " , acd.posting_status " & _
                                                     " , acd.amd_clm_hdr_id " & _
                                                     " , pm_inv_pkg.get_clm_det_open_amt(acd.amd_clm_det_id) + ( " & _
                                                     " SELECT " & _
                                                                " NVL(SUM(arcd_ar.amount),0) " & _
                                                      " FROM " & _
                                                               " amd_receipt_claim_details	    arcd_ar " & _
                                                      " WHERE " & _
                                                               " arcd_ar.amd_clm_det_id = acd.amd_clm_det_id " & _
                                                               " AND arcd_ar.allocation_type in ('PAYMENT', 'WRITEOFF') " & _
                                                               " AND arcd_ar.ar_flag = 'Y' " & _
                                                               " AND NOT EXISTS ( SELECT 1 FROM amd_claim_ar_writeoffs acaw WHERE acaw.amd_rec_clm_det_id = arcd_ar.amd_rec_clm_det_id ) " & _
                                                      " ) AR_amt" & _
                                           " FROM " & _
                                                    " amd_claim_hdrs ach " & _
                                                    " JOIN amd_claim_details acd ON (acd.amd_clm_hdr_id=ach.amd_clm_hdr_id) " & _
                                                    " LEFT JOIN amd_claim_dx_codes acdc ON ( acdc.amd_clm_hdr_id = acd.amd_clm_hdr_id ) " & _
                                       " WHERE " & _
                                                    " acd.amd_clm_hdr_id = " & l_amdClmHdrID & _
                                                    " AND acd.bill_method = 'I' " & _
                                         " ORDER BY " & _
                                                     " amtCharge desc"
            con.Open()
            cmd = New OracleCommand(query, con)
            daclmList.SelectCommand = cmd
            daclmList.Fill(dsClmList)
            For Each drclmList As DataRow In dsClmList.Tables(0).Rows
                l_claim = New ClaimLineDetails
                l_claim.claimdetno = drclmList("claimdetno").ToString
                l_claim.dos = drclmList("dos").ToString
                l_claim.procCode = drclmList("procCode").ToString
                l_claim.DX_Code = drclmList("DX_Code").ToString
                l_claim.cpt_desc = drclmList("cpt_desc").ToString
                l_claim.amd_clm_hdr_id = drclmList("amd_clm_hdr_id").ToString
                l_claim.Modifier = drclmList("Modifier").ToString
                l_claim.paid_amt = String.Format("{0:n2}", drclmList("paid_amt"))
                l_claim.adj_amt = String.Format("{0:n2}", drclmList("adj_amt"))
                l_claim.clmDetOpenAmt = String.Format("{0:n2}", drclmList("clmDetOpenAmt"))
                l_claim.amtCharge = String.Format("{0:n2}", drclmList("amtCharge"))
                l_claim.AR_amt = String.Format("{0:n2}", drclmList("AR_amt"))
                l_claim.ErrMsg = "SUCCESS"
                clmList.Add(l_claim)
            Next
        Catch ex As Exception
            l_claim = New ClaimLineDetails
            l_claim.ErrMsg = ex.Message.ToString.Replace("""", "'")
            clmList.Add(l_claim)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return clmList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getIVRClmDetails(ByVal pm_ar_queue_txn_id As String) As Generic.List(Of IVRClaimDetails)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim clmList As New System.Collections.Generic.List(Of IVRClaimDetails)
        Dim daclmList As New OracleDataAdapter
        Dim dsClmList As New DataSet
        Dim l_claim As New IVRClaimDetails
        Try
            query = " SELECT " & _
                                                          " ach.amd_clm_hdr_id                                      claimNo " & _
                                                          " , acr.billed  amtCharge " & _
                                                          " , first_name||' '||name 	                            provName " & _
                                                          " , TO_CHAR(ach.dos, 'MM-dd-yyyy')                        DateOfService " & _
                                                          " , aqc.pm_ar_queue_txn_id" & _
                                                          " , ach.clm_payer_ctrl_num                                payer_ctrl_num" & _
                                                          " , hc.hc_npi " & _
                                                          " , hc.hc_tin " & _
                                                          " , row_number() OVER (ORDER BY ach.dos)                  seq_num" & _
                                                     " FROM " & _
                                                            " pm_ar_queue_claims aqc " & _
                                                            " JOIN amd_claim_hdrs ach ON (ach.amd_clm_hdr_id = aqc.amd_clm_hdr_id) " & _
                                                            " JOIN amd_claim_recons acr ON ( acr.amd_clm_hdr_id = ach.amd_clm_hdr_id ) " & _
                                                            " JOIN health_centers hc ON ( hc.hc_id = ach.hc_id ) " & _
                                                            " JOIN pm_resources pr ON (pr.pm_res_id = ach.orig_pm_res_id) " & _
                                                   " WHERE " & _
                                                            " aqc.pm_ar_queue_txn_id =" & pm_ar_queue_txn_id & _
                                                            " AND aqc.resolved_org_usr_id IS NULL " & _
                                                   " ORDER BY " & _
                                                            " ach.dos "
            con.Open()
            cmd = New OracleCommand(query, con)
            daclmList.SelectCommand = cmd
            daclmList.Fill(dsClmList)
            For Each drclmList As DataRow In dsClmList.Tables(0).Rows
                l_claim = New IVRClaimDetails
                l_claim.claimNo = drclmList("claimNo").ToString
                l_claim.amtCharge = String.Format("{0:n2}", drclmList("amtCharge"))
                l_claim.DateOfService = drclmList("DateOfService").ToString
                l_claim.provName = drclmList("provName").ToString
                l_claim.pm_ar_queue_txn_id = drclmList("pm_ar_queue_txn_id").ToString
                l_claim.PayerCtrlNumber = drclmList("payer_ctrl_num").ToString
                l_claim.hc_tin = drclmList("hc_tin").ToString
                l_claim.hc_npi = drclmList("hc_npi").ToString
                l_claim.seq_num = drclmList("seq_num").ToString

                l_claim.ErrMsg = "SUCCESS"
                clmList.Add(l_claim)
            Next
        Catch ex As Exception
            l_claim = New IVRClaimDetails
            l_claim.ErrMsg = ex.Message.ToString.Replace("""", "'")
            clmList.Add(l_claim)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return clmList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAddress(ByVal RecCode As String) As Array
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdCalculate As New OracleCommand
        Dim result(2) As String
        Dim dr As OracleDataReader


        Try
            Dim Query As String = " SELECT " & _
                                           " recipient_name  " & _
                                           " ,address1  " & _
                                           " ,address2  " & _
                                           " ,city  " & _
                                           " ,state  " & _
                                           " ,zip  " & _
                                  " FROM " & _
                                          " ar_complaint_addresses " & _
                                  " WHERE " & _
                                          " state_code = '" & RecCode & "'"


            Con.Open()
            cmdCalculate = New OracleCommand(Query, Con)
            dr = cmdCalculate.ExecuteReader


            If dr.HasRows Then
                dr.Read()
                result(1) = result(1) + "|" + dr("recipient_name").ToString + "|" + dr("address1").ToString + "|" + dr("address2").ToString + "|" + dr("city").ToString + "|" + dr("state").ToString + "|" + dr("zip").ToString
                dr.Close()
            End If
            dr.Dispose()
            result(0) = "SUCCESS"
        Catch ex As Exception
            result(0) = ex.Message.Replace("""", "'")
        Finally
            cmdCalculate.Dispose()
            Con.Close()
        End Try
        Return result

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetStateCode(ByVal TxnID As String) As Array
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim result(2) As String
        Dim dr As OracleDataReader


        Try
            Dim Query As String = " SELECT " & _
                                           " MIN(addr.state)            state " & _
                                  " FROM " & _
                                          " addresses 			addr        " & _
                                          " JOIN address_types		addr_typ	ON ( addr_typ.add_type_id = addr.add_type_id and addr_typ.add_type_code = 'MAILTO' )" & _
                                          " JOIN reporting_locations	rl		ON ( rl.rep_loc_id = addr.rep_loc_id )" & _
                                          " JOIN pm_ar_queue_txns		paqt		ON ( paqt.grp_id = rl.grp_id )" & _
                                  " WHERE " & _
                                          " paqt.pm_ar_queue_txn_id = " & TxnID

            Con.Open()
            cmd = New OracleCommand(Query, Con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result(1) = dr("state").ToString
                dr.Close()
            End If
            dr.Dispose()
            result(0) = "SUCCESS"
        Catch ex As Exception
            result(0) = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return result

    End Function
    '' Added by Kavitha -  12-Jun-2018  
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAOBAttachment(ByVal StudId As String) As String
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim count As String
        Try
            Dim Query As String = " SELECT " &
                                        " COUNT(*) " &
                                    " FROM " &
                                        " attachments           att " &
                                        " JOIN attachment_types at  ON ( at.att_typ_id = att.att_typ_id AND at.att_typ_code = 'ADS_AOB' ) " &
                                        " JOIN students         s   ON  ( s.pty_id = att.pty_id )  " &
                                    " WHERE " &
                                        " s.stu_id = " & StudId & ""
            Con.Open()
            cmd = New OracleCommand(Query, Con)
            count = cmd.ExecuteScalar()
        Catch ex As Exception
            count = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return count
    End Function

    '' Added by Pavithra.D - 28-Jan-2019
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunARQueueReports(ByVal param As String, ByVal reportname As String, ByVal destformat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportname, param, destformat)
        Return OutFileName
    End Function
End Class

Public Class IVRClaimDetails
    Private _claimNo As String
    Private _amtCharge As String
    Private _ErrMsg, _pm_ar_queue_txn_id As String
    Private _DateOfService, _provName, _Payer_ctrl_num, _hc_npi, _hc_tin, _seq_num As String

    Public Property seq_num As String
        Get
            Return Me._seq_num
        End Get
        Set(ByVal value As String)
            If Me._seq_num <> value Then
                Me._seq_num = value
            End If
        End Set
    End Property

    Public Property hc_tin As String
        Get
            Return Me._hc_tin
        End Get
        Set(ByVal value As String)
            If Me._hc_tin <> value Then
                Me._hc_tin = value
            End If
        End Set
    End Property

    Public Property hc_npi As String
        Get
            Return Me._hc_npi
        End Get
        Set(ByVal value As String)
            If Me._hc_npi <> value Then
                Me._hc_npi = value
            End If
        End Set
    End Property

    Public Property provName As String
        Get
            Return Me._provName
        End Get
        Set(ByVal value As String)
            If Me._provName <> value Then
                Me._provName = value
            End If
        End Set
    End Property

    Public Property pm_ar_queue_txn_id As String
        Get
            Return Me._pm_ar_queue_txn_id
        End Get
        Set(ByVal value As String)
            If Me._pm_ar_queue_txn_id <> value Then
                Me._pm_ar_queue_txn_id = value
            End If
        End Set
    End Property

    Public Property DateOfService As String
        Get
            Return Me._DateOfService
        End Get
        Set(ByVal value As String)
            If Me._DateOfService <> value Then
                Me._DateOfService = value
            End If
        End Set
    End Property

    Public Property claimNo As String
        Get
            Return Me._claimNo
        End Get
        Set(ByVal value As String)
            If Me._claimNo <> value Then
                Me._claimNo = value
            End If
        End Set
    End Property

    Public Property amtCharge As String
        Get
            Return _amtCharge
        End Get
        Set(ByVal value As String)
            If Me._amtCharge <> value Then
                Me._amtCharge = value
            End If
        End Set
    End Property

    Public Property PayerCtrlNumber As String
        Get
            Return Me._Payer_ctrl_num
        End Get
        Set(ByVal value As String)
            If Me._Payer_ctrl_num <> value Then
                Me._Payer_ctrl_num = value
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

Public Class EdiClaimRecDtls
    Private _pm_rec_id, _document_num, _amount, _era_flag, _att_cnt, _edi_era_id, _ReceiptDate, _ErrMsg As String

    Public Property ReceiptDate() As String
        Get
            Return Me._ReceiptDate
        End Get
        Set(ByVal value As String)
            If Me._ReceiptDate <> value Then
                Me._ReceiptDate = value
            End If
        End Set
    End Property

    Public Property pm_rec_id() As String
        Get
            Return Me._pm_rec_id
        End Get
        Set(ByVal value As String)
            If Me._pm_rec_id <> value Then
                Me._pm_rec_id = value
            End If
        End Set
    End Property

    Public Property document_num() As String
        Get
            Return Me._document_num
        End Get
        Set(ByVal value As String)
            If Me._document_num <> value Then
                Me._document_num = value
            End If
        End Set
    End Property

    Public Property amount() As String
        Get
            Return Me._amount
        End Get
        Set(ByVal value As String)
            If Me._amount <> value Then
                Me._amount = value
            End If
        End Set
    End Property

    Public Property era_flag() As String
        Get
            Return Me._era_flag
        End Get
        Set(ByVal value As String)
            If Me._era_flag <> value Then
                Me._era_flag = value
            End If
        End Set
    End Property

    Public Property att_cnt() As String
        Get
            Return Me._att_cnt
        End Get
        Set(ByVal value As String)
            If Me._att_cnt <> value Then
                Me._att_cnt = value
            End If
        End Set
    End Property

    Public Property edi_era_id() As String
        Get
            Return Me._edi_era_id
        End Get
        Set(ByVal value As String)
            If Me._edi_era_id <> value Then
                Me._edi_era_id = value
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

Public Class ClaimDetailsHistory
    Private _pm_ar_queue_txn_id As String
    Private _last_updated_date As String
    Private _user_name As String
    Private _category As String
    Private _response As String
    Private l_portalUser As String
    Private _notes, _ErrMsg, _att_count, _resolver, _this_claim_notes As String
    Private _sysclosed As Boolean

    Public Property sys_closed As Boolean
        Get
            Return Me._sysclosed
        End Get
        Set(ByVal value As Boolean)
            If Me._sysclosed <> value Then
                Me._sysclosed = value
            End If
        End Set
    End Property


    Public Property resolver As String
        Get
            Return Me._resolver
        End Get
        Set(ByVal value As String)
            If Me._resolver <> value Then
                Me._resolver = value
            End If
        End Set
    End Property

    Public Property PortalUser As String
        Get
            Return Me.l_portalUser
        End Get
        Set(ByVal value As String)
            If Me.l_portalUser <> value Then
                Me.l_portalUser = value
            End If
        End Set
    End Property

    Public Property att_count As String
        Get
            Return Me._att_count
        End Get
        Set(ByVal value As String)
            If Me._att_count <> value Then
                Me._att_count = value
            End If
        End Set
    End Property

    Public Property pm_ar_queue_txn_id As String
        Get
            Return Me._pm_ar_queue_txn_id
        End Get
        Set(ByVal value As String)
            If Me._pm_ar_queue_txn_id <> value Then
                Me._pm_ar_queue_txn_id = value
            End If
        End Set
    End Property

    Public Property last_updated_date As String
        Get
            Return _last_updated_date
        End Get
        Set(ByVal value As String)
            If Me._last_updated_date <> value Then
                Me._last_updated_date = value
            End If
        End Set
    End Property

    Public Property user_name As String
        Get
            Return Me._user_name
        End Get
        Set(ByVal value As String)
            If Me._user_name <> value Then
                Me._user_name = value
            End If
        End Set
    End Property

    Public Property category As String
        Get
            Return Me._category
        End Get
        Set(ByVal value As String)
            If Me._category <> value Then
                Me._category = value
            End If
        End Set
    End Property

    Public Property response As String
        Get
            Return Me._response
        End Get
        Set(ByVal value As String)
            If Me._response <> value Then
                Me._response = value
            End If
        End Set
    End Property

    Public Property notes As String
        Get
            Return Me._notes
        End Get
        Set(ByVal value As String)
            If Me._notes <> value Then
                Me._notes = value
            End If
        End Set
    End Property

    Public Property ThisClaimNotes As String
        Get
            Return Me._this_claim_notes
        End Get
        Set(ByVal value As String)
            If Me._this_claim_notes <> value Then
                Me._this_claim_notes = value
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

Public Class PostedClaimLineDetails
    Private _allocation_code As String
    Private _allocation_date As String
    Private _allocation_type, _alloc_description As String
    Private _amount, _show_writeoff_link, _amd_rec_clm_det_id, _document_num, _ReceiptDate As String
    Private _txn_type As String
    Private _memo, _ErrMsg As String

    Public Property alloc_description() As String
        Get
            Return Me._alloc_description
        End Get
        Set(ByVal value As String)
            If Me._alloc_description <> value Then
                Me._alloc_description = value
            End If
        End Set
    End Property

    Public Property ReceiptDate() As String
        Get
            Return Me._ReceiptDate
        End Get
        Set(ByVal value As String)
            If Me._ReceiptDate <> value Then
                Me._ReceiptDate = value
            End If
        End Set
    End Property

    Public Property document_num() As String
        Get
            Return Me._document_num
        End Get
        Set(ByVal value As String)
            If Me._document_num <> value Then
                Me._document_num = value
            End If
        End Set
    End Property

    Public Property amd_rec_clm_det_id As String
        Get
            Return Me._amd_rec_clm_det_id
        End Get
        Set(ByVal value As String)
            If Me._amd_rec_clm_det_id <> value Then
                Me._amd_rec_clm_det_id = value
            End If
        End Set
    End Property

    Public Property allocation_code As String
        Get
            Return Me._allocation_code
        End Get
        Set(ByVal value As String)
            If Me._allocation_code <> value Then
                Me._allocation_code = value
            End If
        End Set
    End Property

    Public Property allocation_date As String
        Get
            Return _allocation_date
        End Get
        Set(ByVal value As String)
            If Me._allocation_date <> value Then
                Me._allocation_date = value
            End If
        End Set
    End Property

    Public Property allocation_type As String
        Get
            Return Me._allocation_type
        End Get
        Set(ByVal value As String)
            If Me._allocation_type <> value Then
                Me._allocation_type = value
            End If
        End Set
    End Property

    Public Property amount As String
        Get
            Return Me._amount
        End Get
        Set(ByVal value As String)
            If Me._amount <> value Then
                Me._amount = value
            End If
        End Set
    End Property

    Public Property txn_type As String
        Get
            Return Me._txn_type
        End Get
        Set(ByVal value As String)
            If Me._txn_type <> value Then
                Me._txn_type = value
            End If
        End Set
    End Property

    Public Property memo As String
        Get
            Return Me._memo
        End Get
        Set(ByVal value As String)
            If Me._memo <> value Then
                Me._memo = value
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

Public Class CarrierWebsite
    Private _URL As String
    Private _UserID As String
    Private _Password, _ErrMsg As String

    Public Property URL() As String
        Get
            Return Me._URL
        End Get
        Set(ByVal value As String)
            If Me._URL <> value Then
                Me._URL = value
            End If
        End Set
    End Property
    Public Property UserID() As String
        Get
            Return Me._UserID
        End Get
        Set(ByVal value As String)
            If Me._UserID <> value Then
                Me._UserID = value
            End If
        End Set
    End Property
    Public Property Password() As String
        Get
            Return Me._Password
        End Get
        Set(ByVal value As String)
            If Me._Password <> value Then
                Me._Password = value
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

Public Class EdiClaimDtls
    Private _edi_clm_hdr_id, _edi_clm_bat_id, _date_submitted, _ClaimNo, _ErrMsg As String

    Public Property edi_clm_hdr_id() As String
        Get
            Return Me._edi_clm_hdr_id
        End Get
        Set(ByVal value As String)
            If Me._edi_clm_hdr_id <> value Then
                Me._edi_clm_hdr_id = value
            End If
        End Set
    End Property

    Public Property edi_clm_bat_id() As String
        Get
            Return Me._edi_clm_bat_id
        End Get
        Set(ByVal value As String)
            If Me._edi_clm_bat_id <> value Then
                Me._edi_clm_bat_id = value
            End If
        End Set
    End Property

    Public Property date_submitted() As String
        Get
            Return Me._date_submitted
        End Get
        Set(ByVal value As String)
            If Me._date_submitted <> value Then
                Me._date_submitted = value
            End If
        End Set
    End Property

    Public Property ClaimNo() As String
        Get
            Return Me._ClaimNo
        End Get
        Set(ByVal value As String)
            If Me._ClaimNo <> value Then
                Me._ClaimNo = value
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

Public Class PreAuthDetails
    Private _ads_pre_auth_id As String
    Private _amd_clm_hdr_id As String
    Private _Auth_Num As String
    Private _Vis_count, _Comments, _stu_ins_info_id, _eff_date, _term_date As String
    Private _injury_date As String
    Private _inj_inc_id, _ref_num, _CPT, _DXCode, _PCN, _pricarriername, _ErrMsg As String

    Public Property stu_ins_info_id() As String
        Get
            Return Me._stu_ins_info_id
        End Get
        Set(ByVal value As String)
            If Me._stu_ins_info_id <> value Then
                Me._stu_ins_info_id = value
            End If
        End Set
    End Property

    Public Property pricarriername() As String
        Get
            Return Me._pricarriername
        End Get
        Set(ByVal value As String)
            If Me._pricarriername <> value Then
                Me._pricarriername = value
            End If
        End Set
    End Property

    Public Property PCN() As String
        Get
            Return Me._PCN
        End Get
        Set(ByVal value As String)
            If Me._PCN <> value Then
                Me._PCN = value
            End If
        End Set
    End Property

    Public Property ads_pre_auth_id() As String
        Get
            Return Me._ads_pre_auth_id
        End Get
        Set(ByVal value As String)
            If Me._ads_pre_auth_id <> value Then
                Me._ads_pre_auth_id = value
            End If
        End Set
    End Property

    Public Property amd_clm_hdr_id() As String
        Get
            Return Me._amd_clm_hdr_id
        End Get
        Set(ByVal value As String)
            If Me._amd_clm_hdr_id <> value Then
                Me._amd_clm_hdr_id = value
            End If
        End Set
    End Property

    Public Property Auth_Num() As String
        Get
            Return Me._Auth_Num
        End Get
        Set(ByVal value As String)
            If Me._Auth_Num <> value Then
                Me._Auth_Num = value
            End If
        End Set
    End Property

    Public Property Vis_count As String
        Get
            Return Me._Vis_count
        End Get
        Set(ByVal value As String)
            If Me._Vis_count <> value Then
                Me._Vis_count = value
            End If
        End Set
    End Property

    Public Property Comments As String
        Get
            Return Me._Comments
        End Get
        Set(ByVal value As String)
            If Me._Comments <> value Then
                Me._Comments = value
            End If
        End Set
    End Property

    Public Property eff_date As String
        Get
            Return Me._eff_date
        End Get
        Set(ByVal value As String)
            If Me._eff_date <> value Then
                Me._eff_date = value
            End If
        End Set
    End Property

    Public Property term_date As String
        Get
            Return _term_date
        End Get
        Set(ByVal value As String)
            If Me._term_date <> value Then
                Me._term_date = value
            End If
        End Set
    End Property

    Public Property injury_date As String
        Get
            Return Me._injury_date
        End Get
        Set(ByVal value As String)
            If Me._injury_date <> value Then
                Me._injury_date = value
            End If
        End Set
    End Property

    Public Property inj_inc_id As String
        Get
            Return Me._inj_inc_id
        End Get
        Set(ByVal value As String)
            If Me._inj_inc_id <> value Then
                Me._inj_inc_id = value
            End If
        End Set
    End Property

    Public Property ref_num As String
        Get
            Return Me._ref_num
        End Get
        Set(ByVal value As String)
            If Me._ref_num <> value Then
                Me._ref_num = value
            End If
        End Set
    End Property

    Public Property CPT As String
        Get
            Return Me._CPT
        End Get
        Set(ByVal value As String)
            If Me._CPT <> value Then
                Me._CPT = value
            End If
        End Set
    End Property

    Public Property DXCode As String
        Get
            Return Me._DXCode
        End Get
        Set(ByVal value As String)
            If Me._DXCode <> value Then
                Me._DXCode = value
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

Public Class EDIClaimHistories
    Private l_statusDate, l_source, l_docType, l_status, l_message, l_pwkouttxnid, l_pwkouttxncnt, _errorMsg, l_Claimstatus, l_payerClmID, l_ediClmHdrID, l_ediClmBatID, l_clm_pat_acct_num As String

    Public Property ClaimPatAcctNum() As String
        Get
            Return Me.l_clm_pat_acct_num
        End Get
        Set(ByVal value As String)
            If (Me.l_clm_pat_acct_num <> value) Then
                Me.l_clm_pat_acct_num = value
            End If
        End Set
    End Property

    Public Property StatusDate() As String
        Get
            Return Me.l_statusDate
        End Get
        Set(ByVal value As String)
            If (Me.l_statusDate <> value) Then
                Me.l_statusDate = value
            End If
        End Set
    End Property

    Public Property Source() As String
        Get
            Return Me.l_source
        End Get
        Set(ByVal value As String)
            If (Me.l_source <> value) Then
                Me.l_source = value
            End If
        End Set
    End Property

    Public Property DocType() As String
        Get
            Return Me.l_docType
        End Get
        Set(ByVal value As String)
            If (Me.l_docType <> value) Then
                Me.l_docType = value
            End If
        End Set
    End Property

    Public Property Status() As String
        Get
            Return Me.l_status
        End Get
        Set(ByVal value As String)
            If (Me.l_status <> value) Then
                Me.l_status = value
            End If
        End Set
    End Property

    Public Property Message() As String
        Get
            Return Me.l_message
        End Get
        Set(ByVal value As String)
            If (Me.l_message <> value) Then
                Me.l_message = value
            End If
        End Set
    End Property
    Public Property PWKOutTxnID() As String
        Get
            Return Me.l_pwkouttxnid
        End Get
        Set(ByVal value As String)
            If (Me.l_pwkouttxnid <> value) Then
                Me.l_pwkouttxnid = value
            End If
        End Set
    End Property
    Public Property PWKOutTxnIDCnt() As String
        Get
            Return Me.l_pwkouttxncnt
        End Get
        Set(ByVal value As String)
            If (Me.l_pwkouttxncnt <> value) Then
                Me.l_pwkouttxncnt = value
            End If
        End Set
    End Property

    Public Property ErrorMsg As String
        Get
            Return _errorMsg
        End Get
        Set(ByVal value As String)
            If Me._errorMsg <> value Then
                Me._errorMsg = value
            End If
        End Set
    End Property

    Public Property ClaimStatus() As String
        Get
            Return Me.l_Claimstatus
        End Get
        Set(ByVal value As String)
            If (Me.l_Claimstatus <> value) Then
                Me.l_Claimstatus = value
            End If
        End Set
    End Property

    Public Property PayerClmID() As String
        Get
            Return Me.l_payerClmID
        End Get
        Set(ByVal value As String)
            If (Me.l_payerClmID <> value) Then
                Me.l_payerClmID = value
            End If
        End Set
    End Property

    Public Property EdiClmHdrID As String
        Get
            Return l_ediClmHdrID
        End Get
        Set(ByVal value As String)
            If Me.l_ediClmHdrID <> value Then
                Me.l_ediClmHdrID = value
            End If
        End Set
    End Property

    Public Property EDIClmBatID As String
        Get
            Return l_ediClmBatID
        End Get
        Set(ByVal value As String)
            If Me.l_ediClmBatID <> value Then
                Me.l_ediClmBatID = value
            End If
        End Set
    End Property
End Class

Public Class ClaimLineDetails
    Private _claimdetno As String
    Private _dos As String
    Private _procCode As String
    Private _paid_amt As String
    Private _adj_amt As String
    Private _clmDetOpenAmt, _cpt_desc As String
    Private _amtCharge, _Modifier, _DX_Code As String
    Private _ErrMsg, _amd_clm_hdr_id, _AR_amt As String

    Public Property cpt_desc As String
        Get
            Return Me._cpt_desc
        End Get
        Set(ByVal value As String)
            If Me._cpt_desc <> value Then
                Me._cpt_desc = value
            End If
        End Set
    End Property

    Public Property DX_Code As String
        Get
            Return Me._DX_Code
        End Get
        Set(ByVal value As String)
            If Me._DX_Code <> value Then
                Me._DX_Code = value
            End If
        End Set
    End Property

    Public Property Modifier As String
        Get
            Return Me._Modifier
        End Get
        Set(ByVal value As String)
            If Me._Modifier <> value Then
                Me._Modifier = value
            End If
        End Set
    End Property

    Public Property AR_amt As String
        Get
            Return Me._AR_amt
        End Get
        Set(ByVal value As String)
            If Me._AR_amt <> value Then
                Me._AR_amt = value
            End If
        End Set
    End Property

    Public Property amd_clm_hdr_id As String
        Get
            Return Me._amd_clm_hdr_id
        End Get
        Set(ByVal value As String)
            If Me._amd_clm_hdr_id <> value Then
                Me._amd_clm_hdr_id = value
            End If
        End Set
    End Property

    Public Property claimdetno As String
        Get
            Return Me._claimdetno
        End Get
        Set(ByVal value As String)
            If Me._claimdetno <> value Then
                Me._claimdetno = value
            End If
        End Set
    End Property

    Public Property dos As String
        Get
            Return _dos
        End Get
        Set(ByVal value As String)
            If Me._dos <> value Then
                Me._dos = value
            End If
        End Set
    End Property

    Public Property procCode As String
        Get
            Return Me._procCode
        End Get
        Set(ByVal value As String)
            If Me._procCode <> value Then
                Me._procCode = value
            End If
        End Set
    End Property

    Public Property paid_amt As String
        Get
            Return Me._paid_amt
        End Get
        Set(ByVal value As String)
            If Me._paid_amt <> value Then
                Me._paid_amt = value
            End If
        End Set
    End Property

    Public Property adj_amt As String
        Get
            Return Me._adj_amt
        End Get
        Set(ByVal value As String)
            If Me._adj_amt <> value Then
                Me._adj_amt = value
            End If
        End Set
    End Property

    Public Property clmDetOpenAmt As String
        Get
            Return Me._clmDetOpenAmt
        End Get
        Set(ByVal value As String)
            If Me._clmDetOpenAmt <> value Then
                Me._clmDetOpenAmt = value
            End If
        End Set
    End Property

    Public Property amtCharge As String
        Get
            Return Me._amtCharge
        End Get
        Set(ByVal value As String)
            If Me._amtCharge <> value Then
                Me._amtCharge = value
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

Public Class VwClaimDetails
    Private _claimNo As String
    Private _amtCharge As String
    Private _clm_open_amt As String
    Private _ErrMsg, _pm_ar_queue_txn_id As String
    Private _dos, _provName, _AR_amt, _minDOS, _maxDOS, _EdiClmCnt, _Payer_ctrl_num, _this_claim_notes, _Last_billed_date, _hc_npi, _hc_tin As String
    Private _ClaimSource, _amd_trmt_hdr_id, _ext_clm_hdr_id, _appt_id, _coun_visit_id, _pm_visit_id As String

    Public Property hc_tin As String
        Get
            Return Me._hc_tin
        End Get
        Set(ByVal value As String)
            If Me._hc_tin <> value Then
                Me._hc_tin = value
            End If
        End Set
    End Property

    Public Property hc_npi As String
        Get
            Return Me._hc_npi
        End Get
        Set(ByVal value As String)
            If Me._hc_npi <> value Then
                Me._hc_npi = value
            End If
        End Set
    End Property

    Public Property Last_billed_date As String
        Get
            Return Me._Last_billed_date
        End Get
        Set(ByVal value As String)
            If Me._Last_billed_date <> value Then
                Me._Last_billed_date = value
            End If
        End Set
    End Property

    Public Property EdiClmCnt As String
        Get
            Return Me._EdiClmCnt
        End Get
        Set(ByVal value As String)
            If Me._EdiClmCnt <> value Then
                Me._EdiClmCnt = value
            End If
        End Set
    End Property

    Public Property AR_amt As String
        Get
            Return Me._AR_amt
        End Get
        Set(ByVal value As String)
            If Me._AR_amt <> value Then
                Me._AR_amt = value
            End If
        End Set
    End Property

    Public Property provName As String
        Get
            Return Me._provName
        End Get
        Set(ByVal value As String)
            If Me._provName <> value Then
                Me._provName = value
            End If
        End Set
    End Property

    Public Property pm_ar_queue_txn_id As String
        Get
            Return Me._pm_ar_queue_txn_id
        End Get
        Set(ByVal value As String)
            If Me._pm_ar_queue_txn_id <> value Then
                Me._pm_ar_queue_txn_id = value
            End If
        End Set
    End Property

    Public Property dos As String
        Get
            Return Me._dos
        End Get
        Set(ByVal value As String)
            If Me._dos <> value Then
                Me._dos = value
            End If
        End Set
    End Property

    Public Property claimNo As String
        Get
            Return Me._claimNo
        End Get
        Set(ByVal value As String)
            If Me._claimNo <> value Then
                Me._claimNo = value
            End If
        End Set
    End Property

    Public Property amtCharge As String
        Get
            Return _amtCharge
        End Get
        Set(ByVal value As String)
            If Me._amtCharge <> value Then
                Me._amtCharge = value
            End If
        End Set
    End Property

    Public Property clm_open_amt As String
        Get
            Return Me._clm_open_amt
        End Get
        Set(ByVal value As String)
            If Me._clm_open_amt <> value Then
                Me._clm_open_amt = value
            End If
        End Set
    End Property

    Public Property MinDOS As String
        Get
            Return Me._minDOS
        End Get
        Set(ByVal value As String)
            If Me._minDOS <> value Then
                Me._minDOS = value
            End If
        End Set
    End Property

    Public Property MaxDOS As String
        Get
            Return Me._maxDOS
        End Get
        Set(ByVal value As String)
            If Me._maxDOS <> value Then
                Me._maxDOS = value
            End If
        End Set
    End Property

    Public Property PayerCtrlNumber As String
        Get
            Return Me._Payer_ctrl_num
        End Get
        Set(ByVal value As String)
            If Me._Payer_ctrl_num <> value Then
                Me._Payer_ctrl_num = value
            End If
        End Set
    End Property

    Public Property ThisClaimNotes As String
        Get
            Return Me._this_claim_notes
        End Get
        Set(ByVal value As String)
            If Me._this_claim_notes <> value Then
                Me._this_claim_notes = value
            End If
        End Set
    End Property

    Public Property ClaimSource As String
        Get
            Return Me._ClaimSource
        End Get
        Set(ByVal value As String)
            If Me._ClaimSource <> value Then
                Me._ClaimSource = value
            End If
        End Set
    End Property

    Public Property ext_clm_hdr_id As String
        Get
            Return Me._ext_clm_hdr_id
        End Get
        Set(ByVal value As String)
            If Me._ext_clm_hdr_id <> value Then
                Me._ext_clm_hdr_id = value
            End If
        End Set
    End Property


    Public Property amd_trmt_hdr_id As String
        Get
            Return Me._amd_trmt_hdr_id
        End Get
        Set(ByVal value As String)
            If Me._amd_trmt_hdr_id <> value Then
                Me._amd_trmt_hdr_id = value
            End If
        End Set
    End Property

    Public Property appt_id As String
        Get
            Return Me._appt_id
        End Get
        Set(ByVal value As String)
            If Me._appt_id <> value Then
                Me._appt_id = value
            End If
        End Set
    End Property

    Public Property coun_visit_id As String
        Get
            Return Me._coun_visit_id
        End Get
        Set(ByVal value As String)
            If Me._coun_visit_id <> value Then
                Me._coun_visit_id = value
            End If
        End Set
    End Property


    Public Property pm_visit_id As String
        Get
            Return Me._pm_visit_id
        End Get
        Set(ByVal value As String)
            If Me._pm_visit_id <> value Then
                Me._pm_visit_id = value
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

Public Class StudentInfo
    Private _ErrMsg, _GRPNUM As String
    Private _policyNum, _student_dob, _SubscriberName, _ins_front_att_id, _ins_back_att_id, _AR_Out_att_count, _ar_age, _Followup_date, _Category As String

    Public Property student_dob As String
        Get
            Return Me._student_dob
        End Get
        Set(ByVal value As String)
            If Me._student_dob <> value Then
                Me._student_dob = value
            End If
        End Set
    End Property

    Public Property Category As String
        Get
            Return Me._Category
        End Get
        Set(ByVal value As String)
            If Me._Category <> value Then
                Me._Category = value
            End If
        End Set
    End Property

    Public Property Followup_date As String
        Get
            Return Me._Followup_date
        End Get
        Set(ByVal value As String)
            If Me._Followup_date <> value Then
                Me._Followup_date = value
            End If
        End Set
    End Property

    Public Property ar_age As String
        Get
            Return Me._ar_age
        End Get
        Set(ByVal value As String)
            If Me._ar_age <> value Then
                Me._ar_age = value
            End If
        End Set
    End Property

    Public Property AR_Out_att_count As String
        Get
            Return Me._AR_Out_att_count
        End Get
        Set(ByVal value As String)
            If Me._AR_Out_att_count <> value Then
                Me._AR_Out_att_count = value
            End If
        End Set
    End Property

    Public Property GRPNUM As String
        Get
            Return Me._GRPNUM
        End Get
        Set(ByVal value As String)
            If Me._GRPNUM <> value Then
                Me._GRPNUM = value
            End If
        End Set
    End Property

    Public Property policyNum As String
        Get
            Return Me._policyNum
        End Get
        Set(ByVal value As String)
            If Me._policyNum <> value Then
                Me._policyNum = value
            End If
        End Set
    End Property

    Public Property SubscriberName As String
        Get
            Return Me._SubscriberName
        End Get
        Set(ByVal value As String)
            If Me._SubscriberName <> value Then
                Me._SubscriberName = value
            End If
        End Set
    End Property

    Public Property ins_front_att_id As String
        Get
            Return Me._ins_front_att_id
        End Get
        Set(ByVal value As String)
            If Me._ins_front_att_id <> value Then
                Me._ins_front_att_id = value
            End If
        End Set
    End Property

    Public Property ins_back_att_id As String
        Get
            Return Me._ins_back_att_id
        End Get
        Set(ByVal value As String)
            If Me._ins_back_att_id <> value Then
                Me._ins_back_att_id = value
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
