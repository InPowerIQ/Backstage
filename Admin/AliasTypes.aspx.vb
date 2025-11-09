''=================================================================================
'' Purpose :  To add Alias types 

'' Who               When           What
''--------           ---------      -----------------------------------------------
''Santhi             29-Sep-14      Initial
''
''Vigneshwari        10-Oct-2015    Change the Entity AdminModel to AdmPartiesModel,set row selection
''
''Santhi             02-Nov-2015    Changed the Filter functionalities
''
''Vijayalakshmi.R.S  07-Jul-2016    Revisit
''
''Freeda.S.N         04-Jan-2016    Added F8 option.
''=================================================================================
' Grid Used
' 1. rgAliasTypes  - EntityDataSource - edsAliasTypes
''=================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Admin_AliasTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_PtyAlsTypID As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsAliasTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmPartiesModel")
    End Sub

    Protected Sub rgAliasTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAliasTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_PtyAlsTypID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PTY_ALS_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_PtyAlsTypID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgAliasTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAliasTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgAliasTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgAliasTypes)
            rgAliasTypes.Rebind()
            TryCast(rgAliasTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgAliasTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAliasTypes.AllowFilteringByColumn = False
            rgAliasTypes.Rebind()
            TryCast(rgAliasTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgAliasTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAliasTypes)
            '' While initinsert filter need to off
        ElseIf e.CommandName = "InitInsert" Then
            rgAliasTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgAliasTypes)
            rgAliasTypes.MasterTableView.ClearSelectedItems()
        End If
    End Sub

    Protected Sub rgAliasTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAliasTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgAliasTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgAliasTypes.EditIndexes.Count > 0 Or rgAliasTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("AliasTypeEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("AliasDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAliasType As LinkButton = DirectCast(cmdItem.FindControl("lnkAliasType"), LinkButton)
                lnkAliasType.Text = "Edit Alias Type : " + DataBinder.Eval(e.Item.DataItem, "PTY_ALS_TYP_CODE").ToString
                lnkAliasType.OnClientClick = "return false"
                lnkAliasType.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAliasType"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If
        End If

        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAliasTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAliasTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgAliasTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAliasTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsAliasTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAliasTypes.Inserted
        If e.Exception Is Nothing Then
            l_PtyAlsTypID = TryCast(e.Entity, AdmPartiesModel.PARTY_ALIAS_TYPES).PTY_ALS_TYP_ID
        End If
    End Sub

    Protected Sub edsAliasTypes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsAliasTypes.Inserting
        Dim l_AliasTypes = TryCast(e.Entity, AdmPartiesModel.PARTY_ALIAS_TYPES)
        If l_AliasTypes IsNot Nothing Then
            l_AliasTypes.PTY_ALS_TYP_CODE = l_AliasTypes.PTY_ALS_TYP_CODE.Trim
        End If
    End Sub

    Protected Sub rgAliasTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAliasTypes.ItemInserted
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

    Protected Sub edsAliasTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAliasTypes.Selecting
        If rgAliasTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgAliasTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsAliasTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAliasTypes.Updated
        If e.Exception Is Nothing Then
            l_PtyAlsTypID = TryCast(e.Entity, AdmPartiesModel.PARTY_ALIAS_TYPES).PTY_ALS_TYP_ID
        End If
    End Sub

    Protected Sub edsAliasTypes_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsAliasTypes.Updating
        Dim l_AliasTypes = TryCast(e.Entity, AdmPartiesModel.PARTY_ALIAS_TYPES)
        If l_AliasTypes IsNot Nothing Then
            l_AliasTypes.PTY_ALS_TYP_CODE = l_AliasTypes.PTY_ALS_TYP_CODE.Trim
        End If
    End Sub

    Protected Sub rgAliasTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAliasTypes.ItemUpdated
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
        If rgAliasTypes.MasterTableView.GetColumn("PTY_ALS_TYP_CODE").CurrentFilterValue = "" Then
            rgAliasTypes.MasterTableView.GetColumn("PTY_ALS_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAliasTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgAliasTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgAliasTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgAliasTypes.PreRender
        If l_PtyAlsTypID = "" Then
            If rgAliasTypes.MasterTableView.Items.Count <> 0 And rgAliasTypes.MasterTableView.IsItemInserted <> True Then
                If rgAliasTypes.SelectedIndexes.Count = 0 And rgAliasTypes.EditIndexes.Count = 0 Then
                    rgAliasTypes.SelectedIndexes.Add(0)
                    rgAliasTypes.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgAliasTypes.MasterTableView.FindItemByKeyValue("PTY_ALS_TYP_ID", Convert.ToInt32(l_PtyAlsTypID)) IsNot Nothing Then
                rgAliasTypes.MasterTableView.FindItemByKeyValue("PTY_ALS_TYP_ID", Convert.ToInt32(l_PtyAlsTypID)).Selected = True
            End If
        End If

        If rgAliasTypes.AllowFilteringByColumn Then
            TryCast(rgAliasTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAliasTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAliasTypes.AllowFilteringByColumn Then
            TryCast(rgAliasTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAliasTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAliasTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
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

    Protected Sub rbAliasTypes_OnClick(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbAliasTypes.Click
        If rgAliasTypes.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each Item As GridFilteringItem In rgAliasTypes.MasterTableView.GetItems(GridItemType.FilteringItem)
                Item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
