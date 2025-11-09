'=====================================================================================
'' Purpose : To enter, reverse, apply receipts.
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Karthik              01-Sep-2015          Initial
''
''  Vijayalakshmi        02-Nov-2015          Added ToUpper in GetReceiptBatch and Page_unload event and Filter width changed 
''
''  Karthik              23-Nov-2015          Fixed alignment issue in apply tab, document number validation.
''
''  Karthik              17-Dec-2015          Query fix.
''
''  Karthik              21-Jan-2016          Fixed issue with combobox in batchedit grid, changed validateDocNum subroutine to call a function for validation.
''
''  Karthik              03-Jun-2016          Revisit, batch edit delete button exposed, Implemented apply all option.
''
''  Karthik              04-Oct-2016          Fixed issue while selecting open receipts, added a validation in rgOpenBills_OnRowSelecting function. 
''
''  Karthik              05-Oct-2016          sdsOpenBills query performance enhancement and related changes.
''
''  Karthik              24-Nov-2016          Fixed issue with printing receipt batch in view mode.
''
''  Karthik              26-Dec-2016          Implemented F3 option.
''
''  Karthik              13-Mar-2017          Implemented F4, F6 option.
''
''  Karthik              20-Mar-2017          Fixed combobox retaining old items, alignment issue in receipt batches tab.
''
''  Karthik              22-Mar-2017          Changed raddataform to table in apply tab.
''
''  Karthik              04-Apr-2017          Enabled keyboard navigation, paging in rgBillsToUnapp grid.
''
''  Karthik              10-Apr-2017          Implemented wildcard search on batch date, gl date.
''
''  Priyanka C.S.        03-May-2017          Added Amount TextBox in Query Receipts.
''
''  Priyanka C.S.        07-Feb-2018          Fixed the Applied Amount Validation issue.
''
''  Priyanka C.S.        21-Aug-2018          Changed logic with Doc Num Validation (considering only interface pty num for duplicate check).
'=====================================================================================

Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports System.Collections.Generic

