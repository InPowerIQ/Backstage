
''========================================================================
' Purpose : To Process the Payroll.
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            15-Aug-15        Initial 
'' Revathi.G            05-Oct-15        Change the Model and Implement this page
'' Palani R             23-Oct-15        changed design (Filter condition for Group and Check Start and End Date) for performance issue.
'' Palani R             26-Feb-16        Revisit the page.
'' Palani R             27-Apr-16        To fixed the Testing comments (26-Apr-16)
'' Palani R             31-Aug-16        Give a option for Processed, added Remove and Submit button and increase the precision on the amount column in Additional charges.
'' Saranya A, Palani R  10-Oct-16        Changed confirmation alert into (Yes, No)
'' Palani R             12-Oct-16        Add the loading panel for Report buttons (Pre-Payroll, Print All Checks, Print Net Checks, Print Garnish Check, Print EDAS Txns)
'' Palani R             13-Oct-16        Added Loading panel for PortalAttachments grid when clicked Linkbutton (lnkReportDesc).
'' Nandhinidevi         27-Feb-17        Clientside Conversion.
'' Nandhinidevi         19-Apr-17        Fix the Issue in Amount Column and also Increase the Length of Comment Field.
'' Nandhinidevi         01-May-17        Enter Same Date in From and To Check date Fields.
'' Nandhinidevi         07-Jun-17        Give a Kill Payroll Access to NLCARTER and also remove kill payroll access for YourRepName.
'' Nandhinidevi         13-Jun-17        Give a Kill Payroll Access to NLCARTER
'' Nandhinidevi         14-Jun-17        Remove View Reports Access for YourRepName.
'' Nandhinidevi         26-Oct-17        Added Pre-Payroll Report(Excel).
'' Saranya A            31-Mar-2020      Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration 
'' Saranya A            07-Apr-2020      Changed the trim() after ExecuteNonQuery()
'' Saranya A            27-Apr-2020      Added Sushmitha.S.R changes done on 18-Jun-18 for 
''                                       Added Trial Radbutton and also added in Column.
'' Sabintaj J           01-May-2020      Rdf to Trdx Conversion and TrdxReport calling via New Webservice call.
'' Azhagu Subramaniyan  08-Jun-2020      Rdf to Trdx Conversion for PrePayrollReportExcel.
'' Azhagu Subramaniyan  15-Jun-2020      Rdf to Trdx Conversion for PayrollCheckGarnish Report.
'' Azhagu Subramaniyan  01-Sep-2020      Changed P_VIEW_ONLY=N for PayrollCheckGarnish Report.
'' Divyaeswari R        23-Sep-2020      Changed trigger name from PAY_HDR_ACH_BEF_ROW to PAYROLL_HDR_ACH_INFO_API 
''                                       in GetKillPayroll() function query as given by KKsri.
'' Divyaeswari R        29-Sep-2020      Changed trigger name from PAY_HDR_ACH_BEF_ROW to PAYROLL_HDRS_API 
''                                       in GetKillPayroll() function query as given by KKsri.
'' Divyaeswari R        01-Oct-2020      Rdf to Trdx conversion and Report Calling path via ReportsWS webservice for PayrollInputValidation Pdf report.
'' Nandhini A           05-Oct-2020      Rdf to Telerik Report Conversion. Changed report calling path via new web service for PayrollCheck Report.
'' Nandhini A           23-Nov-2020      Added New Parameter SHOW_DETAILS in PayrollCheck and PayrollCheckGarnish report calling function
''===========================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.IO
Imports System.Web.Services
Imports System.Collections.Generic
Imports ReportsWS

