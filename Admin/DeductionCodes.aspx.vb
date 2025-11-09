''========================================================================
' Purpose : To enter the Deduction Codes
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------
'' Revathi.G            27-Jun-15        Initial 
'' Ramsekar.K           02-Nov-15        Filter Condition - Upper and Lower Case.
'' Ramsekar.K           06-Jun-16        Revisit Page.
'' Ramsekar.K           01-Sep-16        Fixed Object Reference Problem.
'' Priyanka A           12-Aug-2019      Added rcbCategory_OnClientSelectedIndexChanged to enable and disable In/Out checkbox.
''=======================================================================
''Grid Used
'' 1. rgDeductionCodes  - EntityDataSource - edsDeductionCodes
''
''=======================================================================


Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_DeductionCodes
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim DCkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsDeductionCodes.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
        edsPayrollInterfaceGL.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
    End Sub

    Protected Sub rgDeductionCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgDeductionCodes.ItemDataBound
        Dim cmdItem As GridCommandItem = DirectCast(rgDeductionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            'Hide edit and delete button while insert/edit
            If rgDeductionCodes.EditIndexes.Count > 0 Or rgDeductionCodes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditDeductionCodes").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteDeductionCodes").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Deduction Code : " + DataBinder.Eval(e.Item.DataItem, "DEDUCTION_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                Dim cbInOutDedFlag As CheckBox = DirectCast(e.Item.FindControl("cbInOutDedFlag"), CheckBox)
                Dim DcCategory As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DEDUCTION_CATEGORY").ToString
                If DcCategory = "AFTER_TAX" Then
                    cbInOutDedFlag.Enabled = True
                Else
                    cbInOutDedFlag.Enabled = False
                End If
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgDeductionCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("DEDUCTION_CODE").FindControl("rtbDeductionCode"), RadTextBox).Focus()
                TryCast(edititem("DEDUCTION_PRIORITY").FindControl("rntbDeductionPriority"), RadNumericTextBox).Value = "0"
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 14
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 15
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgDeductionCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 14
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 15
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgDeductionCodes.MasterTableView.GetColumn("DEDUCTION_CODE").CurrentFilterValue = "" Then
            rgDeductionCodes.MasterTableView.GetColumn("DEDUCTION_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgDeductionCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgDeductionCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgDeductionCodes.MasterTableView.GetColumn("DEDUCTION_PRIORITY").CurrentFilterValue = "" Then
            rgDeductionCodes.MasterTableView.GetColumn("DEDUCTION_PRIORITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgDeductionCodes.MasterTableView.GetColumn("W2_TARGET_BOX").CurrentFilterValue = "" Then
            rgDeductionCodes.MasterTableView.GetColumn("W2_TARGET_BOX").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgDeductionCodes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.DESCRIPTION").CurrentFilterValue = "" Then
            rgDeductionCodes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgDeductionCodes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.GL_ACCOUNT").CurrentFilterValue = "" Then
            rgDeductionCodes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.GL_ACCOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each DeductionCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf DeductionCol Is GridTemplateColumn Then
                Dim DeductionClmn As GridTemplateColumn = TryCast(DeductionCol, GridTemplateColumn)
                DeductionClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgDeductionCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDeductionCodes.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                DCkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DEDUCTION_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            DCkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgDeductionCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgDeductionCodes)
            rgDeductionCodes.Rebind()
            TryCast(rgDeductionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgDeductionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgDeductionCodes.AllowFilteringByColumn = False
            rgDeductionCodes.Rebind()
            TryCast(rgDeductionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgDeductionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgDeductionCodes)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgDeductionCodes)
            rgDeductionCodes.AllowFilteringByColumn = False
            rgDeductionCodes.Rebind()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbInvoluntaryFlag As CheckBox = DirectCast(e.Item.FindControl("cbInvoluntaryFlag"), CheckBox)
            Dim cbUseMaxGarnishmentFlag As CheckBox = DirectCast(e.Item.FindControl("cbUseMaxGarnishmentFlag"), CheckBox)
            Dim cbEmployerContribFlag As CheckBox = DirectCast(e.Item.FindControl("cbEmployerContribFlag"), CheckBox)
            Dim cbEmployeeContribFlag As CheckBox = DirectCast(e.Item.FindControl("cbEmployeeContribFlag"), CheckBox)
            Dim cbDraftFlag As CheckBox = DirectCast(e.Item.FindControl("cbDraftFlag"), CheckBox)
            Dim cbInOutDedFlag As CheckBox = DirectCast(e.Item.FindControl("cbInOutDedFlag"), CheckBox)
            Dim cbNonCashEarnFlag As CheckBox = DirectCast(e.Item.FindControl("cbNonCashEarnFlag"), CheckBox)

            edsDeductionCodes.InsertParameters("INVOLUNTARY_FLAG").DefaultValue = IIf(cbInvoluntaryFlag.Checked = True, "Y", "N")
            edsDeductionCodes.InsertParameters("USE_MAX_GARNISHMENT_FLAG").DefaultValue = IIf(cbUseMaxGarnishmentFlag.Checked = True, "Y", "N")
            edsDeductionCodes.InsertParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(cbEmployerContribFlag.Checked = True, "Y", "N")
            edsDeductionCodes.InsertParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(cbEmployeeContribFlag.Checked = True, "Y", "N")
            edsDeductionCodes.InsertParameters("DRAFT_FLAG").DefaultValue = IIf(cbDraftFlag.Checked = True, "Y", "N")
            edsDeductionCodes.InsertParameters("IN_OUT_DED_FLAG").DefaultValue = IIf(cbInOutDedFlag.Checked = True, "Y", "N")
            edsDeductionCodes.InsertParameters("NONCASH_EARN_FLAG").DefaultValue = IIf(cbNonCashEarnFlag.Checked = True, "Y", "N")

            edsDeductionCodes.UpdateParameters("INVOLUNTARY_FLAG").DefaultValue = IIf(cbInvoluntaryFlag.Checked = True, "Y", "N")
            edsDeductionCodes.UpdateParameters("USE_MAX_GARNISHMENT_FLAG").DefaultValue = IIf(cbUseMaxGarnishmentFlag.Checked = True, "Y", "N")
            edsDeductionCodes.UpdateParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(cbEmployerContribFlag.Checked = True, "Y", "N")
            edsDeductionCodes.UpdateParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(cbEmployeeContribFlag.Checked = True, "Y", "N")
            edsDeductionCodes.UpdateParameters("DRAFT_FLAG").DefaultValue = IIf(cbDraftFlag.Checked = True, "Y", "N")
            edsDeductionCodes.UpdateParameters("IN_OUT_DED_FLAG").DefaultValue = IIf(cbInOutDedFlag.Checked = True, "Y", "N")
            edsDeductionCodes.UpdateParameters("NONCASH_EARN_FLAG").DefaultValue = IIf(cbNonCashEarnFlag.Checked = True, "Y", "N")
        End If
    End Sub

    Protected Sub rgDeductionCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgDeductionCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgDeductionCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgDeductionCodes.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgDeductionCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgDeductionCodes.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsDeductionCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDeductionCodes.Inserted
        If e.Exception Is Nothing Then
            DCkey = DirectCast(e.Entity, AdminPayrollCycleModel.DEDUCTIONS).DEDUCTION_ID
        End If
    End Sub

    Protected Sub edsDeductionCodes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsDeductionCodes.Inserting
        Dim l_DeductioCode = TryCast(e.Entity, AdminPayrollCycleModel.DEDUCTIONS)
        If l_DeductioCode.W2_TARGET_BOX IsNot Nothing Then
            l_DeductioCode.W2_TARGET_BOX = l_DeductioCode.W2_TARGET_BOX.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsDeductionCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsDeductionCodes.Selecting
        If rgDeductionCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgDeductionCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsDeductionCodes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDeductionCodes.Updated
        If e.Exception Is Nothing Then
            DCkey = DirectCast(e.Entity, AdminPayrollCycleModel.DEDUCTIONS).DEDUCTION_ID
        End If
    End Sub

    Protected Sub edsDeductionCodes_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsDeductionCodes.Updating
        Dim l_DeductioCode = TryCast(e.Entity, AdminPayrollCycleModel.DEDUCTIONS)
        If l_DeductioCode.W2_TARGET_BOX IsNot Nothing Then
            l_DeductioCode.W2_TARGET_BOX = l_DeductioCode.W2_TARGET_BOX.Trim.ToUpper
        End If
    End Sub

    Protected Sub rgDeductionCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDeductionCodes.PreRender
        If DCkey = "" Then
            If rgDeductionCodes.Items.Count > 0 And rgDeductionCodes.EditIndexes.Count = 0 And Not rgDeductionCodes.MasterTableView.IsItemInserted And rgDeductionCodes.SelectedIndexes.Count = 0 Then
                rgDeductionCodes.Items(0).Selected = True
                rgDeductionCodes.SelectedIndexes.Add(0)
            End If
        Else
            If rgDeductionCodes.MasterTableView.FindItemByKeyValue("DEDUCTION_ID", Convert.ToInt32(DCkey)) IsNot Nothing Then
                rgDeductionCodes.MasterTableView.FindItemByKeyValue("DEDUCTION_ID", Convert.ToInt32(DCkey)).Selected = True
            End If
        End If

        If rgDeductionCodes.EditIndexes.Count = 1 Or rgDeductionCodes.MasterTableView.IsItemInserted Then
            rgDeductionCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgDeductionCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgDeductionCodes.AllowFilteringByColumn Then
            TryCast(rgDeductionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDeductionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgDeductionCodes.AllowFilteringByColumn Then
            TryCast(rgDeductionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgDeductionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDeductionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub Admin_DeductionCodes_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
