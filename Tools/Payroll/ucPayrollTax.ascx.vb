''================================================================================================================================
''================================================================================================================================
' This user control is being called from the following pages:
'' Page Name                           Menu Name                           Created By
'' ------------------           --------------------------------     ------------------------------------------
'' PayrollClientInfo.aspx              Payroll                              Saranya
''================================================================================================================================
''Following code should be added in calling programs :
''
'' Pass CLIENT_PAY_INFO_ID while calling the usercontrol as a hiddenfield(hfPayInfoIdShift)
''
''================================================================================================================================
''
''Modification History:
''
'' Who              When           What
''--------        ---------        -------
''Saranya.K       03-Apr-15         Intial
''prem.k          05-Oct-15         PayrollModel change to PayCostingShiftModel.
''Uma             07-Oct-15         Made Changes for loading usercontrol Ondemand.
''Uma             02-Nov-15         Made changes for filtering. 
''Sddharth        03-Nov-15         In edsClientTaxInfo's orderby changed to case statement.
''Siddharth       12-Nov-15         Master Tax Info fixed the insert, update, delete issue and increase the Tax Id column width.
''                                  And also Tax Ein Type Column width and control width.
''                                  In rgTax while filtering trying to add a new record cleared the filter expresssions-->Implemented
'' Yogesh         08-Mar-16          Modified the alignments in RadDataform.
'' Yogesh         10-May-16         Fixed the alignment issue in dropdowns.
''
'' Saranya. A     22-Aug-16         Fix Employer and Employee column Binding the value .
''
'' Saranya. A     25-Aug-16         Make Tax Rate2(MT) column as a Mandatory.
'' Saranya. A     01-Sep-16         Change Service Level,Active and Name control column as read only for view Payroll Client Info
'' Ramsekar.K     15-Sep-16         Remove Style - background-color.
'' Saranya. A     23-Sep-16         To fix FrozenColumns issue
'' Nandhinidevi   02-Dec-16         Fixed issue with grid height.
'' Nandhinidevi   30-Mar-17         Added County_code column in Tax Grid and also added 944 filer check box column in master tax info dataform.
'' Vignesh B      23-Apr-21         Fixed spelling error for IN-ACTIVE to INACTIVE and EXCEMPT to EXEMPT.
''============================================================================================================================================

Imports Telerik.Web.UI

