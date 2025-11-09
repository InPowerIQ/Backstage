'================================================================================================================================
' Purpose : To Set up billing for group.

'   Who             When            What
''  --------        -------         -------
''  Jeyashree       11-Aug-15       Intial
''  Uma             09-Oct-15       Entity datasource assigned in tabclick
''  Uma             03-Nov-15       Filter Change
''  Manimaran       20-Nov-15       To fix Filter Problem
''  Santhi          20-Sep-16       Revisit
''  Santhi          16-Dec-16       Changed Caption 'Add Made of Fee Type' into 'Add Fee Type'
''  Santhi          19-Apr-17       Set Default Value for Billing Info Tab.
''  Santhi          20-Apr-17       Clear the hfRteID in lnkPlnRteAddBtn_OnClientClick event.
''  Santhi          04-May-17       Added alert message for Add Rate button, if Plan Billing Info or Fee Types are missed.
''  M.UshaNandhini  23-Mar-17       Implemented BatchEdit ,F3,F4 and F6 Option in  Fee Types, Rates, Coverage and Plan Fee Captions Tab 
''  M.Ushanandhini  26-May-17       Replace , with "" in amount column for Rates Tab 
''  M.Ushanandhini  13-July-17      Implemented templob variable to pass clob parameter
''  M.Ushanandhini  19-July-17      To implement up,down arrow PageDown and PageUp in rgPlanRates Grid
''  M.Ushanandhini  07-Aug-17       To implement row opening while using up and down arrow keys.
''  M.Ushanandhini  26-Sep-17       To change the XML formation
''  M.Ushanandhini  01-Dec-17       Close the Batch edit mode when clicking save changes
''  Santhi          14-Dec-17       Give Show Ajax in ibRateSaveChanges_OnClientClick and hide ajax in ManagePlanRateSummationXMLSuccess Events
''  Jusmitha.K      19-Feb-18       Restrict the focus on address bar while using F4 in rgPlanRates.
''  Jusmitha.K      28-Feb-18       Changed the default pagesize as 50 in rgPlan,and removed the collapse for rates tab.
''  Sruthi G        07-May-18       Implemented F10 option for Rates and Coverages tab 
''  Saranya. A      13-Jul-18       Hide Ajax after alter shows in ManagePlanFeeTypeXMLSuccess and ibFeeTypeSaveChanges_OnClientClick function
''  Santhi          18-Dec-18     Hide Copy Plan Button.
''  Santhi          19-Dec-18       Restrict group dropdown opening if grid has any changes.
''  Santhi          12-Jun-19       Passed benefit_amt correctly if Income/Volume column value changed in rgPlanRates_OnBatchEditCellValueChanged Event.
''  Sangeetha M     01-Apr-2020     Change the datatype of oracleparameter from 'varchar' into 'char'. Double the Char size
''                                   , to fix the issue - Cut off varchar output oracle parameter in odac 12.2.
'' ================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Bill_SetupBilling
    Inherits System.Web.UI.Page


    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If Request("Context") = "View" Then
            rgPlnCvgCaptions.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgPlnCvgCaptions.MasterTableView.Columns.FindByUniqueName("DeleteColumn").Visible = False
            rgPlnFeeCaption.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgPlnFeeCaption.MasterTableView.Columns.FindByUniqueName("DeleteColumn").Visible = False
            rgPlanFeeTypes.MasterTableView.Columns.FindByUniqueName("DeleteColumn").Visible = False
            rgPlanRateSummation.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            rgPlanRates.MasterTableView.Columns.FindByUniqueName("DeleteColumn").Visible = False
            hfBillView.Value = Request("Context")
            rgPlanFeeTypes.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            rgPlanRateSummation.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            rgPlanRates.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            imgBtnSave.Visible = False
            imgBtnCancel.Visible = False
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManagePlanFeeTypeXML(ByVal PlanFeeTypeXML As String) As String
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
            Dim tempbuf As Byte() = encoding.GetBytes(PlanFeeTypeXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()
            Dim query As String = " DECLARE" & _
                                            " l_clob               CLOB ; " & _
                                          " BEGIN " & _
                                          "   DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ; " & _
                                            "   l_clob := :P_PLN_FEE_TYPE_XML ; " & _
                                                     " FOR rec IN " & _
                                                     " ( " & _
                                                        " SELECT " & _
                                                            " TRIM(EXTRACTVALUE(VALUE(X),'pft_rec/mode'))				                                 rec_mode" & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pft_rec/pln_fee_id'))		                                 pln_fee_id " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pft_rec/fee_typ_id'))			                             fee_typ_id " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pft_rec/pln_id'))			                                 pln_id " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pft_rec/recv_flag'))			                             receivable_flag " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pft_rec/coll_clm_rev_flag'))			                     collect_clm_rsv_flag " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pft_rec/clm_revs_flag'))			                         claim_reserve_flag " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pft_rec/pay_to_car_flag'))			                         payable_to_carrier_flag " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pft_rec/exclude_cobra_participant_flag'))			         exclude_cobra_participant_flag " & _
                                                        " FROM " & _
                                                            " TABLE(XMLSequence(XMLTYPE(l_clob).extract('/pft_recs/pft_rec'))) X " & _
                                                  " ) " & _
                                               " LOOP " & _
                                                   " IF rec.rec_mode = 'INSERT' THEN " & _
                                                          " INSERT INTO " & _
                                                              " plan_fee_types " & _
                                                                  " ( " & _
                                                                      "  fee_typ_id " & _
                                                                      " , pln_id " & _
                                                                      " , receivable_flag " & _
                                                                      " , collect_clm_rsv_flag " & _
                                                                      " , claim_reserve_flag " & _
                                                                      " , payable_to_carrier_flag " & _
                                                                      " , exclude_cobra_participant_flag  " & _
                                                                      " , pln_fee_id " & _
                                                                  " ) " & _
                                                            " VALUES ( " & _
                                                                      " rec.fee_typ_id " & _
                                                                      " , rec.pln_id " & _
                                                                      " , rec.receivable_flag " & _
                                                                      " , rec.collect_clm_rsv_flag " & _
                                                                      " , rec.claim_reserve_flag " & _
                                                                      " , rec.payable_to_carrier_flag " & _
                                                                      " , rec.exclude_cobra_participant_flag " & _
                                                                      " , rec.pln_fee_id " & _
                                                                   " ) ; " & _
                                           " ELSIF rec.rec_mode = 'UPDATE' THEN " & _
                                                          " UPDATE " & _
                                                                  " plan_fee_types  " & _
                                                          " SET " & _
                                                                  " receivable_flag = rec.receivable_flag " & _
                                                                  " , collect_clm_rsv_flag = rec.collect_clm_rsv_flag " & _
                                                                  " , claim_reserve_flag = rec.claim_reserve_flag " & _
                                                                   " , payable_to_carrier_flag = rec.payable_to_carrier_flag " & _
                                                                    " , exclude_cobra_participant_flag = rec.exclude_cobra_participant_flag " & _
                                                         " WHERE " & _
                                                                " pln_fee_id = rec.pln_fee_id ; " & _
                                           "ELSIF rec.rec_mode = 'DELETE' THEN " & _
                                               " DELETE FROM plan_fee_types WHERE pln_fee_id = rec.pln_fee_id ; " & _
                                           " END IF ; " & _
                                     " END LOOP ; " & _
                                 " :P_MESSAGE := 'SUCCESS' ; " & _
                             " EXCEPTION " & _
                                 " WHEN OTHERS THEN " & _
                                 " :P_MESSAGE := 'ERROR IN PLAN_FEE_TYPES - '|| SQLERRM ; " & _
                             " ROLLBACK ; " & _
                             " END ; "



            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_FEE_TYPE_XML", OracleType.Clob).Value = templob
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManagePlanRateXML(ByVal PlanRateXML As String) As String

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
            Dim tempbuf As Byte() = encoding.GetBytes(PlanRateXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            Dim query As String = " DECLARE" & _
                                            " l_clob               CLOB ; " & _
                                            " l_err_point          NUMBER := 0 ; " & _
                                    " BEGIN " & _
                                            "   DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ; " & _
                                            " l_err_point := 1 ; " & _
                                            "   l_clob := :P_PLN_RATES_XML ; " & _
                                                     " FOR rec IN " & _
                                                     " ( " & _
                                                        " SELECT " & _
                                                            " TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/mode'))				                                 rec_mode" & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/pln_rte_id'))		                                 pln_rte_id " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/pln_bil_id'))			                             pln_bil_id " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/fee_typ_id'))			                             fee_typ_id " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/rep_loc_id'))			                             rep_loc_id " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/age_from'))			                                 age_from " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/age_to'))			                                 age_to " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/gender'))			                                 gender " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/coverage_amt'))			                              coverage_amt " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/effective_date'))                                	effective_date " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/termination_date'))                            	termination_date " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/smoker_flag'))                    			         smoker_flag " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/benefit_amt'))			                                 benefit_amt " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/income_percentage'))               		               	income_percentage " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/max_benefit_amt'))                      			    max_benefit_amt " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/min_benefit_amt'))                    		        min_benefit_amt " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/volume_computation_method'))		                        volume_computation_method " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/rounding_type'))			                                rounding_type " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/rounding_factor'))			                            rounding_factor " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/annual_salary_divide_factor'))                     		annual_salary_divide_factor " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/benefit_unit'))			                              benefit_unit " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/deductible_amount'))                            			  deductible_amount " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'pln_rec/salary_rounding_factor'))		                              salary_rounding_factor " & _
                                                        " FROM " & _
                                                            " TABLE(XMLSequence(XMLTYPE(l_clob).extract('/pln_recs/pln_rec'))) X " & _
                                                  " ) " & _
                                               " LOOP " & _
                                                   " l_err_point := 2 ; " & _
                                                   " IF rec.rec_mode = 'INSERT' THEN " & _
                                                          " INSERT INTO " & _
                                                              " plan_rates " & _
                                                                  " ( " & _
                                                                          "  pln_bil_id " & _
                                                                          " , fee_typ_id " & _
                                                                          " , rep_loc_id " & _
                                                                          " , age_from " & _
                                                                          " , age_to " & _
                                                                          " , gender " & _
                                                                          " , coverage_amt " & _
                                                                          " , effective_date " & _
                                                                          " , termination_date " & _
                                                                          " , smoker_flag " & _
                                                                          " , benefit_amt " & _
                                                                          " , income_percentage " & _
                                                                          " , max_benefit_amt " & _
                                                                          " , min_benefit_amt " & _
                                                                          " , volume_computation_method " & _
                                                                          " , rounding_type " & _
                                                                          " , rounding_factor " & _
                                                                          " , annual_salary_divide_factor " & _
                                                                          " , benefit_unit " & _
                                                                          " , deductible_amount " & _
                                                                          " , salary_rounding_factor " & _
                                                                  " ) " & _
                                                            " VALUES ( " & _
                                                                         " rec.pln_bil_id " & _
                                                                         " , rec.fee_typ_id " & _
                                                                         " , rec.rep_loc_id " & _
                                                                         " , rec.age_from " & _
                                                                         " , rec.age_to " & _
                                                                         " , rec.gender " & _
                                                                         " , rec.coverage_amt " & _
                                                                         " , rec.effective_date " & _
                                                                         " , rec.termination_date " & _
                                                                        " , rec.smoker_flag " & _
                                                                        " , rec.benefit_amt " & _
                                                                        " , rec.income_percentage " & _
                                                                        " , rec.max_benefit_amt " & _
                                                                        " , rec.min_benefit_amt " & _
                                                                        " , rec.volume_computation_method " & _
                                                                        " , rec.rounding_type " & _
                                                                        " , rec.rounding_factor " & _
                                                                        " , rec.annual_salary_divide_factor " & _
                                                                        " , rec.benefit_unit " & _
                                                                        " , rec.deductible_amount " & _
                                                                        " , rec.salary_rounding_factor  " & _
                                                                   " ) ; " & _
                                           " ELSIF rec.rec_mode = 'UPDATE' THEN " & _
                                                          " l_err_point := 2 ; " & _
                                                          " UPDATE " & _
                                                                  " plan_rates  " & _
                                                          " SET " & _
                                                                   " age_from = rec.age_from " & _
                                                                   " , age_to = rec.age_to " & _
                                                                   " , gender = rec.gender " & _
                                                                   " , coverage_amt = rec.coverage_amt " & _
                                                                   " , effective_date = rec.effective_date " & _
                                                                   " , termination_date = rec.termination_date " & _
                                                                   " , smoker_flag = rec.smoker_flag " & _
                                                                   " , benefit_amt = rec.benefit_amt " & _
                                                                   " , income_percentage = rec.income_percentage " & _
                                                                   " , max_benefit_amt = rec.max_benefit_amt " & _
                                                                   " , min_benefit_amt = rec.min_benefit_amt " & _
                                                                   " , volume_computation_method = rec.volume_computation_method " & _
                                                                   " , rounding_type = rec.rounding_type " & _
                                                                   " , rounding_factor = rec.rounding_factor " & _
                                                                   " , annual_salary_divide_factor = rec.annual_salary_divide_factor " & _
                                                                   " , benefit_unit = rec.benefit_unit " & _
                                                                   " , deductible_amount = rec.deductible_amount " & _
                                                                   " , salary_rounding_factor = rec.salary_rounding_factor " & _
                                                         " WHERE " & _
                                                                " pln_rte_id = rec.pln_rte_id ; " & _
                                           "ELSIF rec.rec_mode = 'DELETE' THEN " & _
                                                " l_err_point := 3 ; " & _
                                               " DELETE FROM plan_rates WHERE pln_rte_id = rec.pln_rte_id ; " & _
                                           " END IF ; " & _
                                     " END LOOP ; " & _
                                 " :P_MESSAGE := 'SUCCESS' ; " & _
                             " EXCEPTION " & _
                                 " WHEN OTHERS THEN " & _
                                 " :P_MESSAGE := 'ERROR ' || l_err_point || 'IN PLAN_RATES - '|| SQLERRM ; " & _
                             " ROLLBACK ; " & _
                             " END ; "


            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_RATES_XML", OracleType.Clob).Value = templob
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManagePlanRateSummationXML(ByVal PlanRateSummationXML As String, ByVal PlnCvgID As String) As String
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
            Dim tempbuf As Byte() = encoding.GetBytes(PlanRateSummationXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()
            Dim query As String = " DECLARE " & _
                                                "   l_clob		CLOB  ; " & _
                                                "   l_count     number ; " & _
                                            " BEGIN " & _
                                            " l_clob := :P_PLAN_RATE_SUMMATION_XML  ; " & _
                                               " FOR prs_rec  IN " & _
                                               " ( " & _
                                                  " SELECT " & _
                                                      " TRIM(EXTRACTVALUE(VALUE(X), '/prs_rec/rte_sum_id'))      	                                    rte_sum_id " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X), '/prs_rec/fee_typ_id'))                                	        fee_typ_id " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X), '/prs_rec/pln_cvg_id'))                                	        pln_cvg_id " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X), '/prs_rec/p_mode'))                               	            op_mode " & _
                                                  " FROM " & _
                                                      " TABLE(XMLSequence(XMLTYPE(l_clob).extract('/plan_rate_summ/prs_rec'))) X " & _
                                            " ) " & _
                                         " LOOP " & _
                                             " IF prs_rec.op_mode= 'INSERT' THEN " & _
                                                    " INSERT INTO " & _
                                                        " plan_rate_summation " & _
                                                            " ( " & _
                                                                "  rte_sum_id " & _
                                                                " , fee_typ_id " & _
                                                                " , pln_cvg_id " & _
                                                            " ) " & _
                                                      " VALUES( " & _
                                                                " prs_rec.rte_sum_id " & _
                                                                " , prs_rec.fee_typ_id " & _
                                                                " , :P_PLN_CVG_ID " & _
                                                             " ) ; " & _
                                     " ELSIF prs_rec.op_mode = 'UPDATE' THEN " & _
                                                    " UPDATE " & _
                                                            " plan_rate_summation  " & _
                                                    " SET " & _
                                                            "  rte_sum_id = prs_rec.rte_sum_id " & _
                                                            " , pln_cvg_id=prs_rec.pln_cvg_id " & _
                                                            " , fee_typ_id = prs_rec.fee_typ_id " & _
                                                   " WHERE " & _
                                                          " rte_sum_id = prs_rec.rte_sum_id ; " & _
                                     "ELSIF prs_rec.op_mode = 'DELETE' THEN " & _
                                         " DELETE FROM plan_rate_summation WHERE rte_sum_id = prs_rec.rte_sum_id ; " & _
                                     " END IF ; " & _
                               " END LOOP; " & _
                           " :P_MESSAGE := 'SUCCESS' ; " & _
                       " EXCEPTION " & _
                           " WHEN OTHERS THEN " & _
                           " :P_MESSAGE := 'ERROR IN PLAN_RATE_SUMMATION - '|| SQLERRM ; " & _
                       " ROLLBACK; " & _
                       " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLAN_RATE_SUMMATION_XML", OracleType.Clob).Value = templob
            cmd.Parameters.Add("P_PLN_CVG_ID", OracleType.Number, 10).Value = IIf(PlnCvgID <> "", PlnCvgID, DBNull.Value)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception

            Return ex.InnerException.Message.ToString.Replace("""", "'")

        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    Protected Sub rgPlnCvgCaptions_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlnCvgCaptions.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgPlnCvgCaptions.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Coverage Fee Caption"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgPlnFeeCaption_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlnFeeCaption.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgPlnFeeCaption.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Plan Fee Caption"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            DirectCast(cmdItem.FindControl("imgHotKeys"), ImageButton).Visible = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgPlanFeeTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlanFeeTypes.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgPlanFeeTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Fee Types"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            DirectCast(cmdItem.FindControl("ibFeeTypeSaveChanges"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("ibFeeTypeCancelChanges"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("lbFeeTypeSaveChanges"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("lbFeeTypeCancelChanges"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("imgHotKeys"), ImageButton).Visible = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgPlanRateSummation_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlanRateSummation.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgPlanRateSummation.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Fee Types"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            DirectCast(cmdItem.FindControl("RateSaveChanges"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("RateCancelChanges"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("lbRateSaveChanges"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("lbRateCancelChanges"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("imgHotKeys"), ImageButton).Visible = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgPlanRates_PreRender(sender As Object, e As System.EventArgs) Handles rgPlanRates.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgPlanRates.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkPlnRteAddBtn"), LinkButton).Text = "Rates"
            TryCast(cmdItem.FindControl("lnkPlnRteAddBtn"), LinkButton).OnClientClick = ""
            DirectCast(cmdItem.FindControl("ibPlanRatesSaveChanges"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("ibPlanRateCancelChanges"), ImageButton).Visible = False
            TryCast(cmdItem.FindControl("lnkPlnRteAddBtn"), LinkButton).Enabled = False
            DirectCast(cmdItem.FindControl("lbPlanRateSaveChanges"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("lbPlanRateCancelChanges"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("imgHotKeys"), ImageButton).Visible = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlans(ByVal grp_id As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Plans)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daPlan As New OracleDataAdapter
        Dim dsPlan As New DataSet
        Dim PlanItem As New Plans
        Dim PlanList As New System.Collections.Generic.List(Of Plans)
        Dim PlanQry, FilterExprVal As String
        Dim l_FilterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer


        If HttpContext.Current.Session("username") Is Nothing Then
            PlanItem = New Plans
            PlanItem.ErrMsg = "Session Expired"
            PlanList.Add(PlanItem)
            Return PlanList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, "  effective_date DESC, termination_date DESC, pln_num ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            If expression.ColumnUniqueName = "termination_date" Or expression.ColumnUniqueName = "effective_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            FilterExprVal = GetFilterExpression(expression)
            If FilterExprVal <> "" Then
                l_FilterExpression = l_FilterExpression + " AND " + FilterExprVal.ToUpper
            End If
        Next

        If l_FilterExpression <> "" Then
            l_FilterExpression = " WHERE 1=1 " & l_FilterExpression
        Else
            l_FilterExpression = ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            con.Open()

            PlanQry = " SELECT * FROM ( " & _
                                        " SELECT " & _
                                            " q.* " & _
                                            " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " & _
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                        " FROM ( " & _
                                                " SELECT " & _
                                                       " p.pln_id " & _
                                                       " , p.grp_id " & _
                                                       " , p.pln_typ_id " & _
                                                       " , p.pln_num " & _
                                                       " , p.description " & _
                                                       " , p.effective_date " & _
                                                       " , p.termination_date " & _
                                                       " , pt.pln_typ_code " & _
                                                       " , pft.pln_fnd_typ_code " & _
                                                " FROM " & _
                                                       " plans  p " & _
                                                       " JOIN   plan_types  pt ON (pt.pln_typ_id = p.pln_typ_id ) " & _
                                                       " JOIN   plan_funding_types  pft ON  (pft.pln_fnd_id = p.pln_fnd_id ) " & _
                                                " WHERE " & _
                                                       " p.grp_id = " & grp_id & _
                                             " ORDER BY " & _
                                                        " p.effective_date DESC, p.termination_date DESC, p.pln_num " & _
                                             " ) q " & l_FilterExpression & _
                                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(PlanQry, con)
            daPlan.SelectCommand = cmd
            daPlan.Fill(dsPlan)

            For Each dr As DataRow In dsPlan.Tables(0).Rows
                PlanItem = New Plans
                PlanItem.pln_id = dr("pln_id").ToString
                PlanItem.grp_id = dr("grp_id").ToString
                PlanItem.pln_typ_id = dr("pln_typ_id").ToString
                PlanItem.pln_num = dr("pln_num").ToString
                PlanItem.description = dr("description").ToString
                PlanItem.effective_date = Format(Convert.ToDateTime(dr("effective_date")), "MM-dd-yyyy")
                PlanItem.termination_date = Format(Convert.ToDateTime(dr("termination_date")), "MM-dd-yyyy")
                PlanItem.pln_typ_code = dr("pln_typ_code").ToString
                PlanItem.pln_fnd_typ_code = dr("pln_fnd_typ_code").ToString
                PlanItem.rows_count = dr("rows_count").ToString
                PlanItem.ErrMsg = "SUCCESS"
                PlanList.Add(PlanItem)
            Next


        Catch ex As Exception
            PlanItem = New Plans
            PlanItem.ErrMsg = ex.Message.Replace("""", "'")
            PlanList.Add(PlanItem)
        Finally
            dsPlan.Clear()
            daPlan.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PlanList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanBillingInfo(ByVal plnID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()

            query = " SELECT " & _
                               " pbi.pln_id " & _
                               " , pbi.pln_bil_id " & _
                               " , pbi.pay_trm_id " & _
                               " , pbi.bil_cyl_id " & _
                               " , pbi.day_of_billing " & _
                               " , pbi.invoce_day " & _
                               " , pbi.age_det_date " & _
                               " , pbi.orig_effective_date " & _
                               " , pbi.prorate_new_emp " & _
                               " , bc.bil_cyl_type " & _
                               " , pt.pay_trm_code " & _
                        " FROM " & _
                                " plan_billing_info     pbi " & _
                                " JOIN  bill_cycles     bc  ON  (bc.bil_cyl_id = pbi.bil_cyl_id) " & _
                                " JOIN  payment_terms   pt  ON  (pt.pay_trm_id = pbi.pay_trm_id) " & _
                        " WHERE " & _
                                " pbi.pln_id = " & plnID

            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("pln_id").ToString + "|" + dr("pln_bil_id").ToString + "|" + dr("pay_trm_id").ToString + "|" + dr("bil_cyl_id").ToString + "|" + dr("day_of_billing").ToString + "|" + dr("invoce_day").ToString + "|" + dr("age_det_date").ToString + "|" + dr("orig_effective_date").ToString + "|" + dr("prorate_new_emp").ToString + "|" + dr("bil_cyl_type").ToString + "|" + dr("pay_trm_code").ToString + "|" + dr("prorate_new_emp").ToString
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManagePlanBillingInfo(ByVal Pln_Bil_ID As String, ByVal Dob As String, ByVal inv_Day As String, ByVal age_det_date As String, ByVal Pro_new_emp As String, ByVal pln_id As String, ByVal pay_trm_id As String, ByVal bil_cyl_id As String, ByVal Orig_Eff_date As String, ByVal Mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim PlnBilID As New OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            Dim query As String = " BEGIN " & _
                                        " IF :P_MODE = 'INSERT' THEN " & _
                                             "/*   -- Insert the records */ " & _
                                            " INSERT INTO " & _
                                                    " plan_billing_info ( " & _
                                                                " day_of_billing " & _
                                                                " ,  invoce_day " & _
                                                                " ,  age_det_date " & _
                                                                " ,  prorate_new_emp " & _
                                                                " ,  pln_id " & _
                                                                " ,  pay_trm_id " & _
                                                                " ,  bil_cyl_id " & _
                                                                " ,  orig_effective_date " & _
                                                            " ) " & _
                                            " VALUES ( " & _
                                                            " :P_DAY_OF_BILLING " & _
                                                            " , :P_INVOCE_DAY " & _
                                                            " , :P_AGE_DET_DATE " & _
                                                            " , :P_PRORATE_NEW_EMP " & _
                                                            " , :P_PLN_ID " & _
                                                            " , :P_PAY_TRM_ID " & _
                                                            " , :P_BIL_CYL_ID " & _
                                                            " , :P_ORIG_EFFECTIVE_DATE " & _
                                                    " )  " & _
                                            " RETURNING " & _
                                                    " pln_bil_id " & _
                                            " INTO " & _
                                                    " :P_PLN_BIL_ID " & _
                                                 " ; " & _
                                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                                " /*-- Upadte the records */ " & _
                                                " UPDATE " & _
                                                        " plan_billing_info " & _
                                                " SET " & _
                                                        " day_of_billing 		    =  	:P_DAY_OF_BILLING " & _
                                                        " , invoce_day 		        = 	:P_INVOCE_DAY	 " & _
                                                        " , age_det_date 		    =  	:P_AGE_DET_DATE	" & _
                                                        " , prorate_new_emp 	    = 	:P_PRORATE_NEW_EMP	 " & _
                                                        " , pay_trm_id 	    	    = 	:P_PAY_TRM_ID	" & _
                                                        " , bil_cyl_id 		        = 	:P_BIL_CYL_ID	" & _
                                                        " , orig_effective_date 	= 	:P_ORIG_EFFECTIVE_DATE	 " & _
                                                " WHERE " & _
                                                        " pln_bil_id = :P_PLN_BIL_ID ; " & _
                                        " END IF ; " & _
                                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := 'ERROR IN PLAN_BILLING_INFO - '|| SQLERRM ; " & _
                                                " ROLLBACK; " & _
                                    " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            PlnBilID = New OracleParameter("P_PLN_BIL_ID", OracleType.Number, 10)
            PlnBilID.Direction = ParameterDirection.InputOutput

            If Pln_Bil_ID = "" Then
                PlnBilID.Value = DBNull.Value
            Else
                PlnBilID.Value = Pln_Bil_ID
            End If
            cmd.Parameters.Add(PlnBilID)
            cmd.Parameters.Add("P_DAY_OF_BILLING", OracleType.Number, 2).Value = Dob
            cmd.Parameters.Add("P_INVOCE_DAY", OracleType.Number, 2).Value = inv_Day
            cmd.Parameters.Add("P_AGE_DET_DATE", OracleType.VarChar, 1).Value = age_det_date
            cmd.Parameters.Add("P_PRORATE_NEW_EMP", OracleType.VarChar, 1).Value = Pro_new_emp
            cmd.Parameters.Add("P_PLN_ID", OracleType.Number).Value = pln_id
            cmd.Parameters.Add("P_PAY_TRM_ID", OracleType.Number).Value = pay_trm_id
            cmd.Parameters.Add("P_BIL_CYL_ID", OracleType.Number).Value = bil_cyl_id
            cmd.Parameters.Add("P_ORIG_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(Orig_Eff_date <> "", Orig_Eff_date, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
            Else
                result = result + "|" + PlnBilID.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBillCycle(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " & _
                        " bc.bil_cyl_id " & _
                        " , bc.bil_cyl_type " & _
                " FROM " & _
                        " bill_cycles   bc " & _
                " ORDER BY " & _
                        " bc.bil_cyl_type "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim dabilCycle As New OracleDataAdapter(cmd)
        Dim dtbilCycle As New DataTable()

        Try
            con.Open()
            dabilCycle.Fill(dtbilCycle)
            For Each dtRow As DataRow In dtbilCycle.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("bil_cyl_type").ToString()
                itemData.Value = dtRow("bil_cyl_id").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtbilCycle.Dispose()
            dabilCycle.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPayTerm(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " & _
                    " pt.pay_trm_id " & _
                    " , pt.pay_trm_code " & _
                " FROM " & _
                    " payment_terms pt " & _
                " ORDER BY " & _
                    " pt.pay_trm_code "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim dabilCycle As New OracleDataAdapter(cmd)
        Dim dtbilCycle As New DataTable()

        Try
            con.Open()
            dabilCycle.Fill(dtbilCycle)
            For Each dtRow As DataRow In dtbilCycle.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pay_trm_code").ToString()
                itemData.Value = dtRow("pay_trm_id").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtbilCycle.Dispose()
            dabilCycle.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFeeTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString
        Dim l_SortExpression As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            l_SortExpression = context("matchStr").ToString.ToUpper & "%"

        Else
            l_SortExpression = "%"
        End If

        query = " SELECT " & _
                    " ft.fee_typ_id " & _
                    " , ft.fee_code " & _
                    " , ft.description " & _
                " FROM " & _
                    " fee_types ft " & _
                " WHERE " & _
                    " ft.fee_code LIKE '" & l_SortExpression & "'" & _
                " ORDER BY " & _
                    " ft.fee_code "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim dabilCycle As New OracleDataAdapter(cmd)
        Dim dtbilCycle As New DataTable()

        Try
            con.Open()
            dabilCycle.Fill(dtbilCycle)
            For Each dtRow As DataRow In dtbilCycle.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("fee_code").ToString()
                itemData.Value = dtRow("fee_typ_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                itemData.Attributes("fee_code") = dtRow("fee_code").ToString()
                itemData.Attributes("fee_typ_id") = dtRow("fee_typ_id").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtbilCycle.Dispose()
            dabilCycle.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function DeleteFeeTypes(ByVal pln_id As String, ByVal fee_typ_id As String, ByVal pln_bil_id As String, ByVal pln_fee_id As String) As String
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
            Dim query As String = " DECLARE " & _
                                        " l_cnt NUMBER := 0; " & _
                                   " BEGIN " & _
                                        " /*-- Before deleting this fee type, check for any coverage types using this fee type in pLan rate summation */ " & _
                                        " SELECT " & _
                                            " COUNT(prs.fee_typ_id) " & _
                                        " INTO " & _
                                            " l_cnt " & _
                                        " FROM " & _
                                            " plan_rate_summation prs " & _
                                            " , plan_coverage_types pct " & _
                                        " WHERE " & _
                                            " pct.pln_id = :P_PLN_ID " & _
                                            " AND pct.pln_cvg_id = prs.pln_cvg_id " & _
                                            " AND prs.fee_typ_id = :P_FEE_TYP_ID; " & _
                                        " IF l_cnt > 0 THEN " & _
                                         " :P_MESSAGE := 'This Fee Type is used in Coverage Type Summation. Please delete those first'; " & _
                                         " RETURN ; " & _
                                        " END IF; " & _
                                        " /* -- Before deleting this fee type, there should not be any rates defined */ " & _
                                        " SELECT " & _
                                            " COUNT(*) " & _
                                        " INTO " & _
                                            " l_cnt " & _
                                        " FROM " & _
                                            " plan_rates pr " & _
                                        " WHERE " & _
                                            " pr.pln_bil_id = :P_PLN_BIL_ID " & _
                                            " AND pr.fee_typ_id = :P_FEE_TYP_ID ; " & _
                                        " IF l_cnt > 0 THEN " & _
                                            " :P_MESSAGE := 'Please delete rates defined for this fee type.' ; " & _
                                            " RETURN ; " & _
                                        " END IF; " & _
                                        " /*-- Delete the Fee captions for this Fee tYpe (at Plan & Coverage Levels) */ " & _
                                            " DELETE FROM  fee_captions  WHERE  fee_typ_id = :P_FEE_TYP_ID  AND pln_id = :P_PLN_ID; " & _
                                        " /* -- Delete the current Fee Type Record */ " & _
                                            " DELETE  FROM plan_fee_types WHERE pln_fee_id = :P_PLN_FEE_ID ; " & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := 'Error in deleting Plan Fee Type -  '|| SQLERRM ; " & _
                                                " ROLLBACK; " & _
                                        " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_ID", OracleType.Number, 10).Value = IIf(pln_id = "", DBNull.Value, pln_id)
            cmd.Parameters.Add("P_FEE_TYP_ID", OracleType.Number, 10).Value = IIf(fee_typ_id = "", DBNull.Value, fee_typ_id)
            cmd.Parameters.Add("P_PLN_BIL_ID", OracleType.Number, 10).Value = IIf(pln_bil_id = "", DBNull.Value, pln_bil_id)
            cmd.Parameters.Add("P_PLN_FEE_ID", OracleType.Number, 10).Value = IIf(pln_fee_id = "", DBNull.Value, pln_fee_id)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanFeeTypes(ByVal plnID As Int32, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanFeeTypes)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daPlnFeeType As New OracleDataAdapter
        Dim dsPlnFeeType As New DataSet()
        Dim PlnFeeTypeList As New System.Collections.Generic.List(Of PlanFeeTypes)
        Dim l_PlnFeeTyp As New PlanFeeTypes
        Dim query As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PlnFeeTyp = New PlanFeeTypes
            l_PlnFeeTyp.ErrMsg = "Session Expired"
            PlnFeeTypeList.Add(l_PlnFeeTyp)
            Return PlnFeeTypeList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " fee_code ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            filterExpressionVal = GetFilterExpression(expression)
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
            con.Open()
            query = " SELECT " & _
                         " pft.receivable_flag " & _
                         " , pft.collect_clm_rsv_flag " & _
                         " , pft.claim_reserve_flag " & _
                         " , pft.pln_id " & _
                         " , pft.pln_fee_id " & _
                         " , pft.fee_typ_id " & _
                         " , pft.payable_to_carrier_flag " & _
                         " , pft.exclude_cobra_participant_flag " & _
                         " , ft.fee_code " & _
                         " , ft.description " & _
                    " FROM " & _
                         " plan_fee_types	pft " & _
                         " JOIN	fee_types	ft	ON	(ft.fee_typ_id = pft.fee_typ_id) " & _
                    " WHERE " & _
                         " pft.pln_id = " & plnID & _
                         l_filterExpression.ToUpper & _
                         sortExp
            cmd = New OracleCommand(query, con)

            daPlnFeeType.SelectCommand = cmd
            daPlnFeeType.Fill(dsPlnFeeType)

            For Each drPlnFeeType As DataRow In dsPlnFeeType.Tables(0).Rows
                l_PlnFeeTyp = New PlanFeeTypes
                l_PlnFeeTyp.receivable_flag = drPlnFeeType("receivable_flag").ToString
                l_PlnFeeTyp.collect_clm_rsv_flag = drPlnFeeType("collect_clm_rsv_flag").ToString
                l_PlnFeeTyp.claim_reserve_flag = drPlnFeeType("claim_reserve_flag").ToString
                l_PlnFeeTyp.pln_id = drPlnFeeType("pln_id").ToString
                l_PlnFeeTyp.pln_fee_id = drPlnFeeType("pln_fee_id").ToString
                l_PlnFeeTyp.fee_typ_id = drPlnFeeType("fee_typ_id").ToString
                l_PlnFeeTyp.payable_to_carrier_flag = drPlnFeeType("payable_to_carrier_flag").ToString
                l_PlnFeeTyp.exclude_cobra_participant_flag = drPlnFeeType("exclude_cobra_participant_flag").ToString
                l_PlnFeeTyp.fee_code = drPlnFeeType("fee_code").ToString
                l_PlnFeeTyp.description = drPlnFeeType("description").ToString
                l_PlnFeeTyp.ErrMsg = "SUCCESS"
                PlnFeeTypeList.Add(l_PlnFeeTyp)
            Next

        Catch ex As Exception
            l_PlnFeeTyp = New PlanFeeTypes
            l_PlnFeeTyp.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PlnFeeTypeList.Add(l_PlnFeeTyp)
        Finally
            dsPlnFeeType.Clear()
            daPlnFeeType.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PlnFeeTypeList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanFeeCaptions(ByVal plnID As Int32, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanFeeCaptions)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daPlnFeeCap As New OracleDataAdapter
        Dim dsPlnFeeCap As New DataSet()
        Dim PlnFeeCapList As New System.Collections.Generic.List(Of PlanFeeCaptions)
        Dim l_PlnFeeCap As New PlanFeeCaptions
        Dim query As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PlnFeeCap = New PlanFeeCaptions
            l_PlnFeeCap.ErrMsg = "Session Expired"
            PlnFeeCapList.Add(l_PlnFeeCap)
            Return PlnFeeCapList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " fee_code ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            filterExpressionVal = GetFilterExpression(expression)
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
            con.Open()
            query = " SELECT " & _
                        " fc.summary_caption " & _
                         " , fc.summary_order " & _
                         " , fc.pln_id " & _
                         " , fc.pln_cvg_id " & _
                         " , fc.fee_typ_id " & _
                         " , fc.fee_cap_id " & _
                         " , fc.breakup_caption " & _
                         " , fc.breakup_order " & _
                         " , fc.volume_caption " & _
                         " , fc.volume_order " & _
                         " , ft.fee_code " & _
                    " FROM " & _
                        " fee_captions  fc " & _
                        " JOIN	fee_types	ft	ON (ft.fee_typ_id = fc.fee_typ_id) " & _
                    " WHERE " & _
                        " fc.pln_id = " & plnID & _
                        " AND fc.pln_cvg_id Is NULL " & _
                         l_filterExpression.ToUpper & _
                         sortExp
            cmd = New OracleCommand(query, con)

            daPlnFeeCap.SelectCommand = cmd
            daPlnFeeCap.Fill(dsPlnFeeCap)

            For Each drPlnFeeCap As DataRow In dsPlnFeeCap.Tables(0).Rows
                l_PlnFeeCap = New PlanFeeCaptions
                l_PlnFeeCap.summary_caption = drPlnFeeCap("summary_caption").ToString
                l_PlnFeeCap.summary_order = drPlnFeeCap("summary_order").ToString
                If drPlnFeeCap("pln_id") Is DBNull.Value Then
                    l_PlnFeeCap.pln_id = ""
                Else
                    l_PlnFeeCap.pln_id = drPlnFeeCap("pln_id").ToString
                End If
                If drPlnFeeCap("pln_cvg_id") Is DBNull.Value Then
                    l_PlnFeeCap.pln_cvg_id = ""
                Else
                    l_PlnFeeCap.pln_cvg_id = drPlnFeeCap("pln_cvg_id").ToString
                End If
                l_PlnFeeCap.fee_typ_id = drPlnFeeCap("fee_typ_id").ToString
                l_PlnFeeCap.fee_cap_id = drPlnFeeCap("fee_cap_id").ToString
                l_PlnFeeCap.breakup_caption = drPlnFeeCap("breakup_caption").ToString
                l_PlnFeeCap.breakup_order = drPlnFeeCap("breakup_order").ToString
                l_PlnFeeCap.volume_caption = drPlnFeeCap("volume_caption").ToString
                l_PlnFeeCap.volume_order = drPlnFeeCap("volume_order").ToString
                l_PlnFeeCap.fee_code = drPlnFeeCap("fee_code").ToString
                l_PlnFeeCap.ErrMsg = "SUCCESS"
                PlnFeeCapList.Add(l_PlnFeeCap)
            Next

        Catch ex As Exception
            l_PlnFeeCap = New PlanFeeCaptions
            l_PlnFeeCap.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PlnFeeCapList.Add(l_PlnFeeCap)
        Finally
            dsPlnFeeCap.Clear()
            daPlnFeeCap.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PlnFeeCapList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlnFeeTypesCap(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString
        Dim l_SortExpression As String
        Dim pln_id As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            l_SortExpression = context("matchStr").ToString.ToUpper & "%"

        Else
            l_SortExpression = "%"
        End If

        pln_id = context("pln_id")

        query = " SELECT " & _
                    " ft.fee_typ_id " & _
                    " , ft.fee_code " & _
                    " , ft.description " & _
                    " , bil_pkg.get_bil_fee_cap('S', ft.fee_typ_id, " & pln_id & ", NULL) SummCapt " & _
                    " , bil_pkg.get_bil_fee_cap('B', ft.fee_typ_id, " & pln_id & ", NULL) BrkCapt " & _
                    " , bil_pkg.get_bil_fee_cap('V', ft.fee_typ_id, " & pln_id & ", NULL) VolCapt " & _
                " FROM " & _
                    " fee_types ft " & _
                " WHERE " & _
                    " EXISTS ( SELECT 1 FROM plan_fee_types WHERE pln_id = " & pln_id & " AND fee_typ_id = ft.fee_typ_id ) " & _
                " ORDER BY " & _
                    " ft.fee_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim dabilCycle As New OracleDataAdapter(cmd)
        Dim dtbilCycle As New DataTable()

        Try
            con.Open()
            dabilCycle.Fill(dtbilCycle)
            For Each dtRow As DataRow In dtbilCycle.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("fee_code").ToString()
                itemData.Value = dtRow("fee_typ_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                itemData.Attributes("SummCapt") = dtRow("SummCapt").ToString()
                itemData.Attributes("BrkCapt") = dtRow("BrkCapt").ToString()
                itemData.Attributes("VolCapt") = dtRow("VolCapt").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtbilCycle.Dispose()
            dabilCycle.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManagePlanFeeCaption(ByVal fee_cap_id As String, ByVal summary_caption As String, ByVal summary_order As String, ByVal breakup_caption As String, ByVal breakup_order As String, ByVal fee_typ_id As String, ByVal pln_id As String, ByVal pln_cvg_id As String, ByVal volume_caption As String, ByVal volume_order As String, ByVal Mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim FeeCapID As New OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            Dim query As String = " BEGIN " & _
                                        " IF :P_MODE = 'INSERT' THEN  " & _
                                            " /*-- Insert the records */ " & _
                                            " INSERT INTO " & _
                                                " fee_captions ( " & _
                                                    " summary_caption " & _
                                                    " ,  summary_order " & _
                                                    " ,  breakup_caption " & _
                                                    " ,  breakup_order " & _
                                                    " ,  fee_typ_id " & _
                                                    " ,  pln_id " & _
                                                    " ,  pln_cvg_id " & _
                                              " ,  volume_caption " & _
                                              " ,  volume_order " & _
                                                    " ) " & _
                                            " VALUES ( " & _
                                                    " :P_SUMMARY_CAPTION " & _
                                                    " , :P_SUMMARY_ORDER " & _
                                                    " , :P_BREAKUP_CAPTION " & _
                                                    " , :P_BREAKUP_ORDER " & _
                                                    " , :P_FEE_TYP_ID " & _
                                                    " , :P_PLN_ID " & _
                                                    " , :P_PLN_CVG_ID " & _
                                                    " , :P_VOLUME_CAPTION " & _
                                                    " , :P_VOLUME_ORDER " & _
                                                    " ) " & _
                                            " RETURNING " & _
                                                    " fee_cap_id " & _
                                            " INTO " & _
                                                    " :P_FEE_CAP_ID ; " & _
                                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                            " /* -- Upadte the records */ " & _
                                            " UPDATE " & _
                                                    " fee_captions " & _
                                            " SET " & _
                                                    " summary_caption    	= :P_SUMMARY_CAPTION " & _
                                                    " ,  summary_order	    = :P_SUMMARY_ORDER " & _
                                                    " ,  breakup_caption	= :P_BREAKUP_CAPTION " & _
                                                    " ,  breakup_order	    = :P_BREAKUP_ORDER " & _
                                                    " ,  volume_caption	    = :P_VOLUME_CAPTION " & _
                                                    " ,  volume_order		= :P_VOLUME_ORDER " & _
                                            " WHERE " & _
                                                    " fee_cap_id  =  :P_FEE_CAP_ID ; " & _
                                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                                            " /* -- Delete the records */ " & _
                                                " DELETE FROM " & _
                                                    " fee_captions " & _
                                                " WHERE " & _
                                              " fee_cap_id  = :P_FEE_CAP_ID ; " & _
                                     " END IF ; " & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'ERROR : - '|| SQLERRM ; " & _
                                            " ROLLBACK; " & _
                                    " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            FeeCapID = New OracleParameter("P_FEE_CAP_ID", OracleType.Char, 20)
            FeeCapID.Direction = ParameterDirection.InputOutput

            If fee_cap_id = "" Then
                FeeCapID.Value = DBNull.Value
            Else
                FeeCapID.Value = fee_cap_id
            End If
            cmd.Parameters.Add(FeeCapID)
            If summary_caption = "" Then
                cmd.Parameters.Add("P_SUMMARY_CAPTION", OracleType.VarChar, 40).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_SUMMARY_CAPTION", OracleType.VarChar, 40).Value = summary_caption
            End If
            cmd.Parameters.Add("P_SUMMARY_ORDER", OracleType.VarChar, 3).Value = summary_order
            If breakup_caption = "" Then
                cmd.Parameters.Add("P_BREAKUP_CAPTION", OracleType.VarChar, 40).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_BREAKUP_CAPTION", OracleType.VarChar, 40).Value = breakup_caption
            End If
            cmd.Parameters.Add("P_BREAKUP_ORDER", OracleType.VarChar, 3).Value = breakup_order
            cmd.Parameters.Add("P_FEE_TYP_ID", OracleType.VarChar, 10).Value = fee_typ_id
            cmd.Parameters.Add("P_PLN_ID", OracleType.VarChar, 10).Value = pln_id
            If pln_cvg_id = "" Then
                cmd.Parameters.Add("P_PLN_CVG_ID", OracleType.VarChar, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_PLN_CVG_ID", OracleType.VarChar, 10).Value = pln_cvg_id
            End If
            cmd.Parameters.Add("P_VOLUME_CAPTION", OracleType.VarChar, 40).Value = volume_caption
            cmd.Parameters.Add("P_VOLUME_ORDER", OracleType.VarChar, 3).Value = volume_order
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            FeeCapID.Value = FeeCapID.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
            Else
                result = result + "|" + FeeCapID.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlnCvgCaptions(ByVal plnID As Int32, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanCvgCaptions)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daPlnCvgCap As New OracleDataAdapter
        Dim dsPlnCvgCap As New DataSet()
        Dim PlnCvgCapList As New System.Collections.Generic.List(Of PlanCvgCaptions)
        Dim l_PlnCvgCap As New PlanCvgCaptions
        Dim query As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PlnCvgCap = New PlanCvgCaptions
            l_PlnCvgCap.ErrMsg = "Session Expired"
            PlnCvgCapList.Add(l_PlnCvgCap)
            Return PlnCvgCapList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " cvg_typ_code ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            filterExpressionVal = GetFilterExpression(expression)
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
            con.Open()
            query = " SELECT " & _
                        " fc.summary_caption " & _
                         " , fc.summary_order " & _
                         " , fc.pln_id " & _
                         " , fc.pln_cvg_id " & _
                         " , fc.fee_typ_id " & _
                         " , fc.fee_cap_id " & _
                         " , fc.breakup_caption " & _
                         " , fc.breakup_order " & _
                         " , fc.volume_caption " & _
                         " , fc.volume_order " & _
                         " , ft.fee_code " & _
                         " , pct.cvg_typ_id " & _
                         " , ct.cvg_typ_code " & _
                    " FROM " & _
                        " fee_captions  fc " & _
                        " JOIN	fee_types	ft	ON (ft.fee_typ_id = fc.fee_typ_id) " & _
                        " JOIN  plan_coverage_types pct ON  (pct.pln_cvg_id = fc.pln_cvg_id ) " & _
                        " JOIN  coverage_types  ct  ON  (ct.cvg_typ_id = pct.cvg_typ_id ) " & _
                    " WHERE " & _
                        " fc.pln_id = " & plnID & _
                        " AND fc.pln_cvg_id IS NOT NULL " & _
                         l_filterExpression.ToUpper & _
                         sortExp
            cmd = New OracleCommand(query, con)

            daPlnCvgCap.SelectCommand = cmd
            daPlnCvgCap.Fill(dsPlnCvgCap)

            For Each drPlnCvgCap As DataRow In dsPlnCvgCap.Tables(0).Rows
                l_PlnCvgCap = New PlanCvgCaptions
                l_PlnCvgCap.summary_caption = drPlnCvgCap("summary_caption").ToString
                l_PlnCvgCap.summary_order = drPlnCvgCap("summary_order").ToString
                If drPlnCvgCap("pln_id") Is DBNull.Value Then
                    l_PlnCvgCap.pln_id = ""
                Else
                    l_PlnCvgCap.pln_id = drPlnCvgCap("pln_id").ToString
                End If
                If drPlnCvgCap("pln_cvg_id") Is DBNull.Value Then
                    l_PlnCvgCap.pln_cvg_id = ""
                Else
                    l_PlnCvgCap.pln_cvg_id = drPlnCvgCap("pln_cvg_id").ToString
                End If
                l_PlnCvgCap.fee_typ_id = drPlnCvgCap("fee_typ_id").ToString
                l_PlnCvgCap.fee_cap_id = drPlnCvgCap("fee_cap_id").ToString
                l_PlnCvgCap.breakup_caption = drPlnCvgCap("breakup_caption").ToString
                l_PlnCvgCap.breakup_order = drPlnCvgCap("breakup_order").ToString
                l_PlnCvgCap.volume_caption = drPlnCvgCap("volume_caption").ToString
                l_PlnCvgCap.volume_order = drPlnCvgCap("volume_order").ToString
                l_PlnCvgCap.fee_code = drPlnCvgCap("fee_code").ToString
                l_PlnCvgCap.cvg_typ_id = drPlnCvgCap("cvg_typ_id").ToString
                l_PlnCvgCap.cvg_typ_code = drPlnCvgCap("cvg_typ_code").ToString
                l_PlnCvgCap.ErrMsg = "SUCCESS"
                PlnCvgCapList.Add(l_PlnCvgCap)
            Next

        Catch ex As Exception
            l_PlnCvgCap = New PlanCvgCaptions
            l_PlnCvgCap.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PlnCvgCapList.Add(l_PlnCvgCap)
        Finally
            dsPlnCvgCap.Clear()
            daPlnCvgCap.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PlnCvgCapList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlnCvgTypesCap(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString
        Dim l_SortExpression As String
        Dim pln_id As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            l_SortExpression = context("matchStr").ToString.ToUpper & "%"

        Else
            l_SortExpression = "%"
        End If

        pln_id = context("pln_id")

        query = " SELECT " & _
                    " pct.pln_cvg_id " & _
                    " , (SELECT ct.cvg_typ_code FROM coverage_types ct WHERE ct.cvg_typ_id = pct.cvg_typ_id) CvgCode " & _
                " FROM " & _
                    " plan_coverage_types   pct " & _
                " WHERE " & _
                    " pct.pln_id = " & pln_id & _
                " ORDER BY " & _
                    " CvgCode "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim dabilCycle As New OracleDataAdapter(cmd)
        Dim dtbilCycle As New DataTable()

        Try
            con.Open()
            dabilCycle.Fill(dtbilCycle)
            For Each dtRow As DataRow In dtbilCycle.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("CvgCode").ToString()
                itemData.Value = dtRow("pln_cvg_id").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtbilCycle.Dispose()
            dabilCycle.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCvgFeeTypesCap(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString
        Dim l_SortExpression As String
        Dim pln_cvg_id As String
        Dim pln_id As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            l_SortExpression = context("matchStr").ToString.ToUpper & "%"

        Else
            l_SortExpression = "%"
        End If

        pln_id = context("pln_id")
        pln_cvg_id = context("pln_cvg_id")

        query = " SELECT " & _
                    " ft.fee_typ_id " & _
                    " , ft.fee_code " & _
                    " , ft.description " & _
                    " , bil_pkg.get_bil_fee_cap('S', ft.fee_typ_id, " & pln_id & ", NULL) SummCapt " & _
                    " , bil_pkg.get_bil_fee_cap('B', ft.fee_typ_id, " & pln_id & ", NULL) BrkCapt " & _
                    " , bil_pkg.get_bil_fee_cap('V', ft.fee_typ_id, " & pln_id & ", NULL) VolCapt " & _
                " FROM " & _
                    " fee_types ft " & _
                " WHERE " & _
                    " EXISTS (SELECT 1 FROM PLAN_RATE_SUMMATION WHERE PLN_CVG_ID = " & pln_cvg_id & " AND FEE_TYP_ID = ft.FEE_TYP_ID) " & _
                " ORDER BY " & _
                    " ft.fee_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim dabilCycle As New OracleDataAdapter(cmd)
        Dim dtbilCycle As New DataTable()

        Try
            con.Open()
            dabilCycle.Fill(dtbilCycle)
            For Each dtRow As DataRow In dtbilCycle.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("fee_code").ToString()
                itemData.Value = dtRow("fee_typ_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                itemData.Attributes("SummCapt") = dtRow("SummCapt").ToString()
                itemData.Attributes("BrkCapt") = dtRow("BrkCapt").ToString()
                itemData.Attributes("VolCapt") = dtRow("VolCapt").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtbilCycle.Dispose()
            dabilCycle.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanCoverageTypes(ByVal plnID As Int32, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanCoverageTypes)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daPlnCvg As New OracleDataAdapter
        Dim dsPlnCvg As New DataSet()
        Dim PlnCvgList As New System.Collections.Generic.List(Of PlanCoverageTypes)
        Dim l_PlnCvg As New PlanCoverageTypes
        Dim query As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PlnCvg = New PlanCoverageTypes
            l_PlnCvg.ErrMsg = "Session Expired"
            PlnCvgList.Add(l_PlnCvg)
            Return PlnCvgList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " cvg_typ_code ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            filterExpressionVal = GetFilterExpression(expression)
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
            con.Open()
            query = " SELECT " & _
                         " pct.pln_id " & _
                         " , pct.pln_cvg_id " & _
                         " , pct.cvg_typ_id " & _
                         " , ct.cvg_typ_code " & _
                         " , ct.description " & _
                    " FROM " & _
                         " plan_coverage_types	pct " & _
                         " JOIN coverage_types 	ct	ON  	(ct.cvg_typ_id = pct.cvg_typ_id) " & _
                    " WHERE " & _
                        " pct.pln_id = " & plnID & _
                         l_filterExpression.ToUpper & _
                         sortExp
            cmd = New OracleCommand(query, con)

            daPlnCvg.SelectCommand = cmd
            daPlnCvg.Fill(dsPlnCvg)

            For Each drPlnCvg As DataRow In dsPlnCvg.Tables(0).Rows
                l_PlnCvg = New PlanCoverageTypes
                l_PlnCvg.pln_id = drPlnCvg("pln_id").ToString
                l_PlnCvg.pln_cvg_id = drPlnCvg("pln_cvg_id").ToString
                l_PlnCvg.cvg_typ_id = drPlnCvg("cvg_typ_id").ToString
                l_PlnCvg.cvg_typ_code = drPlnCvg("cvg_typ_code").ToString
                l_PlnCvg.description = drPlnCvg("description").ToString
                l_PlnCvg.ErrMsg = "SUCCESS"
                PlnCvgList.Add(l_PlnCvg)
            Next

        Catch ex As Exception
            l_PlnCvg = New PlanCoverageTypes
            l_PlnCvg.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PlnCvgList.Add(l_PlnCvg)
        Finally
            dsPlnCvg.Clear()
            daPlnCvg.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PlnCvgList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanRateSummations(ByVal PlnCvgId As Int32, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanRateSummations)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daPlnSum As New OracleDataAdapter
        Dim dsPlnSum As New DataSet()
        Dim PlnSumList As New System.Collections.Generic.List(Of PlanRateSummations)
        Dim l_PlnSum As New PlanRateSummations
        Dim query As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PlnSum = New PlanRateSummations
            l_PlnSum.ErrMsg = "Session Expired"
            PlnSumList.Add(l_PlnSum)
            Return PlnSumList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " fee_code ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            filterExpressionVal = GetFilterExpression(expression)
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
            con.Open()
            query = " SELECT " & _
                         " prs.rte_sum_id " & _
                         " , prs.pln_cvg_id " & _
                         " , prs.fee_typ_id " & _
                         " , ft.fee_code " & _
                         " , ft.description " & _
                    " FROM " & _
                         " plan_rate_summation	prs " & _
                         " JOIN fee_types 	ft	ON  	(ft.fee_typ_id = prs.fee_typ_id) " & _
                    " WHERE " & _
                        " prs.pln_cvg_id = " & PlnCvgId & _
                         l_filterExpression.ToUpper & _
                         sortExp
            cmd = New OracleCommand(query, con)

            daPlnSum.SelectCommand = cmd
            daPlnSum.Fill(dsPlnSum)

            For Each drPlnSum As DataRow In dsPlnSum.Tables(0).Rows
                l_PlnSum = New PlanRateSummations
                l_PlnSum.rte_sum_id = drPlnSum("rte_sum_id").ToString
                l_PlnSum.pln_cvg_id = drPlnSum("pln_cvg_id").ToString
                l_PlnSum.fee_typ_id = drPlnSum("fee_typ_id").ToString
                l_PlnSum.fee_code = drPlnSum("fee_code").ToString
                l_PlnSum.description = drPlnSum("description").ToString
                l_PlnSum.ErrMsg = "SUCCESS"
                PlnSumList.Add(l_PlnSum)
            Next

        Catch ex As Exception
            l_PlnSum = New PlanRateSummations
            l_PlnSum.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PlnSumList.Add(l_PlnSum)
        Finally
            dsPlnSum.Clear()
            daPlnSum.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PlnSumList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanRateFeeTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString
        Dim l_SortExpression As String
        Dim pln_id As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            l_SortExpression = context("matchStr").ToString.ToUpper & "%"

        Else
            l_SortExpression = "%"
        End If

        pln_id = context("pln_id")

        query = " SELECT " & _
                    " ft.fee_typ_id " & _
                    " , ft.fee_code " & _
                    " , ft.description " & _
                " FROM " & _
                    " fee_types ft " & _
                " WHERE " & _
                    " EXISTS ( SELECT 1 FROM plan_fee_types WHERE pln_id = " & pln_id & " AND fee_typ_id = ft.fee_typ_id ) " & _
                    " AND ft.fee_code LIKE '" & l_SortExpression & "'" & _
                " ORDER BY " & _
                    " ft.fee_code "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim dabilCycle As New OracleDataAdapter(cmd)
        Dim dtbilCycle As New DataTable()

        Try
            con.Open()
            dabilCycle.Fill(dtbilCycle)
            For Each dtRow As DataRow In dtbilCycle.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("fee_code").ToString()
                itemData.Value = dtRow("fee_typ_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtbilCycle.Dispose()
            dabilCycle.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRepLocations(ByVal GrpID As Int32, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of RepLocations)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daRepLoc As New OracleDataAdapter
        Dim dsRepLoc As New DataSet()
        Dim RepLocList As New System.Collections.Generic.List(Of RepLocations)
        Dim l_RepLoc As New RepLocations
        Dim query As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_RepLoc = New RepLocations
            l_RepLoc.ErrMsg = "Session Expired"
            RepLocList.Add(l_RepLoc)
            Return RepLocList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " rep_loc_code ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            filterExpressionVal = GetFilterExpression(expression)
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
            con.Open()
            query = " SELECT " & _
                         " rl.rep_loc_id " & _
                         " , rl.rep_loc_code " & _
                         " , rl.grp_id " & _
                         " , rl.description " & _
                    " FROM " & _
                         " reporting_locations  rl " & _
                    " WHERE " & _
                        " rl.grp_id = " & GrpID & _
                        " AND ( billable_flag = 'Y' OR cobra_flag = 'Y' ) " & _
                         l_filterExpression.ToUpper & _
                         sortExp
            cmd = New OracleCommand(query, con)

            daRepLoc.SelectCommand = cmd
            daRepLoc.Fill(dsRepLoc)

            For Each drRepLoc As DataRow In dsRepLoc.Tables(0).Rows
                l_RepLoc = New RepLocations
                l_RepLoc.rep_loc_id = drRepLoc("rep_loc_id").ToString
                l_RepLoc.rep_loc_code = drRepLoc("rep_loc_code").ToString
                l_RepLoc.grp_id = drRepLoc("grp_id").ToString
                l_RepLoc.description = drRepLoc("description").ToString
                l_RepLoc.ErrMsg = "SUCCESS"
                RepLocList.Add(l_RepLoc)
            Next

        Catch ex As Exception
            l_RepLoc = New RepLocations
            l_RepLoc.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RepLocList.Add(l_RepLoc)
        Finally
            dsRepLoc.Clear()
            daRepLoc.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return RepLocList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRepFeeType(ByVal PlnID As Int32, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of RateFeeTypes)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daRepFeeTyp As New OracleDataAdapter
        Dim dsRepFeeTyp As New DataSet()
        Dim RteFeeTypList As New System.Collections.Generic.List(Of RateFeeTypes)
        Dim l_FeeTyp As New RateFeeTypes
        Dim query As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_FeeTyp = New RateFeeTypes
            l_FeeTyp.ErrMsg = "Session Expired"
            RteFeeTypList.Add(l_FeeTyp)
            Return RteFeeTypList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " fee_code ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            filterExpressionVal = GetFilterExpression(expression)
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
            con.Open()
            query = " SELECT " & _
                        " ft.fee_code " & _
                         " , ft.description " & _
                         " , ft.apply_per " & _
                         " , ft.fee_typ_id " & _
                    " FROM " & _
                        " fee_types ft " & _
                    " WHERE " & _
                        " EXISTS (select 1 from plan_fee_types where pln_id = " & PlnID & " and fee_typ_id = ft.fee_typ_id) " & _
                         l_filterExpression.ToUpper & _
                         sortExp
            cmd = New OracleCommand(query, con)

            daRepFeeTyp.SelectCommand = cmd
            daRepFeeTyp.Fill(dsRepFeeTyp)

            For Each drRepFeeTyp As DataRow In dsRepFeeTyp.Tables(0).Rows
                l_FeeTyp = New RateFeeTypes
                l_FeeTyp.fee_typ_id = drRepFeeTyp("fee_typ_id").ToString
                l_FeeTyp.fee_code = drRepFeeTyp("fee_code").ToString
                l_FeeTyp.apply_per = drRepFeeTyp("apply_per").ToString
                l_FeeTyp.description = drRepFeeTyp("description").ToString
                l_FeeTyp.ErrMsg = "SUCCESS"
                RteFeeTypList.Add(l_FeeTyp)
            Next

        Catch ex As Exception
            l_FeeTyp = New RateFeeTypes
            l_FeeTyp.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RteFeeTypList.Add(l_FeeTyp)
        Finally
            dsRepFeeTyp.Clear()
            daRepFeeTyp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return RteFeeTypList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanRates(ByVal pln_bil_ID As Int32, ByVal rep_loc_id As Int32, ByVal fee_typ_id As Int32, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanRates)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daPlanRates As New OracleDataAdapter
        Dim dsPlanRates As New DataSet()
        Dim PlanRatesList As New System.Collections.Generic.List(Of PlanRates)
        Dim l_PlanRates As New PlanRates
        Dim query As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PlanRates = New PlanRates
            l_PlanRates.ErrMsg = "Session Expired"
            PlanRatesList.Add(l_PlanRates)
            Return PlanRatesList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " age_from, age_to, gender DESC, effective_date DESC, termination_date ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            If expression.ColumnUniqueName = "effective_date" Or expression.ColumnUniqueName = "termination_date" Then
                If expression.FieldValue <> "" Then
                    If expression.FieldValue.IndexOf("-") < 0 Then
                        If expression.FieldValue.Length >= 6 Then
                            expression.FieldValue = expression.FieldValue.Substring(0, 2) + "-" + expression.FieldValue.Substring(2, 2) + "-" + expression.FieldValue.Substring(4)
                        End If
                    End If
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                    expression.FieldName = expression.ColumnUniqueName
                End If
            End If

            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        Try
            con.Open()
            query = " SELECT " & _
                        " pr.age_from " & _
                         " , pr.age_to " & _
                         " , pr.gender " & _
                         " , pr.coverage_amt " & _
                         " , pr.effective_date " & _
                         " , pr.termination_date " & _
                         " , pr.smoker_flag " & _
                         " , pr.benefit_amt " & _
                         " , pr.income_percentage " & _
                         " , pr.max_benefit_amt " & _
                         " , pr.min_benefit_amt " & _
                         " , pr.volume_computation_method " & _
                         " , pr.rounding_type " & _
                         " , pr.rounding_factor " & _
                         " , pr.annual_salary_divide_factor " & _
                         " , pr.benefit_unit " & _
                         " , pr.deductible_amount " & _
                         " , pr.salary_rounding_factor " & _
                         " , pr.fee_typ_id " & _
                         " , pr.pln_bil_id " & _
                         " , pr.pln_rte_id " & _
                         " , pr.rep_loc_id " & _
                    " FROM " & _
                        " plan_rates    pr " & _
                    " WHERE " & _
                         " pr.pln_bil_id = " & pln_bil_ID & _
                         " AND pr.rep_loc_id = " & rep_loc_id & _
                         " AND pr.fee_typ_id = " & fee_typ_id & _
                         l_filterExpression.ToUpper & _
                         sortExp
            cmd = New OracleCommand(query, con)

            daPlanRates.SelectCommand = cmd
            daPlanRates.Fill(dsPlanRates)

            For Each drPlanRates As DataRow In dsPlanRates.Tables(0).Rows
                l_PlanRates = New PlanRates
                l_PlanRates.age_from = drPlanRates("age_from").ToString
                l_PlanRates.age_to = drPlanRates("age_to").ToString
                l_PlanRates.gender = drPlanRates("gender").ToString
                l_PlanRates.coverage_amt = String.Format("{0:n4}", drPlanRates("coverage_amt"))
                l_PlanRates.effective_date = Format(drPlanRates("effective_date"), "MM-dd-yyyy")
                If drPlanRates("termination_date") Is DBNull.Value Then
                    l_PlanRates.termination_date = ""
                Else
                    l_PlanRates.termination_date = Format(drPlanRates("termination_date"), "MM-dd-yyyy")
                End If
                l_PlanRates.smoker_flag = drPlanRates("smoker_flag").ToString
                l_PlanRates.benefit_amt = drPlanRates("benefit_amt").ToString
                l_PlanRates.income_percentage = drPlanRates("income_percentage").ToString
                l_PlanRates.max_benefit_amt = String.Format("{0:n2}", drPlanRates("max_benefit_amt"))
                l_PlanRates.min_benefit_amt = String.Format("{0:n2}", drPlanRates("min_benefit_amt"))
                l_PlanRates.volume_computation_method = drPlanRates("volume_computation_method").ToString
                l_PlanRates.rounding_type = drPlanRates("rounding_type").ToString
                l_PlanRates.rounding_factor = drPlanRates("rounding_factor").ToString
                l_PlanRates.annual_salary_divide_factor = drPlanRates("annual_salary_divide_factor").ToString
                l_PlanRates.benefit_unit = drPlanRates("benefit_unit").ToString
                l_PlanRates.deductible_amount = String.Format("{0:n2}", drPlanRates("deductible_amount"))
                l_PlanRates.salary_rounding_factor = drPlanRates("salary_rounding_factor").ToString
                l_PlanRates.fee_typ_id = drPlanRates("fee_typ_id").ToString
                l_PlanRates.pln_bil_id = drPlanRates("pln_bil_id").ToString
                l_PlanRates.pln_rte_id = drPlanRates("pln_rte_id").ToString
                l_PlanRates.rep_loc_id = drPlanRates("rep_loc_id").ToString
                l_PlanRates.ErrMsg = "SUCCESS"
                PlanRatesList.Add(l_PlanRates)
            Next

        Catch ex As Exception
            l_PlanRates = New PlanRates
            l_PlanRates.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PlanRatesList.Add(l_PlanRates)
        Finally
            dsPlanRates.Clear()
            daPlanRates.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PlanRatesList
    End Function


    <WebMethod()> _
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.DoesNotContain
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.StartsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EndsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.Between
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.NotBetween
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.IsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.IsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                    Exit Select
                End If
        End Select
        Return New String(filterExpressionVal)
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

Public Class Plans
    Private _pln_id As Int32
    Private _grp_id As Int32
    Private _pln_typ_id As Int32
    Private _pln_num As String
    Private _description As String
    Private _effective_date As String
    Private _termination_date As String
    Private _pln_typ_code As String
    Private _pln_fnd_typ_code As String
    Private _rows_count As String
    Private _ErrMsg As String

    Public Property pln_id() As Int32
        Get
            Return Me._pln_id
        End Get
        Set(ByVal value As Int32)
            If Me._pln_id <> value Then
                Me._pln_id = value
            End If
        End Set
    End Property

    Public Property grp_id() As Int32
        Get
            Return Me._grp_id
        End Get
        Set(ByVal value As Int32)
            If Me._grp_id <> value Then
                Me._grp_id = value
            End If
        End Set
    End Property

    Public Property pln_typ_id() As Int32
        Get
            Return Me._pln_typ_id
        End Get
        Set(ByVal value As Int32)
            If Me._pln_typ_id <> value Then
                Me._pln_typ_id = value
            End If
        End Set
    End Property

    Public Property pln_num() As String
        Get
            Return Me._pln_num
        End Get
        Set(ByVal value As String)
            If Me._pln_num <> value Then
                Me._pln_num = value
            End If
        End Set
    End Property

    Public Property description() As String
        Get
            Return Me._description
        End Get
        Set(ByVal value As String)
            If Me._description <> value Then
                Me._description = value
            End If
        End Set
    End Property

    Public Property effective_date() As String
        Get
            Return Me._effective_date
        End Get
        Set(ByVal value As String)
            If Me._effective_date <> value Then
                Me._effective_date = value
            End If
        End Set
    End Property

    Public Property termination_date() As String
        Get
            Return Me._termination_date
        End Get
        Set(ByVal value As String)
            If Me._termination_date <> value Then
                Me._termination_date = value
            End If
        End Set
    End Property

    Public Property pln_typ_code() As String
        Get
            Return Me._pln_typ_code
        End Get
        Set(ByVal value As String)
            If Me._pln_typ_code <> value Then
                Me._pln_typ_code = value
            End If
        End Set
    End Property

    Public Property pln_fnd_typ_code() As String
        Get
            Return Me._pln_fnd_typ_code
        End Get
        Set(ByVal value As String)
            If Me._pln_fnd_typ_code <> value Then
                Me._pln_fnd_typ_code = value
            End If
        End Set
    End Property

    Public Property rows_count() As String
        Get
            Return Me._rows_count
        End Get
        Set(ByVal value As String)
            If Me._rows_count <> value Then
                Me._rows_count = value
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

Public Class PlanFeeTypes
    Private _receivable_flag As String
    Private _collect_clm_rsv_flag As String
    Private _claim_reserve_flag As String
    Private _pln_id As Int32
    Private _pln_fee_id As Int32
    Private _fee_typ_id As Int32
    Private _payable_to_carrier_flag As String
    Private _exclude_cobra_participant_flag As String
    Private _fee_code As String
    Private _description As String
    Private _ErrMsg As String

    Public Property receivable_flag() As String
        Get
            Return Me._receivable_flag
        End Get
        Set(ByVal value As String)
            If Me._receivable_flag <> value Then
                Me._receivable_flag = value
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

    Public Property pln_id() As Int32
        Get
            Return Me._pln_id
        End Get
        Set(ByVal value As Int32)
            If Me._pln_id <> value Then
                Me._pln_id = value
            End If
        End Set
    End Property

    Public Property pln_fee_id() As Int32
        Get
            Return Me._pln_fee_id
        End Get
        Set(ByVal value As Int32)
            If Me._pln_fee_id <> value Then
                Me._pln_fee_id = value
            End If
        End Set
    End Property

    Public Property fee_typ_id() As Int32
        Get
            Return Me._fee_typ_id
        End Get
        Set(ByVal value As Int32)
            If Me._fee_typ_id <> value Then
                Me._fee_typ_id = value
            End If
        End Set
    End Property

    Public Property payable_to_carrier_flag() As String
        Get
            Return Me._payable_to_carrier_flag
        End Get
        Set(ByVal value As String)
            If Me._payable_to_carrier_flag <> value Then
                Me._payable_to_carrier_flag = value
            End If
        End Set
    End Property

    Public Property exclude_cobra_participant_flag() As String
        Get
            Return Me._exclude_cobra_participant_flag
        End Get
        Set(ByVal value As String)
            If Me._exclude_cobra_participant_flag <> value Then
                Me._exclude_cobra_participant_flag = value
            End If
        End Set
    End Property

    Public Property fee_code() As String
        Get
            Return Me._fee_code
        End Get
        Set(ByVal value As String)
            If Me._fee_code <> value Then
                Me._fee_code = value
            End If
        End Set
    End Property

    Public Property description() As String
        Get
            Return Me._description
        End Get
        Set(ByVal value As String)
            If Me._description <> value Then
                Me._description = value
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

Public Class PlanFeeCaptions
    Private _summary_caption As String
    Private _summary_order As String
    Private _pln_id As Int32
    Private _pln_cvg_id As String
    Private _fee_typ_id As Int32
    Private _fee_cap_id As Int32
    Private _breakup_caption As String
    Private _breakup_order As String
    Private _volume_caption As String
    Private _volume_order As String
    Private _fee_code As String
    Private _ErrMsg As String


    Public Property summary_caption() As String
        Get
            Return Me._summary_caption
        End Get
        Set(ByVal value As String)
            If Me._summary_caption <> value Then
                Me._summary_caption = value
            End If
        End Set
    End Property

    Public Property summary_order() As String
        Get
            Return Me._summary_order
        End Get
        Set(ByVal value As String)
            If Me._summary_order <> value Then
                Me._summary_order = value
            End If
        End Set
    End Property

    Public Property pln_id() As Int32
        Get
            Return Me._pln_id
        End Get
        Set(ByVal value As Int32)
            If Me._pln_id <> value Then
                Me._pln_id = value
            End If
        End Set
    End Property

    Public Property pln_cvg_id() As String
        Get
            Return Me._pln_cvg_id
        End Get
        Set(ByVal value As String)
            If Me._pln_cvg_id <> value Then
                Me._pln_cvg_id = value
            End If
        End Set
    End Property

    Public Property fee_typ_id() As Int32
        Get
            Return Me._fee_typ_id
        End Get
        Set(ByVal value As Int32)
            If Me._fee_typ_id <> value Then
                Me._fee_typ_id = value
            End If
        End Set
    End Property

    Public Property fee_cap_id() As Int32
        Get
            Return Me._fee_cap_id
        End Get
        Set(ByVal value As Int32)
            If Me._fee_cap_id <> value Then
                Me._fee_cap_id = value
            End If
        End Set
    End Property

    Public Property breakup_caption() As String
        Get
            Return Me._breakup_caption
        End Get
        Set(ByVal value As String)
            If Me._breakup_caption <> value Then
                Me._breakup_caption = value
            End If
        End Set
    End Property

    Public Property breakup_order() As String
        Get
            Return Me._breakup_order
        End Get
        Set(ByVal value As String)
            If Me._breakup_order <> value Then
                Me._breakup_order = value
            End If
        End Set
    End Property

    Public Property volume_caption() As String
        Get
            Return Me._volume_caption
        End Get
        Set(ByVal value As String)
            If Me._volume_caption <> value Then
                Me._volume_caption = value
            End If
        End Set
    End Property

    Public Property volume_order() As String
        Get
            Return Me._volume_order
        End Get
        Set(ByVal value As String)
            If Me._volume_order <> value Then
                Me._volume_order = value
            End If
        End Set
    End Property

    Public Property fee_code() As String
        Get
            Return Me._fee_code
        End Get
        Set(ByVal value As String)
            If Me._fee_code <> value Then
                Me._fee_code = value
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

Public Class PlanCoverageTypes
    Private _pln_id As Int32
    Private _pln_cvg_id As Int32
    Private _cvg_typ_id As Int32
    Private _cvg_typ_code As String
    Private _description As String
    Private _ErrMsg As String

    Public Property pln_id() As Int32
        Get
            Return Me._pln_id
        End Get
        Set(ByVal value As Int32)
            If Me._pln_id <> value Then
                Me._pln_id = value
            End If
        End Set
    End Property

    Public Property pln_cvg_id() As Int32
        Get
            Return Me._pln_cvg_id
        End Get
        Set(ByVal value As Int32)
            If Me._pln_cvg_id <> value Then
                Me._pln_cvg_id = value
            End If
        End Set
    End Property

    Public Property cvg_typ_id() As Int32
        Get
            Return Me._cvg_typ_id
        End Get
        Set(ByVal value As Int32)
            If Me._cvg_typ_id <> value Then
                Me._cvg_typ_id = value
            End If
        End Set
    End Property

    Public Property cvg_typ_code() As String
        Get
            Return Me._cvg_typ_code
        End Get
        Set(ByVal value As String)
            If Me._cvg_typ_code <> value Then
                Me._cvg_typ_code = value
            End If
        End Set
    End Property

    Public Property description() As String
        Get
            Return Me._description
        End Get
        Set(ByVal value As String)
            If Me._description <> value Then
                Me._description = value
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

Public Class PlanRateSummations
    Private _rte_sum_id As Int32
    Private _pln_cvg_id As Int32
    Private _fee_typ_id As Int32
    Private _fee_code As String
    Private _description As String
    Private _ErrMsg As String

    Public Property rte_sum_id() As Int32
        Get
            Return Me._rte_sum_id
        End Get
        Set(ByVal value As Int32)
            If Me._rte_sum_id <> value Then
                Me._rte_sum_id = value
            End If
        End Set
    End Property

    Public Property pln_cvg_id() As Int32
        Get
            Return Me._pln_cvg_id
        End Get
        Set(ByVal value As Int32)
            If Me._pln_cvg_id <> value Then
                Me._pln_cvg_id = value
            End If
        End Set
    End Property

    Public Property fee_typ_id() As Int32
        Get
            Return Me._fee_typ_id
        End Get
        Set(ByVal value As Int32)
            If Me._fee_typ_id <> value Then
                Me._fee_typ_id = value
            End If
        End Set
    End Property

    Public Property fee_code() As String
        Get
            Return Me._fee_code
        End Get
        Set(ByVal value As String)
            If Me._fee_code <> value Then
                Me._fee_code = value
            End If
        End Set
    End Property

    Public Property description() As String
        Get
            Return Me._description
        End Get
        Set(ByVal value As String)
            If Me._description <> value Then
                Me._description = value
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

Public Class PlanCvgCaptions
    Private _summary_caption As String
    Private _summary_order As String
    Private _pln_id As Int32
    Private _pln_cvg_id As String
    Private _fee_typ_id As Int32
    Private _fee_cap_id As Int32
    Private _breakup_caption As String
    Private _breakup_order As String
    Private _volume_caption As String
    Private _volume_order As String
    Private _fee_code As String
    Private _cvg_typ_id As Int32
    Private _cvg_typ_code As String
    Private _ErrMsg As String


    Public Property summary_caption() As String
        Get
            Return Me._summary_caption
        End Get
        Set(ByVal value As String)
            If Me._summary_caption <> value Then
                Me._summary_caption = value
            End If
        End Set
    End Property

    Public Property summary_order() As String
        Get
            Return Me._summary_order
        End Get
        Set(ByVal value As String)
            If Me._summary_order <> value Then
                Me._summary_order = value
            End If
        End Set
    End Property

    Public Property pln_id() As Int32
        Get
            Return Me._pln_id
        End Get
        Set(ByVal value As Int32)
            If Me._pln_id <> value Then
                Me._pln_id = value
            End If
        End Set
    End Property

    Public Property pln_cvg_id() As String
        Get
            Return Me._pln_cvg_id
        End Get
        Set(ByVal value As String)
            If Me._pln_cvg_id <> value Then
                Me._pln_cvg_id = value
            End If
        End Set
    End Property

    Public Property fee_typ_id() As Int32
        Get
            Return Me._fee_typ_id
        End Get
        Set(ByVal value As Int32)
            If Me._fee_typ_id <> value Then
                Me._fee_typ_id = value
            End If
        End Set
    End Property

    Public Property fee_cap_id() As Int32
        Get
            Return Me._fee_cap_id
        End Get
        Set(ByVal value As Int32)
            If Me._fee_cap_id <> value Then
                Me._fee_cap_id = value
            End If
        End Set
    End Property

    Public Property breakup_caption() As String
        Get
            Return Me._breakup_caption
        End Get
        Set(ByVal value As String)
            If Me._breakup_caption <> value Then
                Me._breakup_caption = value
            End If
        End Set
    End Property

    Public Property breakup_order() As String
        Get
            Return Me._breakup_order
        End Get
        Set(ByVal value As String)
            If Me._breakup_order <> value Then
                Me._breakup_order = value
            End If
        End Set
    End Property

    Public Property volume_caption() As String
        Get
            Return Me._volume_caption
        End Get
        Set(ByVal value As String)
            If Me._volume_caption <> value Then
                Me._volume_caption = value
            End If
        End Set
    End Property

    Public Property volume_order() As String
        Get
            Return Me._volume_order
        End Get
        Set(ByVal value As String)
            If Me._volume_order <> value Then
                Me._volume_order = value
            End If
        End Set
    End Property

    Public Property fee_code() As String
        Get
            Return Me._fee_code
        End Get
        Set(ByVal value As String)
            If Me._fee_code <> value Then
                Me._fee_code = value
            End If
        End Set
    End Property

    Public Property cvg_typ_id() As Int32
        Get
            Return Me._cvg_typ_id
        End Get
        Set(ByVal value As Int32)
            If Me._cvg_typ_id <> value Then
                Me._cvg_typ_id = value
            End If
        End Set
    End Property

    Public Property cvg_typ_code() As String
        Get
            Return Me._cvg_typ_code
        End Get
        Set(ByVal value As String)
            If Me._cvg_typ_code <> value Then
                Me._cvg_typ_code = value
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

Public Class RepLocations
    Private _rep_loc_id As Int32
    Private _grp_id As Int32
    Private _rep_loc_code As String
    Private _description As String
    Private _ErrMsg As String

    Public Property rep_loc_id() As Int32
        Get
            Return Me._rep_loc_id
        End Get
        Set(ByVal value As Int32)
            If Me._rep_loc_id <> value Then
                Me._rep_loc_id = value
            End If
        End Set
    End Property

    Public Property grp_id() As Int32
        Get
            Return Me._grp_id
        End Get
        Set(ByVal value As Int32)
            If Me._grp_id <> value Then
                Me._grp_id = value
            End If
        End Set
    End Property

    Public Property rep_loc_code() As String
        Get
            Return Me._rep_loc_code
        End Get
        Set(ByVal value As String)
            If Me._rep_loc_code <> value Then
                Me._rep_loc_code = value
            End If
        End Set
    End Property

    Public Property description() As String
        Get
            Return Me._description
        End Get
        Set(ByVal value As String)
            If Me._description <> value Then
                Me._description = value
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

Public Class RateFeeTypes
    Private _fee_typ_id As Int32
    Private _fee_code As String
    Private _description As String
    Private _apply_per As String
    Private _ErrMsg As String

    Public Property fee_typ_id() As Int32
        Get
            Return Me._fee_typ_id
        End Get
        Set(ByVal value As Int32)
            If Me._fee_typ_id <> value Then
                Me._fee_typ_id = value
            End If
        End Set
    End Property

    Public Property fee_code() As String
        Get
            Return Me._fee_code
        End Get
        Set(ByVal value As String)
            If Me._fee_code <> value Then
                Me._fee_code = value
            End If
        End Set
    End Property

    Public Property description() As String
        Get
            Return Me._description
        End Get
        Set(ByVal value As String)
            If Me._description <> value Then
                Me._description = value
            End If
        End Set
    End Property

    Public Property apply_per() As String
        Get
            Return Me._apply_per
        End Get
        Set(ByVal value As String)
            If Me._apply_per <> value Then
                Me._apply_per = value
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

Public Class PlanRates
    Private _age_from As String
    Private _age_to As String
    Private _gender As String
    Private _coverage_amt As String
    Private _effective_date As String
    Private _termination_date As String
    Private _smoker_flag As String
    Private _benefit_amt As String
    Private _income_percentage As String
    Private _max_benefit_amt As String
    Private _min_benefit_amt As String
    Private _volume_computation_method As String
    Private _rounding_type As String
    Private _rounding_factor As String
    Private _annual_salary_divide_factor As String
    Private _benefit_unit As String
    Private _deductible_amount As String
    Private _salary_rounding_factor As String
    Private _fee_typ_id As Int32
    Private _pln_bil_id As Int32
    Private _pln_rte_id As Int32
    Private _rep_loc_id As Int32
    Private _ErrMsg As String

    Public Property age_from() As String
        Get
            Return Me._age_from
        End Get
        Set(ByVal value As String)
            If Me._age_from <> value Then
                Me._age_from = value
            End If
        End Set
    End Property

    Public Property age_to() As String
        Get
            Return Me._age_to
        End Get
        Set(ByVal value As String)
            If Me._age_to <> value Then
                Me._age_to = value
            End If
        End Set
    End Property

    Public Property gender() As String
        Get
            Return Me._gender
        End Get
        Set(ByVal value As String)
            If Me._gender <> value Then
                Me._gender = value
            End If
        End Set
    End Property

    Public Property coverage_amt() As String
        Get
            Return Me._coverage_amt
        End Get
        Set(ByVal value As String)
            If Me._coverage_amt <> value Then
                Me._coverage_amt = value
            End If
        End Set
    End Property

    Public Property effective_date() As String
        Get
            Return Me._effective_date
        End Get
        Set(ByVal value As String)
            If Me._effective_date <> value Then
                Me._effective_date = value
            End If
        End Set
    End Property

    Public Property termination_date() As String
        Get
            Return Me._termination_date
        End Get
        Set(ByVal value As String)
            If Me._termination_date <> value Then
                Me._termination_date = value
            End If
        End Set
    End Property

    Public Property smoker_flag() As String
        Get
            Return Me._smoker_flag
        End Get
        Set(ByVal value As String)
            If Me._smoker_flag <> value Then
                Me._smoker_flag = value
            End If
        End Set
    End Property

    Public Property benefit_amt() As String
        Get
            Return Me._benefit_amt
        End Get
        Set(ByVal value As String)
            If Me._benefit_amt <> value Then
                Me._benefit_amt = value
            End If
        End Set
    End Property

    Public Property income_percentage() As String
        Get
            Return Me._income_percentage
        End Get
        Set(ByVal value As String)
            If Me._income_percentage <> value Then
                Me._income_percentage = value
            End If
        End Set
    End Property

    Public Property max_benefit_amt() As String
        Get
            Return Me._max_benefit_amt
        End Get
        Set(ByVal value As String)
            If Me._max_benefit_amt <> value Then
                Me._max_benefit_amt = value
            End If
        End Set
    End Property

    Public Property min_benefit_amt() As String
        Get
            Return Me._min_benefit_amt
        End Get
        Set(ByVal value As String)
            If Me._min_benefit_amt <> value Then
                Me._min_benefit_amt = value
            End If
        End Set
    End Property

    Public Property volume_computation_method() As String
        Get
            Return Me._volume_computation_method
        End Get
        Set(ByVal value As String)
            If Me._volume_computation_method <> value Then
                Me._volume_computation_method = value
            End If
        End Set
    End Property

    Public Property rounding_type() As String
        Get
            Return Me._rounding_type
        End Get
        Set(ByVal value As String)
            If Me._rounding_type <> value Then
                Me._rounding_type = value
            End If
        End Set
    End Property

    Public Property rounding_factor() As String
        Get
            Return Me._rounding_factor
        End Get
        Set(ByVal value As String)
            If Me._rounding_factor <> value Then
                Me._rounding_factor = value
            End If
        End Set
    End Property

    Public Property annual_salary_divide_factor() As String
        Get
            Return Me._annual_salary_divide_factor
        End Get
        Set(ByVal value As String)
            If Me._annual_salary_divide_factor <> value Then
                Me._annual_salary_divide_factor = value
            End If
        End Set
    End Property

    Public Property benefit_unit() As String
        Get
            Return Me._benefit_unit
        End Get
        Set(ByVal value As String)
            If Me._benefit_unit <> value Then
                Me._benefit_unit = value
            End If
        End Set
    End Property

    Public Property deductible_amount() As String
        Get
            Return Me._deductible_amount
        End Get
        Set(ByVal value As String)
            If Me._deductible_amount <> value Then
                Me._deductible_amount = value
            End If
        End Set
    End Property

    Public Property salary_rounding_factor() As String
        Get
            Return Me._salary_rounding_factor
        End Get
        Set(ByVal value As String)
            If Me._salary_rounding_factor <> value Then
                Me._salary_rounding_factor = value
            End If
        End Set
    End Property

    Public Property fee_typ_id() As Int32
        Get
            Return Me._fee_typ_id
        End Get
        Set(ByVal value As Int32)
            If Me._fee_typ_id <> value Then
                Me._fee_typ_id = value
            End If
        End Set
    End Property

    Public Property pln_bil_id() As Int32
        Get
            Return Me._pln_bil_id
        End Get
        Set(ByVal value As Int32)
            If Me._pln_bil_id <> value Then
                Me._pln_bil_id = value
            End If
        End Set
    End Property

    Public Property pln_rte_id() As Int32
        Get
            Return Me._pln_rte_id
        End Get
        Set(ByVal value As Int32)
            If Me._pln_rte_id <> value Then
                Me._pln_rte_id = value
            End If
        End Set
    End Property

    Public Property rep_loc_id() As Int32
        Get
            Return Me._rep_loc_id
        End Get
        Set(ByVal value As Int32)
            If Me._rep_loc_id <> value Then
                Me._rep_loc_id = value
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