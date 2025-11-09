'=====================================================================================
'' Purpose : Setup The Payment Status .

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   04-Apr-2015           Initial
''
'' Vijayalakshmi.R.S      09-May-2016           Initial
''
'' Nandhinidevi           13-sep-2016           Added Stylesheet
'======================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI

Partial Class Tools_PaymentStatusSetup
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim NetStaIDKey As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsPaymentstatus.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimNetworkModel")
    End Sub

    Protected Sub rgPaymentstatus_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPaymentstatus.ItemCommand
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgPaymentstatus.ClientSettings.Selecting.AllowRowSelect = False
            rgPaymentstatus.ClientSettings.EnablePostBackOnRowClick = False

        Else
            rgPaymentstatus.ClientSettings.Selecting.AllowRowSelect = True
            rgPaymentstatus.ClientSettings.EnablePostBackOnRowClick = False
        End If

        ''While initinsert filter need off
        If e.CommandName = "InitInsert" Then
            rgPaymentstatus.AllowFilteringByColumn = False
            ClearFilter(rgPaymentstatus)
            rgPaymentstatus.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgPaymentstatus.AllowFilteringByColumn = True
            TryCast(rgPaymentstatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPaymentstatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPaymentstatus.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPaymentstatus.AllowFilteringByColumn = False
            ClearFilter(rgPaymentstatus)
            TryCast(rgPaymentstatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPaymentstatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgPaymentstatus.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgPaymentstatus)
            rgPaymentstatus.Rebind()
            rgPaymentstatus.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgPaymentstatus.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                NetStaIDKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("NET_STA_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            NetStaIDKey = ""
        End If
    End Sub


    Protected Sub rgPaymentstatus_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPaymentstatus.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgPaymentstatus.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide edit and delete button while editing
            If rgPaymentstatus.EditIndexes.Count > 0 Or rgPaymentstatus.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linInsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linInsBtn.Text = "Edit Payment Status : " + DataBinder.Eval(e.Item.DataItem, "NET_STA_CODE").ToString
                linInsBtn.OnClientClick = "return false"
                linInsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linkinsBtn.Text = "Add Payment Status "
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("Cursor", "default")

            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPaymentstatus.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("NET_STA_CODE").FindControl("rtbNetstaCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPaymentstatus.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("NET_STA_CODE").FindControl("rtbNetstaCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub
    Protected Sub ClearFilter(ByVal filtergrid As RadGrid)
        For Each col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf col Is GridTemplateColumn Then
                Dim Clumn As GridTemplateColumn = TryCast(col, GridTemplateColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPaymentstatus_PreRender(sender As Object, e As System.EventArgs) Handles rgPaymentstatus.PreRender
        If NetStaIDKey = "" Then
            If rgPaymentstatus.MasterTableView.Items.Count > 0 And rgPaymentstatus.SelectedIndexes.Count = 0 And rgPaymentstatus.EditIndexes.Count = 0 And rgPaymentstatus.MasterTableView.IsItemInserted <> True Then
                If rgPaymentstatus.SelectedIndexes.Count = 0 Then
                    rgPaymentstatus.SelectedIndexes.Add(0)
                    rgPaymentstatus.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgPaymentstatus.MasterTableView.FindItemByKeyValue("NET_STA_ID", Convert.ToInt32(NetStaIDKey)) IsNot Nothing Then
                rgPaymentstatus.MasterTableView.FindItemByKeyValue("NET_STA_ID", Convert.ToInt32(NetStaIDKey)).Selected = True
            End If
            rgPaymentstatus.MasterTableView.Items(rgPaymentstatus.SelectedItems(0).ItemIndex).FireCommandEvent("RowClick", "")
        End If


        If rgPaymentstatus.EditItems.Count <> 0 Then
            rgPaymentstatus.SelectedIndexes.Add(rgPaymentstatus.EditItems.Item(0).ItemIndex)
            rgPaymentstatus.MasterTableView.Items(rgPaymentstatus.EditItems.Item(0).ItemIndex).Selected = True

        End If

        If rgPaymentstatus.EditIndexes.Count = 1 Then
            rgPaymentstatus.ClientSettings.Selecting.AllowRowSelect = False
            rgPaymentstatus.ClientSettings.EnablePostBackOnRowClick = False
        End If
        If rgPaymentstatus.AllowFilteringByColumn Then
            TryCast(rgPaymentstatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPaymentstatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPaymentstatus.AllowFilteringByColumn Then
            TryCast(rgPaymentstatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPaymentstatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPaymentstatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsPaymentstatus_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPaymentstatus.Inserted
        If e.Exception Is Nothing Then
            NetStaIDKey = DirectCast(e.Entity, ClaimNetworkModel.NETWORK_PAYMENT_STATUS).NET_STA_ID
        End If
    End Sub
    Protected Sub edsPaymentstatus_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPaymentstatus.Updated
        If e.Exception Is Nothing Then
            NetStaIDKey = DirectCast(e.Entity, ClaimNetworkModel.NETWORK_PAYMENT_STATUS).NET_STA_ID
        End If
    End Sub

    Protected Sub edsPaymentstatus_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPaymentstatus.Selecting
        If e.DataSource.Where <> String.Empty Then
            If rgPaymentstatus.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgPaymentstatus, e.DataSource.Where).ToUpper
            End If
        End If
    End Sub
    Protected Sub rgPaymentstatus_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPaymentstatus.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPaymentstatus_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPaymentstatus.ItemUpdated
           If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPaymentstatus_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPaymentstatus.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgPaymentstatus.MasterTableView.GetColumn("NET_STA_CODE").CurrentFilterValue = "" Then
            rgPaymentstatus.MasterTableView.GetColumn("NET_STA_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPaymentstatus.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgPaymentstatus.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
