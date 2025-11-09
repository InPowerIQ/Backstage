'=====================================================================================
'' Purpose : To Set up fill in documents screens

''   Who                    When                What  
'' ----------            -----------           -------
''  Revathy.P             04-07-2015           Initial
''
''  Manimaran.M           09-10-2015            To add Upload Function    
''
''  Revathy.P             11-18-2015           Made Changes For Filter and Sorting.
''
''  Ramsekar.K            12-15-2015           Alignment Changes.   
''
''  Manimaran.M           18-Feb-16            Revisit the page and change document format 
''
''  Surendar.R            13-Sep-16            To add style sheet 
'=====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Partial Class ADS_Fill_in_documents
    Inherits System.Web.UI.Page
    Dim editItem As GridEditableItem
    Dim l_connstr As New ConnString
    Dim fillin As String
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsFillinDocs.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSTrainingCatDocOrderModel")
    End Sub

    Protected Sub rgFillindocs_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFillindocs.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                fillin = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("FILL_IN_DOC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            fillin = ""
        End If
        If e.CommandName = "ShowFilter" Then
            rgFillindocs.AllowFilteringByColumn = True
            ClearFilterExpression(rgFillindocs)
            rgFillindocs.Rebind()
            TryCast(rgFillindocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgFillindocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgFillindocs.AllowFilteringByColumn = False
            rgFillindocs.Rebind()
            TryCast(rgFillindocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgFillindocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgFillindocs)
        End If

        If e.CommandName = "InitInsert" Then
            rgFillindocs.AllowFilteringByColumn = False
            ClearFilterExpression(rgFillindocs)
            rgFillindocs.MasterTableView.ClearSelectedItems()
        End If
    End Sub
    Protected Sub rgFillindocs_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgFillindocs.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgFillindocs.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgFillindocs.EditIndexes.Count > 0 Or rgFillindocs.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linInsbtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddfillindocs"), LinkButton)
                linInsbtn.Text = "Edit Fill-In Docs : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                linInsbtn.OnClientClick = "return false"
                linInsbtn.Style.Add("cursor", "default")
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkInsbtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddfillindocs"), LinkButton)
                linkInsbtn.Text = "Add Fill-In Docs "
                linkInsbtn.OnClientClick = "return false"
                linkInsbtn.Style.Add("cursor", "default")
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem Then
                editItem = TryCast(e.Item, GridEditableItem)
                If (editItem.IsInEditMode And editItem.OwnerTableView.IsItemInserted = False) Then
                    Dim rcbFillindocs As RadComboBox = TryCast(e.Item.FindControl("rcbFillindocs"), RadComboBox)
                    rcbFillindocs.SelectedValue = DataBinder.Eval(e.Item.DataItem, "FILL_IN_DOC_TYPE").ToString
                    rcbFillindocs.Text = DataBinder.Eval(e.Item.DataItem, "FILL_IN_DOC_TYPE").ToString
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgFillindocs.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbFillindocs As RadComboBox = TryCast(edititem("FILL_IN_DOC_TYPE").FindControl("rcbFillindocs"), RadComboBox)
                    rcbFillindocs.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgFillindocs.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbFillindocs As RadComboBox = TryCast(edititem("FILL_IN_DOC_TYPE").FindControl("rcbFillindocs"), RadComboBox)
                    rcbFillindocs.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgFillindocs_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgFillindocs.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgFillindocs_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgFillindocs.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgFillindocs_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgFillindocs.ItemUpdated
       If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsFillinDocs_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFillinDocs.Inserted, edsFillinDocs.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramFillinDocs.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                ramFillinDocs.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            fillin = DirectCast(e.Entity, ADSTrainingCatDocOrderModel.FILL_IN_DOCS).FILL_IN_DOC_ID
        End If
    End Sub
    
    Protected Sub rgFillindocs_PreRender(sender As Object, e As System.EventArgs) Handles rgFillindocs.PreRender
        If fillin = "" Then
            If rgFillindocs.MasterTableView.Items.Count <> 0 And rgFillindocs.SelectedIndexes.Count = 0 And rgFillindocs.EditIndexes.Count = 0 And Not rgFillindocs.MasterTableView.IsItemInserted Then
                rgFillindocs.SelectedIndexes.Add(0)
                rgFillindocs.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgFillindocs.MasterTableView.FindItemByKeyValue("FILL_IN_DOC_ID", Convert.ToInt32(fillin)) IsNot Nothing Then
                rgFillindocs.MasterTableView.FindItemByKeyValue("FILL_IN_DOC_ID", Convert.ToInt32(fillin)).Selected = True
            End If
        End If

        If rgFillindocs.EditIndexes.Count = 1 Or rgFillindocs.MasterTableView.IsItemInserted Then
            rgFillindocs.ClientSettings.Selecting.AllowRowSelect = False
            rgFillindocs.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgFillindocs.ClientSettings.Selecting.AllowRowSelect = True
            rgFillindocs.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If rgFillindocs.AllowFilteringByColumn Then
            TryCast(rgFillindocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFillindocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgFillindocs.AllowFilteringByColumn Then
            TryCast(rgFillindocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgFillindocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFillindocs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    Protected Sub edsFillinDocs_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFillinDocs.Selecting
        If rgFillindocs.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgFillindocs, e.DataSource.Where).ToUpper
        End If
    End Sub
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgFillindocs.MasterTableView.GetColumn("FILL_IN_DOC_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFillindocs.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFillindocs.MasterTableView.GetColumn("SCREEN_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
