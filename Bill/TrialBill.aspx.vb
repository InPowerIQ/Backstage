'================================================================================================================================
' Purpose : To Set up billing for group.

'   Who             When            What
''  --------        -------         -------
''  Revathy         17-Aug-15       Intial
''
''  Revathy         02-Nov-15       Added Page unload Option.
''
''  Arantxa         12-Sep-2016     Revisit
''
''  Sushmitha.S.R.  19-Jun-2018     Added Pdf and Excel RadioButton.Use Rdf To Generate Excel Report.
''
''  Rubina A        16-Nov-2018     Changed Report Calling Path via New Web Service.
''
''  Sangeetha M     01-Apr-2020     To change oracle parameter datatype from Varchar to Char for Cloud Migration
''
''  Pavithra D      05-Oct-2020     Rdf to Trdx Conversion - employee_census_trial and employee_census_landscape_trial reports
''
''  Pavithra D      16-Oct-2020     Changed GetBillRepLocSuccess to call the report based on the returned paramlist
''
''  Pavithra D      08-Dec-2020     Removed orientation for trdx reports and changed rbView_OnClientClicked to call reports(rdf and trdx) based on the calling type
''
''  Pavithra D      09-Dec-2020     Added GetAgeRatedDtlsCount() to call report(BillingStatementBalFwdDetailsTrial.trdx) if count exists
''
''  Pavithra D      18-Dec-2020     To check buttontype based on the show_report_button and default_to_trdx buttons
''
''  Pavithra D      19-Jan-2021     Removed GetAgeRatedDtlsCount() and implemented the multiple address changes
''
'' Roselin Monica J 05-Jan-2024     To pass the billhdrid in Trial_Bill_Delete for excel function.
'================================================================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class Bill_TrailBill
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim grp_id, RevisedFor As String
    Dim Report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        If rtbBillYear.Text = "" Then
            rtbBillYear.Text = Date.Now.Year
        End If
        If rtbBillMnth.Text = "" Then
            rtbBillMnth.Text = Format(DateTime.Now, "MM")
        End If
        rcbGroup.Focus()
        rbView.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function Trial_bill_insert(ByVal p_grp_id As Int32, ByVal p_rep_loc_id As Int32, ByVal p_month As String, ByVal p_year As String) As String
        Dim ValUpdateResult As String = ""
        Dim ErrMsg As OracleParameter
        Dim BillFormat As OracleParameter
        Dim l_Sqlconnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim BillHeader As OracleParameter
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("username") Is Nothing Then
            ValUpdateResult = "Session Expired"
            Return ValUpdateResult
        End If

        Try
            Dim TrialBill As String = " DECLARE " &
                                                  "  l_bill_start_date 	    DATE ; " &
                                                  "  l_bill_end_date 	    DATE ; " &
                                                  "  l_temp_bil_hdr_id      NUMBER          :=  0; " &
                                                  "  l_bill_format          VARCHAR2(20)    := 'PORTRAIT';" &
                                       " BEGIN " &
                                                   "  /* Get the Bill Period Start Date */ " &
                                                  " l_bill_start_date := TO_DATE(TO_CHAR(:P_MONTH) || '-01-' || TO_CHAR(:P_YEAR), 'MM-DD-RRRR');" &
                                                   "  /* Get the Bill Period End  Date */ " &
                                                  "  /* Assume: Its Monthly only for time being */ " &
                                                  " SELECT " &
                                                         " last_day(l_bill_start_date)" &
                                                  " INTO " &
                                                         " l_bill_end_date   " &
                                                  " FROM " &
                                                            " DUAL;  " &
                                                  "  /* Generate Bill for the selected Group/Rep Location */ " &
                                                  " bil_pkg.create_bill_trial ( " &
                                                         " ecs_pkg.const_yes " &
                                                          " , l_temp_bil_hdr_id " &
                                                          " , :P_GRP_ID " &
                                                          " , :P_REP_LOC_ID " &
                                                          " , l_bill_start_date  " &
                                                          " , l_bill_end_date " &
                                                  " );" &
                                             "  /* After Bill Generation, Refresh Bill Header/Details Block */ " &
                                             "  /* Get Report Orientation Format for this bill (Either Portrait/Landscape)   */ " &
                                                  " l_bill_format := bil_pkg.find_bill_format ( l_temp_bil_hdr_id, 'N' ); " &
                                                  " IF l_temp_bil_hdr_id IS NULL THEN " &
                                                       "  :P_MESSAGE := 'NO BILL INFO';" &
                                                       "  RETURN;" &
                                                  "  END IF;" &
                                             "  /* Move all the Bill related details into Trial Bill Related Tables */ " &
                                                  " INSERT INTO " &
                                                       "  trial_bill_hdrs (" &
                                                            " BIL_HDR_ID " &
                                                            " , BILL_NUM " &
                                                            " , BILL_DATE " &
                                                            " , INV_DATE " &
                                                            " , BIL_PERIOD_START_DATE " &
                                                            " , BIL_PERIOD_END_DATE " &
                                                            " , DESCRIPTION " &
                                                            " , VOID_REASON " &
                                                            " , MEMO " &
                                                            " , BIL_STA_ID" &
                                                            " , BIL_TYP_ID " &
                                                            " , REP_LOC_ID " &
                                                            " , ORG_ID " &
                                                            " , EXP_BCH_ID " &
                                                            " , CR_FOR_BIL_HDR_ID " &
                                                            " , CREATED_BY " &
                                                            " , CREATION_DATE " &
                                                            " , LAST_UPDATED_BY " &
                                                            " , LAST_UPDATE_DATE " &
                                                            " , GL_DATE " &
                                                            " , BALANCE_FORWARD_AMOUNT " &
                                                            " , BALANCE_FORWARD_DATE_FROM " &
                                                            " , BALANCE_FORWARD_DATE_UPTO " &
                                                            " , BALANCE_FORWARD_ADJ_AMT " &
                                                            " , BAL_FWD_CURR_MONTH_DAY " &
                                                       " ) " &
                                                       " SELECT " &
                                                               " BIL_HDR_ID  " &
                                                               " , BILL_NUM  " &
                                                               " , BILL_DATE " &
                                                               " , INV_DATE " &
                                                               " , BIL_PERIOD_START_DATE " &
                                                               " , BIL_PERIOD_END_DATE " &
                                                               " , DESCRIPTION " &
                                                               " , VOID_REASON " &
                                                               " , MEMO " &
                                                               " , BIL_STA_ID " &
                                                               " , BIL_TYP_ID " &
                                                               " , REP_LOC_ID " &
                                                               " , ORG_ID " &
                                                               " , EXP_BCH_ID " &
                                                               " , CR_FOR_BIL_HDR_ID " &
                                                               " , CREATED_BY " &
                                                               " , CREATION_DATE " &
                                                               " , LAST_UPDATED_BY " &
                                                               " , LAST_UPDATE_DATE " &
                                                               " , GL_DATE " &
                                                               " , BALANCE_FORWARD_AMOUNT " &
                                                               " , BALANCE_FORWARD_DATE_FROM " &
                                                               " , BALANCE_FORWARD_DATE_UPTO " &
                                                               " , BALANCE_FORWARD_ADJ_AMT " &
                                                               " , BAL_FWD_CURR_MONTH_DAY " &
                                               " FROM " &
                                                               " bill_hdrs " &
                                               " WHERE " &
                                                               " bil_hdr_id = l_temp_bil_hdr_id; " &
                                               " INSERT INTO " &
                                                               " trial_bill_details ( " &
                                                               "  BIL_DTL_ID " &
                                                               " , BIL_AMT  " &
                                                               " , BIL_BENEFIT_AMT   " &
                                                               " , BIL_PERIOD_START_DATE " &
                                                               " , BIL_PERIOD_END_DATE   " &
                                                               " , BIL_ADJUST_FLAG  " &
                                                               " , BIL_RECEIVABLE_FLAG   " &
                                                               " , PRT_CVG_ID " &
                                                               " , ORG_ID " &
                                                               " , FEE_TYP_ID " &
                                                               " , BIL_HDR_ID " &
                                                               " , PLN_ID " &
                                                               " , CR_FOR_BIL_DTL_ID " &
                                                               " , CREATED_BY " &
                                                               " , CREATION_DATE  " &
                                                               " , LAST_UPDATED_BY " &
                                                               " , LAST_UPDATE_DATE " &
                                                               " , COLLECT_CLM_RSV_FLAG " &
                                                               " , PRT_LOC_ID " &
                                                               " , CLAIM_RESERVE_FLAG " &
                                                               " , VOL_DEP_CVG_ID " &
                                                               " , PAYABLE_TO_CARRIER_FLAG   " &
                                                               " , VOLUME_COMPUTATION_METHOD   " &
                                                               " ) " &
                                                   " SELECT " &
                                                               "  BIL_DTL_ID " &
                                                               " , BIL_AMT " &
                                                               " , BIL_BENEFIT_AMT   " &
                                                               " , BIL_PERIOD_START_DATE   " &
                                                               " , BIL_PERIOD_END_DATE   " &
                                                               " , BIL_ADJUST_FLAG     " &
                                                               " , BIL_RECEIVABLE_FLAG " &
                                                               " , PRT_CVG_ID   " &
                                                               " , ORG_ID   " &
                                                               " , FEE_TYP_ID " &
                                                               " , BIL_HDR_ID " &
                                                               " , PLN_ID " &
                                                               " , CR_FOR_BIL_DTL_ID  " &
                                                               " , CREATED_BY " &
                                                               " , CREATION_DATE " &
                                                               " , LAST_UPDATED_BY " &
                                                               " , LAST_UPDATE_DATE " &
                                                               " , COLLECT_CLM_RSV_FLAG " &
                                                               " , PRT_LOC_ID " &
                                                               " , CLAIM_RESERVE_FLAG " &
                                                               " , VOL_DEP_CVG_ID " &
                                                               " , PAYABLE_TO_CARRIER_FLAG  " &
                                                               " , VOLUME_COMPUTATION_METHOD  " &
                                                 " FROM " &
                                                               " bill_details " &
                                                 "  WHERE  " &
                                                               " bil_hdr_id = l_temp_bil_hdr_id; " &
                                                 " INSERT INTO " &
                                                               " trial_bill_fee_captions " &
                                                               " SELECT * FROM bill_fee_captions WHERE bil_hdr_id = l_temp_bil_hdr_id;" &
                                                 " INSERT INTO " &
                                                            " trial_bill_activities ( " &
                                                            "  BIL_ACT_ID " &
                                                            " , ACTION " &
                                                            " , SCRIPT " &
                                                            " , PRINT_FLAG " &
                                                            " , ORG_ID " &
                                                            " , BIL_HDR_ID " &
                                                            " , CREATED_BY " &
                                                            " , CREATION_DATE " &
                                                            " , LAST_UPDATED_BY " &
                                                            " , LAST_UPDATE_DATE " &
                                                            " )" &
                                                " SELECT " &
                                                            " BIL_ACT_ID " &
                                                            " , ACTION " &
                                                            " , SCRIPT " &
                                                            " , PRINT_FLAG " &
                                                            " , ORG_ID " &
                                                            " , BIL_HDR_ID  " &
                                                            " , CREATED_BY " &
                                                            " , CREATION_DATE " &
                                                            " , LAST_UPDATED_BY " &
                                                            " , LAST_UPDATE_DATE " &
                                                " FROM " &
                                                            " bill_activities " &
                                                " WHERE" &
                                                            " bil_hdr_id = l_temp_bil_hdr_id;" &
                                                " INSERT INTO " &
                                                            " trial_bill_bal_fwd_details (" &
                                                            "  BIL_BAL_FWD_LIST_ID " &
                                                            " , BIL_HDR_ID " &
                                                            " , DOC_STATUS " &
                                                            " , DOC_TYPE " &
                                                            " , DOC_DATE " &
                                                            " , DOC_HDR_ID " &
                                                            " , BALANCE_AMOUNT " &
                                                            " , ORG_ID " &
                                                            " , CREATED_BY " &
                                                            " , CREATION_DATE " &
                                                            " , LAST_UPDATED_BY " &
                                                            " , LAST_UPDATE_DATE " &
                                                            " , DOC_NUM " &
                                                            " ) " &
                                                " SELECT  " &
                                                            " BIL_BAL_FWD_LIST_ID " &
                                                            " , BIL_HDR_ID " &
                                                            " , DOC_STATUS  " &
                                                            " , DOC_TYPE " &
                                                            " , DOC_DATE " &
                                                            " , DOC_HDR_ID  " &
                                                            " , BALANCE_AMOUNT " &
                                                            " , ORG_ID " &
                                                            " , CREATED_BY " &
                                                            " , CREATION_DATE " &
                                                            " , LAST_UPDATED_BY  " &
                                                            " , LAST_UPDATE_DATE " &
                                                            " , DOC_NUM " &
                                                    " FROM  " &
                                                            " bill_bal_fwd_amt_details " &
                                                    " WHERE " &
                                                            " bil_hdr_id = l_temp_bil_hdr_id;" &
                                               "  /* kksri added on 01/31/2014 - Begin */ " &
                                               "  /* Populate the Bill Detail Coverage Members Records (for Individual Rated Plans)     */ " &
                                                    " INSERT INTO" &
                                                            " trial_bill_dtl_cvg_members ( " &
                                                                        " bil_dtl_cvg_mem_id" &
                                                                        " , first_name " &
                                                                        " , last_name " &
                                                                        " , birth_date " &
                                                                        " , relationship " &
                                                                        " , smoker_flag  " &
                                                                        " , age_determination_date " &
                                                                        " , age " &
                                                                        " , amount " &
                                                                        " , pty_id " &
                                                                        " , bil_dtl_id " &
                                                                        " , org_id " &
                                                                        " , created_by " &
                                                                        " , creation_date " &
                                                                        " , last_updated_by " &
                                                                        ", last_update_date " &
                                                                    " )" &
                                                    " SELECT " &
                                                                        " bdcm.bil_dtl_cvg_mem_id " &
                                                                        " , bdcm.first_name  " &
                                                                        " , bdcm.last_name " &
                                                                        " , bdcm.birth_date  " &
                                                                        " , bdcm.relationship " &
                                                                        " , bdcm.smoker_flag " &
                                                                        " , bdcm.age_determination_date " &
                                                                        " , bdcm.age " &
                                                                        " , bdcm.amount " &
                                                                        " , bdcm.pty_id " &
                                                                        " , bdcm.bil_dtl_id " &
                                                                        " , bdcm.org_id " &
                                                                        " , bdcm.created_by " &
                                                                        " , bdcm.creation_date " &
                                                                        " , bdcm.last_updated_by " &
                                                                        " , bdcm.last_update_date " &
                                                    " FROM " &
                                                                    "  bill_details bd " &
                                                                    " , bill_dtl_cvg_members  bdcm   " &
                                                    "  WHERE " &
                                                                    " bd.bil_hdr_id = l_temp_bil_hdr_id " &
                                                                    "  AND bd.bil_dtl_id = bdcm.bil_dtl_id ; " &
                                                            "  /* kksri added on 01/31/2014 - End */ " &
                                                            " /*Delete the last generated Bill Details/Hdrs/Activities */" &
                                                                    " DELETE  bill_bal_fwd_amt_details    WHERE   bil_hdr_id = l_temp_bil_hdr_id;" &
                                                                    " DELETE  bill_fee_captions           WHERE   bil_hdr_id = l_temp_bil_hdr_id; " &
                                                                    " DELETE  bill_activities             WHERE   bil_hdr_id = l_temp_bil_hdr_id; " &
                                                                    " DELETE  bill_dtl_cvg_members        WHERE   bil_dtl_id IN ( SELECT bil_dtl_id FROM bill_details WHERE bil_hdr_id = l_temp_bil_hdr_id ); " &
                                                                    " DELETE  bill_dtl_cvg_members_jn     WHERE   bil_dtl_id IN ( SELECT bil_dtl_id FROM bill_details WHERE bil_hdr_id = l_temp_bil_hdr_id ); " &
                                                                    " DELETE  bill_details                WHERE   bil_hdr_id = l_temp_bil_hdr_id; " &
                                                                    " DELETE  bill_hdrs                   WHERE   bil_hdr_id = l_temp_bil_hdr_id; " &
                                                                    " /* Delete from Journal Table Also */" &
                                                                    " DELETE  bill_bal_fwd_amt_details_jn WHERE   bil_hdr_id = l_temp_bil_hdr_id; " &
                                                                    " DELETE  bill_fee_captions_jn        WHERE   bil_hdr_id = l_temp_bil_hdr_id; " &
                                                                    " DELETE  bill_activities_jn          WHERE   bil_hdr_id = l_temp_bil_hdr_id; " &
                                                                    " DELETE  bill_details_jn             WHERE   bil_hdr_id = l_temp_bil_hdr_id; " &
                                                                    " DELETE  bill_hdrs_jn                WHERE   bil_hdr_id = l_temp_bil_hdr_id; " &
                                                                    " COMMIT; " &
                                                                    " :P_TEMP_BIL_HDR_ID := l_temp_bil_hdr_id ;" &
                                                                    " :P_BILL_FORMAT := l_bill_format ; " &
                                                                   " :P_MESSAGE := 'SUCCESS' ; " &
                                                  " EXCEPTION " &
                                                                          " WHEN OTHERS THEN " &
                                                                         " :P_MESSAGE := 'CONTACT ADMINISTRATOR -' || SQLERRM ; " &
                                                                        " ROLLBACK ; " &
                                                                        " END ; "
            con.Open()
            cmd = New OracleCommand(TrialBill, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = p_grp_id
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number).Value = p_rep_loc_id
            cmd.Parameters.Add("P_MONTH", OracleType.VarChar).Value = p_month
            cmd.Parameters.Add("P_YEAR", OracleType.Number).Value = p_year
            BillHeader = New OracleParameter("P_TEMP_BIL_HDR_ID", OracleType.Char, 20)
            BillHeader.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(BillHeader)
            BillFormat = New OracleParameter("P_BILL_FORMAT", OracleType.Char, 40)
            BillFormat.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(BillFormat)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            BillHeader.Value = BillHeader.Value.ToString().Trim()
            BillFormat.Value = BillFormat.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                If ErrMsg.Value = "NO BILL INFO" Then
                    ValUpdateResult = "NO BILL INFO"
                Else
                    ValUpdateResult = ErrMsg.Value
                End If
            Else
                ValUpdateResult = String.Format("{0}|{1}|{2}|{3}", "BILL_FORMAT", BillFormat.Value, BillHeader.Value, ErrMsg.Value)
            End If

        Catch ex As Exception
            ValUpdateResult = ex.Message.Replace("""", "'")

        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return ValUpdateResult
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function Trial_bill_delete(ByVal BillHeaderId As String) As String
        Dim Result = "SUCCESS"
        Dim l_Sqlconnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("username") Is Nothing Then
            Result = "Session Expired"
            Return Result
        End If

        If BillHeaderId <> "" Then
            Try
                Dim Trial_cont As String = " BEGIN " &
                                                  "  /*  Delete the last generated Bill Details/Hdrs/Activities  */ " &
                                                  " DELETE  trial_bill_cobra_reimb      WHERE bil_hdr_id = " & BillHeaderId & ";" &
                                                  " DELETE  trial_bill_bal_fwd_details  WHERE bil_hdr_id = " & BillHeaderId & ";" &
                                                  " DELETE  trial_bill_fee_captions     WHERE bil_hdr_id = " & BillHeaderId & ";" &
                                                  " DELETE  trial_bill_activities       WHERE bil_hdr_id = " & BillHeaderId & ";" &
                                                  " DELETE  trial_bill_dtl_cvg_members  WHERE bil_dtl_id IN ( SELECT bil_dtl_id FROM trial_bill_details WHERE bil_hdr_id = " & BillHeaderId & " );   /* kksri added on 01/31/20148 */  " &
                                                  " DELETE  trial_bill_details          WHERE bil_hdr_id = " & BillHeaderId & ";" &
                                                  " DELETE  trial_bill_hdrs             WHERE bil_hdr_id = " & BillHeaderId & ";" &
                                   " commit; " &
                                   " END ;"
                con.Open()
                cmd = New OracleCommand(Trial_cont, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.ExecuteNonQuery()
            Catch ex As Exception
                Result = ex.Message.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return Result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunTrialBillReport(ByVal paramlist As String, ByVal reportName As String, ByVal destFormat As String) As String
        Dim result As String = ""
        Dim trdxParam As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        Dim OutFileName As String = ""

        For i As Integer = 0 To paramlist.Split("^").Length - 1
            If result = "" Then
                trdxParam = paramlist.Split("^")(i)
                OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportName, trdxParam, destFormat)
                result = OutFileName.Split("|")(1)
            Else
                trdxParam = paramlist.Split("^")(i)
                OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportName, trdxParam, destFormat)
                result = result + "|" + OutFileName.Split("|")(1)
            End If
        Next

        If result.Contains("|") Then
            result = ReportsWSObj.GetPDFAttachments(result, HttpContext.Current.Session("blob_dir"), "BillingStatementSummaryTrial")
        End If

        result = "SUCCESS|" + result
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBillRepLocId(ByVal bil_hdr_id As String, ByVal census_breakup_flag As String) As String
        Dim cmd As New OracleCommand
        Dim QueryTrialBill As String
        Dim rec_count As Integer
        Dim msg As OracleParameter
        Dim l_count As OracleParameter
        Dim count As String = ""
        Dim l_sqlConnStr As New ConnString
        Dim ParamList As OracleParameter
        Dim detailRslt As String = ""
        Dim addList As String = ""
        Dim Result As String = ""

        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        ''To get BillingStatementSummaryTrial report address
        Try
            con.Open()
            cmd = New OracleCommand("TELERIK_REP_PKG.GET_REP_LOC_ADD_LIST", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            ParamList = New OracleParameter()
            ParamList.Direction = ParameterDirection.ReturnValue
            ParamList.OracleType = OracleType.Clob
            cmd.Parameters.Add(ParamList)
            cmd.Parameters.Add("P_BIL_HDR_ID", OracleType.Number, 10).Value = bil_hdr_id
            cmd.Parameters.Add("P_BILL_TYPE", OracleType.VarChar, 10).Value = "TRIAL"
            cmd.ExecuteNonQuery()

            If cmd.Parameters(0).Value.ToString() <> "" Then
                addList = DirectCast(cmd.Parameters(0).Value, OracleLob).Value.ToString().Trim()
            End If

        Catch ex As Exception
            addList = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        'To get count
        QueryTrialBill = " SELECT " &
                        " COUNT(*) " &
                    " FROM " &
                        " trial_bill_details tbd " &
                    " WHERE " &
                        " tbd.bil_hdr_id = '" & bil_hdr_id & "' " &
                        " AND tbd.prt_loc_id IS NOT NULL " &
                        " AND (tbd.bil_amt <> 0 OR tbd.bil_benefit_amt <> 0) "

        con.Open()
        cmd = New OracleCommand(QueryTrialBill, con)
        rec_count = cmd.ExecuteScalar
        con.Close()
        If rec_count > 0 Then
            ''To get BillingStatementDetails report paramlist
            Try
                con.Open()
                cmd = New OracleCommand("TELERIK_REP_PKG.GET_EMP_CEN_REP_LOC", con)
                cmd.CommandType = Data.CommandType.StoredProcedure

                ParamList = New OracleParameter()
                ParamList.Direction = ParameterDirection.ReturnValue
                ParamList.OracleType = OracleType.Clob
                cmd.Parameters.Add(ParamList)
                cmd.Parameters.Add("P_BILL_TYPE", OracleType.VarChar, 10).Value = "TRIAL"
                cmd.Parameters.Add("P_BIL_HDR_ID", OracleType.Number, 10).Value = bil_hdr_id
                cmd.Parameters.Add("P_CENSUS_BREAKUP", OracleType.VarChar, 1).Value = census_breakup_flag
                cmd.ExecuteNonQuery()

                If cmd.Parameters(0).Value.ToString() <> "" Then
                    detailRslt = DirectCast(cmd.Parameters(0).Value, OracleLob).Value.ToString().Trim()
                End If


            Catch ex As Exception
                detailRslt = "ERROR|" + ex.Message.ToString.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            'Else
            '    detailRslt = "+P_BIL_HDR_ID=0+P_CENSUS_BREAKUP=0"
        End If



        '' To get BillingStatementBalFwdDetailsTrial report count
        Try
            Dim query As String = " BEGIN " &
                                          " SELECT " &
                                                        " COUNT(*) " &
                                                  " INTO :P_COUNT " &
                                                  " FROM " &
                                                         " trial_bill_hdrs                      bh " &
                                                         " Join trial_bill_details			    bd	    ON	( bh.bil_hdr_id = bd.bil_hdr_id ) " &
                                                         " Join fee_types				        ft	    ON	( bd.fee_typ_id = ft.fee_typ_id And ft.apply_per = 'M' )	 " &
                                                         " Join trial_bill_dtl_cvg_members		bdcm	ON	( bd.bil_dtl_id = bdcm.bil_dtl_id ) " &
                                                         " Left Join plan_participant_coverages	ppc	    ON	( bd.prt_cvg_id = ppc.prt_cvg_id ) " &
                                                         " Left Join plan_participants		    pp	    ON	( ppc.pln_prt_id = pp.pln_prt_id ) " &
                                                         " Left Join group_insured			    gi	    ON	( pp.grp_ins_id = gi.grp_ins_id ) " &
                                                         " Left Join parties			        p	    ON	( gi.pty_id = p.pty_id ) " &
                                                         " Left Join reporting_locations		rl	    ON	( NVL( gi.pay_rep_loc_id, bh.rep_loc_id ) = rl.rep_loc_id ) " &
                                                    " WHERE " &
                                                        " bh.bil_hdr_id = : P_BIL_HDR_ID ; " &
                                                    " :P_MESSAGE := 'SUCCESS' ; " &
                                            " EXCEPTION " &
                                                    " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := SQLERRM ; " &
                                            " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BIL_HDR_ID", OracleType.Number, 10).Value = bil_hdr_id

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)

            l_count = New OracleParameter("P_COUNT", OracleType.Char, 20)
            l_count.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_count)

            cmd.ExecuteNonQuery()
            msg.Value = msg.Value.ToString().Trim()
            l_count.Value = l_count.Value.ToString().Trim()

            If msg.Value <> "SUCCESS" Then
                count = msg.Value.ToString.Replace("""", "'")
            Else
                count = l_count.Value
            End If
        Catch ex As Exception
            Result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Result = bil_hdr_id + "^" + addList + "^" + detailRslt + "^" + count
        Return Result
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
