'' Purpose : To add Admin/TaxTypes

''      Who                 When           What  
''   ----------          -----------      -------
''   Anandhi               06-Oct-2015     Changed Model Name to increase Performance
''   
''   Jaiyanthi             07-Jun-2016     Revisit
''
''=======================================================================
''Entity Used
'' AdminPayrollCycleModel   - EntityModel Name
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_TaxTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim BAkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        BAkey = ""
        edsTaxTypeCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
        edsCbTax.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
        edsPayIntGL.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")

    End Sub

    Protected Sub rgTaxTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTaxTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                BAkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("TAX_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            BAkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgTaxTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgTaxTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgTaxTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgTaxTypes)
            rgTaxTypes.MasterTableView.ClearSelectedItems()
        End If


        Dim chkAllowOverrideFlag As CheckBox = DirectCast(e.Item.FindControl("chkAllowOverrideFlag"), CheckBox)
        Dim chkEmployerContribFlag As CheckBox = DirectCast(e.Item.FindControl("chkEmployerContribFlag"), CheckBox)
        Dim chkEmployeeContribFlag As CheckBox = DirectCast(e.Item.FindControl("chkEmployeeContribFlag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsTaxTypeCodes.InsertParameters("ALLOW_OVERRIDE_FLAG").DefaultValue = IIf(chkAllowOverrideFlag.Checked = True, "Y", "N")
            edsTaxTypeCodes.InsertParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(chkEmployerContribFlag.Checked = True, "Y", "N")
            edsTaxTypeCodes.InsertParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(chkEmployeeContribFlag.Checked = True, "Y", "N")

        ElseIf e.CommandName = "Update" Then
            edsTaxTypeCodes.UpdateParameters("ALLOW_OVERRIDE_FLAG").DefaultValue = IIf(chkAllowOverrideFlag.Checked = True, "Y", "N")
            edsTaxTypeCodes.UpdateParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(chkEmployerContribFlag.Checked = True, "Y", "N")
            edsTaxTypeCodes.UpdateParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(chkEmployeeContribFlag.Checked = True, "Y", "N")

        ElseIf e.CommandName = "Edit" Then
            hfTaxTypID.Value = rgTaxTypes.MasterTableView.DataKeyValues(e.Item.ItemIndex)("TAX_TYP_ID")

        ElseIf e.CommandName = "InitInsert" Then
            hfTaxTypID.Value = "0"
        End If

        If e.CommandName = "ShowFilter" Then
            rgTaxTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgTaxTypes)
            rgTaxTypes.Rebind()
            TryCast(rgTaxTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgTaxTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"


        ElseIf e.CommandName = "RemoveFilter" Then
            rgTaxTypes.AllowFilteringByColumn = False
            rgTaxTypes.Rebind()
            TryCast(rgTaxTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTaxTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTaxTypes)
        End If
    End Sub

    Protected Sub rgTaxTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTaxTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgTaxTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgTaxTypes.EditIndexes.Count > 0 Or rgTaxTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditTaxType").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteTaxType").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Tax Type : " + DataBinder.Eval(e.Item.DataItem, "TAX_TYP_CODE").ToString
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
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTaxTypes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rnxtSortOrder As RadNumericTextBox = TryCast(edititem("SORT_ORDER").FindControl("rntbSortOrder"), RadNumericTextBox)
                    rnxtSortOrder.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 12
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 13
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTaxTypes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 12
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 13
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgTaxTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTaxTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTaxTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTaxTypes.ItemInserted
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

    Protected Sub rgTaxTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTaxTypes.ItemUpdated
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

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgTaxTypes.MasterTableView.GetColumn("SORT_ORDER").CurrentFilterValue = "" Then
            rgTaxTypes.MasterTableView.GetColumn("SORT_ORDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgTaxTypes.MasterTableView.GetColumn("TAX_AUTHORITY").CurrentFilterValue = "" Then
            rgTaxTypes.MasterTableView.GetColumn("TAX_AUTHORITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTaxTypes.MasterTableView.GetColumn("TAX_TYP_CODE").CurrentFilterValue = "" Then
            rgTaxTypes.MasterTableView.GetColumn("TAX_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTaxTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgTaxTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTaxTypes.MasterTableView.GetColumn("TAX_DEDUCTION_ORDER").CurrentFilterValue = "" Then
            rgTaxTypes.MasterTableView.GetColumn("TAX_DEDUCTION_ORDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If


        If rgTaxTypes.MasterTableView.GetColumn("EMPLOYEE_CONTRIB_FLAG").CurrentFilterValue = "" Then
            rgTaxTypes.MasterTableView.GetColumn("EMPLOYEE_CONTRIB_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTaxTypes.MasterTableView.GetColumn("EMPLOYER_CONTRIB_FLAG").CurrentFilterValue = "" Then
            rgTaxTypes.MasterTableView.GetColumn("EMPLOYER_CONTRIB_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTaxTypes.MasterTableView.GetColumn("ALLOW_OVERRIDE_FLAG").CurrentFilterValue = "" Then
            rgTaxTypes.MasterTableView.GetColumn("ALLOW_OVERRIDE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgTaxTypes.MasterTableView.GetColumn("TAX_TYPE_CODES2.TAX_TYP_CODE").CurrentFilterValue = "" Then
            rgTaxTypes.MasterTableView.GetColumn("TAX_TYPE_CODES2.TAX_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTaxTypes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.GL_ACCOUNT").CurrentFilterValue = "" Then
            rgTaxTypes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.GL_ACCOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTaxTypes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.DESCRIPTION").CurrentFilterValue = "" Then
            rgTaxTypes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        End If

    End Sub

    Protected Sub rgTaxTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTaxTypes.PreRender
        If BAkey = "" Then
            If rgTaxTypes.Items.Count > 0 And rgTaxTypes.EditIndexes.Count = 0 And Not rgTaxTypes.MasterTableView.IsItemInserted And rgTaxTypes.SelectedIndexes.Count = 0 Then
                rgTaxTypes.Items(0).Selected = True
                rgTaxTypes.SelectedIndexes.Add(0)
                rgTaxTypes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgTaxTypes.MasterTableView.FindItemByKeyValue("TAX_TYP_ID", Convert.ToInt32(BAkey)) IsNot Nothing Then
                rgTaxTypes.MasterTableView.FindItemByKeyValue("TAX_TYP_ID", Convert.ToInt32(BAkey)).Selected = True
            End If
        End If
        If rgTaxTypes.AllowFilteringByColumn Then
            TryCast(rgTaxTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTaxTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTaxTypes.AllowFilteringByColumn Then
            TryCast(rgTaxTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTaxTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTaxTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsTaxTypeCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTaxTypeCodes.Inserted
        If e.Exception Is Nothing Then
            BAkey = DirectCast(e.Entity, AdminPayrollCycleModel.TAX_TYPE_CODES).TAX_TYP_ID
        End If
    End Sub

    Protected Sub edsTaxTypeCodes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTaxTypeCodes.Inserting
        If e.Exception Is Nothing Then
            Dim l_TaxTypeCodes = TryCast(e.Entity, AdminPayrollCycleModel.TAX_TYPE_CODES)
            If l_TaxTypeCodes IsNot Nothing Then
                l_TaxTypeCodes.TAX_TYP_CODE = l_TaxTypeCodes.TAX_TYP_CODE.Trim.ToUpper
            End If
        End If
    End Sub

    Protected Sub edsTaxTypeCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTaxTypeCodes.Selecting
        If rgTaxTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgTaxTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsTaxTypeCodes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTaxTypeCodes.Updated
        If e.Exception Is Nothing Then
            BAkey = DirectCast(e.Entity, AdminPayrollCycleModel.TAX_TYPE_CODES).TAX_TYP_ID
        End If
    End Sub

    Protected Sub edsTaxTypeCodes_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTaxTypeCodes.Updating
        If e.Exception Is Nothing Then
            Dim l_TaxTypeCodes = TryCast(e.Entity, AdminPayrollCycleModel.TAX_TYPE_CODES)
            If l_TaxTypeCodes IsNot Nothing Then
                l_TaxTypeCodes.TAX_TYP_CODE = l_TaxTypeCodes.TAX_TYP_CODE.Trim.ToUpper
            End If
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

End Class
