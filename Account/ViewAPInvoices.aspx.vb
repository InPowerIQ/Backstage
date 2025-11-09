'==========================================================================
'' Purpose: To View the AP Invoices
'' Who                             When                         What
'' -----                         ---------                    ----------
'' Santhi                        23-Oct-15                     Initial
''
'' Karthik                       18-Jul-16                     Revisit.
''
'' Nandhinidevi                  06-Jan-17                     To add F8 Option.
''=========================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Account_ViewAPInvoices
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsViewAPINV.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsInvoiceDetails.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub rbDetails_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbDetails.Click
        BindInvoiceDetails()
        rwInvDetails.VisibleOnPageLoad = True
        rwInvDetails.Visible = True
    End Sub

    Public Sub BindInvoiceDetails()
        Try

            sdsInvoiceDetails.SelectCommand = " SELECT " & _
                                                    " ft.fee_code                       FeeCode " & _
                                                    " , apd.amount						      	Amount " & _
                                                    " , p.pty_num							PtyNum " & _
                                                    " , trim(p.name) " & _
                                                    " || DECODE(p.suffix, NULL, NULL, ' ' || trim(p.suffix) )  " & _
                                                    " || decode(p.first_name, null, '', ', ') " & _
                                                    " || trim(p.first_name ) " & _
                                                    " || DECODE(p.middle_initial, NULL, NULL, ' ' || trim(p.middle_initial))      	Name " & _
                                                    " , ia.gl_account							GLAccount " & _
                                                    " , g.grp_num							GrpNum " & _
                                                    " , pln.pln_num							PlnNum " & _
                                                " FROM " & _
                                                    " ap_invoice_details                    apd " & _
                                                    " JOIN fund_allocation_trns             fat    ON (fat.fnd_trn_id = apd.fnd_trn_id) " & _
                                                    " JOIN interface_accounts               ia     ON (ia.int_acc_id = fat.int_acc_id) " & _
                                                    " JOIN bill_details                     bd     ON (bd.bil_dtl_id = fat.bil_dtl_id) " & _
                                                    " JOIN plan_participant_coverages       ppc    ON (ppc.prt_cvg_id = bd.prt_cvg_id) " & _
                                                    " JOIN plan_participants                pp     ON (pp.pln_prt_id = ppc.pln_prt_id) " & _
                                                    " JOIN parties                          p      ON (p.pty_id = pp.pty_id) " & _
                                                    " JOIN plans                            pln    ON (pln.pln_id = pp.pln_id) " & _
                                                    " JOIN groups                           g      ON (g.grp_id = pln.grp_id) " & _
                                                    " JOIN fee_types                        ft     ON (ft.fee_typ_id = bd.fee_typ_id) " & _
                                                " WHERE " & _
                                                    " apd.inv_id = " & hfInvID.Value & _
                                                " ORDER BY " & _
                                                    " p.pty_num "
            rgInvDetails.DataSourceID = sdsInvoiceDetails.ID
            rgInvDetails.Rebind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub

    Protected Sub rgViewAPINV_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgViewAPINV.ItemCommand

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            Dim cmdItem As GridCommandItem = DirectCast(rgViewAPINV.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.CommandName = "ShowFilter" Then
                rgViewAPINV.AllowFilteringByColumn = True
                ClearFilterExpression(rgViewAPINV)
                rgViewAPINV.Rebind()
                TryCast(rgViewAPINV.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
                TryCast(rgViewAPINV.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

            ElseIf e.CommandName = "RemoveFilter" Then
                rgViewAPINV.AllowFilteringByColumn = False
                rgViewAPINV.Rebind()
                TryCast(rgViewAPINV.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
                TryCast(rgViewAPINV.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            ElseIf e.CommandName = "ClearFilter" Then
                ClearFilterExpression(rgViewAPINV)
            End If
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each APInvCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf APInvCol Is GridTemplateColumn Then
                Dim APInvTemp As GridTemplateColumn = TryCast(APInvCol, GridTemplateColumn)
                APInvTemp.CurrentFilterValue = String.Empty
            End If
            If TypeOf APInvCol Is GridBoundColumn Then
                Dim APInvTemp As GridBoundColumn = TryCast(APInvCol, GridBoundColumn)
                APInvTemp.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgViewAPINV.MasterTableView.GetColumn("InvNum").CurrentFilterValue = "" Then
            rgViewAPINV.MasterTableView.GetColumn("InvNum").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgViewAPINV.MasterTableView.GetColumn("InvDate").CurrentFilterValue = "" Then
            rgViewAPINV.MasterTableView.GetColumn("InvDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgViewAPINV.MasterTableView.GetColumn("Amount").CurrentFilterValue = "" Then
            rgViewAPINV.MasterTableView.GetColumn("Amount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgViewAPINV.MasterTableView.GetColumn("PtyNum").CurrentFilterValue = "" Then
            rgViewAPINV.MasterTableView.GetColumn("PtyNum").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgViewAPINV.MasterTableView.GetColumn("Name").CurrentFilterValue = "" Then
            rgViewAPINV.MasterTableView.GetColumn("Name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgViewAPINV_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgViewAPINV.PreRender
        If rgViewAPINV.MasterTableView.Items.Count > 0 And rgViewAPINV.SelectedIndexes.Count = 0 Then
            rgViewAPINV.SelectedIndexes.Add(0)
            rgViewAPINV.MasterTableView.Items(0).Selected = True
            rgViewAPINV.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgViewAPINV.AllowFilteringByColumn Then
                TryCast(rgViewAPINV.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgViewAPINV.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgViewAPINV.AllowFilteringByColumn Then
                TryCast(rgViewAPINV.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgViewAPINV.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgViewAPINV.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgInvDetails_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInvDetails.ItemCommand
        If e.CommandName = "Sort" Then
            BindInvoiceDetails()
        End If
    End Sub

    Protected Sub rbViewAPInvioce_Click(sender As Object, e As System.EventArgs) Handles rbViewAPInvioce.Click
        ClearFilterExpression(rgViewAPINV)
        If rgViewAPINV.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            Dim rcbExp = DirectCast(rgViewAPINV.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbExp"), RadComboBox).SelectedValue
            rgViewAPINV.MasterTableView.GetColumn("Exported").CurrentFilterValue = rcbExp
            If rcbExp = "All" Then
                rgViewAPINV.MasterTableView.GetColumn("Exported").CurrentFilterFunction = GridKnownFunction.NoFilter
            Else
                rgViewAPINV.MasterTableView.GetColumn("Exported").CurrentFilterFunction = GridKnownFunction.StartsWith
            End If


            Dim rcbTrans = DirectCast(rgViewAPINV.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbTrans"), RadComboBox).SelectedValue
            rgViewAPINV.MasterTableView.GetColumn("Transmitted").CurrentFilterValue = rcbTrans
            If rcbTrans = "All" Then
                rgViewAPINV.MasterTableView.GetColumn("Transmitted").CurrentFilterFunction = GridKnownFunction.NoFilter
            Else
                rgViewAPINV.MasterTableView.GetColumn("Transmitted").CurrentFilterFunction = GridKnownFunction.StartsWith
            End If

            For Each item As GridFilteringItem In rgViewAPINV.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
