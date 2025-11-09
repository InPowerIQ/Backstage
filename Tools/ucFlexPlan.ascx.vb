'' ===============================================================================================================================================================================
'' ===============================================================================================================================================================================
''  Purpose:  To Insert/Update the Contacts for the Reporting Locations, Plans
''
''  Parameters:1. hfFlexPlanId        - "PLN_ID" ' Need to pass which type of foreign key need to be use 
''  Parameters:1. hfPlanPeriod        - To Take Plan Effective and Termination date
''===============================================================================================================================================================================

'' This user control is being called from the following pages:
'' 
'' Page Name                 Menu Name                           Created By
'' ------------------       --------------------------------     ------------------------------------------
'' SetUpPlans.aspx           Plans                                Balkis
''================================================================================================================================================================================
'' Modification History:
'' 
''
''  Who             When            What
'' --------         ---------       ------------------------------------------
''
'' Shahithya        20-May-2015     User Control for Displaying Flex Based on Plans
'' Shahithya        24-Aug-2015     ConnectionStrings -Changes
'' Shahithya        17-Sep-2015     RadComboBox Changes (Added Filter="Startswith" Property)
'' Anandhi          02-Oct-2015     Model Name = ucFlexPlanModel
'' Shahithya        02-Nov-2015     To Remove REfresh Text
''
''=============================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient

