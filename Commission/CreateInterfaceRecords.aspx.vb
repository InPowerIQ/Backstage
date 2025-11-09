'' Purpose : To Create Interface Records
''
''   Who                    When                             What  
'' ----------            -----------                        ---------
'' Jaiyanthi P H         01-Sep-2015                         Initial
''
'' Jaiyanthi  P H        17-Mar-2016                         All Functionality Changed.
''
'' Divya Priya           13-Sep-2016                         To add style sheet
''
'' Yohapriya S           18-Sep-2019                         Populated previous Month start and end date as default and make it as readonly.
''
'' Saranya R             01-Apr-2020                         Change the datatype of oracle parameter from 'varchar' into 'char', double the size – Oracle cloud Migration 
''=================================================================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web

Partial Class Commission_CreateInterfaceRecords
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim wsBackStage As New wsBackStage
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub rbPrepareExportBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPrepareExportBatch.Click

        Dim CreateFundAllocation As New OracleParameter
        Dim ExportCommissionReport As New OracleParameter
        Dim message As New OracleParameter
        Dim result As String
        Dim from_date As String = ""
        Dim to_date As String = ""
        If rdpFromDate.SelectedDate IsNot Nothing Then
            from_date = Format(rdpFromDate.SelectedDate, "dd-MMM-yyyy")
        End If
        If rdpToDate.SelectedDate IsNot Nothing Then
            to_date = Format(rdpToDate.SelectedDate, "dd-MMM-yyyy")
        End If


        Try
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            con.Open()

            Dim cmdStr As String = "DECLARE " & _
                                    " BEGIN " & _
                                                " /* -------------------------------------------------------------*/  " & _
                                                " /* ----- Fund Allocate All for commission Applied               */  " & _
                                                " /* -----------------------------------------------------------  */  " & _
                                                        " IF :P_FUND_ALLOCATION = 'Y' THEN " & _
                                                           " BEGIN  " & _
                                                              "  comm_pkg.comm_fund_alloc_rcpt(:P_SKIP_PERCENT_ERR, 'N',:P_FROM_DATE, :P_TO_DATE );  " & _
                                                              " /* --Batch Run ='N' */  " & _
                                                                " COMMIT; " & _
                                                             " EXCEPTION " & _
                                                             " WHEN OTHERS THEN  " & _
                                                                    ":P_MESSAGE := 'Error in comm_pkg.comm_fnd_alloc_rcpt: ' ||SQLERRM; " & _
                                                                    "ROLLBACK ; " & _
                                                                    "RETURN ;   " & _
                                                            "END;  " & _
                                                            " :P_FUND_ALLOCATION := 'N' ;  " & _
                                                         " END IF; " & _
                                                " /*  ------------------------------------------------------------- */  " & _
                                                " /* -----Export all Receipts for Commission                        */  " & _
                                                " /* -------------------------------------------------------------  */  " & _
                                                        " IF   :P_EXP_COMM_RCP='Y' THEN  " & _
                                                             " IF :P_FROM_DATE is null or :P_TO_DATE is null       " & _
                                                             " THEN " & _
                                                                " :P_MESSAGE :='Both From and To Date must be provided' ; " & _
                                                                " ROLLBACK ; " & _
                                                                " RETURN ;   " & _
                                                                " end if;    " & _
                                                            " BEGIN  " & _
                                                                " ACC_PKG.comm_rcp_hdrs_exp( :P_FROM_DATE, :P_TO_DATE, 'N'); " & _
                                                                " /* --Batch Run ='N'   */  " & _
                                                                " COMMIT;  " & _
                                                            " EXCEPTION  " & _
                                                            " WHEN OTHERS THEN " & _
                                                               " :P_MESSAGE := 'Error in ACC_PKG.COMM_RCP_HDRS_EXP: ' ||SQLERRM ; " & _
                                                               "  ROLLBACK ; " & _
                                                               "  RETURN ;   " & _
                                                            " END; " & _
                                                            " :P_EXP_COMM_RCP := 'N' ; " & _
                                                        " END IF;    " & _
                                                " /* ------------------------------------------------------------- */  " & _
                                                " /* ------ Export                                                 */  " & _
                                                " /*  ------------------------------------------------------------ */  " & _
                                                         " IF   :P_EXP_COMM_FND_ALLOC='Y' THEN  " & _
                                                            " if  :P_FROM_DATE is null or :P_TO_DATE is null   " & _
                                                            " then " & _
                                                               " :P_MESSAGE :='Both From and To Date must be provided'; " & _
                                                                " ROLLBACK ; " & _
                                                                " RETURN ; " & _
                                                            " end if;     " & _
                                                            " /*   -- Export Bill Applications    */  " & _
                                                            " BEGIN  " & _
                                                             " /*   --CC_PKG.BIL_APP_EXP ( NULL, :P_FROM_DATE, :P_TO_DATE );  */  " & _
                                                               " ACC_PKG.comm_fnd_all_trn_exp(:P_FROM_DATE, :P_TO_DATE, 'N' );   " & _
                                                               " /* --Batch Run ='N'      */  " & _
                                                                " COMMIT ; " & _
                                                                " EXCEPTION " & _
                                                                " when others then " & _
                                                                  " :P_MESSAGE :='Error in ACC_PKG.comm_fnd_alloc_txn_exp: ' ||SQLERRM; " & _
                                                                  "  ROLLBACK ; " & _
                                                                  "  RETURN ;   " & _
                                                                " END; " & _
                                                            " :P_EXP_COMM_FND_ALLOC := 'N' ; " & _
                                                         " END IF; " & _
                                                         " :P_MESSAGE :='Completed...' ; " & _
                                   " EXCEPTION " & _
                                                "   WHEN OTHERS THEN " & _
                                                   " :P_MESSAGE := 'Problem in Run_Export' || sqlerrm ; " & _
                                                   "  ROLLBACK ; " & _
                                                   "  RETURN ; " & _
                                                " END;  "



            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text

            CreateFundAllocation = New OracleParameter("P_FUND_ALLOCATION", OracleType.Char, 2)
            CreateFundAllocation.Direction = Data.ParameterDirection.InputOutput
            CreateFundAllocation.Value = IIf(cbCreateFundAllocation.Checked = True, "Y", "N")
            cmd.Parameters.Add(CreateFundAllocation)



            ExportCommissionReport = New OracleParameter("P_EXP_COMM_RCP", OracleType.Char, 2)
            ExportCommissionReport.Direction = Data.ParameterDirection.InputOutput
            ExportCommissionReport.Value = IIf(cbExportCommissionReceipts.Checked = True, "Y", "N")
            cmd.Parameters.Add(ExportCommissionReport)


            cmd.Parameters.Add("P_FROM_DATE", OracleType.VarChar, 20).Value = from_date.ToString
            cmd.Parameters.Add("P_TO_DATE", OracleType.VarChar, 20).Value = to_date.ToString
            cmd.Parameters.Add("P_SKIP_PERCENT_ERR", OracleType.VarChar, 10).Value = "N"
            cmd.Parameters.Add("P_EXP_COMM_FND_ALLOC", OracleType.VarChar, 10).Value = "N"
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()

            message.Value = message.Value.ToString().Trim()
            CreateFundAllocation.Value = CreateFundAllocation.Value.ToString().Trim()
            ExportCommissionReport.Value = ExportCommissionReport.Value.ToString().Trim()
            If message.Value <> "'Completed..." Then
                result = message.Value
                ramCreateInterfaceRecords.Alert(result.Replace("""", "'"))
            Else
                If CreateFundAllocation.Value.ToString = "Y" Then
                    cbCreateFundAllocation.Checked = True
                Else
                    cbCreateFundAllocation.Checked = False
                End If

                If ExportCommissionReport.Value.ToString = "Y" Then
                    cbExportCommissionReceipts.Checked = True
                Else
                    cbExportCommissionReceipts.Checked = False
                End If

            End If

        Catch ex As Exception
            ramCreateInterfaceRecords.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    
    <WebMethod(EnableSession:=True)> _
    Public Shared Function CommReceiptExport(ByVal FromDate As String, ByVal ToDate As String) As Array
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(3) As String
        Dim from_date As String
        Dim to_date As String

        from_date = Format(CDate(FromDate), "dd-MMM-yyyy")
        to_date = Format(CDate(ToDate), "dd-MMM-yyyy")
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            Dim message As New OracleParameter

            Dim cmdStr As String = " DECLARE " & _
                                                 " l_cnt  number;" & _
                                          "BEGIN " & _
                                                 " /*  Mirror of Commission Receipt Export */  " & _
                                                 " SELECT " & _
                                                        " Count( Distinct crh.comm_rec_hdr_id ) " & _
                                                  "  INTO   " & _
                                                       " l_cnt    " & _
                                                  " FROM " & _
                                                       " comm_receipt_batches        crb       " & _
                                                       " , comm_receipt_hdrs          crh      " & _
                                                       " , comm_interface_accounts    cia      " & _
                                                       " , parties                    Carr     " & _
                                                   " WHERE   " & _
                                                      "  crh.exp_bch_id IS NULL   /*-- Only not exportes   */               " & _
                                                      "  AND TRUNC(crb.rec_bch_date) BETWEEN :P_FORM_DATE and :P_TO_DATE    " & _
                                                      "  AND crb.rec_bch_date > '31-JAN-07'          /*---- Only export after January 07 */       " & _
                                                      "  AND crb.comm_rec_bch_id = crh.comm_rec_bch_id                      " & _
                                                      "  AND cia.comm_acc_id = crb.cash_comm_acc_id                         " & _
                                                      "  AND carr.pty_id = crh.carrier_pty_id                               " & _
                                                 " ; " & _
                                             "  IF l_cnt > 0  " & _
                                                "   THEN      " & _
                                                   " :P_MESSAGE := 'Warning: ' || l_cnt || ' Commission Receipts would remain unprocessed.' ; " & _
                                                " ELSE       " & _
                                                  " :P_MESSAGE :='SUCCESS' ; " & _
                                                  " END IF ; " & _
                                        " END; "
            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_FORM_DATE", OracleType.VarChar).Value = from_date
            cmd.Parameters.Add("P_TO_DATE", OracleType.VarChar).Value = to_date
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            result(0) = message.Value
            result(1) = from_date
            result(2) = to_date
        Catch ex As Exception
            result(0) = "ERROR|" & ex.Message.Replace("""", "'")
            result(1) = from_date
            result(2) = to_date
        Finally
            cmd.Dispose()
            con.Close()

        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ChkPlansAllocated(ByVal FromDate As String, ByVal ToDate As String) As Array
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(3) As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            Dim message As New OracleParameter

            Dim cmdStr As String = " DECLARE " & _
                                           " l_cnt  number;" & _
                                           " BEGIN " & _
                                                 " /* --Check to see all the plans has been allocated 100 % */  " & _
                                                " SELECT" & _
                                                   "  count(distinct cr.comm_rcv_id) " & _
                                                   "   INTO " & _
                                                                  "    l_cnt " & _
                                                   "   FROM " & _
                                                                  "   comm_receivables cr     " & _
                                                                  " , comm_plans  cpln        " & _
                                                                  " , comm_receipt_hdrs crh   " & _
                                                                  " , comm_receipt_batches cb " & _
                                                   "  WHERE " & _
                                                                  " TRUNC(cb.rec_bch_date) BETWEEN :P_FORM_DATE and :P_TO_DATE " & _
                                                                  "  AND (cr.comm_pln_id = cpln.comm_pln_id)                   " & _
                                                                  "  AND (crh.comm_rec_hdr_id = cr.comm_rec_hdr_id)            " & _
                                                                  "  AND (cb.comm_rec_bch_id = crh.comm_rec_bch_id)            " & _
                                                                  "  AND round(COMM_PKG.comm_fund_alloc_pct ( cpln.comm_pln_id,cr.start_date ),2) <> 100 " & _
                                                                  "  ; " & _
                                                  "   IF l_cnt > 0 " & _
                                                        " THEN   " & _
                                                           " :P_MESSAGE := 'Warning: ' || l_cnt || ' Plans would not Fund Allocated 100 %' ; " & _
                                                       " ELSE    " & _
                                                  " :P_MESSAGE :='SUCCESS' ; " & _
                                                  " END IF ; " & _
                                        " END; "


            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_FORM_DATE", OracleType.VarChar).Value = FromDate
            cmd.Parameters.Add("P_TO_DATE", OracleType.VarChar).Value = ToDate
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            result(0) = message.Value
            result(1) = FromDate
            result(2) = ToDate
        Catch ex As Exception
            result(0) = "ERROR|" & ex.Message.Replace("""", "'")
            result(1) = FromDate
            result(2) = ToDate
        Finally
            cmd.Dispose()
            con.Close()

        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function UnAssignedAgent(ByVal FromDate As String, ByVal ToDate As String) As Array
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(3) As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            Dim message As New OracleParameter

            Dim cmdStr As String =
                                " DECLARE " & _
                                 " l_cnt  number;    " & _
                                  "BEGIN " & _
                                         " /*     -- Check to see if any Unassigned agents */  " & _
                                            " SELECT  " & _
                                                " count(*) " & _
                                             " INTO   " & _
                                                "  l_cnt " & _
                                             " FROM  " & _
                                                 "   Comm_plans			    cpln     " & _
                                                 "  , Parties			    angt     " & _
                                                 "  , Parties			    ancy     " & _
                                                 "  , parties			    carr     " & _
                                                 "  , parties			    regd     " & _
                                                 "  , comm_receivables	    cr       " & _
                                                 "  , comm_receipt_hdrs  	rh       " & _
                                                 "  , comm_plan_types		cpt      " & _
                                                 "  , comm_groups		    cg       " & _
                                                 "  , comm_receipt_batches  cb       " & _
                                             "  WHERE " & _
                                                  " TRUNC(cb.rec_bch_date) BETWEEN :P_FORM_DATE and :P_TO_DATE    " & _
                                                " AND ( angt.pty_id  = cpln.Agent_pty_id )                        " & _
                                                " AND ( ancy.pty_id  = cpln.Agency_pty_id )                       " & _
                                                " AND ( carr.pty_id  = cpln.carrier_pty_id )                      " & _
                                                " AND ( regd.pty_id  = cpln.registered_agent_pty_id )             " & _
                                                " AND ( cr.comm_pln_id = cpln.comm_pln_id)                        " & _
                                                " AND ( rh.comm_rec_hdr_id = cr.comm_rec_hdr_id )                 " & _
                                                " AND ( cpt.comm_pln_typ_id =  cpln.comm_pln_typ_id )             " & _
                                                " AND ( cg.comm_grp_id =  cpln.comm_grp_id )                      " & _
                                                " AND ( cb.comm_rec_bch_id = rh.comm_rec_bch_id)                  " & _
                                                " AND  " & _
                                                "  (angt.pty_num ='UNASSIGNED'                                    " & _
                                                    " OR ancy.pty_num ='UNASSIGNED'                               " & _
                                                  " OR regd.pty_num ='UNASSIGNED'                                 " & _
                                            "  )     " & _
                                            "  ;     " & _
                                        "  IF l_cnt > 0 " & _
                                        " THEN  " & _
                                            "   :P_MESSAGE := 'Warning: ' || l_cnt || ' UNASSIGNED Agent/Agnecy Found' ; " & _
                                        " ELSE  " & _
                                        "       :P_MESSAGE :='SUCCESS' ; " & _
                                    "   END IF ; " & _
                                " END; "


            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_FORM_DATE", OracleType.VarChar).Value = FromDate
            cmd.Parameters.Add("P_TO_DATE", OracleType.VarChar).Value = ToDate
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            result(0) = message.Value
            result(1) = FromDate
            result(2) = ToDate
        Catch ex As Exception
            result(0) = "ERROR|" & ex.Message.Replace("""", "'")
            result(1) = FromDate
            result(2) = ToDate
        Finally
            cmd.Dispose()
            con.Close()

        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function UnResolvedItems(ByVal FromDate As String, ByVal ToDate As String) As Array
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(3) As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            Dim message As New OracleParameter

            Dim cmdStr As String =
                               " DECLARE " & _
                                             " l_cnt  number;    " & _
                                              " BEGIN " & _
                                                                  " /*    --Check to see if any Unresolved items.    */  " & _
                                                  " SELECT   " & _
                                                       " Count(*)  " & _
                                                   " INTO   " & _
                                                      " l_cnt      " & _
                                                   " FROM    " & _
                                                        "  comm_receivables		    cr      " & _
                                                         " , Comm_plans		        cpln    " & _
                                                         " , parties			    angt    " & _
                                                         " , Parties			    ancy    " & _
                                                         " , parties			    carr    " & _
                                                         " , parties			    regd    " & _
                                                         " , comm_receipt_hdrs	    rh      " & _
                                                         " , comm_plan_types		cpt     " & _
                                                         " , comm_groups		    cg      " & _
                                                         " , comm_receipt_batches   cb      " & _
                                                    " WHERE    " & _
                                                         " cr.remarks IS NOT NULL                       " & _
                                                         " AND ( cr.comm_pln_id = cpln.comm_pln_id)     " & _
                                                         " AND ( angt.pty_id  = cpln.Agent_pty_id )     " & _
                                                         " AND ( ancy.pty_id  = cpln.Agency_pty_id )    " & _
                                                         " AND ( carr.pty_id  = cpln.carrier_pty_id )   " & _
                                                         " AND ( regd.pty_id  = cpln.registered_agent_pty_id )  " & _
                                                         " AND ( rh.comm_rec_hdr_id = cr.comm_rec_hdr_id )      " & _
                                                         " AND ( cpt.comm_pln_typ_id =  cpln.comm_pln_typ_id )  " & _
                                                         " AND ( cg.comm_grp_id =  cpln.comm_grp_id )           " & _
                                                         " AND ( cb.comm_rec_bch_id = rh.comm_rec_bch_id)       " & _
                                                         " AND TRUNC(cb.rec_bch_date) BETWEEN :P_FORM_DATE and :P_TO_DATE  " & _
                                              "  ;       " & _
                                            "  IF l_cnt > 0  " & _
                                            " THEN  " & _
                                            "       :P_MESSAGE :=  'Warning: ' || l_cnt || ' UNRESOLVED RECORDS Found'; " & _
                                            " ELSE  " & _
                                            "       :P_MESSAGE :='SUCCESS' ; " & _
                                            " END IF ; " & _
                                        " END; "

            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_FORM_DATE", OracleType.VarChar).Value = FromDate
            cmd.Parameters.Add("P_TO_DATE", OracleType.VarChar).Value = ToDate
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            result(0) = message.Value
            result(1) = FromDate
            result(2) = ToDate
        Catch ex As Exception
            result(0) = "ERROR|" & ex.Message.Replace("""", "'")
            result(1) = FromDate
            result(2) = ToDate
        Finally
            cmd.Dispose()
            con.Close()

        End Try
        Return result
    End Function

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbPrepareExportBatch.TabIndex = "6"
        rbPrepareExportBatch.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
End Class
