'========================================================================
' Purpose : To manage MasterTax Codes
''=======================================================================
''=======================================================================
''    Who                           When            What
'' -----------                  -----------    ----------------------
'' Kalaiselvi/Revathi.G         18-Mar-2015     Initial 
'' Revathi.G                    06-Oct-2015     Change the Model
'' Revathi.G                    02-Nov-2015     To change the Filter Condition for Upper and Lower Case 
'' Saranya.A                    30-Mar-2015     Revisit with new documentation
''                                              Add Redirect to welcome screen
'' M.Ushanandhini               13-Sep-2016     To add Stylesheet
'' Nandhinidevi                 25-Apr-2017     UpperCase change in pts_input and status column.
''=======================================================================
''Grid Used
'' 1. rgMasterTaxCodes - EntityDataSource - edsMasterTaxCodes
''
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Payroll_MasterTaxCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim MTCkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsMasterTaxCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayrollDetailModel")
    End Sub

    Protected Sub rgMasterTaxCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMasterTaxCodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                MTCkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("MASTER_TAX_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            MTCkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgMasterTaxCodes.ClientSettings.Selecting.AllowRowSelect = False
            rgMasterTaxCodes.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgMasterTaxCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgMasterTaxCodes.AllowFilteringByColumn = False
            ClearFilterExpression(rgMasterTaxCodes)
            rgMasterTaxCodes.MasterTableView.ClearSelectedItems()
            rgMasterTaxCodes.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgMasterTaxCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgMasterTaxCodes)
            rgMasterTaxCodes.Rebind()
            TryCast(rgMasterTaxCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgMasterTaxCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgMasterTaxCodes.AllowFilteringByColumn = False
            rgMasterTaxCodes.Rebind()
            TryCast(rgMasterTaxCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgMasterTaxCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgMasterTaxCodes)
        End If

    End Sub

    Protected Sub rgMasterTaxCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgMasterTaxCodes.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgMasterTaxCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgMasterTaxCodes.EditIndexes.Count > 0 Or rgMasterTaxCodes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditMasterTaxCodes").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteMasterTaxCodes").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkMasterTaxCodes"), LinkButton).Text = "Edit MasterTax Code : " + DataBinder.Eval(e.Item.DataItem, "TAX_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkMasterTaxCodes"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkMasterTaxCodes"), LinkButton).Style.Add("Cursor", "default")
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkMasterTaxCodes"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkMasterTaxCodes"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgMasterTaxCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbCode As RadTextBox = TryCast(edititem("TAX_CODE").FindControl("rtbCode"), RadTextBox)
                rtbCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgMasterTaxCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbCode As RadTextBox = TryCast(edititem("TAX_CODE").FindControl("rtbCode"), RadTextBox)
                rtbCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgMasterTaxCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgMasterTaxCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgMasterTaxCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgMasterTaxCodes.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgMasterTaxCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgMasterTaxCodes.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgMasterTaxCodes.MasterTableView.GetColumn("TAX_CODE").CurrentFilterValue = "" Then
            rgMasterTaxCodes.MasterTableView.GetColumn("TAX_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgMasterTaxCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgMasterTaxCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgMasterTaxCodes.MasterTableView.GetColumn("SHORT_DESC").CurrentFilterValue = "" Then
            rgMasterTaxCodes.MasterTableView.GetColumn("SHORT_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgMasterTaxCodes.MasterTableView.GetColumn("STATUS").CurrentFilterValue = "" Then
            rgMasterTaxCodes.MasterTableView.GetColumn("STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgMasterTaxCodes.MasterTableView.GetColumn("PTS_INPUT").CurrentFilterValue = "" Then
            rgMasterTaxCodes.MasterTableView.GetColumn("PTS_INPUT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgMasterTaxCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgMasterTaxCodes.PreRender
        If MTCkey = "" Then
            If rgMasterTaxCodes.Items.Count > 0 And rgMasterTaxCodes.EditIndexes.Count = 0 And Not rgMasterTaxCodes.MasterTableView.IsItemInserted And rgMasterTaxCodes.SelectedIndexes.Count = 0 Then
                rgMasterTaxCodes.Items(0).Selected = True
                rgMasterTaxCodes.SelectedIndexes.Add(0)
                rgMasterTaxCodes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            rgMasterTaxCodes.AllowPaging = False
            rgMasterTaxCodes.Rebind()
            If rgMasterTaxCodes.MasterTableView.FindItemByKeyValue("MASTER_TAX_ID", Convert.ToInt32(MTCkey)) IsNot Nothing Then
                rgMasterTaxCodes.MasterTableView.CurrentPageIndex = Convert.ToInt32(rgMasterTaxCodes.MasterTableView.FindItemByKeyValue("MASTER_TAX_ID", Convert.ToInt32(MTCkey)).ItemIndex \ rgMasterTaxCodes.PageSize)
                rgMasterTaxCodes.AllowPaging = True
                rgMasterTaxCodes.Rebind()
                rgMasterTaxCodes.MasterTableView.FindItemByKeyValue("MASTER_TAX_ID", Convert.ToInt32(MTCkey)).Selected = True
                rgMasterTaxCodes.MasterTableView.FindItemByKeyValue("MASTER_TAX_ID", Convert.ToInt32(MTCkey)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgMasterTaxCodes.EditIndexes.Count = 1 Or rgMasterTaxCodes.MasterTableView.IsItemInserted Then
            rgMasterTaxCodes.ClientSettings.Selecting.AllowRowSelect = False
            rgMasterTaxCodes.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgMasterTaxCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgMasterTaxCodes.AllowFilteringByColumn Then
            TryCast(rgMasterTaxCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMasterTaxCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgMasterTaxCodes.AllowFilteringByColumn Then
            TryCast(rgMasterTaxCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgMasterTaxCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMasterTaxCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each MasterTaxCodesCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf MasterTaxCodesCol Is GridTemplateColumn Then
                Dim MasterTaxCodesClmn As GridTemplateColumn = TryCast(MasterTaxCodesCol, GridTemplateColumn)
                MasterTaxCodesClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsMasterTaxCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsMasterTaxCodes.Inserted
        If e.Exception Is Nothing Then
            MTCkey = DirectCast(e.Entity, PayrollDetailModel.MASTER_TAX_CODES).MASTER_TAX_ID
        End If
    End Sub

    Protected Sub edsMasterTaxCodes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsMasterTaxCodes.Inserting
        Dim l_Master_Tax_Codes = TryCast(e.Entity, PayrollDetailModel.MASTER_TAX_CODES)
        If l_Master_Tax_Codes IsNot Nothing Then
            l_Master_Tax_Codes.TAX_CODE = l_Master_Tax_Codes.TAX_CODE.Trim.ToUpper
        End If
        If l_Master_Tax_Codes.PTS_INPUT IsNot Nothing Then
            l_Master_Tax_Codes.PTS_INPUT = l_Master_Tax_Codes.PTS_INPUT.Trim.ToUpper
        End If
        If l_Master_Tax_Codes.STATUS IsNot Nothing Then
            l_Master_Tax_Codes.STATUS = l_Master_Tax_Codes.STATUS.Trim.ToUpper
        End If
        If l_Master_Tax_Codes.DESCRIPTION IsNot Nothing Then
            l_Master_Tax_Codes.DESCRIPTION = l_Master_Tax_Codes.DESCRIPTION.ToUpper
        End If
        If l_Master_Tax_Codes.SHORT_DESC IsNot Nothing Then
            l_Master_Tax_Codes.SHORT_DESC = l_Master_Tax_Codes.SHORT_DESC.ToUpper
        End If
    End Sub

    Protected Sub edsMasterTaxCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsMasterTaxCodes.Selecting
        If rgMasterTaxCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgMasterTaxCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsMasterTaxCodes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsMasterTaxCodes.Updated
        If e.Exception Is Nothing Then
            MTCkey = DirectCast(e.Entity, PayrollDetailModel.MASTER_TAX_CODES).MASTER_TAX_ID
        End If
    End Sub

    Protected Sub edsMasterTaxCodes_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsMasterTaxCodes.Updating
        Dim l_Master_Tax_Codes = TryCast(e.Entity, PayrollDetailModel.MASTER_TAX_CODES)
        If l_Master_Tax_Codes IsNot Nothing Then
            l_Master_Tax_Codes.TAX_CODE = l_Master_Tax_Codes.TAX_CODE.Trim.ToUpper
        End If
        If l_Master_Tax_Codes.PTS_INPUT IsNot Nothing Then
            l_Master_Tax_Codes.PTS_INPUT = l_Master_Tax_Codes.PTS_INPUT.Trim.ToUpper
        End If
        If l_Master_Tax_Codes.STATUS IsNot Nothing Then
            l_Master_Tax_Codes.STATUS = l_Master_Tax_Codes.STATUS.Trim.ToUpper
        End If
        If l_Master_Tax_Codes.DESCRIPTION IsNot Nothing Then
            l_Master_Tax_Codes.DESCRIPTION = l_Master_Tax_Codes.DESCRIPTION.ToUpper
        End If
        If l_Master_Tax_Codes.SHORT_DESC IsNot Nothing Then
            l_Master_Tax_Codes.SHORT_DESC = l_Master_Tax_Codes.SHORT_DESC.ToUpper
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
