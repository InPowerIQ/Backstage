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
'' Who              When           What
''--------        ---------        -------
''
''Uma             19-Aug-15        Fixed issues in alignment
''prem.k          05-oct-15        Changeto Model Name
''Saranya.R       02-Nov-15        Made changes for multiple filter conditions
''Uma             19-Nov-15        changed view only from itemdatabound to preRender, Hide filter on inserting
'' Yogesh R       07-Mar-16        Modified the delete alert message.
'' Yogesh R       10-May-16        Added the If Condition while assigning the CurrentFilter function in Page_PreRender event.
'' Nandhinidevi   02-Dec-16        Fixed issue with grid height.
'' Nandhinidevi   23-Apr-18        Added Project_info and Day-Num column in costing tab.
'' Nandhinidevi   27-Apr-18        Change the grid width.
''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Tools_Payroll_ucPayrollCosting
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim PCkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsCostCenters.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayCostingShiftModel")
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")
        GridName.MasterTableView.Columns.FindByUniqueName("EditCosting").Visible = False
        GridName.MasterTableView.Columns.FindByUniqueName("DeleteCosting").Visible = False
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgCostCenter.MasterTableView.GetColumn("COST_CENTER_CODE").CurrentFilterValue = "" Then
            rgCostCenter.MasterTableView.GetColumn("COST_CENTER_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgCostCenter.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgCostCenter.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgCostCenter_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCostCenter.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PCkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLIENT_COST_CENTER_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PCkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgCostCenter.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgCostCenter.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgCostCenter.AllowFilteringByColumn = False
            ClearCostingFilterExpression(rgCostCenter)
            rgCostCenter.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgCostCenter.AllowFilteringByColumn = True
            ClearCostingFilterExpression(rgCostCenter)
            rgCostCenter.Rebind()
            TryCast(rgCostCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCostCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCostCenter.AllowFilteringByColumn = False
            rgCostCenter.Rebind()
            TryCast(rgCostCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCostCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearCostingFilterExpression(rgCostCenter)
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkActive As CheckBox = DirectCast(e.Item.FindControl("chkActive"), CheckBox)
            edsCostCenters.InsertParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActive.Checked = True, "Y", "N")
            edsCostCenters.UpdateParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActive.Checked = True, "Y", "N")
        End If
    End Sub

    Protected Sub rgCostCenter_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCostCenter.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCostCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgCostCenter.EditIndexes.Count > 0 Or rgCostCenter.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditCosting").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteCosting").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Costing : " + DataBinder.Eval(e.Item.DataItem, "COST_CENTER_CODE").ToString
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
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

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCostCenter.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem("COST_CENTER_CODE").FindControl("rtbCostCenterCode"), RadTextBox).Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCostCenter.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem("COST_CENTER_CODE").FindControl("rtbCostCenterCode"), RadTextBox).Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub edsCostCenters_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCostCenters.Inserted
        If e.Exception Is Nothing Then
            PCkey = DirectCast(e.Entity, PayCostingShiftModel.CLIENT_COST_CENTERS).CLIENT_COST_CENTER_ID
        End If
    End Sub

    Protected Sub edsCostCenters_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCostCenters.Inserting
        Dim l_ClientCost = TryCast(e.Entity, PayCostingShiftModel.CLIENT_COST_CENTERS)
        If l_ClientCost.PROJECT_INFO IsNot Nothing Then
            l_ClientCost.PROJECT_INFO = l_ClientCost.PROJECT_INFO.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsCostCenters_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCostCenters.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdCosting.Value = "", "0", hfPayInfoIdCosting.Value)
        If rgCostCenter.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgCostCenter, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgCostCenter_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCostCenter.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCostCenter_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCostCenter.ItemInserted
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

    Protected Sub rgCostCenter_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCostCenter.ItemUpdated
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

    Protected Sub rgCostCenter_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCostCenter.PreRender
        If PCkey = "" Then
            If rgCostCenter.Items.Count > 0 And rgCostCenter.EditIndexes.Count = 0 And Not rgCostCenter.MasterTableView.IsItemInserted And rgCostCenter.SelectedIndexes.Count = 0 Then
                rgCostCenter.Items(0).Selected = True
                rgCostCenter.SelectedIndexes.Add(0)
            End If
        Else
            If rgCostCenter.MasterTableView.FindItemByKeyValue("CLIENT_COST_CENTER_ID", Convert.ToInt32(PCkey)) IsNot Nothing Then
                rgCostCenter.MasterTableView.FindItemByKeyValue("CLIENT_COST_CENTER_ID", Convert.ToInt32(PCkey)).Selected = True
            End If
        End If

        If rgCostCenter.AllowFilteringByColumn Then
            TryCast(rgCostCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCostCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCostCenter.AllowFilteringByColumn Then
            TryCast(rgCostCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCostCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCostCenter.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgCostCenter, "Costing")
        End If
    End Sub

    Protected Sub edsCostCenters_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCostCenters.Updated
        If e.Exception Is Nothing Then
            PCkey = DirectCast(e.Entity, PayCostingShiftModel.CLIENT_COST_CENTERS).CLIENT_COST_CENTER_ID
        End If
    End Sub

    Public Sub ClearCostingFilterExpression(ByVal filterGrid As RadGrid)
        For Each CostingCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf CostingCol Is GridTemplateColumn Then
                Dim CostingClmn As GridTemplateColumn = TryCast(CostingCol, GridTemplateColumn)
                CostingClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsCostCenters_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCostCenters.Updating
        Dim l_ClientCost = TryCast(e.Entity, PayCostingShiftModel.CLIENT_COST_CENTERS)
        If l_ClientCost.PROJECT_INFO IsNot Nothing Then
            l_ClientCost.PROJECT_INFO = l_ClientCost.PROJECT_INFO.Trim.ToUpper
        End If
    End Sub
End Class
