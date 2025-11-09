'' Purpose : To add Admin/ViewACHSetup

''      Who                 When           What  
''   ----------          -----------      -------
''  Umamaheshwari         23-05-2015      Initial
''---------------------------------------------------


Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_ViewACHSetup
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsACHEntities.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminModel")
    End Sub
    Protected Sub rgAchEntities_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAchEntities.ItemCommand
        If e.CommandName = "RowClick" Then
            rgOriginInfo.Rebind()
        End If

        Dim cmdItem As GridCommandItem = DirectCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgAchEntities.AllowFilteringByColumn = True
            ClearFilterExpression(rgAchEntities)
            rgAchEntities.Rebind()
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAchEntities.AllowFilteringByColumn = False
            rgAchEntities.Rebind()
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAchEntities)
        End If

    End Sub
    Protected Sub rgAchEntities_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAchEntities.PreRender
        If rgAchEntities.MasterTableView.Items.Count <> 0 And rgAchEntities.SelectedItems.Count = 0 And Not rgAchEntities.MasterTableView.IsItemInserted Then
            rgAchEntities.SelectedIndexes.Add(0)
            rgAchEntities.Items(0).Selected = True
            rgAchEntities.Items(0).FireCommandEvent("RowClick", "")
            rgOriginInfo.Rebind()
        End If

        If rgAchEntities.EditItems.Count <> 0 Then
            rgAchEntities.SelectedIndexes.Add(rgAchEntities.EditItems.Item(0).ItemIndex)
            rgAchEntities.MasterTableView.Items(rgAchEntities.EditItems.Item(0).ItemIndex).Selected = True
            rgAchEntities.EditItems.Item(0).FireCommandEvent("RowClick", "")
            rgOriginInfo.Rebind()
        End If

        If rgAchEntities.EditIndexes.Count = 1 Then
            rgAchEntities.ClientSettings.Selecting.AllowRowSelect = False
            rgAchEntities.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If rgAchEntities.AllowFilteringByColumn Then
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAchEntities.AllowFilteringByColumn Then
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    Protected Sub edsOriginInfo_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsOriginInfo.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgOriginInfo.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgOriginInfo, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.ACH_ENTITY_ID=" & If(rgAchEntities.SelectedValue Is Nothing, "0", rgAchEntities.SelectedValue)
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgOriginInfo_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgOriginInfo.ItemCommand
        Dim cmdItem As GridCommandItem = DirectCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgOriginInfo.AllowFilteringByColumn = True
            ClearFilterExpression(rgOriginInfo)
            rgOriginInfo.Rebind()
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgOriginInfo.AllowFilteringByColumn = False
            rgOriginInfo.Rebind()
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgOriginInfo)
        End If
    End Sub
    Protected Sub rgOriginInfo_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgOriginInfo.PreRender
        If rgOriginInfo.AllowFilteringByColumn Then
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgOriginInfo.AllowFilteringByColumn Then
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgAchEntities.MasterTableView.GetColumn("ACH_ENTITY_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAchEntities.MasterTableView.GetColumn("DESTINATION_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAchEntities.MasterTableView.GetColumn("DESTINATION_ROUTING_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAchEntities.MasterTableView.GetColumn("ACH_ORIGIN_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAchEntities.MasterTableView.GetColumn("ACH_ORIGIN_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgOriginInfo.MasterTableView.GetColumn("ACH_ORIGIN_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOriginInfo.MasterTableView.GetColumn("ACH_ORIGIN_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOriginInfo.MasterTableView.GetColumn("BANK_ACCOUNTS.BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOriginInfo.MasterTableView.GetColumn("BANK_ACCOUNTS.BNK_ACC_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOriginInfo.MasterTableView.GetColumn("BANK_ACCOUNTS.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgAchBanks.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAchBanks.MasterTableView.GetColumn("ACH_ENTITIES1.ACH_ENTITY_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAchBanks.MasterTableView.GetColumn("BANK_ACCOUNTS1.BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAchBanks.MasterTableView.GetColumn("ACH_ENTITIES.ACH_ENTITY_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAchBanks.MasterTableView.GetColumn("BANK_ACCOUNTS.BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAchBanks.MasterTableView.GetColumn("ACH_ENTITIES2.ACH_ENTITY_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAchBanks.MasterTableView.GetColumn("BANK_ACCOUNTS2.BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAchBanks.MasterTableView.GetColumn("ACH_ENTITIES3.ACH_ENTITY_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAchBanks.MasterTableView.GetColumn("BANK_ACCOUNTS3.BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAchBanks.MasterTableView.GetColumn("ACH_ENTITIES4.ACH_ENTITY_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAchBanks.MasterTableView.GetColumn("BANK_ACCOUNTS4.BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

    End Sub

    Protected Sub rtsViewACHSetup_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs)
        If rtsViewACHSetup.SelectedTab.Text = "ACH Entities" Then
            TryCast(FindControl("rgAchEntities"), RadGrid).Rebind()
        ElseIf rtsViewACHSetup.SelectedTab.Text = "GL" Then
            TryCast(FindControl("rgAchBanks"), RadGrid).Rebind()
        End If
    End Sub

    Protected Sub edsACHEntities_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsACHEntities.Selecting
        If rgAchEntities.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgAchEntities, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsAchBanks_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAchBanks.Selecting
        If rgAchBanks.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgAchBanks, e.DataSource.Where).ToUpper
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
