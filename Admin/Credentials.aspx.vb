'=====================================================================================
'' Purpose : To get Admin/Credentials

''   Who                    When                What  
'' ----------            -----------           -------
'' Kavikumar            30-Sep-2014           Initial
''
'' Vigneshwari           06-Oct-2015           Change the Entity AdminModel to AdmPartiesModel 
''
'' Saranya A             02-Nov-2015           Made Changes for filter
''  
''Vijayalakshmi.R.S      12-Jul-2016           Revisit 
''
'' Freeda.S.N           04-Jan-2016           Added F8 option.
'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Admin_Credentials
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim CredentialEdit As String = ""
    Dim CredentialKey As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsCredentialTypes.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "AdmPartiesModel")
        edsCredentials.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "AdmPartiesModel")
        hfCrenditialRow.Value = ""
    End Sub

    Protected Sub rgCredentialTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCredentialTypes.ItemCommand

        If e.CommandName = "InitInsert" Then
            rgCredentialTypes.ClientSettings.Selecting.AllowRowSelect = False
            rgCredentialTypes.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgCredentialTypes.ClientSettings.Selecting.AllowRowSelect = True
            rgCredentialTypes.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "RowClick" Then
            rgCredentials.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgCredentialTypes.AllowFilteringByColumn = True
            TryCast(rgCredentialTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredTypShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCredentialTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredTypShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgCredentialTypes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCredentialTypes.AllowFilteringByColumn = False
            CredentClearFilter(rgCredentialTypes)
            TryCast(rgCredentialTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredTypShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCredentialTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredTypShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgCredentialTypes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            CredentClearFilter(rgCredentialTypes)
            rgCredentialTypes.Rebind()
            rgCredentialTypes.AllowFilteringByColumn = True
            '' While initinsert filter need to off
        ElseIf e.CommandName = "InitInsert" Then
            rgCredentialTypes.AllowFilteringByColumn = False
            CredentClearFilter(rgCredentialTypes)
            rgCredentialTypes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfCrenditialRow.Value = "YES"
            rgCredentialTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgCredentialTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgCredentialTypes.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                CredentialEdit = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            CredentialEdit = ""
        End If
    End Sub

    Protected Sub CredentClearFilter(filtergrid As RadGrid)
        For Each Credentcol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Credentcol Is GridTemplateColumn Then
                Dim CredentClumn As GridTemplateColumn = TryCast(Credentcol, GridTemplateColumn)
                CredentClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgCredentialTypes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgCredentialTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgCredentialTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgCredentialTypes.EditIndexes.Count > 0 Or rgCredentialTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("lnkCredentialType"), LinkButton)
                linkinsbtn.Text = "Edit Credential Type : " + DataBinder.Eval(e.Item.DataItem, "CT_CODE").ToString
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCredTypShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCredTypClearFilter"), LinkButton).Visible = False

            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("lnkCredentialType"), LinkButton)
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "defalut")
                DirectCast(cmditem.FindControl("lnkCredTypShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCredTypClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCredentialTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CT_CODE").FindControl("rtbCode"), RadTextBox).Focus()

                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCredentialTypes.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("CT_CODE").FindControl("rtbCode"), RadTextBox).Focus()

            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgCredentialTypes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCredentialTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCredentialTypes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCredentialTypes.ItemInserted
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

    Protected Sub rgCredentialTypes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCredentialTypes.ItemUpdated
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

    Protected Sub rgCredentials_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCredentials.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgCredentials.AllowFilteringByColumn = True
            TryCast(rgCredentials.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredentiaShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCredentials.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredentiaShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgCredentials.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCredentials.AllowFilteringByColumn = False
            CredentClearFilter(rgCredentials)
            TryCast(rgCredentials.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredentiaShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCredentials.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredentiaShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgCredentials.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            CredentClearFilter(rgCredentials)
            rgCredentials.Rebind()
            rgCredentials.AllowFilteringByColumn = True
            '' While initinsert filter need to off
        ElseIf e.CommandName = "InitInsert" Then
            rgCredentials.AllowFilteringByColumn = False
            CredentClearFilter(rgCredentials)
            rgCredentials.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "RebindGrid" Then
            rgCredentials.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfCrenditialRow.Value = "YES"
            rgCredentials.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgCredentials.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                CredentialKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CRE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            CredentialKey = ""
        End If

    End Sub

    Protected Sub rgCredentials_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgCredentials.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgCredentials.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgCredentials.EditIndexes.Count > 0 Or rgCredentials.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = TryCast(cmditem.FindControl("lnkCredential"), LinkButton)
                DirectCast(cmditem.FindControl("lnkCredentiaShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCredentialClearFilter"), LinkButton).Visible = False
                linkinsbtn.Text = "Edit Credentials : " + DataBinder.Eval(e.Item.DataItem, "NAME").ToString
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")

            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = TryCast(cmditem.FindControl("lnkCredential"), LinkButton)
                DirectCast(cmditem.FindControl("lnkCredentiaShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCredentialClearFilter"), LinkButton).Visible = False
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCredentials.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("NAME").FindControl("rtbName"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCredentials.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("NAME").FindControl("rtbName"), RadTextBox).Focus()
            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgCredentials_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCredentials.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCredentials_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCredentials.ItemInserted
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

    Protected Sub rgCredentials_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCredentials.ItemUpdated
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


    Protected Sub rgCredentialTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgCredentialTypes.PreRender
        If CredentialEdit = "" Then
            If rgCredentialTypes.MasterTableView.Items.Count <> 0 And rgCredentialTypes.SelectedIndexes.Count = 0 And rgCredentialTypes.EditIndexes.Count = 0 And Not rgCredentialTypes.MasterTableView.IsItemInserted Then
                rgCredentialTypes.SelectedIndexes.Add(0)
                rgCredentialTypes.MasterTableView.Items(0).Selected = True
                rgCredentialTypes.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgCredentialTypes.MasterTableView.FindItemByKeyValue("CT_ID", Convert.ToInt32(CredentialEdit)) IsNot Nothing Then
                rgCredentialTypes.MasterTableView.FindItemByKeyValue("CT_ID", Convert.ToInt32(CredentialEdit)).Selected = True
                rgCredentialTypes.MasterTableView.FindItemByKeyValue("CT_ID", Convert.ToInt32(CredentialEdit)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgCredentialTypes.EditItems.Count <> 0 Then
            rgCredentialTypes.SelectedIndexes.Add(rgCredentialTypes.EditItems.Item(0).ItemIndex)
            rgCredentialTypes.MasterTableView.Items(rgCredentialTypes.EditItems.Item(0).ItemIndex).Selected = True
        End If

        If rgCredentialTypes.MasterTableView.Items.Count = 0 Or rgCredentialTypes.MasterTableView.IsItemInserted Then
            rgCredentials.Rebind()
        End If

        If rgCredentialTypes.AllowFilteringByColumn Then
            TryCast(rgCredentialTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredTypShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCredentialTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredTypShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCredentialTypes.AllowFilteringByColumn Then
            TryCast(rgCredentialTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredTypShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCredentialTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredTypShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCredentialTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredTypClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        ''Credential Type
        If rgCredentialTypes.MasterTableView.GetColumn("CT_CODE").CurrentFilterValue = "" Then
            rgCredentialTypes.MasterTableView.GetColumn("CT_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgCredentialTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgCredentialTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        '' Credential
        If rgCredentials.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgCredentials.MasterTableView.GetColumn("NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgCredentials.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgCredentials.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsCredentials_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCredentials.Inserted
        If e.Exception Is Nothing Then
            CredentialKey = DirectCast(e.Entity, AdmPartiesModel.CREDENTIALS).CRE_ID
        End If
    End Sub

    Protected Sub edsCredentials_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCredentials.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgCredentials.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgCredentials, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CT_ID=" & If(rgCredentialTypes.SelectedValue Is Nothing, "0", rgCredentialTypes.SelectedValue)
    End Sub

    Protected Sub rgCredentials_PreRender(sender As Object, e As System.EventArgs) Handles rgCredentials.PreRender
        If CredentialKey = "" Then
            If rgCredentials.MasterTableView.Items.Count <> 0 And rgCredentials.SelectedIndexes.Count = 0 And rgCredentials.EditIndexes.Count = 0 And Not rgCredentials.MasterTableView.IsItemInserted Then
                rgCredentials.SelectedIndexes.Add(0)
                rgCredentials.MasterTableView.Items(0).Selected = True
                rgCredentials.MasterTableView.Items(0).FireCommandEvent("RowClick", "")

            End If
        Else
            If rgCredentials.MasterTableView.FindItemByKeyValue("CRE_ID", Convert.ToInt32(CredentialKey)) IsNot Nothing Then
                rgCredentials.MasterTableView.FindItemByKeyValue("CRE_ID", Convert.ToInt32(CredentialKey)).Selected = True
                rgCredentials.MasterTableView.FindItemByKeyValue("CRE_ID", Convert.ToInt32(CredentialKey)).FireCommandEvent("RowClick", "")
            End If
        End If
        If rgCredentials.AllowFilteringByColumn Then
            TryCast(rgCredentials.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredentiaShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCredentials.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredentiaShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCredentials.AllowFilteringByColumn Then
            TryCast(rgCredentials.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredentiaShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCredentials.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredentiaShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCredentials.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCredentialClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsCredentialTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCredentialTypes.Inserted
        If e.Exception Is Nothing Then
            CredentialEdit = DirectCast(e.Entity, AdmPartiesModel.CREDENTIAL_TYPES).CT_ID
        End If
    End Sub

    Protected Sub edsCredentialTypes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCredentialTypes.Selecting
        If rgCredentialTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgCredentialTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsCredentialTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCredentialTypes.Updated
        If e.Exception Is Nothing Then
            CredentialEdit = DirectCast(e.Entity, AdmPartiesModel.CREDENTIAL_TYPES).CT_ID
        End If

    End Sub

    Protected Sub edsCredentials_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCredentials.Updated
        If e.Exception Is Nothing Then
            CredentialKey = DirectCast(e.Entity, AdmPartiesModel.CREDENTIALS).CRE_ID
        End If
    End Sub

    Protected Sub rbCredentials_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCredentials.Click
        If rgCredentialTypes.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each item As GridFilteringItem In rgCredentialTypes.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
