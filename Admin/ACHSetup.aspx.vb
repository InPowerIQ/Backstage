'' Purpose : To add Admin/ACHSetup

''      Who                 When           What  
''   ----------          -----------      -------
''  Umamaheshwari         19-06-2015      Initial
''  Ramsekar              18-09-2015      Combobox Changes and Enterkey restriction.  
''  Anandhi               06-Oct-2015     Changed Model Name to increase Performance
''
''  Jaiyanthi             09-Jun-2016     Revisit
''
''  Kavitha N             21-Aug-2020     Added Fees,Fees Bank (CR), Flex , Flex Bank (CR), Premium , Premium Bank (CR) Columns in rgAchBanks and changed Entity Model binding to SqlDataSource.
''=======================================================================
''Entity Used
'' AdminPayrollModel   - EntityModel Name
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Partial Class Admin_ACHSetup
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim AchMethodId As String
    Dim AEkey, OIkey As String
    Dim con As New OracleConnection


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If


        edsACHEntities.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollModel")
        edsOriginInfo.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollModel")
        edsBankAccounts.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollModel")


        sdsAchBanks.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsFeesAchEntitiesMethods.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsFeesbankAccntsInvoice.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsEEDDbankAccnts.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsInvolunatryBank.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsOtherbankAccnts.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsVendorbank.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsTaxBank.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsFlexBank.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsPremiumBank.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        hfSaveChanges.Value = ""

        If Request("Context") = "View" Then

            rgAchEntities.MasterTableView.GetColumn("DeleteACHEntities").Display = False
            rgAchEntities.MasterTableView.GetColumn("EditACHEntities").Display = False

            rgOriginInfo.MasterTableView.GetColumn("DeleteOriginInfo").Display = False
            rgOriginInfo.MasterTableView.GetColumn("EditOriginInfo").Display = False

            rgAchBanks.MasterTableView.GetColumn("DeleteACHBanks").Display = False
            rgAchBanks.MasterTableView.GetColumn("EditACHBanks").Display = False
        End If

    End Sub


    Protected Sub BindAchBanks()
        Try
            sdsAchBanks.SelectCommand = " SELECT " &
                                                " am.ach_method_id " &
                                                " , am.description " &
                                                " , am.active_flag" &
                                                " , am.invoice_ach_entity_id " &
                                                " , ae.ach_entity_code  invoice_ach_entity_code " &
                                                " , am.invoice_bnk_acc_id " &
                                                " , bai.bnk_acc_code    invoice_bnk_acc_code " &
                                                " , am.ee_dd_ach_entity_id " &
                                                " , aed.ach_entity_code ee_dd_ach_entity_code " &
                                                " , bae.bnk_acc_code    ee_dd_bnk_acc_code " &
                                                " , am.ee_dd_bnk_acc_id " &
                                                " , am.invol_ach_entity_id" &
                                                " , aei.ach_entity_code  invol_ach_entity_code " &
                                                " , baib.bnk_acc_code    invol_bnk_acc_code " &
                                                " , am.invol_bnk_acc_id " &
                                                " , am.other_ach_entity_id " &
                                                 " , aeo.ach_entity_code  other_ach_entity_code " &
                                                " , am.other_bnk_acc_id " &
                                                " , bao.bnk_acc_code    other_bnk_acc_code " &
                                                " , am.vendor_ach_entity_id " &
                                                " , aev.ach_entity_code  vendor_ach_entity_code " &
                                                " , am.vendor_bnk_acc_id" &
                                                " , bav.bnk_acc_code    vendor_bnk_acc_code " &
                                                " , am.tax_ach_entity_id    " &
                                                " , aet.ach_entity_code  tax_ach_entity_code " &
                                                " , am.tax_bnk_acc_id       tax_bnk_acc_id    " &
                                                " , bat.bnk_acc_code    tax_bnk_acc_code" &
                                                " , am.flex_ach_entity_id  flex_ach_entity_id    " &
                                                " , aef.ach_entity_code  flex_ach_entity_code " &
                                                " , am.flex_bnk_acc_id   " &
                                                 " , baf.bnk_acc_code    flex_bnk_acc_code " &
                                                " , am.premium_ach_entity_id " &
                                                " , aep.ach_entity_code  premium_ach_entity_code " &
                                                " , am.premium_bnk_acc_id " &
                                                " , bap.bnk_acc_code    premium_bnk_acc_code" &
                                                " , ae.destination_name " &
                                          " FROM  " &
                                                " ach_methods am " &
                                                " JOIN ach_entities ae ON (ae.ach_entity_id = am.invoice_ach_entity_id ) " &
                                                " JOIN ach_entities aed ON (aed.ach_entity_id = am.ee_dd_ach_entity_id ) " &
                                                " JOIN ach_entities aei ON (aei.ach_entity_id = am.invol_ach_entity_id ) " &
                                                " JOIN ach_entities aeo ON (aeo.ach_entity_id = am.other_ach_entity_id ) " &
                                                " JOIN ach_entities aev ON (aev.ach_entity_id = am.vendor_ach_entity_id ) " &
                                                " JOIN ach_entities aet ON (aet.ach_entity_id = am.tax_ach_entity_id ) " &
                                                " JOIN ach_entities aef ON (aef.ach_entity_id = am.flex_ach_entity_id ) " &
                                                " JOIN ach_entities aep ON (aep.ach_entity_id = am.premium_ach_entity_id ) " &
                                                " LEFT JOIN bank_accounts bai ON (bai.bnk_acc_id = am.invoice_bnk_acc_id) " &
                                                " LEFT JOIN bank_accounts bae ON (bae.bnk_acc_id = am.ee_dd_bnk_acc_id) " &
                                                " LEFT JOIN bank_accounts baib ON (baib.bnk_acc_id = am.invol_bnk_acc_id) " &
                                                " LEFT JOIN bank_accounts bao ON (bao.bnk_acc_id = am.other_bnk_acc_id) " &
                                                " LEFT JOIN bank_accounts bav ON (bav.bnk_acc_id = am.vendor_bnk_acc_id) " &
                                                " LEFT JOIN bank_accounts bat ON (bat.bnk_acc_id = am.tax_bnk_acc_id) " &
                                                " LEFT JOIN bank_accounts baf ON (baf.bnk_acc_id = am.flex_bnk_acc_id) " &
                                                " LEFT JOIN bank_accounts bap ON (bap.bnk_acc_id = am.premium_bnk_acc_id) " &
                                          " ORDER BY " &
                                                " description "
            rgAchBanks.DataSourceID = sdsAchBanks.ID
            rgAchBanks.Rebind()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub
    Protected Sub rgAchEntities_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAchEntities.ItemCommand


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                AEkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACH_ENTITY_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            AEkey = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChanges.Value = "yes"
            rgAchEntities.ClientSettings.Selecting.AllowRowSelect = False
            rgAchEntities.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgAchEntities.ClientSettings.Selecting.AllowRowSelect = True
            rgAchEntities.ClientSettings.EnablePostBackOnRowClick = True
        End If

        Dim chkStrpCrlfFlag As CheckBox = DirectCast(e.Item.FindControl("chkStrpCrlfFlag"), CheckBox)
        Dim chkOffsetReqFlag As CheckBox = DirectCast(e.Item.FindControl("chkOffsetReqFlag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsACHEntities.InsertParameters("STRIP_CRLF_FLAG").DefaultValue = IIf(chkStrpCrlfFlag.Checked = True, "Y", "N")
            edsACHEntities.InsertParameters("OFFSET_REQUIRED_FLAG").DefaultValue = IIf(chkOffsetReqFlag.Checked = True, "Y", "N")

        ElseIf e.CommandName = "Update" Then
            edsACHEntities.UpdateParameters("STRIP_CRLF_FLAG").DefaultValue = IIf(chkStrpCrlfFlag.Checked = True, "Y", "N")
            edsACHEntities.UpdateParameters("OFFSET_REQUIRED_FLAG").DefaultValue = IIf(chkOffsetReqFlag.Checked = True, "Y", "N")
        End If


        If e.CommandName = "InitInsert" Then
            rgAchEntities.AllowFilteringByColumn = False
            ClearFilterExpression(rgAchEntities)
            rgAchEntities.MasterTableView.ClearSelectedItems()
            rgOriginInfo.Rebind()
        End If

        If e.CommandName = "RowClick" Then
            OIkey = ""
            rgOriginInfo.Rebind()
        End If


        Dim cmdItem As GridCommandItem = DirectCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgAchEntities.AllowFilteringByColumn = True
            ClearFilterExpression(rgAchEntities)
            rgAchEntities.Rebind()
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAchEntities.AllowFilteringByColumn = False
            rgAchEntities.Rebind()
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAchEntities)
        End If

    End Sub

    Protected Sub rgAchEntities_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAchEntities.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgAchEntities.EditIndexes.Count > 0 Or rgAchEntities.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditACHEntities").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteACHEntities").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit ACH Entities: " + DataBinder.Eval(e.Item.DataItem, "ACH_ENTITY_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAchEntities.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbACHEntCode As RadTextBox = TryCast(edititem("ACH_ENTITY_CODE").FindControl("rtbACHEntCode"), RadTextBox)
                    rtbACHEntCode.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 8
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 9
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If Request("Context") = "View" Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("imgRefresh"), ImageButton).Visible = False
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.Text = "ACH Entities"
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAchEntities.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbACHEntCode As RadTextBox = TryCast(edititem("ACH_ENTITY_CODE").FindControl("rtbACHEntCode"), RadTextBox)
                    rtbACHEntCode.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 8
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 9
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgAchEntities_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAchEntities.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAchEntities_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAchEntities.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAchEntities_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAchEntities.ItemUpdated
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

    Protected Sub rgAchEntities_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAchEntities.PreRender

        If rgAchEntities.EditItems.Count <> 0 Then
            rgAchEntities.SelectedIndexes.Add(rgAchEntities.EditItems.Item(0).ItemIndex)
            rgAchEntities.EditItems(0).FireCommandEvent("RowClick", "")
        End If

        If AEkey = "" Then
            If rgAchEntities.Items.Count > 0 And rgAchEntities.EditIndexes.Count = 0 And Not rgAchEntities.MasterTableView.IsItemInserted And rgAchEntities.SelectedIndexes.Count = 0 Then
                rgAchEntities.Items(0).Selected = True
                rgAchEntities.SelectedIndexes.Add(0)
                rgAchEntities.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgAchEntities.MasterTableView.FindItemByKeyValue("ACH_ENTITY_ID", Convert.ToInt32(AEkey)) IsNot Nothing Then
                rgAchEntities.MasterTableView.FindItemByKeyValue("ACH_ENTITY_ID", Convert.ToInt32(AEkey)).Selected = True
            End If
        End If


        If rgAchEntities.AllowFilteringByColumn Then
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAchEntities.AllowFilteringByColumn Then
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAchEntities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsOriginInfo_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsOriginInfo.Inserted
        If e.Exception Is Nothing Then
            OIkey = DirectCast(e.Entity, AdminPayrollModel.ACH_ORIGIN_INFO).ACH_ORIG_INFO_ID
        End If
    End Sub

    Protected Sub edsOriginInfo_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsOriginInfo.Inserting
        If e.Exception Is Nothing Then
            TryCast(e.Entity, AdminPayrollModel.ACH_ORIGIN_INFO).BNK_ACC_ID = hfBankId.Value
        End If
    End Sub

    Protected Sub edsOriginInfo_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsOriginInfo.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgOriginInfo.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgOriginInfo, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.ACH_ENTITY_ID=" & If(rgAchEntities.SelectedValue Is Nothing, "0", rgAchEntities.SelectedValue)
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgOriginInfo_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgOriginInfo.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                OIkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACH_ORIG_INFO_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            OIkey = ""
        End If


        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChanges.Value = "yes"
            rgOriginInfo.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgOriginInfo.ClientSettings.Selecting.AllowRowSelect = True

        End If

        If e.CommandName = "InitInsert" Then
            rgOriginInfo.AllowFilteringByColumn = False
            ClearFilterExpression(rgOriginInfo)
            rgOriginInfo.MasterTableView.ClearSelectedItems()
        End If


        Dim cmdItem As GridCommandItem = DirectCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgOriginInfo.AllowFilteringByColumn = True
            ClearFilterExpression(rgOriginInfo)
            rgOriginInfo.Rebind()
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgOriginInfo.AllowFilteringByColumn = False
            rgOriginInfo.Rebind()
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgOriginInfo)
        End If
    End Sub

    Protected Sub rgOriginInfo_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgOriginInfo.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgOriginInfo.EditIndexes.Count > 0 Or rgOriginInfo.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditOriginInfo").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteOriginInfo").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Origin Info: " + DataBinder.Eval(e.Item.DataItem, "ACH_ORIGIN_NAME").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If

            If Request("Context") = "View" Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("imgRefresh"), ImageButton).Visible = False
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.Text = "ACH Origin Info"
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgOriginInfo.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbAchOriginName As RadTextBox = TryCast(edititem("ACH_ORIGIN_NAME").FindControl("rtbAchOriginName"), RadTextBox)
                    rtbAchOriginName.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgOriginInfo.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbAchOriginName As RadTextBox = TryCast(edititem("ACH_ORIGIN_NAME").FindControl("rtbAchOriginName"), RadTextBox)
                    rtbAchOriginName.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

        End If
    End Sub

    Protected Sub rgOriginInfo_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgOriginInfo.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgOriginInfo_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgOriginInfo.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgOriginInfo_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgOriginInfo.ItemUpdated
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

    Protected Sub rgOriginInfo_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgOriginInfo.PreRender
        If OIkey = "" Then
            If rgOriginInfo.Items.Count > 0 And rgOriginInfo.EditIndexes.Count = 0 And Not rgOriginInfo.MasterTableView.IsItemInserted And rgOriginInfo.SelectedIndexes.Count = 0 Then
                rgOriginInfo.Items(0).Selected = True
                rgOriginInfo.SelectedIndexes.Add(0)
            End If

        Else
            If rgOriginInfo.MasterTableView.FindItemByKeyValue("ACH_ORIG_INFO_ID", Convert.ToInt32(OIkey)) IsNot Nothing Then
                rgOriginInfo.MasterTableView.FindItemByKeyValue("ACH_ORIG_INFO_ID", Convert.ToInt32(OIkey)).Selected = True
            End If
        End If

        If rgOriginInfo.AllowFilteringByColumn Then
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgOriginInfo.AllowFilteringByColumn Then
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOriginInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Insert_Update_Delete(ByVal AchMethodId As String, ByVal description As String, ByVal active_flag As String, ByVal fees As String, ByVal fees_bank As String, ByVal ee_dd As String, ByVal ee_dd_bank As String, ByVal involuntary As String, ByVal involuntary_bank As String, ByVal other As String, ByVal other_bank As String, ByVal vendor As String, ByVal vendor_bank As String, ByVal tax As String, ByVal tax_bank As String, ByVal flex As String, ByVal flex_bank As String, ByVal premium As String, ByVal premium_bank As String, ByVal mode As String)
        Dim ErrorMsg As OracleParameter
        Dim l_AchBankInfo As New OracleParameter
        Dim Msg As String = "SUCCESS"
        Dim query As String = ""
        Dim cmd As New OracleCommand


        Try
            con.Open()
            query = " BEGIN " &
                                  " IF :P_MODE = 'INSERT' THEN " &
                                    " INSERT INTO " &
                                                  " ach_methods " &
                                              " ( " &
                                                  " description " &
                                                  " , active_flag " &
                                                  " , invoice_ach_entity_id " &
                                                  " , invoice_bnk_acc_id " &
                                                  " , ee_dd_ach_entity_id " &
                                                  " , ee_dd_bnk_acc_id " &
                                                  " , invol_ach_entity_id " &
                                                  " , invol_bnk_acc_id " &
                                                  " , other_ach_entity_id " &
                                                  " , other_bnk_acc_id " &
                                                  " , vendor_ach_entity_id " &
                                                  " , vendor_bnk_acc_id " &
                                                  " , tax_ach_entity_id " &
                                                  " , tax_bnk_acc_id " &
                                                  " , flex_ach_entity_id " &
                                                  " , flex_bnk_acc_id " &
                                                  " , premium_ach_entity_id " &
                                                  " , premium_bnk_acc_id " &
                                                  " ) " &
                                       " VALUES ( " &
                                                  " :P_DESCRIPTION " &
                                                  " , :P_ACTIVE_FLAG " &
                                                  " , :P_INVOICE_ACH_ENTITY_ID " &
                                                  " , :P_INVOICE_BNK_ACC_ID " &
                                                  " , :P_EE_DD_ACH_ENTITY_ID " &
                                                  " , :P_EE_DD_BNK_ACC_ID " &
                                                  " , :P_INVOL_ACH_ENTITY_ID " &
                                                  " , :P_INVOL_BNK_ACC_ID " &
                                                  " , :P_OTHER_ACH_ENTITY_ID " &
                                                  " , :P_OTHER_BNK_ACC_ID " &
                                                  " , :P_VENDOR_ACH_ENTITY_ID" &
                                                  " , :P_VENDOR_BNK_ACC_ID " &
                                                  " , :P_TAX_ACH_ENTITY_ID " &
                                                  " , :P_TAX_BNK_ACC_ID " &
                                                  " , :P_FLEX_ACH_ENTITY_ID " &
                                                  " , :P_FLEX_BNK_ACC_ID " &
                                                  " , :P_PREMIUM_ACH_ENTITY_ID " &
                                                  " , :P_PREMIUM_BNK_ACC_ID" &
                                                  " )  " &
                                      " RETURNING " &
                                                  " ach_method_id " &
                                           " INTO " &
                                                  " :P_ACH_METHOD_ID ; " &
                   " ELSIF :P_MODE = 'UPDATE' THEN " &
                                         " UPDATE " &
                                                  " ach_methods " &
                                         " SET " &
                                                    " description = :P_DESCRIPTION " &
                                                    " , active_flag       = :P_ACTIVE_FLAG" &
                                                    " , invoice_ach_entity_id = :P_INVOICE_ACH_ENTITY_ID " &
                                                    " , invoice_bnk_acc_id = :P_INVOICE_BNK_ACC_ID " &
                                                    " , ee_dd_ach_entity_id = :P_EE_DD_ACH_ENTITY_ID " &
                                                    " , ee_dd_bnk_acc_id = :P_EE_DD_BNK_ACC_ID " &
                                                    " , invol_ach_entity_id = :P_INVOL_ACH_ENTITY_ID " &
                                                    " , invol_bnk_acc_id = :P_INVOL_BNK_ACC_ID " &
                                                    " , other_ach_entity_id = :P_OTHER_ACH_ENTITY_ID " &
                                                    " , other_bnk_acc_id = :P_OTHER_BNK_ACC_ID" &
                                                    " , vendor_ach_entity_id = :P_VENDOR_ACH_ENTITY_ID" &
                                                    " , vendor_bnk_acc_id = :P_VENDOR_BNK_ACC_ID " &
                                                    " , tax_ach_entity_id = :P_TAX_ACH_ENTITY_ID " &
                                                    " , tax_bnk_acc_id = :P_TAX_BNK_ACC_ID " &
                                                    " , flex_ach_entity_id = :P_FLEX_ACH_ENTITY_ID " &
                                                    " , flex_bnk_acc_id =  :P_FLEX_BNK_ACC_ID " &
                                                    " , premium_ach_entity_id = :P_PREMIUM_ACH_ENTITY_ID " &
                                                    " , premium_bnk_acc_id = :P_PREMIUM_BNK_ACC_ID " &
                                          " WHERE " &
                                                  " ach_method_id = :P_ACH_METHOD_ID; " &
                   " ELSIF :P_MODE = 'DELETE' THEN " &
                                                   " DELETE FROM ach_methods WHERE ach_method_id = :P_ACH_METHOD_ID; " &
                                         " END IF; " &
                                         " :P_MESSAGE := 'SUCCESS'; " &
                            " EXCEPTION  " &
                                         " WHEN OTHERS THEN " &
                                         " :P_MESSAGE := 'Problem in saving ACH Bank Details -' || SQLERRM ;" &
                                         " ROLLBACK ;" &
                                  " END ;"

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            l_AchBankInfo = New OracleParameter("P_ACH_METHOD_ID", OracleType.Number, 10)
            l_AchBankInfo.Direction = ParameterDirection.InputOutput
            If AchMethodId = "" Then
                l_AchBankInfo.Value = DBNull.Value
            Else
                l_AchBankInfo.Value = AchMethodId
            End If
            cmd.Parameters.Add(l_AchBankInfo)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 255).Value = IIf(description <> "", description, DBNull.Value)
            cmd.Parameters.Add("P_ACTIVE_FLAG", OracleType.VarChar, 1).Value = IIf(active_flag <> "", active_flag, DBNull.Value)
            cmd.Parameters.Add("P_INVOICE_ACH_ENTITY_ID", OracleType.Number, 10).Value = IIf(fees <> "", fees, DBNull.Value)
            cmd.Parameters.Add("P_INVOICE_BNK_ACC_ID", OracleType.Number, 10).Value = IIf(fees_bank <> "", fees_bank, DBNull.Value)
            cmd.Parameters.Add("P_EE_DD_ACH_ENTITY_ID", OracleType.Number, 10).Value = IIf(ee_dd <> "", ee_dd, DBNull.Value)
            cmd.Parameters.Add("P_EE_DD_BNK_ACC_ID", OracleType.Number, 10).Value = IIf(ee_dd_bank <> "", ee_dd_bank, DBNull.Value)
            cmd.Parameters.Add("P_INVOL_ACH_ENTITY_ID", OracleType.Number, 10).Value = IIf(involuntary <> "", involuntary, DBNull.Value)
            cmd.Parameters.Add("P_INVOL_BNK_ACC_ID", OracleType.Number, 10).Value = IIf(involuntary_bank <> "", involuntary_bank, DBNull.Value)
            cmd.Parameters.Add("P_OTHER_ACH_ENTITY_ID", OracleType.Number, 10).Value = IIf(other <> "", other, DBNull.Value)
            cmd.Parameters.Add("P_OTHER_BNK_ACC_ID", OracleType.Number, 10).Value = IIf(other_bank <> "", other_bank, DBNull.Value)
            cmd.Parameters.Add("P_VENDOR_ACH_ENTITY_ID", OracleType.Number, 10).Value = IIf(vendor <> "", vendor, DBNull.Value)
            cmd.Parameters.Add("P_VENDOR_BNK_ACC_ID", OracleType.Number, 10).Value = IIf(vendor_bank <> "", vendor_bank, DBNull.Value)
            cmd.Parameters.Add("P_TAX_ACH_ENTITY_ID", OracleType.Number, 10).Value = IIf(tax <> "", tax, DBNull.Value)
            cmd.Parameters.Add("P_TAX_BNK_ACC_ID", OracleType.Number, 10).Value = IIf(tax_bank <> "", tax_bank, DBNull.Value)
            cmd.Parameters.Add("P_FLEX_ACH_ENTITY_ID", OracleType.Number, 10).Value = IIf(flex <> "", flex, DBNull.Value)
            cmd.Parameters.Add("P_FLEX_BNK_ACC_ID", OracleType.Number, 10).Value = IIf(flex_bank <> "", flex_bank, DBNull.Value)
            cmd.Parameters.Add("P_PREMIUM_ACH_ENTITY_ID", OracleType.Number, 10).Value = IIf(premium <> "", premium, DBNull.Value)
            cmd.Parameters.Add("P_PREMIUM_BNK_ACC_ID", OracleType.Number, 10).Value = IIf(premium_bank <> "", premium_bank, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode
            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)
            cmd.ExecuteNonQuery()
            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
            If ErrorMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrorMsg.Value.ToString.Replace("""", "'"))
            ElseIf ErrorMsg.Value = "SUCCESS" Then
                AchMethodId = l_AchBankInfo.Value
            End If
            rgAchBanks.MasterTableView.ClearEditItems()
            BindAchBanks()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub rgAchBanks_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAchBanks.ItemCommand
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim chkActiveFlag As CheckBox = DirectCast(e.Item.FindControl("chkActiveFlag"), CheckBox)
        Dim mode As String = ""
        Dim description, active_flag, fees, fees_bank, ee_dd, ee_dd_bank, involuntary, involuntary_bank, other, other_bank, vendor, vendor_bank, ach_method_id, tax, tax_bank, flex, flex_bank, premium, premium_bank As String
        'If e.CommandName = "PerformInsert" Then
        '    edsAchBanks.InsertParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActiveFlag.Checked = True, "Y", "N")

        'ElseIf e.CommandName = "Update" Then
        '    edsAchBanks.UpdateParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActiveFlag.Checked = True, "Y", "N")
        'End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                AchMethodId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ach_method_id").ToString
            End If
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            sdsFeesbankAccntsInvoice.SelectParameters.Clear()
            sdsEEDDbankAccnts.SelectParameters.Clear()
            sdsInvolunatryBank.SelectParameters.Clear()
            sdsOtherbankAccnts.SelectParameters.Clear()
            sdsVendorbank.SelectParameters.Clear()
            sdsTaxBank.SelectParameters.Clear()
            sdsFlexBank.SelectParameters.Clear()
            sdsPremiumBank.SelectParameters.Clear()
            If e.CommandName = "InitInsert" Then
                sdsFeesbankAccntsInvoice.SelectParameters.Add("P_ACH_ENTITY_ID", 0)
                sdsEEDDbankAccnts.SelectParameters.Add("P_EE_DD_ACH_ID", 0)
                sdsInvolunatryBank.SelectParameters.Add("P_EE_INVOL_ID", 0)
                sdsOtherbankAccnts.SelectParameters.Add("P_EE_OTHER_ID", 0)
                sdsVendorbank.SelectParameters.Add("P_EE_VENDOR_ID", 0)
                sdsTaxBank.SelectParameters.Add("P_EE_TAX_ID", 0)
                sdsFlexBank.SelectParameters.Add("P_EE_FLEX_ID", 0)
                sdsPremiumBank.SelectParameters.Add("P_EE_PREMIUM_ID", 0)
            Else
                If (e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("invoice_bnk_acc_id") Is DBNull.Value) Then
                    sdsFeesbankAccntsInvoice.SelectParameters.Add("P_ACH_ENTITY_ID", 0)
                Else
                    sdsFeesbankAccntsInvoice.SelectParameters.Add("P_ACH_ENTITY_ID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("invoice_ach_entity_id"))
                End If
                If (e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ee_dd_bnk_acc_id") Is DBNull.Value) Then
                    sdsEEDDbankAccnts.SelectParameters.Add("P_EE_DD_ACH_ID", 0)
                Else
                    sdsEEDDbankAccnts.SelectParameters.Add("P_EE_DD_ACH_ID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ee_dd_ach_entity_id"))
                End If
                If (e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("invol_bnk_acc_id") Is DBNull.Value) Then
                    sdsInvolunatryBank.SelectParameters.Add("P_EE_INVOL_ID", 0)
                Else
                    sdsInvolunatryBank.SelectParameters.Add("P_EE_INVOL_ID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("invol_ach_entity_id"))
                End If
                If (e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("other_bnk_acc_id") Is DBNull.Value) Then
                    sdsOtherbankAccnts.SelectParameters.Add("P_EE_OTHER_ID", 0)
                Else
                    sdsOtherbankAccnts.SelectParameters.Add("P_EE_OTHER_ID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("other_ach_entity_id"))
                End If
                If (e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("vendor_bnk_acc_id") Is DBNull.Value) Then
                    sdsVendorbank.SelectParameters.Add("P_EE_VENDOR_ID", 0)
                Else
                    sdsVendorbank.SelectParameters.Add("P_EE_VENDOR_ID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("vendor_ach_entity_id"))
                End If
                If (e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("tax_bnk_acc_id") Is DBNull.Value) Then
                    sdsTaxBank.SelectParameters.Add("P_EE_TAX_ID", 0)
                Else
                    sdsTaxBank.SelectParameters.Add("P_EE_TAX_ID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("tax_ach_entity_id"))
                End If
                If (e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("flex_bnk_acc_id") Is DBNull.Value) Then
                    sdsFlexBank.SelectParameters.Add("P_EE_FLEX_ID", 0)
                Else
                    sdsFlexBank.SelectParameters.Add("P_EE_FLEX_ID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("flex_ach_entity_id"))
                End If
                If (e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("premium_bnk_acc_id") Is DBNull.Value) Then
                    sdsPremiumBank.SelectParameters.Add("P_EE_PREMIUM_ID", 0)
                Else
                    sdsPremiumBank.SelectParameters.Add("P_EE_PREMIUM_ID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("premium_ach_entity_id"))
                End If
            End If

            sdsFeesbankAccntsInvoice.DataBind()
        sdsEEDDbankAccnts.DataBind()
        sdsInvolunatryBank.DataBind()
        sdsOtherbankAccnts.DataBind()
        sdsVendorbank.DataBind()
        sdsTaxBank.DataBind()
        sdsFlexBank.DataBind()
        sdsPremiumBank.DataBind()
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            AchMethodId = ""
        End If

        If Not e.CommandName = "RowClick" Then
            BindAchBanks()

        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then

            hfSaveChanges.Value = "yes"
            rgAchBanks.ClientSettings.Selecting.AllowRowSelect = False
            rgAchBanks.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgAchBanks.ClientSettings.Selecting.AllowRowSelect = True
            rgAchBanks.ClientSettings.EnablePostBackOnRowClick = True
        End If


        If e.CommandName = "InitInsert" Then
            rgAchBanks.AllowFilteringByColumn = False
            ClearFilterExpression(rgAchBanks)
            rgAchBanks.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            If e.CommandName = "PerformInsert" Then
                AchMethodId = ""
                mode = "INSERT"
                Dim ach_description As RadTextBox = TryCast(e.Item.FindControl("rtbDesc"), RadTextBox)
            Else
                If e.CommandName = "Update" Then
                    mode = "UPDATE"
                    AchMethodId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ach_method_id").ToString
                Else
                    If e.CommandName = "Delete" Then
                        AchMethodId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ach_method_id").ToString
                        mode = "DELETE"
                        TryCast(sender, RadGrid).EditIndexes.Clear()
                    End If
                End If
                End If
        End If

        If e.CommandName = "Update" Or e.CommandName = "PerformInsert" Then
            Dim rtbDesc As RadTextBox = TryCast(edititem("description").FindControl("rtbDesc"), RadTextBox)
            description = TryCast(edititem.FindControl("rtbDesc"), RadTextBox).Text
            active_flag = IIf(chkActiveFlag.Checked = True, "Y", "N")
            fees = TryCast(e.Item.FindControl("rcbInsEntityCodeInvoice"), RadComboBox).SelectedValue
            fees_bank = TryCast(e.Item.FindControl("rcbInsInvBnk"), RadComboBox).SelectedValue
            ee_dd = TryCast(e.Item.FindControl("rcbEntityCodeEEDD"), RadComboBox).SelectedValue
            ee_dd_bank = TryCast(e.Item.FindControl("rcbEEDDBnk"), RadComboBox).SelectedValue
            involuntary = TryCast(e.Item.FindControl("rcbEntityCodeInvoluntary"), RadComboBox).SelectedValue
            involuntary_bank = TryCast(e.Item.FindControl("rcbInvolBnk"), RadComboBox).SelectedValue
            other = TryCast(e.Item.FindControl("rcbEntityCodeOther"), RadComboBox).SelectedValue
            other_bank = TryCast(e.Item.FindControl("rcbOtherBnk"), RadComboBox).SelectedValue
            vendor = TryCast(e.Item.FindControl("rcbEntityCodeVendor"), RadComboBox).SelectedValue
            vendor_bank = TryCast(e.Item.FindControl("rcbVendorBnk"), RadComboBox).SelectedValue
            tax = TryCast(e.Item.FindControl("rcbEntityCodeTax"), RadComboBox).SelectedValue
            tax_bank = TryCast(e.Item.FindControl("rcbTaxBnk"), RadComboBox).SelectedValue
            flex = TryCast(e.Item.FindControl("rcbEntityCodeFlex"), RadComboBox).SelectedValue
            flex_bank = TryCast(e.Item.FindControl("rcbFlexBnk"), RadComboBox).SelectedValue
            premium = TryCast(e.Item.FindControl("rcbEntityCodePremium"), RadComboBox).SelectedValue
            premium_bank = TryCast(e.Item.FindControl("rcbPremiumBnk"), RadComboBox).SelectedValue
            Insert_Update_Delete(AchMethodId, description, active_flag, fees, fees_bank, ee_dd, ee_dd_bank, involuntary, involuntary_bank, other, other_bank, vendor, vendor_bank, tax, tax_bank, flex, flex_bank, premium, premium_bank, mode)
        ElseIf e.CommandName = "Delete" Then
            description = ""
            active_flag = ""
            fees = ""
            fees_bank = ""
            ee_dd = ""
            ee_dd_bank = ""
            involuntary = ""
            involuntary_bank = ""
            other = ""
            other_bank = ""
            vendor = ""
            vendor_bank = ""
            tax = ""
            tax_bank = ""
            flex = ""
            flex_bank = ""
            premium = ""
            premium_bank = ""
            mode = "DELETE"
            Insert_Update_Delete(AchMethodId, description, active_flag, fees, fees_bank, ee_dd, ee_dd_bank, involuntary, involuntary_bank, other, other_bank, vendor, vendor_bank, tax, tax_bank, flex, flex_bank, premium, premium_bank, mode)
        End If

        If e.CommandName = "ShowFilter" Then
            rgAchBanks.AllowFilteringByColumn = True
            ClearFilterExpression(rgAchBanks)
            rgAchBanks.Rebind()
            TryCast(rgAchBanks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgAchBanks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"


        ElseIf e.CommandName = "RemoveFilter" Then
            rgAchBanks.AllowFilteringByColumn = False
            rgAchBanks.Rebind()
            TryCast(rgAchBanks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgAchBanks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAchBanks)
        End If
    End Sub


    Protected Sub rgAchBanks_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAchBanks.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgAchBanks.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgAchBanks.EditIndexes.Count > 0 Or rgAchBanks.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditACHBanks").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteACHBanks").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit ACH Bank: "
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")

            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAchBanks.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbDesc As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDesc"), RadTextBox)
                    rtbDesc.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 12
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 13
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAchBanks.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 12
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 13
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If

        If TypeOf e.Item Is GridCommandItem Then
            Dim commanditem As GridCommandItem = TryCast(e.Item, GridCommandItem)
            Dim InitInsertButton As LinkButton = DirectCast(commanditem.FindControl("lnkAddBtn"), LinkButton)
            If Request("context") = "View" Then
                DirectCast(commanditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(commanditem.FindControl("imgRefresh"), ImageButton).Visible = False
                InitInsertButton.Text = "ACH Bank"
                InitInsertButton.OnClientClick = "return false"
                InitInsertButton.Style.Add("Cursor", "default")
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("invoice_ach_entity_id") Is Nothing Then
                    Dim rcbInsEntityCodeInvoice As RadComboBox = TryCast(e.Item.FindControl("rcbInsEntityCodeInvoice"), RadComboBox)
                    rcbInsEntityCodeInvoice.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("invoice_ach_entity_id")
                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("invoice_bnk_acc_id") Is Nothing Then
                    Dim rcbInvBnk As RadComboBox = TryCast(e.Item.FindControl("rcbInsInvBnk"), RadComboBox)
                    rcbInvBnk.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("invoice_bnk_acc_id")
                Else
                    sdsFeesbankAccntsInvoice.SelectParameters.Add("P_ACH_ENTITY_ID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("invoice_ach_entity_id"))
                    sdsFeesbankAccntsInvoice.DataBind()
                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ee_dd_ach_entity_id") Is Nothing Then
                    Dim rcbEntityCodeEEDD As RadComboBox = TryCast(e.Item.FindControl("rcbEntityCodeEEDD"), RadComboBox)
                    rcbEntityCodeEEDD.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ee_dd_ach_entity_id")
                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ee_dd_bnk_acc_id") Is DBNull.Value Then
                    Dim rcbEEDDBnk As RadComboBox = TryCast(e.Item.FindControl("rcbEEDDBnk"), RadComboBox)
                    rcbEEDDBnk.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ee_dd_bnk_acc_id")
                Else
                    sdsEEDDbankAccnts.SelectParameters.Add("P_EE_DD_ACH_ID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ee_dd_ach_entity_id"))
                    sdsEEDDbankAccnts.DataBind()
                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("invol_ach_entity_id") Is Nothing Then
                    Dim rcbEntityCodeInvoluntary As RadComboBox = TryCast(e.Item.FindControl("rcbEntityCodeInvoluntary"), RadComboBox)
                    rcbEntityCodeInvoluntary.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("invol_ach_entity_id")
                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("invol_bnk_acc_id") Is DBNull.Value Then
                    Dim rcbInvolBnk As RadComboBox = TryCast(e.Item.FindControl("rcbInvolBnk"), RadComboBox)
                    rcbInvolBnk.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("invol_bnk_acc_id")
                Else
                    sdsInvolunatryBank.SelectParameters.Add("P_EE_INVOL_ID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("invol_ach_entity_id"))
                    sdsInvolunatryBank.DataBind()
                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("other_ach_entity_id") Is Nothing Then
                    Dim rcbEntityCodeOther As RadComboBox = TryCast(e.Item.FindControl("rcbEntityCodeOther"), RadComboBox)
                    rcbEntityCodeOther.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("other_ach_entity_id")
                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("other_bnk_acc_id") Is DBNull.Value Then
                    Dim rcbOtherBnk As RadComboBox = TryCast(e.Item.FindControl("rcbOtherBnk"), RadComboBox)
                    rcbOtherBnk.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("other_bnk_acc_id")
                Else
                    sdsOtherbankAccnts.SelectParameters.Add("P_EE_OTHER_ID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("other_ach_entity_id"))
                    sdsOtherbankAccnts.DataBind()
                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("vendor_ach_entity_id") Is Nothing Then
                    Dim rcbEntityCodeVendor As RadComboBox = TryCast(e.Item.FindControl("rcbEntityCodeVendor"), RadComboBox)
                    rcbEntityCodeVendor.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("vendor_ach_entity_id")
                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("vendor_bnk_acc_id") Is DBNull.Value Then
                    Dim rcbVendorBnk As RadComboBox = TryCast(e.Item.FindControl("rcbVendorBnk"), RadComboBox)
                    rcbVendorBnk.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("vendor_bnk_acc_id")
                Else
                    sdsVendorbank.SelectParameters.Add("P_EE_VENDOR_ID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("vendor_ach_entity_id"))
                    sdsVendorbank.DataBind()
                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("tax_ach_entity_id") Is Nothing Then
                    Dim rcbEntityCodeTax As RadComboBox = TryCast(e.Item.FindControl("rcbEntityCodeTax"), RadComboBox)
                    rcbEntityCodeTax.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("tax_ach_entity_id")
                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("tax_bnk_acc_id") Is DBNull.Value Then
                    Dim rcbTaxBnk As RadComboBox = TryCast(e.Item.FindControl("rcbTaxBnk"), RadComboBox)
                    rcbTaxBnk.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("tax_bnk_acc_id")
                Else
                    sdsTaxBank.SelectParameters.Add("P_EE_TAX_ID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("tax_ach_entity_id"))
                    sdsTaxBank.DataBind()
                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("flex_ach_entity_id") Is Nothing Then
                    Dim rcbEntityCodeFlex As RadComboBox = TryCast(e.Item.FindControl("rcbEntityCodeFlex"), RadComboBox)
                    rcbEntityCodeFlex.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("flex_ach_entity_id")
                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("flex_bnk_acc_id") Is DBNull.Value Then
                    Dim rcbFlexBnk As RadComboBox = TryCast(e.Item.FindControl("rcbFlexBnk"), RadComboBox)
                    rcbFlexBnk.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("flex_bnk_acc_id")
                Else
                    sdsFlexBank.SelectParameters.Add("P_EE_FLEX_ID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("flex_ach_entity_id"))
                    sdsFlexBank.DataBind()
                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("premium_ach_entity_id") Is Nothing Then
                    Dim rcbEntityCodePremium As RadComboBox = TryCast(e.Item.FindControl("rcbEntityCodePremium"), RadComboBox)
                    rcbEntityCodePremium.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("premium_ach_entity_id")
                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("premium_bnk_acc_id") Is DBNull.Value Then
                    Dim rcbPremiumBnk As RadComboBox = TryCast(e.Item.FindControl("rcbPremiumBnk"), RadComboBox)
                    rcbPremiumBnk.SelectedValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("premium_bnk_acc_id")
                Else
                    sdsPremiumBank.SelectParameters.Add("P_EE_PREMIUM_ID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("premium_ach_entity_id"))
                    sdsPremiumBank.DataBind()
                End If
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgAchEntities.MasterTableView.GetColumn("ACH_ENTITY_CODE").CurrentFilterValue = "" Then
            rgAchEntities.MasterTableView.GetColumn("ACH_ENTITY_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchEntities.MasterTableView.GetColumn("DESTINATION_NAME").CurrentFilterValue = "" Then
            rgAchEntities.MasterTableView.GetColumn("DESTINATION_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchEntities.MasterTableView.GetColumn("DESTINATION_ROUTING_NUM").CurrentFilterValue = "" Then
            rgAchEntities.MasterTableView.GetColumn("DESTINATION_ROUTING_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchEntities.MasterTableView.GetColumn("ACH_ORIGIN_NAME").CurrentFilterValue = "" Then
            rgAchEntities.MasterTableView.GetColumn("ACH_ORIGIN_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchEntities.MasterTableView.GetColumn("ACH_ORIGIN_ID").CurrentFilterValue = "" Then
            rgAchEntities.MasterTableView.GetColumn("ACH_ORIGIN_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgOriginInfo.MasterTableView.GetColumn("ACH_ORIGIN_NAME").CurrentFilterValue = "" Then
            rgOriginInfo.MasterTableView.GetColumn("ACH_ORIGIN_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgOriginInfo.MasterTableView.GetColumn("ACH_ORIGIN_ID").CurrentFilterValue = "" Then
            rgOriginInfo.MasterTableView.GetColumn("ACH_ORIGIN_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgOriginInfo.MasterTableView.GetColumn("BANK_ACCOUNTS.BNK_ACC_CODE").CurrentFilterValue = "" Then
            rgOriginInfo.MasterTableView.GetColumn("BANK_ACCOUNTS.BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgOriginInfo.MasterTableView.GetColumn("BANK_ACCOUNTS.BNK_ACC_NUM").CurrentFilterValue = "" Then
            rgOriginInfo.MasterTableView.GetColumn("BANK_ACCOUNTS.BNK_ACC_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgOriginInfo.MasterTableView.GetColumn("BANK_ACCOUNTS.DESCRIPTION").CurrentFilterValue = "" Then
            rgOriginInfo.MasterTableView.GetColumn("BANK_ACCOUNTS.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchBanks.MasterTableView.GetColumn("description").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("description").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchBanks.MasterTableView.GetColumn("invoice_ach_entity_code").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("invoice_ach_entity_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchBanks.MasterTableView.GetColumn("invoice_bnk_acc_code").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("invoice_bnk_acc_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchBanks.MasterTableView.GetColumn("ee_dd_ach_entity_code").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("ee_dd_ach_entity_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchBanks.MasterTableView.GetColumn("ee_dd_bnk_acc_code").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("ee_dd_bnk_acc_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchBanks.MasterTableView.GetColumn("invol_bnk_acc_code").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("invol_bnk_acc_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchBanks.MasterTableView.GetColumn("invol_ach_entity_code").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("invol_ach_entity_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchBanks.MasterTableView.GetColumn("other_ach_entity_code").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("other_ach_entity_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchBanks.MasterTableView.GetColumn("other_bnk_acc_code").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("other_bnk_acc_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchBanks.MasterTableView.GetColumn("vendor_ach_entity_code").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("vendor_ach_entity_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchBanks.MasterTableView.GetColumn("vendor_bnk_acc_code").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("vendor_bnk_acc_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchBanks.MasterTableView.GetColumn("tax_ach_entity_code").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("tax_ach_entity_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchBanks.MasterTableView.GetColumn("tax_bnk_acc_code").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("tax_bnk_acc_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAchBanks.MasterTableView.GetColumn("flex_ach_entity_code").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("flex_ach_entity_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchBanks.MasterTableView.GetColumn("flex_bnk_acc_code").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("flex_bnk_acc_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAchBanks.MasterTableView.GetColumn("premium_ach_entity_code").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("premium_ach_entity_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAchBanks.MasterTableView.GetColumn("premium_bnk_acc_code").CurrentFilterValue = "" Then
            rgAchBanks.MasterTableView.GetColumn("premium_bnk_acc_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


    End Sub

    Protected Sub rtsACHSetup_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs)
        If rtsACHSetup.SelectedTab.Text = "ACH Entities" Then
            rgAchEntities.Rebind()
        ElseIf rtsACHSetup.SelectedTab.Text = "ACH Banks" Then
            BindAchBanks()
            rgAchBanks.Rebind()
        End If
    End Sub




    Protected Sub edsACHEntities_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsACHEntities.Inserted
        If e.Exception Is Nothing Then
            AEkey = DirectCast(e.Entity, AdminPayrollModel.ACH_ENTITIES).ACH_ENTITY_ID
        End If
    End Sub

    Protected Sub edsACHEntities_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsACHEntities.Inserting
        If e.Exception Is Nothing Then
            Dim l_ACHEntities = TryCast(e.Entity, AdminPayrollModel.ACH_ENTITIES)
            If l_ACHEntities IsNot Nothing Then
                l_ACHEntities.ACH_ENTITY_CODE = l_ACHEntities.ACH_ENTITY_CODE.Trim.ToUpper
            End If
        End If
    End Sub

    Protected Sub edsACHEntities_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsACHEntities.Selecting
        If rgAchEntities.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgAchEntities, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsACHEntities_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsACHEntities.Updated
        If e.Exception Is Nothing Then
            AEkey = DirectCast(e.Entity, AdminPayrollModel.ACH_ENTITIES).ACH_ENTITY_ID
        End If
    End Sub

    Protected Sub edsOriginInfo_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsOriginInfo.Updated
        If e.Exception Is Nothing Then
            OIkey = DirectCast(e.Entity, AdminPayrollModel.ACH_ORIGIN_INFO).ACH_ORIG_INFO_ID
        End If

    End Sub

    Protected Sub edsACHEntities_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsACHEntities.Updating

        If e.Exception Is Nothing Then
            Dim l_ACHEntities = TryCast(e.Entity, AdminPayrollModel.ACH_ENTITIES)
            If l_ACHEntities IsNot Nothing Then
                l_ACHEntities.ACH_ENTITY_CODE = l_ACHEntities.ACH_ENTITY_CODE.Trim.ToUpper
            End If
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rgAchBanks_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAchBanks.PreRender
        If rtsACHSetup.SelectedTab.Text = "ACH Banks" Then
            If rgAchBanks.AllowFilteringByColumn Then
                TryCast(rgAchBanks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgAchBanks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgAchBanks.AllowFilteringByColumn Then
                TryCast(rgAchBanks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgAchBanks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgAchBanks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rcbInsEntityCodeInvoice_OnSelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        Dim rcbInsInvBnk As RadComboBox = TryCast(TryCast(sender, RadComboBox).NamingContainer.FindControl("rcbInsInvBnk"), RadComboBox)
        If e.Value <> "" Then
            rcbInsInvBnk.Text = ""
            rcbInsInvBnk.Items.Clear()
            rcbInsInvBnk.ClearSelection()
            sdsFeesbankAccntsInvoice.SelectParameters.Add("P_ACH_ENTITY_ID", e.Value)
            rcbInsInvBnk.DataBind()
        End If
        TryCast(TryCast(sender, RadComboBox).NamingContainer.FindControl("rcbInsInvBnk"), RadComboBox).Text = ""
    End Sub


    Protected Sub rcbEntityCodeEEDD_OnSelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        If e.Value <> "" Then
            Dim rcbEEDDBnk As RadComboBox = TryCast(TryCast(sender, RadComboBox).NamingContainer.FindControl("rcbEEDDBnk"), RadComboBox)
            rcbEEDDBnk.Text = ""
            rcbEEDDBnk.Items.Clear()
            rcbEEDDBnk.ClearSelection()
            sdsEEDDbankAccnts.SelectParameters.Add("P_EE_DD_ACH_ID", e.Value)
            rcbEEDDBnk.DataBind()
        End If
    End Sub

    Protected Sub rcbEntityCodeInvoluntary_OnSelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        If e.Value <> "" Then
            Dim rcbInvolBnk As RadComboBox = TryCast(TryCast(sender, RadComboBox).NamingContainer.FindControl("rcbInvolBnk"), RadComboBox)
            rcbInvolBnk.Text = ""
            rcbInvolBnk.Items.Clear()
            rcbInvolBnk.ClearSelection()
            sdsInvolunatryBank.SelectParameters.Add("P_EE_INVOL_ID", e.Value)
            rcbInvolBnk.DataBind()
        End If
    End Sub
    Protected Sub rcbEntityCodeOther_OnSelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        If e.Value <> "" Then
            Dim rcbOtherBnk As RadComboBox = TryCast(TryCast(sender, RadComboBox).NamingContainer.FindControl("rcbOtherBnk"), RadComboBox)
            rcbOtherBnk.Text = ""
            rcbOtherBnk.Items.Clear()
            rcbOtherBnk.ClearSelection()
            sdsOtherbankAccnts.SelectParameters.Add("P_EE_OTHER_ID", e.Value)
            rcbOtherBnk.DataBind()
        End If
    End Sub
    Protected Sub rcbEntityCodeVendor_OnSelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        If e.Value <> "" Then
            Dim rcbVendorBnk As RadComboBox = TryCast(TryCast(sender, RadComboBox).NamingContainer.FindControl("rcbVendorBnk"), RadComboBox)
            rcbVendorBnk.Text = ""
            rcbVendorBnk.Items.Clear()
            rcbVendorBnk.ClearSelection()
            sdsVendorbank.SelectParameters.Add("P_EE_VENDOR_ID", e.Value)
            rcbVendorBnk.DataBind()
        End If
    End Sub
    Protected Sub rcbEntityCodeTax_OnSelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        If e.Value <> "" Then
            Dim rcbTaxBnk As RadComboBox = TryCast(TryCast(sender, RadComboBox).NamingContainer.FindControl("rcbTaxBnk"), RadComboBox)
            rcbTaxBnk.Text = ""
            rcbTaxBnk.Items.Clear()
            rcbTaxBnk.ClearSelection()
            sdsTaxBank.SelectParameters.Add("P_EE_TAX_ID", e.Value)
            rcbTaxBnk.DataBind()
        End If
    End Sub
    Protected Sub rcbEntityCodeFlex_OnSelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        If e.Value <> "" Then
            Dim rcbFlexBnk As RadComboBox = TryCast(TryCast(sender, RadComboBox).NamingContainer.FindControl("rcbFlexBnk"), RadComboBox)
            rcbFlexBnk.Text = ""
            rcbFlexBnk.Items.Clear()
            rcbFlexBnk.ClearSelection()
            sdsFlexBank.SelectParameters.Add("P_EE_FLEX_ID", e.Value)
            rcbFlexBnk.DataBind()
        End If
    End Sub
    Protected Sub rcbEntityCodePremium_OnSelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        If e.Value <> "" Then
            Dim rcbPremiumBnk As RadComboBox = TryCast(TryCast(sender, RadComboBox).NamingContainer.FindControl("rcbPremiumBnk"), RadComboBox)
            rcbPremiumBnk.Text = ""
            rcbPremiumBnk.Items.Clear()
            rcbPremiumBnk.ClearSelection()
            sdsPremiumBank.SelectParameters.Add("P_EE_PREMIUM_ID", e.Value)
            rcbPremiumBnk.DataBind()
        End If
    End Sub
End Class
