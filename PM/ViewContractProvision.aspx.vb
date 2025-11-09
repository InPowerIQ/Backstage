'========================================================================
' Purpose : To PM  View Contract Provicsion
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar        03-Jun-2016    Initial 
'' Vijaya Vaishnavi.J.M  13-Sep-2016    Add StyleSheet
'' Nandhinidevi          26-Dec-2016    Added F8 option
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class PM_ViewContractProvision
    Inherits System.Web.UI.Page
    Dim l_Connstr As New ConnString
    Dim PmKey As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        sdsViewContract.ConnectionString = l_Connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

    End Sub

    Protected Sub rgViewContract_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgViewContract.ItemCommand

        'To hide & show Filter
        If e.CommandName = "ShowFilter" Then
            rgViewContract.AllowFilteringByColumn = True
            ClearFilterExpression(rgViewContract)
            rgViewContract.Rebind()
            TryCast(rgViewContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgViewContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgViewContract.AllowFilteringByColumn = False
            rgViewContract.Rebind()
            TryCast(rgViewContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgViewContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgViewContract)
        End If
    End Sub

    Protected Sub rgViewContract_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgViewContract.ItemInserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgViewContract_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgViewContract.ItemUpdated
        If e.Exception IsNot Nothing Then

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInEditMode = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgViewContract_PreRender(sender As Object, e As System.EventArgs) Handles rgViewContract.PreRender
        If PmKey = "" Then
            If rgViewContract.Items.Count > 0 And rgViewContract.EditIndexes.Count = 0 And Not rgViewContract.MasterTableView.IsItemInserted And rgViewContract.SelectedIndexes.Count = 0 Then
                rgViewContract.Items(0).Selected = True
                rgViewContract.SelectedIndexes.Add(0)
                rgViewContract.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgViewContract.MasterTableView.FindItemByKeyValue("", Convert.ToInt32(PmKey)) IsNot Nothing Then
                rgViewContract.MasterTableView.FindItemByKeyValue("", Convert.ToInt32(PmKey)).Selected = True
            End If
        End If
        If rgViewContract.AllowFilteringByColumn Then
            TryCast(rgViewContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgViewContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgViewContract.AllowFilteringByColumn Then
            TryCast(rgViewContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgViewContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgViewContract.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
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

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgViewContract.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgViewContract.MasterTableView.GetColumn("grp_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgViewContract.MasterTableView.GetColumn("Contract_Termination_date").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgViewContract.MasterTableView.GetColumn("Contract_Effective_Date").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgViewContract.MasterTableView.GetColumn("Health_Center_Name").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgViewContract.MasterTableView.GetColumn("Contract_Tier_Type").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgViewContract.MasterTableView.GetColumn("Contract_Invoicing_Type").CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub rbContProvision_Click(sender As Object, e As System.EventArgs) Handles rbContProvision.Click
        If rgViewContract.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each item As GridFilteringItem In rgViewContract.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
