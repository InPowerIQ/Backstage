'=====================================================================================
'' Purpose : To View Fund Allocation Transactions.
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Karthik              19-Oct-2015          Initial
'' 
''  Karthik              04-Nov-2015          Removed case-sensitivity in grid filter.
''
''  Karthik              01-Jul-2016          Revisit.
'=====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Account_ViewFundAllocationTrns
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        sdsBillDetails.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsFndAllocTrns.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        TryCast(ucBillHdrsView.FindControl("lblQryBills"), Label).Text = "Bills"
        TryCast(ucBillHdrsView.FindControl("rbReport"), RadButton).OnClientClicking = "rbReport_OnClientClicking"
        TryCast(ucBillHdrsView.FindControl("rbReport"), RadButton).AutoPostBack = False
        AddHandler TryCast(ucBillHdrsView.FindControl("rgQryBills"), RadGrid).DataBound, AddressOf rgQryBills_DataBound
    End Sub

    Protected Sub rgQryBills_DataBound(ByVal sender As Object, ByVal e As System.EventArgs)
        rgBillDetails.Rebind()
    End Sub

    Protected Sub rgBillDetails_DataBound(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBillDetails.DataBound
        If rgBillDetails.MasterTableView.GetSelectedItems.Length = 0 And rgBillDetails.Items.Count > 0 Then
            rgBillDetails.MasterTableView.Items(0).Selected = True
        End If
        rgFndAllocTrns.Rebind()
    End Sub

    Protected Sub rgBillDetails_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBillDetails.ItemCommand
        If e.CommandName = "ClearFilter" Then
            rgClearFilter(rgBillDetails)
        ElseIf e.CommandName = "ShowFilter" Then
            rgBillDetails.AllowFilteringByColumn = True
            rgBillDetails.Rebind()

        ElseIf e.CommandName = "RemoveFilter" Then
            rgBillDetails.AllowFilteringByColumn = False
            rgClearFilter(rgBillDetails)
            rgBillDetails.Rebind()
        End If
        rgFndAllocTrns.Rebind()
    End Sub

    Protected Sub rgClearFilter(ByVal filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridBoundColumn Then
                Dim Clumn As GridBoundColumn = TryCast(Col, GridBoundColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgBillDetails_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBillDetails.PreRender
        If rgBillDetails.AllowFilteringByColumn Then
            TryCast(rgBillDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbBilDetFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBillDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbBilDetFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgBillDetails.AllowFilteringByColumn Then
            TryCast(rgBillDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbBilDetFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgBillDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbBilDetFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBillDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbClearFilterBilDet"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        '' For rgBillDetails
        If rgBillDetails.MasterTableView.GetColumn("PLN_NUM").CurrentFilterValue = "" Then
            rgBillDetails.MasterTableView.GetColumn("PLN_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgBillDetails.MasterTableView.GetColumn("FEE_CODE").CurrentFilterValue = "" Then
            rgBillDetails.MasterTableView.GetColumn("FEE_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgBillDetails.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgBillDetails.MasterTableView.GetColumn("NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgBillDetails.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterValue = "" Then
            rgBillDetails.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgBillDetails.MasterTableView.GetColumn("BIL_AMT").CurrentFilterValue = "" Then
            rgBillDetails.MasterTableView.GetColumn("BIL_AMT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        '' For rgFndAllocTrns
        If rgFndAllocTrns.MasterTableView.GetColumn("PTY_NUM").CurrentFilterValue = "" Then
            rgFndAllocTrns.MasterTableView.GetColumn("PTY_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgFndAllocTrns.MasterTableView.GetColumn("GL_ACCOUNT").CurrentFilterValue = "" Then
            rgFndAllocTrns.MasterTableView.GetColumn("GL_ACCOUNT").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgFndAllocTrns.MasterTableView.GetColumn("FND_TRN_AMT").CurrentFilterValue = "" Then
            rgFndAllocTrns.MasterTableView.GetColumn("FND_TRN_AMT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgFndAllocTrns.MasterTableView.GetColumn("PERCENTAGE").CurrentFilterValue = "" Then
            rgFndAllocTrns.MasterTableView.GetColumn("PERCENTAGE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub rgFndAllocTrns_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFndAllocTrns.ItemCommand
        If e.CommandName = "ClearFilter" Then
            rgClearFilter(rgFndAllocTrns)
        ElseIf e.CommandName = "ShowFilter" Then
            rgFndAllocTrns.AllowFilteringByColumn = True
            rgFndAllocTrns.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgFndAllocTrns.AllowFilteringByColumn = False
            rgClearFilter(rgFndAllocTrns)
            rgFndAllocTrns.Rebind()
        End If
    End Sub

    Protected Sub rgFndAllocTrns_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFndAllocTrns.PreRender
        If rgFndAllocTrns.AllowFilteringByColumn Then
            TryCast(rgFndAllocTrns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbFundAllocFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFndAllocTrns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbFundAllocFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgFndAllocTrns.AllowFilteringByColumn Then
            TryCast(rgFndAllocTrns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbFundAllocFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgFndAllocTrns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbFundAllocFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFndAllocTrns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbClearFilterFundAlloc"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
