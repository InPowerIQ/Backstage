'================================================================================================================================================
' Purpose : To show contact information for internal users
''
'    Who                          When                      Purpose
''  --------                    ----------                  ------------
''  Sarulatha T S               26-Sep-2019                 Initial    

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Support_InternalUserContactInfo
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsInternalUserContactInfo.ConnectionString = l_ConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        If cbIncludeAll.Checked = True Then
                sdsInternalUserContactInfo.SelectParameters.Add("P_INCLUDE_ALL_FLAG", "Y")
            Else
                sdsInternalUserContactInfo.SelectParameters.Add("P_INCLUDE_ALL_FLAG", "N")
            End If
        rgInternalUserContactInfo.DataSourceID = sdsInternalUserContactInfo.ID

    End Sub

    Protected Sub rgInternalUserContactInfo_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInternalUserContactInfo.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgInternalUserContactInfo.AllowFilteringByColumn = True
            InternalUserContactInfoClearFilter(rgInternalUserContactInfo)
            rgInternalUserContactInfo.Rebind()
            TryCast(rgInternalUserContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInternalUserContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgInternalUserContactInfo.AllowFilteringByColumn = False
            rgInternalUserContactInfo.Rebind()
            TryCast(rgInternalUserContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInternalUserContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            InternalUserContactInfoClearFilter(rgInternalUserContactInfo)
        End If

        If e.CommandName = "RebindGrid" Then
            rgInternalUserContactInfo.Rebind()
        End If

        If e.CommandName = "ExportToExcelCommandName" Then
            rgInternalUserContactInfo.MasterTableView.ExportToExcel()
        End If
    End Sub

    Protected Sub InternalUserContactInfoClearFilter(ByVal filtergrid As RadGrid)
        For Each Username As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Username Is GridBoundColumn Then
                Dim UsernameClmn As GridBoundColumn = TryCast(Username, GridBoundColumn)
                UsernameClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgInternalUserContactInfo.MasterTableView.GetColumn("username").CurrentFilterValue = "" Then
            rgInternalUserContactInfo.MasterTableView.GetColumn("username").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgInternalUserContactInfo.MasterTableView.GetColumn("email").CurrentFilterValue = "" Then
            rgInternalUserContactInfo.MasterTableView.GetColumn("email").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgInternalUserContactInfo_PreRender(sender As Object, e As System.EventArgs) Handles rgInternalUserContactInfo.PreRender
        If rgInternalUserContactInfo.MasterTableView.Items.Count <> 0 And rgInternalUserContactInfo.SelectedIndexes.Count = 0 Then
            rgInternalUserContactInfo.SelectedIndexes.Add(0)
            rgInternalUserContactInfo.MasterTableView.Items(0).Selected = True
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgInternalUserContactInfo.AllowFilteringByColumn Then
                TryCast(rgInternalUserContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgInternalUserContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgInternalUserContactInfo.AllowFilteringByColumn Then
                TryCast(rgInternalUserContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgInternalUserContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgInternalUserContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class