''================================================================================================================================
''================================================================================================================================
' This user control is being called from the following pages:
'' Page Name                           Menu Name                           Created By
'' ------------------           --------------------------------     ------------------------------------------
'' PayrollClientInfo.aspx              Payroll                              Saranya
''================================================================================================================================
''Following code should be added in calling programs :
''
'' Pass CLIENT_PAY_INFO_ID while calling the usercontrol as a hiddenfield(hfPayInfoIdBilling)
''
''================================================================================================================================
''
''Modification History:
''
''
''   Who              When           What
'' --------        ---------        -------
''
'' Saranya.K       03-Apr-14        Intial
''
'' Uma             17-Aug-15        Fixed issues alignments
''
'' Palani          05-OCt-15        Added new model PayBillEarnSetModel and removed PayrollModel for performance issue
''
'' Saranya.R       02-Nov-15        Changes made for multiple filtering conditions
''
'' Saranya.A       03-Mar-16        Revisit with new documentation
''
'' Yogesh R       10-May-16        Added the If Condition while assigning the CurrentFilter function in Page_PreRender event.
''
'' Shabitha S     08-Nov-16        Fixed the grid height issue for browser window height.
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Tools_Payroll_ucPayrollBilling
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim PBkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsPayrollServices.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayBillEarnSetModel")
        edsClientPayrollServices.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayBillEarnSetModel")

    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")
        rgBilling.MasterTableView.Columns.FindByUniqueName("EditReport").Visible = False
        rgBilling.MasterTableView.Columns.FindByUniqueName("DeleteReport").Visible = False
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgBilling.MasterTableView.GetColumn("PAYROLL_SERVICES.PAY_SRV_CODE").CurrentFilterValue = "" Then
            rgBilling.MasterTableView.GetColumn("PAYROLL_SERVICES.PAY_SRV_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBilling.MasterTableView.GetColumn("PAYROLL_SERVICES.DESCRIPTION").CurrentFilterValue = "" Then
            rgBilling.MasterTableView.GetColumn("PAYROLL_SERVICES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBilling.MasterTableView.GetColumn("PAYROLL_SERVICES.FEE_SCHEDULE_TYPE").CurrentFilterValue = "" Then
            rgBilling.MasterTableView.GetColumn("PAYROLL_SERVICES.FEE_SCHEDULE_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBilling.MasterTableView.GetColumn("DISPLAY_ORDER").CurrentFilterValue = "" Then
            rgBilling.MasterTableView.GetColumn("DISPLAY_ORDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub edsClientPayrollServices_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientPayrollServices.Inserted
        If e.Exception Is Nothing Then
            PBkey = DirectCast(e.Entity, PayBillEarnModel.CLIENT_PAYROLL_SERVICES).CLI_PAY_SRV_ID
        End If
    End Sub

    Protected Sub edsClientPayrollServices_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientPayrollServices.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgBilling.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgBilling, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdBilling.Value = "", "0", hfPayInfoIdBilling.Value)

    End Sub

    Protected Sub rgBilling_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBilling.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PBkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_PAY_SRV_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PBkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgBilling.ClientSettings.Selecting.AllowRowSelect = False
            rgBilling.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgBilling.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgBilling.AllowFilteringByColumn = False
            ClearFilterExpression(rgBilling)
            rgBilling.MasterTableView.ClearSelectedItems()

        End If

        If e.CommandName = "ShowFilter" Then
            rgBilling.AllowFilteringByColumn = True
            ClearFilterExpression(rgBilling)
            rgBilling.Rebind()
            TryCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBilling.AllowFilteringByColumn = False
            rgBilling.Rebind()
            TryCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgBilling)
        End If
    End Sub

    Protected Sub rgBilling_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBilling.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgBilling.EditIndexes.Count > 0 Or rgBilling.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditReport").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteReport").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Billing : " + DataBinder.Eval(e.Item.DataItem, "PAYROLL_SERVICES.PAY_SRV_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBilling.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbPaySrvCode As RadComboBox = TryCast(edititem("PAYROLL_SERVICES.PAY_SRV_CODE").FindControl("rcbPaySrvCode"), RadComboBox)
                rcbPaySrvCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBilling.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbPayrollDisplayOrder As RadNumericTextBox = TryCast(edititem("DISPLAY_ORDER").FindControl("rtbPayrollDisplayOrder"), RadNumericTextBox)
                rtbPayrollDisplayOrder.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub edsClientPayrollServices_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientPayrollServices.Updated
        If e.Exception Is Nothing Then
            PBkey = DirectCast(e.Entity, PayBillEarnModel.CLIENT_PAYROLL_SERVICES).CLI_PAY_SRV_ID
        End If
    End Sub

    Protected Sub rgBilling_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBilling.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBilling_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBilling.ItemInserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBilling_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBilling.ItemUpdated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBilling_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBilling.PreRender
        If Request("Context") = "View" Then
            BindViewPage(rgBilling, "Billing")
        End If

        If PBkey = "" Then
            If rgBilling.Items.Count > 0 And rgBilling.EditIndexes.Count = 0 And Not rgBilling.MasterTableView.IsItemInserted And rgBilling.SelectedIndexes.Count = 0 Then
                rgBilling.Items(0).Selected = True
                rgBilling.SelectedIndexes.Add(0)
            End If
        Else
            If rgBilling.MasterTableView.FindItemByKeyValue("CLI_PAY_SRV_ID", Convert.ToInt32(PBkey)) IsNot Nothing Then
                rgBilling.MasterTableView.FindItemByKeyValue("CLI_PAY_SRV_ID", Convert.ToInt32(PBkey)).Selected = True
            End If
        End If

        If rgBilling.AllowFilteringByColumn Then
            TryCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgBilling.AllowFilteringByColumn Then
            TryCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each BillingCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf BillingCol Is GridTemplateColumn Then
                Dim BillingClmn As GridTemplateColumn = TryCast(BillingCol, GridTemplateColumn)
                BillingClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
End Class
