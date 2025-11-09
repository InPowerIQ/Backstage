'' ============================================================================================
''
'' Purpose : To View API and Controller Usages Configuration.
''
'' Who                  When                 What
'' --------             ---------            ---------------------------------------------------
'' Nandini R,           18-Oct-2023          Initial
'' Uma Maheswari K
'' ==============================================================================================
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Partial Class Admin_QueryAPIAndControllerUsages
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection(ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString)
    Dim l_connString As New ConnString
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        If Not Page.IsPostBack Then
            RebindAPIUsages()
            RebindControllerUsages()
        End If
    End Sub
    Protected Sub rgQueryApi_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgQueryApi.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgQueryApi.AllowFilteringByColumn Then
                TryCast(rgQueryApi.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgQueryApi.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgQueryApi.AllowFilteringByColumn Then
                TryCast(rgQueryApi.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgQueryApi.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgQueryApi.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
        If rgQueryApi.MasterTableView.GetColumn("mvc_app_name").CurrentFilterValue = "" Then
            rgQueryApi.MasterTableView.GetColumn("mvc_app_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgQueryApi.MasterTableView.GetColumn("mvc_cont_name").CurrentFilterValue = "" Then
            rgQueryApi.MasterTableView.GetColumn("mvc_cont_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgQueryApi.MasterTableView.GetColumn("mvc_act_name").CurrentFilterValue = "" Then
            rgQueryApi.MasterTableView.GetColumn("mvc_act_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgQueryApi.MasterTableView.GetColumn("action_comments").CurrentFilterValue = "" Then
            rgQueryApi.MasterTableView.GetColumn("action_comments").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgQueryApi.MasterTableView.GetColumn("api_app_name").CurrentFilterValue = "" Then
            rgQueryApi.MasterTableView.GetColumn("api_app_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgQueryApi.MasterTableView.GetColumn("api_cont_name").CurrentFilterValue = "" Then
            rgQueryApi.MasterTableView.GetColumn("api_cont_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgQueryApi.MasterTableView.GetColumn("api_act_name").CurrentFilterValue = "" Then
            rgQueryApi.MasterTableView.GetColumn("api_act_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgQueryApi.MasterTableView.GetColumn("pkg_name").CurrentFilterValue = "" Then
            rgQueryApi.MasterTableView.GetColumn("pkg_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgQueryApi.MasterTableView.GetColumn("prc_name").CurrentFilterValue = "" Then
            rgQueryApi.MasterTableView.GetColumn("prc_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgQueryApi.MasterTableView.GetColumn("api_comments").CurrentFilterValue = "" Then
            rgQueryApi.MasterTableView.GetColumn("api_comments").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub
    Protected Sub RebindAPIUsages()
        Try
            Dim query As String = " WITH mvc_rec AS (                                                           " &
                                  " SELECT                                                                      " &
                                  "     an.application_name				application_name                        " &
                                  "     , cn.controller_name			controller_name                         " &
                                  "     , acn.action_name				action_name                             " &
                                  "     , au_mvc.mvc_act_id				mvc_act_id                              " &
                                  "     , acn.comments                  comments                                " &
                                  " FROM                                                                        " &
                                  "     application_names		an                                              " &
                                  "     JOIN controller_names	cn		ON ( an.app_id = cn.app_id )            " &
                                  "     JOIN action_names		acn 	ON ( cn.cont_id = acn.cont_id )         " &
                                  "     JOIN api_usages			au_mvc	ON ( acn.act_id = au_mvc.mvc_act_id )   " &
                                  "     )                                                                       " &
                                  "         SELECT                                                              " &
                                  "             mvc_rec.application_name        mvc_app_name                    " &
                                  "             , mvc_rec.controller_name       mvc_cont_name                   " &
                                  "             , mvc_rec.action_name           mvc_act_name                    " &
                                  "             , mvc_rec.comments              action_comments                 " &
                                  "             , an.application_name           api_app_name                    " &
                                  "             , cn.controller_name            api_cont_name                   " &
                                  "             , acn.action_name               api_act_name                    " &
                                  "             , acn.pkg_name			        pkg_name                        " &
                                  "             , acn.procedure_name		    prc_name                        " &
                                  "             , acn.comments                  api_comments                    " &
                                  "         FROM                                                                " &
                                  "             application_names	    an                                      " &
                                  "             JOIN controller_names	cn	        ON ( an.app_id = cn.app_id )                " &
                                  "             JOIN action_names	    acn         ON ( cn.cont_id = acn.cont_id )             " &
                                  "             JOIN api_usages		    au	        ON ( acn.act_id = au.api_act_id )           " &
                                  "	            JOIN mvc_rec            mvc_rec     ON ( au.mvc_act_id = mvc_rec.mvc_act_id )   " &
                                  "         ORDER BY                                                            " &
                                  "             mvc_rec.application_name                                        " &
                                  "             , mvc_rec.controller_name                                       "
            sdsQueryApi.ConnectionString = l_connString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            sdsQueryApi.SelectCommand = query
            rgQueryApi.Rebind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub
    Protected Sub rgQueryApi_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgQueryApi.ItemCommand
        If e.CommandName = "Sort" Or e.CommandName = "Page" Or e.CommandName = "ChangePageSize" Or e.CommandName = "RebindGrid" Or e.CommandName = "Filter" Then
            RebindAPIUsages()

        ElseIf e.CommandName = "ShowFilter" Then
            rgQueryApi.AllowFilteringByColumn = True
            ClearFilterExpression(rgQueryApi)
            RebindAPIUsages()
            TryCast(rgQueryApi.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgQueryApi.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgQueryApi.AllowFilteringByColumn = False
            RebindAPIUsages()
            TryCast(rgQueryApi.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgQueryApi.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgQueryApi)
            RebindAPIUsages()
        End If
    End Sub
    Protected Sub rgControllerUsages_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgControllerUsages.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgControllerUsages.AllowFilteringByColumn Then
                TryCast(rgControllerUsages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterContUsages"), LinkButton).Text = "Hide Filter"
                TryCast(rgControllerUsages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterContUsages"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgControllerUsages.AllowFilteringByColumn Then
                TryCast(rgControllerUsages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterContUsages"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgControllerUsages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterContUsages"), LinkButton).Text = "Show Filter"
                TryCast(rgControllerUsages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilterContUsages"), LinkButton).Visible = False
            End If
        End If
        If rgControllerUsages.MasterTableView.GetColumn("application_name").CurrentFilterValue = "" Then
            rgControllerUsages.MasterTableView.GetColumn("application_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgControllerUsages.MasterTableView.GetColumn("calling_controller_name").CurrentFilterValue = "" Then
            rgControllerUsages.MasterTableView.GetColumn("calling_controller_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgControllerUsages.MasterTableView.GetColumn("called_controller_name").CurrentFilterValue = "" Then
            rgControllerUsages.MasterTableView.GetColumn("called_controller_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub
    Protected Sub RebindControllerUsages()
        Try
            Dim query As String = " WITH calling_cont AS (                                                  " &
                                  "	SELECT                                                                  " &
                                  " 	cu.calling_cont_id                                                  " &
                                  " 	, cn.controller_name		calling_controller_name                 " &
                                  "  	, cu.called_cont_id                                                 " &
                                  "     , an.application_name                                               " &
                                  " FROM                                                                    " &
                                  "     application_names       an                                          " &
                                  " 	JOIN controller_names	cn  ON ( an.app_id = cn.app_id )            " &
                                  "	    JOIN controller_usages	cu	ON ( cn.cont_id = cu.calling_cont_id )  " &
                                  " )                                                                       " &
                                  " SELECT                                                                  " &
                                  "	    cc.calling_controller_name                                          " &
                                  "	    , cn.controller_name		called_controller_name                  " &
                                  "     , cc.application_name                                               " &
                                  " FROM                                                                    " &
                                  "	    calling_cont 		    cc                                          " &
                                  "	    JOIN controller_names	cn	ON ( cc.called_cont_id = cn.cont_id )   " &
                                  " ORDER BY                                                                " &
                                  "     cc.application_name                                                 " &
                                  "     , cc.calling_controller_name                                        " &
                                  "     , called_controller_name                                            "
            sdsControllerUsages.ConnectionString = l_connString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            sdsControllerUsages.SelectCommand = query
            rgControllerUsages.Rebind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub
    Protected Sub rgControllerUsages_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgControllerUsages.ItemCommand
        If e.CommandName = "Sort" Or e.CommandName = "Page" Or e.CommandName = "ChangePageSize" Or e.CommandName = "RebindGrid" Or e.CommandName = "Filter" Then
            RebindControllerUsages()

        ElseIf e.CommandName = "ShowFilter" Then
            rgControllerUsages.AllowFilteringByColumn = True
            ClearFilterExpression(rgControllerUsages)
            RebindControllerUsages()
            TryCast(rgControllerUsages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterContUsages"), LinkButton).Text = "Hide Filter"
            TryCast(rgControllerUsages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterContUsages"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgControllerUsages.AllowFilteringByColumn = False
            RebindControllerUsages()
            TryCast(rgControllerUsages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterContUsages"), LinkButton).Text = "Show Filter"
            TryCast(rgControllerUsages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterContUsages"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgControllerUsages)
            RebindControllerUsages()
        End If
    End Sub
    Protected Sub rtsQueryAPIContUsages_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsQueryAPIContUsages.TabClick
        If rtsQueryAPIContUsages.SelectedTab.Value = "QueryAPIUsages" Then
            RebindAPIUsages()
        ElseIf rtsQueryAPIContUsages.SelectedTab.Value = "ControllerUsages" Then
            RebindControllerUsages()
        End If
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each RoutingCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf RoutingCol Is GridTemplateColumn Then
                Dim RoutingTemp As GridTemplateColumn = TryCast(RoutingCol, GridTemplateColumn)
                RoutingTemp.CurrentFilterValue = String.Empty
            End If
            If TypeOf RoutingCol Is GridBoundColumn Then
                Dim RoutingTemp As GridBoundColumn = TryCast(RoutingCol, GridBoundColumn)
                RoutingTemp.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
