
'========================================================================
' Purpose : To Admin Model  in the Hr Reminder Types
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar         25-Jun-2015    Initial 
''   
''Anupriya                24-Aug-2015    ConnectionString changes
'' Kprem                  21-Sep-2015    ClientKeypress&showfilter&Hidefilter
''
''Malathy                07-Oct-2015     Changed AdminModel to AdminPayrollHRModel
''Ramsekar.K             02-Nov-15       Filter Condition - Upper and Lower Case.
''Ramsekar.K             13-Jun-16       Revisit Page
''=======================================================================
''Grid Used
'' 1. rgHrReminderTypes  - EntityDataSource - edsHrReminderTypes
''  
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_HrRemainderTypes
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim hrkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsHrReminderTypes.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollHRModel")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgHRReminderTypes.MasterTableView.GetColumn("HR_REMIND_CODE").CurrentFilterValue = "" Then
            rgHRReminderTypes.MasterTableView.GetColumn("HR_REMIND_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgHRReminderTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgHRReminderTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgHRReminderTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgHRReminderTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                hrkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("HR_REMIND_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            hrkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgHRReminderTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgHRReminderTypes)
            rgHRReminderTypes.Rebind()
            TryCast(rgHRReminderTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgHRReminderTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgHRReminderTypes.AllowFilteringByColumn = False
            rgHRReminderTypes.Rebind()
            TryCast(rgHRReminderTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgHRReminderTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgHRReminderTypes)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgHRReminderTypes)
            rgHRReminderTypes.AllowFilteringByColumn = False
            rgHRReminderTypes.Rebind()
        End If
    End Sub

    Protected Sub rgHrReminderTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgHrReminderTypes.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgHrReminderTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgHrReminderTypes.EditIndexes.Count > 0 Or rgHrReminderTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditHrRemindCode").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("DeleteHrReminderTypes").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit HR Reminder Type : " + DataBinder.Eval(e.Item.DataItem, "HR_REMIND_CODE").ToString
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
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.IsInEditMode And rgHRReminderTypes.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(e.Item.FindControl("rtbHrRemindCode"), RadTextBox).Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If e.Item.IsInEditMode And Not rgHRReminderTypes.MasterTableView.IsItemInserted Then    '' Update
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(e.Item.FindControl("rtbHrRemindCode"), RadTextBox).Focus()
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgHrReminderTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgHrReminderTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgHrReminderTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgHrReminderTypes.ItemInserted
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

    Protected Sub rgHrReminderTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgHrReminderTypes.ItemUpdated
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

    Protected Sub edsHrReminderTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsHrReminderTypes.Selecting
        If rgHRReminderTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgHRReminderTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsHrReminderTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsHrReminderTypes.Inserted
        If e.Exception Is Nothing Then
            hrkey = DirectCast(e.Entity, AdminPayrollHRModel.HR_REMINDER_TYPES).HR_REMIND_ID
        End If
    End Sub

    Protected Sub edsHrReminderTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsHrReminderTypes.Updated
        If e.Exception Is Nothing Then
            hrkey = DirectCast(e.Entity, AdminPayrollHRModel.HR_REMINDER_TYPES).HR_REMIND_ID
        End If
    End Sub

    Protected Sub rgHRReminderTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgHRReminderTypes.PreRender
        If hrkey = "" Then
            If rgHRReminderTypes.Items.Count > 0 And rgHRReminderTypes.EditIndexes.Count = 0 And Not rgHRReminderTypes.MasterTableView.IsItemInserted And rgHRReminderTypes.SelectedIndexes.Count = 0 Then
                rgHRReminderTypes.Items(0).Selected = True
                rgHRReminderTypes.SelectedIndexes.Add(0)
            End If
        Else
            If rgHRReminderTypes.MasterTableView.FindItemByKeyValue("HR_REMIND_ID", Convert.ToInt32(hrkey)) IsNot Nothing Then
                rgHRReminderTypes.MasterTableView.FindItemByKeyValue("HR_REMIND_ID", Convert.ToInt32(hrkey)).Selected = True
            End If
        End If

        If rgHRReminderTypes.EditIndexes.Count = 1 Or rgHRReminderTypes.MasterTableView.IsItemInserted Then
            rgHRReminderTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgHRReminderTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgHRReminderTypes.AllowFilteringByColumn Then
            TryCast(rgHRReminderTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgHRReminderTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgHRReminderTypes.AllowFilteringByColumn Then
            TryCast(rgHRReminderTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgHRReminderTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgHRReminderTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each HRTypeCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf HRTypeCol Is GridTemplateColumn Then
                Dim HRTypeClmn As GridTemplateColumn = TryCast(HRTypeCol, GridTemplateColumn)
                HRTypeClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Admin_HrRemainderTypes_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
