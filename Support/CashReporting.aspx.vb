'========================================================================
' Purpose : Cash Reporting
''=======================================================================
''=======================================================================
'    Who             When           What
''  --------        ------        ----------------------
''   Jeyashree       19-Oct-15      Initial 
''   Kavi, Jeyashree 02-Jun-16      Revisit and telerik report changes done
''   Jeyashree       10-Jun-16      Done cash reporting using cron job
''
''   Divya Priya      12-Sep-16        To Add Style Sheet
''
''   Saranya R        06-Oct-16     In rbCSECSCashTrueupRepDet_Click, Changed the P_REP_TYPE=D 
''   Vaishnavi        07-Oct-16     Adding Ajax Loading Panel
''   Poorna.K         02-Nov-16     Use GetServerCurrentDate function for Retreiving currentDate 
''
''   Karthika R       13-Nov-18     Changed Report calling Path via New Service
''
''   Karthika R       21-JAN-19     To Change the Excel Format to xlsx    
''
''   Suganya R        25-Mar-20     Change the datatype of oracleparameter from 'varchar' into 'char' for OracleMigration 
''===========================================================================

Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports ReportsWS
Imports System.Web.Services
Imports Telerik.Web.UI.GridExcelBuilder

Partial Class Support_CashReporting
    Inherits System.Web.UI.Page
    Dim AMCReportParameter As String
    Dim CashReportParameter As String
    Dim cashReportLessParameter As String
    Dim telerikreport As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        rdpToDate.SelectedDate = DateAdd("m", 0, DateSerial(Year(Today), Month(Today), 0))
        rdpfrmDte.SelectedDate = DateAdd("m", -1, DateSerial(Year(Today), Month(Today), 1))
        rdpReportDate.SelectedDate = DateAdd("m", -1, DateSerial(Year(Today), Month(Today), 1))
        rdpCashRepDate.SelectedDate = DateAdd("m", -1, DateSerial(Year(Today), Month(Today), 1))

        'Commented by Vaishnavi on 07-Oct-16
        'AMCReportParameter = "+P_REPORT_DATE=" + Format(rdpfrmDte.SelectedDate, "MM-dd-yyyy") + "+P_FOR_EXCEL=Y"
        'CashReportParameter = "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy")

        If Not Page.IsPostBack Then
            display_month_count()
        End If
        If Not (Session("username") = "ECS" Or Session("username") = "SRAM") Then
            rbCreateTrans.Visible = False
        End If
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub
    'Commented by Vaishnavi on 07-Oct-16 
    'Protected Sub rbAMCExpenseData_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbAMCExpenseData.Click
    '    telerikreport.RunTelerikReport("Amc_Expense_Data", "+P_REPORT_DATE=" + Format(rdpfrmDte.SelectedDate, "MM-dd-yyyy"), "amc_expense_data_" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbAMCExpenseDataTrueUp_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbAMCExpenseDataTrueUp.Click
    '    telerikreport.RunTelerikReport("amc_expense_data_trueup", "+P_REPORT_DATE=" + Format(rdpfrmDte.SelectedDate, "MM-dd-yyyy"), "amc_expense_data_trueup_" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbCashReportSFMed_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCashReportSFMed.Click
    '    telerikreport.RunTelerikReport("Cash_Report_SF_Med", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_FOR_EXCEL=Y+P_TREATY_ID=+P_GROUP_NUM=", "cash_report_SF_med" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbCashTrueup_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCashTrueup.Click
    '    telerikreport.RunTelerikReport("CashTrueupReportSFMed", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y", "cash_trueup_report_SF_med" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbECSAccReportDetail_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbECSAccReportDetail.Click
    '    telerikreport.RunTelerikReport("ECSAccrualReport", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y", "ecs_accrual_report_detail" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbECSAccReportSummary_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbECSAccReportSummary.Click
    '    telerikreport.RunTelerikReport("ECSAccrualReport", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=S" + "+P_FOR_EXCEL=Y", "ecs_accrual_report_summary" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbECSAccTrueup_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbECSAccTrueup.Click
    '    telerikreport.RunTelerikReport("ECSAccrualTrueupReport", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y", "ecs_accrual_trueup_report_detail" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbECSAccTrueupReportSumm_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbECSAccTrueupReportSumm.Click
    '    telerikreport.RunTelerikReport("ECSAccrualTrueupReport", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=S" + "+P_FOR_EXCEL=Y", "ecs_accrual_trueup_report_summary" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbECSCashReport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbECSCashReport.Click
    '    telerikreport.RunTelerikReport("ECSCashReport", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y", "ecs_cash_report_" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbECSCashRepSumm_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbECSCashRepSumm.Click
    '    telerikreport.RunTelerikReport("ECSCashReport", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=S" + "+P_FOR_EXCEL=Y", "ecs_cash_report" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbECSCashTrueupRepDetail_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbECSCashTrueupRepDetail.Click
    '    telerikreport.RunTelerikReport("ECSCashReportTrueup", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y", "ecs_cash_report_trueup_detail" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbECSCashTrueupRepSumm_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbECSCashTrueupRepSumm.Click
    '    telerikreport.RunTelerikReport("ECSCashReportTrueup", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=S" + "+P_FOR_EXCEL=Y", "ecs_cash_report_trueup_summary" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbCSAccAllSumm_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCSAccAllSumm.Click
    '    telerikreport.RunTelerikReport("Accrual_Allocation_Summary", "+P_REPORT_DATE=" + Format(rdpfrmDte.SelectedDate, "MM-dd-yyyy") + "+P_FOR_EXCEL=Y", "accrual_allocation_summary_" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbCSCarLifeLess_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCSCarLifeLess.Click
    '    telerikreport.RunTelerikReport("carolyn_madison_life", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=LESS_THAN_250000" + "+P_FOR_EXCEL=Y", "carolyn_madison_life_" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbCSCarLifeOver_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCSCarLifeOver.Click
    '    telerikreport.RunTelerikReport("carolyn_madison_life", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=GREATER_THAN_250000" + "+P_FOR_EXCEL=Y", "carolyn_madison_life_" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbCSCashAllSumm_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCSCashAllSumm.Click
    '    telerikreport.RunTelerikReport("Cash_allocation_Summary", "+P_REPORT_DATE=" + Format(rdpfrmDte.SelectedDate, "MM-dd-yyyy") + "+P_FOR_EXCEL=Y", "cash_allocation_summary" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbCSECSAccRepDetail_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCSECSAccRepDetail.Click
    '    telerikreport.RunTelerikReport("ECSAccrualReport", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y", "ecs_accrual_report" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbCSECSAccTrueupRepDetail_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCSECSAccTrueupRepDetail.Click
    '    telerikreport.RunTelerikReport("ECSAccrualTrueupReport", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y", "ecs_accrual_trueup_report" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbCSECSCashRepDetail_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCSECSCashRepDetail.Click
    '    telerikreport.RunTelerikReport("ECSCashReport", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y", "ecs_cash_report" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbCSECSCashTrueupRepDet_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCSECSCashTrueupRepDet.Click
    '    telerikreport.RunTelerikReport("ECSCashReportTrueup", "+P_CARRIER=+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y", "ecs_cash_report_trueup" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbCSMNLFMOLess_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCSMNLFMOLess.Click
    '    telerikreport.RunTelerikReport("Mnlfmo_Life", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=LESS_THAN_250000" + "+P_FOR_EXCEL=Y", "mnlfmo_life" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbCSMNLFMOOver_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCSMNLFMOOver.Click
    '    telerikreport.RunTelerikReport("Mnlfmo_Life", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=GREATER_THAN_250000" + "+P_FOR_EXCEL=Y", "mnlfmo_life" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbMNLFMOVolOver_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbMNLFMOVolOver.Click
    '    telerikreport.RunTelerikReport("Mnlfmo_Vol_Life", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=GREATER_THAN_250000" + "+P_FOR_EXCEL=Y", "mnlfmo_vol_life" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    'Protected Sub rbMNLFMOVolLess_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbMNLFMOVolLess.Click
    '    telerikreport.RunTelerikReport("Mnlfmo_Vol_Life", "+P_FROM_RECV_DATE=" + Format(rdpCashRepDate.SelectedDate, "MM-dd-yyyy") + "+P_TO_RECV_DATE=" + Format(rdpToDate.SelectedDate, "MM-dd-yyyy") + "+P_REP_TYPE=LESS_THAN_250000" + "+P_FOR_EXCEL=Y", "mnlfmo_vol_life" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    Protected Sub rbCreateTrans_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCreateTrans.Click
        Dim msgvalue As String = ""
        If Get_treaties_count() > "0" Then
            RadAjaxManager.GetCurrent(Me).Alert("Missing Treaties are found in Treaty Report Grouping.")
        ElseIf Get_Open_Cash_Report_Requests() > "0" Then
            RadAjaxManager.GetCurrent(Me).Alert("Open Cash Report Requests found. Once it is completed, you can create another request.")
        Else
            Dim con As New OracleConnection
            Dim cmd As New OracleCommand
            Dim msg As New OracleParameter
            Dim l_connStr As New ConnString
            Dim procquery As String = ""
            con.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

            Try
                procquery = " DECLARE " & _
                                    "   l_count             NUMBER ; " & _
                                    "   l_response          VARCHAR2(10) ; " & _
                                    "   l_exec_proc         VARCHAR2(1) := 'N' ; " & _
                                    "   l_message           VARCHAR2(4000) ; " & _
                                    "   l_acc_txns          VARCHAR2(1) := :P_ACC_TXNS ; " & _
                                    "   l_acc_true_txns     VARCHAR2(1) := :P_ACC_TRUE_TXNS ; " & _
                                    "   l_cash_txns         VARCHAR2(1) := :P_CASH_TXNS ; " & _
                                    "   l_cash_true_txns    VARCHAR2(1) := :P_CASH_TRUE_TXNS ; " & _
                                    "   l_port_txn_type_id  NUMBER ; " & _
                                    "   l_port_user_id      NUMBER ; " & _
                                    "   l_port_txn_id       NUMBER ; " & _
                            "    BEGIN " & _
                                     "      /*-- Step : 0  Execute the Procedures */ " & _
                                    "    	IF l_acc_txns = 'Y' THEN " & _
                                    "    	    /*-- check Accrual Txns exists for selected month */ " & _
                                    "           SELECT COUNT(*) INTO l_count FROM accrual_txns WHERE TRUNC(report_month) = TRUNC(:P_FROM_DATE)  ; " & _
                                    "    	    IF l_count > 0 THEN " & _
                                    "               l_message := 'Cannot re-run accrual txns. Contact DBA.' ; " & _
                                    "               l_acc_txns := 'N' ; " & _
                                    "           ELSE " & _
                                    "               l_exec_proc := 'Y' ; " & _
                                    "           END IF ; " & _
                                    "    	END IF ; " & _
                                    "    	IF l_acc_true_txns = 'Y' THEN " & _
                                    "        	/*-- check Accrual Trueup Txns exists for selected month*/   " & _
                                    "           SELECT COUNT(*) INTO l_count FROM accrual_trueup_txns WHERE TRUNC(report_month) = TRUNC(:P_FROM_DATE)  ; " & _
                                    "           IF l_count > 0 THEN " & _
                                    "               l_message := l_message || CHR(10) || 'Cannot re-run accrual trueup txns. Contact DBA.' ; " & _
                                    "               l_acc_true_txns := 'N' ; " & _
                                    "           ELSE " & _
                                    "               l_exec_proc := 'Y' ; " & _
                                    "           END IF ; " & _
                                    "       END IF ; " & _
                                    "       IF l_cash_txns = 'Y' THEN  " & _
                                    "           /* -- check Cash Txns exists for selected month */   " & _
                                    "           SELECT COUNT(*) INTO l_count FROM cash_txns WHERE TRUNC(report_month) = TRUNC(:P_FROM_DATE)  ; " & _
                                    "           IF l_count > 0 THEN " & _
                                    "               l_message := l_message || CHR(10) || 'Cannot re-run cash txns. Contact DBA.'  ; " & _
                                    "               l_cash_txns := 'N' ; " & _
                                    "           ELSE " & _
                                    "               l_exec_proc := 'Y' ; " & _
                                    "           END IF ; " & _
                                    "       END IF ; " & _
                                    "       IF l_cash_true_txns = 'Y' THEN  " & _
                                    "           /*-- check Cash Trueup Txns exists for selected month */  " & _
                                    "           SELECT COUNT(*) INTO l_count FROM cash_trueup_txns WHERE TRUNC(report_month) = TRUNC(:P_FROM_DATE)  ; " & _
                                    "           IF l_count > 0 THEN " & _
                                    "               l_message := l_message || CHR(10) ||'Cannot re-run cash trueup txns. Contact DBA.'   ; " & _
                                    "               l_cash_true_txns := 'N' ; " & _
                                    "           ELSE " & _
                                    "               l_exec_proc := 'Y' ; " & _
                                    "           END IF ;     " & _
                                    "       END IF ;    " & _
                                    "       /*-- Display the Count for Processed Records*/  " & _
                                    "       IF l_exec_proc  = 'Y' THEN " & _
                                    "           SELECT port_txn_type_id INTO l_port_txn_type_id FROM portal_txn_types WHERE port_txn_type_code = 'CASH_REP' ; " & _
                                    "           SELECT port_user_id INTO l_port_user_id FROM portal_users WHERE username = 'CASH_REP_USER' ; " & _
                                    "           /*Creating Portal Transaction*/ " & _
                                    "           INSERT INTO portal_transactions ( " & _
                                    "                   complete_flag " & _
                                    "                   , status " & _
                                    "                   , port_txn_type_id " & _
                                    "                   , port_user_id " & _
                                    "               ) " & _
                                    "               VALUES ( " & _
                                    "                   'N' " & _
                                    "                   , 'NEW' " & _
                                    "                   , l_port_txn_type_id " & _
                                    "                   , l_port_user_id " & _
                                    "               ) " & _
                                    "           RETURNING " & _
                                    "               port_txn_id " & _
                                    "           INTO " & _
                                    "               l_port_txn_id ; " & _
                                    "   " & _
                                    "           /*Create Cash Report Request*/ " & _
                                    "           INSERT INTO cash_report_requests ( " & _
                                    "                   report_month " & _
                                    "                   , accrual_txn_flag " & _
                                    "                   , accrual_trueup_flag " & _
                                    "                   , cash_txn_flag " & _
                                    "                   , cash_trueup_flag " & _
                                    "                   , port_txn_id " & _
                                    "               ) " & _
                                    "               VALUES ( " & _
                                    "                  :P_FROM_DATE " & _
                                    "                   , l_acc_txns " & _
                                    "                   , l_acc_true_txns " & _
                                    "                   , l_cash_txns " & _
                                    "                   , l_cash_true_txns " & _
                                    "                   , l_port_txn_id " & _
                                    "               ) ; " & _
                                    "    	    :P_MESSAGE := l_message || CHR(10) || 'Request has been successfully created.'; " & _
                                    "       END IF ; " & _
                                    "    EXCEPTION " & _
                                    "        WHEN OTHERS THEN " & _
                                    "    	    :P_MESSAGE := 'Problem in creating request - ' || SQLERRM ; " & _
                                    "           ROLLBACK ; " & _
                                    "           RETURN ; " & _
                                    "    END;  "


                If con.State = ConnectionState.Closed Then
                    con.Open()
                End If
                cmd = New OracleCommand(procquery, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_FROM_DATE", OracleType.DateTime).Value = Format(rdpfrmDte.SelectedDate, "dd-MMM-yyyy")
                'cmd.Parameters.Add("P_TO_DATE", OracleType.DateTime).Value = Format(rdpToDate.DbSelectedDate, "dd-MMM-yyyy")
                cmd.Parameters.Add("P_ACC_TXNS", OracleType.VarChar).Value = IIf(cbAccTrans.Checked, "Y", "N")
                cmd.Parameters.Add("P_ACC_TRUE_TXNS", OracleType.VarChar).Value = IIf(cbAccTrueUp.Checked, "Y", "N")
                cmd.Parameters.Add("P_CASH_TXNS", OracleType.VarChar).Value = IIf(cbCashTrans.Checked = "True", "Y", "N")
                cmd.Parameters.Add("P_CASH_TRUE_TXNS", OracleType.VarChar).Value = IIf(cbCashTrueUp.Checked = "True", "Y", "N")
                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                msg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(msg)
                cmd.ExecuteNonQuery()
                msg.Value = msg.Value.ToString().Trim()
                If msg.Value = "Problem in creating transactions" Then
                    RadAjaxManager.GetCurrent(Me).Alert(msg.Value.Replace("""", "'"))
                Else
                    msgvalue = "SUCCESS"
                    RadAjaxManager.GetCurrent(Me).Alert(msg.Value.Replace("""", "'"))
                End If

            Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert("Problem in creating transactions. Please contact administrator")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        End If
        If msgvalue = "SUCCESS" Then
            display_month_count()
        End If

    End Sub

    Protected Sub rbShowRecCount_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbShowRecCount.Click
        cbAccTrans.Checked = False
        cbAccTrueUp.Checked = False
        cbCashTrans.Checked = False
        cbCashTrueUp.Checked = False

        display_month_count()
    End Sub

    Protected Sub display_month_count()
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_AccTxnCount, l_AccTrueupTxnCount, l_CashTxnCount, l_CashTrueupTxnCount As OracleParameter

        con.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Try
            Dim CountQuery As String = " BEGIN " & _
                                             " SELECT " & _
                                                        " COUNT(*) " & _
                                             " INTO " & _
                                                        " :P_ACCTXN_COUNT " & _
                                             " FROM " & _
                                                        " ACCRUAL_TXNS " & _
                                             " WHERE " & _
                                                        " report_month = :P_FROM_DATE ; " & _
                                             " SELECT " & _
                                                        " COUNT(*) " & _
                                             " INTO " & _
                                                        " :P_ACC_TRUEUP_TXN_COUNT " & _
                                             " FROM " & _
                                                        " ACCRUAL_TRUEUP_TXNS " & _
                                             " WHERE " & _
                                                        " report_month = :P_FROM_DATE ; " & _
                                             " SELECT " & _
                                                        " COUNT(*) " & _
                                             " INTO " & _
                                                        " :P_CASH_TXN_COUNT " & _
                                             " FROM " & _
                                                        " CASH_TXNS " & _
                                             " WHERE " & _
                                                        " report_month = :P_FROM_DATE ; " & _
                                             " SELECT " & _
                                                        " COUNT(*) " & _
                                             " INTO " & _
                                                        " :P_CASH_TRUEUP_TXN_COUNT " & _
                                             " FROM " & _
                                                        " CASH_TRUEUP_TXNS " & _
                                             " WHERE " & _
                                                        " report_month = :P_FROM_DATE; " & _
                                             " :P_MESSAGE := 'SUCCESS' ;" & _
                                       " EXCEPTION " & _
                                             " WHEN OTHERS THEN " & _
                                             " :P_MESSAGE := SQLERRM ; " & _
                                       " END ; "
            con.Open()
            cmd = New OracleCommand(CountQuery, con)
            cmd.Parameters.Add("P_FROM_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(rdpfrmDte.SelectedDate), "dd-MMM-yyyy")

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            l_AccTxnCount = New OracleParameter("P_ACCTXN_COUNT", OracleType.Char, 500)
            l_AccTxnCount.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_AccTxnCount)

            l_AccTrueupTxnCount = New OracleParameter("P_ACC_TRUEUP_TXN_COUNT", OracleType.Char, 500)
            l_AccTrueupTxnCount.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_AccTrueupTxnCount)

            l_CashTxnCount = New OracleParameter("P_CASH_TXN_COUNT", OracleType.Char, 500)
            l_CashTxnCount.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_CashTxnCount)

            l_CashTrueupTxnCount = New OracleParameter("P_CASH_TRUEUP_TXN_COUNT", OracleType.Char, 500)
            l_CashTrueupTxnCount.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_CashTrueupTxnCount)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            l_AccTxnCount.Value = l_AccTxnCount.Value.ToString().Trim()
            l_AccTrueupTxnCount.Value = l_AccTrueupTxnCount.Value.ToString().Trim()
            l_CashTxnCount.Value = l_CashTxnCount.Value.ToString().Trim()
            l_CashTrueupTxnCount.Value = l_CashTrueupTxnCount.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                rtbAccTrans.Text = l_AccTxnCount.Value
                rtbAccTrueUp.Text = l_AccTrueupTxnCount.Value
                rtbCashTrans.Text = l_CashTxnCount.Value
                rtbCashTrueUp.Text = l_CashTrueupTxnCount.Value
            Else
                ramCashReport.Alert(ErrMsg.Value.ToString().Replace("""", "'"))
            End If

        Catch ex As Exception
            ramCashReport.Alert(ex.Message.ToString().Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    Protected Function Get_treaties_count() As String
        Dim treatiescount As String = ""
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        con.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Try
            If con.State = ConnectionState.Closed Then
                con.Open()
            End If
            Dim cmdtxt As String = " SELECT  " & _
                     "	COUNT(*)  " & _
                     " FROM  " & _
                      " treaties trt  " & _
                     " WHERE  " & _
                      " (trt.description LIKE 'IHC%' OR trt.description LIKE 'CLI%') " & _
                      " AND NOT EXISTS (SELECT 1 FROM treaty_report_groupings trg WHERE trg.try_id = trt.try_id) "
            cmd = con.CreateCommand
            cmd.CommandText = cmdtxt
            treatiescount = cmd.ExecuteScalar.ToString

        Catch ex As Exception
            lblError.Text = "Problem in transaction count. Please contact Administrator."
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return treatiescount
    End Function

    Protected Function Get_Open_Cash_Report_Requests() As String
        Dim open_cash_rep_req_cnt As String = ""
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        con.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Try
            If con.State = ConnectionState.Closed Then
                con.Open()
            End If
            Dim cmdtxt As String = " SELECT " & _
                                    " 	COUNT(*) " & _
                                    " FROM " & _
                                    " 	portal_transactions pt " & _
                                    " 	JOIN portal_txn_types ptp ON ( pt.port_txn_type_id = ptp.port_txn_type_id ) " & _
                                    " WHERE " & _
                                    " 	ptp.port_txn_type_code = 'CASH_REP' " & _
                                    " 	AND pt.complete_flag = 'N' "
            cmd = con.CreateCommand
            cmd.CommandText = cmdtxt
            open_cash_rep_req_cnt = cmd.ExecuteScalar.ToString

        Catch ex As Exception
            lblError.Text = "Problem in transaction count. Please contact Administrator."
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return open_cash_rep_req_cnt
    End Function
    '' Added By Karthika R On 11-16-2018 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCashReportingReport(ByVal param As String, ByVal Reportname As String, ByVal Format As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", Reportname, param, Format)
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    'Added by Vaishnavi on 07-Oct-16
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        telerikreport.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
