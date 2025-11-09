''========================================================================
' Purpose : To enter the Interface Named Accounts
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            22-Jun-15        Initial 
'' Ramsekar             18-Sep-15        Combobox Changes
'' Anandhi               06-Oct-2015     Changed Model Name to increase Performance
''=======================================================================
''Grid Used
'' 1. rgNamedAccounts  - EntityDataSource - edsInterfaceNamedAccounts
''Entity Used
'' AdminPayrollCycleModel   - EntityModel Name
''=======================================================================


Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_InterfaceNamedAccounts
    Inherits System.Web.UI.Page
    Dim conInterfaceNamedAccounts As New OracleConnection
    Dim cmdInterfaceNamedAccounts As New OracleCommand
    Dim l_ConnStr As New ConnString
    Dim dataItem As GridDataItem
    Dim editItem As GridEditableItem
    Dim INkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsInterfaceNamedAccounts.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
        edsPayrollInterfaceGL.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")

        If Request("Context") = "View" Then
            rgNamedAccounts.MasterTableView.GetColumn("DeleteInterfaceNamedAccounts").Display = False
            rgNamedAccounts.MasterTableView.GetColumn("EditInterfaceNamedAccounts").Display = False
        End If
    End Sub

    Protected Sub rgNamedAccounts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgNamedAccounts.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                INkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PAY_INT_NAMED_ACC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            INkey = ""
        End If
        If e.CommandName = "ShowFilter" Then
            rgNamedAccounts.AllowFilteringByColumn = True
            ClearFilterExpression(rgNamedAccounts)
            rgNamedAccounts.Rebind()
            TryCast(rgNamedAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgNamedAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"


        ElseIf e.CommandName = "RemoveFilter" Then
            rgNamedAccounts.AllowFilteringByColumn = False
            rgNamedAccounts.Rebind()
            TryCast(rgNamedAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgNamedAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgNamedAccounts)
        End If
    End Sub
    Protected Sub rgNamedAccounts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgNamedAccounts.ItemDataBound
        Dim cmdItem As GridCommandItem = DirectCast(rgNamedAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            dataItem = TryCast(e.Item, GridDataItem)


            'Hide edit and delete button while insert/edit
            If rgNamedAccounts.EditIndexes.Count > 0 Or rgNamedAccounts.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditInterfaceNamedAccounts").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteInterfaceNamedAccounts").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Interface Named Accounts : " + DataBinder.Eval(e.Item.DataItem, "NAME").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton)
                lnkClearFilter.Visible = False

            End If
        End If

        'Hide add new record button while insert
        If e.Item.OwnerTableView.IsItemInserted Then
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
            DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
        End If

        'Hide add new record button while insert
        'If Request("Context") = "View" Then
        '    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        '    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)

        '    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
        '    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
        'End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgNamedAccounts.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbName As RadTextBox = TryCast(edititem("NAME").FindControl("rtbName"), RadTextBox)
                rtbName.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If
        End If

        If TypeOf e.Item Is GridDataItem Then

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgNamedAccounts.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbName As RadTextBox = TryCast(edititem("NAME").FindControl("rtbName"), RadTextBox)
                rtbName.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
        If TypeOf e.Item Is GridCommandItem Then
            Dim commanditem As GridCommandItem = TryCast(e.Item, GridCommandItem)
            Dim InitInsertButton As LinkButton = DirectCast(commanditem.FindControl("lnkAddBtn"), LinkButton)
            If Request("context") = "View" Then
                DirectCast(commanditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(commanditem.FindControl("imgRefresh"), ImageButton).Visible = False
                InitInsertButton.Text = "Add Interface Named Accounts"
                InitInsertButton.OnClientClick = "return false"
                InitInsertButton.Style.Add("Cursor", "default")
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgNamedAccounts.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgNamedAccounts.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgNamedAccounts.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.GL_ACCOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
    End Sub

    Protected Sub edsInterfaceNamedAccounts_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInterfaceNamedAccounts.Inserted
        If e.Exception Is Nothing Then
            INkey = DirectCast(e.Entity, AdminPayrollCycleModel.PAY_INT_NAMED_ACCOUNTS).PAY_INT_NAMED_ACC_ID
        End If
    End Sub

    Protected Sub edsInterfaceNamedAccounts_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsInterfaceNamedAccounts.Inserting
        Dim l_Name = TryCast(e.Entity, AdminPayrollCycleModel.PAY_INT_NAMED_ACCOUNTS)
        If l_Name IsNot Nothing Then
            l_Name.NAME = l_Name.NAME.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsInterfaceNamedAccounts_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsInterfaceNamedAccounts.Selecting
        If rgNamedAccounts.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgNamedAccounts, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsInterfaceNamedAccounts_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInterfaceNamedAccounts.Updated
        If e.Exception Is Nothing Then
            INkey = DirectCast(e.Entity, AdminPayrollCycleModel.PAY_INT_NAMED_ACCOUNTS).PAY_INT_NAMED_ACC_ID
        End If
    End Sub

    Protected Sub edsInterfaceNamedAccounts_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsInterfaceNamedAccounts.Updating
        Dim l_Name = TryCast(e.Entity, AdminPayrollCycleModel.PAY_INT_NAMED_ACCOUNTS)
        If l_Name IsNot Nothing Then
            l_Name.NAME = l_Name.NAME.Trim.ToUpper
        End If
    End Sub

    Protected Sub rgNamedAccounts_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgNamedAccounts.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgNamedAccounts_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgNamedAccounts.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgNamedAccounts_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgNamedAccounts.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsPayrollInterfaceGL_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPayrollInterfaceGL.Inserting
        If hfIntId.Value = "" Then
            TryCast(e.Entity, AdminPayrollCycleModel.PAYROLL_INTERFACE_GL).PAY_INT_GL_ID = Nothing
        Else
            TryCast(e.Entity, AdminPayrollCycleModel.PAYROLL_INTERFACE_GL).PAY_INT_GL_ID = hfIntId.Value
        End If

    End Sub

    Protected Sub edsPayrollInterfaceGL_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPayrollInterfaceGL.Updating
        If hfIntId.Value = "" Then
            TryCast(e.Entity, AdminPayrollCycleModel.PAYROLL_INTERFACE_GL).PAY_INT_GL_ID = Nothing
        Else
            TryCast(e.Entity, AdminPayrollCycleModel.PAYROLL_INTERFACE_GL).PAY_INT_GL_ID = hfIntId.Value
        End If

    End Sub

    Protected Sub rgNamedAccounts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgNamedAccounts.PreRender
        If INkey = "" Then
            If rgNamedAccounts.Items.Count > 0 And rgNamedAccounts.EditIndexes.Count = 0 And Not rgNamedAccounts.MasterTableView.IsItemInserted And rgNamedAccounts.SelectedIndexes.Count = 0 Then
                rgNamedAccounts.Items(0).Selected = True
                rgNamedAccounts.SelectedIndexes.Add(0)
                rgNamedAccounts.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgNamedAccounts.MasterTableView.FindItemByKeyValue("PAY_INT_NAMED_ACC_ID", Convert.ToInt32(INkey)) IsNot Nothing Then
                rgNamedAccounts.MasterTableView.FindItemByKeyValue("PAY_INT_NAMED_ACC_ID", Convert.ToInt32(INkey)).Selected = True
            End If
        End If
        If rgNamedAccounts.AllowFilteringByColumn Then
            TryCast(rgNamedAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgNamedAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgNamedAccounts.AllowFilteringByColumn Then
            TryCast(rgNamedAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgNamedAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgNamedAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptClearFilter"), LinkButton).Visible = False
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
