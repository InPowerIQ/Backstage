'================================================================================================================================
' Purpose : To Load Payroll Interface

'   Who              When           What
'' --------        -------        -------
'' Siddharth      18-Aug-15        Intial
''
'' Bala           06-Oct-15        Added New Model Changes (PayrollDetailModel) 
''
''Siddharth       11-Nov-15        Implemented the Show filter option and filtering accept the both uppercase, lowercase.
''Ramsekar.K      31-Mar-16        Implemented GRP_NUM column in grid. Alignment and Caption Changes done. 
''Palani          29-Jul-16        Changed Excel Format Xlsx.
''================================================================================================================================
' Grid used.
' 
' 1. rgPayLoadInterface - EntityDataSource - edsPayrlLoadInterface.
'=================================================================================================================================
Imports Telerik.Web.UI

Partial Class Tools_Payroll_ucEmployeeRecords
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsPayInterDetails.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayrollDetailModel")
    End Sub
  
    Protected Sub rgPayInterDetails_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPayInterDetails.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgPayInterDetails.AllowFilteringByColumn = True
            TryCast(rgPayInterDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmpRecordFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPayInterDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmpRecordFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPayInterDetails.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPayInterDetails.AllowFilteringByColumn = False
            EmpRecordsClearFilter(rgPayInterDetails)
            TryCast(rgPayInterDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmpRecordFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPayInterDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmpRecordFilter"), LinkButton).CommandName = "ShowFilter"
            rgPayInterDetails.Rebind()
        ElseIf e.CommandName = "ClearFilter" Or e.CommandName = "Filter" Then
            rgPayInterDetails.MasterTableView.FilterExpression = ""
            EmpRecordsClearFilter(rgPayInterDetails)
            rgPayInterDetails.Rebind()
            rgPayInterDetails.AllowFilteringByColumn = True
        End If

    End Sub

    Protected Sub EmpRecordsClearFilter(filtergrid As RadGrid)
        For Each EmpCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf EmpCol Is GridColumn Then
                Dim EmpClumn As GridColumn = TryCast(EmpCol, GridColumn)
                EmpClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPayInterDetails_PreRender(sender As Object, e As System.EventArgs) Handles rgPayInterDetails.PreRender
        If rgPayInterDetails.MasterTableView.Items.Count <> 0 And rgPayInterDetails.MasterTableView.IsItemInserted <> True Then
            If rgPayInterDetails.SelectedIndexes.Count = 0 And rgPayInterDetails.EditIndexes.Count = 0 Then
                rgPayInterDetails.SelectedIndexes.Add(0)
                rgPayInterDetails.MasterTableView.Items(0).Selected = True
                rgPayInterDetails.Items(0).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgPayInterDetails.AllowFilteringByColumn Then
            TryCast(rgPayInterDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmpRecordFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPayInterDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmpRecordFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPayInterDetails.AllowFilteringByColumn Then
            TryCast(rgPayInterDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmpRecordFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPayInterDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmpRecordFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPayInterDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkEmpRecordClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub edsPayInterDetails_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPayInterDetails.Selecting
        If hfErrField.Value = "True" Then
            e.DataSource.Where += " EXISTS(SELECT 1 FROM pay_inter_load_errors AS pilerr WHERE pilerr.pay_inter_load_det_id=it.pay_inter_load_det_id)"
            hfErrField.Value = "False"
        End If

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgPayInterDetails.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgPayInterDetails, e.DataSource.Where).ToUpper
            End If
        End If

        If hfPayInterHdrID.Value <> "" Then
            e.DataSource.Where += "it.PAY_INTER_LOAD_HDR_ID =" + hfPayInterHdrID.Value
        Else
            e.DataSource.Where += "it.PAY_INTER_LOAD_HDR_ID=0"
        End If
    End Sub
End Class
