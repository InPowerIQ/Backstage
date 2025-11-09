'================================================================================================================================
' Purpose : To Setup Plan Card Details.

' Who             When           What
''--------        -------        -------
''Ramsekar        09-Oct-15      Intial
''Ramsekar        05-Jan-16      Implemented Sorting and increase Grid width.
''Ramsekar        27-Apr-16      Revisit Page. Remove unwanted codes.
''Vignesh         12-Sep-16      Add Stylesheet link.
''
''Priyanka A      07-oct-2020    Added a new column Card Template in rgPlans

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Cards_SetupPlanCardDetails
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        edsPlanCardInfo.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "CardsModel")
        sdsPlans.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        Dim rcbGrp As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGrp.OnClientSelectedIndexChanged = "rcbGrp_OnClientSelectedIndexChanged"
        rcbGrp.OnClientTextChange = "rcbGrp_OnClientTextChange"

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

    End Sub

    Protected Sub btnGrpSelect_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnGrpSelect.Click
        rgPlans.Rebind()
        rdfPlanCardInfo.Rebind()
        rdfPlanCardInfo.IsItemInserted = False
    End Sub

    Protected Sub rgPlans_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlans.ItemCommand
        If e.CommandName = "RowClick" Then
            rdfPlanCardInfo.IsItemInserted = False
            rdfPlanCardInfo.Rebind()
        End If

        'To hide & show Filter
        If e.CommandName = "ShowFilter" Then
            rgPlans.AllowFilteringByColumn = True
            ClearFilterExpression(rgPlans)
            rgPlans.Rebind()
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPlans.AllowFilteringByColumn = False
            ClearFilterExpression(rgPlans)
            rgPlans.Rebind()
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPlans)
            rgPlans.Rebind()
            rgPlans.AllowFilteringByColumn = True
        ElseIf e.CommandName = "Filter" Then
            rgPlans.Rebind()
        End If
    End Sub

    Protected Sub rgPlans_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlans.PreRender
        If rgPlans.MasterTableView.Items.Count <> 0 And rgPlans.SelectedItems.Count = 0 And Not rgPlans.MasterTableView.IsItemInserted Then
            rgPlans.SelectedIndexes.Add(0)
            rgPlans.Items(0).Selected = True
            rgPlans.Items(0).FireCommandEvent("RowClick", "")
            rdfPlanCardInfo.Rebind()
        End If

        If rgPlans.Items.Count = 0 Then
            If Page.IsPostBack = True Then
                rdfPlanCardInfo.Rebind()
            End If
        End If

        If rgPlans.AllowFilteringByColumn Then
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPlans.AllowFilteringByColumn Then
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each CardDetailCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf CardDetailCol Is GridBoundColumn Then
                Dim CardDetailClmn As GridBoundColumn = TryCast(CardDetailCol, GridBoundColumn)
                CardDetailClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rdfPlanCardInfo_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfPlanCardInfo.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rdfPlanCardInfo_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfPlanCardInfo.ItemInserted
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

    Protected Sub rdfPlanCardInfo_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfPlanCardInfo.ItemUpdated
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

    Protected Sub rdfPlanCardInfo_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfPlanCardInfo.PreRender
        If rgPlans.SelectedValue IsNot Nothing Then
            If rdfPlanCardInfo.Items.Count > 0 Then
                rdfPlanCardInfo.Items(0).Edit = True
                rdfPlanCardInfo.Rebind()
            Else
                rdfPlanCardInfo.IsItemInserted = True
                rdfPlanCardInfo.Rebind()
            End If
        Else
            rdfPlanCardInfo.IsItemInserted = False
            rdfPlanCardInfo.Rebind()
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgPlans.MasterTableView.GetColumn("pln_typ_code").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("pln_typ_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPlans.MasterTableView.GetColumn("pln_num").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("pln_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPlans.MasterTableView.GetColumn("pln_fnd_typ_code").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("pln_fnd_typ_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPlans.MasterTableView.GetColumn("description").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("description").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPlans.MasterTableView.GetColumn("effective_date").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("effective_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPlans.MasterTableView.GetColumn("termination_date").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("termination_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
