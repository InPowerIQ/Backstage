''========================================================================
' Purpose : To enter the Additional Charge Codes
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            24-Jun-15        Initial 
'' Ramsekar.K           02-Nov-15        Filter Condition - Upper and Lower Case.
'' Ramsekar.K           03-jun-16        Revisit Page.
'' Keerthana.D          24-jul-20        To add Txn Category column in rgAdditionalChargeCodes.
'' Karthika K K         24-Jun-20        To add Wire Transfer Flag column in rgAdditionalChargeCodes.
'' Kasi Priyanka V      25-Nov-21        To add constraint for txn_category column in pay_addl_charge_codes table.
''=======================================================================
''Grid Used
'' 1. rgAdditionalChargeCodes  - EntityDataSource - edsAdditionalChargeCodes
''
''=======================================================================


Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_AdditionalChargeCodes
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim ACkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsAdditionalChargeCodes.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
        edsPayrollInterfaceGL.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
    End Sub

    Protected Sub rgAdditionalChargeCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAdditionalChargeCodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ACkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PAY_ADDL_CHG_CODE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ACkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgAdditionalChargeCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgAdditionalChargeCodes)
            rgAdditionalChargeCodes.Rebind()
            TryCast(rgAdditionalChargeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgAdditionalChargeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAdditionalChargeCodes.AllowFilteringByColumn = False
            rgAdditionalChargeCodes.Rebind()
            TryCast(rgAdditionalChargeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgAdditionalChargeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAdditionalChargeCodes)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgAdditionalChargeCodes)
            rgAdditionalChargeCodes.AllowFilteringByColumn = False
            rgAdditionalChargeCodes.Rebind()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbMasterTaxFlag As CheckBox = DirectCast(e.Item.FindControl("cbMasterTaxFlag"), CheckBox)
            Dim cbWireTransferFlag As CheckBox = DirectCast(e.Item.FindControl("cbWireTransferFlag"), CheckBox)
            edsAdditionalChargeCodes.InsertParameters("MASTER_TAX_FLAG").DefaultValue = IIf(cbMasterTaxFlag.Checked = True, "Y", "N")
            edsAdditionalChargeCodes.InsertParameters("WIRE_TRANSFER_FLAG").DefaultValue = IIf(cbWireTransferFlag.Checked = True, "Y", "N")

            edsAdditionalChargeCodes.UpdateParameters("MASTER_TAX_FLAG").DefaultValue = IIf(cbMasterTaxFlag.Checked = True, "Y", "N")
            edsAdditionalChargeCodes.UpdateParameters("WIRE_TRANSFER_FLAG").DefaultValue = IIf(cbWireTransferFlag.Checked = True, "Y", "N")
        End If


    End Sub

    Protected Sub rgAdditionalChargeCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAdditionalChargeCodes.ItemDataBound
        Dim cmdItem As GridCommandItem = DirectCast(rgAdditionalChargeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            'Hide edit and delete button while insert/edit
            If rgAdditionalChargeCodes.EditIndexes.Count > 0 Or rgAdditionalChargeCodes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditAdditionalChargeCodes").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteAdditionalChargeCodes").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Additional Charge Code : " + DataBinder.Eval(e.Item.DataItem, "PAY_ADDL_CHG_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAdditionalChargeCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("PAY_ADDL_CHG_CODE").FindControl("rtbChargeCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAdditionalChargeCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgAdditionalChargeCodes.MasterTableView.GetColumn("PAY_ADDL_CHG_CODE").CurrentFilterValue = "" Then
            rgAdditionalChargeCodes.MasterTableView.GetColumn("PAY_ADDL_CHG_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAdditionalChargeCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgAdditionalChargeCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAdditionalChargeCodes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.DESCRIPTION").CurrentFilterValue = "" Then
            rgAdditionalChargeCodes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAdditionalChargeCodes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.GL_ACCOUNT").CurrentFilterValue = "" Then
            rgAdditionalChargeCodes.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.GL_ACCOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgAdditionalChargeCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAdditionalChargeCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAdditionalChargeCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAdditionalChargeCodes.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAdditionalChargeCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAdditionalChargeCodes.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAdditionalChargeCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAdditionalChargeCodes.PreRender
        If ACkey = "" Then
            If rgAdditionalChargeCodes.Items.Count > 0 And rgAdditionalChargeCodes.EditIndexes.Count = 0 And Not rgAdditionalChargeCodes.MasterTableView.IsItemInserted And rgAdditionalChargeCodes.SelectedIndexes.Count = 0 Then
                rgAdditionalChargeCodes.Items(0).Selected = True
                rgAdditionalChargeCodes.SelectedIndexes.Add(0)
            End If
        Else
            If rgAdditionalChargeCodes.MasterTableView.FindItemByKeyValue("PAY_ADDL_CHG_CODE_ID", Convert.ToInt32(ACkey)) IsNot Nothing Then
                rgAdditionalChargeCodes.MasterTableView.FindItemByKeyValue("PAY_ADDL_CHG_CODE_ID", Convert.ToInt32(ACkey)).Selected = True
            End If
        End If

        If rgAdditionalChargeCodes.EditIndexes.Count = 1 Or rgAdditionalChargeCodes.MasterTableView.IsItemInserted Then
            rgAdditionalChargeCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAdditionalChargeCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgAdditionalChargeCodes.AllowFilteringByColumn Then
            TryCast(rgAdditionalChargeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAdditionalChargeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAdditionalChargeCodes.AllowFilteringByColumn Then
            TryCast(rgAdditionalChargeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAdditionalChargeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAdditionalChargeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsAdditionalChargeCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAdditionalChargeCodes.Inserted
        If e.Exception Is Nothing Then
            ACkey = DirectCast(e.Entity, AdminPayrollCycleModel.PAY_ADDL_CHARGE_CODES).PAY_ADDL_CHG_CODE_ID
        End If
    End Sub

    Protected Sub edsAdditionalChargeCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAdditionalChargeCodes.Selecting
        If rgAdditionalChargeCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgAdditionalChargeCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsAdditionalChargeCodes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAdditionalChargeCodes.Updated
        If e.Exception Is Nothing Then
            ACkey = DirectCast(e.Entity, AdminPayrollCycleModel.PAY_ADDL_CHARGE_CODES).PAY_ADDL_CHG_CODE_ID
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each AddlChrgCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf AddlChrgCol Is GridTemplateColumn Then
                Dim AddlChrgClmn As GridTemplateColumn = TryCast(AddlChrgCol, GridTemplateColumn)
                AddlChrgClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
