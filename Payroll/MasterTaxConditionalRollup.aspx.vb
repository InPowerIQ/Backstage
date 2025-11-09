''========================================================================
' Purpose : To Associate the Master Tax Code, Invoice and Accumulator
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            23-Mar-2015        Initial 
'' Revathi.G            02-Nov-2015      To change the Filter Condition for Upper and Lower Case  
'' Revathy.P            06-Oct-2015         Made the Model Changes of Payroll Model in to PayrollDetailModel.
'' Ramsekar.K           31-Mar-2016         Implement welcome screen rebind. Remove unwanted codes.
''                                          In dropdown, get short_desc values wrong. Change Text to Attributes.short_desc
'' M.Ushanandhini       13-Sep-2016       To add Stylesheet
''=======================================================================
''Grid Used
'' 1. rgMasterTaxConditionalRollupTable  - EntityDataSource - edsMasterTaxConditionalRollupTable
''
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Payroll_MasterTaxConditionalRoll_up
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim MTkey As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsMasterTaxConditionalRollupTable.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayrollDetailModel")

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    Protected Sub rgMasterTaxConditionalRollupTable_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMasterTaxConditionalRollupTable.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                MTkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CONDITIONAL_ROLLUP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            MTkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgMasterTaxConditionalRollupTable.ClientSettings.Selecting.AllowRowSelect = False
            rgMasterTaxConditionalRollupTable.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgMasterTaxConditionalRollupTable.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgMasterTaxConditionalRollupTable.AllowFilteringByColumn = False
            ClearFilterExpression(rgMasterTaxConditionalRollupTable)
            rgMasterTaxConditionalRollupTable.MasterTableView.ClearSelectedItems()
            rgMasterTaxConditionalRollupTable.Rebind()
            hfAccumulatormastertaxid.Value = ""
            hfInvoicemastertaxid.Value = ""
            hfMastertaxid.Value = ""
        ElseIf e.CommandName = "Edit" Then
            hfMastertaxid.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("MASTER_TAX_ID").ToString
            hfInvoicemastertaxid.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INVOICE_MASTER_TAX_ID")
            hfAccumulatormastertaxid.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACCUMULATOR_MASTER_TAX_ID")
        End If

        If e.CommandName = "ShowFilter" Then
            rgMasterTaxConditionalRollupTable.AllowFilteringByColumn = True
            ClearFilterExpression(rgMasterTaxConditionalRollupTable)
            rgMasterTaxConditionalRollupTable.Rebind()
            TryCast(rgMasterTaxConditionalRollupTable.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgMasterTaxConditionalRollupTable.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgMasterTaxConditionalRollupTable.AllowFilteringByColumn = False
            rgMasterTaxConditionalRollupTable.Rebind()
            TryCast(rgMasterTaxConditionalRollupTable.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgMasterTaxConditionalRollupTable.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgMasterTaxConditionalRollupTable)
        End If

    End Sub

    Protected Sub rgMasterTaxConditionalRollupTable_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgMasterTaxConditionalRollupTable.ItemDataBound
        Dim dataItem As GridDataItem
        Dim cmdItem As GridCommandItem = DirectCast(rgMasterTaxConditionalRollupTable.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            dataItem = TryCast(e.Item, GridDataItem)

            'Hide edit and delete button while insert/edit
            If rgMasterTaxConditionalRollupTable.EditIndexes.Count > 0 Or rgMasterTaxConditionalRollupTable.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditMasterTaxConditionalRollupTable").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteMasterTaxConditionalRollupTable").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkMasterTax"), LinkButton).Text = "Edit MasterTax Conditional Roll-up Table : " + DataBinder.Eval(e.Item.DataItem, "MASTER_TAX_CODES1.TAX_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkMasterTax"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkMasterTax"), LinkButton).Style.Add("Cursor", "default")
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkMasterTax"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkMasterTax"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgMasterTaxConditionalRollupTable.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbMasterTaxCode As RadComboBox = TryCast(edititem("MASTER_TAX_CODES1.TAX_CODE").FindControl("rcbMasterTaxCode"), RadComboBox)
                rcbMasterTaxCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgMasterTaxConditionalRollupTable.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbMasterTaxCode As RadComboBox = TryCast(edititem("MASTER_TAX_CODES1.TAX_CODE").FindControl("rcbMasterTaxCode"), RadComboBox)
                rcbMasterTaxCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgMasterTaxConditionalRollupTable_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgMasterTaxConditionalRollupTable.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgMasterTaxConditionalRollupTable_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgMasterTaxConditionalRollupTable.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgMasterTaxConditionalRollupTable_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgMasterTaxConditionalRollupTable.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsMasterTaxConditionalRollupTable_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsMasterTaxConditionalRollupTable.Inserted, edsMasterTaxConditionalRollupTable.Updated
        If e.Exception Is Nothing Then
            MTkey = DirectCast(e.Entity, PayrollDetailModel.MASTER_TAX_CONDL_ROLL_UP).CONDITIONAL_ROLLUP_ID
        End If
    End Sub

    Protected Sub rgMasterTaxConditionalRollupTable_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgMasterTaxConditionalRollupTable.PreRender
        If MTkey = "" Then
            If rgMasterTaxConditionalRollupTable.Items.Count > 0 And rgMasterTaxConditionalRollupTable.EditIndexes.Count = 0 And Not rgMasterTaxConditionalRollupTable.MasterTableView.IsItemInserted And rgMasterTaxConditionalRollupTable.SelectedIndexes.Count = 0 Then
                rgMasterTaxConditionalRollupTable.Items(0).Selected = True
                rgMasterTaxConditionalRollupTable.SelectedIndexes.Add(0)
                rgMasterTaxConditionalRollupTable.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgMasterTaxConditionalRollupTable.MasterTableView.FindItemByKeyValue("CONDITIONAL_ROLLUP_ID", Convert.ToInt32(MTkey)) IsNot Nothing Then
                rgMasterTaxConditionalRollupTable.MasterTableView.FindItemByKeyValue("CONDITIONAL_ROLLUP_ID", Convert.ToInt32(MTkey)).Selected = True
            End If
        End If

        If rgMasterTaxConditionalRollupTable.AllowFilteringByColumn Then
            TryCast(rgMasterTaxConditionalRollupTable.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMasterTaxConditionalRollupTable.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgMasterTaxConditionalRollupTable.AllowFilteringByColumn Then
            TryCast(rgMasterTaxConditionalRollupTable.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgMasterTaxConditionalRollupTable.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMasterTaxConditionalRollupTable.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsMasterTaxConditionalRollupTable_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsMasterTaxConditionalRollupTable.Selecting
        If rgMasterTaxConditionalRollupTable.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgMasterTaxConditionalRollupTable, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgMasterTaxConditionalRollupTable.MasterTableView.GetColumn("MASTER_TAX_CODES1.TAX_CODE").CurrentFilterValue = "" Then
            rgMasterTaxConditionalRollupTable.MasterTableView.GetColumn("MASTER_TAX_CODES1.TAX_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgMasterTaxConditionalRollupTable.MasterTableView.GetColumn("MASTER_TAX_CODES2.TAX_CODE").CurrentFilterValue = "" Then
            rgMasterTaxConditionalRollupTable.MasterTableView.GetColumn("MASTER_TAX_CODES2.TAX_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgMasterTaxConditionalRollupTable.MasterTableView.GetColumn("MASTER_TAX_CODES.TAX_CODE").CurrentFilterValue = "" Then
            rgMasterTaxConditionalRollupTable.MasterTableView.GetColumn("MASTER_TAX_CODES.TAX_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each MasterTaxCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf MasterTaxCol Is GridTemplateColumn Then
                Dim MasterTaxClm As GridTemplateColumn = TryCast(MasterTaxCol, GridTemplateColumn)
                MasterTaxClm.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class