Partial Class PM_Account_Receipts
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim wsBackStage As New wsBackStage
    Dim wsAccount As New wsAccount
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim totAppAmt As Double

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        sdsBankAcc.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsReceiptBatches.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AccReceipts")
        edsReceipts.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AccReceipts")
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsOpenReceipts.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsOpenBills.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsQryReceipts.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsAppliedBills.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsQryBillDet.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsAppliedRec.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsQryBilRecDet.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsReverseRec.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsExpBillApp.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsUnappRec.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsBillsToUnapp.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        If Request("Context") = "View" Then
            rgReceipts.MasterTableView.EditMode = GridEditMode.InPlace
            rgReceipts.MasterTableView.GetColumn("Delete").Visible = False
            rgOpenBills.MasterTableView.Columns(0).Display = False
            rbSaveBillApp.Visible = False
            rgBillDetails.MasterTableView.Columns(0).Display = False
            rbReverseRec.Visible = False
            rbCancel.Visible = False
            rgBillsToUnapp.MasterTableView.GetColumn("Unapply").Display = False
            TryCast(tblBillDetails.FindControl("tdSumBilAmt"), HtmlTableCell).Style.Add("padding-left", "91px")
            rbApplyAll.Visible = False
        End If

        If Not Page.IsPostBack Then
            rtsReceipts_TabClick(rtsReceipts, New Telerik.Web.UI.RadTabStripEventArgs(rtsReceipts.SelectedTab))
        End If
        TryCast(ucBillHdrsView.FindControl("rbReport"), RadButton).Visible = False
        rlbDocNumValClient.Items.Clear()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReceiptBatches(ByVal sortExpression As String, ByVal filterExpression As String, ByVal pageIndex As Int16, ByVal pageSize As Int16) As Generic.List(Of ReceiptBatches)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim RecBatList As New System.Collections.Generic.List(Of ReceiptBatches)
        Dim daReceiptBatches As New OracleDataAdapter
        Dim dsReceiptBatches As New DataSet
        Dim l_rec_batches As New ReceiptBatches
        Dim fromRecNo, toRecNo As Int16

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_rec_batches = New ReceiptBatches
            l_rec_batches.ErrMsg = "Session Expired"
            RecBatList.Add(l_rec_batches)
            Return RecBatList
        End If

        If sortExpression = "" Then
            sortExpression = " rec_bch_date desc "
        End If
        If filterExpression = "" Then
            filterExpression = "rb.rec_bch_id=0"
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        sortExpression = sortExpression & ", rec_bch_id "

        Try
            query = " SELECT * FROM ( " & _
                        " SELECT " & _
                            " q.* " & _
                            " , ROW_NUMBER() OVER ( ORDER BY " & sortExpression & " ) rnum " & _
                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                        " FROM ( " & _
                            " SELECT " & _
                                "  rb.rec_bch_date " & _
                                " ,rb.rec_bch_id " & _
                                " ,rb.description " & _
                                " ,rb.gl_date " & _
                            " FROM " & _
                                " receipt_batches rb " & _
                        " ) q WHERE 1 = 1 AND " & filterExpression.ToUpper & _
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            con.Open()
            cmd = New OracleCommand(query, con)
            daReceiptBatches.SelectCommand = cmd
            daReceiptBatches.Fill(dsReceiptBatches)
            For Each drRecBatch As DataRow In dsReceiptBatches.Tables(0).Rows
                l_rec_batches = New ReceiptBatches
                l_rec_batches.RecBatID = drRecBatch("rec_bch_id").ToString
                l_rec_batches.description = drRecBatch("description").ToString
                l_rec_batches.BatchDate = Format(drRecBatch("rec_bch_date"), "MM-dd-yyyy").ToString
                l_rec_batches.glDate = Format(drRecBatch("gl_date"), "MM-dd-yyyy").ToString
                l_rec_batches.RowCount = drRecBatch("rows_count")
                l_rec_batches.ErrMsg = "SUCCESS"
                RecBatList.Add(l_rec_batches)
            Next
        Catch ex As Exception
            l_rec_batches = New ReceiptBatches
            l_rec_batches.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RecBatList.Add(l_rec_batches)
        Finally
            daReceiptBatches.Dispose()
            dsReceiptBatches.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return RecBatList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReportingLocations(ByVal sortExpression As String, ByVal filterExpression As String) As Generic.List(Of ReportingLocations)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim RepLocList As New System.Collections.Generic.List(Of ReportingLocations)
        Dim daRepLoc As New OracleDataAdapter
        Dim dsRepLoc As New DataSet
        Dim l_rep_loc As New ReportingLocations

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_rep_loc = New ReportingLocations
            l_rep_loc.ErrMsg = "Session Expired"
            RepLocList.Add(l_rep_loc)
            Return RepLocList
        End If

        If sortExpression = "" Then
            sortExpression = "grpName,rl.rep_loc_code"
        End If
        If filterExpression = "" Then
            filterExpression = "AND rl.rep_loc_id=0"
        End If
        Try
            query = " SELECT " & _
                              "   rl.rep_loc_id " & _
                              " , rl.rep_loc_code " & _
                              " , rl.description " & _
                              " , g.grp_num || ' (' || g.name || ') '  grpName " & _
                              " , g.grp_num " & _
                              " , g.name " & _
                       " FROM " & _
                              " reporting_locations rl " & _
                              " JOIN groups g ON (g.grp_id=rl.grp_id) " & _
                      " WHERE " & _
                              " (rl.billable_flag='Y' AND cobra_flag='N') " & filterExpression.ToUpper & _
                   " ORDER BY " & sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daRepLoc.SelectCommand = cmd
            daRepLoc.Fill(dsRepLoc)
            For Each drRepLoc As DataRow In dsRepLoc.Tables(0).Rows
                l_rep_loc = New ReportingLocations
                l_rep_loc.RepLocID = drRepLoc("rep_loc_id").ToString
                l_rep_loc.RepLocCode = drRepLoc("rep_loc_code").ToString
                l_rep_loc.Description = drRepLoc("description").ToString
                l_rep_loc.GrpName = drRepLoc("name").ToString
                l_rep_loc.GrpNum = drRepLoc("grp_num").ToString
                l_rep_loc.ErrMsg = "SUCCESS"
                RepLocList.Add(l_rep_loc)
            Next
        Catch ex As Exception
            l_rep_loc = New ReportingLocations
            l_rep_loc.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RepLocList.Add(l_rep_loc)
        Finally
            daRepLoc.Dispose()
            dsRepLoc.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return RepLocList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetOpenReceipts(ByVal rep_loc_id As String, ByVal sortExpression As String) As Generic.List(Of OpenReceipts)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim OpenRecList As New System.Collections.Generic.List(Of OpenReceipts)
        Dim daOpenRec As New OracleDataAdapter
        Dim dsOpenRec As New DataSet
        Dim l_open_rec As New OpenReceipts

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_open_rec = New OpenReceipts
            l_open_rec.ErrMsg = "Session Expired"
            OpenRecList.Add(l_open_rec)
            Return OpenRecList
        End If

        If sortExpression = "" Then
            sortExpression = "rb.rec_bch_date desc,rh.document_num"
        End If
        Try
            query = " SELECT " & _
                              "   rh.rec_hdr_id " & _
                              " , rh.document_num " & _
                              " , rh.amount " & _
                              " , rb.rec_bch_date " & _
                              " , rct_pkg.rct_unapplied_amt(rh.rec_hdr_id) unapp_amt " & _
                       " FROM " & _
                              " receipt_hdrs rh " & _
                              " JOIN receipt_batches rb ON (rb.rec_bch_id=rh.rec_bch_id) " & _
                      " WHERE " & _
                              " rh.rep_loc_id=" & rep_loc_id & _
                              " AND rh.reversal_rec_hdr_id IS NULL " & _
                              " AND rct_pkg.rct_is_open(rh.rec_hdr_id)='TRUE'" & _
                              " AND rb.rec_bch_date>TO_DATE('31-DEC-04','DD-MON-RR') " & _
                   " ORDER BY " & sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daOpenRec.SelectCommand = cmd
            daOpenRec.Fill(dsOpenRec)
            For Each drOpenRec As DataRow In dsOpenRec.Tables(0).Rows
                l_open_rec = New OpenReceipts
                l_open_rec.RecHdrID = drOpenRec("rec_hdr_id").ToString
                l_open_rec.DocumentNum = drOpenRec("document_num").ToString
                l_open_rec.Amount = String.Format("{0:n}", drOpenRec("amount")).ToString
                l_open_rec.RecBchDate = Format(drOpenRec("rec_bch_date"), "MM-dd-yyyy").ToString
                l_open_rec.UnappAmt = String.Format("{0:n}", drOpenRec("unapp_amt")).ToString
                l_open_rec.ErrMsg = "SUCCESS"
                OpenRecList.Add(l_open_rec)
            Next
        Catch ex As Exception
            l_open_rec = New OpenReceipts
            l_open_rec.ErrMsg = ex.Message.ToString.Replace("""", "'")
            OpenRecList.Add(l_open_rec)
        Finally
            daOpenRec.Dispose()
            dsOpenRec.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return OpenRecList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBillDetails(ByVal rec_hdr_id As String, ByVal bil_hdr_id As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExplist As List(Of GridFilterExpression)) As Generic.List(Of BillDetails)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query, filterExpressionVal As String
        Dim BilDetList As New System.Collections.Generic.List(Of BillDetails)
        Dim daBilDet As New OracleDataAdapter
        Dim dsBilDet As New DataSet
        Dim l_bil_det As New BillDetails
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_bil_det = New BillDetails
            l_bil_det.ErrMsg = "Session Expired"
            BilDetList.Add(l_bil_det)
            Return BilDetList
        End If


        sortExpression = " ORDER BY " & IIf(sortExpression = String.Empty, "PtyName NULLS FIRST, BilAmt, FeeCode", sortExpression)

        For Each expression As GridFilterExpression In filterExplist
            filterExpressionVal = wsAccount.GetFilterExpression(expression)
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

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            query = " SELECT * FROM ( " & _
                        " SELECT " & _
                            " q.* " & _
                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " & _
                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                        " FROM ( " & _
                            " SELECT " & _
                                "  vw.fid_ssn       FidSsn " & _
                                " ,vw.bil_amt       BilAmt " & _
                                " ,vw.pty_name      PtyName " & _
                                " ,vw.fee_code      FeeCode " & _
                                " ,vw.bil_hdr_id " & _
                                " ,vw.bil_dtl_id " & _
                                " ,rct_pkg.bil_dtl_open_amt(vw.bil_dtl_id)      OpenAmt " & _
                                " ,DECODE(rct_pkg.bil_dtl_applied_amt(vw.bil_dtl_id," & rec_hdr_id & ")-rct_pkg.bil_dtl_reversal_amt(vw.bil_dtl_id," & rec_hdr_id & "),0,'',rct_pkg.bil_dtl_applied_amt(vw.bil_dtl_id," & rec_hdr_id & ")-rct_pkg.bil_dtl_reversal_amt(vw.bil_dtl_id," & rec_hdr_id & ")) appl_amt" & _
                                " ,NVL(rct_pkg.bil_dtl_open_amt(vw.bil_dtl_id),0)+NVL(rct_pkg.bil_dtl_applied_amt(vw.bil_dtl_id," & rec_hdr_id & "),0)-NVL(rct_pkg.bil_dtl_reversal_amt(vw.bil_dtl_id," & rec_hdr_id & "),0) max_app_amt" & _
                            " FROM " & _
                                " rct_app_bil_dtl_view vw " & _
                            " WHERE " & _
                                " vw.bil_hdr_id= " & bil_hdr_id & _
                                " AND rct_pkg.bil_dtl_is_open(vw.bil_dtl_id," & rec_hdr_id & ")= ecs_pkg.const_true " & _
                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            con.Open()
            cmd = New OracleCommand(query, con)
            daBilDet.SelectCommand = cmd
            daBilDet.Fill(dsBilDet)
            For Each drBilDet As DataRow In dsBilDet.Tables(0).Rows
                l_bil_det = New BillDetails
                l_bil_det.FidSsn = drBilDet("FidSsn").ToString
                l_bil_det.BilAmt = String.Format("{0:n}", drBilDet("BilAmt")).ToString
                l_bil_det.OpenAmt = String.Format("{0:n}", drBilDet("OpenAmt")).ToString
                l_bil_det.PtyName = drBilDet("PtyName").ToString
                l_bil_det.FeeCode = drBilDet("FeeCode").ToString
                l_bil_det.BilHdrId = drBilDet("bil_hdr_id").ToString
                l_bil_det.BilDtlId = drBilDet("bil_dtl_id").ToString
                l_bil_det.AppAmt = drBilDet("appl_amt").ToString
                l_bil_det.MaxAppAmt = drBilDet("max_app_amt").ToString
                l_bil_det.RowCount = drBilDet("rows_count").ToString
                l_bil_det.ErrMsg = "SUCCESS"
                BilDetList.Add(l_bil_det)
            Next
        Catch ex As Exception
            l_bil_det = New BillDetails
            l_bil_det.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BilDetList.Add(l_bil_det)
        Finally
            daBilDet.Dispose()
            dsBilDet.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return BilDetList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetQryReceipts(ByVal sortExpression As String, ByVal filterCond As String) As Generic.List(Of QryReceipts)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim QryRecList As New System.Collections.Generic.List(Of QryReceipts)
        Dim daQryRec As New OracleDataAdapter
        Dim dsQryRec As New DataSet
        Dim l_qry_rec As New QryReceipts

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_qry_rec = New QryReceipts
            l_qry_rec.ErrMsg = "Session Expired"
            QryRecList.Add(l_qry_rec)
            Return QryRecList
        End If

        If sortExpression = "" Then
            sortExpression = "rhv.grp_num, rhv.rep_loc_code, rhv.rec_bch_date desc"
        End If

        Try
            query = " SELECT " & _
                              "   rhv.rec_hdr_id " & _
                              " , rhv.document_num " & _
                              " , rhv.grp_num " & _
                              " , rhv.rep_loc_code " & _
                              " , rhv.amount " & _
                              " , rhv.rec_bch_date " & _
                        " FROM " & _
                              " receipt_hdrs_view rhv " & _
                        " WHERE " & filterCond.ToUpper & _
                        " ORDER BY " & sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daQryRec.SelectCommand = cmd
            daQryRec.Fill(dsQryRec)
            For Each drQryRec As DataRow In dsQryRec.Tables(0).Rows
                l_qry_rec = New QryReceipts
                l_qry_rec.RecHdrId = drQryRec("rec_hdr_id").ToString
                l_qry_rec.DocumentNum = drQryRec("document_num").ToString
                l_qry_rec.Amount = String.Format("{0:n}", drQryRec("amount")).ToString
                l_qry_rec.RecBchDate = Format(drQryRec("rec_bch_date"), "MM-dd-yyyy").ToString
                l_qry_rec.GrpNum = drQryRec("grp_num").ToString
                l_qry_rec.Location = drQryRec("rep_loc_code").ToString
                l_qry_rec.ErrMsg = "SUCCESS"
                QryRecList.Add(l_qry_rec)
            Next
        Catch ex As Exception
            l_qry_rec = New QryReceipts
            l_qry_rec.ErrMsg = ex.Message.ToString.Replace("""", "'")
            QryRecList.Add(l_qry_rec)
        Finally
            daQryRec.Dispose()
            dsQryRec.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return QryRecList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReverseRec(ByVal sortExpression As String, ByVal filterCond As String, ByVal context As String) As Generic.List(Of QryReceipts)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim QryRevRec As New System.Collections.Generic.List(Of QryReceipts)
        Dim daRevRec As New OracleDataAdapter
        Dim dsRevRec As New DataSet
        Dim l_rev_rec As New QryReceipts
        Dim whereCond As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_rev_rec = New QryReceipts
            l_rev_rec.ErrMsg = "Session Expired"
            QryRevRec.Add(l_rev_rec)
            Return QryRevRec
        End If

        If sortExpression = "" Then
            sortExpression = "rb.rec_bch_date desc,g.grp_num,rh.document_num"
        End If
        If context = "reverse" Then
            whereCond = " AND rh.reversal_rec_hdr_id IS NULL " & _
                        " AND EXISTS (select 1 from bill_applications ba where ba.rec_hdr_id=rh.rec_hdr_id and ba.exp_bch_id is not null) "
        Else
            whereCond = " AND rh.reversal_rec_hdr_id IS NULL " & _
                       " AND EXISTS (select 1 from bill_applications ba where ba.rec_hdr_id=rh.rec_hdr_id and ba.exp_bch_id is not null) "
        End If
        Try
            query = " SELECT " & _
                              "   rh.rec_hdr_id " & _
                              " , rh.document_num " & _
                              " , g.grp_num " & _
                              " , rl.rep_loc_code " & _
                              " , rh.amount " & _
                              " , rb.rec_bch_date " & _
                        " FROM " & _
                              " receipt_hdrs rh " & _
                              " JOIN receipt_batches rb ON(rb.rec_bch_id=rh.rec_bch_id) " & _
                              " JOIN reporting_locations rl ON(rl.rep_loc_id=rh.rep_loc_id) " & _
                              " JOIN groups g ON(g.grp_id=rl.grp_id) " & _
                        " WHERE " & filterCond.ToUpper & whereCond & _
                        " ORDER BY " & sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daRevRec.SelectCommand = cmd
            daRevRec.Fill(dsRevRec)
            For Each drQryRec As DataRow In dsRevRec.Tables(0).Rows
                l_rev_rec = New QryReceipts
                l_rev_rec.RecHdrId = drQryRec("rec_hdr_id").ToString
                l_rev_rec.DocumentNum = drQryRec("document_num").ToString
                l_rev_rec.Amount = String.Format("{0:n}", drQryRec("amount")).ToString
                l_rev_rec.RecBchDate = Format(drQryRec("rec_bch_date"), "MM-dd-yyyy").ToString
                l_rev_rec.GrpNum = drQryRec("grp_num").ToString
                l_rev_rec.Location = drQryRec("rep_loc_code").ToString
                l_rev_rec.ErrMsg = "SUCCESS"
                QryRevRec.Add(l_rev_rec)
            Next
        Catch ex As Exception
            l_rev_rec = New QryReceipts
            l_rev_rec.ErrMsg = ex.Message.ToString.Replace("""", "'")
            QryRevRec.Add(l_rev_rec)
        Finally
            daRevRec.Dispose()
            dsRevRec.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return QryRevRec
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function validateDocNum(ByVal rec_hdr_id As String, ByVal rep_loc_id As String, ByVal doc_num As String, ByVal index As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim message As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired|" & index
        End If

        Try
            query = " BEGIN " & _
                        " /* -- The document number should not be duplicated for a given */ " & _
                        " /* -- interface party number (thru reporting location) */ " & _
                        " IF rct_pkg.document_num_is_dup(:P_DOCUMENT_NUM, :P_REP_LOC_ID, :P_REC_HDR_ID) = ecs_pkg.const_true THEN " & _
                        " /* --Message */ " & _
                           " :P_MESSAGE := 'The check number can not be duplicated for this Location. Please suffix the number with ""-MM-DD-YYYY""' ;" & _
                        " ELSE " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                        " END IF ; " & _
                        " Exception " & _
                            " WHEN OTHERS THEN " & _
                                   " :P_MESSAGE := sqlerrm ; " & _
                    " END; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_DOCUMENT_NUM", OracleType.VarChar).Value = doc_num
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.VarChar).Value = rep_loc_id
            cmd.Parameters.Add("P_REC_HDR_ID", OracleType.VarChar).Value = rec_hdr_id
            message = New OracleParameter("P_MESSAGE", OracleType.VarChar, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()

            If message.Value <> "SUCCESS" Then
                retVal = message.Value
            End If

        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal + "|" + index
    End Function

    Public Class ReceiptBatches
        Private _RecBatID As String
        Private _description As String
        Private _BatchDate As String
        Private _glDate As String
        Private _RowCount As Int32
        Private _ErrMsg As String

        Public Property RecBatID As String
            Get
                Return Me._RecBatID
            End Get
            Set(ByVal value As String)
                If Me._RecBatID <> value Then
                    Me._RecBatID = value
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

        Public Property glDate As String
            Get
                Return Me._glDate
            End Get
            Set(ByVal value As String)
                If Me._glDate <> value Then
                    Me._glDate = value
                End If
            End Set
        End Property

        Public Property BatchDate As String
            Get
                Return Me._BatchDate
            End Get
            Set(ByVal value As String)
                If Me._BatchDate <> value Then
                    Me._BatchDate = value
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

    Public Class ReportingLocations
        Private _RepLocID As String
        Private _Description As String
        Private _RepLocCode As String
        Private _GrpNum As String
        Private _GrpName As String
        Private _ErrMsg As String

        Public Property RepLocID As String
            Get
                Return Me._RepLocID
            End Get
            Set(ByVal value As String)
                If Me._RepLocID <> value Then
                    Me._RepLocID = value
                End If
            End Set
        End Property

        Public Property Description As String
            Get
                Return _Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
                End If
            End Set
        End Property

        Public Property RepLocCode As String
            Get
                Return Me._RepLocCode
            End Get
            Set(ByVal value As String)
                If Me._RepLocCode <> value Then
                    Me._RepLocCode = value
                End If
            End Set
        End Property

        Public Property GrpNum As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property

        Public Property GrpName As String
            Get
                Return Me._GrpName
            End Get
            Set(ByVal value As String)
                If Me._GrpName <> value Then
                    Me._GrpName = value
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

    Public Class OpenReceipts
        Private _RecHdrID As String
        Private _DocumentNum As String
        Private _Amount As String
        Private _RecBchDate As String
        Private _UnappAmt As String
        Private _ErrMsg As String

        Public Property RecHdrID As String
            Get
                Return Me._RecHdrID
            End Get
            Set(ByVal value As String)
                If Me._RecHdrID <> value Then
                    Me._RecHdrID = value
                End If
            End Set
        End Property

        Public Property DocumentNum As String
            Get
                Return _DocumentNum
            End Get
            Set(ByVal value As String)
                If Me._DocumentNum <> value Then
                    Me._DocumentNum = value
                End If
            End Set
        End Property

        Public Property Amount As String
            Get
                Return Me._Amount
            End Get
            Set(ByVal value As String)
                If Me._Amount <> value Then
                    Me._Amount = value
                End If
            End Set
        End Property

        Public Property RecBchDate As String
            Get
                Return Me._RecBchDate
            End Get
            Set(ByVal value As String)
                If Me._RecBchDate <> value Then
                    Me._RecBchDate = value
                End If
            End Set
        End Property

        Public Property UnappAmt As String
            Get
                Return Me._UnappAmt
            End Get
            Set(ByVal value As String)
                If Me._UnappAmt <> value Then
                    Me._UnappAmt = value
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

    Public Class BillDetails
        Private _FidSsn As String
        Private _BilAmt As String
        Private _OpenAmt As String
        Private _PtyName As String
        Private _FeeCode As String
        Private _BilHdrId As String
        Private _BilDtlId As String
        Private _AppAmt As String
        Private _MaxAppAmt As String
        Private _RowCount As Int32
        Private _ErrMsg As String

        Public Property FidSsn As String
            Get
                Return Me._FidSsn
            End Get
            Set(ByVal value As String)
                If Me._FidSsn <> value Then
                    Me._FidSsn = value
                End If
            End Set
        End Property

        Public Property BilAmt As String
            Get
                Return _BilAmt
            End Get
            Set(ByVal value As String)
                If Me._BilAmt <> value Then
                    Me._BilAmt = value
                End If
            End Set
        End Property

        Public Property OpenAmt As String
            Get
                Return _OpenAmt
            End Get
            Set(ByVal value As String)
                If Me._OpenAmt <> value Then
                    Me._OpenAmt = value
                End If
            End Set
        End Property

        Public Property PtyName As String
            Get
                Return Me._PtyName
            End Get
            Set(ByVal value As String)
                If Me._PtyName <> value Then
                    Me._PtyName = value
                End If
            End Set
        End Property

        Public Property FeeCode As String
            Get
                Return Me._FeeCode
            End Get
            Set(ByVal value As String)
                If Me._FeeCode <> value Then
                    Me._FeeCode = value
                End If
            End Set
        End Property

        Public Property BilHdrId As String
            Get
                Return Me._BilHdrId
            End Get
            Set(ByVal value As String)
                If Me._BilHdrId <> value Then
                    Me._BilHdrId = value
                End If
            End Set
        End Property

        Public Property BilDtlId As String
            Get
                Return Me._BilDtlId
            End Get
            Set(ByVal value As String)
                If Me._BilDtlId <> value Then
                    Me._BilDtlId = value
                End If
            End Set
        End Property

        Public Property AppAmt As String
            Get
                Return Me._AppAmt
            End Get
            Set(ByVal value As String)
                If Me._AppAmt <> value Then
                    Me._AppAmt = value
                End If
            End Set
        End Property

        Public Property MaxAppAmt As String
            Get
                Return Me._MaxAppAmt
            End Get
            Set(ByVal value As String)
                If Me._MaxAppAmt <> value Then
                    Me._MaxAppAmt = value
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

    Public Class QryReceipts
        Private _RecHdrId As String
        Private _GrpNum As String
        Private _DocumentNum As String
        Private _Location As String
        Private _Amount As String
        Private _RecBchDate As String
        Private _ErrMsg As String

        Public Property RecHdrId As String
            Get
                Return Me._RecHdrId
            End Get
            Set(ByVal value As String)
                If Me._RecHdrId <> value Then
                    Me._RecHdrId = value
                End If
            End Set
        End Property

        Public Property GrpNum As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property

        Public Property DocumentNum As String
            Get
                Return _DocumentNum
            End Get
            Set(ByVal value As String)
                If Me._DocumentNum <> value Then
                    Me._DocumentNum = value
                End If
            End Set
        End Property

        Public Property Amount As String
            Get
                Return Me._Amount
            End Get
            Set(ByVal value As String)
                If Me._Amount <> value Then
                    Me._Amount = value
                End If
            End Set
        End Property

        Public Property RecBchDate As String
            Get
                Return Me._RecBchDate
            End Get
            Set(ByVal value As String)
                If Me._RecBchDate <> value Then
                    Me._RecBchDate = value
                End If
            End Set
        End Property

        Public Property Location As String
            Get
                Return Me._Location
            End Get
            Set(ByVal value As String)
                If Me._Location <> value Then
                    Me._Location = value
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

    Protected Sub rdfReceiptBatches_DataBound(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfReceiptBatches.DataBound
        If rdfReceiptBatches.InsertItem IsNot Nothing Then
            TryCast(rdfReceiptBatches.InsertItem.FindControl("rdpBatchDate"), RadDatePicker).SelectedDate = Date.Today
            TryCast(rdfReceiptBatches.InsertItem.FindControl("rdiGLDate"), RadDateInput).SelectedDate = Date.Today
        End If
    End Sub

    Protected Sub rdfReceiptBatches_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfReceiptBatches.ItemCommand
        If e.CommandName = "InitInsert" Then
            hfReceiptBatchID.Value = ""
        End If
    End Sub

    Protected Sub edsReceiptBatches_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReceiptBatches.Deleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfReceiptBatchID.Value = ""
        End If
    End Sub

    Protected Sub edsReceiptBatches_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReceiptBatches.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfReceiptBatchID.Value = TryCast(e.Entity, AccReceiptsModel.RECEIPT_BATCHES).REC_BCH_ID
        End If
    End Sub

    Protected Sub edsReceiptBatches_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsReceiptBatches.Inserting
        TryCast(e.Entity, AccReceiptsModel.RECEIPT_BATCHES).STATUS = "NEW"
    End Sub

    Protected Sub edsReceipts_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReceipts.Deleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsReceipts_Deleting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsReceipts.Deleting
        Dim retVal As Boolean
        If e.Exception Is Nothing Then
            retVal = validate_rct_changes(TryCast(e.Entity, AccReceiptsModel.RECEIPT_HDRS).REC_HDR_ID)
            If retVal = False Then
                e.Cancel = True
            End If
        End If
    End Sub

    Protected Sub edsReceipts_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReceipts.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsReceipts_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsReceipts.Inserting
        Dim retVal As Boolean
        TryCast(e.Entity, AccReceiptsModel.RECEIPT_HDRS).REC_BCH_ID = hfReceiptBatchID.Value
        retVal = validate_rct_bch_change()
        If retVal = False Then
            e.Cancel = True
        End If
    End Sub

    Protected Sub edsReceipts_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsReceipts.Selecting
        If hfReceiptBatchID.Value = "" Then
            e.DataSource.Where = "it.rec_bch_id=0"
        Else
            If e.DataSource.Where = "" Then
                e.DataSource.Where = "it.rec_bch_id=" & hfReceiptBatchID.Value
            Else
                e.DataSource.Where += "AND it.rec_bch_id=" & hfReceiptBatchID.Value
            End If
            '' Filter Case sensitive changes
            If rgReceipts.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgReceipts, e.DataSource.Where).ToUpper
            End If
        End If
    End Sub

    Protected Sub edsReceiptBatches_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsReceiptBatches.Selecting
        If hfReceiptBatchID.Value = "" Then
            e.DataSource.Where = "it.rec_bch_id=0"
        Else
            e.DataSource.Where = "it.rec_bch_id=" & hfReceiptBatchID.Value
        End If
        rgReceipts.Rebind()
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgBatches.MasterTableView.GetSelectedItems.Length > 0 Then
            rdfReceiptBatches.IsItemInserted = False
            rdfReceiptBatches.Rebind()
            rgReceipts.Rebind()
        End If
        ''for rgReceipts
        If rgReceipts.MasterTableView.GetColumn("GRP_ID").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("GRP_ID").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgReceipts.MasterTableView.GetColumn("GRP_NUM").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgReceipts.MasterTableView.GetColumn("DOCUMENT_NUM").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("DOCUMENT_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgReceipts.MasterTableView.GetColumn("PAYMENT_TYPE").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("PAYMENT_TYPE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgReceipts.MasterTableView.GetColumn("AMOUNT").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgReceipts.MasterTableView.GetColumn("REP_LOC_CODE").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("REP_LOC_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgReceipts.MasterTableView.GetColumn("MEMO").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("MEMO").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        '' For rgOpenBills
        If rgOpenBills.MasterTableView.GetColumn("BILL_NUM").CurrentFilterValue = "" Then
            rgOpenBills.MasterTableView.GetColumn("BILL_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgOpenBills.MasterTableView.GetColumn("BILL_DATE").CurrentFilterValue = "" Then
            rgOpenBills.MasterTableView.GetColumn("BILL_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgOpenBills.MasterTableView.GetColumn("Amount").CurrentFilterValue = "" Then
            rgOpenBills.MasterTableView.GetColumn("Amount").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgOpenBills.MasterTableView.GetColumn("open_amount").CurrentFilterValue = "" Then
            rgOpenBills.MasterTableView.GetColumn("open_amount").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgOpenBills.MasterTableView.GetColumn("GL_DATE").CurrentFilterValue = "" Then
            rgOpenBills.MasterTableView.GetColumn("GL_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgOpenBills.MasterTableView.GetColumn("BIL_TYP_CODE").CurrentFilterValue = "" Then
            rgOpenBills.MasterTableView.GetColumn("BIL_TYP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgOpenBills.MasterTableView.GetColumn("CR_BILL_NUM").CurrentFilterValue = "" Then
            rgOpenBills.MasterTableView.GetColumn("CR_BILL_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgOpenBills.MasterTableView.GetColumn("BILL_PERIOD_START_DATE").CurrentFilterValue = "" Then
            rgOpenBills.MasterTableView.GetColumn("BILL_PERIOD_START_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgOpenBills.MasterTableView.GetColumn("BILL_PERIOD_END_DATE").CurrentFilterValue = "" Then
            rgOpenBills.MasterTableView.GetColumn("BILL_PERIOD_END_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        ''for rgAppliedBills
        If rgAppliedBills.MasterTableView.GetColumn("BILL_NUM").CurrentFilterValue = "" Then
            rgAppliedBills.MasterTableView.GetColumn("BILL_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgAppliedBills.MasterTableView.GetColumn("BIL_TYP_CODE").CurrentFilterValue = "" Then
            rgAppliedBills.MasterTableView.GetColumn("BIL_TYP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgAppliedBills.MasterTableView.GetColumn("BILL_DATE").CurrentFilterValue = "" Then
            rgAppliedBills.MasterTableView.GetColumn("BILL_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAppliedBills.MasterTableView.GetColumn("BILL_AMOUNT").CurrentFilterValue = "" Then
            rgAppliedBills.MasterTableView.GetColumn("BILL_AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAppliedBills.MasterTableView.GetColumn("APPLIED_AMOUNT").CurrentFilterValue = "" Then
            rgAppliedBills.MasterTableView.GetColumn("APPLIED_AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAppliedBills.MasterTableView.GetColumn("BIL_PERIOD_START_DATE").CurrentFilterValue = "" Then
            rgAppliedBills.MasterTableView.GetColumn("BIL_PERIOD_START_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAppliedBills.MasterTableView.GetColumn("BIL_PERIOD_END_DATE").CurrentFilterValue = "" Then
            rgAppliedBills.MasterTableView.GetColumn("BIL_PERIOD_END_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAppliedBills.MasterTableView.GetColumn("GL_DATE").CurrentFilterValue = "" Then
            rgAppliedBills.MasterTableView.GetColumn("GL_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        '' for rgAppliedReceipts
        If rgAppliedReceipts.MasterTableView.GetColumn("DOCUMENT_NUM").CurrentFilterValue = "" Then
            rgAppliedReceipts.MasterTableView.GetColumn("DOCUMENT_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgAppliedReceipts.MasterTableView.GetColumn("REC_BCH_DATE").CurrentFilterValue = "" Then
            rgAppliedReceipts.MasterTableView.GetColumn("REC_BCH_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAppliedReceipts.MasterTableView.GetColumn("AMOUNT").CurrentFilterValue = "" Then
            rgAppliedReceipts.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAppliedReceipts.MasterTableView.GetColumn("APPLIED_AMOUNT").CurrentFilterValue = "" Then
            rgAppliedReceipts.MasterTableView.GetColumn("APPLIED_AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAppliedReceipts.MasterTableView.GetColumn("GL_DATE").CurrentFilterValue = "" Then
            rgAppliedReceipts.MasterTableView.GetColumn("GL_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAppliedReceipts.MasterTableView.GetColumn("PAYMENT_TYPE").CurrentFilterValue = "" Then
            rgAppliedReceipts.MasterTableView.GetColumn("PAYMENT_TYPE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        '' for rgExpBillApp
        If rgExpBillApp.MasterTableView.GetColumn("BILL_NUM").CurrentFilterValue = "" Then
            rgExpBillApp.MasterTableView.GetColumn("BILL_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgExpBillApp.MasterTableView.GetColumn("BIL_TYP_CODE").CurrentFilterValue = "" Then
            rgExpBillApp.MasterTableView.GetColumn("BIL_TYP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgExpBillApp.MasterTableView.GetColumn("BILL_DATE").CurrentFilterValue = "" Then
            rgExpBillApp.MasterTableView.GetColumn("BILL_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgExpBillApp.MasterTableView.GetColumn("BILL_AMOUNT").CurrentFilterValue = "" Then
            rgExpBillApp.MasterTableView.GetColumn("BILL_AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgExpBillApp.MasterTableView.GetColumn("APPLIED_AMT").CurrentFilterValue = "" Then
            rgExpBillApp.MasterTableView.GetColumn("APPLIED_AMT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgExpBillApp.MasterTableView.GetColumn("BIL_PERIOD_START_DATE").CurrentFilterValue = "" Then
            rgExpBillApp.MasterTableView.GetColumn("BIL_PERIOD_START_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgExpBillApp.MasterTableView.GetColumn("BIL_PERIOD_END_DATE").CurrentFilterValue = "" Then
            rgExpBillApp.MasterTableView.GetColumn("BIL_PERIOD_END_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgExpBillApp.MasterTableView.GetColumn("GL_DATE").CurrentFilterValue = "" Then
            rgExpBillApp.MasterTableView.GetColumn("GL_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        '' for rgBillsToUnapp
        If rgBillsToUnapp.MasterTableView.GetColumn("BILL_NUM").CurrentFilterValue = "" Then
            rgBillsToUnapp.MasterTableView.GetColumn("BILL_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgBillsToUnapp.MasterTableView.GetColumn("BIL_TYP_CODE").CurrentFilterValue = "" Then
            rgBillsToUnapp.MasterTableView.GetColumn("BIL_TYP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgBillsToUnapp.MasterTableView.GetColumn("BILL_DATE").CurrentFilterValue = "" Then
            rgBillsToUnapp.MasterTableView.GetColumn("BILL_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgBillsToUnapp.MasterTableView.GetColumn("BILL_AMOUNT").CurrentFilterValue = "" Then
            rgBillsToUnapp.MasterTableView.GetColumn("BILL_AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgBillsToUnapp.MasterTableView.GetColumn("APPLIED_AMT").CurrentFilterValue = "" Then
            rgBillsToUnapp.MasterTableView.GetColumn("APPLIED_AMT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgBillsToUnapp.MasterTableView.GetColumn("BIL_PERIOD_START_DATE").CurrentFilterValue = "" Then
            rgBillsToUnapp.MasterTableView.GetColumn("BIL_PERIOD_START_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgBillsToUnapp.MasterTableView.GetColumn("BIL_PERIOD_END_DATE").CurrentFilterValue = "" Then
            rgBillsToUnapp.MasterTableView.GetColumn("BIL_PERIOD_END_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgBillsToUnapp.MasterTableView.GetColumn("GL_DATE").CurrentFilterValue = "" Then
            rgBillsToUnapp.MasterTableView.GetColumn("GL_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        rlbBillDet.Items.Clear()
        rlbBills.Items.Clear()
    End Sub

    Protected Sub rdfReceiptBatches_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfReceiptBatches.PreRender
        If rdfReceiptBatches.Items.Count > 0 Then
            rdfReceiptBatches.Items(0).FireCommandEvent("Edit", "")
            rdfReceiptBatches.Rebind()
            If Request("Context") = "View" Then
                rdfReceiptBatches.Items(0).FindControl("rbUpdate").Visible = False
                rdfReceiptBatches.Items(0).FindControl("rbCancel").Visible = False
                rdfReceiptBatches.Items(0).FindControl("rbDelete").Visible = False
                rdfReceiptBatches.Items(0).FindControl("ibAddReceipt").Visible = False
                TryCast(rdfReceiptBatches.Items(0).FindControl("rdpBatchDate"), RadDatePicker).Enabled = False
                TryCast(rdfReceiptBatches.Items(0).FindControl("rtbDesc"), RadTextBox).Enabled = False
                TryCast(rdfReceiptBatches.Items(0).FindControl("rcbBankAcc"), RadComboBox).Enabled = False
            End If
        Else
            rdfReceiptBatches.IsItemInserted = True
            rdfReceiptBatches.Rebind()
            If Request("Context") = "View" Then
                rdfReceiptBatches.InsertItem.FindControl("rbInsert").Visible = False
                rdfReceiptBatches.InsertItem.FindControl("rbCancel").Visible = False
                TryCast(rdfReceiptBatches.InsertItem.FindControl("rdpBatchDate"), RadDatePicker).Enabled = False
                TryCast(rdfReceiptBatches.InsertItem.FindControl("rtbDesc"), RadTextBox).Enabled = False
                TryCast(rdfReceiptBatches.InsertItem.FindControl("rcbBankAcc"), RadComboBox).Enabled = False
            Else
                rdfReceiptBatches.InsertItem.FindControl("rdpBatchDate").Focus()
            End If
        End If
    End Sub

    Protected Sub rgReceipts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReceipts.ItemCommand
        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues
            newValues.Remove("REPORTING_LOCATIONS.GROUPS.NAME")
            newValues.Remove("REPORTING_LOCATIONS.REP_LOC_CODE")
            newValues.Remove("REPORTING_LOCATIONS.GROUPS.GRP_NUM")
            newValues.Remove("REPORTING_LOCATIONS.INTERFACE_PTY_NUM")
            If newValues("ADVANCE_PAYMENT") = True Then
                newValues("ADVANCE_PAYMENT") = "Y"
            Else
                newValues("ADVANCE_PAYMENT") = "N"
            End If
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgReceipts)
        ElseIf e.CommandName = "ShowFilter" Then
            rgReceipts.AllowFilteringByColumn = True
        ElseIf e.CommandName = "RemoveFilter" Then
            ClearFilterExpression(rgReceipts)
            rgReceipts.AllowFilteringByColumn = False
        End If
    End Sub

    Protected Sub edsReceipts_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReceipts.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsReceiptBatches_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReceiptBatches.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsReceiptBatches_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsReceiptBatches.Updating
        Dim retVal As Boolean
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            retVal = validate_rct_bch_change()
            If retVal = False Then
                e.Cancel = True
            End If
        End If
    End Sub

    Protected Sub edsReceipts_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsReceipts.Updating
        Dim retVal As Boolean
        If e.Exception Is Nothing Then
            retVal = validate_rct_changes(TryCast(e.Entity, AccReceiptsModel.RECEIPT_HDRS).REC_HDR_ID)
            If retVal = False Then
                e.Cancel = True
            End If
        End If
    End Sub

    Protected Function validate_rct_changes(ByVal rec_hdr_id As Int32) As Boolean
        Dim result As String
        Dim query As String
        Try
            query = " SELECT " & _
                        " TO_CHAR(rb.rec_bch_date,'RRRRMM') || '|' || rh.reversal_rec_hdr_id || '|' || rh.exp_bch_id " & _
                    " FROM " & _
                        " receipt_batches rb " & _
                        " JOIN receipt_hdrs rh ON (rh.rec_bch_id=rb.rec_bch_id AND rh.rec_hdr_id=" & rec_hdr_id & ")"
            con.Open()
            cmd = New OracleCommand(query, con)
            result = cmd.ExecuteScalar
            If result.Split("|")(0) <> Format(Date.Today, "yyyy''MM") Then
                RadAjaxManager.GetCurrent(Me).Alert("The receipt month has passed. Can not alter batch")
                Return False
            End If
            If result.Split("|")(1) <> "" Then
                RadAjaxManager.GetCurrent(Me).Alert("This is a reversal receipt. Can not alter the record")
                Return False
            End If
            If result.Split("|")(2) <> "" Then
                RadAjaxManager.GetCurrent(Me).Alert("The receipt is exported to Accounting System. Can not alter the record")
                Return False
            End If
            query = " SELECT " & _
                        " count(*) " & _
                    " FROM " & _
                        " bill_applications ba " & _
                    " WHERE " & _
                        " ba.rec_hdr_id=" & rec_hdr_id
            cmd = New OracleCommand(query, con)
            result = cmd.ExecuteScalar
            If result > 0 Then
                RadAjaxManager.GetCurrent(Me).Alert("The receipt is applied to bills.  Can not alter the record'")
                Return False
            End If
            Return True
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            Return False
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Function

    Protected Function validate_rct_bch_change() As Boolean
        Dim query As String
        Dim count As Int32
        Dim month As Int32
        Try
            query = " SELECT " & _
                        " TO_CHAR(rb.rec_bch_date,'RRRRMM') " & _
                    " FROM " & _
                        " receipt_batches rb " & _
                    " WHERE " & _
                        " rb.rec_bch_id=" & hfReceiptBatchID.Value
            con.Open()
            cmd = New OracleCommand(query, con)
            month = cmd.ExecuteScalar
            If month <> Format(Date.Today, "yyyy''MM") Then
                RadAjaxManager.GetCurrent(Me).Alert("The receipt month has passed. Can not alter batch")
                Return False
            End If

            query = " SELECT " & _
                        " count(*) " & _
                    " FROM " & _
                        " receipt_hdrs rh " & _
                    " WHERE " & _
                        " rh.rec_bch_id= " & hfReceiptBatchID.Value & _
                        " AND rh.exp_bch_id IS NOT NULL "

            cmd = New OracleCommand(query, con)
            count = cmd.ExecuteScalar
            If count > 0 Then
                RadAjaxManager.GetCurrent(Me).Alert("The receipt batch has receipts that are exported to Accounting System. Can not alter batch")
                Return False
            End If
            Return True
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            Return False
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Function

    Protected Sub rgReceipts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgReceipts.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("Delete").Controls(0), ImageButton).OnClientClick = String.Format("return DeleteReceipt(this,'{0}','{1}','{2}');", TryCast(dataItem.FindControl("lblGroup"), Label).Text, e.Item.ItemIndex, TryCast(dataItem.FindControl("lblDocNum"), Label).Text)
            End If
        End If
    End Sub
    
    Protected Sub rgOpenBills_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgOpenBills.ItemCommand
        If e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgOpenBills)
        ElseIf e.CommandName = "ShowFilter" Then
            rgOpenBills.AllowFilteringByColumn = True
            rgOpenBills.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgOpenBills.AllowFilteringByColumn = False
            ClearFilterExpression(rgOpenBills)
            rgOpenBills.Rebind()
        End If
        If e.CommandName = "Refresh" Then
            rgOpenBills.Rebind()
        End If
    End Sub

    Protected Sub rgOpenBills_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgOpenBills.ItemCreated
        If TypeOf (e.Item) Is GridDataItem Then
            Dim chkBox As CheckBox = TryCast(e.Item.FindControl("columnSelectCheckBox"), CheckBox)
            chkBox.Attributes.Add("onclick", "CheckBoxOnClick(this);")
        End If
    End Sub

    Protected Sub rgOpenBills_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgOpenBills.ItemDataBound
        If TypeOf (e.Item) Is GridDataItem Then
            Dim hfAppAmt As String
            TryCast(e.Item.FindControl("hfItemIndex"), HiddenField).Value = e.Item.ItemIndex
            If TryCast(e.Item.FindControl("rntbAppAmt"), RadNumericTextBox).Value <> 0 Then
                e.Item.Selected = True
            End If
            hfAppAmt = TryCast(e.Item.FindControl("hfAppAmt"), HiddenField).Value
            If hfAppAmt = "" Then
                hfAppAmt = 0
            End If
            totAppAmt = totAppAmt + Convert.ToDouble(hfAppAmt)
            hfPreAppAmt.Value = totAppAmt
            If Request("Context") = "View" Then
                TryCast(e.Item.FindControl("rntbAppAmt"), RadNumericTextBox).Enabled = False
            End If
        End If
    End Sub

    Protected Sub rgAppliedBills_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAppliedBills.ItemCommand
        If e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAppliedBills)
        ElseIf e.CommandName = "ShowFilter" Then
            rgAppliedBills.AllowFilteringByColumn = True
            rgAppliedBills.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAppliedBills.AllowFilteringByColumn = False
            ClearFilterExpression(rgAppliedBills)
            rgAppliedBills.Rebind()
        End If
    End Sub

    Protected Sub rgAppliedBills_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAppliedBills.ItemDataBound
        If TypeOf (e.Item) Is GridDataItem Then
            If e.Item.ItemIndex = 0 Then
                e.Item.Selected = True
            End If
        End If
    End Sub

    Protected Sub rgAppliedBills_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAppliedBills.PreRender
        If rgAppliedBills.AllowFilteringByColumn Then
            TryCast(rgAppliedBills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAppBillsFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAppliedBills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAppBillsFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAppliedBills.AllowFilteringByColumn Then
            TryCast(rgAppliedBills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAppBillsFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAppliedBills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAppBillsFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAppliedBills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbClearFilterAppBills"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgAppliedReceipts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAppliedReceipts.ItemCommand
        If e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAppliedReceipts)
        ElseIf e.CommandName = "ShowFilter" Then
            rgAppliedReceipts.AllowFilteringByColumn = True
            rgAppliedReceipts.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAppliedReceipts.AllowFilteringByColumn = False
            ClearFilterExpression(rgAppliedReceipts)
            rgAppliedReceipts.Rebind()
        End If
    End Sub

    Protected Sub rgAppliedReceipts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAppliedReceipts.ItemDataBound
        If TypeOf (e.Item) Is GridDataItem Then
            If e.Item.ItemIndex = 0 Then
                e.Item.Selected = True
            End If
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function ApplyAllOpenBills(ByVal rec_hdr_id As String, ByVal rep_loc_id As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.Open()
            cmd = New OracleCommand("backstage_pkg.apply_recpt_to_bills", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_REC_HDR_ID", OracleType.Number).Value = rec_hdr_id
            cmd.Parameters.Add("P_BIL_HDR_XML", OracleType.Clob).Value = DBNull.Value
            cmd.Parameters.Add("P_BIL_DET_XML", OracleType.Clob).Value = DBNull.Value
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number).Value = rep_loc_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            If ErrMsg.Value <> "SUCCESS" Then
                Return ErrMsg.Value.ToString.Replace("""", "'")
            End If

            Return "SUCCESS"
        Catch ex As Exception
            Return ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Function

    Protected Sub rbSaveBillApp_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSaveBillApp.Click
        Dim xmlBillDet As String = ""
        Dim xmlBills As String = ""
        Dim ErrMsg As OracleParameter
        Dim BillHdrIdList As New ArrayList

        If sender.id.ToString = "rbSaveBillApp" Then
            xmlBillDet = "<BIL_DETS>"
            For Each Item In rlbBillDet.Items
                xmlBillDet = xmlBillDet + "<BIL_DET><BIL_DTL_ID>" + Item.value + "</BIL_DTL_ID>"
                xmlBillDet = xmlBillDet + "<OPEN_AMT>" + Item.text.split("|")(1) + "</OPEN_AMT>"
                xmlBillDet = xmlBillDet + "<APP_AMT>" + Item.text.split("|")(2) + "</APP_AMT></BIL_DET>"
                If BillHdrIdList.IndexOf(Item.text.split("|")(0)) < 0 Then
                    BillHdrIdList.Add(Item.text.split("|")(0))
                End If
            Next
            xmlBillDet = xmlBillDet + "</BIL_DETS>"

            xmlBills = "<BIL_HDRS>"
            For Each Item In rlbBills.Items
                If BillHdrIdList.IndexOf(Item.value) < 0 Then
                    xmlBills = xmlBills + "<BIL_HDR>><BIL_HDR_ID>" + Item.value + "</BIL_HDR_ID>"
                    xmlBills = xmlBills + "<OPEN_AMT>" + Item.text.ToString.Split("|")(0) + "</OPEN_AMT>"
                    xmlBills = xmlBills + "<APP_AMT>" + Item.text.ToString.Split("|")(1) + "</APP_AMT></BIL_HDR>"
                End If
            Next
            xmlBills = xmlBills + "</BIL_HDRS>"
        End If

        Try
            con.Open()
            cmd = New OracleCommand("backstage_pkg.apply_recpt_to_bills", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_REC_HDR_ID", OracleType.Number).Value = hfRecHdrID.Value
            cmd.Parameters.Add("P_BIL_HDR_XML", OracleType.Clob).Value = IIf(xmlBills = "", DBNull.Value, xmlBills)
            cmd.Parameters.Add("P_BIL_DET_XML", OracleType.Clob).Value = IIf(xmlBillDet = "", DBNull.Value, xmlBillDet)
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number).Value = IIf(sender.id.ToString = "rbSaveBillApp", DBNull.Value, hfRepLocID.Value)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            If ErrMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If

            rgOpenReceipts.Rebind()
            rgOpenBills.Rebind()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rbReverseRec_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbReverseRec.Click
        Dim query As String = ""
        Dim ErrMsg As OracleParameter

        Try
            query = " DECLARE " & _
                        " l_count           number ; " & _
                        " l_bnk_acc_id      number ; " & _
                        " l_rec_bch_id      number ; " & _
                        " l_rec_hdr_id      number ; " & _
                        " l_document_num    varchar(20) ; " & _
                    " BEGIN " & _
                        " /* See if this receipt already has a reversal receipt */ " & _
                        " SELECT " & _
                            " COUNT(*) " & _
                        " INTO " & _
                            " l_count " & _
                        " FROM " & _
                            " receipt_hdrs rh " & _
                        " WHERE " & _
                            " rh.reversal_rec_hdr_id=:P_REC_HDR_ID ; " & _
                        " IF l_count > 0 THEN " & _
                            " :P_MESSAGE:='rct_pkg.reverse_receipt: Can not Reverse Receipt. Already Reversed' ; " & _
                            " RETURN ; " & _
                        " END IF ; " & _
                        " /* Get the earlier batch bank account and document num */ " & _
                        " SELECT " & _
                            " rec_bch.bnk_acc_id " & _
                            " ,rec_hdr.document_num " & _
                        " INTO " & _
                            " l_bnk_acc_id,l_document_num " & _
                        " FROM " & _
                            " receipt_batches rec_bch " & _
                            " JOIN receipt_hdrs rec_hdr ON(rec_hdr.rec_bch_id=rec_bch.rec_bch_id) " & _
                        " WHERE " & _
                            " rec_hdr.rec_hdr_id=:P_REC_HDR_ID ; " & _
                        " /* Create a receipt batch for this receipt */ " & _
                        " SELECT " & _
                            " cla_rec_bch_seq.nextval " & _
                        " INTO " & _
                            " l_rec_bch_id " & _
                        " FROM " & _
                            " dual ; " & _
                        " /* Create a batch */ " & _
                        " INSERT INTO " & _
                            " receipt_batches(rec_bch_id,rec_bch_date,description,status,bnk_acc_id,gl_date) " & _
                        " VALUES(l_rec_bch_id,TRUNC(SYSDATE),'REVERSAL FOR DOCUMENT'||l_document_num,'NEW',l_bnk_acc_id,TRUNC(SYSDATE)) ; " & _
                        " /* Create a new reversal receipt for this receipt */ " & _
                        " SELECT " & _
                            " cla_rec_hdr_seq.nextval " & _
                        " INTO " & _
                            " l_rec_hdr_id " & _
                        " FROM " & _
                            " dual ; " & _
                        " INSERT INTO " & _
                            " receipt_hdrs(rec_hdr_id,amount,document_num,payment_type,memo,rec_bch_id,rep_loc_id,exp_bch_id,pty_id,reversal_rec_hdr_id) " & _
                        " SELECT " & _
                            " l_rec_hdr_id,rh.amount*-1,rh.document_num||'-REV',rh.payment_type,rh.memo,l_rec_bch_id,rh.rep_loc_id,NULL,rh.pty_id,:P_REC_HDR_ID " & _
                        " FROM " & _
                            " receipt_hdrs rh " & _
                        " WHERE " & _
                            " rh.rec_hdr_id=:P_REC_HDR_ID ; " & _
                        " /* Reverse the exported bills for this receipt */ " & _
                        " FOR rec IN (SELECT erbav.bil_hdr_id FROM exported_rct_bil_app_view erbav WHERE erbav.rec_hdr_id=:P_REC_HDR_ID) " & _
                            " LOOP " & _
                            " /* Create reversal entries for the receipt and bill */ " & _
                            " INSERT INTO bill_applications " & _
                                " (bil_app_id,amount,bil_dtl_id,rec_hdr_id,reversal_flag,gl_date,exp_bch_id) " & _
                                " SELECT " & _
                                    " cla_bil_app_seq.nextval " & _
                                    " ,ba.amount*-1 " & _
                                    " ,ba.bil_dtl_id " & _
                                    " ,l_rec_hdr_id " & _
                                    " ,'Y' " & _
                                    " ,TRUNC(SYSDATE) " & _
                                    " ,null " & _
                                " FROM " & _
                                    " bill_applications ba " & _
                                    " JOIN bill_details bd ON(bd.bil_dtl_id=ba.bil_dtl_id) " & _
                                " WHERE " & _
                                    " bd.bil_hdr_id=rec.bil_hdr_id " & _
                                    " AND ba.rec_hdr_id=:P_REC_HDR_ID " & _
                                    " AND ba.exp_bch_id IS NOT NULL ; " & _
                        " END LOOP ; " & _
                        " /* Save */ " & _
                        " COMMIT ; " & _
                        " :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                                " :P_MESSAGE := SQLERRM ; " & _
                                " ROLLBACK ; " & _
                    " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_REC_HDR_ID", OracleType.Number).Value = hfRevRecHdrID.Value
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            If ErrMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert("The Receipt is reversed successfully")
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    Protected Sub UnapplyBill(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim query As String = ""
        Dim ErrMsg As OracleParameter

        Try
            query = " DECLARE " & _
                        " l_count   number ; " & _
                    " BEGIN " & _
                        " /* See if this receipt already has a reversal receipt */ " & _
                        " SELECT " & _
                            " COUNT(*) " & _
                        " INTO " & _
                            " l_count " & _
                        " FROM " & _
                            " receipt_hdrs rh " & _
                        " WHERE " & _
                            " rh.reversal_rec_hdr_id=:P_REC_HDR_ID ; " & _
                        " IF l_count>0 THEN " & _
                            " :P_MESSAGE := 'rct_pkg.reverse_receipt: Can not Unapply Bill. This is a reversed receipt' ; " & _
                            " RETURN ; " & _
                        " END IF ; " & _
                        " IF rct_pkg.bil_rec_exported_amt(:P_BIL_HDR_ID,:P_REC_HDR_ID) = rct_pkg.bil_rec_reversal_amt(:P_BIL_HDR_ID,:P_REC_HDR_ID)*-1 THEN " & _
                            " :P_MESSAGE := 'rct_pkg.unapply_bill: Can not Unapply Bill. Already unapplied'; " & _
                            " RETURN ; " & _
                        " ELSE " & _
                            " /* Create reversal entries for the receipt and bill */ " & _
                            " INSERT INTO bill_applications " & _
                                " (bil_app_id,amount,bil_dtl_id,rec_hdr_id,reversal_flag,gl_date,exp_bch_id) " & _
                                " SELECT " & _
                                    " cla_bil_app_seq.nextval " & _
                                    " ,ba.amount*-1 " & _
                                    " ,ba.bil_dtl_id " & _
                                    " ,ba.rec_hdr_id " & _
                                    " ,'Y' " & _
                                    " ,TRUNC(SYSDATE) " & _
                                    " ,null " & _
                                " FROM " & _
                                    " bill_applications ba " & _
                                    " JOIN bill_details bd ON(bd.bil_dtl_id=ba.bil_dtl_id) " & _
                                " WHERE " & _
                                    " bd.bil_hdr_id=:P_BIL_HDR_ID " & _
                                    " AND ba.rec_hdr_id=:P_REC_HDR_ID " & _
                                    " AND ba.exp_bch_id IS NOT NULL ; " & _
                        " /* Save */ " & _
                            " COMMIT ; " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                        " END IF ; " & _
                    " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                                " :P_MESSAGE := SQLERRM ; " & _
                                " ROLLBACK ; " & _
                    " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_REC_HDR_ID", OracleType.Number).Value = hfUnappRecHdrID.Value
            cmd.Parameters.Add("P_BIL_HDR_ID", OracleType.Number).Value = rgBillsToUnapp.SelectedValue
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            If ErrMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert("The Bill is unapplied successfully")
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    Protected Sub rgOpenReceipts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgOpenReceipts.ItemDataBound
        If TypeOf (e.Item) Is GridDataItem Then
            hfRecOpenAmt.Value = TryCast(e.Item, GridDataItem).GetDataKeyValue("OPEN_AMOUNT")
            hfRecAppAmt.Value = TryCast(e.Item, GridDataItem).GetDataKeyValue("APPLIED_AMOUNT")
        End If
    End Sub

    Protected Sub rtsReceipts_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsReceipts.TabClick
        If rtsReceipts.SelectedTab.Value = "RB" Then
            rdfReceiptBatches.DataSourceID = "edsReceiptBatches"
            rgReceipts.DataSourceID = "edsReceipts"
        ElseIf rtsReceipts.SelectedTab.Value = "APP" Then
            rgOpenReceipts.DataSourceID = "sdsOpenReceipts"
            If hfBillStatID.Value = 0 And hfBillTypID.Value = 0 Then
                Dim query As String = ""
                Try
                    con.Open()
                    query = " SELECT " & _
                                " bst.bil_sta_id " & _
                            " FROM " & _
                                " bill_status_types bst " & _
                            " WHERE " & _
                                " bst.bill_status_code = 'APPROVED' "
                    cmd = New OracleCommand(query, con)
                    hfBillStatID.Value = cmd.ExecuteScalar
                    query = " SELECT " & _
                                " bt.bil_typ_id " & _
                            " FROM " & _
                                " bill_types bt " & _
                            " WHERE " & _
                                " bt.bil_typ_code = 'CREDIT' "
                    cmd = New OracleCommand(query, con)
                    hfBillTypID.Value = cmd.ExecuteScalar
                Catch ex As Exception
                    RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
            End If
        ElseIf rtsReceipts.SelectedTab.Value = "QueRec" Then
            rgQryReceipts.DataSourceID = "sdsQryReceipts"
            rgAppliedBills.DataSourceID = "sdsAppliedBills"
            rgQryRecBillDet.DataSourceID = "sdsQryBillDet"
        ElseIf rtsReceipts.SelectedTab.Value = "QueBill" Then
            rgAppliedReceipts.DataSourceID = "sdsAppliedRec"
            rgQryBilRecDet.DataSourceID = "sdsQryBilRecDet"
        ElseIf rtsReceipts.SelectedTab.Value = "RevRec" Then
            rgReverseRec.DataSourceID = "sdsReverseRec"
            rgExpBillApp.DataSourceID = "sdsExpBillApp"
        ElseIf rtsReceipts.SelectedTab.Value = "UnapRec" Then
            rgUnappRec.DataSourceID = "sdsUnappRec"
            rgBillsToUnapp.DataSourceID = "sdsBillsToUnapp"
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
            If TypeOf ProviderCol Is GridBoundColumn Then
                Dim ProviderClmn As GridBoundColumn = TryCast(ProviderCol, GridBoundColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgReceipts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReceipts.PreRender
        If rgReceipts.AllowFilteringByColumn Then
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgReceipts.AllowFilteringByColumn Then
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecClearFilter"), LinkButton).Visible = False
        End If
        If Request("Context") = "View" Then
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("tdAddNewRecord"), HtmlTableCell).Style.Add("display", "none")
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAddNewRecord"), LinkButton).Text = "Receipts"
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAddNewRecord"), LinkButton).OnClientClick = ""
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAddNewRecord"), LinkButton).Enabled = False
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ibSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ibCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbCancelChanges"), LinkButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgOpenBills_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgOpenBills.PreRender
        If rgOpenBills.AllowFilteringByColumn Then
            TryCast(rgOpenBills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbOpenBillsFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOpenBills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbOpenBillsFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgReceipts.AllowFilteringByColumn Then
            TryCast(rgOpenBills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbOpenBillsFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgOpenBills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbOpenBillsFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOpenBills.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbClearFilterOpenBills"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgAppliedReceipts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAppliedReceipts.PreRender
        If rgAppliedReceipts.AllowFilteringByColumn Then
            TryCast(rgAppliedReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAppRecFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAppliedReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAppRecFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAppliedReceipts.AllowFilteringByColumn Then
            TryCast(rgAppliedReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAppRecFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAppliedReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAppRecFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAppliedReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbClearFilterAppRec"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgExpBillApp_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgExpBillApp.ItemCommand
        If e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgExpBillApp)
        ElseIf e.CommandName = "ShowFilter" Then
            rgExpBillApp.AllowFilteringByColumn = True
            rgExpBillApp.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgExpBillApp.AllowFilteringByColumn = False
            ClearFilterExpression(rgExpBillApp)
            rgExpBillApp.Rebind()
        End If
    End Sub

    Protected Sub rgExpBillApp_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgExpBillApp.PreRender
        If rgExpBillApp.AllowFilteringByColumn Then
            TryCast(rgExpBillApp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRevRecFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgExpBillApp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRevRecFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgExpBillApp.AllowFilteringByColumn Then
            TryCast(rgExpBillApp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRevRecFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgExpBillApp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRevRecFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgExpBillApp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbClearFilterRevRec"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgBillsToUnapp_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBillsToUnapp.ItemCommand
        If e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgBillsToUnapp)
        ElseIf e.CommandName = "ShowFilter" Then
            rgBillsToUnapp.AllowFilteringByColumn = True
            rgBillsToUnapp.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBillsToUnapp.AllowFilteringByColumn = False
            ClearFilterExpression(rgBillsToUnapp)
            rgBillsToUnapp.Rebind()
        End If
    End Sub

    Protected Sub rgBillsToUnapp_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBillsToUnapp.PreRender
        If rgBillsToUnapp.AllowFilteringByColumn Then
            TryCast(rgBillsToUnapp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbUnappBilFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBillsToUnapp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbUnappBilFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgBillsToUnapp.AllowFilteringByColumn Then
            TryCast(rgBillsToUnapp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbUnappBilFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgBillsToUnapp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbUnappBilFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBillsToUnapp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbClearFilterUnappBil"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rgQryReceipts_DataBound(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgQryReceipts.DataBound
        rgAppliedBills.Rebind()
    End Sub

    Protected Sub rbHiddenButton_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbHiddenButton.Click
        rgAppliedReceipts.Rebind()
    End Sub

    Protected Sub rgReverseRec_DataBound(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReverseRec.DataBound
        rgExpBillApp.Rebind()
    End Sub

    Protected Sub rgUnappRec_DataBound(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgUnappRec.DataBound
        rgBillsToUnapp.Rebind()
    End Sub

    Protected Sub rbHiddenForRefresh_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbHiddenForRefresh.Click
        rgOpenReceipts.Rebind()
        rgOpenBills.Rebind()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub rbCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCancel.Click
        rgOpenBills.Rebind()
    End Sub
    
    Protected Sub btnHiddenForRepLoc_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnHiddenForRepLoc.Click
        Dim result As Generic.List(Of OpenReceipts)
        If (hfRepLocID.Value <> "0" And hfRecHdrID.Value = "0") Then
            result = GetOpenReceipts(hfRepLocID.Value, "")
            If result.Count <> 0 Then
                hfRecHdrID.Value = result(0).RecHdrID
                rgOpenReceipts.Rebind()
                rgOpenBills.Rebind()
            Else
                hfRecHdrID.Value = "0"
            End If
        End If
    End Sub
End Class