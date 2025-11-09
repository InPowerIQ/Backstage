'================================================================================================================================
' Purpose : To Set up billing for group.

'   Who             When            What
''  --------        -------         -------
''  Jeyashree       11-Aug-15       Intial
''  Uma             14-Oct-15       Page Design, insert update query for Bill_details grids & Bill_hdrs
''  Uma             03-Nov-15       Filter & stmt Date Changes
''  Anandhi,	   23-Oct-16      	Revisit
''  Surendar,	
''  Usha
''  Santhi          17-Mar-17       While Updating the Bill_hdrs, added bill_date and gl_date in bil_Hdr_Ins_up_Del function.
''  Santhi          28-Mar-17     Implemented Next Record and Previous record functionality.
''  Santhi          24-Apr-17       Changed the Query in GetNextPrevPrecert function.
''  Santhi          05-May-17     Added pty_name as a search Criteria in GetMaxCrAmt WebService.  
''  M.Ushanandhini  12-July-17      Enable Add Button after saving Bill_Hdrs
''  K.Jusmitha      03-Aug-17       Removed the restriction for copying the CR Memo #.
''  Santhi          17-Jul-17       Changed the page into ClientSide.
''  Saranya. A      01-May-18       Implemented F10 option to save
''  R.MANOHARAN     02-Jul-19       To fix the error in move Next  button after status change.
''  Santhi          26-Nov-19      Added Member ID column in rgMemoDetails grid.
''  Santhi          27-Feb-20       Remove Filter property in rcbMacCrAmt and rcbrwMacCrAmt combobox.
''  Sangeetha M     01-Apr-2020     Change the datatype of oracleparameter from 'varchar' into 'char'. Double the Char size
''                                   , to fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''  Sruthi V        12-Mar-20       Changed Report path calling from New server and added a button For legacy And New technology report calling

'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web
Imports System.Web.Services
Imports System.Collections.Generic
Imports ReportsWS

