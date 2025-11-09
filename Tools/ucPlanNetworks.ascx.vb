'' ===============================================================================================================================================================================
'' ===============================================================================================================================================================================
''  Purpose:  To Insert the Networks for the Plans
''
''  Parameters:1. hfNetworkplanID        - "PLN_ID" 
''===============================================================================================================================================================================
'' Modification History:
'' 
''
''  Who             When            What
'' --------         ---------       ------------------------------------------
''
'' Sethupathi        16-Mar-2015     User Control for Displaying Networks Based on Plans
'' Anandhi           02-Oct-2015     Model Name = SetupPlanDetailsModel
'' KaviKumar        30-Oct-2015     Chaged CommanItemTemplate For Filtering
''=============================================================================================================================================================================
Imports Telerik.Web.UI

Partial Class Tools_ucPlanNetworks
    Inherits System.Web.UI.UserControl
    Dim l_Network As String = ""
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        lblPlnNwkErrMsg.Text = ""
        edsNetworks.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "SetupPlanDetailsModel")
        edsPlanProviderNetworks.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "SetupPlanDetailsModel")
        If Request("Context") = "View" Then
            rgPlanNetworks.MasterTableView.Columns.FindByUniqueName("PlanNetDelete").Visible = False
            rgPlanNetworks.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        End If
    End Sub

    Protected Sub rgPlanNetworks_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlanNetworks.ItemCommand
        If e.CommandName = "InitInsert" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            If Not argument.NewValues Is Nothing Then
                l_Network = argument.NewValues("PARTIES.PTY_NUM")
                Dim oldValues As Hashtable = argument.OldValues
                Dim newValues As Hashtable = argument.NewValues
                newValues.Remove("PARTIES.PTY_NUM")
                newValues.Add("PTY_ID", l_Network)
            End If
        End If
        If e.CommandName = "RebindGrid" Then


        End If

        If e.CommandName = "ShowFilter" Then
            rgPlanNetworks.AllowFilteringByColumn = True
            TryCast(rgPlanNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnNetFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlanNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnNetFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPlanNetworks.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPlanNetworks.AllowFilteringByColumn = False
            PlnNetClearFilter(rgPlanNetworks)
            TryCast(rgPlanNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnNetFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlanNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnNetFilter"), LinkButton).CommandName = "ShowFilter"
            rgPlanNetworks.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            PlnNetClearFilter(rgPlanNetworks)
            rgPlanNetworks.Rebind()
            rgPlanNetworks.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgPlanNetworks_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPlanNetworks.ItemDataBound
        'To select first record
        If rgPlanNetworks.MasterTableView.Items.Count <> 0 And rgPlanNetworks.MasterTableView.IsItemInserted <> True Then
            If rgPlanNetworks.SelectedIndexes.Count = 0 And rgPlanNetworks.EditIndexes.Count = 0 Then
                rgPlanNetworks.SelectedIndexes.Add(0)
                rgPlanNetworks.MasterTableView.Items(0).Selected = True

            End If
        End If


        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataitem("PlanNetDelete").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Network - {0}?');", TryCast(dataitem.FindControl("lblPtyNetworks"), Label).Text)
            End If

        End If


        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgPlanNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("AddNewRecordButton"), LinkButton)
                lnkinsBtn.Text = "Add Network"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridCommandItem Then
            Dim cmdItem As GridCommandItem = TryCast(e.Item, GridCommandItem)
            Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
            If Request("Context") = "View" Then
                DirectCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Visible = False
                lnkinsBtn.Text = "Networks"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

    End Sub

    Protected Sub rgPlanNetworks_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPlanNetworks.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlanNetworks_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPlanNetworks.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                e.KeepInInsertMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsPlanProviderNetworks_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPlanProviderNetworks.Selecting
        If hfNetworkplanID.Value <> "" Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += " it.PLN_ID = " + hfNetworkplanID.Value
        Else
            e.DataSource.Where = " it.PLN_ID =0 "
        End If

        If rgPlanNetworks.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgPlanNetworks, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgPlanNetworks.Columns(0).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgPlanNetworks_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPlanNetworks.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                e.KeepInEditMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub PlnNetClearFilter(filtergrid As RadGrid)
        For Each PlnNetcol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf PlnNetcol Is GridTemplateColumn Then
                Dim NetClumn As GridTemplateColumn = TryCast(PlnNetcol, GridTemplateColumn)
                NetClumn.CurrentFilterValue = String.Empty
            End If
        Next

    End Sub
    Protected Sub rgPlanNetworks_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlanNetworks.PreRender
        If rgPlanNetworks.AllowFilteringByColumn Then
            TryCast(rgPlanNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnNetFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlanNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnNetFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPlanNetworks.AllowFilteringByColumn Then
            TryCast(rgPlanNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnNetFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPlanNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnNetFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlanNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnNetClearFilter"), LinkButton).Visible = False
        End If
    End Sub

End Class

