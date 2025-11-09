'=====================================================================================
'' Purpose : Flex Receipt Allocation

''   Who                    When                What  
'' ----------            -----------           -------
'' Santhi                28-Sep-2015            Initial
''
'' Vijayalakshmi         02-Nov-2015            Added page_unload events and Filter width changed and added Redirect function in pageload
'' 
'' Santhi                30-Dec-2015            Fixed issue in rgAllocations grid Total Amount calculation 
''
'' Santhi                22-Jun-2016            Revisit
'====================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data

Partial Class Account_FlexReceiptAllocation
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "N"

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.AutoPostBack = False
        rcbGroup.TabIndex = "1"

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccount.asmx"))
        sdsFlexReceipts.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsCheckBatches.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        edsAllocations.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "AccFlexReceiptsModel")
        If Not Page.IsPostBack Then
            rgFlexReceipts.DataSource = String.Empty
            rgChkBatSplit.DataSource = String.Empty
        End If
    End Sub

    Protected Sub rgFlexReceipts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFlexReceipts.ItemCommand
        If e.CommandName = "RowClick" Then
            hfFlxRecID.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("FlxRecID")
            hfAmt.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("Amount")
            rntbTotal.Text = hfAmt.Value
            rgAllocations.Rebind()
            rcbChkBat.Text = ""
            hfChkBatID.Value = ""
            BindCheckBatches()
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            Dim cmdItem As GridCommandItem = DirectCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.CommandName = "ShowFilter" Then
                rgFlexReceipts.AllowFilteringByColumn = True
                TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).Text = "HideFilter"
                TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).CommandName = "RemoveFilter"
                BindFlexReceipts()

            ElseIf e.CommandName = "RemoveFilter" Then
                rgFlexReceipts.AllowFilteringByColumn = False
                ClearFilterExpression(rgFlexReceipts)
                TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).Text = "ShowFilter"
                TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).CommandName = "ShowFilter"
                BindFlexReceipts()
            ElseIf e.CommandName = "ClearFilter" Then
                ClearFilterExpression(rgFlexReceipts)
                rgFlexReceipts.AllowFilteringByColumn = True
                BindFlexReceipts()
            ElseIf e.CommandName = RadGrid.FilterCommandName Or e.CommandName = "RebindGrid" Or e.CommandName = "Page" Or e.CommandName = "ChangePageSize" Or e.CommandName = "Sort" Then
                BindFlexReceipts()
            End If
        End If
    End Sub

    Protected Sub rgFlexReceipts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFlexReceipts.PreRender

        If rgFlexReceipts.MasterTableView.Items.Count > 0 And rgFlexReceipts.SelectedIndexes.Count = 0 Then
            rgFlexReceipts.SelectedIndexes.Add(0)
            rgFlexReceipts.MasterTableView.Items(0).Selected = True
            rgFlexReceipts.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        Else
            rgAllocations.Rebind()
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgFlexReceipts.AllowFilteringByColumn Then
                TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgFlexReceipts.AllowFilteringByColumn Then
                TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rbGetReceipts_Click(sender As Object, e As System.EventArgs) Handles rbGetReceipts.Click
        BindFlexReceipts()
    End Sub

    Public Sub BindFlexReceipts()
        If TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox).SelectedValue = "" Then
            hfGrpID.Value = ""
        End If

        Dim wherecond As String = ""
        Dim RecBchDate As String = Format(rdpBatchDate.SelectedDate, "dd-MMM-yyyy")
        If hfGrpID.Value <> "" Then
            wherecond = String.Format(" frv.grp_id = {0}", hfGrpID.Value)
        End If
        If RecBchDate <> "" Then
            If wherecond <> "" Then
                wherecond = wherecond + String.Format(" AND frv.rec_bch_date = '{0}'", RecBchDate)
            Else
                wherecond = String.Format(" frv.rec_bch_date = '{0}'", RecBchDate)
            End If
        End If
        If rntbRecAmount.Text <> "" Then
            If wherecond <> "" Then
                wherecond = wherecond + String.Format(" AND frv.amount = {0}", rntbRecAmount.Text)
            Else
                wherecond = String.Format(" frv.amount = {0}", rntbRecAmount.Text)
            End If
        End If
        If rtbDocNum.Text <> "" Then
            If wherecond <> "" Then
                wherecond = wherecond + String.Format(" AND frv.document_num = '{0}'", rtbDocNum.Text)
            Else
                wherecond = String.Format(" frv.document_num = '{0}'", rtbDocNum.Text)
            End If
        End If

        If wherecond <> "" Then
            sdsFlexReceipts.SelectCommand = " SELECT " & _
                                                    " frv.flx_rec_id                            FlxRecID " & _
                                                    " ,frv.grp_id                               GrpID  " & _
                                                    " ,frv.grp_name                             GrpName  " & _
                                                    " ,frv.grp_num                              GrpNum  " & _
                                                    " ,frv.document_num                         DocNum  " & _
                                                    " , NVL(frv.amount, 0)                      Amount " & _
                                                    " ,frv.receipt_type                         ReceiptType  " & _
                                                    " ,frv.memo                                 Memo  " & _
                                                    " ,frv.rec_bch_date                         RecBchDate  " & _
                                                    " ,frv.description                          Description  " & _
                                                    " ,frv.rep_loc_code                         RepLocCode  " & _
                                                    " ,frv.rep_loc_desc                         Location  " & _
                                            " FROM " & _
                                                    " flex_receipts_view            frv " & _
                                            " WHERE " & _
                                                    wherecond & _
                                            " ORDER BY " & _
                                                    " frv.grp_num, frv.rec_bch_date desc "

            rgFlexReceipts.DataSourceID = sdsFlexReceipts.ID
            rgFlexReceipts.Rebind()
        Else
            rgFlexReceipts.DataSourceID = ""
            rgFlexReceipts.DataSource = String.Empty
            rgFlexReceipts.Rebind()
            rntbTotal.Text = ""
            rcbChkBat.Text = ""
            hfChkBatID.Value = ""
            BindCheckBatches()
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each FlxRecCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf FlxRecCol Is GridBoundColumn Then
                Dim FlxRecTemp As GridBoundColumn = TryCast(FlxRecCol, GridBoundColumn)
                FlxRecTemp.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsAllocations_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAllocations.Deleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsAllocations_Selected(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsAllocations.Selected
        edsAllocations.Where = ""
    End Sub

    Protected Sub edsAllocations_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAllocations.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        e.DataSource.Where += "it.FLX_REC_ID=" & If(rgFlexReceipts.SelectedValue Is Nothing, "0", rgFlexReceipts.SelectedValue)

    End Sub

    Protected Sub rgAllocations_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAllocations.ItemCommand
        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues
            newValues.Remove("PLANS.PLN_NUM")
            newValues.Remove("PLANS.EFFECTIVE_DATE")
            newValues.Remove("PLANS.TERMINATION_DATE")
        End If

        If e.CommandName = "Rebind" Then
            rgAllocations.Rebind()
        End If
    End Sub

    Protected Sub rgAllocations_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAllocations.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim DeleteButton As ImageButton = TryCast(dataItem("DeleteAlloc").Controls(0), ImageButton)
            DeleteButton.OnClientClick = String.Format("return DeleteAlloc_Click(this,{0})", TryCast(dataItem.FindControl("lblAmount"), Label).Text)
        End If
    End Sub

    Protected Sub edsAllocations_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAllocations.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsAllocations_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsAllocations.Inserting
        If e.Exception Is Nothing Then
            TryCast(e.Entity, AccFlexReceiptsModel.FLEX_RECEIPT_ALLOCATIONS).FLX_REC_ID = hfFlxRecID.Value
        End If
    End Sub

    Protected Sub edsAllocations_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAllocations.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgChkBatSplit_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgChkBatSplit.ItemCommand
        If e.CommandName = "Sort" Then
            If hfChkBatID.Value <> "" Then
                BindCheckBatches()
            Else
                rgChkBatSplit.DataSourceID = ""
                rgChkBatSplit.DataSource = String.Empty
                rgChkBatSplit.Rebind()
            End If
        End If
    End Sub

    Protected Sub rbGetSplit_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetSplit.Click
        If hfChkBatID.Value <> "" Then
            BindCheckBatches()
        Else
            rgChkBatSplit.DataSourceID = ""
            rgChkBatSplit.DataSourceID = String.Empty
            rgChkBatSplit.Rebind()
        End If
    End Sub

    Protected Sub BindCheckBatches()
        If hfChkBatID.Value <> "" Then
            Try
                sdsCheckBatches.SelectCommand = " SELECT " & _
                                                   " pln.effective_date            EffDate" & _
                                                   " , pln.termination_date        TermDate" & _
                                                   " , SUM(crpd.amount)            Amount " & _
                                           " FROM " & _
                                                   " check_register  cr " & _
                                                   " JOIN check_reg_payment_details          crpd       ON (crpd.chk_reg_id = cr.chk_reg_id) " & _
                                                   " JOIN plan_participants                  pp         ON (pp.pln_prt_id = crpd.pln_prt_id) " & _
                                                   " JOIN plans                              pln        ON (pln.pln_id = pp.pln_id) " & _
                                                   " JOIN plan_types                         pt         ON (pt.pln_typ_id = pln.pln_typ_id ) " & _
                                           " WHERE " & _
                                                   " cr.chk_bat_id = " & hfChkBatID.Value & _
                                                   " AND pt.pln_typ_code = 'FLEX' " & _
                                                   " AND crpd.grp_id = " & rgFlexReceipts.MasterTableView.GetSelectedItems(0).GetDataKeyValue("GrpID") & _
                                           " GROUP BY " & _
                                                   " pln.effective_date " & _
                                                   " , pln.termination_date "
                rgChkBatSplit.DataSourceID = sdsCheckBatches.ID
                rgChkBatSplit.Rebind()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
            End Try
        Else
            rgChkBatSplit.DataSourceID = ""
            rgChkBatSplit.DataSource = String.Empty
            rgChkBatSplit.Rebind()
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgFlexReceipts.MasterTableView.GetColumn("GrpNum").CurrentFilterValue = "" Then
            rgFlexReceipts.MasterTableView.GetColumn("GrpNum").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgFlexReceipts.MasterTableView.GetColumn("GrpName").CurrentFilterValue = "" Then
            rgFlexReceipts.MasterTableView.GetColumn("GrpName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgFlexReceipts.MasterTableView.GetColumn("RecBchDate").CurrentFilterValue = "" Then
            rgFlexReceipts.MasterTableView.GetColumn("RecBchDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgFlexReceipts.MasterTableView.GetColumn("Amount").CurrentFilterValue = "" Then
            rgFlexReceipts.MasterTableView.GetColumn("Amount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgFlexReceipts.MasterTableView.GetColumn("DocNum").CurrentFilterValue = "" Then
            rgFlexReceipts.MasterTableView.GetColumn("DocNum").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgFlexReceipts.MasterTableView.GetColumn("Memo").CurrentFilterValue = "" Then
            rgFlexReceipts.MasterTableView.GetColumn("Memo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgFlexReceipts.MasterTableView.GetColumn("Description").CurrentFilterValue = "" Then
            rgFlexReceipts.MasterTableView.GetColumn("Description").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgFlexReceipts.MasterTableView.GetColumn("RepLocCode").CurrentFilterValue = "" Then
            rgFlexReceipts.MasterTableView.GetColumn("RepLocCode").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgFlexReceipts.MasterTableView.GetColumn("Location").CurrentFilterValue = "" Then
            rgFlexReceipts.MasterTableView.GetColumn("Location").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class


