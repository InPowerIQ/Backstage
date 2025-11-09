'' ===============================================================================================================================================================================
'' ===============================================================================================================================================================================
''  Purpose:  To Insert/Update the Provided Services for the Groups
''
''  Parameters:1. hfGrpProvSevId        - "GRP_ID" 
''===============================================================================================================================================================================
'' Modification History:
'' 
''
''  Who             When            What
'' --------         ---------       ------------------------------------------
''
'' Shahithya        17-Mar-2015     User Control for Provided Services Based on Groups
''
'' Kavikumar        11-Sep-2015     Radgrid EditMode changed into  BatchEdit
''
'' Anandhi          01-Oct-2015     Model Name = SetGroupsModel
''=============================================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.Data.OracleClient

Partial Class Tools_ucGroupProvidedServ
    Inherits System.Web.UI.UserControl
    Dim l_Connstr As New ConnString
    Dim l_ProService As String
    Dim l_admSevid As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsGrpProvService.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "SetGroupsModel")
        sdsAdminServ.ConnectionString = l_Connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        If Request("Context") = "View" Then
            rgGrpProvService.MasterTableView.Columns.FindByUniqueName("GrpProvServDelClmn").Visible = False
            rgGrpProvService.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        End If
    End Sub

    Protected Sub rgGrpProvService_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGrpProvService.ItemCommand

        If e.CommandName = "InitInsert" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            If Not argument.NewValues Is Nothing Then
                l_admSevid = argument.NewValues("ADMIN_SERVICES.ADM_SERV_CODE")
                Dim newValues As Hashtable = argument.NewValues
                newValues.Remove("ADMIN_SERVICES.ADM_SERV_CODE")
                newValues.Remove("ADMIN_SERVICES.DESCRIPTION")
                newValues.Add("ADM_SERV_ID", l_admSevid)
            End If
        End If

        If e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            If Not argument.NewValues Is Nothing Then
                Dim newValues As Hashtable = argument.NewValues
                If argument.NewValues IsNot Nothing Then
                    newValues.Remove("ADMIN_SERVICES.DESCRIPTION")
                    newValues.Remove("ADMIN_SERVICES.ADM_SERV_CODE")
                End If
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgGrpProvService.AllowFilteringByColumn = True
            TryCast(rgGrpProvService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgGrpProvService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
            rgGrpProvService.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgGrpProvService.AllowFilteringByColumn = False
            AltKeysClearFilter(rgGrpProvService)
            TryCast(rgGrpProvService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgGrpProvService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
            rgGrpProvService.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AltKeysClearFilter(rgGrpProvService)
            rgGrpProvService.Rebind()
            rgGrpProvService.AllowFilteringByColumn = True
        End If
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_ProService = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GRP_ADM_SERV_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_ProService = ""
        End If

    End Sub

    Protected Sub rgGrpProvService_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgGrpProvService.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
            If rgGrpProvService.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                Dim cmdItem As GridCommandItem = DirectCast(rgGrpProvService.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                If e.Item.OwnerTableView.IsItemInserted = False Then
                    TryCast(dataItem("GrpProvServDelClmn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure want to delete this Provider Service - {0}?');", TryCast(dataItem.FindControl("lblAdmServCode"), Label).Text)
                End If
                ''hide add button after clicking add new button
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgGrpProvService.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ADMIN_SERVICES.ADM_SERV_CODE").FindControl("rcbAdminServices"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgGrpProvService.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ADMIN_SERVICES.ADM_SERV_CODE").FindControl("rcbEditAdminServices"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If


        If TypeOf e.Item Is GridCommandItem Then
            Dim cmdItem As GridCommandItem = TryCast(e.Item, GridCommandItem)
            Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
            If Request("Context") = "View" Then
                DirectCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Visible = False
                lnkinsBtn.Text = "Provider Service"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

    End Sub

    Protected Sub rgGrpProvService_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgGrpProvService.ItemInserted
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

    Protected Sub rgGrpProvService_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgGrpProvService.ItemUpdated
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

    Protected Sub rgGrpProvService_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgGrpProvService.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsGrpProvService_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsGrpProvService.Selecting
        If hfGrpProvSevId.Value <> "" Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it.GRP_ID=" + hfGrpProvSevId.Value
        Else
            e.DataSource.Where += "it.GRP_ID=0"
        End If
        If rgGrpProvService.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_Connstr.GenerateWhereClause(rgGrpProvService, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgGrpProvService.Columns(0).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgGrpProvService.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgGrpProvService.Columns(2).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgGrpProvService.Columns(3).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgGrpProvService.Columns(4).CurrentFilterFunction = GridKnownFunction.StartsWith

    End Sub


    Protected Sub rgGrpProvService_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGrpProvService.PreRender
        If l_ProService = "" Then
            If rgGrpProvService.MasterTableView.Items.Count > 0 And rgGrpProvService.SelectedIndexes.Count = 0 Then
                rgGrpProvService.SelectedIndexes.Add(0)
                rgGrpProvService.MasterTableView.Items(0).Selected = True
                rgGrpProvService.Items(0).FireCommandEvent("RowClick", "")

            End If
        Else
            If rgGrpProvService.MasterTableView.FindItemByKeyValue("GRP_ADM_SERV_ID", Convert.ToInt32(l_ProService)) IsNot Nothing Then
                rgGrpProvService.MasterTableView.FindItemByKeyValue("GRP_ADM_SERV_ID", Convert.ToInt32(l_ProService)).Selected = True
            End If
        End If
        If rgGrpProvService.AllowFilteringByColumn Then
            TryCast(rgGrpProvService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgGrpProvService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgGrpProvService.AllowFilteringByColumn Then
            TryCast(rgGrpProvService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgGrpProvService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgGrpProvService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub edsGrpProvService_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGrpProvService.Inserted
        If e.Exception Is Nothing Then
            l_ProService = TryCast(e.Entity, SetGroupsModel.GROUP_ADMIN_SERVICES).GRP_ADM_SERV_ID
        End If
    End Sub

    Protected Sub edsGrpProvService_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGrpProvService.Updated
        If e.Exception Is Nothing Then
            l_ProService = TryCast(e.Entity, SetGroupsModel.GROUP_ADMIN_SERVICES).GRP_ADM_SERV_ID
        End If
    End Sub

    Protected Sub AltKeysClearFilter(ByVal filtergrid As RadGrid)
        For Each Altcol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Altcol Is GridTemplateColumn Then
                Dim AltkeyClumn As GridTemplateColumn = TryCast(Altcol, GridTemplateColumn)
                AltkeyClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

End Class
