'========================================================================
' Purpose : To Admin Model in the EmploymentStatusCodes
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar         17-jun-2015    Initial 
'' Ramsekar.K           02-Nov-15        Filter Condition - Upper and Lower Case.  
'' Santhi               03-Jun-16        Revisit
'' Thamarai Selvi.E     19-Jun-19        Added EEOC flag column       
''=======================================================================
''Grid Used
'' 1. rgEmploymentStatusCodes  - EntityDataSource - edsEmploymentStatusCodes
''
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_EmploymentStatusCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_EmpStaID As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsEmploymentStatusCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
    End Sub

    Protected Sub rgEmploymentStatusCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEmploymentStatusCodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_EmpStaID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EMP_STA_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_EmpStaID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgEmploymentStatusCodes.ClientSettings.Selecting.AllowRowSelect = False
            rgEmploymentStatusCodes.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgEmploymentStatusCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgEmploymentStatusCodes)
            rgEmploymentStatusCodes.AllowFilteringByColumn = False
            rgEmploymentStatusCodes.Rebind()
        End If
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbIncludeInEEOC As CheckBox = DirectCast(e.Item.FindControl("cbIncludeInEEOC"), CheckBox)
            edsEmploymentStatusCodes.InsertParameters("INCLUDED_EEOC_FLAG").DefaultValue = IIf(cbIncludeInEEOC.Checked = True, "Y", "N")
            edsEmploymentStatusCodes.UpdateParameters("INCLUDED_EEOC_FLAG").DefaultValue = IIf(cbIncludeInEEOC.Checked = True, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgEmploymentStatusCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgEmploymentStatusCodes)
            rgEmploymentStatusCodes.Rebind()
            TryCast(rgEmploymentStatusCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgEmploymentStatusCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEmploymentStatusCodes.AllowFilteringByColumn = False
            rgEmploymentStatusCodes.Rebind()
            TryCast(rgEmploymentStatusCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgEmploymentStatusCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgEmploymentStatusCodes)
        End If
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each FilterCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf FilterCol Is GridTemplateColumn Then
                Dim FilterClmn As GridTemplateColumn = TryCast(FilterCol, GridTemplateColumn)
                FilterClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgEmploymentStatusCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEmploymentStatusCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgEmploymentStatusCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgEmploymentStatusCodes.EditIndexes.Count > 0 Or rgEmploymentStatusCodes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditEmploymentStatusCodes").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteEmploymetStatusCodes").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkEmpStatusCodes"), LinkButton)
                lnkinsBtn.Text = "Edit Employment Status Code : " + DataBinder.Eval(e.Item.DataItem, "EMP_STATUS_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkEmpStatusCodes"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkEmpStatusCodes"), LinkButton).Style.Add("Cursor", "default")
            End If
            If TypeOf e.Item Is GridEditableItem Then
                If e.Item.IsInEditMode And rgEmploymentStatusCodes.MasterTableView.IsItemInserted Then
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("rtbEmploymetStatusCodes"), RadTextBox).Focus()
                    TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
                If e.Item.IsInEditMode And Not rgEmploymentStatusCodes.MasterTableView.IsItemInserted Then    '' Update
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("rtbEmploymetStatusCodes"), RadTextBox).Focus()
                    TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgEmploymentStatusCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEmploymentStatusCodes.ItemDeleted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEmploymentStatusCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEmploymentStatusCodes.ItemInserted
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

    Protected Sub rgEmploymentStatusCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEmploymentStatusCodes.ItemUpdated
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

    Protected Sub edsEmploymentStatusCodes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEmploymentStatusCodes.Inserted
        If e.Exception Is Nothing Then
            l_EmpStaID = TryCast(e.Entity, AdminPayrollCycleModel.EMPLOYMENT_STATUS_CODES).EMP_STA_ID
        End If
    End Sub

    Protected Sub edsEmploymentStatusCodes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsEmploymentStatusCodes.Inserting
        If e.Exception Is Nothing Then
            Dim l_EmploymentStatusCodes = TryCast(e.Entity, AdminPayrollCycleModel.EMPLOYMENT_STATUS_CODES)
            l_EmploymentStatusCodes.EMP_STATUS_CODE = l_EmploymentStatusCodes.EMP_STATUS_CODE.ToUpper
            l_EmploymentStatusCodes.DESCRIPTION = l_EmploymentStatusCodes.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub edsEmploymentStatusCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEmploymentStatusCodes.Selecting
        If rgEmploymentStatusCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgEmploymentStatusCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsEmploymentStatusCodes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEmploymentStatusCodes.Updated
        If e.Exception Is Nothing Then
            l_EmpStaID = TryCast(e.Entity, AdminPayrollCycleModel.EMPLOYMENT_STATUS_CODES).EMP_STA_ID
        End If
    End Sub

    Protected Sub edsEmploymentStatusCodes_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsEmploymentStatusCodes.Updating
        If e.Exception Is Nothing Then
            Dim l_EmploymentStatusCodes = TryCast(e.Entity, AdminPayrollCycleModel.EMPLOYMENT_STATUS_CODES)
            l_EmploymentStatusCodes.EMP_STATUS_CODE = l_EmploymentStatusCodes.EMP_STATUS_CODE.ToUpper
            l_EmploymentStatusCodes.DESCRIPTION = l_EmploymentStatusCodes.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub rgEmploymentStatusCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEmploymentStatusCodes.PreRender
        If l_EmpStaID = "" Then
            If rgEmploymentStatusCodes.MasterTableView.Items.Count <> 0 And rgEmploymentStatusCodes.MasterTableView.IsItemInserted <> True Then
                If rgEmploymentStatusCodes.SelectedIndexes.Count = 0 And rgEmploymentStatusCodes.EditIndexes.Count = 0 Then
                    rgEmploymentStatusCodes.SelectedIndexes.Add(0)
                    rgEmploymentStatusCodes.MasterTableView.Items(0).Selected = True
                    rgEmploymentStatusCodes.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgEmploymentStatusCodes.MasterTableView.FindItemByKeyValue("EMP_STA_ID", Convert.ToInt32(l_EmpStaID)) IsNot Nothing Then
                rgEmploymentStatusCodes.MasterTableView.FindItemByKeyValue("EMP_STA_ID", Convert.ToInt32(l_EmpStaID)).Selected = True
            End If
        End If

        If rgEmploymentStatusCodes.AllowFilteringByColumn Then
            TryCast(rgEmploymentStatusCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEmploymentStatusCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEmploymentStatusCodes.AllowFilteringByColumn Then
            TryCast(rgEmploymentStatusCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEmploymentStatusCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEmploymentStatusCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgEmploymentStatusCodes.MasterTableView.GetColumn("EMP_STATUS_CODE").CurrentFilterValue = "" Then
            rgEmploymentStatusCodes.MasterTableView.GetColumn("EMP_STATUS_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEmploymentStatusCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgEmploymentStatusCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEmploymentStatusCodes.MasterTableView.GetColumn("INCLUDED_EEOC_FLAG").CurrentFilterValue = "" Then
            rgEmploymentStatusCodes.MasterTableView.GetColumn("INCLUDED_EEOC_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Admin_EmploymentStatusCodes_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
