'' ===============================================================================================================================================================================
'' ===============================================================================================================================================================================
''  Purpose:  To Insert/Update the Contacts for the Reporting Locations, Plans
''
''  Parameters:1. hfGrpCustServID        - "GRP_ID" 
''===============================================================================================================================================================================
'' Modification History:
'' 
''
''  Who             When            What
'' --------         ---------       ------------------------------------------
''
'' Sethupathi A     16-Mar-2015     User Control for Displaying Customer Service Based on Groups
'' Anandhi          01-Oct-2015     Model Name = SetGroupsModel
'' Shahithya        02-Nov-2015     Filter MixedCase Changes
''=============================================================================================================================================================================
Imports Telerik.Web.UI
Partial Class Tools_ucCustomerService
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsCustomerService.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "SetGroupsModel")
    End Sub

    Protected Sub edsCustomerService_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCustomerService.Selecting
        If hfGrpCustServID.Value <> "" Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "

            End If
            e.DataSource.Where += "it.GRP_ID=" + hfGrpCustServID.Value
            If rgCustomerService.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgCustomerService, e.DataSource.Where).ToUpper
            End If
        Else
            e.DataSource.Where += "it.GRP_ID=0"
        End If
    End Sub

    Protected Sub rgCustomerService_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCustomerService.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgCustomerService.AllowFilteringByColumn = True
            TryCast(rgCustomerService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpCustmFilt"), LinkButton).Text = "Hide Filter"
            TryCast(rgCustomerService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpCustmFilt"), LinkButton).CommandName = "RemoveFilter"
            rgCustomerService.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCustomerService.AllowFilteringByColumn = False
            GrpCustClearFilter(rgCustomerService)
            TryCast(rgCustomerService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpCustmFilt"), LinkButton).Text = "Show Filter"
            TryCast(rgCustomerService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpCustmFilt"), LinkButton).CommandName = "ShowFilter"
            rgCustomerService.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            GrpCustClearFilter(rgCustomerService)
            rgCustomerService.Rebind()
            rgCustomerService.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgCustomerService.Rebind()
        End If
    End Sub

    Protected Sub rgCustomerService_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgCustomerService.ItemDataBound
        'To select first record
        If rgCustomerService.MasterTableView.Items.Count <> 0 Then
            If rgCustomerService.SelectedIndexes.Count = 0 Then
                rgCustomerService.SelectedIndexes.Add(0)
                rgCustomerService.MasterTableView.Items(0).Selected = True
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCustomerService.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgCustomerService.Columns(0).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgCustomerService.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgCustomerService.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgCustomerService.Columns(3).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgCustomerService.Columns(4).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgCustomerService.Columns(5).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgCustomerService.Columns(6).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgCustomerService.Columns(7).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgCustomerService.Columns(8).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgCustomerService.Columns(9).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgCustomerService.Columns(10).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub GrpCustClearFilter(filtergrid As RadGrid)
        For Each GrpCustCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf GrpCustCol Is GridBoundColumn Then
                Dim GrpCustClumn As GridBoundColumn = TryCast(GrpCustCol, GridBoundColumn)
                GrpCustClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgCustomerService_PreRender(sender As Object, e As System.EventArgs) Handles rgCustomerService.PreRender
        If rgCustomerService.AllowFilteringByColumn Then
            TryCast(rgCustomerService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpCustmFilt"), LinkButton).Text = "Hide Filter"
            TryCast(rgCustomerService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpCustmFilt"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCustomerService.AllowFilteringByColumn Then
            TryCast(rgCustomerService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpCustmFilt"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCustomerService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpCustmFilt"), LinkButton).Text = "Show Filter"
            TryCast(rgCustomerService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGrpCustmClearFilter"), LinkButton).Visible = False
        End If
    End Sub
End Class
