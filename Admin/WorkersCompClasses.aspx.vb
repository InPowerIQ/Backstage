'========================================================================
' Purpose : To Admin Model in the WorkersCompClasses
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' P.KaviKumar          08-Oct-2015     To Split the Model for increase the Performance
'' 
'' Ramsekar.K           02-Nov-2015       Filter Condition - Upper and Lower Case.
''
'' Santhi               07-Jun-2016     Revisit
''
'' Surya K              08-Feb-2019     To add add columns for WY Tax Rate, WA L&I ER Rate, and WA L&I EE Rate to the “Add Workers Comp Class”
''=======================================================================
''Grid Used
'' 1. rgWorkersCompClasses  - EntityDataSource - edsWorkersCompClasses
''
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_WorkersCompClasses
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim wcckey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsWorkersCompClasses.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
    End Sub

    Protected Sub rgWorkersCompClasses_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgWorkersCompClasses.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                wcckey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("WRK_COMP_ID").ToString
            End If

            If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
                wcckey = ""
            End If
        End If

        Dim cbEmployee_Contrib_Flag As CheckBox = DirectCast(e.Item.FindControl("cbEmployee_Contrib_Flag"), CheckBox)
        Dim cbDraft_Flag As CheckBox = DirectCast(e.Item.FindControl("cbDraftFlag"), CheckBox)
        Dim cbTaxable_Flag As CheckBox = DirectCast(e.Item.FindControl("cbTaxable_Flag"), CheckBox)
        Dim cbEmployer_Contrib_Flag As CheckBox = DirectCast(e.Item.FindControl("cbEmployer_Contrib_Flag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsWorkersCompClasses.InsertParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(cbEmployee_Contrib_Flag.Checked = True, "Y", "N")
            edsWorkersCompClasses.InsertParameters("DRAFT_FLAG").DefaultValue = IIf(cbDraft_Flag.Checked = True, "Y", "N")
            edsWorkersCompClasses.InsertParameters("TAXABLE_FLAG").DefaultValue = IIf(cbTaxable_Flag.Checked = True, "Y", "N")
            edsWorkersCompClasses.InsertParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(cbEmployer_Contrib_Flag.Checked = True, "Y", "N")

        ElseIf e.CommandName = "Update" Then
            edsWorkersCompClasses.UpdateParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(cbEmployee_Contrib_Flag.Checked = True, "Y", "N")
            edsWorkersCompClasses.UpdateParameters("DRAFT_FLAG").DefaultValue = IIf(cbDraft_Flag.Checked = True, "Y", "N")
            edsWorkersCompClasses.UpdateParameters("TAXABLE_FLAG").DefaultValue = IIf(cbTaxable_Flag.Checked = True, "Y", "N")
            edsWorkersCompClasses.UpdateParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(cbEmployer_Contrib_Flag.Checked = True, "Y", "N")

        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgWorkersCompClasses.ClientSettings.Selecting.AllowRowSelect = False
            rgWorkersCompClasses.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgWorkersCompClasses.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgWorkersCompClasses.AllowFilteringByColumn = True
            ClearFilterExpression(rgWorkersCompClasses)
            rgWorkersCompClasses.Rebind()
            TryCast(rgWorkersCompClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgWorkersCompClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgWorkersCompClasses.AllowFilteringByColumn = False
            rgWorkersCompClasses.Rebind()
            TryCast(rgWorkersCompClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgWorkersCompClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgWorkersCompClasses)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgWorkersCompClasses)
            rgWorkersCompClasses.AllowFilteringByColumn = False
            rgWorkersCompClasses.Rebind()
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

    Protected Sub rgWorkersCompClasses_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgWorkersCompClasses.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgWorkersCompClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgWorkersCompClasses.EditIndexes.Count > 0 Or rgWorkersCompClasses.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditWorkersCompClasses").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteWorkersCompClasses").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then

                DirectCast(cmdItem.FindControl("lnkWorkersCompClass"), LinkButton).Text = "Edit Workers Comp Class : " + DataBinder.Eval(e.Item.DataItem, "WRK_COMP_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkWorkersCompClass"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkWorkersCompClass"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then

                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkWorkersCompClass"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkWorkersCompClass"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem Then
                If e.Item.IsInEditMode And rgWorkersCompClasses.MasterTableView.IsItemInserted Then
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("rtbWrkCompCode"), RadTextBox).Focus()
                    TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 8
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
                If e.Item.IsInEditMode And Not rgWorkersCompClasses.MasterTableView.IsItemInserted Then    '' Update
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("rtbWrkCompCode"), RadTextBox).Focus()
                    TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 7
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 8
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If
        End If
    End Sub

    Protected Sub edsWorkersCompClasses_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsWorkersCompClasses.Inserted
        If e.Exception Is Nothing Then
            wcckey = DirectCast(e.Entity, AdminPayrollCycleModel.WORKERS_COMP_CLASS).WRK_COMP_ID
        End If
    End Sub

    Protected Sub edsWorkersCompClasses_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsWorkersCompClasses.Inserting
        If e.Exception Is Nothing Then
            Dim l_WorkersCompClasses = TryCast(e.Entity, AdminPayrollCycleModel.WORKERS_COMP_CLASS)
            l_WorkersCompClasses.WRK_COMP_CODE = l_WorkersCompClasses.WRK_COMP_CODE.ToUpper
            l_WorkersCompClasses.DESCRIPTION = l_WorkersCompClasses.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub edsWorkersCompClasses_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsWorkersCompClasses.Selecting
        If rgWorkersCompClasses.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgWorkersCompClasses, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsWorkersCompClasses_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsWorkersCompClasses.Updated
        If e.Exception Is Nothing Then
            wcckey = DirectCast(e.Entity, AdminPayrollCycleModel.WORKERS_COMP_CLASS).WRK_COMP_ID
        End If
    End Sub

    Protected Sub edsWorkersCompClasses_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsWorkersCompClasses.Updating
        If e.Exception Is Nothing Then
            Dim l_WorkersCompClasses = TryCast(e.Entity, AdminPayrollCycleModel.WORKERS_COMP_CLASS)
            l_WorkersCompClasses.WRK_COMP_CODE = l_WorkersCompClasses.WRK_COMP_CODE.ToUpper
            l_WorkersCompClasses.DESCRIPTION = l_WorkersCompClasses.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub rgWorkersCompClasses_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgWorkersCompClasses.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgWorkersCompClasses_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgWorkersCompClasses.ItemInserted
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

    Protected Sub rgWorkersCompClasses_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgWorkersCompClasses.ItemUpdated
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

    Protected Sub rgWorkersCompClasses_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgWorkersCompClasses.PreRender
        If wcckey = "" Then
            If rgWorkersCompClasses.Items.Count > 0 And rgWorkersCompClasses.EditIndexes.Count = 0 And Not rgWorkersCompClasses.MasterTableView.IsItemInserted And rgWorkersCompClasses.SelectedIndexes.Count = 0 Then
                rgWorkersCompClasses.Items(0).Selected = True
                rgWorkersCompClasses.SelectedIndexes.Add(0)
                rgWorkersCompClasses.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgWorkersCompClasses.MasterTableView.FindItemByKeyValue("WRK_COMP_ID", Convert.ToInt32(wcckey)) IsNot Nothing Then
                rgWorkersCompClasses.MasterTableView.FindItemByKeyValue("WRK_COMP_ID", Convert.ToInt32(wcckey)).Selected = True
            End If
        End If
        If rgWorkersCompClasses.AllowFilteringByColumn Then
            TryCast(rgWorkersCompClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgWorkersCompClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgWorkersCompClasses.AllowFilteringByColumn Then
            TryCast(rgWorkersCompClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgWorkersCompClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgWorkersCompClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgWorkersCompClasses.MasterTableView.GetColumn("WRK_COMP_CODE").CurrentFilterValue = "" Then
            rgWorkersCompClasses.MasterTableView.GetColumn("WRK_COMP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgWorkersCompClasses.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgWorkersCompClasses.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgWorkersCompClasses.MasterTableView.GetColumn("WY_WC_TAX_RATE").CurrentFilterValue = "" Then
            rgWorkersCompClasses.MasterTableView.GetColumn("WY_WC_TAX_RATE").CurrentFilterValue = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgWorkersCompClasses.MasterTableView.GetColumn("WA_LI_EE_TAX_RATE").CurrentFilterValue = "" Then
            rgWorkersCompClasses.MasterTableView.GetColumn("WA_LI_EE_TAX_RATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgWorkersCompClasses.MasterTableView.GetColumn("WA_LI_ER_TAX_RATE").CurrentFilterValue = "" Then
            rgWorkersCompClasses.MasterTableView.GetColumn("WA_LI_ER_TAX_RATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub Admin_WorkersCompClasses_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
