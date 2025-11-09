''=======================================================================
'' Purpose :  To add Modifiers 

'' Who               When           What
''--------           ---------      -------------------------------------
''Santhi             16-Oct-14      Initial
''
''Revathy            06-Oct-15     Made Change of Admin Model in to AdmClaimCodeModel
''
''Santhi             02-Nov-15     Changed Fliter functionalities and set Row selection
''
''Palani. R         13-Jun-16       Revisit
''=======================================================================
' Grid Used
' 1.  rgModifiers  - EntityDataSource - edsModifiers
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_Modifiers
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_ModID As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsModifiers.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimCodeModel")
    End Sub

    Protected Sub rgModifiers_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgModifiers.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_ModID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("MOD_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_ModID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgModifiers.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgModifiers.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgModifiers.AllowFilteringByColumn = True
            ClearFilterExpression(rgModifiers)
            rgModifiers.Rebind()
            TryCast(rgModifiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgModifiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgModifiers.AllowFilteringByColumn = False
            rgModifiers.Rebind()
            TryCast(rgModifiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgModifiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgModifiers)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgModifiers)
            rgModifiers.AllowFilteringByColumn = False
            rgModifiers.Rebind()
        End If
    End Sub

    Protected Sub rgModifiers_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgModifiers.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgModifiers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgModifiers.EditIndexes.Count > 0 Or rgModifiers.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("ModifiersEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("ModifiersDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddButton"), LinkButton)
                lnkinsBtn.Text = "Edit Modifier : " + DataBinder.Eval(e.Item.DataItem, "MOD_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddButton"), LinkButton)
                lnkinsBtn.Text = "Add Modifier"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgModifiers.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgModifiers.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgModifiers_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgModifiers.ItemDeleted
         If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsModifiers_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsModifiers.Inserted
        If e.Exception Is Nothing Then
            l_ModID = TryCast(e.Entity, AdmClaimCodeModel.MODIFIERS).MOD_ID
        End If
    End Sub

    Protected Sub edsModifiers_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsModifiers.Inserting
        Dim l_Modifiers = TryCast(e.Entity, AdmClaimCodeModel.MODIFIERS)
        If l_Modifiers IsNot Nothing Then
            l_Modifiers.MOD_CODE = l_Modifiers.MOD_CODE.Trim
        End If
    End Sub

    Protected Sub rgModifiers_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgModifiers.ItemInserted
          If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsModifiers_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsModifiers.Selecting
        If rgModifiers.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgModifiers, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsModifiers_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsModifiers.Updated
        If e.Exception Is Nothing Then
            l_ModID = TryCast(e.Entity, AdmClaimCodeModel.MODIFIERS).MOD_ID
        End If
    End Sub

    Protected Sub edsModifiers_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsModifiers.Updating
        Dim l_Modifiers = TryCast(e.Entity, AdmClaimCodeModel.MODIFIERS)
        If l_Modifiers IsNot Nothing Then
            l_Modifiers.MOD_CODE = l_Modifiers.MOD_CODE.Trim
        End If
    End Sub

    Protected Sub rgModifiers_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgModifiers.ItemUpdated
         If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgModifiers.MasterTableView.GetColumn("MOD_CODE").CurrentFilterValue = "" Then
            rgModifiers.MasterTableView.GetColumn("MOD_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgModifiers.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgModifiers.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub rgModifiers_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgModifiers.PreRender
        If l_ModID = "" Then
            If rgModifiers.MasterTableView.Items.Count <> 0 And rgModifiers.MasterTableView.IsItemInserted <> True Then
                If rgModifiers.SelectedIndexes.Count = 0 And rgModifiers.EditIndexes.Count = 0 Then
                    rgModifiers.SelectedIndexes.Add(0)
                    rgModifiers.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgModifiers.MasterTableView.FindItemByKeyValue("MOD_ID", Convert.ToInt32(l_ModID)) IsNot Nothing Then
                rgModifiers.MasterTableView.FindItemByKeyValue("MOD_ID", Convert.ToInt32(l_ModID)).Selected = True
            End If
        End If

        If rgModifiers.AllowFilteringByColumn Then
            TryCast(rgModifiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgModifiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgModifiers.AllowFilteringByColumn Then
            TryCast(rgModifiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgModifiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgModifiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Gridfiltercolumn As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Gridfiltercolumn Is GridTemplateColumn Then
                Dim GridfilterTmpcolumn As GridTemplateColumn = TryCast(Gridfiltercolumn, GridTemplateColumn)
                GridfilterTmpcolumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
