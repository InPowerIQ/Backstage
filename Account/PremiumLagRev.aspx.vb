'================================================================================================================================
' Purpose : Report for Premium Reverse/Lag.

'   Who             When           What
'' --------        -------        -------
''  Karthik        19-Dec-15       Intial
''
''  Nandhinidevi   14-sep-2016     Added a Ajax Loading Panel and Revisit.
''
''  Monica V K     07-Aug-2020     Added CallTRDXStoredProcedure function to get Report OutfileName from 
''                                 Procedure for premium_lag_reserve report and removed rbGenReport (Generate Report) 
''                                 as per Jambu's instruction because only Excel report is used by User  
''
''  Vinoth S       09-Sep-2020     Rdf to trdx conversion and TRDX Report calling via new Webservice call -  PremiumArSummary Report. 
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services

Partial Class Account_PremiumLagRev
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbTreaties As RadComboBox = TryCast(ucTreaties.FindControl("rcbTreaties"), RadComboBox)
        rcbTreaties.TabIndex = 1
        rcbTreaties.OnClientSelectedIndexChanged = "rcbTreaties_OnClientSelectedIndexChanged"
        rcbTreaties.OnClientBlur = "rcbTreaties_OnClientBlur"
        rcbTreaties.Width = 250
        Dim rcbFromGroup As RadComboBox = TryCast(ucFromGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbFromGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbFromGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        rcbFromGroup.TabIndex = 2
        Dim rcbToGroup As RadComboBox = TryCast(ucToGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbToGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbToGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        rcbToGroup.TabIndex = 3
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~\wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        rbGenExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    ''Added by Monica V K on 10-Aug-2020 for get Report OutfileName via procedure
    <WebMethod(EnableSession:=True)>
    Public Shared Function CallTRDXStoredProcedure(ByVal repType As String, ByVal treatyId As String, ByVal rcbFromGroup As String, ByVal rcbToGroup As String,
                                                   ByVal p_ernd_from_date As String, ByVal p_ernd_to_date As String, ByVal p_rec_from_date As String,
                                                   ByVal p_rec_to_date As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        Dim p_sql_query As String = ""
        Dim retVal As String = ""
        Dim destination_file_name, message As New OracleParameter
        Dim l_where As String = ""
        Dim l_whereQuery As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        If treatyId <> "" Then
            l_whereQuery = "AND t.try_id = " & treatyId
        Else
            treatyId = "NULL"
        End If

        If rcbFromGroup <> "" And rcbToGroup <> "" Then
            l_where = l_where + " AND g.grp_num BETWEEN '" & rcbFromGroup & "' AND '" & rcbToGroup & "'"
        ElseIf rcbFromGroup <> "" Then
            l_where = l_where + " AND g.grp_num >= '" & rcbFromGroup & "'"
        ElseIf rcbToGroup <> "" Then
            l_where = l_where + " AND g.grp_num <= '" & rcbToGroup & "'"
        End If

        If p_ernd_from_date <> "" And p_ernd_to_date <> "" Then
            l_where = l_where + " AND bh.bill_date BETWEEN '" & p_ernd_from_date & "' AND '" & p_ernd_to_date & "'"
        ElseIf p_ernd_from_date <> "" Then
            l_where = l_where + " AND bh.bill_date >= '" & p_ernd_from_date & "'"
        ElseIf p_ernd_to_date <> "" Then
            l_where = l_where + " AND bh.bill_date <= '" & p_ernd_to_date & "'"
        End If

        If repType = "LAG" Then
            If p_rec_from_date <> "" And p_rec_to_date <> "" Then
                l_where = l_where + " AND rb.rec_bch_date BETWEEN '" & p_rec_from_date & "' AND '" & p_rec_to_date & "'"
            ElseIf p_rec_from_date <> "" Then
                l_where = l_where + " AND rb.rec_bch_date >= '" & p_rec_from_date & "'"
            ElseIf p_rec_to_date <> "" Then
                l_where = l_where + " AND rb.rec_bch_date <= '" & p_rec_to_date & "'"
            End If
        End If

        Try
            If repType = "LAG" Then
                p_sql_query = " SELECT " &
                                    " treaty_desc						                            ""Treaty Name"" " &
                                    " , grp_num						                                ""Group Number"" " &
                                    " , TO_CHAR(earned_date, 'MM-dd-YYYY')                          ""Earned Date"" " &
                                    " , TO_CHAR(receipt_date, 'MM-dd-YYYY')    	                    ""Received Date"" " &
                                    " , SUM(bill_receipt_amount)				                    ""Received Amount"" " &
                              " FROM " &
                              " ( " &
                                    " SELECT " &
                                        " t.description					                        treaty_desc " &
                                        " , g.grp_num					                        grp_num	" &
                                        " , DECODE(bh_orig.bill_date, " &
                                                " NULL, DECODE(bh.bil_typ_id " &
                                                            " , bil_pkg.get_bil_typ_id('DEBIT') " &
                                                            " , bh.bil_period_start_date " &
                                                            " , bh.bill_date) " &
                                                " , bh_orig.bill_date) 			                earned_date " &
                                        " , rb.rec_bch_date				                        receipt_date " &
                                        " , SUM(ba.amount)				                        bill_receipt_amount " &
                                    "FROM" &
                                        " bill_hdrs 			        bh " &
                                        " , reporting_locations 		rl " &
                                        " , groups 			            g " &
                                        " , bill_details 			    bd " &
                                        " , plan_fund_allocations		pfa " &
                                        " , treaties			        t " &
                                        " , treaty_fee_types 		    tft " &
                                        " , bill_applications 		    ba " &
                                        " , receipt_hdrs 			    rh " &
                                        " , receipt_batches 		    rb " &
                                        " , bill_hdrs			        bh_orig	" &
                                        " , plans				        pln " &
                                        " , plan_funding_types		    pft " &
                                    "WHERE" &
                                        " bh.bil_sta_id = bil_pkg.get_bil_sta_appr_id " &
                                        " AND bh.rep_loc_id = rl.rep_loc_id " &
                                        " AND bh.cr_for_bil_hdr_id = bh_orig.bil_hdr_id (+) " &
                                        " AND rl.grp_id = g.grp_id " &
                                        " AND bh.bil_hdr_id = bd.bil_hdr_id " &
                                        " AND bd.bil_receivable_flag = 'Y' " &
                                        " AND bd.pln_id = pfa.pln_id " &
                                        " AND pfa.fnd_all_type = 'TRY ALL' " &
                                        " AND pfa.try_id = t.try_id " &
                                        " AND pln.pln_id = bd.pln_id " &
                                        " AND pft.pln_fnd_id = pln.pln_fnd_id " &
                                        " AND DECODE(pft.pln_fnd_typ_code, 'FULL-INS', " &
                                                " DECODE(bh_orig.bill_date, " &
                                                        " NULL, DECODE(bh.bil_typ_id " &
                                                                " , bil_pkg.get_bil_typ_id('DEBIT') " &
                                                                " , bh.bil_period_start_date " &
                                                                " , bh.bill_date) " &
                                                        " , bh_orig.bill_date) " &
                                                ", pln.effective_date) BETWEEN t.effective_date AND t.termination_date" &
                                        " AND t.try_id = tft.try_id " &
                                        " AND bd.fee_typ_id = tft.fee_typ_id " &
                                        " AND bd.bil_dtl_id = ba.bil_dtl_id " &
                                        " AND ba.rec_hdr_id = rh.rec_hdr_id " &
                                        " AND rh.rec_bch_id = rb.rec_bch_id " &
                                        l_whereQuery &
                                        l_where &
                                    " GROUP BY " &
                                        " t.description	" &
                                        " , g.grp_num " &
                                        " , DECODE(bh_orig.bill_date, " &
                                                " NULL, DECODE(bh.bil_typ_id " &
                                                        " , bil_pkg.get_bil_typ_id('DEBIT') " &
                                                        " , bh.bil_period_start_date " &
                                                        " , bh.bill_date) " &
                                                ", bh_orig.bill_date) " &
                                        " , rb.rec_bch_date " &
                                    " UNION ALL " &
                                    " SELECT " &
                                        " NULL						                            treaty_desc " &
                                        " , g.grp_num					                        grp_num	" &
                                        " , bh.bill_date					                    earned_date " &
                                        " , rb.rec_bch_date				                        receipt_date " &
                                        " , SUM(ba.amount)				                        bill_receipt_amount " &
                                    " FROM " &
                                        " bill_hdrs 			    bh " &
                                        " , reporting_locations 	rl " &
                                        " , groups 			        g " &
                                        " , bill_details 			bd " &
                                        " , bill_applications 		ba " &
                                        " , receipt_hdrs 			rh " &
                                        " , receipt_batches 		rb " &
                                    " WHERE " &
                                        " bh.bil_sta_id = bil_pkg.get_bil_sta_appr_id " &
                                        " AND bh.rep_loc_id = rl.rep_loc_id " &
                                        " AND rl.grp_id = g.grp_id " &
                                        " AND bh.bil_hdr_id = bd.bil_hdr_id " &
                                        " AND bd.bil_receivable_flag = 'Y' " &
                                        " AND NOT EXISTS (SELECT 1 FROM plan_fund_allocations WHERE pln_id = bd.pln_id AND fnd_all_type = 'TRY ALL') " &
                                        " AND " & treatyId & " IS NULL " &
                                        " AND bd.bil_dtl_id = ba.bil_dtl_id " &
                                        " AND ba.rec_hdr_id = rh.rec_hdr_id " &
                                        " AND rh.rec_bch_id = rb.rec_bch_id " &
                                        l_where &
                                    " GROUP BY " &
                                        " g.grp_num	" &
                                        " , bh.bill_date " &
                                        " , rb.rec_bch_date	" &
                            " ) " &
                            " GROUP BY " &
                                 " treaty_desc " &
                                 " , grp_num " &
                                 " , TO_CHAR(earned_date, 'MM-dd-YYYY') " &
                                 " , TO_CHAR(receipt_date, 'MM-dd-YYYY') " &
                            " ORDER BY " &
                                 " treaty_desc " &
                                 " , grp_num " &
                                 " , TO_CHAR(earned_date, 'MM-dd-YYYY') " &
                                 " , TO_CHAR(receipt_date, 'MM-dd-YYYY') "

            ElseIf repType = "RESERVE" Then
                p_sql_query = " SELECT " &
                                    " treaty_desc									                                ""Treaty Name"" " &
                                    " , grp_num									                                    ""Group Number"" " &
                                    " , TO_CHAR(earned_date, 'MM-dd-YYYY') 			                                ""Earned Date"" " &
                                    " , bill_amount         						                                ""Bill Amount"" " &
                              " FROM " &
                              " ( " &
                                    " SELECT " &
                                            " t.description                                                         treaty_desc " &
                                            " , g.grp_num							                                grp_num " &
                                            " , DECODE(bh_orig.bill_date, " &
                                                    " NULL, DECODE(bh.bil_typ_id " &
                                                        " , bil_pkg.get_bil_typ_id('DEBIT') " &
                                                        " , bh.bil_period_start_date " &
                                                        " , bh.bill_date) " &
                                                    " , bh_orig.bill_date) 						                    earned_date " &
                                            " , SUM(bd.bil_amt - NVL(bil_pkg.bil_dtl_recvd_amt(bd.bil_dtl_id),0))	bill_amount " &
                                    " FROM " &
                                            " bill_hdrs 			        bh " &
                                            " , reporting_locations 		rl " &
                                            " , groups 			            g " &
                                            " , bill_details 			    bd " &
                                            " , plan_fund_allocations		pfa " &
                                            " , treaties			        t " &
                                            " , treaty_fee_types 		    tft " &
                                            " , bill_hdrs			        bh_orig " &
                                            " , plans				        pln " &
                                            " , plan_funding_types		    pft " &
                                    " WHERE " &
                                            " bh.bil_sta_id = bil_pkg.get_bil_sta_appr_id " &
                                            " AND bh.rep_loc_id = rl.rep_loc_id " &
                                            " AND bh.cr_for_bil_hdr_id = bh_orig.bil_hdr_id (+) " &
                                            " AND rl.grp_id = g.grp_id " &
                                            " AND bh.bil_hdr_id = bd.bil_hdr_id " &
                                            " AND bd.bil_receivable_flag = 'Y' " &
                                            " AND bd.pln_id = pfa.pln_id " &
                                            " AND pfa.fnd_all_type = 'TRY ALL' " &
                                            " AND pfa.try_id = t.try_id " &
                                            " AND pln.pln_id = bd.pln_id " &
                                            " AND pft.pln_fnd_id = pln.pln_fnd_id " &
                                            " AND DECODE(pft.pln_fnd_typ_code, 'FULL-INS', " &
                                                    " DECODE(bh_orig.bill_date, " &
                                                            " NULL, DECODE(bh.bil_typ_id " &
                                                                    " , bil_pkg.get_bil_typ_id('DEBIT') " &
                                                                    " , bh.bil_period_start_date " &
                                                                    " , bh.bill_date) " &
                                                            " , bh_orig.bill_date) " &
                                                    " , pln.effective_date) BETWEEN t.effective_date AND t.termination_date " &
                                            " AND t.try_id = tft.try_id " &
                                            " AND bd.fee_typ_id = tft.fee_typ_id " &
                                            l_whereQuery &
                                            l_where &
                                    " GROUP BY " &
                                            " t.description " &
                                            " , g.grp_num " &
                                            " , DECODE(bh_orig.bill_date, " &
                                                    " NULL, DECODE(bh.bil_typ_id " &
                                                            " , bil_pkg.get_bil_typ_id('DEBIT') " &
                                                            " , bh.bil_period_start_date " &
                                                            " , bh.bill_date) " &
                                                    " , bh_orig.bill_date) " &
                                    " ) " &
                                    " WHERE " &
                                            " bill_amount <> 0 " &
                                    " ORDER BY " &
                                            " treaty_desc " &
                                            " , grp_num " &
                                            " , TO_CHAR(earned_date, 'MM-dd-YYYY') "

            ElseIf repType = "RESERVE_FEE" Then
                p_sql_query = " SELECT " &
                                    " treaty_desc		                				                            ""Treaty Name"" " &
                                    " , grp_num			                			                                ""Group Number"" " &
                                    " ,  TO_CHAR(earned_date, 'MM-dd-YYYY')			                                ""Earned Date"" " &
                                    " , fee_code                                 				                    ""Fee Code"" " &
                                    " , bill_amount		                				                            ""Bill Amount"" " &
                              " FROM " &
                              " ( " &
                                    " SELECT " &
                                            " t.description						                                    treaty_desc " &
                                            " , g.grp_num						                                    grp_num " &
                                            " , DECODE(bh_orig.bill_date, " &
                                                        " NULL, DECODE(bh.bil_typ_id " &
                                                                    " , bil_pkg.get_bil_typ_id('DEBIT') " &
                                                                    " , bh.bil_period_start_date " &
                                                                    " , bh.bill_date) " &
                                                        " , bh_orig.bill_date) 				                        earned_date " &
                                            " , ft.fee_code                                                         fee_code " &
                                            " , SUM(bd.bil_amt - NVL(bil_pkg.bil_dtl_recvd_amt(bd.bil_dtl_id),0))	bill_amount " &
                                    " FROM " &
                                            " bill_hdrs 			    bh " &
                                            " , reporting_locations 	rl " &
                                            " , groups 			        g " &
                                            " , bill_details 			bd " &
                                            " , plan_fund_allocations	pfa " &
                                            " , treaties			    t " &
                                            " , treaty_fee_types 		tft " &
                                            " , fee_types               ft " &
                                            " , bill_hdrs			    bh_orig " &
                                            " , plans				    pln " &
                                            " , plan_funding_types		pft " &
                                    " WHERE " &
                                            " bh.bil_sta_id = bil_pkg.get_bil_sta_appr_id " &
                                            " AND bh.rep_loc_id = rl.rep_loc_id " &
                                            " AND bh.cr_for_bil_hdr_id = bh_orig.bil_hdr_id (+) " &
                                            " AND rl.grp_id = g.grp_id " &
                                            " AND bh.bil_hdr_id = bd.bil_hdr_id " &
                                            " AND bd.bil_receivable_flag = 'Y' " &
                                            " AND bd.pln_id = pfa.pln_id " &
                                            " AND pfa.fnd_all_type = 'TRY ALL' " &
                                            " AND pfa.try_id = t.try_id " &
                                            " AND pln.pln_id = bd.pln_id " &
                                            " AND pft.pln_fnd_id = pln.pln_fnd_id " &
                                            " AND DECODE(pft.pln_fnd_typ_code, 'FULL-INS', " &
                                                    " DECODE(bh_orig.bill_date, " &
                                                            " NULL, DECODE(bh.bil_typ_id " &
                                                                    " , bil_pkg.get_bil_typ_id('DEBIT') " &
                                                                    " , bh.bil_period_start_date " &
                                                                    " , bh.bill_date) " &
                                                            " , bh_orig.bill_date) " &
                                                    " , pln.effective_date) BETWEEN t.effective_date AND t.termination_date " &
                                            " AND t.try_id = tft.try_id " &
                                            " AND bd.fee_typ_id = tft.fee_typ_id " &
                                            " AND bd.fee_typ_id = ft.fee_typ_id " &
                                            l_whereQuery &
                                            l_where &
                                    " GROUP BY " &
                                            " t.description " &
                                            " , g.grp_num " &
                                            " , DECODE(bh_orig.bill_date, " &
                                                    " NULL, DECODE(bh.bil_typ_id " &
                                                            " , bil_pkg.get_bil_typ_id('DEBIT') " &
                                                            " , bh.bil_period_start_date " &
                                                            " , bh.bill_date) " &
                                                    " , bh_orig.bill_date) " &
                                            " , ft.fee_code " &
                                    " UNION ALL " &
                                    " SELECT " &
                                            " t.description						                                    treaty_desc " &
                                            " , g.grp_num						                                    grp_num " &
                                            " , DECODE(bh_orig.bill_date, " &
                                                    " NULL, DECODE(bh.bil_typ_id " &
                                                            " , bil_pkg.get_bil_typ_id('DEBIT') " &
                                                            " , bh.bil_period_start_date " &
                                                            " , bh.bill_date) " &
                                                    " , bh_orig.bill_date) 				                            earned_date " &
                                            " , ft.fee_code || '( EDH FEE )'                                        fee_code " &
                                            " , SUM(bd.bil_amt - NVL(bil_pkg.bil_dtl_recvd_amt(bd.bil_dtl_id),0))   bill_amount " &
                                    " FROM " &
                                            " bill_hdrs 			    bh " &
                                            " , reporting_locations 	rl " &
                                            " , groups 			        g " &
                                            " , bill_details 			bd " &
                                            " , plan_fund_allocations	pfa " &
                                            " , treaties			    t " &
                                            " , fee_types               ft " &
                                            " , bill_hdrs			    bh_orig " &
                                            " , plans				    pln " &
                                            " , plan_funding_types		pft " &
                                    " WHERE " &
                                            " bh.bil_sta_id = bil_pkg.get_bil_sta_appr_id " &
                                            " AND bh.rep_loc_id = rl.rep_loc_id " &
                                            " AND bh.cr_for_bil_hdr_id = bh_orig.bil_hdr_id (+) " &
                                            " AND rl.grp_id = g.grp_id " &
                                            " AND bh.bil_hdr_id = bd.bil_hdr_id " &
                                            " AND bd.bil_receivable_flag = 'Y' " &
                                            " AND bd.pln_id = pfa.pln_id " &
                                            " AND pfa.fnd_all_type = 'TRY ALL' " &
                                            " AND pfa.try_id = t.try_id " &
                                            " AND pln.pln_id = bd.pln_id " &
                                            " AND pft.pln_fnd_id = pln.pln_fnd_id " &
                                            " AND DECODE(pft.pln_fnd_typ_code, 'FULL-INS', " &
                                                    " DECODE(bh_orig.bill_date, " &
                                                            " NULL, DECODE(bh.bil_typ_id " &
                                                                    " , bil_pkg.get_bil_typ_id('DEBIT') " &
                                                                    " , bh.bil_period_start_date " &
                                                                    " , bh.bill_date) " &
                                                            " , bh_orig.bill_date) " &
                                                    " , pln.effective_date) BETWEEN t.effective_date AND t.termination_date " &
                                            " AND NOT EXISTS ( SELECT 1 FROM treaty_fee_types WHERE fee_typ_id = bd.fee_typ_id AND try_id = t.try_id ) " &
                                            " AND bd.fee_typ_id = ft.fee_typ_id  " &
                                            l_whereQuery &
                                            l_where &
                                    " GROUP BY " &
                                            " t.description " &
                                            " , g.grp_num " &
                                            " , DECODE(bh_orig.bill_date, " &
                                                    " NULL, DECODE(bh.bil_typ_id " &
                                                            " , bil_pkg.get_bil_typ_id('DEBIT') " &
                                                            " , bh.bil_period_start_date " &
                                                            " , bh.bill_date) " &
                                                    " , bh_orig.bill_date) " &
                                            " , ft.fee_code " &
                               " ) " &
                               " WHERE " &
                                    " bill_amount <> 0 " &
                               " ORDER BY " &
                                    " treaty_desc " &
                                    " , grp_num " &
                                    " ,  TO_CHAR(earned_date, 'MM-dd-YYYY') "

            End If

            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 200).Value = "PremiumLagReserve"
            cmd.Parameters.Add("P_SQL_QUERY", OracleType.Clob).Value = p_sql_query
            cmd.Parameters.Add("P_FILE_FORMAT", OracleType.VarChar, 20).Value = "XLS"
            cmd.Parameters.Add("P_RPT_SOURCE", OracleType.VarChar, 20).Value = "BS"
            destination_file_name = New OracleParameter("P_DES_FILE_NAME", OracleType.Char, 200)
            destination_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(destination_file_name)
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            destination_file_name.Value = destination_file_name.Value.ToString().Trim()
            If message.Value <> "SUCCESS" Then
                retVal = message.Value
            Else
                retVal = message.Value + "|" + destination_file_name.Value
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return retVal
    End Function

    ' Added by Vinoth S on 09-Sep-20 for Rdf to Trdx conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function PremiumArSummary(ByVal trdxParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        ReportsWSObj.Timeout = "600000"
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "PremiumArSummary", trdxParamList, "xlsx")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
