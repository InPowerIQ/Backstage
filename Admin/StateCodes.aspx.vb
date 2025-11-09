'' Purpose : To add Admin/StateCodes

''      Who                 When           What  
''   ----------          -----------      -------
''  Umamaheshwari         26-06-2015      Initial
''  Ramsekar              18-Sep-2015     Combobox Changes and Enterkey Restriction.    
''  Anandhi               06-Oct-2015     Changed Model Name to increase Performance
''
'' Malathy              08-Jun-2016      Revisit
'' Suganya R              25-Feb-2020      Added ACA Reporting? Column
''=======================================================================
''Entity Used
'' AdminPayrollModel   - EntityModel Name
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_StateCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim SCkey, PMkey, AVkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsPayrollStates.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollModel")
        edsParameters.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollModel")
        edsStateparamValues.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollModel")
        edsTaxAuthEntparam.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollModel")

        hfSaveChanges.Value = ""
    End Sub

    Protected Sub rgStateCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgStateCodes.ItemCommand
        
        If e.CommandName = "InitInsert" Then
            rgStateCodes.AllowFilteringByColumn = False
            ClearFilterExpression(rgStateCodes)
            rgStateCodes.MasterTableView.ClearSelectedItems()
            rgParameters.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                SCkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PAYROLL_STATE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            SCkey = ""
        End If

        If e.CommandName = "RowClick" Then
            SCkey = ""
            rgParameters.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChanges.Value = "yes"
            rgStateCodes.ClientSettings.Selecting.AllowRowSelect = False
            rgStateCodes.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgStateCodes.ClientSettings.Selecting.AllowRowSelect = True
            rgStateCodes.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgStateCodes.ClientSettings.Selecting.AllowRowSelect = True
            rgStateCodes.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkIncTaxFlag As CheckBox = DirectCast(e.Item.FindControl("chkIncTaxFlag"), CheckBox)
            Dim chkUnempTaxFlag As CheckBox = DirectCast(e.Item.FindControl("chkUnempTaxFlag"), CheckBox)
            Dim chkDisablTaxFlag As CheckBox = DirectCast(e.Item.FindControl("chkDisablTaxFlag"), CheckBox)
            Dim chkWorkCompTaxFlag As CheckBox = DirectCast(e.Item.FindControl("chkWorkCompTaxFlag"), CheckBox)
            Dim chkMunicipTaxFlag As CheckBox = DirectCast(e.Item.FindControl("chkMunicipTaxFlag"), CheckBox)
            Dim chkSchoolTaxFlag As CheckBox = DirectCast(e.Item.FindControl("chkSchoolTaxFlag"), CheckBox)
            Dim chk125SitTaxFlag As CheckBox = DirectCast(e.Item.FindControl("chk125SitTaxFlag"), CheckBox)
            Dim chk125SuiTaxFlag As CheckBox = DirectCast(e.Item.FindControl("chk125SuiTaxFlag"), CheckBox)
            Dim chk125SdiTaxFlag As CheckBox = DirectCast(e.Item.FindControl("chk125SdiTaxFlag"), CheckBox)
            Dim chk125LocalTaxFlag As CheckBox = DirectCast(e.Item.FindControl("chk125LocalTaxFlag"), CheckBox)
            Dim chkSavSitTaxFlag As CheckBox = DirectCast(e.Item.FindControl("chkSavSitTaxFlag"), CheckBox)
            Dim chkSavSuiTaxFlag As CheckBox = DirectCast(e.Item.FindControl("chkSavSuiTaxFlag"), CheckBox)
            Dim chkSavSdiTaxFlag As CheckBox = DirectCast(e.Item.FindControl("chkSavSdiTaxFlag"), CheckBox)
            Dim chkSavLocalTaxFlag As CheckBox = DirectCast(e.Item.FindControl("chkSavLocalTaxFlag"), CheckBox)
            Dim chkAcaRepFlag As CheckBox = DirectCast(e.Item.FindControl("chkAcaRepFlag"), CheckBox)

            If e.CommandName = "PerformInsert" Then
                edsPayrollStates.InsertParameters("INCOME_TAX_FLAG").DefaultValue = IIf(chkIncTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.InsertParameters("UNEMPLOYMENT_TAX_FLAG").DefaultValue = IIf(chkUnempTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.InsertParameters("DISABILITY_TAX_FLAG").DefaultValue = IIf(chkDisablTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.InsertParameters("WORKERS_COMP_TAX").DefaultValue = IIf(chkWorkCompTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.InsertParameters("MUNICIPAL_TAX_FLAG").DefaultValue = IIf(chkMunicipTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.InsertParameters("SCHOOL_TAX_FLAG").DefaultValue = IIf(chkSchoolTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.InsertParameters("PRE_TAX_125_SIT").DefaultValue = IIf(chk125SitTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.InsertParameters("PRE_TAX_125_SUI").DefaultValue = IIf(chk125SuiTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.InsertParameters("PRE_TAX_125_SDI").DefaultValue = IIf(chk125SdiTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.InsertParameters("PRE_TAX_125_LOCAL").DefaultValue = IIf(chk125LocalTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.InsertParameters("PRE_TAX_SAV_SIT").DefaultValue = IIf(chkSavSitTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.InsertParameters("PRE_TAX_SAV_SUI").DefaultValue = IIf(chkSavSuiTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.InsertParameters("PRE_TAX_SAV_SDI").DefaultValue = IIf(chkSavSdiTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.InsertParameters("PRE_TAX_SAV_LOCAL").DefaultValue = IIf(chkSavLocalTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.InsertParameters("ACA_REP_REQ_FLAG").DefaultValue = IIf(chkAcaRepFlag.Checked = True, "Y", "N")

            ElseIf e.CommandName = "Update" Then
                edsPayrollStates.UpdateParameters("INCOME_TAX_FLAG").DefaultValue = IIf(chkIncTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.UpdateParameters("UNEMPLOYMENT_TAX_FLAG").DefaultValue = IIf(chkUnempTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.UpdateParameters("DISABILITY_TAX_FLAG").DefaultValue = IIf(chkDisablTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.UpdateParameters("WORKERS_COMP_TAX").DefaultValue = IIf(chkWorkCompTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.UpdateParameters("MUNICIPAL_TAX_FLAG").DefaultValue = IIf(chkMunicipTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.UpdateParameters("SCHOOL_TAX_FLAG").DefaultValue = IIf(chkSchoolTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.UpdateParameters("PRE_TAX_125_SIT").DefaultValue = IIf(chk125SitTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.UpdateParameters("PRE_TAX_125_SUI").DefaultValue = IIf(chk125SuiTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.UpdateParameters("PRE_TAX_125_SDI").DefaultValue = IIf(chk125SdiTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.UpdateParameters("PRE_TAX_125_LOCAL").DefaultValue = IIf(chk125LocalTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.UpdateParameters("PRE_TAX_SAV_SIT").DefaultValue = IIf(chkSavSitTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.UpdateParameters("PRE_TAX_SAV_SUI").DefaultValue = IIf(chkSavSuiTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.UpdateParameters("PRE_TAX_SAV_SDI").DefaultValue = IIf(chkSavSdiTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.UpdateParameters("PRE_TAX_SAV_LOCAL").DefaultValue = IIf(chkSavLocalTaxFlag.Checked = True, "Y", "N")
                edsPayrollStates.UpdateParameters("ACA_REP_REQ_FLAG").DefaultValue = IIf(chkAcaRepFlag.Checked = True, "Y", "N")
            End If
        End If

        'To hide & show Filter
        Dim cmdItem As GridCommandItem = DirectCast(rgStateCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgStateCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgStateCodes)
            rgStateCodes.Rebind()
            TryCast(rgStateCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgStateCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgStateCodes.AllowFilteringByColumn = False
            rgStateCodes.Rebind()
            TryCast(rgStateCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgStateCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgStateCodes)
        End If
    End Sub

    Protected Sub rgStateCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgStateCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgStateCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgStateCodes.EditIndexes.Count > 0 Or rgStateCodes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditStateCodes").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteStateCodes").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddProviderTitle"), LinkButton)
                lnkinsBtn.Text = "Edit State Code : " + DataBinder.Eval(e.Item.DataItem, "STATE_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddProviderTitle"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgStateCodes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem("STATE_CODE").FindControl("rtbStateCode"), RadTextBox).Focus()
                    TryCast(edititem("STATE_NUMBER").FindControl("rtbStateNum"), RadTextBox).Text = "00"
                    TryCast(edititem("SUTA_TAX_LIMIT").FindControl("rntbSuta"), RadNumericTextBox).Text = "0.00"
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 20
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 21
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgStateCodes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 20
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 21
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgStateCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgStateCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgStateCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgStateCodes.ItemInserted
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

    Protected Sub rgStateCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgStateCodes.ItemUpdated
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

    Protected Sub rgStateCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgStateCodes.PreRender

        If SCkey = "" Then
            If rgStateCodes.MasterTableView.Items.Count <> 0 And rgStateCodes.SelectedItems.Count = 0 And Not rgStateCodes.MasterTableView.IsItemInserted And rgStateCodes.EditIndexes.Count = 0 Then
                rgStateCodes.SelectedIndexes.Add(0)
                rgStateCodes.Items(0).Selected = True
                rgStateCodes.Items(0).FireCommandEvent("RowClick", "")
                rgParameters.Rebind()
            End If
        Else
            If rgStateCodes.MasterTableView.FindItemByKeyValue("PAYROLL_STATE_ID", Convert.ToInt32(SCkey)) IsNot Nothing Then
                rgStateCodes.MasterTableView.FindItemByKeyValue("PAYROLL_STATE_ID", Convert.ToInt32(SCkey)).Selected = True
                rgStateCodes.MasterTableView.FindItemByKeyValue("PAYROLL_STATE_ID", Convert.ToInt32(SCkey)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgStateCodes.MasterTableView.Items.Count = 0 Then
            rgParameters.Rebind()
        End If

        If rgStateCodes.EditIndexes.Count = 1 Or rgStateCodes.MasterTableView.IsItemInserted Then
            rgStateCodes.ClientSettings.Selecting.AllowRowSelect = False
            rgStateCodes.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgStateCodes.AllowFilteringByColumn Then
                TryCast(rgStateCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgStateCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgStateCodes.AllowFilteringByColumn Then
                TryCast(rgStateCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgStateCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgStateCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgStateCodes.MasterTableView.GetColumn("STATE_CODE").CurrentFilterValue = "" Then
            rgStateCodes.MasterTableView.GetColumn("STATE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStateCodes.MasterTableView.GetColumn("STATE_NUMBER").CurrentFilterValue = "" Then
            rgStateCodes.MasterTableView.GetColumn("STATE_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStateCodes.MasterTableView.GetColumn("STATE_NAME").CurrentFilterValue = "" Then
            rgStateCodes.MasterTableView.GetColumn("STATE_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStateCodes.MasterTableView.GetColumn("SUTA_TAX_LIMIT").CurrentFilterValue = "" Then
            rgStateCodes.MasterTableView.GetColumn("SUTA_TAX_LIMIT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgStateCodes.MasterTableView.GetColumn("SUPP_CALC_METHOD").CurrentFilterValue = "" Then
            rgStateCodes.MasterTableView.GetColumn("SUPP_CALC_METHOD").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgParameters.MasterTableView.GetColumn("TAX_AUTHORITIES.TAX_AUTH_CODE").CurrentFilterValue = "" Then
            rgParameters.MasterTableView.GetColumn("TAX_AUTHORITIES.TAX_AUTH_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgParameters.MasterTableView.GetColumn("DISPLAY_ORDER").CurrentFilterValue = "" Then
            rgParameters.MasterTableView.GetColumn("DISPLAY_ORDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgParameters.MasterTableView.GetColumn("PARAM_NAME").CurrentFilterValue = "" Then
            rgParameters.MasterTableView.GetColumn("PARAM_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgParameters.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgParameters.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgParameters.MasterTableView.GetColumn("VALUE_DATA_TYPE").CurrentFilterValue = "" Then
            rgParameters.MasterTableView.GetColumn("VALUE_DATA_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAllowableValues.MasterTableView.GetColumn("STATE_PARAM_VALUE").CurrentFilterValue = "" Then
            rgAllowableValues.MasterTableView.GetColumn("STATE_PARAM_VALUE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAllowableValues.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgAllowableValues.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsParameters_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsParameters.Inserted
        If e.Exception Is Nothing Then
            PMkey = DirectCast(e.Entity, AdminPayrollModel.STATE_LOCAL_PARAMETERS).STATE_PARAM_ID
        End If
    End Sub

    Protected Sub edsParameters_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsParameters.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgParameters.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgParameters, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.PAYROLL_STATE_ID=" & If(rgStateCodes.SelectedValue Is Nothing, "0", rgStateCodes.SelectedValue)
    End Sub

    Protected Sub rgParameters_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgParameters.ItemCommand

        If e.CommandName = "RowClick" Then
            AVkey = ""
            rgAllowableValues.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgParameters.AllowFilteringByColumn = False
            ClearFilterExpression(rgParameters)
            rgParameters.MasterTableView.ClearSelectedItems()
            rgAllowableValues.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PMkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("STATE_PARAM_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PMkey = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChanges.Value = "yes"
            rgParameters.ClientSettings.Selecting.AllowRowSelect = False
            rgParameters.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgParameters.ClientSettings.Selecting.AllowRowSelect = True
            rgParameters.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgParameters.ClientSettings.Selecting.AllowRowSelect = True
            rgParameters.ClientSettings.EnablePostBackOnRowClick = True
        End If

        'To hide & show Filter
        Dim cmdItem As GridCommandItem = DirectCast(rgParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgParameters.AllowFilteringByColumn = True
            ClearFilterExpression(rgParameters)
            rgParameters.Rebind()
            TryCast(rgParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgParameters.AllowFilteringByColumn = False
            rgParameters.Rebind()
            TryCast(rgParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgParameters)
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkShwInChkStubFlag As CheckBox = DirectCast(e.Item.FindControl("chkShwInChkStubFlag"), CheckBox)
            Dim chkAlwValEditFlag As CheckBox = DirectCast(e.Item.FindControl("chkAlwValEditFlag"), CheckBox)
            If e.CommandName = "PerformInsert" Then
                edsParameters.InsertParameters("SHOW_IN_CHECKSTUB").DefaultValue = IIf(chkShwInChkStubFlag.Checked = True, "Y", "N")
                edsParameters.InsertParameters("ALLOW_VALUE_EDIT").DefaultValue = IIf(chkAlwValEditFlag.Checked = True, "Y", "N")
            ElseIf e.CommandName = "Update" Then
                edsParameters.UpdateParameters("SHOW_IN_CHECKSTUB").DefaultValue = IIf(chkShwInChkStubFlag.Checked = True, "Y", "N")
                edsParameters.UpdateParameters("ALLOW_VALUE_EDIT").DefaultValue = IIf(chkAlwValEditFlag.Checked = True, "Y", "N")
            End If
        End If
    End Sub

    Protected Sub edsStateparamValues_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsStateparamValues.Inserted
        If e.Exception Is Nothing Then
            AVkey = DirectCast(e.Entity, AdminPayrollModel.STATE_PARAM_VALUES).STATE_PARAM_VALUE_ID
        End If
    End Sub

    Protected Sub edsStateparamValues_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsStateparamValues.Updated
        If e.Exception Is Nothing Then
            AVkey = DirectCast(e.Entity, AdminPayrollModel.STATE_PARAM_VALUES).STATE_PARAM_VALUE_ID
        End If

    End Sub

    Protected Sub edsStateparamValues_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsStateparamValues.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgAllowableValues.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgAllowableValues, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.STATE_PARAM_ID=" & If(rgParameters.SelectedValue Is Nothing, "0", rgParameters.SelectedValue)
    End Sub

    Protected Sub rgParameters_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgParameters.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgParameters.EditIndexes.Count > 0 Or rgParameters.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditParameter").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteParams").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddProviderTitle"), LinkButton)
                lnkinsBtn.Text = "Edit Tax Authority : " + DataBinder.Eval(e.Item.DataItem, "TAX_AUTHORITIES.TAX_AUTH_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddProviderTitle"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgParameters.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem("TAX_AUTHORITIES.TAX_AUTH_CODE").FindControl("rcbTaxAuthCode"), RadComboBox).Focus()
                    TryCast(edititem("DISPLAY_ORDER").FindControl("rntbDispOrder"), RadNumericTextBox).Text = "0"
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 8
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 9
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgParameters.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem("TAX_AUTHORITIES.TAX_AUTH_CODE").FindControl("rcbTaxAuthCode"), RadComboBox).Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 8
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 9
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridEditableItem Then
                If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                    If Not DirectCast(e.Item.DataItem, AdminPayrollModel.STATE_LOCAL_PARAMETERS).TAX_AUTHORITIES.TAX_AUTH_CODE Is Nothing Then
                        Dim rcbTaxAuthCode As RadComboBox = TryCast(e.Item.FindControl("rcbTaxAuthCode"), RadComboBox)
                        Dim INandOutEarning As New RadComboBoxItem()
                        INandOutEarning.Value = DirectCast(e.Item.DataItem, AdminPayrollModel.STATE_LOCAL_PARAMETERS).TAX_AUTHORITIES.TAX_AUTH_ID
                        INandOutEarning.Text = DirectCast(e.Item.DataItem, AdminPayrollModel.STATE_LOCAL_PARAMETERS).TAX_AUTHORITIES.TAX_AUTH_CODE
                        INandOutEarning.Selected = True
                        rcbTaxAuthCode.Items.Add(INandOutEarning)
                    End If
                End If
            End If
        End If
    End Sub

    Protected Sub rgParameters_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgParameters.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgParameters_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgParameters.ItemInserted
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

    Protected Sub rgParameters_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgParameters.ItemUpdated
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

    Protected Sub rgParameters_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgParameters.PreRender

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgParameters.AllowFilteringByColumn Then
                TryCast(rgParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgParameters.AllowFilteringByColumn Then
                TryCast(rgParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        If PMkey = "" Then
            If rgParameters.MasterTableView.Items.Count <> 0 And rgParameters.SelectedItems.Count = 0 And Not rgParameters.MasterTableView.IsItemInserted And rgParameters.EditIndexes.Count = 0 Then
                rgParameters.SelectedIndexes.Add(0)
                rgParameters.Items(0).Selected = True
                rgParameters.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgParameters.MasterTableView.FindItemByKeyValue("STATE_PARAM_ID", Convert.ToInt32(PMkey)) IsNot Nothing Then
                rgParameters.MasterTableView.FindItemByKeyValue("STATE_PARAM_ID", Convert.ToInt32(PMkey)).Selected = True
                rgParameters.MasterTableView.FindItemByKeyValue("STATE_PARAM_ID", Convert.ToInt32(PMkey)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgParameters.MasterTableView.Items.Count = 0 Then
            rgAllowableValues.Rebind()
        End If

        If rgParameters.EditIndexes.Count = 1 Or rgParameters.MasterTableView.IsItemInserted Then
            rgParameters.ClientSettings.Selecting.AllowRowSelect = False
            rgParameters.ClientSettings.EnablePostBackOnRowClick = False
        End If
    End Sub

    Protected Sub rgAllowableValues_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAllowableValues.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                AVkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("STATE_PARAM_VALUE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            AVkey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgAllowableValues.AllowFilteringByColumn = False
            ClearFilterExpression(rgAllowableValues)
            rgAllowableValues.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChanges.Value = "yes"
            rgAllowableValues.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAllowableValues.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkDefValFlag As CheckBox = DirectCast(e.Item.FindControl("chkDefValFlag"), CheckBox)
            If e.CommandName = "PerformInsert" Then
                edsStateparamValues.InsertParameters("DEFAULT_VALUE_FLAG").DefaultValue = IIf(chkDefValFlag.Checked = True, "Y", "N")
            ElseIf e.CommandName = "Update" Then
                edsStateparamValues.UpdateParameters("DEFAULT_VALUE_FLAG").DefaultValue = IIf(chkDefValFlag.Checked = True, "Y", "N")
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgAllowableValues.AllowFilteringByColumn = True
            ClearFilterExpression(rgAllowableValues)
            rgAllowableValues.Rebind()
            TryCast(rgAllowableValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgAllowableValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAllowableValues.AllowFilteringByColumn = False
            rgAllowableValues.Rebind()
            TryCast(rgAllowableValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgAllowableValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAllowableValues)
        End If
    End Sub

    Protected Sub rgAllowableValues_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAllowableValues.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgAllowableValues.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgAllowableValues.EditIndexes.Count > 0 Or rgAllowableValues.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditAllowdValues").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteAllowedValues").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddProviderTitle As LinkButton = DirectCast(cmdItem.FindControl("lnkAddProviderTitle"), LinkButton)
                lnkAddProviderTitle.Text = "Edit State Param Value : " + DataBinder.Eval(e.Item.DataItem, "STATE_PARAM_VALUE").ToString
                lnkAddProviderTitle.OnClientClick = "return false"
                lnkAddProviderTitle.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                Dim lnkAddProviderTitle As LinkButton = DirectCast(cmdItem.FindControl("lnkAddProviderTitle"), LinkButton)
                lnkAddProviderTitle.OnClientClick = "return false"
                lnkAddProviderTitle.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAllowableValues.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem("STATE_PARAM_VALUE").FindControl("rtbStParamVal"), RadTextBox).Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAllowableValues.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem("STATE_PARAM_VALUE").FindControl("rtbStParamVal"), RadTextBox).Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgAllowableValues_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAllowableValues.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAllowableValues_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAllowableValues.ItemInserted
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

    Protected Sub rgAllowableValues_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAllowableValues.ItemUpdated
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

    Protected Sub rgAllowableValues_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAllowableValues.PreRender

        If AVkey = "" Then
            If rgAllowableValues.Items.Count > 0 And rgAllowableValues.EditIndexes.Count = 0 And Not rgAllowableValues.MasterTableView.IsItemInserted And rgAllowableValues.SelectedIndexes.Count = 0 Then
                rgAllowableValues.Items(0).Selected = True
                rgAllowableValues.SelectedIndexes.Add(0)
                rgAllowableValues.Items(0).FireCommandEvent("RowClick", "")
            End If

        Else
            If rgAllowableValues.MasterTableView.FindItemByKeyValue("STATE_PARAM_VALUE_ID", Convert.ToInt32(AVkey)) IsNot Nothing Then
                rgAllowableValues.MasterTableView.FindItemByKeyValue("STATE_PARAM_VALUE_ID", Convert.ToInt32(AVkey)).Selected = True
            End If
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgAllowableValues.AllowFilteringByColumn Then
                TryCast(rgAllowableValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgAllowableValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgAllowableValues.AllowFilteringByColumn Then
                TryCast(rgAllowableValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgAllowableValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgAllowableValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsPayrollStates_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPayrollStates.Inserted
        If e.Exception Is Nothing Then
            SCkey = DirectCast(e.Entity, AdminPayrollModel.PAYROLL_STATES).PAYROLL_STATE_ID
        End If
    End Sub

    Protected Sub edsPayrollStates_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPayrollStates.Selecting
        If rgStateCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgStateCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsPayrollStates_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPayrollStates.Updated
        If e.Exception Is Nothing Then
            SCkey = DirectCast(e.Entity, AdminPayrollModel.PAYROLL_STATES).PAYROLL_STATE_ID
        End If
    End Sub

    Protected Sub edsParameters_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsParameters.Updated
        If e.Exception Is Nothing Then
            PMkey = DirectCast(e.Entity, AdminPayrollModel.STATE_LOCAL_PARAMETERS).STATE_PARAM_ID
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
