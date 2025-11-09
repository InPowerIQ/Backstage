'' Purpose : To add Admin/PayrollGlobal Parameters

''      Who               When                What  
''   ----------       -----------           -------
''  Umamaheshwari      13-05-2015           Initial
''
''  Jaiyanthi          06-Jun-2016          Revisit
''
''=================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Payroll_PayrollGlobalParameters
    Inherits System.Web.UI.Page
    Dim PGPkey As String
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsPayrollGlobalValues.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollModel")
    End Sub

    Protected Sub rgPayrollGlobalParameters_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPayrollGlobalParameters.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PGPkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PAY_GLOBAL_VAL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PGPkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgPayrollGlobalParameters.ClientSettings.Selecting.AllowRowSelect = False
            rgPayrollGlobalParameters.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgPayrollGlobalParameters.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgPayrollGlobalParameters.AllowFilteringByColumn = True
            ClearFilterExpression(rgPayrollGlobalParameters)
            rgPayrollGlobalParameters.Rebind()
            TryCast(rgPayrollGlobalParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPayrollGlobalParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"


        ElseIf e.CommandName = "RemoveFilter" Then
            rgPayrollGlobalParameters.AllowFilteringByColumn = False
            rgPayrollGlobalParameters.Rebind()
            TryCast(rgPayrollGlobalParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPayrollGlobalParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPayrollGlobalParameters)
        End If

        If e.CommandName = "InitInsert" Then
            rgPayrollGlobalParameters.AllowFilteringByColumn = False
            ClearFilterExpression(rgPayrollGlobalParameters)
            rgPayrollGlobalParameters.MasterTableView.ClearSelectedItems()

        End If
    End Sub


    Protected Sub rgPayrollGlobalParameters_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPayrollGlobalParameters.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPayrollGlobalParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgPayrollGlobalParameters.EditIndexes.Count > 0 Or rgPayrollGlobalParameters.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditPayrollGlobparam").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeletePayrollGlobParam").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then

                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Payoll Global Parameters - Year: " + DataBinder.Eval(e.Item.DataItem, "YEAR").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).ToolTip = ""
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).ToolTip = ""
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPayrollGlobalParameters.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rntbYEAR As RadNumericTextBox = TryCast(edititem("YEAR").FindControl("rntbYEAR"), RadNumericTextBox)
                    rntbYEAR.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 12
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 13
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPayrollGlobalParameters.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 12
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 13
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgPayrollGlobalParameters_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPayrollGlobalParameters.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPayrollGlobalParameters_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPayrollGlobalParameters.ItemInserted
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

    Protected Sub rgPayrollGlobalParameters_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPayrollGlobalParameters.ItemUpdated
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

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgPayrollGlobalParameters.MasterTableView.GetColumn("YEAR").CurrentFilterValue = "" Then
            rgPayrollGlobalParameters.MasterTableView.GetColumn("YEAR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPayrollGlobalParameters.MasterTableView.GetColumn("FUTA_WAGE_BASE").CurrentFilterValue = "" Then
            rgPayrollGlobalParameters.MasterTableView.GetColumn("FUTA_WAGE_BASE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPayrollGlobalParameters.MasterTableView.GetColumn("ANNUAL_LIMIT_401K").CurrentFilterValue = "" Then
            rgPayrollGlobalParameters.MasterTableView.GetColumn("ANNUAL_LIMIT_401K").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPayrollGlobalParameters.MasterTableView.GetColumn("CATCHUP_LIMIT_401K").CurrentFilterValue = "" Then
            rgPayrollGlobalParameters.MasterTableView.GetColumn("CATCHUP_LIMIT_401K").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPayrollGlobalParameters.MasterTableView.GetColumn("DEPENDENT_CARE_LIMIT").CurrentFilterValue = "" Then
            rgPayrollGlobalParameters.MasterTableView.GetColumn("DEPENDENT_CARE_LIMIT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPayrollGlobalParameters.MasterTableView.GetColumn("W2_FREEZE_DATE").CurrentFilterValue = "" Then
            rgPayrollGlobalParameters.MasterTableView.GetColumn("W2_FREEZE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPayrollGlobalParameters.MasterTableView.GetColumn("SSA_MIN_HOUSEHOLD_WAGES").CurrentFilterValue = "" Then
            rgPayrollGlobalParameters.MasterTableView.GetColumn("SSA_MIN_HOUSEHOLD_WAGES").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPayrollGlobalParameters.MasterTableView.GetColumn("SSA_MAX_TAXED_EARNINGS").CurrentFilterValue = "" Then
            rgPayrollGlobalParameters.MasterTableView.GetColumn("SSA_MAX_TAXED_EARNINGS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPayrollGlobalParameters.MasterTableView.GetColumn("SSA_EE_MAX_ANNUAL_TAX").CurrentFilterValue = "" Then
            rgPayrollGlobalParameters.MasterTableView.GetColumn("SSA_EE_MAX_ANNUAL_TAX").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPayrollGlobalParameters.MasterTableView.GetColumn("SSA_EE_ER_TAX_RATE").CurrentFilterValue = "" Then
            rgPayrollGlobalParameters.MasterTableView.GetColumn("SSA_EE_ER_TAX_RATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPayrollGlobalParameters.MasterTableView.GetColumn("MEDICARE_EE_ER_TAX_RATE").CurrentFilterValue = "" Then
            rgPayrollGlobalParameters.MasterTableView.GetColumn("MEDICARE_EE_ER_TAX_RATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If


    End Sub

    Protected Sub edsPayrollGlobalValues_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPayrollGlobalValues.Inserted
        If e.Exception Is Nothing Then
            PGPkey = DirectCast(e.Entity, AdminPayrollModel.PAYROLL_GLOBAL_VALUES).PAY_GLOBAL_VAL_ID
        End If
    End Sub

    Protected Sub edsPayrollGlobalValues_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPayrollGlobalValues.Updated
        If e.Exception Is Nothing Then
            PGPkey = DirectCast(e.Entity, AdminPayrollModel.PAYROLL_GLOBAL_VALUES).PAY_GLOBAL_VAL_ID
        End If
    End Sub

    Protected Sub rgPayrollGlobalParameters_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPayrollGlobalParameters.PreRender
        If PGPkey = "" Then
            If rgPayrollGlobalParameters.Items.Count > 0 And rgPayrollGlobalParameters.EditIndexes.Count = 0 And Not rgPayrollGlobalParameters.MasterTableView.IsItemInserted And rgPayrollGlobalParameters.SelectedIndexes.Count = 0 Then
                rgPayrollGlobalParameters.Items(0).Selected = True
                rgPayrollGlobalParameters.SelectedIndexes.Add(0)
                rgPayrollGlobalParameters.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgPayrollGlobalParameters.MasterTableView.FindItemByKeyValue("PAY_GLOBAL_VAL_ID", Convert.ToInt32(PGPkey)) IsNot Nothing Then
                rgPayrollGlobalParameters.MasterTableView.FindItemByKeyValue("PAY_GLOBAL_VAL_ID", Convert.ToInt32(PGPkey)).Selected = True
            End If
        End If
        If rgPayrollGlobalParameters.AllowFilteringByColumn Then
            TryCast(rgPayrollGlobalParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPayrollGlobalParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPayrollGlobalParameters.AllowFilteringByColumn Then
            TryCast(rgPayrollGlobalParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPayrollGlobalParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPayrollGlobalParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
End Class
