'' Purpose : To add Payroll/BillingInfo

''      Who                   When                What  
''   ----------             -----------           -------
''  Umamaheshwari           28-Aug-15           Initial
''  Umamaheshwari           10-Sep-15           Paging added
''  Bala                    06-Oct-15           Added New Model Changes (PayrollDetailModel)   
''  Umamaheshwari           02-Nov-15           Filtering Changes
''  Umamaheshwari           13-Nov-15           Added ShowItemOnCurrentPage property in Paging
''  Saranya. A              28-Mar-16           Revisit with new documentation
''  Saranya. A              09-Sep-16           Added checkbox for all Status 
''
Imports Telerik.Web.UI
Imports System.Web
Imports System.Data.OracleClient
Partial Class Payroll_PendingInvoiceEntry
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim IEkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''Redirect to WelcomeScreen
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsPayAddChargCode.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollDetailModel")
        edsPendingInvEntry.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollDetailModel")
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each PendingInvoiceEntryCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf PendingInvoiceEntryCol Is GridTemplateColumn Then
                Dim PendingInvoiceEntryClmn As GridTemplateColumn = TryCast(PendingInvoiceEntryCol, GridTemplateColumn)
                PendingInvoiceEntryClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPendInvEntry_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPendInvEntry.ItemCommand

        If e.CommandName = "PerformInsert" Then
            edsPendingInvEntry.InsertParameters("CLIENT_PAY_INFO_ID").DefaultValue = TryCast(TryCast(e.Item.FindControl("ucCbPayrollGroups"), UserControl).FindControl("rcbPayrollGroups"), RadComboBox).SelectedValue
            edsPendingInvEntry.InsertParameters("ADJUST_FOR").DefaultValue = "PEND_INV"
            edsPendingInvEntry.InsertParameters("STATUS").DefaultValue = "NEW"
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                IEkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PAY_ADDL_CHG_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            rgPendInvEntry.MasterTableView.FilterExpression = "it.STATUS='NEW'"
            Dim column As GridColumn = rgPendInvEntry.MasterTableView.GetColumnSafe("Status")
            column.CurrentFilterFunction = GridKnownFunction.StartsWith
            column.CurrentFilterValue = "NEW"
            IEkey = ""
        End If

    End Sub

    Protected Sub rgPendInvEntry_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPendInvEntry.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPendInvEntry.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgPendInvEntry.EditIndexes.Count > 0 Or rgPendInvEntry.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditPendInvEnt").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeletePendInvEnt").Controls(0), ImageButton).Visible = False
                End If
            End If

            ' hide add new record button and show edit imagebutton.
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Pending Invoice Entry : " + DataBinder.Eval(e.Item.DataItem, "CLIENT_PAYROLL_INFO.GROUPS.GRP_NUM").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")

            End If

            ' hide add new record button and show add imagebutton.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Pending Invoice Entry"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPendInvEntry.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem("AMOUNT").FindControl("rntbAmount"), RadNumericTextBox).Text = 0
                    Dim rcbPayrollGroups As RadComboBox = TryCast(e.Item.FindControl("ucCbPayrollGroups").FindControl("rcbPayrollGroups"), RadComboBox)
                    rcbPayrollGroups.Focus()
                    rcbPayrollGroups.TabIndex = 1
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPendInvEntry.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)

                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem And e.Item.IsInEditMode And rgPendInvEntry.MasterTableView.IsItemInserted Then
            Dim rcbPayrollGroups As RadComboBox = TryCast(e.Item.FindControl("ucCbPayrollGroups").FindControl("rcbPayrollGroups"), RadComboBox)
            rcbPayrollGroups.OnClientSelectedIndexChanged = "PayrollGroups_SelectedIndexChanged"
            rcbPayrollGroups.OnClientDropDownClosed = "PayrollGroups_OnClientDropDownClosed"
            rcbPayrollGroups.Width = System.Web.UI.WebControls.Unit.Pixel(120)
        End If

    End Sub

    Protected Sub rgPendInvEntry_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPendInvEntry.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPendInvEntry_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPendInvEntry.ItemInserted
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

    Protected Sub rgPendInvEntry_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPendInvEntry.ItemUpdated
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

    Protected Sub rgPendInvEntry_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPendInvEntry.PreRender
        If Not Page.IsPostBack Then
            rgPendInvEntry.MasterTableView.FilterExpression = "it.STATUS='NEW'"
            Dim column As GridColumn = rgPendInvEntry.MasterTableView.GetColumnSafe("Status")
            column.CurrentFilterFunction = GridKnownFunction.StartsWith
            column.CurrentFilterValue = "NEW"
            rgPendInvEntry.Rebind()
        End If


        If IEkey = "" Then
            If rgPendInvEntry.Items.Count > 0 And rgPendInvEntry.EditIndexes.Count = 0 And Not rgPendInvEntry.MasterTableView.IsItemInserted And rgPendInvEntry.SelectedIndexes.Count = 0 Then
                rgPendInvEntry.Items(0).Selected = True
                rgPendInvEntry.SelectedIndexes.Add(0)
                rgPendInvEntry.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            rgPendInvEntry.AllowPaging = False
            rgPendInvEntry.Rebind()
            If rgPendInvEntry.MasterTableView.FindItemByKeyValue("PAY_ADDL_CHG_ID", Convert.ToInt32(IEkey)) IsNot Nothing Then
                rgPendInvEntry.MasterTableView.CurrentPageIndex = Convert.ToInt32(rgPendInvEntry.MasterTableView.FindItemByKeyValue("PAY_ADDL_CHG_ID", Convert.ToInt32(IEkey)).ItemIndex) \ rgPendInvEntry.PageSize
                rgPendInvEntry.AllowPaging = True
                rgPendInvEntry.Rebind()
                rgPendInvEntry.MasterTableView.FindItemByKeyValue("PAY_ADDL_CHG_ID", Convert.ToInt32(IEkey)).Selected = True
                rgPendInvEntry.MasterTableView.FindItemByKeyValue("PAY_ADDL_CHG_ID", Convert.ToInt32(IEkey)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgPendInvEntry.EditIndexes.Count = 1 Or rgPendInvEntry.MasterTableView.IsItemInserted Then
            rgPendInvEntry.ClientSettings.Selecting.AllowRowSelect = False
            rgPendInvEntry.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgPendInvEntry.ClientSettings.Selecting.AllowRowSelect = True
        End If

        'If rgPendInvEntry.AllowFilteringByColumn Then
        '    TryCast(rgPendInvEntry.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
        '    TryCast(rgPendInvEntry.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        'ElseIf Not rgPendInvEntry.AllowFilteringByColumn Then
        '    TryCast(rgPendInvEntry.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        '    TryCast(rgPendInvEntry.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
        '    TryCast(rgPendInvEntry.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        'End If
    End Sub

    Protected Sub edsPendingInvEntry_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPendingInvEntry.Inserted
        If e.Exception Is Nothing Then
            IEkey = DirectCast(e.Entity, PayrollDetailModel.PAYROLL_ADDITIONAL_CHARGES).PAY_ADDL_CHG_ID
        End If
    End Sub

    Protected Sub edsPendingInvEntry_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPendingInvEntry.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.adjust_for = 'PEND_INV'"

        If rgPendInvEntry.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPendInvEntry, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsPendingInvEntry_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPendingInvEntry.Updated
        If e.Exception Is Nothing Then
            IEkey = DirectCast(e.Entity, PayrollDetailModel.PAYROLL_ADDITIONAL_CHARGES).PAY_ADDL_CHG_ID
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgPendInvEntry.MasterTableView.GetColumn("CLIENT_PAYROLL_INFO.GROUPS.GRP_NUM").CurrentFilterValue = "" Then
            rgPendInvEntry.MasterTableView.GetColumn("CLIENT_PAYROLL_INFO.GROUPS.GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPendInvEntry.MasterTableView.GetColumn("PAY_ADDL_CHARGE_CODES.PAY_ADDL_CHG_CODE").CurrentFilterValue = "" Then
            rgPendInvEntry.MasterTableView.GetColumn("PAY_ADDL_CHARGE_CODES.PAY_ADDL_CHG_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPendInvEntry.MasterTableView.GetColumn("AMOUNT").CurrentFilterValue = "" Then
            rgPendInvEntry.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPendInvEntry.MasterTableView.GetColumn("COMMENTS").CurrentFilterValue = "" Then
            rgPendInvEntry.MasterTableView.GetColumn("COMMENTS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPendInvEntry.MasterTableView.GetColumn("PAY_ADDL_CHARGE_CODES.DESCRIPTION").CurrentFilterValue = "" Then
            rgPendInvEntry.MasterTableView.GetColumn("PAY_ADDL_CHARGE_CODES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPendInvEntry.MasterTableView.GetColumn("PAYROLL_HDRS.DESCRIPTION").CurrentFilterValue = "" Then
            rgPendInvEntry.MasterTableView.GetColumn("PAYROLL_HDRS.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPendInvEntry.MasterTableView.GetColumn("PAYROLL_HDRS.PAY_START_DATE").CurrentFilterValue = "" Then
            rgPendInvEntry.MasterTableView.GetColumn("PAYROLL_HDRS.PAY_START_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPendInvEntry.MasterTableView.GetColumn("PAYROLL_HDRS.PAY_END_DATE").CurrentFilterValue = "" Then
            rgPendInvEntry.MasterTableView.GetColumn("PAYROLL_HDRS.PAY_END_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPendInvEntry.MasterTableView.GetColumn("CLIENT_PAYROLL_INFO.GROUPS.NAME").CurrentFilterValue = "" Then
            rgPendInvEntry.MasterTableView.GetColumn("CLIENT_PAYROLL_INFO.GROUPS.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
