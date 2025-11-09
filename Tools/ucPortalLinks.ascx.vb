'' ===============================================================================================================================================================================
'' ===============================================================================================================================================================================
''  Purpose:  To Insert/Update the Portal Links for the Groups
''
''  Parameters:1. hfGrpPrtlLinksId        - "GRP_ID" 
''===============================================================================================================================================================================
'' Modification History:
'' 
''
''  Who             When            What
'' --------         ---------       ------------------------------------------
''
'' Shahithya        18-Mar-2015     User Control for Displaying Portal Links Based on Groups
'' Anandhi          01-Oct-2015     Model Name = SetGroupsModel
'' Shahithya        02-Nov-2015     Filter MixedCase Changes
'' Shahithya        12-Nov-2015     To Clear filter while inserting the record.
''=============================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient

Partial Class Tools_ucPortalLinks
    Inherits System.Web.UI.UserControl
    Dim l_Connstr As New ConnString
    Dim l_PortalLnk As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsGrpPortalLinks.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "SetGroupsModel")

        If Request("Context") = "View" Then
            rgGrpPortalLink.MasterTableView.Columns.FindByUniqueName("GrpPortalEditCmdColumn").Visible = False
            rgGrpPortalLink.MasterTableView.Columns.FindByUniqueName("GridPortLnkDelClmn").Visible = False
        End If
    End Sub

    Protected Sub rgGrpPortalLink_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGrpPortalLink.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgGrpPortalLink.AllowFilteringByColumn = True
            TryCast(rgGrpPortalLink.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgGrpPortalLink.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortLnkFilter"), LinkButton).CommandName = "RemoveFilter"
            rgGrpPortalLink.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgGrpPortalLink.AllowFilteringByColumn = False
            PortalClearFilter(rgGrpPortalLink)
            TryCast(rgGrpPortalLink.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgGrpPortalLink.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortLnkFilter"), LinkButton).CommandName = "ShowFilter"
            rgGrpPortalLink.Rebind()
        ElseIf e.CommandName = "ClearFilter" Or e.CommandName = "Filter" Then
            rgGrpPortalLink.MasterTableView.FilterExpression = ""
            PortalClearFilter(rgGrpPortalLink)
            rgGrpPortalLink.Rebind()
            rgGrpPortalLink.AllowFilteringByColumn = True
        ElseIf e.CommandName = "InitInsert" Then
            rgGrpPortalLink.AllowFilteringByColumn = False
            PortalClearFilter(rgGrpPortalLink)
            rgGrpPortalLink.MasterTableView.ClearSelectedItems()
            rgGrpPortalLink.Rebind()
        End If

        'If e.CommandName = "RebindGrid" Then
        '    rgGrpPortalLink.Rebind()
        'End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_PortalLnk = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PORT_OTHER_LINK_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_PortalLnk = ""
        End If
    End Sub

    Protected Sub rgGrpPortalLink_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgGrpPortalLink.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgGrpPortalLink.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                Dim cmdItem As GridCommandItem = DirectCast(rgGrpPortalLink.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                Dim imgEdit As ImageButton = TryCast(dataItem("GrpPortalEditCmdColumn").Controls(0), ImageButton)
                ''To hide edit and delete button  while editing
                If rgGrpPortalLink.EditIndexes.Count > 0 Or rgGrpPortalLink.MasterTableView.IsItemInserted Then

                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataItem("GridPortLnkDelClmn").Controls(0), ImageButton).Visible = False
                    End If
                End If

                '' hide add button and show edited field
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Portal Link : " + DataBinder.Eval(e.Item.DataItem, "WEBSITE").ToString
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkPortLnkFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkPrtClearFilter"), LinkButton).Visible = False
                End If

                ''hide add button after clicking add new button
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                    DirectCast(cmdItem.FindControl("lnkPortLnkFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkPrtClearFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                End If
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgGrpPortalLink.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("WEBSITE").FindControl("rtbWebsite"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgGrpPortalLink.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("WEBSITE").FindControl("rtbWebsite"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgGrpPortalLink, "Portal Links")
        End If
    End Sub

    Protected Sub rgGrpPortalLink_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgGrpPortalLink.ItemInserted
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

    Protected Sub rgGrpPortalLink_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgGrpPortalLink.ItemUpdated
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

    Protected Sub rgGrpPortalLink_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgGrpPortalLink.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsGrpPortalLinks_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsGrpPortalLinks.Selecting
        If hfGrpPrtlLinksId.Value <> "" Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it.GRP_ID=" + hfGrpPrtlLinksId.Value
            If rgGrpPortalLink.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_Connstr.GenerateWhereClause(rgGrpPortalLink, e.DataSource.Where).ToUpper
            End If
        Else
            e.DataSource.Where += "it.GRP_ID=0"
        End If
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgGrpPortalLink.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgGrpPortalLink.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub PortalClearFilter(filtergrid As RadGrid)
        For Each PortalCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf PortalCol Is GridTemplateColumn Then
                Dim PortalClumn As GridTemplateColumn = TryCast(PortalCol, GridTemplateColumn)
                PortalClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgGrpPortalLink_PreRender(sender As Object, e As System.EventArgs) Handles rgGrpPortalLink.PreRender
        If rgGrpPortalLink.AllowFilteringByColumn Then
            TryCast(rgGrpPortalLink.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgGrpPortalLink.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortLnkFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgGrpPortalLink.AllowFilteringByColumn Then
            TryCast(rgGrpPortalLink.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortLnkFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgGrpPortalLink.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgGrpPortalLink.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPrtClearFilter"), LinkButton).Visible = False
        End If

        If l_PortalLnk = "" Then
            If rgGrpPortalLink.MasterTableView.Items.Count <> 0 And rgGrpPortalLink.MasterTableView.IsItemInserted <> True Then
                If rgGrpPortalLink.SelectedIndexes.Count = 0 And rgGrpPortalLink.EditIndexes.Count = 0 Then
                    rgGrpPortalLink.SelectedIndexes.Add(0)
                    rgGrpPortalLink.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgGrpPortalLink.MasterTableView.FindItemByKeyValue("PORT_OTHER_LINK_ID", Convert.ToInt32(l_PortalLnk)) IsNot Nothing Then
                rgGrpPortalLink.MasterTableView.FindItemByKeyValue("PORT_OTHER_LINK_ID", Convert.ToInt32(l_PortalLnk)).Selected = True
            End If
        End If
    End Sub

    Protected Sub edsGrpPortalLinks_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGrpPortalLinks.Updated
        If e.Exception Is Nothing Then
            l_PortalLnk = TryCast(e.Entity, SetGroupsModel.PORTAL_OTHER_LINKS).PORT_OTHER_LINK_ID
        End If
    End Sub

    Protected Sub edsGrpPortalLinks_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGrpPortalLinks.Inserted
        If e.Exception Is Nothing Then
            l_PortalLnk = TryCast(e.Entity, SetGroupsModel.PORTAL_OTHER_LINKS).PORT_OTHER_LINK_ID
        End If
    End Sub
End Class
