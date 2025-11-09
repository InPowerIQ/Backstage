
'========================================================================
' Purpose : To Admin Model  in the PayrollCycles
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar         02-Jun-2015    Initial 
''   
'' P.Revathy             08-24-2015      Changes Made For Connection
'' k.k. premKumar         21-sep-2015 ClientKeypress & showfilter & hide filter new inserted  
'' Ramsekar.K           02-Nov-15        Filter Condition - Upper and Lower Case.
''
'' Malathy.S            06-Jun-2016     Revisit
''=======================================================================
''Grid Used
'' 1. rgPayrollCycles  - EntityDataSource - edsPayrollCycles
''
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_PayrollCycles
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim PCyclekey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsPayrollCycles.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
    End Sub

    Protected Sub rgPayrollCycles_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPayrollCycles.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PCyclekey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PRC_ID").ToString
            End If
        End If

        If e.CommandName = "RabindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PCyclekey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgPayrollCycles.AllowFilteringByColumn = False
            ClearFilterExpression(rgPayrollCycles)
            rgPayrollCycles.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgPayrollCycles.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPayrollCycles.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgPayrollCycles.AllowFilteringByColumn = True
            ClearFilterExpression(rgPayrollCycles)
            rgPayrollCycles.Rebind()
            TryCast(rgPayrollCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPayrollCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPayrollCycles.AllowFilteringByColumn = False
            rgPayrollCycles.Rebind()
            TryCast(rgPayrollCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPayrollCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPayrollCycles)
        End If
    End Sub

    Protected Sub rgPayrollCycles_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPayrollCycles.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPayrollCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            'Hide edit and delete button while insert/edit
            If rgPayrollCycles.EditIndexes.Count > 0 Or rgPayrollCycles.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditPayrollCycles").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeletePayrollCycles").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkPayrollCycles"), LinkButton)
                lnkinsBtn.Text = "Edit Payroll Cycle : " + DataBinder.Eval(e.Item.DataItem, "PRC_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkPayrollCycles"), LinkButton)
                lnkinsBtn.Text = "Add Payroll Cycles "
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        'Hide add new record button while insert

        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode And rgPayrollCycles.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(e.Item.FindControl("rtbPayrollCycles"), RadTextBox).Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If e.Item.IsInEditMode And Not rgPayrollCycles.MasterTableView.IsItemInserted Then    '' Update
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(e.Item.FindControl("rtbPayrollCycles"), RadTextBox).Focus()
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If
        End If

    End Sub

    Protected Sub rgPayrollCycles_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPayrollCycles.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPayrollCycles_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPayrollCycles.PreRender
        If PCyclekey = "" Then
            If rgPayrollCycles.Items.Count > 0 And rgPayrollCycles.EditIndexes.Count = 0 And Not rgPayrollCycles.MasterTableView.IsItemInserted And rgPayrollCycles.SelectedIndexes.Count = 0 Then
                rgPayrollCycles.Items(0).Selected = True
                rgPayrollCycles.SelectedIndexes.Add(0)
                rgPayrollCycles.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgPayrollCycles.MasterTableView.FindItemByKeyValue("PRC_ID", Convert.ToInt32(PCyclekey)) IsNot Nothing Then
                rgPayrollCycles.MasterTableView.FindItemByKeyValue("PRC_ID", Convert.ToInt32(PCyclekey)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgPayrollCycles.AllowFilteringByColumn Then
                TryCast(rgPayrollCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgPayrollCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgPayrollCycles.AllowFilteringByColumn Then
                TryCast(rgPayrollCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgPayrollCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgPayrollCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgPayrollCycles.MasterTableView.GetColumn("PRC_CODE").CurrentFilterValue = "" Then
            rgPayrollCycles.MasterTableView.GetColumn("PRC_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgPayrollCycles.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgPayrollCycles.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgPayrollCycles.MasterTableView.GetColumn("PAY_PERIODS_PER_YEAR").CurrentFilterValue = "" Then
            rgPayrollCycles.MasterTableView.GetColumn("PAY_PERIODS_PER_YEAR").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub edsPayrollCycles_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPayrollCycles.Updating
        Dim l_PayrollCode = TryCast(e.Entity, AdminPayrollCycleModel.PAYROLL_CYCLES)
        If l_PayrollCode IsNot Nothing Then
            l_PayrollCode.PRC_CODE = l_PayrollCode.PRC_CODE.ToUpper
            l_PayrollCode.DESCRIPTION = l_PayrollCode.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub edsPayrollCycles_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPayrollCycles.Updated
        If e.Exception Is Nothing Then
            PCyclekey = DirectCast(e.Entity, AdminPayrollCycleModel.PAYROLL_CYCLES).PRC_ID
        End If
    End Sub

    Protected Sub edsPayrollCycles_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPayrollCycles.Inserting
        Dim l_PayrollCode = TryCast(e.Entity, AdminPayrollCycleModel.PAYROLL_CYCLES)
        If l_PayrollCode IsNot Nothing Then
            l_PayrollCode.PRC_CODE = l_PayrollCode.PRC_CODE.ToUpper
            l_PayrollCode.DESCRIPTION = l_PayrollCode.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub edsPayrollCycles_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPayrollCycles.Inserted
        If e.Exception Is Nothing Then
            PCyclekey = DirectCast(e.Entity, AdminPayrollCycleModel.PAYROLL_CYCLES).PRC_ID
        End If
    End Sub

    Protected Sub edsPayrollCycles_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPayrollCycles.Selecting
        If rgPayrollCycles.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPayrollCycles, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgPayrollCycles_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPayrollCycles.ItemInserted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPayrollCycles_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPayrollCycles.ItemUpdated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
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
