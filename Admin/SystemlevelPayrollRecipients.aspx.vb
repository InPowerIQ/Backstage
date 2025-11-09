

'========================================================================
' Purpose : To Admin Model in the System level Payroll Recipients
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar         29-Jun-2015    Initial 
'' Ramsekar.K           02-Nov-15        Filter Condition - Upper and Lower Case.
'' Ramsekar.K           07-Jun-16        Revisit Page.
''=======================================================================
''Grid Used
'' 1. rgSystem level Payroll Recipients  - EntityDataSource - edsSystemlevelPayrollRecipients
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_SystemLevelPayrollRecipients
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim SPRKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsSystemlevelPayrollRecipients.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollModel")
    End Sub

    Protected Sub rgSystemlevelPayrollRecipients_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSystemlevelPayrollRecipients.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                SPRKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SYS_PAY_REC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            SPRKey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgSystemlevelPayrollRecipients.AllowFilteringByColumn = True
            ClearFilterExpression(rgSystemlevelPayrollRecipients)
            rgSystemlevelPayrollRecipients.Rebind()
            TryCast(rgSystemlevelPayrollRecipients.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgSystemlevelPayrollRecipients.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSystemlevelPayrollRecipients.AllowFilteringByColumn = False
            rgSystemlevelPayrollRecipients.Rebind()
            TryCast(rgSystemlevelPayrollRecipients.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgSystemlevelPayrollRecipients.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgSystemlevelPayrollRecipients)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgSystemlevelPayrollRecipients)
            rgSystemlevelPayrollRecipients.AllowFilteringByColumn = False
            rgSystemlevelPayrollRecipients.Rebind()
        End If
    End Sub

    Protected Sub rgSystemlevelPayrollRecipients_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSystemlevelPayrollRecipients.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgSystemlevelPayrollRecipients.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgSystemlevelPayrollRecipients.EditIndexes.Count > 0 Or rgSystemlevelPayrollRecipients.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditSystemlevelPayrollRecipients").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("DeleteSystemPayRecipients").Controls(0), ImageButton).Visible = False
                End If

                'Hide add new record button while edit 
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit System Level Payroll Recipient : " + DataBinder.Eval(e.Item.DataItem, "DISBURSE_METHOD").ToString
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                    lnkShowHideFilter.Visible = False
                    Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                    lnkClearFilter.Visible = False
                    DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                End If

                'Hide add new record button while insert
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                End If

                If e.Item.IsInEditMode And rgSystemlevelPayrollRecipients.MasterTableView.IsItemInserted Then
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(editItem("DISBURSE_METHOD").FindControl("rcbDisburseMethod"), RadComboBox).Focus()
                    TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 17
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 18
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

                If e.Item.IsInEditMode And Not rgSystemlevelPayrollRecipients.MasterTableView.IsItemInserted Then
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 17
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 18
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("PAYEE_SHORT_NAME").CurrentFilterValue = "" Then
            rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("PAYEE_SHORT_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("PAYEE_FULL_NAME").CurrentFilterValue = "" Then
            rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("PAYEE_FULL_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("ADDRESS1").CurrentFilterValue = "" Then
            rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("ADDRESS1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("ADDRESS2").CurrentFilterValue = "" Then
            rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("ADDRESS2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("CITY").CurrentFilterValue = "" Then
            rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("STATE").CurrentFilterValue = "" Then
            rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("ZIP").CurrentFilterValue = "" Then
            rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("BANK_NAME").CurrentFilterValue = "" Then
            rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("BANK_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("ACCOUNT_NUMBER").CurrentFilterValue = "" Then
            rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("ACCOUNT_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("ROUTING_NUMBER").CurrentFilterValue = "" Then
            rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("ROUTING_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("ADDITIONAL_INSTRUCTIONS").CurrentFilterValue = "" Then
            rgSystemlevelPayrollRecipients.MasterTableView.GetColumn("ADDITIONAL_INSTRUCTIONS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgSystemlevelPayrollRecipients_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSystemlevelPayrollRecipients.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSystemlevelPayrollRecipients_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSystemlevelPayrollRecipients.ItemInserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSystemlevelPayrollRecipients_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSystemlevelPayrollRecipients.ItemUpdated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInEditMode = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsSystemlevelPayrollRecipients_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSystemlevelPayrollRecipients.Inserted
        If e.Exception Is Nothing Then
            SPRKey = DirectCast(e.Entity, AdminPayrollModel.SYSTEM_PAY_RECIPIENTS).SYS_PAY_REC_ID
        End If
    End Sub

    Protected Sub edsSystemlevelPayrollRecipients_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSystemlevelPayrollRecipients.Updated
        If e.Exception Is Nothing Then
            SPRKey = DirectCast(e.Entity, AdminPayrollModel.SYSTEM_PAY_RECIPIENTS).SYS_PAY_REC_ID
        End If
    End Sub

    Protected Sub edsSystemlevelPayrollRecipients_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSystemlevelPayrollRecipients.Selecting
        If rgSystemlevelPayrollRecipients.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgSystemlevelPayrollRecipients, e.DataSource.Where).ToUpper
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each SysPayRecCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf SysPayRecCol Is GridTemplateColumn Then
                Dim SysPayRecClmn As GridTemplateColumn = TryCast(SysPayRecCol, GridTemplateColumn)
                SysPayRecClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgSystemlevelPayrollRecipients_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSystemlevelPayrollRecipients.PreRender
        If SPRKey = "" Then
            If rgSystemlevelPayrollRecipients.Items.Count > 0 And rgSystemlevelPayrollRecipients.EditIndexes.Count = 0 And Not rgSystemlevelPayrollRecipients.MasterTableView.IsItemInserted And rgSystemlevelPayrollRecipients.SelectedIndexes.Count = 0 Then
                rgSystemlevelPayrollRecipients.Items(0).Selected = True
                rgSystemlevelPayrollRecipients.SelectedIndexes.Add(0)
            End If
        Else
            If rgSystemlevelPayrollRecipients.MasterTableView.FindItemByKeyValue("SYS_PAY_REC_ID", Convert.ToInt32(SPRKey)) IsNot Nothing Then
                rgSystemlevelPayrollRecipients.MasterTableView.FindItemByKeyValue("SYS_PAY_REC_ID", Convert.ToInt32(SPRKey)).Selected = True
            End If
        End If

        If rgSystemlevelPayrollRecipients.EditIndexes.Count = 1 Or rgSystemlevelPayrollRecipients.MasterTableView.IsItemInserted Then
            rgSystemlevelPayrollRecipients.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgSystemlevelPayrollRecipients.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgSystemlevelPayrollRecipients.AllowFilteringByColumn Then
            TryCast(rgSystemlevelPayrollRecipients.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSystemlevelPayrollRecipients.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSystemlevelPayrollRecipients.AllowFilteringByColumn Then
            TryCast(rgSystemlevelPayrollRecipients.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSystemlevelPayrollRecipients.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSystemlevelPayrollRecipients.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Admin_SystemLevelPayrollRecipients_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
