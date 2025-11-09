'' Purpose : To add Payroll/BillingInfo

''      Who                   When                What  
''   ----------             -----------           -------
''  Umamaheshwari           25-05-2015           Initial
''  Ramsekar                05-10-2015           To Change the Model - PayBillingInfoModel.
''  Saranya A               02-11-2015           Made Changes for filter
''  Ramsekar.K              11-11-2015           Validations Fixed
''  Saranya. A              03-28-2015           Revisit with new documentation
''  M.Ushanandhini          09-13-2016           To add Stylesheet
''  Saranya. a              09-28-2016           To fix Frozen column issue 
''  Priyanka.C.S.           06-02-2017           Added Payroll column in rgFeeSch Grid

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Payroll_PayrollBillingInfo
    Inherits System.Web.UI.Page
    Dim FSkey As String
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsPayrollBillingInfo.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayBillingInfoModel")
        edsGroups.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayBillingInfoModel")
        edsClientPayrollServices.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayBillingInfoModel")
        edsPaySrvFeeSch.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayBillingInfoModel")
        sdsPaySrvFeeSchedule.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        hfRowSel.Value = ""
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub btnRebindData_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRebindData.Click
        rgPayrollBillingInfo.Rebind()
    End Sub

    Protected Sub rgPayrollBillingInfo_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPayrollBillingInfo.ItemCommand
        If e.CommandName = "RowClick" Then
            If rgFeeSch.MasterTableView.IsItemInserted = True Or rgFeeSch.EditItems.Count > 0 Then
                ramPayrollBillingInfo.Alert("Please save or cancel changes")
            End If
            rgPayrollServices.Rebind()
        End If
    End Sub

    Protected Sub edsClientPayrollServices_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientPayrollServices.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgPayrollServices.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgPayrollServices, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(rgPayrollBillingInfo.SelectedValue Is Nothing, "0", rgPayrollBillingInfo.SelectedValue)
    End Sub

    Protected Sub rgPayrollBillingInfo_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPayrollBillingInfo.PreRender
        If rgPayrollBillingInfo.MasterTableView.Items.Count <> 0 And rgPayrollBillingInfo.SelectedItems.Count = 0 And Not rgPayrollBillingInfo.MasterTableView.IsItemInserted Then
            rgPayrollBillingInfo.SelectedIndexes.Add(0)
            rgPayrollBillingInfo.Items(0).Selected = True
            rgPayrollBillingInfo.Items(0).FireCommandEvent("RowClick", "")
            rgPayrollServices.Rebind()
        End If

        If rgPayrollBillingInfo.EditItems.Count <> 0 Then
            rgPayrollBillingInfo.SelectedIndexes.Add(rgPayrollBillingInfo.EditItems.Item(0).ItemIndex)
            rgPayrollBillingInfo.MasterTableView.Items(rgPayrollBillingInfo.EditItems.Item(0).ItemIndex).Selected = True
            rgPayrollBillingInfo.EditItems.Item(0).FireCommandEvent("RowClick", "")
            rgPayrollServices.Rebind()
        End If

    End Sub

    Protected Sub rgPayrollServices_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPayrollServices.ItemCommand
        If e.CommandName = "RowClick" Then
            rgFeeSch.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgPayrollServices.AllowFilteringByColumn = True
            ClearFilterExpression(rgPayrollServices)
            rgPayrollServices.Rebind()
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPayrollServices.AllowFilteringByColumn = False
            rgPayrollServices.Rebind()
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPayrollServices)
            rgPayrollServices.Rebind()
            rgPayrollServices.AllowFilteringByColumn = True
        End If

    End Sub

    Protected Sub edsPaySrvFeeSch_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPaySrvFeeSch.Inserted
        If e.Exception Is Nothing Then
            FSkey = DirectCast(e.Entity, PayBillingInfoModel.PAY_SRV_FEE_SCHEDULES).PAY_SRV_FEE_SCH_ID
        End If
    End Sub

    Protected Sub edsPaySrvFeeSch_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPaySrvFeeSch.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgFeeSch.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgFeeSch, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLI_PAY_SRV_ID=" & If(rgPayrollServices.SelectedValue Is Nothing, "0", rgPayrollServices.SelectedValue)
    End Sub

    Protected Sub rgPayrollServices_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPayrollServices.PreRender
        If rgPayrollServices.MasterTableView.Items.Count <> 0 And rgPayrollServices.SelectedItems.Count = 0 And Not rgPayrollServices.MasterTableView.IsItemInserted Then
            rgPayrollServices.SelectedIndexes.Add(0)
            rgPayrollServices.Items(0).Selected = True
            rgPayrollServices.Items(0).FireCommandEvent("RowClick", "")
            rgFeeSch.Rebind()
        End If

        If rgPayrollServices.EditItems.Count <> 0 Then
            rgPayrollServices.SelectedIndexes.Add(rgPayrollServices.EditItems.Item(0).ItemIndex)
            rgPayrollServices.MasterTableView.Items(rgPayrollServices.EditItems.Item(0).ItemIndex).Selected = True
            rgPayrollServices.EditItems.Item(0).FireCommandEvent("RowClick", "")
            rgFeeSch.Rebind()
        End If

        If rgPayrollServices.EditIndexes.Count = 1 Or rgPayrollServices.MasterTableView.IsItemInserted Then
            rgPayrollServices.ClientSettings.Selecting.AllowRowSelect = False
            rgPayrollServices.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgPayrollServices.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgPayrollServices.MasterTableView.IsItemInserted Or rgPayrollServices.MasterTableView.Items.Count = 0 Then
            rgFeeSch.Rebind()
        End If

        If rgPayrollServices.AllowFilteringByColumn Then
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPayrollServices.AllowFilteringByColumn Then
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddFeeSchedule"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")
        rgFeeSch.MasterTableView.Columns.FindByUniqueName("EditFeeSch").Visible = False
        rgFeeSch.MasterTableView.Columns.FindByUniqueName("DeleteFeeSch").Visible = False
    End Sub

    Protected Sub rgFeeSch_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFeeSch.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                FSkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PAY_SRV_FEE_SCH_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            FSkey = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSel.Value = "Yes"
            rgFeeSch.ClientSettings.Selecting.AllowRowSelect = False
            rgFeeSch.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgFeeSch.ClientSettings.Selecting.AllowRowSelect = True
            rgFeeSch.ClientSettings.EnablePostBackOnRowClick = True
        End If

        Dim cmdItem As GridCommandItem = DirectCast(rgFeeSch.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgFeeSch.AllowFilteringByColumn = True
            ClearFilterExpression(rgFeeSch)
            rgFeeSch.Rebind()
            TryCast(rgFeeSch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgFeeSch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgFeeSch.AllowFilteringByColumn = False
            rgFeeSch.Rebind()
            TryCast(rgFeeSch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgFeeSch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgFeeSch)
            rgFeeSch.Rebind()
            rgFeeSch.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            rgFeeSch.AllowFilteringByColumn = False
            ClearFilterExpression(rgFeeSch)
            rgFeeSch.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "PerformInsert" Then
            edsPaySrvFeeSch.InsertParameters("CLIENT_PRC_ID").DefaultValue = TryCast(e.Item.FindControl("rcbPayrollName"), RadComboBox).SelectedValue
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgFeeSch.ClientSettings.Scrolling.FrozenColumnsCount = 2
            rgFeeSch.ClientSettings.Scrolling.ScrollLeft = True
        End If
    End Sub

    Protected Sub rgFeeSch_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgFeeSch.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgFeeSch.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgFeeSch.EditIndexes.Count > 0 Or rgFeeSch.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditFeeSch").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteFeeSch").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                rgFeeSch.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("lnkAddFeeSchedule"), LinkButton).Text = "Edit Fee Schedule: " + DataBinder.Eval(e.Item.DataItem, "CLIENT_PAYROLL_CYCLES.PAYROLL_NAME").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddFeeSchedule"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkAddFeeSchedule"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddFeeSchedule"), LinkButton).Style.Add("Cursor", "default")
            End If



            If e.Item.OwnerTableView.IsItemInserted Then
                rgFeeSch.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddFeeSchedule"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddFeeSchedule"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddFeeSchedule"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgFeeSch.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbPayrollName As RadComboBox = TryCast(edititem("CLIENT_PAYROLL_CYCLES.PAYROLL_CYCLES.PRC_CODE").FindControl("rcbPayrollName"), RadComboBox)
                    rcbPayrollName.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 10
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 11
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgFeeSch.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbPayrollName As RadComboBox = TryCast(edititem("CLIENT_PAYROLL_CYCLES.PAYROLL_CYCLES.PRC_CODE").FindControl("rcbPayrollName"), RadComboBox)
                    rcbPayrollName.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 10
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 11
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each PayrollBillingCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf PayrollBillingCol Is GridTemplateColumn Then
                Dim PayrollBillingInfoClmn As GridTemplateColumn = TryCast(PayrollBillingCol, GridTemplateColumn)
                PayrollBillingInfoClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgFeeSch_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgFeeSch.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgFeeSch_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgFeeSch.ItemInserted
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

    Protected Sub rgFeeSch_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgFeeSch.ItemUpdated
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

    Protected Sub rgFeeSch_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFeeSch.PreRender

        If FSkey = "" Then
            If rgFeeSch.Items.Count > 0 And rgFeeSch.EditIndexes.Count = 0 And Not rgFeeSch.MasterTableView.IsItemInserted And rgFeeSch.SelectedIndexes.Count = 0 Then
                rgFeeSch.Items(0).Selected = True
                rgFeeSch.SelectedIndexes.Add(0)
                rgFeeSch.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgFeeSch.MasterTableView.FindItemByKeyValue("PAY_SRV_FEE_SCH_ID", Convert.ToInt32(FSkey)) IsNot Nothing Then
                rgFeeSch.MasterTableView.FindItemByKeyValue("PAY_SRV_FEE_SCH_ID", Convert.ToInt32(FSkey)).Selected = True
            End If
        End If

        If rgFeeSch.EditIndexes.Count = 1 Or rgFeeSch.MasterTableView.IsItemInserted Then
            rgFeeSch.ClientSettings.Selecting.AllowRowSelect = False
            rgFeeSch.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgFeeSch.ClientSettings.Selecting.AllowRowSelect = True
            rgFeeSch.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If rgFeeSch.AllowFilteringByColumn Then
            TryCast(rgFeeSch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFeeSch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgFeeSch.AllowFilteringByColumn Then
            TryCast(rgFeeSch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgFeeSch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFeeSch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgFeeSch, "Fee Schedule")
        End If

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgPayrollServices.MasterTableView.GetColumn("PAYROLL_SERVICES.PAY_SRV_CODE").CurrentFilterValue = "" Then
            rgPayrollServices.MasterTableView.GetColumn("PAYROLL_SERVICES.PAY_SRV_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPayrollServices.MasterTableView.GetColumn("PAYROLL_SERVICES.DESCRIPTION").CurrentFilterValue = "" Then
            rgPayrollServices.MasterTableView.GetColumn("PAYROLL_SERVICES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPayrollServices.MasterTableView.GetColumn("PAYROLL_SERVICES.FEE_SCHEDULE_TYPE").CurrentFilterValue = "" Then
            rgPayrollServices.MasterTableView.GetColumn("PAYROLL_SERVICES.FEE_SCHEDULE_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgFeeSch.MasterTableView.GetColumn("CLIENT_PAYROLL_CYCLES.PAYROLL_CYCLES.PRC_CODE").CurrentFilterValue = "" Then
            rgFeeSch.MasterTableView.GetColumn("CLIENT_PAYROLL_CYCLES.PAYROLL_CYCLES.PRC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgFeeSch.MasterTableView.GetColumn("RATE_TYPE").CurrentFilterValue = "" Then
            rgFeeSch.MasterTableView.GetColumn("RATE_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgFeeSch.MasterTableView.GetColumn("FROM_RANGE").CurrentFilterValue = "" Then
            rgFeeSch.MasterTableView.GetColumn("FROM_RANGE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgFeeSch.MasterTableView.GetColumn("UPTO_RANGE").CurrentFilterValue = "" Then
            rgFeeSch.MasterTableView.GetColumn("UPTO_RANGE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgFeeSch.MasterTableView.GetColumn("FEE_AMOUNT").CurrentFilterValue = "" Then
            rgFeeSch.MasterTableView.GetColumn("FEE_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgFeeSch.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgFeeSch.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgFeeSch.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgFeeSch.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgFeeSch.MasterTableView.GetColumn("ADDITIONAL_AMOUNT").CurrentFilterValue = "" Then
            rgFeeSch.MasterTableView.GetColumn("ADDITIONAL_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgFeeSch.MasterTableView.GetColumn("REDUCE_HEADCOUNT").CurrentFilterValue = "" Then
            rgFeeSch.MasterTableView.GetColumn("REDUCE_HEADCOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

    End Sub

    Protected Sub edsPaySrvFeeSch_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPaySrvFeeSch.Updated
        If e.Exception Is Nothing Then
            FSkey = DirectCast(e.Entity, PayBillingInfoModel.PAY_SRV_FEE_SCHEDULES).PAY_SRV_FEE_SCH_ID
        End If
    End Sub

End Class
