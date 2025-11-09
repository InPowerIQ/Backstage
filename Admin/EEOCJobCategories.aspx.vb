'========================================================================
' Purpose : To Admin Model in the EeocJobCategories
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar       24-jun-2015     Initial 
''
'' k.k. premKumar       21-sep-2015     ClientKeypress & showfilter & hide filter new inserted
''
'' Vigneshwari          06-Oct-2015     Change the Entity AdminModel to AdmPayrollHRModel
''
'' Ramsekar.K           02-Nov-15       Filter Condition - Upper and Lower Case.
'' 
'' Santhi               06-Jun-2016     Revisit
''
''=======================================================================
''Grid Used
'' 1. rgEeocJobCategories  - EntityDataSource - edsEeocJobCategories
''
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_EeocJobCategories
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim EJCkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsEEOCJobCategories.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollHRModel")
    End Sub

    Protected Sub rgEEOCJobCategories_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEEOCJobCategories.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                EJCkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EEOC_JOB_CAT_ID").ToString
            End If
            If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
                EJCkey = ""
            End If
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgEEOCJobCategories.ClientSettings.Selecting.AllowRowSelect = False
            rgEEOCJobCategories.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgEEOCJobCategories.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgEEOCJobCategories.AllowFilteringByColumn = True
            ClearFilterExpression(rgEEOCJobCategories)
            rgEEOCJobCategories.Rebind()
            TryCast(rgEEOCJobCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgEEOCJobCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEEOCJobCategories.AllowFilteringByColumn = False
            rgEEOCJobCategories.Rebind()
            TryCast(rgEEOCJobCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgEEOCJobCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgEEOCJobCategories)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgEEOCJobCategories)
            rgEEOCJobCategories.AllowFilteringByColumn = False
            rgEEOCJobCategories.Rebind()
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

    Protected Sub rgEEOCJobCategories_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEEOCJobCategories.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgEEOCJobCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgEEOCJobCategories.EditIndexes.Count > 0 Or rgEEOCJobCategories.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditEEOCJobCategories").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteEEOCJobCode").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkEeocJobCatid"), LinkButton)
                lnkinsBtn.Text = "Edit EEOC Job Category: " + DataBinder.Eval(e.Item.DataItem, "EEOC_JOB_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkEeocJobCatid"), LinkButton)
                lnkinsBtn.Text = "Add EEOC Job Category "
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
            If TypeOf e.Item Is GridEditableItem Then
                If e.Item.IsInEditMode And rgEEOCJobCategories.MasterTableView.IsItemInserted Then
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("rtbEEOCJobCode"), RadTextBox).Focus()
                    TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
                If e.Item.IsInEditMode And Not rgEEOCJobCategories.MasterTableView.IsItemInserted Then    '' Update
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("rtbEEOCJobCode"), RadTextBox).Focus()
                    TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If
        End If
    End Sub

    Protected Sub rgEEOCJobCategories_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEEOCJobCategories.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEEOCJobCategories_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEEOCJobCategories.ItemInserted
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

    Protected Sub rgEEOCJobCategories_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEEOCJobCategories.ItemUpdated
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

    Protected Sub edsEEOCJobCategories_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEEOCJobCategories.Inserted
        If e.Exception Is Nothing Then
            EJCkey = DirectCast(e.Entity, AdminPayrollHRModel.EEOC_JOB_CATEGORIES).EEOC_JOB_CAT_ID
        End If
    End Sub

    Protected Sub edsEEOCJobCategories_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsEEOCJobCategories.Inserting
        If e.Exception Is Nothing Then
            Dim l_EEOCJOBCODE = TryCast(e.Entity, AdminPayrollHRModel.EEOC_JOB_CATEGORIES)
            l_EEOCJOBCODE.EEOC_JOB_CODE = l_EEOCJOBCODE.EEOC_JOB_CODE.ToUpper
            l_EEOCJOBCODE.DESCRIPTION = l_EEOCJOBCODE.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub edsEEOCJobCategories_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEEOCJobCategories.Selecting
        If rgEEOCJobCategories.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgEEOCJobCategories, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsEEOCJobCategories_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEEOCJobCategories.Updated
        If e.Exception Is Nothing Then
            EJCkey = DirectCast(e.Entity, AdminPayrollHRModel.EEOC_JOB_CATEGORIES).EEOC_JOB_CAT_ID
        End If
    End Sub

    Protected Sub edsEEOCJobCategories_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsEEOCJobCategories.Updating
        If e.Exception Is Nothing Then
            Dim l_EEOCJOBCODE = TryCast(e.Entity, AdminPayrollHRModel.EEOC_JOB_CATEGORIES)
            l_EEOCJOBCODE.EEOC_JOB_CODE = l_EEOCJOBCODE.EEOC_JOB_CODE.ToUpper
            l_EEOCJOBCODE.DESCRIPTION = l_EEOCJOBCODE.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub rgEEOCJobCategories_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEEOCJobCategories.PreRender
        If EJCkey = "" Then
            If rgEEOCJobCategories.Items.Count > 0 And rgEEOCJobCategories.EditIndexes.Count = 0 And Not rgEEOCJobCategories.MasterTableView.IsItemInserted And rgEEOCJobCategories.SelectedIndexes.Count = 0 Then
                rgEEOCJobCategories.Items(0).Selected = True
                rgEEOCJobCategories.SelectedIndexes.Add(0)
                rgEEOCJobCategories.Items(0).FireCommandEvent("RowClick", "")

            End If
        Else
            If rgEEOCJobCategories.MasterTableView.FindItemByKeyValue("EEOC_JOB_CAT_ID", Convert.ToInt32(EJCkey)) IsNot Nothing Then
                rgEEOCJobCategories.MasterTableView.FindItemByKeyValue("EEOC_JOB_CAT_ID", Convert.ToInt32(EJCkey)).Selected = True
            End If
        End If
        If rgEEOCJobCategories.AllowFilteringByColumn Then
            TryCast(rgEEOCJobCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEEOCJobCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEEOCJobCategories.AllowFilteringByColumn Then
            TryCast(rgEEOCJobCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEEOCJobCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEEOCJobCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgEEOCJobCategories.MasterTableView.GetColumn("EEOC_JOB_CODE").CurrentFilterValue = "" Then
            rgEEOCJobCategories.MasterTableView.GetColumn("EEOC_JOB_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEEOCJobCategories.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgEEOCJobCategories.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Admin_EeocJobCategories_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
