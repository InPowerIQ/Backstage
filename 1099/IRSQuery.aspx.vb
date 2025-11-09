'=====================================================================================
'' Purpose : To View the IRS Records

''   Who                    When                What  
'' ----------            -----------           -------
'' Santhi                25-Feb-2016           Initial
''
'' Santhi                30-Mar-2016           Check Whether current filter value="" in page prerender event.
''
'' Vignesh               12-Sep-2016           Added Stylesheet Link.
'====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class _1099_IRSQuery
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsIRSPrints.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "IRSQuery")
        sdsIRSPymtDet.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub rgIRSPrints_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgIRSPrints.ItemCommand
        If e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues

            If newValues("CORRECTED").ToString = "true" Then
                newValues("CORRECTED") = "Y"
            Else
                newValues("CORRECTED") = "N"
            End If

            If newValues("VOID").ToString = "true" Then
                newValues("VOID") = "Y"
            Else
                newValues("VOID") = "N"
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgIRSPrints.AllowFilteringByColumn = True
            ClearFilter(rgIRSPrints)
            TryCast(rgIRSPrints.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgIRSPrints.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgIRSPrints.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgIRSPrints.AllowFilteringByColumn = False
            ClearFilter(rgIRSPrints)
            TryCast(rgIRSPrints.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgIRSPrints.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgIRSPrints.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgIRSPrints)
            rgIRSPrints.Rebind()
            rgIRSPrints.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RowClick" Then
            rgIRSPaymentDet.Rebind()
        End If

    End Sub

    Protected Sub ClearFilter(ByVal filtergrid As RadGrid)
        For Each FltrCoulmn As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf FltrCoulmn Is GridBoundColumn Then
                Dim Coulmn As GridBoundColumn = TryCast(FltrCoulmn, GridBoundColumn)
                Coulmn.CurrentFilterValue = String.Empty
            End If
            If TypeOf FltrCoulmn Is GridTemplateColumn Then
                Dim Coulmn As GridTemplateColumn = TryCast(FltrCoulmn, GridTemplateColumn)
                Coulmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgIRSPrints_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgIRSPrints.PreRender
        If rgIRSPrints.MasterTableView.Items.Count > 0 And rgIRSPrints.SelectedIndexes.Count = 0 Then
            rgIRSPrints.SelectedIndexes.Add(0)
            rgIRSPrints.MasterTableView.Items(0).Selected = True
            rgIRSPrints.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        Else
            rgIRSPaymentDet.Rebind()
        End If

        If rgIRSPrints.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgIRSPrints.AllowFilteringByColumn Then
                TryCast(rgIRSPrints.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgIRSPrints.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgIRSPrints.AllowFilteringByColumn Then
                TryCast(rgIRSPrints.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgIRSPrints.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgIRSPrints.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClrFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsIRSPrints_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsIRSPrints.Selecting
        '' Filter Case sensitive changes
        If rgIRSPrints.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgIRSPrints, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsIRSPrints_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIRSPrints.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgIRSPrints.MasterTableView.GetColumn("PAYER_TIN").CurrentFilterValue = "" Then
            rgIRSPrints.MasterTableView.GetColumn("PAYER_TIN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgIRSPrints.MasterTableView.GetColumn("PAYEE_TIN").CurrentFilterValue = "" Then
            rgIRSPrints.MasterTableView.GetColumn("PAYEE_TIN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgIRSPrints.MasterTableView.GetColumn("IRS_YEAR").CurrentFilterValue = "" Then
            rgIRSPrints.MasterTableView.GetColumn("IRS_YEAR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgIRSPrints.MasterTableView.GetColumn("IRS_AMOUNT").CurrentFilterValue = "" Then
            rgIRSPrints.MasterTableView.GetColumn("IRS_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgIRSPrints.MasterTableView.GetColumn("IRS_PAYERS.FIRST_PAYER_NAME").CurrentFilterValue = "" Then
            rgIRSPrints.MasterTableView.GetColumn("IRS_PAYERS.FIRST_PAYER_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgIRSPrints.MasterTableView.GetColumn("IRS_PAYEES.FIRST_PAYEE_NAME").CurrentFilterValue = "" Then
            rgIRSPrints.MasterTableView.GetColumn("IRS_PAYEES.FIRST_PAYEE_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgIRSPaymentDet.MasterTableView.GetColumn("CHK_NUMBER").CurrentFilterValue = "" Then
            rgIRSPaymentDet.MasterTableView.GetColumn("CHK_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgIRSPaymentDet.MasterTableView.GetColumn("CHK_DATE").CurrentFilterValue = "" Then
            rgIRSPaymentDet.MasterTableView.GetColumn("CHK_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgIRSPaymentDet.MasterTableView.GetColumn("CHECK_AMOUNT").CurrentFilterValue = "" Then
            rgIRSPaymentDet.MasterTableView.GetColumn("CHECK_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgIRSPaymentDet.MasterTableView.GetColumn("CLAIM_REF").CurrentFilterValue = "" Then
            rgIRSPaymentDet.MasterTableView.GetColumn("CLAIM_REF").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgIRSPaymentDet.MasterTableView.GetColumn("CLAIM_PAY_AMOUNT").CurrentFilterValue = "" Then
            rgIRSPaymentDet.MasterTableView.GetColumn("CLAIM_PAY_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgIRSPaymentDet.MasterTableView.GetColumn("INSURED_SSN").CurrentFilterValue = "" Then
            rgIRSPaymentDet.MasterTableView.GetColumn("INSURED_SSN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgIRSPaymentDet.MasterTableView.GetColumn("INSURED_NAME").CurrentFilterValue = "" Then
            rgIRSPaymentDet.MasterTableView.GetColumn("INSURED_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgIRSPaymentDet.MasterTableView.GetColumn("PATIENT_NAME").CurrentFilterValue = "" Then
            rgIRSPaymentDet.MasterTableView.GetColumn("PATIENT_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgIRSPaymentDet.MasterTableView.GetColumn("PLN_TYP_CODE").CurrentFilterValue = "" Then
            rgIRSPaymentDet.MasterTableView.GetColumn("PLN_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgIRSPaymentDet_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgIRSPaymentDet.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgIRSPaymentDet.AllowFilteringByColumn = True
            ClearFilter(rgIRSPaymentDet)
            TryCast(rgIRSPaymentDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgIRSPaymentDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            rgIRSPaymentDet.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgIRSPaymentDet.AllowFilteringByColumn = False
            ClearFilter(rgIRSPaymentDet)
            TryCast(rgIRSPaymentDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgIRSPaymentDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            rgIRSPaymentDet.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgIRSPaymentDet)
            rgIRSPaymentDet.Rebind()
            rgIRSPaymentDet.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgIRSPaymentDet_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgIRSPaymentDet.PreRender
        If rgIRSPaymentDet.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgIRSPaymentDet.AllowFilteringByColumn Then
                TryCast(rgIRSPaymentDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgIRSPaymentDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgIRSPaymentDet.AllowFilteringByColumn Then
                TryCast(rgIRSPaymentDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgIRSPaymentDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgIRSPaymentDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