Partial Class Tools_ucFlexPlan
    Inherits System.Web.UI.UserControl
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_Connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsGroups.asmx"))
        edsPlanPayrolCycles.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucFlexPlanModel")
        edsCycleTypes.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucFlexPlanModel")
        edsPlanFlexBenefit.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucFlexPlanModel")
        edsPlanTypes.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucFlexPlanModel")
        edsPlanClaimInfo.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucFlexPlanModel")
        edsBankAccounts.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucFlexPlanModel")
        edsFlexBenefitPlanTypes.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucFlexPlanModel")
        edsFlexBeneTypes.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucFlexPlanModel")
        edsFlexPayableInelCodes.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucFlexPlanModel")
        edsIneligibleCodes.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucFlexPlanModel")
        con.ConnectionString = l_Connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        If Request("Context") = "View" Then
            rgPlnPayrolCycle.MasterTableView.Columns.FindByUniqueName("FlexPlanEditCmdColumn").Visible = False
            rgPlnPayrolCycle.MasterTableView.Columns.FindByUniqueName("DeleteFlexPlans").Visible = False
            rgPlanFlexBenefits.MasterTableView.Columns.FindByUniqueName("FlexBeneEditCmdColumn").Visible = False
            rgPlanFlexBenefits.MasterTableView.Columns.FindByUniqueName("DeleteFlexBenefPlans").Visible = False
            rgPaidPlnTypes.MasterTableView.Columns.FindByUniqueName("EditPaidPlansTypes").Visible = False
            rgPaidPlnTypes.MasterTableView.Columns.FindByUniqueName("DeletePaidPlansTypes").Visible = False
            rgPaidInelCodes.MasterTableView.Columns.FindByUniqueName("EditPaidInelCodes").Visible = False
            rgPaidInelCodes.MasterTableView.Columns.FindByUniqueName("DeletePaidInelCodes").Visible = False
        End If

    End Sub

    Protected Sub edsPlanPayrolCycles_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPlanPayrolCycles.Inserted
        Dim pln_cyc_id As Int32
        Dim eff_date As String = ""
        Dim term_date As String
        Dim PlnTerm As String = hfPlanPeriod.Value.Split("|")(1)
        Dim day_week As String = ""
        Dim day_month As Integer
        Dim day_semi_month As Integer
        Dim l_FlexPlan = TryCast(e.Entity, ucFlexPlanModel.PLAN_PAYROLL_CYCLES)
        If DirectCast(e.Entity, ucFlexPlanModel.PLAN_PAYROLL_CYCLES).TERMINATION_DATE IsNot Nothing Then
            term_date = DirectCast(e.Entity, ucFlexPlanModel.PLAN_PAYROLL_CYCLES).TERMINATION_DATE
        Else
            term_date = ""
        End If
        If Not l_FlexPlan Is Nothing Then
            pln_cyc_id = DirectCast(e.Entity, ucFlexPlanModel.PLAN_PAYROLL_CYCLES).PLN_CYC_ID
            eff_date = DirectCast(e.Entity, ucFlexPlanModel.PLAN_PAYROLL_CYCLES).EFFECTIVE_DATE
            day_week = IIf(DirectCast(e.Entity, ucFlexPlanModel.PLAN_PAYROLL_CYCLES).DAY_OF_WEEK Is Nothing, DBNull.Value.ToString, DirectCast(e.Entity, ucFlexPlanModel.PLAN_PAYROLL_CYCLES).DAY_OF_WEEK)
            day_semi_month = IIf(DirectCast(e.Entity, ucFlexPlanModel.PLAN_PAYROLL_CYCLES).DAY_OF_MONTH_SEMI Is Nothing, 0, DirectCast(e.Entity, ucFlexPlanModel.PLAN_PAYROLL_CYCLES).DAY_OF_MONTH_SEMI)
            day_month = IIf(DirectCast(e.Entity, ucFlexPlanModel.PLAN_PAYROLL_CYCLES).DAY_OF_MONTH Is Nothing, 0, DirectCast(e.Entity, ucFlexPlanModel.PLAN_PAYROLL_CYCLES).DAY_OF_MONTH)
        End If
        ' Calling Named Routines post_insert
        populate_payroll_schedule(pln_cyc_id, eff_date, term_date, PlnTerm, day_week, day_month, day_semi_month)

    End Sub

    Public Sub populate_payroll_schedule(ByVal PlnCyc As String, ByVal PayEffDate As String, ByVal PayTermDate As String, ByVal PlnTermDate As String, ByVal PayDayofWeek As String, ByVal PayDayOfMonth As Integer, ByVal PayDayofsemiMonth As Integer)
        con.ConnectionString = l_Connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Try
            con.Open()
            Dim sQuery As String = "BEGIN " & _
                                            " flex_pkg.create_plan_pay_sch(:P_PLN_CYC_ID, TRUNC(:P_EFFECTIVE_DATE), TRUNC(NVL(:P_TERMINATION_DATE, :P_PLN_TERMINATION_DATE)), :P_DAY_OF_WEEK, :P_DAY_OF_MONTH, :P_DAY_OF_MONTH_SEMI) ; " & _
                                   " END; "

            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_CYC_ID", OracleType.Number, 10).Value = PlnCyc
            cmd.Parameters.Add("P_PLN_TERMINATION_DATE", OracleType.DateTime).Value = PlnTermDate
            cmd.Parameters.Add("P_DAY_OF_WEEK", OracleType.VarChar, 10).Value = PayDayofWeek
            cmd.Parameters.Add("P_DAY_OF_MONTH", OracleType.Number, 2).Value = PayDayOfMonth
            cmd.Parameters.Add("P_DAY_OF_MONTH_SEMI", OracleType.Number, 2).Value = PayDayofsemiMonth

            If PayEffDate = "" Then
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                Dim l_Eff As DateTime = Convert.ToDateTime(PayEffDate)
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = Format(l_Eff, "dd-MMM-yyyy")
            End If

            If PayTermDate = "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                Dim l_Term As DateTime = Convert.ToDateTime(PayTermDate)
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = Format(l_Term, "dd-MMM-yyyy")
            End If
            cmd.ExecuteNonQuery()
            con.Close()
        Catch ex As Exception
            If ex.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rgPlnPayrolCycle_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPlnPayrolCycle.ItemDataBound
        'To select first record
        If rgPlnPayrolCycle.MasterTableView.Items.Count <> 0 And rgPlnPayrolCycle.MasterTableView.IsItemInserted <> True Then
            If rgPlnPayrolCycle.SelectedIndexes.Count = 0 And rgPlnPayrolCycle.EditIndexes.Count = 0 Then
                rgPlnPayrolCycle.SelectedIndexes.Add(0)
                rgPlnPayrolCycle.MasterTableView.Items(0).Selected = True
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPlnPayrolCycle.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("FlexPlanEditCmdColumn").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgPlnPayrolCycle.EditIndexes.Count > 0 Or rgPlnPayrolCycle.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteFlexPlans").Controls(0), ImageButton).Visible = False
                    Dim rbPayrolSchedule As RadButton = TryCast(e.Item.FindControl("rbPayrolSchedule"), RadButton)
                    rbPayrolSchedule.Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem.FindControl("rbPayrolSchedule"), RadButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Payroll Cycle : " + DataBinder.Eval(e.Item.DataItem, "CYCLE_TYPES.CYC_TYP_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim rbPayrolSchedule As RadButton = TryCast(e.Item.FindControl("rbPayrolSchedule"), RadButton)
                rbPayrolSchedule.Visible = False
                lnkinsBtn.Text = "Add Payroll Cycle"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPlnPayrolCycle.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbCycleType"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 17
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 18
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPlnPayrolCycle.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("lblEditCycleType"), Label).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 17
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 18
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgPlnPayrolCycle, "Payroll Cycles")
        End If

    End Sub

    Protected Sub rgPlnPayrolCycle_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPlnPayrolCycle.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlnPayrolCycle_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPlnPayrolCycle.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlnPayrolCycle_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPlnPayrolCycle.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
        Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        lnkinsBtn.Text = heading
        lnkinsBtn.OnClientClick = "return false"
        lnkinsBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub rgPlanFlexBenefits_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlanFlexBenefits.ItemCommand
        Dim cbFlexIntFlag As CheckBox = DirectCast(e.Item.FindControl("cbFlexIntFlag"), CheckBox)
        Dim cbAlwContriFlg As CheckBox = DirectCast(e.Item.FindControl("cbAlwContriFlg"), CheckBox)
        Dim cbAlwOverdrFlg As CheckBox = DirectCast(e.Item.FindControl("cbAlwOverdrFlg"), CheckBox)
        Dim cbAlwRollFlg As CheckBox = DirectCast(e.Item.FindControl("cbAlwRollFlg"), CheckBox)
        Dim cbAlwDiffFlg As CheckBox = DirectCast(e.Item.FindControl("cbAlwDiffFlg"), CheckBox)
        Dim cbDebitCrd As CheckBox = DirectCast(e.Item.FindControl("cbDebitCrd"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsPlanFlexBenefit.InsertParameters("FLEX_INTEGRATION_FLAG").DefaultValue = IIf(cbFlexIntFlag.Checked = True, "Y", "N")
            edsPlanFlexBenefit.InsertParameters("AUTO_CONTRIBUTION_FLAG").DefaultValue = IIf(cbAlwContriFlg.Checked = True, "Y", "N")
            edsPlanFlexBenefit.InsertParameters("ALLOW_OVERDRAFT_FLAG").DefaultValue = IIf(cbAlwOverdrFlg.Checked = True, "Y", "N")
            edsPlanFlexBenefit.InsertParameters("ALLOW_ROLLOVER_FLAG").DefaultValue = IIf(cbAlwRollFlg.Checked = True, "Y", "N")
            edsPlanFlexBenefit.InsertParameters("ALLOW_DIFF_CYCLE_TYPE_FLAG").DefaultValue = IIf(cbAlwDiffFlg.Checked = True, "Y", "N")
            edsPlanFlexBenefit.InsertParameters("DEBIT_CARD_INTERFACE_FLAG").DefaultValue = IIf(cbDebitCrd.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsPlanFlexBenefit.UpdateParameters("FLEX_INTEGRATION_FLAG").DefaultValue = IIf(cbFlexIntFlag.Checked = True, "Y", "N")
            edsPlanFlexBenefit.UpdateParameters("AUTO_CONTRIBUTION_FLAG").DefaultValue = IIf(cbAlwContriFlg.Checked = True, "Y", "N")
            edsPlanFlexBenefit.UpdateParameters("ALLOW_OVERDRAFT_FLAG").DefaultValue = IIf(cbAlwOverdrFlg.Checked = True, "Y", "N")
            edsPlanFlexBenefit.UpdateParameters("ALLOW_ROLLOVER_FLAG").DefaultValue = IIf(cbAlwRollFlg.Checked = True, "Y", "N")
            edsPlanFlexBenefit.UpdateParameters("ALLOW_DIFF_CYCLE_TYPE_FLAG").DefaultValue = IIf(cbAlwDiffFlg.Checked = True, "Y", "N")
            edsPlanFlexBenefit.UpdateParameters("DEBIT_CARD_INTERFACE_FLAG").DefaultValue = IIf(cbDebitCrd.Checked = True, "Y", "N")
        End If

        If e.CommandName = "RowClick" Then
            rgPaidPlnTypes.Rebind()
            rgPaidInelCodes.Rebind()
        End If

        ''For row click while inserting  
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgPlanFlexBenefits.ClientSettings.Selecting.AllowRowSelect = False
            rgPlanFlexBenefits.ClientSettings.EnablePostBackOnRowClick = False
            rgPaidPlnTypes.ClientSettings.Selecting.AllowRowSelect = False
            rgPaidPlnTypes.ClientSettings.EnablePostBackOnRowClick = False
            rgPaidPlnTypes.Rebind()
            rgPaidInelCodes.ClientSettings.Selecting.AllowRowSelect = False
            rgPaidInelCodes.ClientSettings.EnablePostBackOnRowClick = False
            rgPaidInelCodes.Rebind()
        Else
            rgPlanFlexBenefits.ClientSettings.Selecting.AllowRowSelect = True
            rgPlanFlexBenefits.ClientSettings.EnablePostBackOnRowClick = True
        End If
    End Sub

    Protected Sub rgPlanFlexBenefits_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPlanFlexBenefits.ItemDataBound

        'To select first record
        If rgPlanFlexBenefits.MasterTableView.Items.Count <> 0 And rgPlanFlexBenefits.MasterTableView.IsItemInserted <> True Then
            If rgPlanFlexBenefits.SelectedIndexes.Count = 0 And rgPlanFlexBenefits.EditIndexes.Count = 0 Then
                rgPlanFlexBenefits.SelectedIndexes.Add(0)
                rgPlanFlexBenefits.MasterTableView.Items(0).Selected = True
                rgPlanFlexBenefits.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPlanFlexBenefits.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("FlexBeneEditCmdColumn").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgPlanFlexBenefits.EditIndexes.Count > 0 Or rgPlanFlexBenefits.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteFlexBenefPlans").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Flex Benefit : " + DataBinder.Eval(e.Item.DataItem, "FLEX_BENEFIT_TYPES.FLX_BEN_TYPE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Flex Benefit"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridDataInsertItem Then
            TryCast(e.Item.FindControl("rntbMaxAmt"), RadNumericTextBox).Text = 0
            TryCast(e.Item.FindControl("rntbExtDosDays"), RadNumericTextBox).Text = 0
            TryCast(e.Item.FindControl("rntbExtSubmDays"), RadNumericTextBox).Text = 0
            TryCast(e.Item.FindControl("rntbPrcsOrder"), RadNumericTextBox).Text = 0
        End If


        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPlanFlexBenefits.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbFlexType"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 35
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 36
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPlanFlexBenefits.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("lblEditFlexType"), Label).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 35
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 36
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgPlanFlexBenefits, "Flex Benefits")
        End If
    End Sub

    Protected Sub rgPlanFlexBenefits_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPlanFlexBenefits.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlanFlexBenefits_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPlanFlexBenefits.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlanFlexBenefits_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPlanFlexBenefits.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlanFlexBenefits_PreRender(sender As Object, e As System.EventArgs) Handles rgPlanFlexBenefits.PreRender

        If rgPlanFlexBenefits.EditItems.Count > 0 Then
            rgPlanFlexBenefits.SelectedIndexes.Add(rgPlanFlexBenefits.EditItems.Item(0).ItemIndex)
            rgPlanFlexBenefits.MasterTableView.Items(rgPlanFlexBenefits.EditItems.Item(0).ItemIndex).Selected = True
            rgPlanFlexBenefits.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If


        If rgPlanFlexBenefits.MasterTableView.Items.Count > 0 And rgPlanFlexBenefits.SelectedIndexes.Count = 0 And rgPlanFlexBenefits.EditIndexes.Count = 0 And Not rgPlanFlexBenefits.MasterTableView.IsItemInserted Then
            rgPlanFlexBenefits.SelectedIndexes.Add(0)
            rgPlanFlexBenefits.MasterTableView.Items(0).Selected = True
            rgPlanFlexBenefits.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgPlanFlexBenefits.EditIndexes.Count = 1 Then
            rgPlanFlexBenefits.ClientSettings.Selecting.AllowRowSelect = False
            rgPlanFlexBenefits.ClientSettings.EnablePostBackOnRowClick = False
            rgPaidPlnTypes.ClientSettings.Selecting.AllowRowSelect = False
            rgPaidPlnTypes.ClientSettings.EnablePostBackOnRowClick = False
            rgPaidInelCodes.ClientSettings.Selecting.AllowRowSelect = False
            rgPaidInelCodes.ClientSettings.EnablePostBackOnRowClick = False
        End If


    End Sub

    Protected Sub rgPaidPlnTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPaidPlnTypes.ItemCommand
        Dim cbAllowDeductible As CheckBox = DirectCast(e.Item.FindControl("cbAllowDeductible"), CheckBox)
        Dim cbAllowCopay As CheckBox = DirectCast(e.Item.FindControl("cbAllowCopay"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsFlexBenefitPlanTypes.InsertParameters("ALLOW_DEDUCTIBLE").DefaultValue = IIf(cbAllowDeductible.Checked = True, "Y", "N")
            edsFlexBenefitPlanTypes.InsertParameters("ALLOW_COPAY").DefaultValue = IIf(cbAllowCopay.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsFlexBenefitPlanTypes.UpdateParameters("ALLOW_DEDUCTIBLE").DefaultValue = IIf(cbAllowDeductible.Checked = True, "Y", "N")
            edsFlexBenefitPlanTypes.UpdateParameters("ALLOW_COPAY").DefaultValue = IIf(cbAllowCopay.Checked = True, "Y", "N")
        End If
    End Sub

    Protected Sub rgPaidPlnTypes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPaidPlnTypes.ItemDataBound
        'To select first record
        If rgPaidPlnTypes.MasterTableView.Items.Count <> 0 And rgPaidPlnTypes.MasterTableView.IsItemInserted <> True Then
            If rgPaidPlnTypes.SelectedIndexes.Count = 0 And rgPaidPlnTypes.EditIndexes.Count = 0 Then
                rgPaidPlnTypes.SelectedIndexes.Add(0)
                rgPaidPlnTypes.MasterTableView.Items(0).Selected = True
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPaidPlnTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditPaidPlansTypes").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgPaidPlnTypes.EditIndexes.Count > 0 Or rgPaidPlnTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeletePaidPlansTypes").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Paid Plan Type : " + DataBinder.Eval(e.Item.DataItem, "PLAN_TYPES.PLN_TYP_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Paid Plan Type"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        ''For Tab Key while Inserting and Saving the record
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPaidPlnTypes.MasterTableView.IsItemInserted Then    '' Insert
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item.FindControl("rcbPaidPlnTypes"), RadComboBox).Focus()
            TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 45
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 46
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPaidPlnTypes.MasterTableView.IsItemInserted Then    '' Update
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item.FindControl("lblEditPlanType"), Label).Focus()
            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 45
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 46
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgPaidPlnTypes, "Paid Plan Types(Auto Integration)")
        End If
    End Sub

    Protected Sub rgPaidPlnTypes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPaidPlnTypes.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPaidPlnTypes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPaidPlnTypes.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPaidPlnTypes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPaidPlnTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPaidInelCodes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPaidInelCodes.ItemDataBound
        'To select first record
        If rgPaidInelCodes.MasterTableView.Items.Count <> 0 And rgPaidInelCodes.MasterTableView.IsItemInserted <> True Then
            If rgPaidInelCodes.SelectedIndexes.Count = 0 And rgPaidInelCodes.EditIndexes.Count = 0 Then
                rgPaidInelCodes.SelectedIndexes.Add(0)
                rgPaidInelCodes.MasterTableView.Items(0).Selected = True
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgPaidInelCodes.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                Dim cmdItem As GridCommandItem = DirectCast(rgPaidInelCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                If Not e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    TryCast(dataItem("EditPaidInelCodes").Controls(0), ImageButton).Visible = False
                End If

                ''To hide edit and delete button  while editing
                If rgPaidInelCodes.EditIndexes.Count > 0 Or rgPaidInelCodes.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataItem("EditPaidInelCodes").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataItem("DeletePaidInelCodes").Controls(0), ImageButton).Visible = False
                    End If
                End If

                ''hide add button after clicking add new button
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                    lnkinsBtn.Text = "Add Paid Inel Code"
                    lnkinsBtn.OnClientClick = "return false"
                    lnkinsBtn.Style.Add("Cursor", "default")
                End If
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPaidInelCodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbPaidIneCde"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 53
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 54
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPaidInelCodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 53
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 54
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgPaidInelCodes, "Paid Inel Codes(Auto Integration)")
        End If
    End Sub

    Protected Sub rgPaidInelCodes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPaidInelCodes.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPaidInelCodes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPaidInelCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

End Class