Partial Class Tools_Payroll_ucPayrollTax
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim l_Tax As String
    Dim EinRef, EftPswd As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsClientTaxInfo.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayCostingShiftModel")
        edsMasterTaxInfo.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayCostingShiftModel")
        sdsPayrollGL.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsStates.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsTaxPaymentFrequencies.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsTaxTypeCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayCostingShiftModel")
        sdsPayrollEmployerGL.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

    End Sub

    Protected Sub edsMasterTaxInfo_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsMasterTaxInfo.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdTax.Value = "", "0", hfPayInfoIdTax.Value)
    End Sub

    Protected Sub rgTax_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTax.ItemCommand

        Dim chkEmployerContrib As CheckBox = DirectCast(e.Item.FindControl("chkEmployerContrib"), CheckBox)
        Dim chkEmployeeContrib As CheckBox = DirectCast(e.Item.FindControl("chkEmployeeContrib"), CheckBox)
        Dim rcbTaxTypeCode As RadComboBox = DirectCast(e.Item.FindControl("rcbTaxTypeCode"), RadComboBox)
        If e.CommandName = "PerformInsert" Then
            edsClientTaxInfo.InsertParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(chkEmployerContrib.Checked, "Y", "N")
            edsClientTaxInfo.InsertParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(chkEmployeeContrib.Checked, "Y", "N")
            edsClientTaxInfo.InsertParameters("TAX_TYP_ID").DefaultValue = rcbTaxTypeCode.SelectedValue
        ElseIf e.CommandName = "Update" Then
            edsClientTaxInfo.UpdateParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(chkEmployerContrib.Checked, "Y", "N")
            edsClientTaxInfo.UpdateParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(chkEmployeeContrib.Checked, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgTax.AllowFilteringByColumn = True
            TryCast(rgTax.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTaxFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTax.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTaxFilter"), LinkButton).CommandName = "RemoveFilter"
            rgTax.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTax.AllowFilteringByColumn = False
            TaxClearFilter(rgTax)
            TryCast(rgTax.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTaxFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTax.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTaxFilter"), LinkButton).CommandName = "ShowFilter"
            rgTax.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            TaxClearFilter(rgTax)
            rgTax.Rebind()
            rgTax.AllowFilteringByColumn = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Tax = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLIENT_TAX_INFO_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Tax = ""
        End If

        If e.CommandName = "PerformInsert" Then
            edsClientTaxInfo.InsertParameters("MASTER_TAX_ID").DefaultValue = TryCast(e.Item.FindControl("rcbErMasterTaxes"), RadComboBox).SelectedValue
            edsClientTaxInfo.InsertParameters("EE_MASTER_TAX_ID").DefaultValue = TryCast(e.Item.FindControl("rcbEeMasterTaxes"), RadComboBox).SelectedValue
        ElseIf e.CommandName = "Update" Then
            edsClientTaxInfo.UpdateParameters("MASTER_TAX_ID").DefaultValue = TryCast(e.Item.FindControl("rcbErMasterTax"), RadComboBox).SelectedValue
            edsClientTaxInfo.UpdateParameters("EE_MASTER_TAX_ID").DefaultValue = TryCast(e.Item.FindControl("rcbEeMasterTax"), RadComboBox).SelectedValue
        End If

        If e.CommandName = "InitInsert" Then
            TaxClearFilter(rgTax)
            rgTax.AllowFilteringByColumn = False
            rgTax.Rebind()
        End If

        If e.CommandName = "Update" Then
            EinRef = TryCast(e.Item.FindControl("rtbEinRef"), RadTextBox).Text
            EftPswd = TryCast(e.Item.FindControl("rtbEft"), RadTextBox).Text
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgTax.ClientSettings.Scrolling.FrozenColumnsCount = 3
            rgTax.ClientSettings.Scrolling.ScrollLeft = True
        End If
    End Sub

    Protected Sub TaxClearFilter(ByVal filtergrid As RadGrid)
        For Each FlxCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf FlxCol Is GridTemplateColumn Then
                Dim FlxClumn As GridTemplateColumn = TryCast(FlxCol, GridTemplateColumn)
                FlxClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgTax_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTax.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgTax.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgTax.EditIndexes.Count > 0 Or rgTax.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("TaxEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("TaxDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                rgTax.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmditem.FindControl("lnkTaxCmdItmTxt"), LinkButton).Text = "Edit Tax Type : " + DataBinder.Eval(e.Item.DataItem, "TAX_TYPE_CODES.TAX_TYP_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTaxFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTaxClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTaxCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkTaxCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                rgTax.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkTaxCmdItmTxt"), LinkButton)
                DirectCast(cmditem.FindControl("lnkTaxFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTaxClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkTaxCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkTaxCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTax.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("PAYROLL_STATES.STATE_CODE").FindControl("rcbTaxState"), RadComboBox).Focus()
            TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 223
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 224
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTax.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 223
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 224
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

    End Sub

    Public Sub BindViewPages(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkTaxCmdItmTxt As LinkButton = DirectCast(cmdItem.FindControl("lnkTaxCmdItmTxt"), LinkButton)
        lnkTaxCmdItmTxt.Text = heading
        lnkTaxCmdItmTxt.OnClientClick = "return false"
        lnkTaxCmdItmTxt.Style.Add("Cursor", "default")
        GridName.MasterTableView.Columns.FindByUniqueName("TaxEditColumn").Visible = False
        GridName.MasterTableView.Columns.FindByUniqueName("TaxDeleteColumn").Visible = False
    End Sub

    Protected Sub rgTax_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTax.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTax_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTax.ItemInserted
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

    Protected Sub rgTax_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTax.ItemUpdated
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

    Protected Sub edsClientTaxInfo_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientTaxInfo.Inserted
        If e.Exception Is Nothing Then
            l_Tax = TryCast(e.Entity, PayCostingShiftModel.CLIENT_TAX_INFO).CLIENT_TAX_INFO_ID
        End If
    End Sub

    Protected Sub edsClientTaxInfo_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientTaxInfo.Inserting
        If e.Exception Is Nothing Then
            TryCast(e.Entity, PayCostingShiftModel.CLIENT_TAX_INFO).EIN_REFERENNCE = TryCast(rgTax.MasterTableView.GetInsertItem().FindControl("rtbEinRef"), RadTextBox).Text.ToUpper
            TryCast(e.Entity, PayCostingShiftModel.CLIENT_TAX_INFO).EFT_PASSWORD = TryCast(rgTax.MasterTableView.GetInsertItem().FindControl("rtbEft"), RadTextBox).Text.ToUpper
        End If
    End Sub

    Protected Sub edsClientTaxInfo_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientTaxInfo.Updating
        If e.Exception Is Nothing Then
            TryCast(e.Entity, PayCostingShiftModel.CLIENT_TAX_INFO).EIN_REFERENNCE = EinRef.ToUpper
            TryCast(e.Entity, PayCostingShiftModel.CLIENT_TAX_INFO).EFT_PASSWORD = EftPswd.ToUpper
        End If
    End Sub

    Protected Sub edsClientTaxInfo_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientTaxInfo.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgTax.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgTax, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdTax.Value = "", "0", hfPayInfoIdTax.Value)
    End Sub

    Protected Sub edsClientTaxInfo_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientTaxInfo.Updated
        If e.Exception Is Nothing Then
            l_Tax = TryCast(e.Entity, PayCostingShiftModel.CLIENT_TAX_INFO).CLIENT_TAX_INFO_ID
        End If
    End Sub

    Protected Sub rgTax_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTax.PreRender
        If rgTax.AllowFilteringByColumn Then
            TryCast(rgTax.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTaxFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTax.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTaxFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTax.AllowFilteringByColumn Then
            TryCast(rgTax.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTaxFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTax.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTaxFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTax.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTaxClearFilter"), LinkButton).Visible = False
        End If

        If l_Tax = "" Then
            If rgTax.MasterTableView.Items.Count <> 0 And rgTax.MasterTableView.IsItemInserted <> True Then
                If rgTax.SelectedIndexes.Count = 0 And rgTax.EditIndexes.Count = 0 Then
                    rgTax.SelectedIndexes.Add(0)
                    rgTax.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgTax.MasterTableView.FindItemByKeyValue("CLIENT_TAX_INFO_ID", Convert.ToInt32(l_Tax)) IsNot Nothing Then
                rgTax.MasterTableView.FindItemByKeyValue("CLIENT_TAX_INFO_ID", Convert.ToInt32(l_Tax)).Selected = True
            End If
        End If

        If rgTax.MasterTableView.IsItemInserted Or rgTax.EditIndexes.Count = 1 Then
            rgTax.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgTax.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If Request("Context") = "View" Then
            BindViewPages(rgTax, "Tax")
        End If
    End Sub

    Protected Sub rdfMasterTax_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfMasterTax.ItemCommand

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbActive As CheckBox = DirectCast(e.DataFormItem.FindControl("cbActive"), CheckBox)
            edsMasterTaxInfo.InsertParameters("COMPANY_STATUS_FLAG").DefaultValue = IIf(cbActive.Checked, "A", "I")
            edsMasterTaxInfo.UpdateParameters("COMPANY_STATUS_FLAG").DefaultValue = IIf(cbActive.Checked, "A", "I")

            Dim cb944filerFlag As CheckBox = DirectCast(e.DataFormItem.FindControl("cb944filerFlag"), CheckBox)
            edsMasterTaxInfo.InsertParameters("FILER_944").DefaultValue = IIf(cb944filerFlag.Checked, "Y", "N")
            edsMasterTaxInfo.UpdateParameters("FILER_944").DefaultValue = IIf(cb944filerFlag.Checked, "Y", "N")
        End If
    End Sub

    Protected Sub rdfMasterTax_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfMasterTax.ItemCreated
        If Request("Context") = "View" Then
            If TypeOf e.Item Is RadDataFormEmptyDataItem Then
                Dim emptyitem As RadDataFormEmptyDataItem = DirectCast(e.Item, RadDataFormEmptyDataItem)
                TryCast(emptyitem.FindControl("imgAdd"), ImageButton).Visible = False
                TryCast(emptyitem.FindControl("rdpStartDate"), RadDatePicker).DateInput.ReadOnly = True
                TryCast(emptyitem.FindControl("rdpStartDate"), RadDatePicker).DatePopupButton.Visible = False
                TryCast(emptyitem.FindControl("rdpTermDate"), RadDatePicker).DateInput.ReadOnly = True
                TryCast(emptyitem.FindControl("rdpTermDate"), RadDatePicker).DatePopupButton.Visible = False
                TryCast(emptyitem.FindControl("rcbServicelvl"), RadComboBox).Enabled = False
                TryCast(emptyitem.FindControl("cbActive"), CheckBox).Enabled = False
                TryCast(emptyitem.FindControl("cb944filerFlag"), CheckBox).Enabled = False
                TryCast(emptyitem.FindControl("rtbControl"), RadTextBox).ReadOnly = True
            End If

            If TypeOf e.Item Is RadDataFormEditableItem Then
                Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)
                TryCast(edititem.FindControl("rbUpdate"), RadButton).Visible = False
                TryCast(edititem.FindControl("rbCancel"), RadButton).Visible = False
                TryCast(edititem.FindControl("rbDelete"), RadButton).Visible = False
                TryCast(edititem.FindControl("rdpStartDate"), RadDatePicker).DateInput.ReadOnly = True
                TryCast(edititem.FindControl("rdpStartDate"), RadDatePicker).DatePopupButton.Visible = False
                TryCast(edititem.FindControl("rdpTermDate"), RadDatePicker).DateInput.ReadOnly = True
                TryCast(edititem.FindControl("rdpTermDate"), RadDatePicker).DatePopupButton.Visible = False
                TryCast(edititem.FindControl("rcbServicelvl"), RadComboBox).Enabled = False
                TryCast(edititem.FindControl("cbActive"), CheckBox).Enabled = False
                TryCast(edititem.FindControl("cb944filerFlag"), CheckBox).Enabled = False
                TryCast(edititem.FindControl("rtbControl"), RadTextBox).ReadOnly = True
            End If
        End If

        If TypeOf e.Item Is RadDataFormEditableItem Then
            Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)
            TryCast(edititem.FindControl("rdpStartDate"), RadDatePicker).Focus()
            If TryCast(edititem.FindControl("rbDelete"), RadButton) IsNot Nothing Then
                TryCast(edititem.FindControl("rbDelete"), RadButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is RadDataFormInsertItem Then
            Dim edititem As RadDataFormInsertItem = DirectCast(e.Item, RadDataFormInsertItem)
            TryCast(edititem.FindControl("rdpStartDate"), RadDatePicker).Focus()
            TryCast(edititem.FindControl("rbCancel"), RadButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

    End Sub

    Protected Sub rdfMasterTax_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfMasterTax.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rdfMasterTax_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfMasterTax.ItemInserted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rdfMasterTax_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfMasterTax.ItemUpdated
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rdfMasterTax_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfMasterTax.PreRender
        If rdfMasterTax.Items.Count > 0 Then
            rdfMasterTax.Items(0).FireCommandEvent("Edit", "")
            rdfMasterTax.Rebind()
        End If
    End Sub

    Protected Sub edsTaxTypeCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTaxTypeCodes.Selecting
        Dim rcbTaxState As RadComboBox = TryCast(rgTax.MasterTableView.GetItems(GridItemType.EditItem)(0).FindControl("rcbTaxState"), RadComboBox)

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "NOT EXISTS(SELECT 1 FROM client_tax_info AS cti WHERE cti.client_pay_info_id = " & If(hfPayInfoIdTax.Value Is Nothing, "0", hfPayInfoIdTax.Value) & " AND it.tax_typ_id = cti.tax_typ_id AND cti.payroll_state_id = " & If(hfTaxID.Value = "", "NULL", hfTaxID.Value) & " AND it.tax_authority <> 'LOCAL' )"
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgTax.MasterTableView.GetColumn("PAYROLL_STATES.STATE_CODE").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("PAYROLL_STATES.STATE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("TAX_TYPE_CODES.TAX_TYP_CODE").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("TAX_TYPE_CODES.TAX_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("COUNTY_CODE").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("COUNTY_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("LOCAL_STE_CODE").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("LOCAL_STE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("EMPLOYER_CONTRIB_FLAG").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("EMPLOYER_CONTRIB_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("MASTER_TAX_CODES1.TAX_CODE").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("MASTER_TAX_CODES1.TAX_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("EMPLOYEE_CONTRIB_FLAG").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("EMPLOYEE_CONTRIB_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("MASTER_TAX_CODES.TAX_CODE").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("MASTER_TAX_CODES.TAX_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("TAX_PAYMENT_FREQUENCIES.TAX_PAY_FREQ_CODE").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("TAX_PAYMENT_FREQUENCIES.TAX_PAY_FREQ_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("TAX_EIN_NO").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("TAX_EIN_NO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("TAX_RATE").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("TAX_RATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgTax.MasterTableView.GetColumn("TAX_RATE_FOR_MASTER_TAX").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("TAX_RATE_FOR_MASTER_TAX").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgTax.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgTax.MasterTableView.GetColumn("COMPANY_TAX_STATUS").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("COMPANY_TAX_STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("TAX_EIN_TYPE").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("TAX_EIN_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("EIN_REFERENNCE").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("EIN_REFERENNCE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("EFT_PASSWORD").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("EFT_PASSWORD").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("PAYMENT_METHOD").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("PAYMENT_METHOD").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("CLIENT_PAYROLL_GL1.GL_NUMBER").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("CLIENT_PAYROLL_GL1.GL_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("CLIENT_PAYROLL_GL1.DESCRIPTION").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("CLIENT_PAYROLL_GL1.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.GL_NUMBER").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.GL_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.DESCRIPTION").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTax.MasterTableView.GetColumn("TAX_PAYMENT_FREQUENCIES.DESCRIPTION").CurrentFilterValue = "" Then
            rgTax.MasterTableView.GetColumn("TAX_PAYMENT_FREQUENCIES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If



    End Sub

    Protected Sub rcbTaxState_OnSelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        Dim rcbTaxState As RadComboBox = TryCast(sender, RadComboBox)
        Dim rcbTaxTypeCode As RadComboBox = TryCast(rcbTaxState.NamingContainer.FindControl("rcbTaxTypeCode"), RadComboBox)
        hfTaxID.Value = rcbTaxState.SelectedValue
        rcbTaxTypeCode.DataBind()
    End Sub
End Class
