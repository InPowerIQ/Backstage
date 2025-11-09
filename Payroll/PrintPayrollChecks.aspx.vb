''========================================================================
' Purpose : To Print the Payroll Checks.
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            11-Jun-15        Initial 
'' Revathi.G            02-Nov-2015      To change the Filter Condition for Upper and Lower Case
'' Ramsekar.K           04-Apr-2016      Implemented welcome screen rebind. Fixed Date Format. 
'' M.Ushanandhini       13-Sep-2016      To add Stylesheet
'' Balkis               04-Apr-2017      Fix Production issue and made changes to show ajax while generating report.
'' Nandhini A           10-Nov-2020      Rdf to Telerik Report Conversion. Changed report calling path via new web service for PayrollBatchPrintBarcode.
'' kksri                01-19-2021       To increase the session/page timeout
'' Nandhini A           20-Jan-2021      Added Exception in Squery in UpdateStatus function and increased the session/page timeout
''=======================================================================
''Grid Used
'' 1. rgPrintPayrollChecks  - SqlDataSource - sdsPrintPayrollChecks
''
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Payroll_PrintPayrollChecks
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim report As New wsBackStage
    Dim GetLogoPath As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsPrintPayrollChecks.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        hfLogoPath.Value = GetLogoPath.GetServerPath()
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgPrintPayrollChecks.MasterTableView.GetColumn("LEGAL_NAME").CurrentFilterValue = "" Then
            rgPrintPayrollChecks.MasterTableView.GetColumn("LEGAL_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPrintPayrollChecks.MasterTableView.GetColumn("PAY_HDR_ID").CurrentFilterValue = "" Then
            rgPrintPayrollChecks.MasterTableView.GetColumn("PAY_HDR_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPrintPayrollChecks.MasterTableView.GetColumn("PRINT_CHECK_STATUS").CurrentFilterValue = "" Then
            rgPrintPayrollChecks.MasterTableView.GetColumn("PRINT_CHECK_STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPrintPayrollChecks.MasterTableView.GetColumn("CHECK_DATE").CurrentFilterValue = "" Then
            rgPrintPayrollChecks.MasterTableView.GetColumn("CHECK_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPrintPayrollChecks.MasterTableView.GetColumn("CHECK_COUNT").CurrentFilterValue = "" Then
            rgPrintPayrollChecks.MasterTableView.GetColumn("CHECK_COUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPrintPayrollChecks.MasterTableView.GetColumn("ACH_COUNT").CurrentFilterValue = "" Then
            rgPrintPayrollChecks.MasterTableView.GetColumn("ACH_COUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPrintPayrollChecks.MasterTableView.GetColumn("GARNISH_COUNT").CurrentFilterValue = "" Then
            rgPrintPayrollChecks.MasterTableView.GetColumn("GARNISH_COUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPrintPayrollChecks.MasterTableView.GetColumn("PAYROLL_TYPE").CurrentFilterValue = "" Then
            rgPrintPayrollChecks.MasterTableView.GetColumn("PAYROLL_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPrintPayrollChecks.MasterTableView.GetColumn("PAY_PERIOD_START_DATE").CurrentFilterValue = "" Then
            rgPrintPayrollChecks.MasterTableView.GetColumn("PAY_PERIOD_START_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPrintPayrollChecks.MasterTableView.GetColumn("PAY_PERIOD_END_DATE").CurrentFilterValue = "" Then
            rgPrintPayrollChecks.MasterTableView.GetColumn("PAY_PERIOD_END_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPrintPayrollChecks.MasterTableView.GetColumn("GRP_NUM").CurrentFilterValue = "" Then
            rgPrintPayrollChecks.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPrintPayrollChecks.MasterTableView.GetColumn("PAYROLL_DESC").CurrentFilterValue = "" Then
            rgPrintPayrollChecks.MasterTableView.GetColumn("PAYROLL_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPrintPayrollChecks.MasterTableView.GetColumn("Q_TXN_DATE").CurrentFilterValue = "" Then
            rgPrintPayrollChecks.MasterTableView.GetColumn("Q_TXN_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function UpdateStatus() As String
        Dim BatchId As New OracleParameter
        Dim Message As New OracleParameter
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"

        Try
            Dim SQuery As String = " DECLARE " &
                                        " l_tmp_pay_hdr_id   NUMBER ; " &
                                        " l_rep_batch_id     NUMBER ; " &
                                   " BEGIN " &
                                    " FOR rec IN " &
                                        " ( " &
                                        "  SELECT " &
                                                " pay_txn_id " &
                                                " , pay_hdr_id " &
                                                " , check_count " &
                                                " , ach_count " &
                                                " , garnish_count " &
                                                " , print_ach_stub_flag " &
                                                " , grp_num " &
                                        " FROM " &
                                                " vw_payroll_check_print_q " &
                                        " WHERE " &
                                                " payroll_type IN ( 'SCHEDULED', 'UNSCHEDULED' ) " &
                                                " AND print_check_status = 'NEW' " &
                                                " AND pay_hdr_status = 'PROCESSED' " &
                                        " ) " &
                                        " LOOP " &
                                            " BEGIN " &
                                                " SELECT " &
                                                    " pay_hdr_id " &
                                                " INTO " &
                                                    "l_tmp_pay_hdr_id " &
                                                " FROM " &
                                                    " portal_report_queue " &
                                                " WHERE " &
                                                    " pay_hdr_id = rec.pay_hdr_id " &
                                                " FOR UPDATE NOWAIT; " &
                                                " /* Start only if there are any checks or garnishments or ach */ " &
                                                " IF (rec.check_count + rec.ach_count + rec.garnish_count) > 0 THEN " &
                                                    " IF l_rep_batch_id is NULL THEN " &
                                                        " SELECT cla_pay_prn_bch_seq.nextval INTO l_rep_batch_id FROM DUAL; " &
                                                    " END IF; " &
                                                    " INSERT INTO payroll_print_batch values (l_rep_batch_id, rec.pay_hdr_id); " &
                                                " END IF; " &
                                                " /* Update queue */ " &
                                                " UPDATE " &
                                                    " portal_report_queue " &
                                                " SET " &
                                                    " print_check_status = 'COMPLETED' " &
                                                " WHERE " &
                                                    " pay_hdr_id = rec.pay_hdr_id " &
                                                    " AND print_check_status = 'NEW'; " &
                                            " EXCEPTION " &
                                                " WHEN OTHERS THEN " &
                                                    " NULL ; " &
                                            " END; " &
                                        " END LOOP; " &
                                        " :P_REP_BATCH_ID := l_rep_batch_id; " &
                                        " :P_MESSAGE := 'SUCCESS' ; " &
                                   " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                            " :P_MESSAGE := 'Problem in getting batch id ' || SQLERRM ; " &
                                   " END ; "


            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand(SQuery, con)
            cmd.CommandType = Data.CommandType.Text
            BatchId = New OracleParameter("P_REP_BATCH_ID", OracleType.Number, 10)
            BatchId.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(BatchId)
            Message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            Message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Message)
            cmd.ExecuteNonQuery()
            Message.Value = Message.Value.ToString().Trim()
            If Message.Value = "SUCCESS" Then
                If BatchId.Value.ToString <> "" Then
                    result = result + BatchId.Value.ToString
                Else
                    result = "ERROR|Nothing to Print now"
                End If
            Else
                result = Message.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub rgPrintPayrollChecks_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPrintPayrollChecks.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgPrintPayrollChecks.AllowFilteringByColumn = True
            ClearFilterExpression(rgPrintPayrollChecks)
            rgPrintPayrollChecks.Rebind()
            TryCast(rgPrintPayrollChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPrintPayrollChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPrintPayrollChecks.AllowFilteringByColumn = False
            rgPrintPayrollChecks.Rebind()
            TryCast(rgPrintPayrollChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPrintPayrollChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPrintPayrollChecks)
        End If

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each PrintChkCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf PrintChkCol Is GridBoundColumn Then
                Dim PrintChk As GridBoundColumn = TryCast(PrintChkCol, GridBoundColumn)
                PrintChk.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPrintPayrollChecks_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPrintPayrollChecks.PreRender
        If rgPrintPayrollChecks.AllowFilteringByColumn Then
            TryCast(rgPrintPayrollChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPrintPayrollChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPrintPayrollChecks.AllowFilteringByColumn Then
            TryCast(rgPrintPayrollChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPrintPayrollChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPrintPayrollChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If rgPrintPayrollChecks.MasterTableView.Items.Count <> 0 And rgPrintPayrollChecks.SelectedIndexes.Count = 0 Then
            rgPrintPayrollChecks.SelectedIndexes.Add(0)
            rgPrintPayrollChecks.MasterTableView.Items(0).Selected = True
        End If

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPayrollCheckBatchReport(ByVal ReportName As String, ByVal ParamList As String, ByVal Format As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        ReportWSObj.Timeout = "600000"
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", ReportName, ParamList, Format)
        Return OutFileName
    End Function
End Class
