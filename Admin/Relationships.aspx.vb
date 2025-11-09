''================================================================================================================================
' Purpose : To add Relationships.

' Who                   When           What
''--------             -------        -------
''Siddharth          01-oct-14          Initial
''
''Bala               16-Sep-15          Added in OnClientKeyPressing for combo box.
''
''Vigneshwari        06-Oct-2015        Change the Entity AdminModel to AdmPartiesModel
''
''Saranya A          02-Nov-2015        Made Changes for filter
''
''Vijayalakshmi.R.S  06-Jul-2016        Revisit
''
''Freeda.S.N         04-Jan-2016         Added F8 option.
''================================================================================================================================
' Grid Used
' 1. rgRelationships - EntityDataSource - edsRelationships

''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_Relationships
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_Relation As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsRelationships.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmPartiesModel")
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgRelationships.MasterTableView.GetColumn("REL_CODE").CurrentFilterValue = "" Then
            rgRelationships.MasterTableView.GetColumn("REL_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgRelationships.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgRelationships.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgRelationships.MasterTableView.GetColumn("EDI_RELATIONSHIP_CODE").CurrentFilterValue = "" Then
            rgRelationships.MasterTableView.GetColumn("EDI_RELATIONSHIP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each RelationshipCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf RelationshipCol Is GridTemplateColumn Then
                Dim RelationshipClmn As GridTemplateColumn = TryCast(RelationshipCol, GridTemplateColumn)
                RelationshipClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgRelationships_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRelationships.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Relation = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("REL_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Relation = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgRelationships.AllowFilteringByColumn = True
            ClearFilterExpression(rgRelationships)
            rgRelationships.Rebind()
            TryCast(rgRelationships.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgRelationships.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRelationships.AllowFilteringByColumn = False
            rgRelationships.Rebind()
            TryCast(rgRelationships.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgRelationships.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgRelationships)
            '' While initinsert filter need to off
        ElseIf e.CommandName = "InitInsert" Then
            rgRelationships.AllowFilteringByColumn = False
            ClearFilterExpression(rgRelationships)
            rgRelationships.MasterTableView.ClearSelectedItems()
        End If
    End Sub

    Protected Sub rgRelationships_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgRelationships.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgRelationships.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing

            If rgRelationships.EditIndexes.Count > 0 Or rgRelationships.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("RelationshipsEditColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("RelationshipDeletecolumn").Controls(0), ImageButton).Visible = False

                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                lnkAddBtn.Text = "Edit Relationship : " + DataBinder.Eval(e.Item.DataItem, "REL_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")

            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRelationships.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("REL_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRelationships.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("REL_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgRelationships_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRelationships.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRelationships_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRelationships.ItemInserted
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

    Protected Sub rgRelationships_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRelationships.ItemUpdated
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

    Protected Sub edsRelationships_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRelationships.Inserted
        If e.Exception Is Nothing Then
            l_Relation = TryCast(e.Entity, AdmPartiesModel.RELATIONSHIP_TYPES).REL_TYP_ID
        End If
    End Sub

    Protected Sub edsRelationships_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRelationships.Selecting
        If rgRelationships.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgRelationships, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsRelationships_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRelationships.Updated
        If e.Exception Is Nothing Then
            l_Relation = TryCast(e.Entity, AdmPartiesModel.RELATIONSHIP_TYPES).REL_TYP_ID
        End If
    End Sub

    Protected Sub rgRelationships_PreRender(sender As Object, e As System.EventArgs) Handles rgRelationships.PreRender
        If l_Relation = "" Then
            If rgRelationships.MasterTableView.Items.Count <> 0 And rgRelationships.MasterTableView.IsItemInserted <> True Then
                If rgRelationships.SelectedIndexes.Count = 0 And rgRelationships.EditIndexes.Count = 0 Then
                    rgRelationships.SelectedIndexes.Add(0)
                    rgRelationships.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgRelationships.MasterTableView.FindItemByKeyValue("REL_TYP_ID", Convert.ToInt32(l_Relation)) IsNot Nothing Then
                rgRelationships.MasterTableView.FindItemByKeyValue("REL_TYP_ID", Convert.ToInt32(l_Relation)).Selected = True
            End If
        End If

        If rgRelationships.AllowFilteringByColumn Then
            TryCast(rgRelationships.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRelationships.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRelationships.AllowFilteringByColumn Then
            TryCast(rgRelationships.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRelationships.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRelationships.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rbRelationships_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbRelationships.Click
        If rgRelationships.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each item As GridFilteringItem In rgRelationships.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
