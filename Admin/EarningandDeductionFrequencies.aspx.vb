
'========================================================================
' Purpose : To Admin Model in the EarningandDeductionFrequencies
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar         26-jun-2015    Initial 
'' Ramsekar.K           02-Nov-15        Filter Condition - Upper and Lower Case.  
'' Ramsekar.K           07-Jun-16        Revisit Page.    
''=======================================================================
''Grid Used
'' 1. rgEarningandDeductionFrequencies  - EntityDataSource - edsEarningandDeductionFrequencies
''
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_EarningandDeductionFrequencies
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim EDFKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsEarningandDeductionFrequencies.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
    End Sub

    Protected Sub rgEarningandDeductionFrequencies_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEarningandDeductionFrequencies.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                EDFKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EARN_DED_FRQ_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            EDFKey = ""
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbEarn_Deduction_Flag As CheckBox = DirectCast(e.Item.FindControl("cbEarn_Deduction_Flag"), CheckBox)
            Dim cbLimit_Flag As CheckBox = DirectCast(e.Item.FindControl("cbLimit_Flag"), CheckBox)

            edsEarningandDeductionFrequencies.InsertParameters("EARN_DEDUCTION_FLAG").DefaultValue = IIf(cbEarn_Deduction_Flag.Checked = True, "Y", "N")
            edsEarningandDeductionFrequencies.InsertParameters("LIMIT_FLAG").DefaultValue = IIf(cbLimit_Flag.Checked = True, "Y", "N")

            edsEarningandDeductionFrequencies.UpdateParameters("EARN_DEDUCTION_FLAG").DefaultValue = IIf(cbEarn_Deduction_Flag.Checked = True, "Y", "N")
            edsEarningandDeductionFrequencies.UpdateParameters("LIMIT_FLAG").DefaultValue = IIf(cbLimit_Flag.Checked = True, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgEarningandDeductionFrequencies.AllowFilteringByColumn = True
            ClearFilterExpression(rgEarningandDeductionFrequencies)
            rgEarningandDeductionFrequencies.Rebind()
            TryCast(rgEarningandDeductionFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgEarningandDeductionFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEarningandDeductionFrequencies.AllowFilteringByColumn = False
            rgEarningandDeductionFrequencies.Rebind()
            TryCast(rgEarningandDeductionFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgEarningandDeductionFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgEarningandDeductionFrequencies)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgEarningandDeductionFrequencies)
            rgEarningandDeductionFrequencies.AllowFilteringByColumn = False
            rgEarningandDeductionFrequencies.Rebind()
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each EarnDedCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf EarnDedCol Is GridTemplateColumn Then
                Dim EarnDedClmn As GridTemplateColumn = TryCast(EarnDedCol, GridTemplateColumn)
                EarnDedClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgEarningandDeductionFrequencies_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEarningandDeductionFrequencies.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgEarningandDeductionFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgEarningandDeductionFrequencies.EditIndexes.Count > 0 Or rgEarningandDeductionFrequencies.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditEarningandDeductionFrequencies").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteEarningandDeductionFrequencies").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Earning and Deduction Frequency : " + DataBinder.Eval(e.Item.DataItem, "FRQ_CODE").ToString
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

            If e.Item.IsInEditMode And rgEarningandDeductionFrequencies.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem("FRQ_CODE").FindControl("rtbFrequency"), RadTextBox).Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If e.Item.IsInEditMode And Not rgEarningandDeductionFrequencies.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgEarningandDeductionFrequencies.MasterTableView.GetColumn("FRQ_CODE").CurrentFilterValue = "" Then
            rgEarningandDeductionFrequencies.MasterTableView.GetColumn("FRQ_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEarningandDeductionFrequencies.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgEarningandDeductionFrequencies.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgEarningandDeductionFrequencies_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEarningandDeductionFrequencies.ItemDeleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEarningandDeductionFrequencies_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEarningandDeductionFrequencies.ItemInserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEarningandDeductionFrequencies_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEarningandDeductionFrequencies.ItemUpdated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInEditMode = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsEarningandDeductionFrequencies_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEarningandDeductionFrequencies.Inserted
        If e.Exception Is Nothing Then
            EDFKey = DirectCast(e.Entity, AdminPayrollCycleModel.EARN_DED_FREQUENCIES).EARN_DED_FRQ_ID
        End If
    End Sub

    Protected Sub edsEarningandDeductionFrequencies_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEarningandDeductionFrequencies.Updated
        If e.Exception Is Nothing Then
            EDFKey = DirectCast(e.Entity, AdminPayrollCycleModel.EARN_DED_FREQUENCIES).EARN_DED_FRQ_ID
        End If
    End Sub

    Protected Sub edsEarningandDeductionFrequencies_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEarningandDeductionFrequencies.Selecting
        If rgEarningandDeductionFrequencies.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgEarningandDeductionFrequencies, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgEarningandDeductionFrequencies_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEarningandDeductionFrequencies.PreRender
        If EDFKey = "" Then
            If rgEarningandDeductionFrequencies.Items.Count > 0 And rgEarningandDeductionFrequencies.EditIndexes.Count = 0 And Not rgEarningandDeductionFrequencies.MasterTableView.IsItemInserted And rgEarningandDeductionFrequencies.SelectedIndexes.Count = 0 Then
                rgEarningandDeductionFrequencies.Items(0).Selected = True
                rgEarningandDeductionFrequencies.SelectedIndexes.Add(0)
            End If
        Else
            If rgEarningandDeductionFrequencies.MasterTableView.FindItemByKeyValue("EARN_DED_FRQ_ID", Convert.ToInt32(EDFKey)) IsNot Nothing Then
                rgEarningandDeductionFrequencies.MasterTableView.FindItemByKeyValue("EARN_DED_FRQ_ID", Convert.ToInt32(EDFKey)).Selected = True
            End If
        End If

        If rgEarningandDeductionFrequencies.EditIndexes.Count = 1 Or rgEarningandDeductionFrequencies.MasterTableView.IsItemInserted Then
            rgEarningandDeductionFrequencies.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgEarningandDeductionFrequencies.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgEarningandDeductionFrequencies.AllowFilteringByColumn Then
            TryCast(rgEarningandDeductionFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEarningandDeductionFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEarningandDeductionFrequencies.AllowFilteringByColumn Then
            TryCast(rgEarningandDeductionFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEarningandDeductionFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEarningandDeductionFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Admin_EarningandDeductionFrequencies_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
