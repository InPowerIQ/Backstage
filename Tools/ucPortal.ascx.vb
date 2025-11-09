''================================================================================================================================
' Purpose : UcPortal

'   Who             When           What
'' --------        -------        -------
''Siddharth       19-Nov-14      Intial
''Siddharth       02-Nov-14      Implement the show filter, hide filter option.
''================================================================================================================================
' Grid used
' 1. rgportal - EntityDataSource - edsPortal

''================================================================================================================================
Imports Telerik.Web.UI

Partial Class Tools_ucPortal
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsPortal.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "CustServiceModel")
        If Request("Context") = "View" Then
            rgportal.MasterTableView.Columns.FindByUniqueName("PortalEditColumn").Visible = False
        End If
    End Sub

    Protected Sub rgportal_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgportal.ItemCommand
        Dim cbComplete As CheckBox = DirectCast(e.Item.FindControl("cbComplete"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsPortal.InsertParameters("COMPLETE_FLAG").DefaultValue = IIf(cbComplete.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsPortal.UpdateParameters("COMPLETE_FLAG").DefaultValue = IIf(cbComplete.Checked = True, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgportal.AllowFilteringByColumn = True
            TryCast(rgportal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgportal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalLnkFilter"), LinkButton).CommandName = "RemoveFilter"
            rgportal.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgportal.AllowFilteringByColumn = False
            PortalClearFilter(rgportal)
            TryCast(rgportal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgportal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalLnkFilter"), LinkButton).CommandName = "ShowFilter"
            rgportal.Rebind()
        ElseIf e.CommandName = "ClearFilter" Or e.CommandName = "Filter" Then
            rgportal.MasterTableView.FilterExpression = ""
            PortalClearFilter(rgportal)
            rgportal.Rebind()
            rgportal.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgportal_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgportal.ItemUpdated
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

    Protected Sub edsPortal_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPortal.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += "AND "
            If rgportal.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgportal, e.DataSource.Where).ToUpper
            End If
        End If

        If hfPortGrpInsID.Value <> "" Then
            e.DataSource.Where = "it.GRP_INS_ID=" & hfPortGrpInsID.Value & "AND EXISTS (SELECT 1 FROM PORTAL_TXN_TYPES AS ptt WHERE ptt.port_txn_type_id = it.port_txn_type_id AND (ptt.port_txn_type_code = 'ENROLL' OR ptt.port_txn_type_code = 'RENEW'))"

        Else
            e.DataSource.Where = "it.GRP_INS_ID=0"
        End If
    End Sub

    Protected Sub rgportal_PreRender(sender As Object, e As System.EventArgs) Handles rgportal.PreRender

        If rgportal.AllowFilteringByColumn Then
            TryCast(rgportal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgportal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalLnkFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgportal.AllowFilteringByColumn Then
            TryCast(rgportal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalLnkFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgportal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgportal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub PortalClearFilter(filtergrid As RadGrid)
        For Each PortCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf PortCol Is GridTemplateColumn Then
                Dim PortClumn As GridTemplateColumn = TryCast(PortCol, GridTemplateColumn)
                PortClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgportal.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgportal.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgportal.Columns(3).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgportal.Columns(4).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgportal.Columns(5).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgportal.Columns(6).CurrentFilterFunction = GridKnownFunction.EqualTo
    End Sub
End Class