Partial Class Bill_CreditMemo
    Inherits System.Web.UI.Page
    Dim Report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim conCopLines As New OracleConnection
        Dim l_sqlConnStr As New ConnString
        conCopLines.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Session("ConnCreditMemo") Is Nothing Then
            Session("ConnCreditMemo") = conCopLines
        End If

        If Not Page.IsPostBack Then
            hfcrBillHdrId.Value = ""
        End If

        If Request("Context") = "View" Then
            hfView.Value = "View"
            rbCopyAllLines.Visible = False
            rbCopyBill.Visible = False
            rbApprove.Enabled = False
            rbCancel.Enabled = False
            rgMemoDetails.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        Else
            hfView.Value = ""
        End If

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetUserName() As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim query As String = "SELECT " &
                                          " bil_pkg.user_can_ovr_stmt_dt('" & HttpContext.Current.Session("username") & "') name " &
                                    "FROM " &
                                          "dual"
            con.Open()
            cmd = con.CreateCommand
            cmd.CommandText = query
            result = "SUCCESS|" + cmd.ExecuteScalar.ToString
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function BindBillHdrs(ByVal bil_hdr_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = "SELECT " &
                                                   " 	bh.bil_hdr_id " &
                                                   "  	, bh.bill_date " &
                                                   "    , bh.bil_period_start_date " &
                                                   "    , bh.bil_period_end_date " &
                                                   "  	, bh.gl_date " &
                                                   "  	, bh.description " &
                                                   "    , bh.void_reason " &
                                                   "  	, rl.rep_loc_code " &
                                                   "  	, g.grp_num " &
                                                   "    , bh.bill_num " &
                                                   "    , bh.cr_for_bil_hdr_id " &
                                                   "    , bh.memo " &
                                                   "    , (SELECT bill_status_code  FROM bill_status_types WHERE bil_sta_id = bh.bil_sta_id) status " &
                                                   "    , bh.bil_sta_id " &
                                                   "    , bh.inv_date " &
                                                   "    , bt.bil_typ_code " &
                                                   "    , g.grp_id " &
                                        " FROM" &
                                                   "  	BILL_HDRS					bh" &
                                                   "  	JOIN reporting_locations	rl ON (rl.rep_loc_id = bh.rep_loc_id)" &
                                                   "  	JOIN groups				    g  ON (g.grp_id = rl.grp_id)" &
                                                   "  	JOIN bill_types				bt ON (bt.bil_typ_id = bh.bil_typ_id AND bil_typ_code = 'CREDIT')" &
                                        "WHERE" &
                                                   " bh.bil_hdr_id = " & bil_hdr_id
            con.Open()
            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader
            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("bill_num").ToString + "|" + dr("grp_num").ToString + "|" + dr("rep_loc_code").ToString + "|" + dr("cr_for_bil_hdr_id").ToString +
                                "|" + dr("gl_date").ToString + "|" + dr("bill_date").ToString + "|" + dr("bil_period_start_date").ToString + "|" + dr("bil_period_end_date").ToString +
                                "|" + dr("status").ToString + "|" + dr("description").ToString + "|" + dr("memo").ToString + "|" + dr("void_reason").ToString + "|" + dr("bil_hdr_id").ToString + "|" + dr("bil_sta_id").ToString + "|" + dr("inv_date").ToString +
                                "|" + dr("bil_typ_code").ToString + "|" + dr("grp_id").ToString
                dr.Close()
            End If
            dr.Dispose()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function BindMemoDetails(ByVal bil_hdr_id As String, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of MemoDetails)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim daMemodtl As New OracleDataAdapter
        Dim dsMemodtl As New DataSet
        Dim l_BillMemodtl As New MemoDetails
        Dim l_sortExpression As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim BillMemoDetail As New System.Collections.Generic.List(Of MemoDetails)
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            l_BillMemodtl = New MemoDetails
            l_BillMemodtl.ErrMsg = "Session Expired"
            BillMemoDetail.Add(l_BillMemodtl)
            Return BillMemoDetail
        End If

        If sortExpression <> "" Then
            l_sortExpression = "ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = "ORDER BY DECODE(bd.prt_cvg_id, null, ' ', bil_pkg.get_prt_pty_num(bd.prt_cvg_id))" & ""
        End If

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next
        Try
            query = " SELECT " &
                            " q.* " &
                            " , SUM(q.bill_amt)OVER ()  total_amount " &
                    " FROM ( " &
                            " SELECT " &
                                " ct.cvg_typ_code                                               cvg_code " &
                                " , p.pln_num												    plan_num " &
                                " , ft.fee_code											        fee_type " &
                                " , SUBSTR(pty_pkg.get_pty_name (pp.pty_id),1,40)		        pty_name " &
                                " , SUBSTR(clm_pkg.get_pty_fid_ssn (pp.pty_id),1,10)	        ssn " &
                                " , (SELECT pty.member_id FROM parties pty WHERE pty.pty_id = pp.pty_id)	        member_id   " &
                                " , bil_pkg.bil_dtl_max_cr_amt ( bil_dtl_id )				    so_far_amt " &
                                " , bd.bil_amt											        bill_amt   " &
                                " , bd.prt_cvg_id                                               prt_cvg_id " &
                                " , bd.fee_typ_id                                               fee_typ_id " &
                                " , bd.bil_hdr_id                                               bil_hdr_id " &
                                " , bd.pln_id                                                   pln_id " &
                                " , bd.prt_loc_id                                               prt_loc_id " &
                                " , bd.cr_for_bil_dtl_id                                        cr_for_bil_dtl_id " &
                                " , bd.bil_dtl_id                                               bil_dtl_id " &
                                " , bd.bil_receivable_flag                                      bil_receivable_flag " &
                                " , bd.collect_clm_rsv_flag                                     collect_clm_rsv_flag " &
                                " , bd.claim_reserve_flag                                       claim_reserve_flag " &
                                " , -1 * (  " &
                                         " SELECT " &
                                                        " b_d.bil_amt - bil_pkg.bil_dtl_max_Cr_amt(bd.cr_for_bil_dtl_id) - NVL(bd.bil_amt, 0) " &
                                                        " FROM " &
                                                        " bill_details b_d " &
                                                        " WHERE " &
                                                        " b_d.bil_dtl_id = bd.cr_for_bil_dtl_id         " &
                                                        " ) max_cr_amt " &
                                " FROM " &
                                                   " bill_details                      bd " &
                                                   " LEFT JOIN plan_participant_coverages   ppc ON (ppc.prt_cvg_id = bd.prt_cvg_id) " &
                                                   " LEFT JOIN plan_coverage_types          pct ON (pct.pln_cvg_id = ppc.pln_cvg_id) " &
                                                   " LEFT JOIN coverage_types               ct  ON (ct.cvg_typ_id = pct.cvg_typ_id) " &
                                                   " LEFT JOIN plan_participants            pp  ON (pp.pln_prt_id = ppc.pln_prt_id) " &
                                                   " JOIN plans                        p   ON (p.pln_id = bd.pln_id) " &
                                                   " JOIN fee_types                    ft  ON (ft.fee_typ_id = bd.fee_typ_id) " &
                                                        " WHERE " &
                                                            " bd.bil_hdr_id = " & bil_hdr_id &
                                                            l_sortExpression &
                                                            " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            If HttpContext.Current.Session("ConnCreditMemo").ToString = "System.Data.OracleClient.OracleConnection" Then
                If HttpContext.Current.Session("ConnCreditMemo").state <> System.Data.ConnectionState.Open Then
                    con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
                    con.Open()
                    cmd = New OracleCommand(query, con)
                Else
                    cmd = HttpContext.Current.Session("ConnCreditMemo").CreateCommand
                    cmd.Transaction = HttpContext.Current.Session("TransCreditMemo")
                    cmd.CommandText = query
                End If
            End If

            daMemodtl.SelectCommand = cmd
            daMemodtl.Fill(dsMemodtl)
            For Each drMemoDetail As DataRow In dsMemodtl.Tables(0).Rows
                l_BillMemodtl = New MemoDetails
                l_BillMemodtl.bil_hdr_id = drMemoDetail("bil_hdr_id").ToString
                l_BillMemodtl.max_cr_amt = String.Format("{0:n}", drMemoDetail("max_cr_amt"))
                l_BillMemodtl.bill_amt = String.Format("{0:n}", drMemoDetail("bill_amt"))
                If drMemoDetail("ssn").ToString = "" Then
                    l_BillMemodtl.ssn = " "
                Else
                    l_BillMemodtl.ssn = drMemoDetail("ssn").ToString
                End If
                If drMemoDetail("member_id").ToString = "" Then
                    l_BillMemodtl.member_id = " "
                Else
                    l_BillMemodtl.member_id = drMemoDetail("member_id").ToString
                End If
                l_BillMemodtl.fee_typ_id = drMemoDetail("fee_typ_id").ToString
                l_BillMemodtl.fee_type = drMemoDetail("fee_type").ToString
                If drMemoDetail("cvg_code").ToString = "" Then
                    l_BillMemodtl.cvg_code = " "
                Else
                    l_BillMemodtl.cvg_code = drMemoDetail("cvg_code").ToString
                End If
                l_BillMemodtl.plan_num = drMemoDetail("plan_num").ToString
                If drMemoDetail("pty_name").ToString = "" Then
                    l_BillMemodtl.pty_name = " "
                Else
                    l_BillMemodtl.pty_name = drMemoDetail("pty_name").ToString
                End If
                l_BillMemodtl.total_amount = String.Format("{0:n}", drMemoDetail("total_amount"))
                If drMemoDetail("prt_cvg_id").ToString = "" Then
                    l_BillMemodtl.prt_cvg_id = " "
                Else
                    l_BillMemodtl.prt_cvg_id = drMemoDetail("prt_cvg_id").ToString
                End If
                l_BillMemodtl.pln_id = drMemoDetail("pln_id").ToString
                If drMemoDetail("prt_loc_id").ToString = "" Then
                    l_BillMemodtl.prt_loc_id = " "
                Else
                    l_BillMemodtl.prt_loc_id = drMemoDetail("prt_loc_id").ToString
                End If
                l_BillMemodtl.cr_bil_dtl_id = drMemoDetail("cr_for_bil_dtl_id").ToString
                l_BillMemodtl.bil_receivable_flag = drMemoDetail("bil_receivable_flag").ToString
                l_BillMemodtl.collect_clm_rsv_flag = drMemoDetail("collect_clm_rsv_flag").ToString
                l_BillMemodtl.claim_reserve_flag = drMemoDetail("claim_reserve_flag").ToString
                l_BillMemodtl.bil_dtl_id = drMemoDetail("bil_dtl_id").ToString
                l_BillMemodtl.ErrMsg = "SUCCESS"
                BillMemoDetail.Add(l_BillMemodtl)
            Next
        Catch ex As Exception
            l_BillMemodtl = New MemoDetails
            l_BillMemodtl.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BillMemoDetail.Add(l_BillMemodtl)
        Finally
            dsMemodtl.Clear()
            daMemodtl.Dispose()
            If HttpContext.Current.Session("ConnCreditMemo").ToString = "System.Data.OracleClient.OracleConnection" Then
                If HttpContext.Current.Session("ConnCreditMemo").state <> System.Data.ConnectionState.Open Then
                    cmd.Dispose()
                    con.Close()
                End If
            End If
        End Try
        Return BillMemoDetail
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetNextPrevBill(ByVal Mode As String, ByVal filterExplist As List(Of GridFilterExpression), ByVal StatusType As String, ByVal bil_hdr_id As String, ByVal Sort_Order As String) As String
        Dim l_query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim ErrMsg, bil_sta_id, rep_loc_id, cr_bill_hdr_id As New OracleParameter
        Dim BilHdrID As New OracleParameter
        Dim SortOrder As New OracleParameter
        Dim result As String = "SUCCESS"
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String
        Dim filterCond As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        For Each expression As GridFilterExpression In filterExplist
            If expression.ColumnUniqueName = "grp_num" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = expression.FieldValue.Replace("\'", "''")
                End If
            End If
            If expression.ColumnUniqueName = "bill_date" Or expression.ColumnUniqueName = "bil_period_start_date" Or expression.ColumnUniqueName = "bil_period_end_date" Or expression.ColumnUniqueName = "gl_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                    expression.FieldName = expression.ColumnUniqueName
                End If
            End If

            filterExpressionVal = wsBill.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression = "" Then
                    l_filterExpression = filterExpressionVal.ToUpper
                Else
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                End If
            End If
        Next

        If StatusType <> "" Then
            filterCond = " AND bh.bil_sta_id = " + StatusType
        End If

        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            l_query = " DECLARE " &
                            " l_bil_hdr_id     NUMBER := NULL ;  " &
                            " l_sort_order      NUMBER := NULL ; " &
                            " l_max_sort_order  NUMBER := NULL ; " &
                            " l_bil_sta_id      NUMBER := NULL ; " &
                            " l_rep_loc_id      NUMBER := NULL ; " &
                            " l_cr_bill_hdr_id      NUMBER := NULL ; " &
                        " BEGIN " &
                            " IF :P_MODE = 'SELECT' THEN " &
                                " SELECT   " &
                                    " bil_hdr_id   " &
                                    " , sort_order   " &
                                    " , max_sort_order " &
                                    " , bil_sta_id " &
                                    " , rep_loc_id " &
                                    " , cr_for_bil_hdr_id " &
                                " INTO   " &
                                    " l_bil_hdr_id   " &
                                    " , l_sort_order   " &
                                    " , l_max_sort_order  " &
                                    " , l_bil_sta_id " &
                                    " , l_rep_loc_id " &
                                    " , l_cr_bill_hdr_id " &
                                " FROM  " &
                                    " ( " &
                                        " SELECT " &
                                            " bil_hdr_id   " &
                                            " , sort_order   " &
                                            " , MAX(sort_order) OVER()  max_sort_order " &
                                            " , bil_sta_id " &
                                            " , rep_loc_id " &
                                            " , cr_for_bil_hdr_id " &
                                        " FROM   " &
                                            " (    " &
                                                " SELECT " &
                                                    " q.* " &
                                                    " , ROW_NUMBER() OVER (ORDER BY bil_hdr_id)  sort_order  " &
                                                " FROM " &
                                                " ( " &
                                                " SELECT   " &
                                                    " bh.bil_hdr_id   " &
                                                    " , bh.bil_sta_id " &
                                                    " , bh.rep_loc_id " &
                                                    " , bh.cr_for_bil_hdr_id " &
                                                    " , bh.description  BillDescription " &
                                                    " , bh.bill_num " &
                                                    " , g.grp_num " &
                                                    " , rl.rep_loc_code " &
                                                    " , bh.bill_date " &
                                                    " , bh.bil_period_start_date    " &
                                                    " , bh.bil_period_end_date " &
                                                    " , bh.gl_date " &
                                                " FROM   " &
                                                    " bill_hdrs                     bh " &
                                                    " JOIN reporting_locations	    rl ON (rl.rep_loc_id = bh.rep_loc_id) " &
                                                    " JOIN groups					g  ON (g.grp_id = rl.grp_id)	" &
                                                " WHERE   " &
                                                    " bh.bil_typ_id = (select bil_typ_id from bill_types where bil_typ_code = 'CREDIT') " &
                                                     filterCond &
                                            " ) q  " &
                                            " WHERE " &
                                                l_filterExpression.ToUpper &
                                        " ) " &
                                    " ) " &
                                " WHERE  " &
                                    " bil_hdr_id = :P_BIL_HDR_ID ; " &
                            " ELSE " &
                                " IF :P_MODE = 'NEXT' THEN " &
                                    " :P_SORT_ORDER := :P_SORT_ORDER + 1 ; " &
                                " ELSE " &
                                    " :P_SORT_ORDER := :P_SORT_ORDER - 1 ; " &
                                " END IF ; " &
                                " SELECT   " &
                                    " bil_hdr_id   " &
                                    " , sort_order   " &
                                    " , max_sort_order " &
                                    " , bil_sta_id " &
                                    " , rep_loc_id " &
                                    " , cr_for_bil_hdr_id " &
                                " INTO   " &
                                    " l_bil_hdr_id   " &
                                    " , l_sort_order   " &
                                    " , l_max_sort_order  " &
                                    " , l_bil_sta_id " &
                                    " , l_rep_loc_id " &
                                    " , l_cr_bill_hdr_id " &
                                " FROM  " &
                                    " ( " &
                                        " SELECT " &
                                            " bil_hdr_id   " &
                                            " , sort_order   " &
                                            " , MAX(sort_order) OVER()  max_sort_order " &
                                            " , bil_sta_id " &
                                            " , rep_loc_id " &
                                            " , cr_for_bil_hdr_id " &
                                        " FROM   " &
                                            " (    " &
                                                " SELECT " &
                                                    " q.* " &
                                                    " , ROW_NUMBER() OVER (ORDER BY bil_hdr_id)  sort_order  " &
                                                " FROM " &
                                                " ( " &
                                                " SELECT   " &
                                                    " bh.bil_hdr_id   " &
                                                    " , bh.bil_sta_id " &
                                                    " , bh.rep_loc_id " &
                                                    " , bh.cr_for_bil_hdr_id " &
                                                    " , bh.description  BillDescription " &
                                                    " , bh.bill_num " &
                                                    " , g.grp_num " &
                                                    " , rl.rep_loc_code " &
                                                    " , bh.bill_date " &
                                                    " , bh.bil_period_start_date    " &
                                                    " , bh.bil_period_end_date " &
                                                    " , bh.gl_date " &
                                                " FROM   " &
                                                    " bill_hdrs                     bh " &
                                                    " JOIN reporting_locations	    rl ON (rl.rep_loc_id = bh.rep_loc_id) " &
                                                    " JOIN groups					g  ON (g.grp_id = rl.grp_id)	" &
                                                " WHERE   " &
                                                    " bh.bil_typ_id = (select bil_typ_id from bill_types where bil_typ_code = 'CREDIT')  " &
                                                    filterCond &
                                            " ) q  " &
                                            " WHERE " &
                                                l_filterExpression.ToUpper &
                                        " ) " &
                                    " ) " &
                                " WHERE  " &
                                    " sort_order = :P_SORT_ORDER ; " &
                            " END IF ; " &
                            " :P_BIL_HDR_ID := l_bil_hdr_id ; " &
                            " :P_SORT_ORDER  := l_sort_order ; " &
                            " :P_BIL_STA_ID := l_bil_sta_id ; " &
                            " :P_REP_LOC_ID := l_rep_loc_id ; " &
                            " :P_CR_BIL_HDR_ID := l_cr_bill_hdr_id ; " &
                            " IF l_sort_order = 1 AND l_sort_order = l_max_sort_order THEN " &
                                " :P_MESSAGE := 'SINGLE_RECORD' ; " &
                            " ELSIF l_sort_order = l_max_sort_order THEN " &
                                " :P_MESSAGE := 'LAST_RECORD' ; " &
                            " ELSIF l_sort_order = 1 THEN " &
                                " :P_MESSAGE := 'FIRST_RECORD' ; " &
                            " ELSE " &
                                " :P_MESSAGE := 'SUCCESS' ; " &
                            " END IF ;" &
                        " EXCEPTION " &
                            " WHEN NO_DATA_FOUND THEN " &
                                " :P_MESSAGE := 'NO_RECORD_FOUND' ; " &
                            " WHEN OTHERS THEN " &
                                " :P_MESSAGE := 'ERROR - ' || SQLERRM ; " &
                        " END ; "

            cmd = New OracleCommand(l_query, con)
            cmd.CommandType = Data.CommandType.Text
            BilHdrID = New OracleParameter("P_BIL_HDR_ID", OracleType.Number, 10)
            BilHdrID.Direction = ParameterDirection.InputOutput

            If bil_hdr_id = "" Then
                BilHdrID.Value = DBNull.Value
            Else
                BilHdrID.Value = bil_hdr_id
            End If
            cmd.Parameters.Add(BilHdrID)
            SortOrder = New OracleParameter("P_SORT_ORDER", OracleType.Number, 10)
            SortOrder.Direction = ParameterDirection.InputOutput

            If Sort_Order = "" Then
                SortOrder.Value = DBNull.Value
            Else
                SortOrder.Value = Sort_Order
            End If
            cmd.Parameters.Add(SortOrder)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            bil_sta_id = New OracleParameter("P_BIL_STA_ID", OracleType.Number, 10)
            bil_sta_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(bil_sta_id)
            rep_loc_id = New OracleParameter("P_REP_LOC_ID", OracleType.Number, 10)
            rep_loc_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(rep_loc_id)
            cr_bill_hdr_id = New OracleParameter("P_CR_BIL_HDR_ID", OracleType.Number, 20)
            cr_bill_hdr_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(cr_bill_hdr_id)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "ERROR" Then
                result = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
            ElseIf ErrMsg.Value = "LAST_RECORD" Or ErrMsg.Value = "FIRST_RECORD" Then
                result = ErrMsg.Value.ToString + "|" + BilHdrID.Value.ToString + "|" + SortOrder.Value.ToString + "|" + bil_sta_id.Value.ToString + "|" + rep_loc_id.Value.ToString + "|" + cr_bill_hdr_id.Value.ToString
            ElseIf ErrMsg.Value = "SINGLE_RECORD" Then
                result = ErrMsg.Value.ToString + "|" + BilHdrID.Value.ToString + "|" + bil_sta_id.Value.ToString + "|" + rep_loc_id.Value.ToString + "|" + cr_bill_hdr_id.Value.ToString
            Else
                result = "SUCCESS|" + BilHdrID.Value.ToString + "|" + SortOrder.Value.ToString + "|" + bil_sta_id.Value.ToString + "|" + rep_loc_id.Value.ToString + "|" + cr_bill_hdr_id.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString().Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBillNum(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Dim matchStr As String = ""
        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" ( bh.bill_num like '{0}' OR g.grp_num LIKE '{0}' OR rl.rep_loc_code LIKE '{0}'  OR bt.bil_typ_code LIKE '{0}' )", matchStr)

        If context("matchStr").ToString.Length > 3 Then
            Dim query As String = " SELECT " &
                                            "   bh.bil_hdr_id billhdrid" &
                                            "   , rl.rep_loc_code " &
                                            " 	, bt.bil_typ_code " &
                                            " 	, g.grp_num " &
                                            " 	, bh.bill_num  " &
                                            " 	, bh.bil_period_start_date  bil_period_start_date " &
                                            " 	, bh.bil_period_end_date  bil_period_end_date " &
                                            " 	, bh.bill_date   " &
                                            " 	, bh.gl_date  " &
                                            "   , bh.cr_for_bil_hdr_id " &
                                            "   , (SELECT bil_pkg.get_cm_bill_typ_id FROM DUAL)  bil_typ_id" &
                                            "   , (SELECT bil_pkg.get_bil_sta_new_id FROM DUAL) bil_sta_id" &
                                            "   , bh.rep_loc_id " &
                                            "   , (SELECT bill_status_code FROM bill_status_types WHERE bil_sta_id = bh.bil_sta_id )  bil_status_code " &
                                    " FROM " &
                                            " 	bill_hdrs					bh  " &
                                            " 	JOIN reporting_locations	rl ON (rl.rep_loc_id = bh.rep_loc_id ) " &
                                            " 	JOIN groups                 g  ON (g.grp_id = rl.grp_id) " &
                                            " 	JOIN bill_types				bt ON (bt.bil_typ_id = bh.bil_typ_id) " &
                                    " WHERE " &
                                            " 	EXISTS  " &
                                            " 	( " &
                                            " 	SELECT  " &
                                            " 		1 " &
                                            " FROM " &
                                            " 		bill_status_types " &
                                            " 	WHERE " &
                                            " 		bill_status_code = 'APPROVED' " &
                                            " 		AND bil_sta_id = bh.bil_sta_id " &
                                            " 	) " &
                                            "       AND " & EnterKeyCond & "" &
                                            " AND EXISTS " &
                                            " 	( " &
                                            " 	SELECT " &
                                            " 		1 " &
                                            " 	FROM " &
                                            " 		bill_types " &
                                            " 	WHERE " &
                                            " 		bil_typ_id = bh.bil_typ_id " &
                                            " 		AND bil_typ_code IN ('BILL', 'DEBIT') " &
                                            " 	)	 " &
                                 " ORDER BY " &
                                            " bh.bil_hdr_id "

            Dim conBillNum As New OracleConnection
            Dim l_connstr As New ConnString
            conBillNum.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, conBillNum)
            Dim daCreditMemo As New OracleDataAdapter(cmd)
            Dim dtCreditMemo As New DataTable()

            Try
                conBillNum.Open()
                daCreditMemo.Fill(dtCreditMemo)
                For Each dtRow As DataRow In dtCreditMemo.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("bill_num").ToString()
                    itemData.Value = dtRow("billhdrid").ToString()
                    itemData.Attributes("bill_num") = dtRow("bill_num").ToString()
                    itemData.Attributes("bil_typ_id") = dtRow("bil_typ_id").ToString()
                    itemData.Attributes("bil_sta_id") = dtRow("bil_sta_id").ToString()
                    itemData.Attributes("cr_for_bil_hdr_id") = dtRow("cr_for_bil_hdr_id").ToString()
                    itemData.Attributes("grp_num") = dtRow("grp_num").ToString()
                    itemData.Attributes("rep_loc_code") = dtRow("rep_loc_code").ToString()
                    itemData.Attributes("rep_loc_id") = dtRow("rep_loc_id").ToString()
                    itemData.Attributes("bil_typ_code") = dtRow("bil_typ_code").ToString()
                    itemData.Attributes("bil_status_code") = dtRow("bil_status_code").ToString()
                    itemData.Attributes("bill_date") = Format(dtRow("bill_date"), "dd-MMM-yy").ToUpper
                    itemData.Attributes("bil_period_start_date_format") = Format(dtRow("bil_period_start_date"), "dd-MMM-yy").ToUpper
                    itemData.Attributes("bil_period_end_date_format") = Format(dtRow("bil_period_end_date"), "dd-MMM-yy").ToUpper
                    itemData.Attributes("bil_period_start_date") = dtRow("bil_period_start_date")
                    itemData.Attributes("bil_period_end_date") = dtRow("bil_period_end_date")
                    itemData.Attributes("gl_date") = Format(dtRow("gl_date"), "dd-MMM-yy").ToUpper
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
                dtCreditMemo.Dispose()
                daCreditMemo.Dispose()
                cmd.Dispose()
                conBillNum.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBillDate(ByVal RepLocId As String) As String
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim l_StatementDate As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_StatementDate = "ERROR|Session Expired"
            Return l_StatementDate
        End If

        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            Con.Open()
            Dim l_query As String = " SELECT" &
                                              " MAX(ADD_MONTHS(bh.bill_date, 1)) billdate" &
                                        " FROM " &
                                              " reporting_locations     rl " &
                                              " , bill_hdrs             bh " &
                                              " , bill_types            bt " &
                                              " , bill_status_types     bst " &
                                          " WHERE " &
                                              " rl.rep_loc_id = " & RepLocId &
                                              " AND NVL(rl.bill_rep_loc_id, rl.rep_loc_id) = bh.rep_loc_id " &
                                              " AND bh.bil_typ_id = bt.bil_typ_id " &
                                              " AND bt.bil_typ_code = 'BILL' " &
                                              " AND bh.bil_sta_id = bst.bil_sta_id " &
                                              " AND bst.bill_status_code IN ( 'NEW', 'APPROVED')"

            cmd = New OracleCommand(l_query, Con)
            l_StatementDate = "SUCCESS|" + cmd.ExecuteScalar()

        Catch ex As Exception
            l_StatementDate = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return l_StatementDate

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function Manage_Bill_hdrs(ByVal Mode As String, ByVal bill_num As String, ByVal start_date As String, ByVal end_date As String, ByVal gl_date As String, ByVal bill_date As String, ByVal description As String, ByVal void_reason As String, ByVal memo As String, ByVal rep_loc_id As String, ByVal bil_hdr_id As String) As String
        Dim l_query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim result As String = ""
        Dim l_billhdrID As New OracleParameter
        Dim ErrMsg As New OracleParameter
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim query As String = " DECLARE " &
                                        " l_bil_hdr_id  NUMBER := :P_BIL_HDR_ID ; " &
                                        " l_count       NUMBER ; " &
                                        " l_bil_typ_id  NUMBER ; " &
                                        " l_bil_sta_id  NUMBER ; " &
                                        " BEGIN " &
                                        " IF :P_MODE = 'INSERT'  THEN " &
                                        "   SELECT cla_bil_hdr_seq.NEXTVAL INTO l_bil_hdr_id FROM DUAL ; " &
                                        "   SELECT bil_pkg.get_cm_bill_typ_id INTO l_bil_typ_id FROM DUAL ; " &
                                        "   SELECT bil_pkg.get_bil_sta_new_id INTO l_bil_sta_id FROM DUAL ; " &
                                        "      INSERT INTO " &
                                        " 	               bill_hdrs" &
                                        "                        (" &
                                        "                               bil_hdr_id" &
                                        "                              , bill_num " &
                                        "                              , bill_date " &
                                        "                              , inv_date " &
                                        "                              , bil_period_start_date " &
                                        "                              , bil_period_end_date " &
                                        "                              , description " &
                                        "                              , void_reason " &
                                        "                              , memo " &
                                        "                              , bil_sta_id " &
                                        "                              , bil_typ_id " &
                                        "                              , rep_loc_id  " &
                                        "                              , cr_for_bil_hdr_id " &
                                        "                              , gl_date" &
                                        "                        )" &
                                        "                  VALUES " &
                                        "                        (" &
                                        "                               l_bil_hdr_id " &
                                        "                              , l_bil_hdr_id " &
                                        "                              , :P_BILL_DATE " &
                                        "                              , :P_INV_DATE " &
                                        "                              , :P_BIL_PERIOD_START_DATE " &
                                        "                              , :P_BIL_PERIOD_END_DATE " &
                                        "                              , :P_DESCRIPTION " &
                                        "                              , :P_VOID_REASON " &
                                        "                              , :P_MEMO " &
                                        "                              ,  l_bil_sta_id " &
                                        "                              ,  l_bil_typ_id " &
                                        "                              , :P_REP_LOC_ID  " &
                                        "                              , :P_CR_FOR_BIL_HDR_ID " &
                                        "                              , :P_GL_DATE  " &
                                        "                        ) ; " &
                                        "   :P_BIL_HDR_ID := l_bil_hdr_id ; " &
                                        "   ELSIF :P_MODE = 'UPDATE' THEN " &
                                        "                       UPDATE" &
                                        "                                bill_hdrs" &
                                        "                       SET   " &
                                        "                                 description           = :P_DESCRIPTION" &
                                        "                               , void_reason           = :P_VOID_REASON " &
                                        "                               , memo                  = :P_MEMO " &
                                        "                               , bill_date             = :P_BILL_DATE " &
                                        "                               , gl_date               = :P_GL_DATE " &
                                        "                       WHERE" &
                                        "                               bil_hdr_id = :P_BIL_HDR_ID ; " &
                                        "   :P_BIL_HDR_ID := l_bil_hdr_id ; " &
                                        " ELSIF :P_MODE = 'DELETE' THEN " &
                                        "       DELETE FROM bill_hdrs WHERE bil_hdr_id = :P_BIL_HDR_ID ;" &
                                        " END IF;" &
                                        "   :P_MESSAGE := 'SUCCESS' ; " &
                                        "EXCEPTION" &
                                        "      WHEN OTHERS THEN" &
                                        "            :P_MESSAGE := 'ERROR IN INSERTING CR-BILL HDRS - ' || SQLERRM ;" &
                                        "            ROLLBACK;" &
                                        "END;"
            con.Open()
            cmd = con.CreateCommand
            cmd.CommandText = query
            cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = Mode
            l_billhdrID = New OracleParameter("P_BIL_HDR_ID", OracleType.Char, 50)
            l_billhdrID.Direction = ParameterDirection.InputOutput
            If Mode = "INSERT" Then
                l_billhdrID.Value = DBNull.Value
            Else
                l_billhdrID.Value = IIf(bil_hdr_id = "", DBNull.Value, bil_hdr_id)
            End If
            cmd.Parameters.Add(l_billhdrID)
            cmd.Parameters.Add("P_INV_DATE", OracleType.DateTime).Value = bill_date
            cmd.Parameters.Add("P_BILL_DATE", OracleType.DateTime).Value = bill_date
            cmd.Parameters.Add("P_BIL_PERIOD_START_DATE", OracleType.DateTime).Value = start_date
            cmd.Parameters.Add("P_BIL_PERIOD_END_DATE", OracleType.DateTime).Value = end_date
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 255).Value = description
            cmd.Parameters.Add("P_VOID_REASON", OracleType.VarChar, 255).Value = void_reason
            cmd.Parameters.Add("P_MEMO", OracleType.VarChar, 255).Value = memo
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.VarChar).Value = rep_loc_id
            cmd.Parameters.Add("P_CR_FOR_BIL_HDR_ID", OracleType.VarChar).Value = bill_num
            cmd.Parameters.Add("P_GL_DATE", OracleType.DateTime).Value = gl_date
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            l_billhdrID.Value = l_billhdrID.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS|" + l_billhdrID.Value + "|" + bill_num + "|" + Mode
            Else
                result = "ERROR|" + ErrMsg.Value
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetMaxCrAmt(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim bill_hdr_id As String = ""
        Dim EnterKeyCond As String = ""
        Dim l_connstr As New ConnString
        Dim p_string As String = ""
        Dim calcAmt As Double

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper
            If context("matchStr").ToString.StartsWith("%") Or context("matchStr").ToString.EndsWith("%") Then
                EnterKeyCond = String.Format(" WHERE ( fee_type like '{0}%' OR plan_num LIKE '{0}%'  OR cvg_code LIKE '{0}%' OR SSN LIKE '{0}' OR MEMBER_ID LIKE '{0}'  OR pty_name LIKE '{0}%') ", matchStr)
            Else
                EnterKeyCond = String.Format(" WHERE ( fee_type like '{0}%' OR plan_num LIKE '{0}%'  OR cvg_code LIKE '{0}%' OR SSN LIKE '%{0}%' OR MEMBER_ID LIKE '%{0}%'  OR pty_name LIKE '{0}%') ", matchStr)
            End If
        End If

        bill_hdr_id = context("bill_hdr_id").ToString
        p_string = context("p_string").ToString

        query = " SELECT * FROM ( " &
                    " SELECT " &
                             "  ct.cvg_typ_code										        cvg_code " &
                             "  , p.pln_num											     	plan_num " &
                             "  , ft.fee_code											    fee_type " &
                             "  , SUBSTR(pty_pkg.get_pty_name (pp.pty_id),1,40)		        pty_name " &
                             "  , SUBSTR(clm_pkg.get_pty_fid_ssn (pp.pty_id),1,10)	        SSN   " &
                             "  , (SELECT pty.member_id FROM parties pty WHERE pty.pty_id = pp.pty_id)	        member_id   " &
                             "  , bil_pkg.bil_dtl_max_cr_amt ( bil_dtl_id )				    so_far_amt " &
                             "  , bd.bil_amt											    bill_amt   " &
                             "  , bd.prt_cvg_id                                             prt_cvg_id " &
                             "  , bd.fee_typ_id                                             fee_typ_id " &
                             "  , bd.bil_hdr_id                                             bil_hdr_id " &
                             "  , bd.pln_id                                                 pln_id " &
                             "  , bd.prt_loc_id                                             prt_loc_id " &
                             "  , bd.cr_for_bil_dtl_id                                      cr_for_bil_dtl_id " &
                             "  , bd.bil_dtl_id                                             bil_dtl_id " &
                             "  , bd.bil_receivable_flag                                    bil_receivable_flag " &
                             "  , bd.collect_clm_rsv_flag                                   collect_clm_rsv_flag " &
                             "  , bd.claim_reserve_flag                                     claim_reserve_flag  " &
                             "  , -1 * (bil_amt - bil_pkg.bil_dtl_max_cr_amt ( bil_dtl_id )) max_cr_amt     " &
                      " FROM " &
                            "  bill_details bd " &
                            "  LEFT JOIN plan_participant_coverages   ppc ON (ppc.prt_cvg_id = bd.prt_cvg_id) " &
                            "  LEFT JOIN plan_coverage_types          pct ON (pct.pln_cvg_id = ppc.pln_cvg_id) " &
                            "  LEFT JOIN coverage_types               ct  ON (ct.cvg_typ_id = pct.cvg_typ_id)  " &
                            "  LEFT JOIN plan_participants            pp  ON (pp.pln_prt_id = ppc.pln_prt_id) " &
                            "  JOIN plans                        p   ON (p.pln_id = bd.pln_id) " &
                            "  JOIN fee_types                    ft  ON (ft.fee_typ_id = bd.fee_typ_id) " &
                     " WHERE " &
                             " bd.bil_hdr_id = " & bill_hdr_id & " AND (bd.bil_amt - bil_pkg.bil_dtl_max_Cr_amt(bd.bil_dtl_id)) <> 0 " &
                " ) " &
                    EnterKeyCond &
                " ORDER BY " &
                    " fee_type ,plan_num "

        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daMaxCrAmt As New OracleDataAdapter(cmd)
        Dim dtMaxCrAmt As New DataTable()

        Try
            con.Open()
            daMaxCrAmt.Fill(dtMaxCrAmt)
            For Each dtRow As DataRow In dtMaxCrAmt.Rows
                calcAmt = "0.0"
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("max_cr_amt")
                itemData.Value = dtRow("prt_cvg_id").ToString()
                itemData.Attributes("prt_cvg_id") = dtRow("prt_cvg_id").ToString()
                itemData.Attributes("prt_loc_id") = dtRow("prt_loc_id").ToString()
                itemData.Attributes("fee_typ_id") = dtRow("fee_typ_id").ToString()
                itemData.Attributes("bil_hdr_id") = dtRow("bil_hdr_id").ToString()
                itemData.Attributes("cr_for_bil_dtl_id") = dtRow("cr_for_bil_dtl_id").ToString()
                itemData.Attributes("pln_id") = dtRow("pln_id").ToString()
                itemData.Attributes("bil_dtl_id") = dtRow("bil_dtl_id").ToString()
                itemData.Attributes("plan_num") = dtRow("plan_num").ToString()
                itemData.Attributes("pty_name") = dtRow("pty_name").ToString()
                itemData.Attributes("SSN") = dtRow("SSN").ToString()
                itemData.Attributes("member_id") = dtRow("member_id").ToString()
                itemData.Attributes("bill_amt") = dtRow("bill_amt").ToString()
                If p_string <> "" Then
                    Dim SavedAppliedAmt As Double = dtRow("so_far_amt").ToString()
                    Dim StrLen As Integer = p_string.Split(",").Length
                    For Index As Integer = 1 To StrLen
                        If p_string.Split(",")(Index - 1).Split("^")(0) = dtRow("bil_dtl_id").ToString() Then
                            calcAmt = SavedAppliedAmt + (-1 * (p_string.Split(",")(Index - 1).Split("^")(1)))
                        End If
                    Next
                End If
                If calcAmt <> "0.0" Then
                    itemData.Attributes("so_far_amt") = Math.Round(Convert.ToDecimal(calcAmt), 2)
                Else
                    itemData.Attributes("so_far_amt") = dtRow("so_far_amt").ToString()
                End If
                itemData.Attributes("cvg_code") = dtRow("cvg_code").ToString()
                itemData.Attributes("fee_type") = dtRow("fee_type").ToString()
                itemData.Attributes("bil_receivable_flag") = dtRow("bil_receivable_flag").ToString
                itemData.Attributes("collect_clm_rsv_flag") = dtRow("collect_clm_rsv_flag").ToString
                itemData.Attributes("claim_reserve_flag") = dtRow("claim_reserve_flag").ToString
                If calcAmt <> "0.0" Then
                    itemData.Attributes("max_cr_amt") = -1 * (dtRow("bill_amt").ToString() - calcAmt)
                Else
                    itemData.Attributes("max_cr_amt") = dtRow("max_cr_amt")
                End If
                If itemData.Attributes("max_cr_amt") <> "0.0" Then
                    result.Add(itemData)
                End If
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
            dtMaxCrAmt.Dispose()
            daMaxCrAmt.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function getClaimType() As String
        Dim cmd As New OracleCommand
        Dim l_SiteCount As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("username") Is Nothing Then
            l_SiteCount = "ERROR| Session Expired"
            Return l_SiteCount
        End If

        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try
            con.Open()
            cmd = con.CreateCommand
            cmd.CommandText = " SELECT " &
                                       " bil_pkg.get_cm_bill_typ_id " &
                                " FROM " &
                                        "dual"


            l_SiteCount = "SUCCESS|" + cmd.ExecuteScalar.ToString
            cmd.ExecuteNonQuery()
        Catch ex As Exception
            l_SiteCount = "ERROR|" + ex.Message.ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return l_SiteCount
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageMemoDetailXML(ByVal MemoDetailXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = trans
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(MemoDetailXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()
            Dim query As String = " DECLARE" &
                                            " l_clob               CLOB ; " &
                                          " BEGIN " &
                                          "   DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ; " &
                                            "   l_clob := :P_BILL_DETAILS_XML ; " &
                                                     " FOR rec IN " &
                                                     " ( " &
                                                        " SELECT " &
                                                            " TRIM(EXTRACTVALUE(VALUE(X),'Details/Mode'))				                                 rec_mode" &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'Details/BilDtlId'))		                                     bil_dtl_id " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'Details/BilAmt'))			                                 bil_amt " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'Details/PrtCvgId'))			                                 prt_cvg_id " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'Details/FeeTypId'))			                                 fee_typ_id " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'Details/BilHdrId'))			                                 bil_hdr_id " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'Details/PlnId'))			                                 pln_id " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'Details/PrtLocId'))			                                 prt_loc_id " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'Details/CrBilDtlId'))			                             cr_for_bil_dtl_id " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'Details/BillRecFlag'))			                             bil_receivable_flag " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'Details/ClmResFlag'))			                             claim_reserve_flag " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'Details/CollClmRsvFlag'))			                         collect_clm_rsv_flag " &
                                                        " FROM " &
                                                            " TABLE(XMLSequence(XMLTYPE(l_clob).extract('/BillDetails/Details'))) X " &
                                                  " ) " &
                                               " LOOP " &
                                                   " IF rec.rec_mode = 'INSERT' THEN " &
                                                    "    INSERT INTO  " &
                                                    " 			bill_details " &
                                                    " 					( " &
                                                    " 						bil_amt " &
                                                    " 						, prt_cvg_id " &
                                                    " 						, fee_typ_id " &
                                                    " 						, bil_hdr_id  " &
                                                    " 						, pln_id     " &
                                                    " 						, prt_loc_id " &
                                                    " 						, cr_for_bil_dtl_id    " &
                                                    " 						, bil_adjust_flag      " &
                                                    "                       , bil_receivable_flag  " &
                                                    "                       , collect_clm_rsv_flag " &
                                                    "                       , claim_reserve_flag   " &
                                                    " 					) " &
                                                    " 			VALUES " &
                                                    " 					( " &
                                                    " 						rec.bil_amt " &
                                                    " 						, rec.prt_cvg_id  " &
                                                    " 						, rec.fee_typ_id " &
                                                    " 						, rec.bil_hdr_id " &
                                                    " 						, rec.pln_id " &
                                                    " 						, rec.prt_loc_id  " &
                                                    " 						, rec.cr_for_bil_dtl_id " &
                                                    "                       , 'N' " &
                                                    "                       , rec.bil_receivable_flag  " &
                                                    "                       , rec.collect_clm_rsv_flag " &
                                                    "                       , rec.claim_reserve_flag   " &
                                                    " 					);  " &
                                           "ELSIF rec.rec_mode = 'DELETE' THEN " &
                                               " DELETE FROM bill_details WHERE bil_dtl_id = rec.bil_dtl_id ; " &
                                           " END IF ; " &
                                     " END LOOP ; " &
                                 " :P_MESSAGE := 'SUCCESS' ; " &
                             " EXCEPTION " &
                                 " WHEN OTHERS THEN " &
                                 " :P_MESSAGE := 'ERROR IN BILL_DETAILS - '|| SQLERRM ; " &
                             " ROLLBACK ; " &
                             " END ; "


            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BILL_DETAILS_XML", OracleType.Clob).Value = templob
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function Copy_Bill_Lines(ByVal bill_num As String, ByVal start_date As String, ByVal end_date As String, ByVal gl_date As String, ByVal bill_date As String, ByVal description As String, ByVal void_reason As String, ByVal memo As String, ByVal rep_loc_id As String, ByVal cr_for_bil_hdr_id As String, ByVal status As String) As String
        If HttpContext.Current.Session("ConnCreditMemo").ToString = "System.Data.OracleClient.OracleConnection" Then
            If HttpContext.Current.Session("ConnCreditMemo").state = System.Data.ConnectionState.Closed Then
                HttpContext.Current.Session("ConnCreditMemo").Open()
                HttpContext.Current.Session("TransCreditMemo") = HttpContext.Current.Session("ConnCreditMemo").BeginTransaction()
            End If
        End If

        Dim cmd As New OracleCommand
        Dim l_bil_hdr_id, ErrMsg As New OracleParameter
        Dim result As String

        Try
            Dim CopyLinesQry As String = " DECLARE " &
                                            " l_rem_cr_amt    NUMBER  :=  0; " &
                                            " l_bil_hdr_id	 NUMBER   := :P_BIL_HDR_ID ; " &
                                            " l_bil_typ_id  NUMBER ; " &
                                            " l_bil_sta_id  NUMBER ; " &
                                      " BEGIN " &
                                            "           /* Get the Bill Period Start Date */ " &
                                            "           /* See the header id */ " &
                                            "   IF :P_BILL_STATUS_CODE = 'NEW' THEN " &
                                            "  IF l_bil_hdr_id IS NULL THEN " &
                                                    "   SELECT cla_bil_hdr_seq.NEXTVAL INTO l_bil_hdr_id FROM DUAL ; " &
                                                    "   SELECT bil_pkg.get_cm_bill_typ_id INTO l_bil_typ_id FROM DUAL ; " &
                                                    "   SELECT bil_pkg.get_bil_sta_new_id INTO l_bil_sta_id FROM DUAL ; " &
                                                    "   INSERT INTO " &
                                                        "  bill_hdrs" &
                                                            "   (" &
                                                                "     bil_hdr_id" &
                                                                "   , bill_num " &
                                                                "   , bill_date " &
                                                                "   , inv_date " &
                                                                "   , bil_period_start_date " &
                                                                "   , bil_period_end_date " &
                                                                "   , description " &
                                                                "   , void_reason " &
                                                                "   , memo " &
                                                                "   , bil_sta_id " &
                                                                "   , bil_typ_id " &
                                                                "   , rep_loc_id  " &
                                                                "   , cr_for_bil_hdr_id " &
                                                                "   , gl_date" &
                                                            "    )" &
                                                    "  VALUES " &
                                                            "  (" &
                                                                " l_bil_hdr_id " &
                                                                " , l_bil_hdr_id " &
                                                                " , :P_BILL_DATE " &
                                                                " , :P_INV_DATE " &
                                                                " , :P_BIL_PERIOD_START_DATE " &
                                                                " , :P_BIL_PERIOD_END_DATE " &
                                                                " , :P_DESCRIPTION " &
                                                                " , :P_VOID_REASON " &
                                                                " , :P_MEMO " &
                                                                " ,  l_bil_sta_id " &
                                                                " ,  l_bil_typ_id " &
                                                                " , :P_REP_LOC_ID                   " &
                                                                " , :P_CR_FOR_BIL_HDR_ID " &
                                                                " , :P_GL_DATE  " &
                                                            " ) ; " &
                                                    "   :P_BIL_HDR_ID := l_bil_hdr_id ; " &
                                                    "   END IF ; " &
                                                    "  /* Ensure that the bil_hdr_id exists */ " &
                                                "   IF l_bil_hdr_id IS NOT NULL THEN " &
                                                    "  /* Create the records */ " &
                                                    "  /* Get the records from the original bill that are not yet been credited */ " &
                                                    "  FOR rec IN (  " &
                                                        " SELECT  " &
                                                            " * " &
                                                        " FROM " &
                                                            " bill_details " &
                                                        " WHERE " &
                                                            " bil_hdr_id = :P_CR_FOR_BIL_HDR_ID " &
                                                            " AND ( bil_amt - bil_pkg.bil_dtl_max_cr_amt(bil_dtl_id)) > 0 " &
                                                        " ) " &
                                                    " LOOP " &
                                                        "  /* Associate bil_pkg to the funciton on 02/21/2011 by Peru   */ " &
                                                        "  l_rem_cr_amt := bil_pkg.bil_dtl_max_cr_amt(rec.bil_dtl_id) - rec.bil_amt; " &
                                                        "  /* Create the records  */ " &
                                                        "  /* Get the records from the original bill that are not yet been credited  */ " &
                                                        " INSERT INTO bill_details " &
                                                            " ( " &
                                                                " bil_dtl_id " &
                                                                " , bil_amt " &
                                                                " , bil_benefit_amt " &
                                                                " , bil_period_start_date " &
                                                                " , bil_period_end_date " &
                                                                " , bil_adjust_flag " &
                                                                " , bil_receivable_flag " &
                                                                " , prt_cvg_id " &
                                                                " , fee_typ_id " &
                                                                " , pln_id " &
                                                                " , collect_clm_rsv_flag " &
                                                                " , prt_loc_id " &
                                                                " , bil_hdr_id " &
                                                                " , cr_for_bil_dtl_id " &
                                                                " , claim_reserve_flag " &
                                                            " ) " &
                                                        " VALUES " &
                                                            " (" &
                                                                " cla_bil_dtl_seq.nextval " &
                                                                "  ,l_rem_cr_amt " &
                                                                "  ,rec.bil_benefit_amt " &
                                                                "  ,rec.bil_period_start_date " &
                                                                "  ,rec.bil_period_end_date " &
                                                                "  ,rec.bil_adjust_flag " &
                                                                "  ,rec.bil_receivable_flag " &
                                                                "  ,rec.prt_cvg_id " &
                                                                "  ,rec.fee_typ_id " &
                                                                "  ,rec.pln_id " &
                                                                "  ,rec.collect_clm_rsv_flag " &
                                                                "  ,rec.prt_loc_id " &
                                                                " , l_bil_hdr_id " &
                                                                " , rec.bil_dtl_id " &
                                                                " , rec.claim_reserve_flag " &
                                                            " ); " &
                                                    " END LOOP ;" &
                                                    "   :P_BIL_HDR_ID := l_bil_hdr_id ; " &
                                                " END IF ;" &
                                            " END IF; " &
                                            "   :P_MESSAGE := 'SUCCESS' ; " &
                                            " EXCEPTION " &
                                                " WHEN OTHERS THEN " &
                                                    "  :P_MESSAGE:= 'ERR IN COPYING DETAIL LINES -'|| SQLERRM; " &
                                                " ROLLBACK; " &
                                    " END; "

            cmd = HttpContext.Current.Session("ConnCreditMemo").CreateCommand
            cmd.Transaction = HttpContext.Current.Session("TransCreditMemo")
            cmd.CommandText = CopyLinesQry
            l_bil_hdr_id = New OracleParameter("P_BIL_HDR_ID", OracleType.Char, 20)
            l_bil_hdr_id.Direction = ParameterDirection.InputOutput
            l_bil_hdr_id.Value = IIf(cr_for_bil_hdr_id = "", DBNull.Value, cr_for_bil_hdr_id)
            cmd.Parameters.Add(l_bil_hdr_id)
            cmd.Parameters.Add("P_BILL_STATUS_CODE", OracleType.VarChar, 10).Value = status
            cmd.Parameters.Add("P_CR_FOR_BIL_HDR_ID", OracleType.VarChar).Value = bill_num
            cmd.Parameters.Add("P_INV_DATE", OracleType.DateTime).Value = bill_date
            cmd.Parameters.Add("P_BILL_DATE", OracleType.DateTime).Value = bill_date
            cmd.Parameters.Add("P_BIL_PERIOD_START_DATE", OracleType.DateTime).Value = start_date
            cmd.Parameters.Add("P_BIL_PERIOD_END_DATE", OracleType.DateTime).Value = end_date
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 255).Value = description
            cmd.Parameters.Add("P_VOID_REASON", OracleType.VarChar, 255).Value = void_reason
            cmd.Parameters.Add("P_MEMO", OracleType.VarChar, 255).Value = memo
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.VarChar, 10).Value = rep_loc_id
            cmd.Parameters.Add("P_GL_DATE", OracleType.DateTime).Value = gl_date

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            l_bil_hdr_id.Value = l_bil_hdr_id.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS|" + l_bil_hdr_id.Value
            Else
                HttpContext.Current.Session("TransCreditMemo").RollBack()
                HttpContext.Current.Session("ConnCreditMemo").Close()
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            HttpContext.Current.Session("TransCreditMemo").RollBack()
            HttpContext.Current.Session("ConnCreditMemo").Close()
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function Commit_function() As String
        Dim result As String = "SUCCESS"
        If HttpContext.Current.Session("ConnCreditMemo").ToString = "System.Data.OracleClient.OracleConnection" Then
            If HttpContext.Current.Session("ConnCreditMemo").state = System.Data.ConnectionState.Open Then
                HttpContext.Current.Session("TransCreditMemo").Commit()
                HttpContext.Current.Session("ConnCreditMemo").Close()
            End If
        End If
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ApproveBill(ByVal BillHdrId As String) As String
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim l_format As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_format = "ERROR|Session Expired"
            Return l_format
        End If
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            Con.Open()
            Dim ApproveQuery As String = " SELECT bil_pkg.bil_can_approve ( " & BillHdrId & ") FROM DUAL "
            cmd = New OracleCommand(ApproveQuery, Con)
            l_format = "SUCCESS|" + cmd.ExecuteScalar()
        Catch ex As Exception
            l_format = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return l_format
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function BillStatusinsert(ByVal p_bil_hdr_id As Int32) As String
        Dim cmd As New OracleCommand
        Dim l_result As String = "SUCCESS"
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim StatusCode As OracleParameter
        Dim ErrMsg As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            l_result = "ERROR|Session Expired"
            Return l_result
        End If

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            Dim BillStatus As String = " BEGIN " &
                                                   " UPDATE bill_hdrs SET BIL_STA_ID = bil_pkg.get_bil_sta_appr_id WHERE BIL_HDR_ID = :P_BIL_HDR_ID ; " &
                                                   " :P_BIL_STATUS_CODE := bil_pkg.get_bil_sta_code (bil_pkg.get_bil_sta_appr_id); " &
                                                   " :P_MESSAGE := 'SUCCESS' ; " &
                                           " EXCEPTION " &
                                                   " WHEN OTHERS THEN " &
                                                        ":P_MESSAGE := 'ERROR IN GETTING APPROVE STATUS - '||SQLERRM ;" &
                                                        "ROLLBACK;" &
                                           " END ; "

            con.Open()
            cmd = New OracleCommand(BillStatus, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BIL_HDR_ID", OracleType.Number).Value = p_bil_hdr_id

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            StatusCode = New OracleParameter("P_BIL_STATUS_CODE", OracleType.Char, 2000)
            StatusCode.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(StatusCode)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            StatusCode.Value = StatusCode.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                l_result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            l_result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function chkBillCancel(ByVal BillHdrId As String) As String
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim l_Cancelformat As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_Cancelformat = "ERROR|" + "Session Expired"
            Return l_Cancelformat
        End If

        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            Con.Open()
            Dim CancelQuery As String = " SELECT bil_pkg.bil_can_cancel( " & BillHdrId & ") FROM DUAL "
            cmd = New OracleCommand(CancelQuery, Con)
            l_Cancelformat = "SUCCESS|" + cmd.ExecuteScalar()

        Catch ex As Exception
            l_Cancelformat = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return l_Cancelformat
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function BillStatusCancel(ByVal p_bil_hdr_id As Int32) As String
        Dim statuscode As OracleParameter
        Dim cmd As New OracleCommand
        Dim returnvalue As String = "SUCCESS"
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim ErrMsg As New OracleParameter

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            Dim BillStatus As String = " BEGIN " &
                                           " UPDATE bill_hdrs SET bil_sta_id = bil_pkg.get_bil_sta_canc_id WHERE BIL_HDR_ID = :P_BIL_HDR_ID ; " &
                                               " :P_BIL_STATUS_CODE := bil_pkg.get_bil_sta_code (bil_pkg.get_bil_sta_canc_id ); " &
                                               " :P_MESSAGE := 'SUCCESS' ; " &
                                       " EXCEPTION " &
                                               " WHEN OTHERS THEN " &
                                                    ":P_MESSAGE := 'ERROR IN GETTING CANCEL STATUS - '||SQLERRM ;" &
                                                    "ROLLBACK;" &
                                       " END ; "
            con.Open()
            cmd = New OracleCommand(BillStatus, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BIL_HDR_ID", OracleType.Number).Value = p_bil_hdr_id

            statuscode = New OracleParameter("P_BIL_STATUS_CODE", OracleType.Char, 2000)
            statuscode.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(statuscode)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            statuscode.Value = statuscode.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                returnvalue = ErrMsg.Value + "|" + statuscode.Value
            End If

        Catch ex As Exception
            returnvalue = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return returnvalue
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function BilAmtCalculation(ByVal bil_hdr_id As String, ByVal ShortcutKey As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " SELECT " &
                             " bd.bil_dtl_id " &
                             "  , bd.bil_amt											    bill_amt   " &
                             "  , bil_pkg.bil_dtl_max_cr_amt ( bil_dtl_id )				so_far_amt " &
                      " FROM " &
                            "  bill_details bd " &
                     " WHERE " &
                             " bd.bil_dtl_id = " & bil_hdr_id
            con.Open()
            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader
            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("bil_dtl_id").ToString + "|" + dr("bill_amt").ToString + "|" + dr("so_far_amt").ToString + "|" + ShortcutKey.ToString
                dr.Close()
            End If
            dr.Dispose()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCreditMemoReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CrDbMemo", paramlist, "PDF")
        Return OutFileName
    End Function
End Class
Public Class MemoDetails
    Private _bil_hdr_id As Int32
    Private _max_cr_amt As String
    Private _bill_amt As String
    Private _ssn As String
    Private _member_id As String
    Private _fee_typ_id As String
    Private _fee_type As String
    Private _cvg_code As String
    Private _plan_num As String
    Private _pty_name As String
    Private _total_amount As String
    Private _prt_cvg_id As String
    Private _pln_id As String
    Private _prt_loc_id As String
    Private _cr_bil_dtl_id As String
    Private _bil_receivable_flag As String
    Private _collect_clm_rsv_flag As String
    Private _claim_reserve_flag As String
    Private _bil_dtl_id As String
    Private _ErrMsg As String

    Public Property bil_hdr_id() As Int32
        Get
            Return Me._bil_hdr_id
        End Get

        Set(ByVal value As Int32)
            If Me._bil_hdr_id <> value Then
                Me._bil_hdr_id = value
            End If

        End Set
    End Property

    Public Property max_cr_amt() As String
        Get
            Return Me._max_cr_amt
        End Get

        Set(ByVal value As String)
            If Me._max_cr_amt <> value Then
                Me._max_cr_amt = value
            End If

        End Set
    End Property

    Public Property bill_amt() As String
        Get
            Return Me._bill_amt
        End Get

        Set(ByVal value As String)
            If Me._bill_amt <> value Then
                Me._bill_amt = value
            End If

        End Set
    End Property

    Public Property ssn() As String
        Get
            Return Me._ssn
        End Get
        Set(ByVal value As String)
            If Me._ssn <> value Then
                Me._ssn = value
            End If
        End Set
    End Property

    Public Property member_id() As String
        Get
            Return Me._member_id
        End Get
        Set(ByVal value As String)
            If Me._member_id <> value Then
                Me._member_id = value
            End If
        End Set
    End Property

    Public Property fee_typ_id() As String
        Get
            Return Me._fee_typ_id
        End Get
        Set(ByVal value As String)
            If Me._fee_typ_id <> value Then
                Me._fee_typ_id = value
            End If
        End Set
    End Property

    Public Property cvg_code() As String
        Get
            Return Me._cvg_code
        End Get
        Set(ByVal value As String)
            If Me._cvg_code <> value Then
                Me._cvg_code = value
            End If
        End Set
    End Property

    Public Property plan_num() As String
        Get
            Return Me._plan_num
        End Get
        Set(ByVal value As String)
            If Me._plan_num <> value Then
                Me._plan_num = value
            End If
        End Set
    End Property

    Public Property fee_type() As String
        Get
            Return Me._fee_type
        End Get
        Set(ByVal value As String)
            If Me._fee_type <> value Then
                Me._fee_type = value
            End If
        End Set
    End Property

    Public Property pty_name() As String
        Get
            Return Me._pty_name
        End Get
        Set(ByVal value As String)
            If Me._pty_name <> value Then
                Me._pty_name = value
            End If
        End Set
    End Property

    Public Property total_amount() As String
        Get
            Return Me._total_amount
        End Get
        Set(ByVal value As String)
            If Me._total_amount <> value Then
                Me._total_amount = value
            End If
        End Set
    End Property

    Public Property prt_cvg_id() As String
        Get
            Return Me._prt_cvg_id
        End Get
        Set(ByVal value As String)
            If Me._prt_cvg_id <> value Then
                Me._prt_cvg_id = value
            End If
        End Set
    End Property

    Public Property pln_id() As String
        Get
            Return Me._pln_id
        End Get
        Set(ByVal value As String)
            If Me._pln_id <> value Then
                Me._pln_id = value
            End If
        End Set
    End Property

    Public Property prt_loc_id() As String
        Get
            Return Me._prt_loc_id
        End Get
        Set(ByVal value As String)
            If Me._prt_loc_id <> value Then
                Me._prt_loc_id = value
            End If
        End Set
    End Property

    Public Property cr_bil_dtl_id() As String
        Get
            Return Me._cr_bil_dtl_id
        End Get
        Set(ByVal value As String)
            If Me._cr_bil_dtl_id <> value Then
                Me._cr_bil_dtl_id = value
            End If
        End Set
    End Property

    Public Property bil_receivable_flag() As String
        Get
            Return Me._bil_receivable_flag
        End Get
        Set(ByVal value As String)
            If Me._bil_receivable_flag <> value Then
                Me._bil_receivable_flag = value
            End If
        End Set
    End Property

    Public Property collect_clm_rsv_flag() As String
        Get
            Return Me._collect_clm_rsv_flag
        End Get
        Set(ByVal value As String)
            If Me._collect_clm_rsv_flag <> value Then
                Me._collect_clm_rsv_flag = value
            End If
        End Set
    End Property

    Public Property claim_reserve_flag() As String
        Get
            Return Me._claim_reserve_flag
        End Get
        Set(ByVal value As String)
            If Me._claim_reserve_flag <> value Then
                Me._claim_reserve_flag = value
            End If
        End Set
    End Property

    Public Property bil_dtl_id() As String
        Get
            Return Me._bil_dtl_id
        End Get
        Set(ByVal value As String)
            If Me._bil_dtl_id <> value Then
                Me._bil_dtl_id = value
            End If
        End Set
    End Property

    Public Property ErrMsg() As String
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
