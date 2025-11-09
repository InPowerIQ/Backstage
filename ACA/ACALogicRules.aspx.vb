''
''   Who                    When                What  
'' ----------            -----------           -------
'' Divya V              03-Mar-2020            Cloud Migration - Changed Varchar as char with size 2000
''
'' Priyadharshini P     15-Jan-2021            Changed char size as 500 for Cloud Migration
'' ===========================================================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient

Partial Class ACA_ACALogicRules
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_logicRulID As String
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsAcaCoverages.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsAcaSafeHarbors.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsACALogicRules.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
       
    End Sub

    Protected Sub rgACALogicRules_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACALogicRules.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_logicRulID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("aca_log_rul_id").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_logicRulID = ""
        End If

        
        If e.CommandName = "Edit" Or e.CommandName = "Delete" Then
            hfCovId.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CvgId").ToString()
            hfSafeHarborId.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SafeHarborId").ToString()
        ElseIf e.CommandName = "InitInsert" Then
            hfCovId.Value = ""
            hfSafeHarborId.Value = ""
            rgACALogicRules.AllowFilteringByColumn = False
            ClearFilterExpression(rgACALogicRules)
            rgACALogicRules.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_ACA_log_rul_id As String = ""
            Dim FTEEquivalentType As String = ""
            Dim ACAFundTypeCode As String = ""
            Dim EmploymentStatus As String = ""
            Dim CoveredMonth As String = ""
            Dim CoveredEOM As String = ""
            Dim WaitingPeriod As String = ""
            Dim COBRARetireeType As String = ""
            Dim Union As String = ""
            Dim AdminError As String = ""
            Dim AdminErrorText As String = ""
            Dim Line14 As String = ""
            Dim Line15 As String = ""
            Dim Line16 As String = ""
            Dim EffDate As String = ""
            Dim TermDate As String = ""
            Dim l_mode As String = ""
            If e.CommandName = "PerformInsert" Then
                l_ACA_log_rul_id = ""
                FTEEquivalentType = DirectCast(e.Item.FindControl("rcbFTEEquivalentType"), RadComboBox).SelectedValue
                ACAFundTypeCode = DirectCast(e.Item.FindControl("rcbACAFundTypeCode"), RadComboBox).SelectedValue
                EmploymentStatus = DirectCast(e.Item.FindControl("rcbEmploymentStatus"), RadComboBox).SelectedValue
                CoveredMonth = IIf(DirectCast(e.Item.FindControl("cbCoveredMonth"), CheckBox).Checked, "Y", "N")
                CoveredEOM = IIf(DirectCast(e.Item.FindControl("cbCoveredEOM"), CheckBox).Checked, "Y", "N")
                WaitingPeriod = IIf(DirectCast(e.Item.FindControl("cbWaitingPeriod"), CheckBox).Checked, "Y", "N")
                COBRARetireeType = DirectCast(e.Item.FindControl("rcbCOBRARetireeType"), RadComboBox).SelectedValue
                Union = IIf(DirectCast(e.Item.FindControl("cbUnion"), CheckBox).Checked, "Y", "N")
                AdminError = IIf(DirectCast(e.Item.FindControl("cbAdminError"), CheckBox).Checked, "Y", "N")
                AdminErrorText = DirectCast(e.Item.FindControl("rtbAdminErrorText"), RadTextBox).Text
                Line14 = DirectCast(e.Item.FindControl("rcbLine14"), RadComboBox).Text
                Line15 = DirectCast(e.Item.FindControl("rcbLine15"), RadComboBox).SelectedValue
                Line16 = DirectCast(e.Item.FindControl("rcbLine16"), RadComboBox).Text
                If Not DirectCast(e.Item.FindControl("rdpEffDate"), RadDatePicker).SelectedDate Is Nothing Then
                    EffDate = Format(DirectCast(e.Item.FindControl("rdpEffDate"), RadDatePicker).SelectedDate, "dd-MMM-yyyy")
                End If
                If Not DirectCast(e.Item.FindControl("rdpTermDate"), RadDatePicker).SelectedDate Is Nothing Then
                    TermDate = Format(DirectCast(e.Item.FindControl("rdpTermDate"), RadDatePicker).SelectedDate, "dd-MMM-yyyy")
                End If
                l_mode = "INSERT"
            ElseIf e.CommandName = "Update" Then
                l_ACA_log_rul_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("aca_log_rul_id").ToString()
                FTEEquivalentType = DirectCast(e.Item.FindControl("rcbFTEEquivalentType"), RadComboBox).SelectedValue
                ACAFundTypeCode = DirectCast(e.Item.FindControl("rcbACAFundTypeCode"), RadComboBox).SelectedValue
                EmploymentStatus = DirectCast(e.Item.FindControl("rcbEmploymentStatus"), RadComboBox).SelectedValue
                CoveredMonth = IIf(DirectCast(e.Item.FindControl("cbCoveredMonth"), CheckBox).Checked, "Y", "N")
                CoveredEOM = IIf(DirectCast(e.Item.FindControl("cbCoveredEOM"), CheckBox).Checked, "Y", "N")
                WaitingPeriod = IIf(DirectCast(e.Item.FindControl("cbWaitingPeriod"), CheckBox).Checked, "Y", "N")
                COBRARetireeType = DirectCast(e.Item.FindControl("rcbCOBRARetireeType"), RadComboBox).SelectedValue
                Union = IIf(DirectCast(e.Item.FindControl("cbUnion"), CheckBox).Checked, "Y", "N")
                AdminError = IIf(DirectCast(e.Item.FindControl("cbAdminError"), CheckBox).Checked, "Y", "N")
                AdminErrorText = DirectCast(e.Item.FindControl("rtbAdminErrorText"), RadTextBox).Text
                Line14 = DirectCast(e.Item.FindControl("rcbLine14"), RadComboBox).Text
                Line15 = DirectCast(e.Item.FindControl("rcbLine15"), RadComboBox).SelectedValue
                Line16 = DirectCast(e.Item.FindControl("rcbLine16"), RadComboBox).Text
                If Not DirectCast(e.Item.FindControl("rdpEffDate"), RadDatePicker).SelectedDate Is Nothing Then
                    EffDate = Format(DirectCast(e.Item.FindControl("rdpEffDate"), RadDatePicker).SelectedDate, "dd-MMM-yyyy")
                End If
                If Not DirectCast(e.Item.FindControl("rdpTermDate"), RadDatePicker).SelectedDate Is Nothing Then
                    TermDate = Format(DirectCast(e.Item.FindControl("rdpTermDate"), RadDatePicker).SelectedDate, "dd-MMM-yyyy")
                End If
                l_mode = "UPDATE"
            ElseIf e.CommandName = "Delete" Then
                l_ACA_log_rul_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("aca_log_rul_id").ToString()
                l_mode = "DELETE"
            End If
            LogicRules_Insert_Update_Delete(l_ACA_log_rul_id, FTEEquivalentType, ACAFundTypeCode, EmploymentStatus, CoveredMonth, CoveredEOM, WaitingPeriod, COBRARetireeType, Union, AdminError, AdminErrorText, Line14, Line15, Line16, EffDate, TermDate, l_mode)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgACALogicRules.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgACALogicRules.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgACALogicRules.AllowFilteringByColumn = True
            ClearFilterExpression(rgACALogicRules)
            rgACALogicRules.Rebind()
            TryCast(rgACALogicRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgACALogicRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgACALogicRules.AllowFilteringByColumn = False
            rgACALogicRules.Rebind()
            TryCast(rgACALogicRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgACALogicRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgACALogicRules)
        End If
    End Sub

    Protected Sub LogicRules_Insert_Update_Delete(ByVal l_ACA_log_rul_id As String, ByVal FTEEquivalentType As String, ByVal ACAFundTypeCode As String, ByVal EmploymentStatus As String, ByVal CoveredMonth As String, ByVal CoveredEOM As String, ByVal WaitingPeriod As String, ByVal COBRARetireeType As String, ByVal Union As String, ByVal AdminError As String, ByVal AdminErrorText As String, ByVal Line14 As String, ByVal Line15 As String, ByVal Line16 As String, ByVal EffDate As String, ByVal TermDate As String, ByVal l_mode As String)
        Dim ACACoverageCode As String = IIf(hfCovId.Value = "", "0", hfCovId.Value)
        Dim ACASafeCode As String = IIf(hfSafeHarborId.Value = "", "0", hfSafeHarborId.Value)
        Dim ACA_log_rul_ID As New OracleParameter
        Dim ErrMsg As OracleParameter
        Try
            Dim query As String = " DECLARE   " & _
                                            "    l_aca_log_rul_id    NUMBER := :P_ACA_LOG_RUL_ID ; " & _
                                             "   l_err_point         NUMBER := 0 ; " & _
                                            "BEGIN " & _
                                            "    IF :P_MODE = 'INSERT' THEN " & _
                                            "        l_err_point := 1 ; " & _
                                            "      /*  -- Logic Rules */" & _
                                            "        INSERT INTO " & _
                                            "            aca_logic_rules (  " & _
                                            "                fte_equivalent_type " & _
                                            "                , aca_fund_typ_code   " & _
                                            "                , employment_status " & _
                                            "                , covered_month_flag " & _
                                            "                , covered_eom_flag    " & _
                                            "                , waiting_period_flag " & _
                                            "                , cobra_retiree_type " & _
                                            "                , union_flag        " & _
                                            "                , admin_error_flag       " & _
                                            "                , admin_error_text       " & _
                                            "                , line_14                " & _
                                            "                , line_15                " & _
                                            "                , line_16                " & _
                                            "                , effective_date " & _
                                            "                , termination_date " & _
                                            "                ) " & _
                                            "            VALUES ( " & _
                                            "                :P_FTE_EQUIVALENT_TYPE     " & _
                                            "                , :P_ACA_FUND_TYP_CODE     " & _
                                            "                , :P_EMPLOYMENT_STATUS      " & _
                                            "                , :P_COVERED_MONTH_FLAG     " & _
                                            "                , :P_COVERED_EOM_FLAG       " & _
                                            "                , :P_WAITING_PERIOD_FLAG    " & _
                                            "                , :P_COBRA_RETIREE_TYPE     " & _
                                            "                , :P_UNION_FLAG             " & _
                                            "                , :P_ADMIN_ERROR_FLAG       " & _
                                            "                , :P_ADMIN_ERROR_TEXT       " & _
                                            "                , :P_LINE_14                " & _
                                            "                , :P_LINE_15                " & _
                                            "                , :P_LINE_16                " & _
                                            "                , :P_EFFECTIVE_DATE " & _
                                            "                , :P_TERMINATION_DATE " & _
                                            "                )  " & _
                                            "            RETURNING " & _
                                            "                aca_log_rul_id " & _
                                            "            INTO " & _
                                            "                l_aca_log_rul_id ; " & _
                                            "               :P_ACA_LOG_RUL_ID := l_aca_log_rul_id ; " & _
                                            "    ELSIF :P_MODE = 'UPDATE' THEN " & _
                                            "        l_err_point := 2 ; " & _
                                            "        UPDATE " & _
                                            "            aca_logic_rules " & _
                                            "        SET  " & _
                                            "            fte_equivalent_type = :P_FTE_EQUIVALENT_TYPE  " & _
                                            "            , aca_fund_typ_code = :P_ACA_FUND_TYP_CODE     " & _
                                            "            , employment_status = :P_EMPLOYMENT_STATUS       " & _
                                            "            , covered_month_flag = :P_COVERED_MONTH_FLAG     " & _
                                            "            , covered_eom_flag = :P_COVERED_EOM_FLAG      " & _
                                            "            , waiting_period_flag = :P_WAITING_PERIOD_FLAG    " & _
                                            "            , cobra_retiree_type = :P_COBRA_RETIREE_TYPE     " & _
                                            "            , union_flag = :P_UNION_FLAG             " & _
                                            "            , admin_error_flag = :P_ADMIN_ERROR_FLAG      " & _
                                            "            , admin_error_text = :P_ADMIN_ERROR_TEXT       " & _
                                            "            , line_14 = :P_LINE_14                " & _
                                            "            , line_15 = :P_LINE_15                " & _
                                            "            , line_16 = :P_LINE_16                " & _
                                            "            , effective_date = :P_EFFECTIVE_DATE " & _
                                            "            , termination_date = :P_TERMINATION_DATE " & _
                                            "        WHERE " & _
                                            "            aca_log_rul_id = l_aca_log_rul_id ; " & _
                                            "        l_err_point := 3 ; " & _
                                            "        DELETE FROM aca_cvg_rules WHERE aca_log_rul_id = l_aca_log_rul_id AND aca_cov_id NOT IN (" & ACACoverageCode & ") ;    " & _
                                            "        l_err_point := 4 ; " & _
                                            "        DELETE FROM aca_safe_harbor_rules WHERE aca_log_rul_id = l_aca_log_rul_id AND aca_safe_har_cod_id NOT IN (" & ACASafeCode & ") ;    " & _
                                            "    ELSIF :P_MODE = 'DELETE' THEN  " & _
                                            "        l_err_point := 5 ; " & _
                                            "        DELETE FROM aca_cvg_rules WHERE aca_log_rul_id = l_aca_log_rul_id ; " & _
                                            "        l_err_point := 6 ; " & _
                                            "        DELETE FROM aca_safe_harbor_rules WHERE aca_log_rul_id = l_aca_log_rul_id ; " & _
                                            "        l_err_point := 7 ; " & _
                                            "        DELETE FROM aca_logic_rules WHERE aca_log_rul_id = l_aca_log_rul_id ; " & _
                                            "        GOTO output ; " & _
                                            "    END IF ; " & _
                                            "    l_err_point := 8 ; " & _
                                            "    /* -- Coverage Rules */ " & _
                                            "    INSERT INTO  " & _
                                            "        aca_cvg_rules ( " & _
                                            "            aca_cov_id " & _
                                            "            , aca_log_rul_id " & _
                                            "            ) " & _
                                            "        SELECT " & _
                                            "            aca_cov_id " & _
                                            "            , l_aca_log_rul_id  " & _
                                            "        FROM " & _
                                            "            aca_coverages " & _
                                            "        WHERE " & _
                                            "            aca_cov_id IN (" & ACACoverageCode & ") " & _
                                            "            AND " & _
                                            "                (    " & _
                                            "                    :P_MODE = 'INSERT' " & _
                                            "                OR    " & _
                                            "                    ( " & _
                                            "                        :P_MODE = 'UPDATE' " & _
                                            "                    AND " & _
                                            "                        aca_cov_id NOT IN (SELECT aca_cov_id FROM aca_cvg_rules " & _
                                            "                                            WHERE aca_log_rul_id = l_aca_log_rul_id) " & _
                                            "                    ) " & _
                                            "                ) ;   " & _
                                            "   l_err_point := 9 ; " & _
                                            "    /* -- Safe Harbor Rules */  " & _
                                            "    INSERT INTO " & _
                                            "        aca_safe_harbor_rules ( " & _
                                            "            aca_safe_har_cod_id " & _
                                            "            , aca_log_rul_id " & _
                                            "            ) " & _
                                            "        SELECT " & _
                                            "            aca_safe_har_cod_id " & _
                                            "            , l_aca_log_rul_id " & _
                                            "        FROM " & _
                                            "            aca_safe_harbor_codes " & _
                                            "        WHERE " & _
                                            "            aca_safe_har_cod_id IN (" & ACASafeCode & ") " & _
                                            "            AND " & _
                                            "                (    " & _
                                            "                    :P_MODE = 'INSERT' " & _
                                            "                OR    " & _
                                            "                    ( " & _
                                            "                        :P_MODE = 'UPDATE'  " & _
                                            "                    AND " & _
                                            "                        aca_safe_har_cod_id NOT IN (SELECT aca_safe_har_cod_id FROM aca_safe_harbor_rules  " & _
                                            "                                                    WHERE aca_log_rul_id = l_aca_log_rul_id) " & _
                                            "                    ) " & _
                                            "                ) ; " & _
                                            "    <<output>>        " & _
                                            "    :P_MESSAGE := 'SUCCESS' ; " & _
                                            " EXCEPTION " & _
                                            "    WHEN OTHERS THEN " & _
                                            "        :P_MESSAGE := 'ERROR ' || l_err_point || ' - ' || SQLERRM ; " & _
                                            "        ROLLBACK ; " & _
                                            " END ;    "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            ACA_log_rul_ID = New OracleParameter("P_ACA_LOG_RUL_ID", OracleType.Number, 10)
            ACA_log_rul_ID.Direction = ParameterDirection.InputOutput
            If l_ACA_log_rul_id = "" Then
                ACA_log_rul_ID.Value = DBNull.Value
            Else
                ACA_log_rul_ID.Value = l_ACA_log_rul_id
            End If
            cmd.Parameters.Add(ACA_log_rul_ID)
            cmd.Parameters.Add("P_FTE_EQUIVALENT_TYPE", OracleType.VarChar, 10).Value = FTEEquivalentType
            cmd.Parameters.Add("P_ACA_FUND_TYP_CODE", OracleType.VarChar, 10).Value = ACAFundTypeCode
            cmd.Parameters.Add("P_EMPLOYMENT_STATUS", OracleType.VarChar, 10).Value = EmploymentStatus
            cmd.Parameters.Add("P_COVERED_MONTH_FLAG", OracleType.VarChar, 1).Value = CoveredMonth
            cmd.Parameters.Add("P_COVERED_EOM_FLAG", OracleType.VarChar, 1).Value = CoveredEOM
            cmd.Parameters.Add("P_WAITING_PERIOD_FLAG", OracleType.VarChar, 1).Value = WaitingPeriod
            cmd.Parameters.Add("P_COBRA_RETIREE_TYPE", OracleType.VarChar, 10).Value = COBRARetireeType
            cmd.Parameters.Add("P_UNION_FLAG", OracleType.VarChar, 1).Value = Union
            cmd.Parameters.Add("P_ADMIN_ERROR_FLAG", OracleType.VarChar, 6).Value = AdminError
            cmd.Parameters.Add("P_ADMIN_ERROR_TEXT", OracleType.VarChar, 255).Value = AdminErrorText
            cmd.Parameters.Add("P_LINE_14", OracleType.VarChar, 10).Value = Line14
            cmd.Parameters.Add("P_LINE_15", OracleType.VarChar, 10).Value = Line15
            cmd.Parameters.Add("P_LINE_16", OracleType.VarChar, 5).Value = Line16
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(EffDate <> "", EffDate, DBNull.Value)
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = IIf(TermDate <> "", TermDate, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            Else
                If l_mode = "INSERT" Or l_mode = "UPDATE" Then
                    l_logicRulID = ACA_log_rul_ID.Value.ToString
                End If
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rgACALogicRules_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgACALogicRules.ItemDataBound
        Dim cmdItem As GridCommandItem = DirectCast(rgACALogicRules.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            'Hide edit and delete button while insert/edit
            If rgACALogicRules.EditIndexes.Count > 0 Or rgACALogicRules.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("ACALogicRulesEdit").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("Deletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddACALogicRule"), LinkButton)
                lnkAddBtn.Text = "Edit FTE Equivalent Type : " + DataBinder.Eval(e.Item.DataItem, "fte_equivalent_type").ToString
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        'Hide add new record button while insert
        If e.Item.OwnerTableView.IsItemInserted Then
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddACALogicRule"), LinkButton)
            lnkAddBtn.OnClientClick = "return false"
            lnkAddBtn.Style.Add("Cursor", "default")
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgACALogicRules.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("fte_equivalent_type").FindControl("rcbFTEEquivalentType"), RadComboBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 18
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 19
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgACALogicRules.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("fte_equivalent_type").FindControl("rcbFTEEquivalentType"), RadComboBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 18
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 19
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgACALogicRules_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgACALogicRules.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgACALogicRules_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgACALogicRules.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgACALogicRules_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgACALogicRules.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgACALogicRules_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgACALogicRules.PreRender
        If l_logicRulID = "" Then
            If rgACALogicRules.Items.Count > 0 And rgACALogicRules.EditIndexes.Count = 0 And Not rgACALogicRules.MasterTableView.IsItemInserted And rgACALogicRules.SelectedIndexes.Count = 0 Then
                rgACALogicRules.Items(0).Selected = True
                rgACALogicRules.SelectedIndexes.Add(0)
            End If
        Else
            If rgACALogicRules.MasterTableView.FindItemByKeyValue("aca_log_rul_id", Convert.ToDecimal(l_logicRulID)) IsNot Nothing Then
                rgACALogicRules.MasterTableView.FindItemByKeyValue("aca_log_rul_id", Convert.ToDecimal(l_logicRulID)).Selected = True
            End If
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgACALogicRules.AllowFilteringByColumn Then
                TryCast(rgACALogicRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgACALogicRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgACALogicRules.AllowFilteringByColumn Then
                TryCast(rgACALogicRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgACALogicRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgACALogicRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgACALogicRules.MasterTableView.GetColumn("aca_log_rul_id").CurrentFilterValue = "" Then
            rgACALogicRules.MasterTableView.GetColumn("aca_log_rul_id").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgACALogicRules.MasterTableView.GetColumn("CvgCode").CurrentFilterValue = "" Then
            rgACALogicRules.MasterTableView.GetColumn("CvgCode").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACALogicRules.MasterTableView.GetColumn("SafeHarborCode").CurrentFilterValue = "" Then
            rgACALogicRules.MasterTableView.GetColumn("SafeHarborCode").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACALogicRules.MasterTableView.GetColumn("SafeHarborCode").CurrentFilterValue = "" Then
            rgACALogicRules.MasterTableView.GetColumn("SafeHarborCode").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACALogicRules.MasterTableView.GetColumn("admin_error_text").CurrentFilterValue = "" Then
            rgACALogicRules.MasterTableView.GetColumn("admin_error_text").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACALogicRules.MasterTableView.GetColumn("admin_error_text").CurrentFilterValue = "" Then
            rgACALogicRules.MasterTableView.GetColumn("admin_error_text").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACALogicRules.MasterTableView.GetColumn("line_14").CurrentFilterValue = "" Then
            rgACALogicRules.MasterTableView.GetColumn("line_14").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACALogicRules.MasterTableView.GetColumn("line_16").CurrentFilterValue = "" Then
            rgACALogicRules.MasterTableView.GetColumn("line_16").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACALogicRules.MasterTableView.GetColumn("effective_date").CurrentFilterValue = "" Then
            rgACALogicRules.MasterTableView.GetColumn("effective_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgACALogicRules.MasterTableView.GetColumn("termination_date").CurrentFilterValue = "" Then
            rgACALogicRules.MasterTableView.GetColumn("termination_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub
End Class