Partial Class Payroll_PayrollWorkQueue
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim PWTRkey As String
    Dim report As New wsBackStage
    Dim GetLogoPath As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbSchCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbcancelPayrollHdr.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbchargeCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbClear.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        hfLogoPath.Value = GetLogoPath.GetServerPath()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function BindPayrollName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_connStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            query = " SELECT " &
                            " cpsv.payroll_sch_id  " &
                            " , cpsv.payroll_name  " &
                            " , TO_CHAR(cpsv.payroll_check_date, 'MM-DD-YYYY')      payroll_check_date " &
                            " , TO_CHAR(cpsv.pay_period_start_date, 'MM-DD-YYYY')   pay_period_start_date " &
                            " , TO_CHAR(cpsv.pay_period_end_date, 'MM-DD-YYYY')     pay_period_end_date " &
                            " , cpsv.pay_period_number  " &
                            " , cpsv.pay_period_number_mtd  " &
                            " , TO_CHAR(cpsv.payroll_date, 'MM-DD-YYYY')            payroll_date " &
                            " , cpsv.client_prc_id  " &
                " FROM " &
                            " client_payroll_schedules_view cpsv " &
                " WHERE " &
                            "  cpsv.payroll_name LIKE '" & matchStr & "%'" &
                " ORDER BY " &
                            " payroll_check_date ASC, cpsv.payroll_name ASC"


            Dim con As New OracleConnection
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPayroll As New OracleDataAdapter(cmd)
            Dim dtPayroll As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daPayroll.Fill(dtPayroll)
                For Each dtRow As DataRow In dtPayroll.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("payroll_name").ToString()
                    itemData.Value = dtRow("payroll_sch_id").ToString()
                    itemData.Attributes("payroll_name") = dtRow("payroll_name").ToString()
                    itemData.Attributes("payroll_sch_id") = dtRow("payroll_sch_id").ToString()
                    itemData.Attributes("payroll_check_date") = dtRow("payroll_check_date").ToString()
                    itemData.Attributes("pay_period_start_date") = dtRow("pay_period_start_date").ToString()
                    itemData.Attributes("pay_period_end_date") = dtRow("pay_period_end_date").ToString()
                    itemData.Attributes("pay_period_number") = dtRow("pay_period_number").ToString()
                    itemData.Attributes("pay_period_number_mtd") = dtRow("pay_period_number_mtd").ToString()
                    itemData.Attributes("payroll_date") = dtRow("payroll_date").ToString()
                    itemData.Attributes("client_prc_id") = dtRow("client_prc_id").ToString()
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
                dtPayroll.Dispose()
                daPayroll.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPayrollTxns(ByVal whereflag As String, ByVal grp_id As String, ByVal fromDate As String, ByVal toDate As String, ByVal CurrentPageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExpList As String) As System.Collections.Generic.IList(Of PayrollTxnid)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim PayrollTxnid As New PayrollTxnid
        Dim query As String = String.Empty
        Dim PayrollTxnidList As New System.Collections.Generic.List(Of PayrollTxnid)
        Dim fromRecNo, toRecNo As Integer
        Dim l_where_cond As String = ""
        Dim sortexpression As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            PayrollTxnid = New PayrollTxnid
            PayrollTxnid.ErrMsg = "Session Expired"
            PayrollTxnidList.Add(PayrollTxnid)
            Return PayrollTxnidList
        End If

        fromRecNo = (CurrentPageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        If filterExpList <> "" Then
            filterExpList = Replace(filterExpList, "description", "UPPER(description)")
        End If

        sortexpression = "ORDER BY " & If(sortExp = String.Empty, "q.check_date,q.legal_name", sortExp) & ", pay_txn_id"

        If whereflag = "PendingOnly" Then
            l_where_cond = " ( " &
                                " pt.status = 'SUBMITTED' " &
                           " OR " &
                                " EXISTS " &
                                    " ( SELECT " &
                                            " 1 " &
                                        " FROM " &
                                            " payroll_hdrs ph " &
                                        " WHERE " &
                                            " ph.pay_txn_id = pt.pay_txn_id " &
                                            " AND pt.status <> 'CANCELLED' " &
                                            " AND  pt.payroll_type <> 'MANUAL' " &
                                            " AND (ph.pay_hdr_status = 'NEW' OR ph.pay_hdr_status = 'EXAMINED') " &
                                    " ) " &
                            " ) " &
                            " AND pt.trial_payroll_flag = 'N' "
        ElseIf whereflag = "New" Then
            l_where_cond = " pt.status = 'NEW' AND pt.trial_payroll_flag = 'N' "
        ElseIf whereflag = "Trial" Then
            l_where_cond = " pt.trial_payroll_flag = 'Y' "
        ElseIf whereflag = "All" Then
            l_where_cond = "1=1"
            If grp_id <> "" Then
                l_where_cond = l_where_cond + " AND cpi.grp_id = " & grp_id
            End If
            If fromDate.ToString <> "" And toDate.ToString <> "" Then
                l_where_cond = l_where_cond + " AND pt.check_date BETWEEN '" & fromDate & "' AND '" & toDate & "'"
            End If
        End If

        Try
            con.Open()
            query = " SELECT * FROM ( " &
                            "SELECT " &
                                                      " q.* " &
                                                      " , Count(*) OVER() PayrollTXNCnt" &
                                                      " , ROW_NUMBER() OVER (  " & sortexpression & " ) rnum " &
                                                      " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM " &
                                            " ( " &
                                      " SELECT   " &
                                                                    " pt.pay_txn_id   " &
                                                                    " , cpi.client_pay_info_id   " &
                                                                    " , ps.payroll_sch_id   " &
                                                                    " , pt.client_prc_id   " &
                                                                    " , (SELECT g.grp_num FROM groups g WHERE g.grp_id = cpi.grp_id) grp_num   " &
                                                                    " , cpi.grp_id    grp_id" &
                                                                    " , pt.check_date  check_date" &
                                                                    " , pt.status   " &
                                                                    " , pt.Payroll_type   " &
                                                                    " , pt.description   " &
                                                                    " , NVL(pt.payroll_message, '')                                 payroll_message   " &
                                                                    " , pt.process_date   " &
                                                                    " , pt.pay_period_number   " &
                                                                    " , pt.trial_payroll_flag " &
                                                                    " , pt.pay_period_number_mtd   " &
                                                                    " , pt.load_def_reg_hours   " &
                                                                    " , pt.block_direct_deposit_flag payrollddFlag  " &
                                                                    " , NVL2(pt.payroll_sch_id , " &
                                                                    "       (SELECT cpsv.payroll_name FROM client_payroll_schedules_view cpsv WHERE cpsv.payroll_sch_id = pt.payroll_sch_id) " &
                                                                    "       , NVL2(pt.client_prc_id , " &
                                                                    "           (SELECT cpc.payroll_name FROM client_payroll_cycles cpc WHERE cpc.client_prc_id = pt.client_prc_id) " &
                                                                    "           , NULL " &
                                                                    "           ) " &
                                                                    "   )	payroll_name " &
                                                                    " , ps.pay_period_start_date   " &
                                                                    " , ps.pay_period_end_date    " &
                                                                    " , (SELECT pu.username FROM portal_users pu WHERE pu.port_user_id = pt.port_user_id) username   " &
                                                                    " , cpi.legal_name  legal_name" &
                                                                    " , cpi.block_direct_deposit_flag clientddFlag  " &
                                                            " FROM   " &
                                                                    " payroll_txns				pt   " &
                                                                    " JOIN client_payroll_info	cpi ON (cpi.client_pay_info_id = pt.client_pay_info_id)   " &
                                                                    " LEFT JOIN payroll_schedules ps	ON (ps.payroll_sch_id = pt.payroll_sch_id)   " &
                                                            " WHERE " & l_where_cond &
                                                            " ) q WHERE  1 = 1 " & filterExpList.ToUpper &
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                PayrollTxnid = New PayrollTxnid
                PayrollTxnid.pay_txn_id = dr("pay_txn_id").ToString()
                PayrollTxnid.client_pay_info_id = dr("client_pay_info_id").ToString
                PayrollTxnid.trial_payroll_flag = dr("trial_payroll_flag").ToString()
                PayrollTxnid.client_prc_id = dr("client_prc_id").ToString()
                PayrollTxnid.grp_num = dr("grp_num").ToString()
                PayrollTxnid.grp_id = dr("grp_id").ToString()
                PayrollTxnid.check_date = Format(dr("check_date"), "MM-dd-yyyy")
                PayrollTxnid.status = dr("status").ToString()
                PayrollTxnid.Payroll_type = dr("Payroll_type").ToString()
                PayrollTxnid.legal_name = dr("legal_name").ToString()
                PayrollTxnid.payroll_name = dr("payroll_name").ToString()
                PayrollTxnid.payroll_sch_id = dr("payroll_sch_id").ToString()
                PayrollTxnid.description = dr("description").ToString()
                If dr("pay_period_start_date").ToString <> "" Then
                    PayrollTxnid.pay_period_start_date = Format(dr("pay_period_start_date"), "MM-dd-yyyy")
                End If
                If dr("pay_period_end_date").ToString <> "" Then
                    PayrollTxnid.pay_period_end_date = Format(dr("pay_period_end_date"), "MM-dd-yyyy")
                End If
                PayrollTxnid.username = dr("username").ToString()
                PayrollTxnid.payroll_message = dr("payroll_message").ToString()
                PayrollTxnid.process_date = Format(dr("process_date"), "MM-dd-yyyy")
                PayrollTxnid.pay_period_number = dr("pay_period_number").ToString()
                PayrollTxnid.pay_period_number_mtd = dr("pay_period_number_mtd").ToString()
                PayrollTxnid.load_def_reg_hours = dr("load_def_reg_hours").ToString()
                PayrollTxnid.clientddFlag = dr("clientddFlag").ToString()
                PayrollTxnid.payrollddFlag = dr("payrollddFlag").ToString()
                PayrollTxnid.RowCount = dr("PayrollTXNCnt").ToString
                PayrollTxnid.ErrMsg = "SUCCESS"
                PayrollTxnidList.Add(PayrollTxnid)
            Next
        Catch ex As Exception
            PayrollTxnid = New PayrollTxnid
            PayrollTxnid.ErrMsg = ex.Message.Replace("""", "'")
            PayrollTxnidList.Add(PayrollTxnid)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PayrollTxnidList
    End Function

    Public Class PayrollTxnid
        Private _client_pay_info_id As Int16
        Private _ErrMsg As String
        Private _grp_num As String
        Private _check_date As String
        Private _status As String
        Private _Payroll_type As String
        Private _legal_name As String
        Private _payroll_name As String
        Private _description As String
        Private _pay_period_start_date As String
        Private _pay_period_end_date As String
        Private _username As String
        Private _payroll_message As String
        Private _process_date As String
        Private _pay_period_number As String
        Private _pay_period_number_mtd As String
        Private _load_def_reg_hours As String
        Private _clientddFlag As String
        Private _payrollddFlag As String
        Private _trial_payroll_flag As String
        Private _RowCount As String
        Private _payroll_sch_id As String
        Private _pay_txn_id As String
        Private _client_prc_id As String
        Private _grp_id As String

        Public Property client_pay_info_id As Int16
            Get
                Return _client_pay_info_id
            End Get
            Set(ByVal value As Int16)
                If Me._client_pay_info_id <> value Then
                    Me._client_pay_info_id = value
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
        Public Property grp_num As String
            Get
                Return _grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property
        Public Property check_date As String
            Get
                Return _check_date
            End Get
            Set(ByVal value As String)
                If Me._check_date <> value Then
                    Me._check_date = value
                End If
            End Set
        End Property
        Public Property status As String
            Get
                Return _status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property
        Public Property Payroll_type As String
            Get
                Return _Payroll_type
            End Get
            Set(ByVal value As String)
                If Me._Payroll_type <> value Then
                    Me._Payroll_type = value
                End If
            End Set
        End Property
        Public Property legal_name As String
            Get
                Return _legal_name
            End Get
            Set(ByVal value As String)
                If Me._legal_name <> value Then
                    Me._legal_name = value
                End If
            End Set
        End Property
        Public Property payroll_name As String
            Get
                Return _payroll_name
            End Get
            Set(ByVal value As String)
                If Me._payroll_name <> value Then
                    Me._payroll_name = value
                End If
            End Set
        End Property
        Public Property description As String
            Get
                Return _description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property
        Public Property pay_period_start_date As String
            Get
                Return _pay_period_start_date
            End Get
            Set(ByVal value As String)
                If Me._pay_period_start_date <> value Then
                    Me._pay_period_start_date = value
                End If
            End Set
        End Property
        Public Property pay_period_end_date As String
            Get
                Return _pay_period_end_date
            End Get
            Set(ByVal value As String)
                If Me._pay_period_end_date <> value Then
                    Me._pay_period_end_date = value
                End If
            End Set
        End Property
        Public Property username As String
            Get
                Return _username
            End Get
            Set(ByVal value As String)
                If Me._username <> value Then
                    Me._username = value
                End If
            End Set
        End Property
        Public Property payroll_message As String
            Get
                Return _payroll_message
            End Get
            Set(ByVal value As String)
                If Me._payroll_message <> value Then
                    Me._payroll_message = value
                End If
            End Set
        End Property
        Public Property process_date As String
            Get
                Return _process_date
            End Get
            Set(ByVal value As String)
                If Me._process_date <> value Then
                    Me._process_date = value
                End If
            End Set
        End Property
        Public Property pay_period_number As String
            Get
                Return _pay_period_number
            End Get
            Set(ByVal value As String)
                If Me._pay_period_number <> value Then
                    Me._pay_period_number = value
                End If
            End Set
        End Property
        Public Property pay_period_number_mtd As String
            Get
                Return _pay_period_number_mtd
            End Get
            Set(ByVal value As String)
                If Me._pay_period_number_mtd <> value Then
                    Me._pay_period_number_mtd = value
                End If
            End Set
        End Property
        Public Property load_def_reg_hours As String
            Get
                Return _load_def_reg_hours
            End Get
            Set(ByVal value As String)
                If Me._load_def_reg_hours <> value Then
                    Me._load_def_reg_hours = value
                End If
            End Set
        End Property
        Public Property clientddFlag As String
            Get
                Return _clientddFlag
            End Get
            Set(ByVal value As String)
                If Me._clientddFlag <> value Then
                    Me._clientddFlag = value
                End If
            End Set
        End Property
        Public Property payrollddFlag As String
            Get
                Return _payrollddFlag
            End Get
            Set(ByVal value As String)
                If Me._payrollddFlag <> value Then
                    Me._payrollddFlag = value
                End If
            End Set
        End Property
        Public Property trial_payroll_flag As String
            Get
                Return _trial_payroll_flag
            End Get
            Set(ByVal value As String)
                If Me._trial_payroll_flag <> value Then
                    Me._trial_payroll_flag = value
                End If
            End Set
        End Property
        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property payroll_sch_id As String
            Get
                Return Me._payroll_sch_id
            End Get
            Set(ByVal value As String)
                If Me._payroll_sch_id <> value Then
                    Me._payroll_sch_id = value
                End If
            End Set
        End Property
        Public Property pay_txn_id As String
            Get
                Return Me._pay_txn_id
            End Get
            Set(ByVal value As String)
                If Me._pay_txn_id <> value Then
                    Me._pay_txn_id = value
                End If
            End Set
        End Property
        Public Property client_prc_id As String
            Get
                Return Me._client_prc_id
            End Get
            Set(ByVal value As String)
                If Me._client_prc_id <> value Then
                    Me._client_prc_id = value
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
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function UpdatePayTxns(ByVal payTxnID As String, ByVal checkDate As String, ByVal Status As String, ByVal desc As String, ByVal payMsg As String, ByVal processDate As String, ByVal payPerNo As Integer, ByVal payPerNoMTD As Integer, ByVal loadDefRegHrs As String, ByVal BlockDDPayrollFlag As String, ByVal cliPrcID As String, ByVal payroll_sch_id As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            Dim updatePayTxnsQuery As String = " BEGIN " & _
                                                            " UPDATE " & _
                                                                          " payroll_txns " & _
                                                                " SET " & _
                                                                          " check_date                  = :P_CHECK_DATE " & _
                                                                          " , status                    = :P_STATUS " & _
                                                                          " , description               = :P_DESCRIPTION " & _
                                                                          " , payroll_message           = :P_PAYROLL_MESSAGE " & _
                                                                          " , process_date              = :P_PROCESS_DATE " & _
                                                                          " , pay_period_number         = :P_PAY_PERIOD_NUMBER " & _
                                                                          " , pay_period_number_mtd     = :P_PAY_PERIOD_NUMBER_MTD " & _
                                                                          " , load_def_reg_hours        = :P_LOAD_DEF_REG_HOURS " & _
                                                                          " , block_direct_deposit_flag = :P_BLOCK_DIRECT_DEPOSIT_FLAG " & _
                                                                          " , client_prc_id             = :P_CLIENT_PRC_ID " & _
                                                                          " , payroll_sch_id            = :P_PAYROLL_SCH_ID " & _
                                                                " WHERE " & _
                                                                          " pay_txn_id = :P_PAY_TXN_ID ; " & _
                                                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                                  " EXCEPTION " & _
                                                              " WHEN OTHERS THEN " & _
                                                                          " :P_MESSAGE := 'Error in Updating - ' || SQLERRM ; " & _
                                                                          " ROLLBACK; " & _
                                                " END ;"

            con.Open()
            cmd = New OracleCommand(updatePayTxnsQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_CHECK_DATE", OracleType.DateTime).Value = CDate(checkDate)
            cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = Status
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = desc
            If payMsg = "" Then
                cmd.Parameters.Add("P_PAYROLL_MESSAGE", OracleType.VarChar, 500).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_PAYROLL_MESSAGE", OracleType.VarChar, 500).Value = payMsg
            End If
            cmd.Parameters.Add("P_PROCESS_DATE", OracleType.DateTime).Value = processDate

            cmd.Parameters.Add("P_PAY_PERIOD_NUMBER", OracleType.Number, 3).Value = payPerNo
            cmd.Parameters.Add("P_PAY_PERIOD_NUMBER_MTD", OracleType.Number, 3).Value = payPerNoMTD
            cmd.Parameters.Add("P_LOAD_DEF_REG_HOURS", OracleType.VarChar, 10).Value = loadDefRegHrs
            cmd.Parameters.Add("P_BLOCK_DIRECT_DEPOSIT_FLAG", OracleType.VarChar, 1).Value = BlockDDPayrollFlag
            cmd.Parameters.Add("P_PAY_TXN_ID", OracleType.Number, 10).Value = payTxnID
            cmd.Parameters.Add("P_CLIENT_PRC_ID", OracleType.Number, 10).Value = IIf(cliPrcID <> "", cliPrcID, DBNull.Value)
            cmd.Parameters.Add("P_PAYROLL_SCH_ID", OracleType.VarChar, 10).Value = IIf(payroll_sch_id <> "", payroll_sch_id, DBNull.Value)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = result + "|" + payTxnID
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPayrollHeader(ByVal PayTxnId As String, ByVal sortExp As String) As System.Collections.Generic.IList(Of PayrollHeader)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim PayrollHeader As New PayrollHeader
        Dim query As String = String.Empty
        Dim PayrollHeaderList As New System.Collections.Generic.List(Of PayrollHeader)
        Dim SortExpressions As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            PayrollHeader = New PayrollHeader
            PayrollHeader.ErrMsg = "Session Expired"
            PayrollHeaderList.Add(PayrollHeader)
            Return PayrollHeaderList
        End If


        SortExpressions = " ORDER BY " & If(sortExp = String.Empty, "q.PAY_HDR_ID DESC", sortExp) & ", PAY_HDR_ID"
        Try
            con.Open()
            query = " SELECT " & _
                                          " q.* " & _
                                          " , Count(*) OVER() PayrollHdrcnt " & _
                                          " , ROW_NUMBER() OVER (  " & SortExpressions & " ) rnum " & _
                                          " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                   " FROM ( " & _
                             "SELECT " & _
                                             " payroll_sch_id " & _
                                             " ,PAYROLL_TYPE " & _
                                             " ,DESCRIPTION " & _
                                             " ,PAY_HDR_STATUS " & _
                                             " ,DRAFT_DATE " & _
                                             " ,PAYROLL_DATE " & _
                                             " ,PAY_START_DATE " & _
                                             " ,PAY_END_DATE " & _
                                             " ,PAY_HDR_ID " & _
                                " FROM " & _
                                            " PAYROLL_HDRS " & _
                                " WHERE " & _
                                            " PAY_TXN_ID = " & PayTxnId & _
                                " ) q "
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                PayrollHeader = New PayrollHeader
                PayrollHeader.payroll_sch_id = dr("payroll_sch_id").ToString()
                PayrollHeader.PAYROLL_TYPE = dr("PAYROLL_TYPE").ToString()
                PayrollHeader.DESCRIPTION = dr("DESCRIPTION").ToString()
                PayrollHeader.PAY_HDR_STATUS = dr("PAY_HDR_STATUS").ToString()
                PayrollHeader.DRAFT_DATE = Format(dr("DRAFT_DATE"), "MM-dd-yyyy")
                PayrollHeader.PAYROLL_TYPE = dr("PAYROLL_TYPE").ToString()
                PayrollHeader.PAYROLL_DATE = Format(dr("PAYROLL_DATE"), "MM-dd-yyyy")
                PayrollHeader.PAY_START_DATE = Format(dr("PAY_START_DATE"), "MM-dd-yyyy")
                PayrollHeader.PAY_END_DATE = Format(dr("PAY_END_DATE"), "MM-dd-yyyy")
                PayrollHeader.PAY_HDR_ID = dr("PAY_HDR_ID").ToString()
                PayrollHeader.RowCount = dr("PayrollHdrcnt").ToString()
                PayrollHeader.ErrMsg = "SUCCESS"
                PayrollHeaderList.Add(PayrollHeader)
            Next
        Catch ex As Exception
            PayrollHeader = New PayrollHeader
            PayrollHeader.ErrMsg = ex.Message.Replace("""", "'")
            PayrollHeaderList.Add(PayrollHeader)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PayrollHeaderList
    End Function

    Public Class PayrollHeader
        Private _ErrMsg As String
        Private _payroll_sch_id As String
        Private _PAYROLL_TYPE As String
        Private _DESCRIPTION As String
        Private _PAY_HDR_STATUS As String
        Private _DRAFT_DATE As String
        Private _PAYROLL_DATE As String
        Private _PAY_START_DATE As String
        Private _PAY_END_DATE As String
        Private _PAY_HDR_ID As String
        Private _RowCount As String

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
        Public Property payroll_sch_id As String
            Get
                Return Me._payroll_sch_id
            End Get
            Set(ByVal value As String)
                If Me._payroll_sch_id <> value Then
                    Me._payroll_sch_id = value
                End If
            End Set
        End Property
        Public Property PAYROLL_TYPE As String
            Get
                Return Me._PAYROLL_TYPE
            End Get
            Set(ByVal value As String)
                If Me._PAYROLL_TYPE <> value Then
                    Me._PAYROLL_TYPE = value
                End If
            End Set
        End Property
        Public Property DESCRIPTION As String
            Get
                Return Me._DESCRIPTION
            End Get
            Set(ByVal value As String)
                If Me._DESCRIPTION <> value Then
                    Me._DESCRIPTION = value
                End If
            End Set
        End Property
        Public Property PAY_HDR_STATUS As String
            Get
                Return Me._PAY_HDR_STATUS
            End Get
            Set(ByVal value As String)
                If Me._PAY_HDR_STATUS <> value Then
                    Me._PAY_HDR_STATUS = value
                End If
            End Set
        End Property
        Public Property DRAFT_DATE As String
            Get
                Return Me._DRAFT_DATE
            End Get
            Set(ByVal value As String)
                If Me._DRAFT_DATE <> value Then
                    Me._DRAFT_DATE = value
                End If
            End Set
        End Property
        Public Property PAYROLL_DATE As String
            Get
                Return Me._PAYROLL_DATE
            End Get
            Set(ByVal value As String)
                If Me._PAYROLL_DATE <> value Then
                    Me._PAYROLL_DATE = value
                End If
            End Set
        End Property
        Public Property PAY_START_DATE As String
            Get
                Return Me._PAY_START_DATE
            End Get
            Set(ByVal value As String)
                If Me._PAY_START_DATE <> value Then
                    Me._PAY_START_DATE = value
                End If
            End Set
        End Property
        Public Property PAY_END_DATE As String
            Get
                Return Me._PAY_END_DATE
            End Get
            Set(ByVal value As String)
                If Me._PAY_END_DATE <> value Then
                    Me._PAY_END_DATE = value
                End If
            End Set
        End Property
        Public Property RowCount As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property PAY_HDR_ID As String
            Get
                Return Me._PAY_HDR_ID
            End Get
            Set(ByVal value As String)
                If Me._PAY_HDR_ID <> value Then
                    Me._PAY_HDR_ID = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetProcess(ByVal pay_txn_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim retval As String

        If HttpContext.Current.Session("username") Is Nothing Then
            retval = "Session Expired"
            Return retval
        End If

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("payroll_pkg.pop_payroll_hdr", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_PAY_TXN_ID", OracleType.Number, 10).Value = pay_txn_id
            cmd.ExecuteNonQuery()
            retval = "SUCCESS"
        Catch ex As Exception
            retval = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return retval
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPayrollReports(ByVal Pay_hdr_id As String, ByVal GrpId As String) As System.Collections.Generic.IList(Of PayrollReports)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim dareport As New OracleDataAdapter
        Dim dsreport As New DataSet()
        Dim PayrollReports As New PayrollReports
        Dim query As String = String.Empty
        Dim PayrollReportList As New System.Collections.Generic.List(Of PayrollReports)
        Dim SortExpressions As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            PayrollReports = New PayrollReports
            PayrollReports.ErrMsg = "Session Expired"
            PayrollReportList.Add(PayrollReports)
            Return PayrollReportList
        End If

        Try
            con.Open()
            query = " SELECT " & _
                            " CASE WHEN pat.port_att_typ_code IN ('PAY_401K_MASSMUTUAL','PAY_401K_ADP') THEN " & _
                                  " pa.file_name || ' (' || pat.description || ')' " & _
                                         " ELSE " & _
                                  " pat.description " & _
                           " END description " & _
                                    " , pa.port_att_id " & _
                                    " , (SELECT DECODE(COUNT(*), 0, 'Y', 'N') FROM view_rules vr " & _
                                    " WHERE vr.grp_id = " & GrpId & _
                                    " )  enable_link " & _
                            " FROM " & _
                                 " portal_attachments pa " & _
                                 " JOIN portal_attachment_types pat ON (pat.port_att_typ_id = pa.port_att_typ_id) " & _
                            " WHERE " & _
                                 " pa.pay_hdr_id = " & Pay_hdr_id & _
                            " ORDER BY  " & _
                                 " pat.display_order "


            cmd = New OracleCommand(query, con)
            dareport.SelectCommand = cmd
            dareport.Fill(dsreport)


            For Each dr As DataRow In dsreport.Tables(0).Rows
                PayrollReports = New PayrollReports
                PayrollReports.port_att_id = dr("port_att_id").ToString()
                PayrollReports.description = dr("description").ToString()
                PayrollReports.enable_link = dr("enable_link").ToString()
                PayrollReports.ErrMsg = "SUCCESS"
                PayrollReportList.Add(PayrollReports)
            Next
        Catch ex As Exception
            PayrollReports = New PayrollReports
            PayrollReports.ErrMsg = ex.Message.Replace("""", "'")
            PayrollReportList.Add(PayrollReports)
        Finally
            dsreport.Clear()
            dareport.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PayrollReportList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPortAttachment(ByVal PortAttID As String) As String
        Dim Result As String = ""
        Dim con As OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim Report_file_name As New OracleParameter
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("username") Is Nothing Then
            Result = "Session Expired"
            Return Result
        End If

        If PortAttID <> "" Then
            Try
                con.Open()
                cmd = New OracleCommand("portal_pkg.exp_port_attachment", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_PORT_ATT_ID", OracleType.VarChar, 45).Value = PortAttID
                Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
                Report_file_name.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(Report_file_name)
                cmd.ExecuteNonQuery()

                Report_file_name.Value = Report_file_name.Value.ToString().Trim()

                Result = "SUCCESS" + "|" + Report_file_name.Value.ToString
            Catch ex As Exception
                Result = ex.Message.ToString.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try

        End If

        Return Result
    End Function

    Public Class PayrollReports
        Private _ErrMsg As String
        Private _port_att_id As String
        Private _description As String
        Private _enable_link As String
        Private _PAY_HDR_ID As String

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
        Public Property port_att_id As String
            Get
                Return Me._port_att_id
            End Get
            Set(ByVal value As String)
                If Me._port_att_id <> value Then
                    Me._port_att_id = value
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
        Public Property enable_link As String
            Get
                Return Me._enable_link
            End Get
            Set(ByVal value As String)
                If Me._enable_link <> value Then
                    Me._enable_link = value
                End If
            End Set
        End Property
        Public Property PAY_HDR_ID As String
            Get
                Return Me._PAY_HDR_ID
            End Get
            Set(ByVal value As String)
                If Me._PAY_HDR_ID <> value Then
                    Me._PAY_HDR_ID = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function garnishCheckCount(ByVal PayTxnID As String) As String
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim L_query As String = ""
        Dim cmd As New OracleCommand
        Dim l_err_msg As String = ""
        Dim garnishcount As String = ""
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("username") Is Nothing Then
            Result = "Session Expired"
            Return Result
        End If

        Try
            L_query = String.Format(" SELECT " & _
                                            " COUNT(*)   " & _
                                     " FROM " & _
                                            " payroll_hdrs ph " & _
                                            " , payroll_garnish_txns  pgt " & _
                                     " WHERE " & _
                                            " ph.pay_hdr_status <> 'CANCELLED'" & _
                                            " AND ph.pay_hdr_id = pgt.pay_hdr_id" & _
                                            " AND ph.pay_txn_id = {0} ", PayTxnID.ToString
                                    )


            con.Open()
            cmd = New OracleCommand(L_query, con)
            garnishcount = cmd.ExecuteScalar.ToString
            l_err_msg = "SUCCESS"
            Result = l_err_msg + "|" + garnishcount
        Catch ex As Exception
            Result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return Result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRemoveProcess(ByVal pay_txn_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim retVal As String

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("cleanup_payroll_txns_sri", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_PAY_TXN_ID", OracleType.Number, 10).Value = pay_txn_id
            cmd.ExecuteNonQuery()
            retVal = "SUCCESS"
        Catch ex As Exception
            retVal = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return retVal
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRemoveSubmitProcess(ByVal pay_txn_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim retVal As String
        Dim ErrorMsg As OracleParameter
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If

        Try
            Dim RemoveSubQuery As String = " BEGIN " & _
                                                    " /* -- Call the clean up Procedure for Remove hdrs operation */ " & _
                                                    " cleanup_payroll_txns_sri( :P_PAY_TXN_ID ) ; " & _
                                                    " /* -- Update the Txn Status to SUBMITTED */ " & _
                                                    " UPDATE payroll_txns SET status = 'SUBMITTED' WHERE pay_txn_id = :P_PAY_TXN_ID ; " & _
                                                    " :P_MESSAGE := 'SUCCESS' ; " & _
                                            " EXCEPTION " & _
                                                    " WHEN OTHERS THEN " & _
                                                        " :P_MESSAGE := 'ERROR IN REMOVE AND SUBMIT - ' || SQLERRM ; " & _
                                                        " ROLLBACK; " & _
                                            " END; "

            con.Open()
            cmd = New OracleCommand(RemoveSubQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PAY_TXN_ID", OracleType.VarChar, 10).Value = pay_txn_id

            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)
            cmd.ExecuteNonQuery()

            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()

            If ErrorMsg.Value = "SUCCESS" Then
                retVal = "SUCCESS"
            Else
                retVal = ErrorMsg.Value.ToString.Replace("""", "'")
            End If
        Catch ex As Exception
            retVal = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return retVal
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFinalProcess(ByVal Pay_Hdr_id As String, ByVal pay_txn_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim retVal As String
        Dim ErrMsg As OracleParameter
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If
        Try
            Dim SQuery As String = " DECLARE " & _
                                             " l_cnt		        NUMBER ; " & _
                                             " l_port_txn_type_id	NUMBER ; " & _
                                             " l_port_user_id	    NUMBER ; " & _
                                   " BEGIN " & _
                                           " /* Create Portal Txn Request to process final payroll steps */ " & _
                                           " /*  Before creating, look for any request for this payroll hdr */ " & _
                                           " SELECT " & _
                                                        " Count(*) " & _
                                           " INTO " & _
                                                        " l_cnt " & _
                                           " FROM " & _
                                                        " portal_transactions " & _
                                           " WHERE " & _
                                                        " pay_hdr_id = :P_PAY_HDR_ID ; " & _
                                           " SELECT " & _
                                                        " port_user_id " & _
                                           " INTO " & _
                                                        " l_port_user_id  " & _
                                           " FROM " & _
                                                        " portal_users " & _
                                           " WHERE " & _
                                                        " username = 'PORTAL_ECS'; " & _
                                            " IF l_cnt = 0 THEN " & _
                                                " /*  Get the Portal Txn Type ID for PROCPAYHDR */ " & _
                                                " SELECT " & _
                                                        " port_txn_type_id " & _
                                                " INTO " & _
                                                        " l_port_txn_type_id " & _
                                                " FROM " & _
                                                        " portal_txn_types " & _
                                                " WHERE " & _
                                                        " port_txn_type_code = 'PROCPAYHDR'; " & _
                                                " INSERT INTO " & _
                                                       " portal_transactions ( " & _
                                                                 " complete_flag " & _
                                                                 " , status " & _
                                                                 " , port_txn_type_id " & _
                                                                 " , port_user_id" & _
                                                                 " , pay_hdr_id " & _
                                                                 " , pay_txn_id " & _
                                                              " ) " & _
                                                        " VALUES ( " & _
                                                                " 'N' " & _
                                                                " , 'SUBMITTED' " & _
                                                                " , l_port_txn_type_id " & _
                                                                " , l_port_user_id " & _
                                                                " , :P_PAY_HDR_ID " & _
                                                                " , :P_PAY_TXN_ID " & _
                                                                " ); " & _
                                                " COMMIT; " & _
                                            "END IF; " & _
                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                                            " EXCEPTION " & _
                                                " 	WHEN OTHERS THEN " & _
                                                            " :P_MESSAGE := 'Error in Final Process ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                   " END ; "

            con.Open()
            cmd = New OracleCommand(SQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PAY_HDR_ID", OracleType.Number, 10).Value = Pay_Hdr_id
            cmd.Parameters.Add("P_PAY_TXN_ID", OracleType.Number, 10).Value = pay_txn_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                retVal = "SUCCESS"
            Else
                retVal = ErrMsg.Value.ToString.Replace("""", "'")
            End If
        Catch ex As Exception
            retVal = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetChangetoConversion(ByVal Pay_Hdr_id As String, ByVal pay_txn_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim retVal As String
        Dim ErrMsg As OracleParameter
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If
        Try
            Dim SQuery As String = " BEGIN " & _
                                       " UPDATE " & _
                                                    " payroll_hdrs " & _
                                       " SET " & _
                                                 " pay_hdr_status = 'PROCESSED' " & _
                                                 " , payroll_type = 'CONVERSION' " & _
                                       " WHERE " & _
                                                  " pay_hdr_id  = :P_PAY_HDR_ID ; " & _
                                       " UPDATE " & _
                                                    " payroll_txns " & _
                                       " SET " & _
                                                 " payroll_type = 'CONVERSION' " & _
                                       " WHERE " & _
                                                  " pay_txn_id = :P_PAY_TXN_ID ; " & _
                                       " COMMIT; " & _
                                       " :P_MESSAGE := 'SUCCESS' ; " & _
                                   " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'Error in Conversion ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                   " END; "

            con.Open()
            cmd = New OracleCommand(SQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PAY_HDR_ID", OracleType.Number, 10).Value = Pay_Hdr_id
            cmd.Parameters.Add("P_PAY_TXN_ID", OracleType.Number, 10).Value = pay_txn_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            retVal = "SUCCESS"
            If ErrMsg.Value = "SUCCESS" Then
                retVal = "SUCCESS"
            Else
                retVal = ErrMsg.Value.ToString.Replace("""", "'")
            End If
        Catch ex As Exception
            retVal = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAdditionalCharges(ByVal PayHdrId As String, ByVal sortExp As String, ByVal filterexpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PayrollAdditionalchrg)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim PayrollAdditionalchrg As New PayrollAdditionalchrg
        Dim query As String = String.Empty
        Dim PayrollAdditionalchrgList As New System.Collections.Generic.List(Of PayrollAdditionalchrg)
        Dim SortExpressions As String = ""
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim sortexpression As String

        If HttpContext.Current.Session("username") Is Nothing Then
            PayrollAdditionalchrg = New PayrollAdditionalchrg
            PayrollAdditionalchrg.ErrMsg = "Session Expired"
            PayrollAdditionalchrgList.Add(PayrollAdditionalchrg)
            Return PayrollAdditionalchrgList
        End If

        For Each expression As GridFilterExpression In filterexpressionList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExp <> "" Then
            sortexpression = " ORDER BY " & sortExp & ", PAY_ADDL_CHG_CODE"
        Else
            sortexpression = " ORDER BY PAY_ADDL_CHG_CODE "
        End If

        Try
            con.Open()
            query = " SELECT " & _
                                          " q.* " & _
                                          " , ROW_NUMBER() OVER (  " & sortexpression & " ) rnum " & _
                                          " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                   " FROM ( " & _
                       "SELECT " & _
                                             " pch.PAY_ADDL_CHG_CODE " & _
                                             " ,pac.AMOUNT " & _
                                             " ,pac.COMMENTS " & _
                                             " ,pac.STATUS " & _
                                             " ,pac.ADJUST_FOR " & _
                                             " ,pch.DESCRIPTION " & _
                                             " ,pac.PAY_ADDL_CHG_ID " & _
                                             " ,pac.PAY_ADDL_CHG_CODE_ID " & _
                                " FROM " & _
                                            " PAYROLL_ADDITIONAL_CHARGES pac" & _
                                            " JOIN PAY_ADDL_CHARGE_CODES pch ON (pch.PAY_ADDL_CHG_CODE_ID = pac.PAY_ADDL_CHG_CODE_ID)   " & _
                                " WHERE " & _
                                            " pac.PAY_HDR_ID = " & PayHdrId & " AND ADJUST_FOR = 'THIS_PAY'" & l_filterExpression.ToUpper & _
                                " ) q "
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                PayrollAdditionalchrg = New PayrollAdditionalchrg
                PayrollAdditionalchrg.PAY_ADDL_CHG_CODE = dr("PAY_ADDL_CHG_CODE").ToString()
                PayrollAdditionalchrg.AMOUNT = String.Format("{0:n2}", dr("AMOUNT"))
                PayrollAdditionalchrg.COMMENTS = dr("COMMENTS").ToString()
                PayrollAdditionalchrg.STATUS = dr("STATUS").ToString()
                PayrollAdditionalchrg.ADJUST_FOR = dr("ADJUST_FOR").ToString()
                PayrollAdditionalchrg.DESCRIPTION = dr("DESCRIPTION").ToString()
                PayrollAdditionalchrg.PAY_ADDL_CHG_ID = dr("PAY_ADDL_CHG_ID").ToString()
                PayrollAdditionalchrg.PAY_ADDL_CHG_CODE_ID = dr("PAY_ADDL_CHG_CODE_ID").ToString()
                PayrollAdditionalchrg.ErrMsg = "SUCCESS"
                PayrollAdditionalchrgList.Add(PayrollAdditionalchrg)
            Next
        Catch ex As Exception
            PayrollAdditionalchrg = New PayrollAdditionalchrg
            PayrollAdditionalchrg.ErrMsg = ex.Message.Replace("""", "'")
            PayrollAdditionalchrgList.Add(PayrollAdditionalchrg)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PayrollAdditionalchrgList
    End Function

    Public Class PayrollAdditionalchrg
        Private _PAY_ADDL_CHG_CODE As String
        Private _AMOUNT As String
        Private _COMMENTS As String
        Private _STATUS As String
        Private _ADJUST_FOR As String
        Private _DESCRIPTION As String
        Private _ErrMsg As String
        Private _PAY_ADDL_CHG_ID As String
        Private _PAY_ADDL_CHG_CODE_ID As String

        Public Property PAY_ADDL_CHG_CODE As String
            Get
                Return Me._PAY_ADDL_CHG_CODE
            End Get
            Set(ByVal value As String)
                If Me._PAY_ADDL_CHG_CODE <> value Then
                    Me._PAY_ADDL_CHG_CODE = value
                End If
            End Set
        End Property

        Public Property AMOUNT As String
            Get
                Return Me._AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._AMOUNT <> value Then
                    Me._AMOUNT = value
                End If
            End Set
        End Property

        Public Property COMMENTS As String
            Get
                Return Me._COMMENTS
            End Get
            Set(ByVal value As String)
                If Me._COMMENTS <> value Then
                    Me._COMMENTS = value
                End If
            End Set
        End Property

        Public Property STATUS As String
            Get
                Return Me._STATUS
            End Get
            Set(ByVal value As String)
                If Me._STATUS <> value Then
                    Me._STATUS = value
                End If
            End Set
        End Property

        Public Property ADJUST_FOR As String
            Get
                Return Me._ADJUST_FOR
            End Get
            Set(ByVal value As String)
                If Me._ADJUST_FOR <> value Then
                    Me._ADJUST_FOR = value
                End If
            End Set
        End Property

        Public Property DESCRIPTION As String
            Get
                Return Me._DESCRIPTION
            End Get
            Set(ByVal value As String)
                If Me._DESCRIPTION <> value Then
                    Me._DESCRIPTION = value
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

        Public Property PAY_ADDL_CHG_ID As String
            Get
                Return Me._PAY_ADDL_CHG_ID
            End Get
            Set(ByVal value As String)
                If Me._PAY_ADDL_CHG_ID <> value Then
                    Me._PAY_ADDL_CHG_ID = value
                End If
            End Set
        End Property

        Public Property PAY_ADDL_CHG_CODE_ID As String
            Get
                Return Me._PAY_ADDL_CHG_CODE_ID
            End Get
            Set(ByVal value As String)
                If Me._PAY_ADDL_CHG_CODE_ID <> value Then
                    Me._PAY_ADDL_CHG_CODE_ID = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function UpdatePayrollHdr(ByVal pay_hdr_id As String, ByVal PayhdrStatus As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        Dim ErrMsg As OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            Dim UpdatePayHdrQuery As String = " BEGIN " & _
                                                        " UPDATE " & _
                                                                    " PAYROLL_HDRS  " & _
                                                        " SET " & _
                                                                    " PAY_HDR_STATUS  = :P_PAY_HDR_STATUS " & _
                                                        " WHERE " & _
                                                                    " pay_hdr_id = :P_PAY_HDR_ID ; " & _
                                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                                            " EXCEPTION " & _
                                                        " WHEN OTHERS THEN " & _
                                                                      " :P_MESSAGE := 'Error in Updating - ' || SQLERRM ; " & _
                                                                      " ROLLBACK ; " & _
                                            " END ;"
            con.Open()
            cmd = New OracleCommand(UpdatePayHdrQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_PAY_HDR_ID", OracleType.VarChar, 10).Value = pay_hdr_id
            cmd.Parameters.Add("P_PAY_HDR_STATUS", OracleType.VarChar, 10).Value = PayhdrStatus
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                result = "SUCCESS" + "|" + pay_hdr_id
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindPayrollAdditionalChrg(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " & _
                            " PAY_ADDL_CHG_CODE_ID  " & _
                            " , DESCRIPTION  " & _
                            " , PAY_ADDL_CHG_CODE" & _
                " FROM " & _
                            " PAY_ADDL_CHARGE_CODES "

        Dim con As New OracleConnection
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daPayroll As New OracleDataAdapter(cmd)
        Dim dtPayroll As New DataTable()
        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daPayroll.Fill(dtPayroll)

            For Each dtRow As DataRow In dtPayroll.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("PAY_ADDL_CHG_CODE_ID").ToString()
                itemData.Text = dtRow("PAY_ADDL_CHG_CODE").ToString()
                itemData.Attributes("DESCRIPTION") = dtRow("DESCRIPTION").ToString()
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
            dtPayroll.Dispose()
            daPayroll.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAdditionalChargesave(ByVal mode As String, ByVal Amount As String, ByVal comments As String, ByVal Pay_hdr_id As String, ByVal chargecodeId As String, ByVal adjustfor As String, ByVal Status As String, ByVal clientPayInfoId As String, ByVal PaychrgeIDParam As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        Dim Query As String = ""
        Dim ErrMsg, PaychrgeID As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            Query = " BEGIN " & _
                         " IF :P_MODE = 'INSERT' THEN " & _
                                    " INSERT INTO " & _
                                                " PAYROLL_ADDITIONAL_CHARGES ( " & _
                                                        "   AMOUNT " & _
                                                        " , COMMENTS " & _
                                                        " , PAY_HDR_ID " & _
                                                        " , PAY_ADDL_CHG_CODE_ID " & _
                                                        " , ADJUST_FOR " & _
                                                        " , STATUS " & _
                                                        " , CLIENT_PAY_INFO_ID" & _
                                                        " ) " & _
                                                " VALUES ( " & _
                                                        "    :P_AMOUNT " & _
                                                        "  , :P_COMMENTS " & _
                                                        "  , :P_PAY_HDR_ID " & _
                                                        "  , :P_PAY_ADDL_CHG_CODE_ID " & _
                                                        "  , :P_ADJUST_FOR  " & _
                                                        "  , :P_STATUS  " & _
                                                         " , :P_CLIENT_PAY_INFO_ID" & _
                                                        "  )  " & _
                                                " RETURNING PAY_ADDL_CHG_ID INTO :P_PAY_ADDL_CHG_ID ; " & _
                             " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                                        " UPDATE " & _
                                                                   " PAYROLL_ADDITIONAL_CHARGES " & _
                                                        " SET " & _
                                                            " AMOUNT                      = :P_AMOUNT " & _
                                                            " , COMMENTS                  = :P_COMMENTS " & _
                                                            " , PAY_ADDL_CHG_CODE_ID      = :P_PAY_ADDL_CHG_CODE_ID " & _
                                                        " WHERE " & _
                                                            " PAY_ADDL_CHG_ID             = :P_PAY_ADDL_CHG_ID ; " & _
                            " ELSIF :P_MODE = 'DELETE' THEN " & _
                                                        " DELETE FROM PAYROLL_ADDITIONAL_CHARGES WHERE PAY_ADDL_CHG_ID = :P_PAY_ADDL_CHG_ID ; " & _
                            " END IF ; " & _
                                                " 	:P_MESSAGE := 'SUCCESS' ; " & _
                            " EXCEPTION " & _
                                                " 	WHEN OTHERS THEN " & _
                                                            " :P_MESSAGE := 'ERROR in Manage Payroll Additional Charges ' || SQLERRM ; " & _
                            " ROLLBACK ; " & _
                      " END ; "
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            PaychrgeID = New OracleParameter("P_PAY_ADDL_CHG_ID", OracleType.Number, 10)
            PaychrgeID.Direction = Data.ParameterDirection.InputOutput
            PaychrgeID.Value = IIf(PaychrgeIDParam = "", DBNull.Value, PaychrgeIDParam)
            cmd.Parameters.Add(PaychrgeID)
            cmd.Parameters.Add("P_AMOUNT", OracleType.Number, 12).Value = IIf(Amount <> "", Amount, DBNull.Value)
            cmd.Parameters.Add("P_COMMENTS", OracleType.VarChar, 128).Value = IIf(comments <> "", comments, DBNull.Value)
            cmd.Parameters.Add("P_PAY_HDR_ID", OracleType.Number, 10).Value = IIf(Pay_hdr_id <> "", Pay_hdr_id, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_PAY_ADDL_CHG_CODE_ID", OracleType.Number, 10).Value = IIf(chargecodeId <> "", chargecodeId, DBNull.Value)
            cmd.Parameters.Add("P_ADJUST_FOR", OracleType.VarChar, 10).Value = adjustfor
            cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = Status
            cmd.Parameters.Add("P_CLIENT_PAY_INFO_ID", OracleType.Number, 10).Value = IIf(clientPayInfoId <> "", clientPayInfoId, DBNull.Value)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If mode <> "DELETE" Then
                    result = result + "|" + PaychrgeID.Value.ToString
                End If
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.InnerException.Message.ToString.Replace("""", "'")
        Finally

            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetKillPayroll(ByVal P_PAY_HDR_ID As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim retVal As String
        Dim ErrMsg As OracleParameter
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            Dim Query As String = " DECLARE " &
                                        " l_del_pay_hdr_id  NUMBER := :P_PAY_HDR_ID ; " &
                                    " BEGIN " &
                                        "  /* Check to see if the user really wants to delete the payroll */ " &
                                        " /* Disable trigger */ " &
                                        " /* Users TLBICHLER, YourRepName, ECS and NLCARTER have access to this following DDL */" &
                                        " EXECUTE IMMEDIATE 'ALTER TRIGGER ECS.PAYROLL_HDRS_API DISABLE' ; " &
                                        " EXECUTE IMMEDIATE 'ALTER TRIGGER ECS.PAYROLL_HDR_ACH_INFO_API DISABLE' ; " &
                                        " UPDATE " &
                                            " payroll_hdrs " &
                                        " SET  " &
                                            " pay_hdr_status = 'NEW'  " &
                                        " WHERE  " &
                                            " pay_hdr_id IN ( " &
                                                            " SELECT " &
                                                                " ph.pay_hdr_id " &
                                                            " FROM " &
                                                                " payroll_hdrs     this_ph " &
                                                                " , payroll_txns   pt " &
                                                                " , payroll_hdrs   ph " &
                                                            " WHERE " &
                                                                " this_ph.pay_txn_id = pt.processed_pay_txn_id " &
                                                                " AND pt.pay_txn_id = ph.pay_txn_id " &
                                                                " AND ph.pay_hdr_status = 'PROCESSED' " &
                                                                " AND this_ph.pay_hdr_id = l_del_pay_hdr_id /* Need to modify for every request */ " &
                                                            " ) ; " &
                                        " /* Remove payroll txn */  " &
                                        " ach_pkg.ach_remove_pay_txn ( P_PAY_HDR_ID => l_del_pay_hdr_id ); " &
                                        " /* Change the status of Payroll_hdr_ach_info */  " &
                                        " UPDATE payroll_hdr_ach_info SET status = 'NEW' WHERE pay_hdr_id = l_del_pay_hdr_id ; " &
                                        " /*  Change status to NEW to start deleting */  " &
                                        " UPDATE payroll_hdrs SET pay_hdr_status = 'NEW' WHERE pay_hdr_id = l_del_pay_hdr_id ; " &
                                        " /* Void Garnishment and Payroll Live Checks */ " &
                                        " UPDATE " &
                                            " payroll_check_register " &
                                        " SET " &
                                            " void_date = TRUNC(SYSDATE) " &
                                            " , void_amount = check_amount " &
                                            " , status = 'VOID' " &
                                            " , memo = 'REQUESTED BY ' || user     /*  Need to modify for every request  */ " &
                                            " , positive_pay_date = NULL " &
                                        " WHERE " &
                                            " pay_chk_reg_id IN  " &
                                                            " ( " &
                                                                " SELECT " &
                                                                    " pcr.pay_chk_reg_id " &
                                                                " FROM " &
                                                                    " payroll_check_register  pcr " &
                                                                " WHERE " &
                                                                    " pcr.pay_gar_txn_id IN  " &
                                                                    " ( " &
                                                                        " SELECT pay_gar_txn_id FROM payroll_garnish_txns WHERE pay_hdr_id = l_del_pay_hdr_id  /*  Payroll Header ID (Ref ID) */ " &
                                                                    " ) " &
                                                                    " OR " &
                                                                    " pcr.pay_chk_txn_id IN  " &
                                                                    " ( " &
                                                                        " SELECT pay_chk_txn_id FROM payroll_check_txns WHERE pay_hdr_id = l_del_pay_hdr_id /* Payroll Header ID (Ref ID) */ " &
                                                                    " ) " &
                                                            " ); " &
                                        " COMMIT; " &
                                        " EXECUTE IMMEDIATE 'ALTER TRIGGER ECS.PAYROLL_HDR_ACH_INFO_API ENABLE' ; " &
                                        " EXECUTE IMMEDIATE 'ALTER TRIGGER ECS.PAYROLL_HDRS_API ENABLE' ; " &
                                        " :P_MESSAGE := 'SUCCESS' ; " &
                                    " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                                " EXECUTE IMMEDIATE 'ALTER TRIGGER ECS.PAYROLL_HDR_ACH_INFO_API ENABLE' ; " &
                                                " EXECUTE IMMEDIATE 'ALTER TRIGGER ECS.PAYROLL_HDRS_API ENABLE' ; " &
                                                " :P_MESSAGE := 'ERROR in KillPayroll' || SQLERRM ; " &
                                                " ROLLBACK ; " &
                                    " END ; "

            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PAY_HDR_ID", OracleType.Number, 10).Value = P_PAY_HDR_ID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                retVal = "SUCCESS"
            Else
                retVal = ErrMsg.Value.ToString.Replace("""", "'")
            End If
        Catch ex As Exception
            retVal = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function Regeneratebtn(ByVal pay_hdr_id As String, ByVal Pay_hdr_status As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim retVal As String
        Dim ErrMsg As OracleParameter
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            Dim SQuery As String = " DECLARE " & _
                                             " l_portal_att_id NUMBER ; " & _
                                              " l_ErrMsg      VARCHAR2(200) ; " & _
                                   " BEGIN " & _
                                           " /* Disallow if the status is not NEW or SUBMITTED */ " & _
                                          " IF '" & Pay_hdr_status & "' NOT IN ('NEW', 'SUBMITTED') THEN " & _
                                                " :P_MESSAGE := 'You can not regenerate this Invoice' ;  " & _
                                                " RETURN ; " & _
                                          " ELSE " & _
                                                   " DELETE FROM portal_attachments WHERE pay_hdr_id = " & pay_hdr_id & "  " & _
                                                   " AND port_att_typ_id in ( " & _
                                                                                  " SELECT " & _
                                                                                               " port_att_typ_id " & _
                                                                                  " FROM " & _
                                                                                              " portal_attachment_types " & _
                                                                                  " WHERE " & _
                                                                                              " port_att_typ_code='PAY_INVOICE'); " & _
                                          " /* Regenerate the report */ " & _
                                              " portal_pkg.create_report_object(" & _
                                                        " P_DOC_ID  =>  " & pay_hdr_id & " " & _
                                                        " , P_DOC_TYPE => 'PAY_INVOICE' " & _
                                                        " , P_ERR_MSG => l_ErrMsg " & _
                                                        " , P_PORT_ATT_ID => l_portal_att_id ) ; " & _
                                         " IF l_ErrMsg <> 'OK' THEN" & _
                                             " :P_MESSAGE := 'Error: ' || l_ErrMsg ; " & _
                                             " ROLLBACK ; " & _
                                             " RETURN ; " & _
                                         " ELSE " & _
                                                " COMMIT ; " & _
                                         " END IF ; " & _
                                         " END IF ; " & _
                                         " :P_MESSAGE := 'SUCCESS' ; " & _
                                         " EXCEPTION " & _
                                                " 	WHEN OTHERS THEN " & _
                                                            " :P_MESSAGE := 'ERROR in Regeneration' || SQLERRM ; " & _
                                         " ROLLBACK ; " & _
                             " END; "

            con.Open()
            cmd = New OracleCommand(SQuery, con)
            cmd.CommandType = Data.CommandType.Text
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                retVal = "SUCCESS"
            Else
                retVal = ErrMsg.Value.ToString.Replace("""", "'")
            End If
        Catch ex As Exception
            retVal = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGarnishcheckcodes(ByVal PayTxnID As String) As System.Collections.Generic.IList(Of Payrollgarnishcheck)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim Payrollgarnishcheck As New Payrollgarnishcheck
        Dim query As String = String.Empty
        Dim PayrollgarnishcheckList As New System.Collections.Generic.List(Of Payrollgarnishcheck)

        If HttpContext.Current.Session("username") Is Nothing Then
            Payrollgarnishcheck = New Payrollgarnishcheck
            Payrollgarnishcheck.ErrMsg = "Session Expired"
            PayrollgarnishcheckList.Add(Payrollgarnishcheck)
            Return PayrollgarnishcheckList
        End If

        Try
            query = " SELECT " & _
                                " 'Payroll Check'             description " & _
                                " , 'PAYROLL_CHECK'           code " & _
                     " FROM " & _
                                " DUAL " & _
                        " UNION ALL " & _
                      " SELECT " & _
                                " 'Payroll Check Garnish'     description " & _
                                " , 'PAYROLL_CHECK_GARNISH'   code " & _
                      " FROM " & _
                                " DUAL"



            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)


            For Each dr As DataRow In ds.Tables(0).Rows
                Payrollgarnishcheck = New Payrollgarnishcheck
                Payrollgarnishcheck.description = dr("description").ToString()
                Payrollgarnishcheck.code = dr("code").ToString()
                Payrollgarnishcheck.ErrMsg = "SUCCESS"
                PayrollgarnishcheckList.Add(Payrollgarnishcheck)
            Next
        Catch ex As Exception
            Payrollgarnishcheck = New Payrollgarnishcheck
            Payrollgarnishcheck.ErrMsg = ex.Message.Replace("""", "'")
            PayrollgarnishcheckList.Add(Payrollgarnishcheck)
        Finally
            ds.Clear()
            ds.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PayrollgarnishcheckList
    End Function

    Public Class Payrollgarnishcheck
        Private _description As String
        Private _ErrMsg As String
        Private _code As String

        Public Property description As String
            Get
                Return _description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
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
        Public Property code As String
            Get
                Return _code
            End Get
            Set(ByVal value As String)
                If Me._code <> value Then
                    Me._code = value
                End If
            End Set
        End Property
    End Class

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    ''Added by Sabintaj J on 01-Mar-2020 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPayrollWorkQueueReport(ByVal ReportName As String, ByVal ParamList As String, ByVal Format As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", ReportName, ParamList, Format)
        Return OutFileName
    End Function

End Class