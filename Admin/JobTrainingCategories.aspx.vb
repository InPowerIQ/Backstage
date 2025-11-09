
'========================================================================
' Purpose : To Admin Model in the JobTrainingCategories
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar       25-jun-2015     Initial 
'' 
'' k.k. premKumar       21-sep-2015     ClientKeypress & showfilter & hide filter new inserted   
''
'' Vigneshwari          06-Oct-2015     Change the Entity AdminModel to AdmPayrollHRModel
''
'' Ramsekar.K           02-Nov-15       Filter Condition - Upper and Lower Case.
''
'' Santhi               06-Jun-2016     Revisit
''=======================================================================
''Grid Used
'' 1. rgJobTrainingCategories  - EntityDataSource - edsJobTrainingCategories
''
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_JobTrainingCategories
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim jtckey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsJobTrainingCategories.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollHRModel")
    End Sub

    Protected Sub rgJobTrainingCategories_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgJobTrainingCategories.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                jtckey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("JOB_TRN_CAT_ID").ToString
            End If

            If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
                jtckey = ""
            End If
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgJobTrainingCategories.ClientSettings.Selecting.AllowRowSelect = False
            rgJobTrainingCategories.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgJobTrainingCategories.ClientSettings.Selecting.AllowRowSelect = True
        End If
        If e.CommandName = "ShowFilter" Then
            rgJobTrainingCategories.AllowFilteringByColumn = True
            ClearFilterExpression(rgJobTrainingCategories)
            rgJobTrainingCategories.Rebind()
            TryCast(rgJobTrainingCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgJobTrainingCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgJobTrainingCategories.AllowFilteringByColumn = False
            rgJobTrainingCategories.Rebind()
            TryCast(rgJobTrainingCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgJobTrainingCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgJobTrainingCategories)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgJobTrainingCategories)
            rgJobTrainingCategories.AllowFilteringByColumn = False
            rgJobTrainingCategories.Rebind()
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

    Protected Sub rgJobTrainingCategories_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgJobTrainingCategories.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgJobTrainingCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgJobTrainingCategories.EditIndexes.Count > 0 Or rgJobTrainingCategories.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditJobTrnCatCode").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("DeleteJobTrnCatCode").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkJobtrncatid"), LinkButton)
                lnkinsBtn.Text = "Edit Job Training Category: " + DataBinder.Eval(e.Item.DataItem, "JOB_TRN_CAT_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkJobtrncatid"), LinkButton)
                lnkinsBtn.Text = "Add Job Training Category "
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
            If TypeOf e.Item Is GridEditableItem Then
                If e.Item.IsInEditMode And rgJobTrainingCategories.MasterTableView.IsItemInserted Then
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("rtbJobTrnCatCode"), RadTextBox).Focus()
                    TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
                If e.Item.IsInEditMode And Not rgJobTrainingCategories.MasterTableView.IsItemInserted Then    '' Update
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("rtbJobTrnCatCode"), RadTextBox).Focus()
                    TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If
        End If

    End Sub

    Protected Sub rgJobTrainingCategories_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgJobTrainingCategories.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgJobTrainingCategories_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgJobTrainingCategories.ItemInserted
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

    Protected Sub rgJobTrainingCategories_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgJobTrainingCategories.ItemUpdated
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

    Protected Sub edsJobTrainingCategories_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsJobTrainingCategories.Inserted
        If e.Exception Is Nothing Then
            jtckey = DirectCast(e.Entity, AdminPayrollHRModel.JOB_TRAINING_CATEGORIES).JOB_TRN_CAT_ID
        End If
    End Sub

    Protected Sub edsJobTrainingCategories_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsJobTrainingCategories.Inserting
        If e.Exception Is Nothing Then
            Dim l_Connjob = TryCast(e.Entity, AdminPayrollHRModel.JOB_TRAINING_CATEGORIES)
            l_Connjob.JOB_TRN_CAT_CODE = l_Connjob.JOB_TRN_CAT_CODE.ToUpper
            l_Connjob.DESCRIPTION = l_Connjob.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub edsJobTrainingCategories_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsJobTrainingCategories.Selecting
        If rgJobTrainingCategories.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgJobTrainingCategories, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsJobTrainingCategories_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsJobTrainingCategories.Updated
        If e.Exception Is Nothing Then
            jtckey = DirectCast(e.Entity, AdminPayrollHRModel.JOB_TRAINING_CATEGORIES).JOB_TRN_CAT_ID
        End If
    End Sub

    Protected Sub edsJobTrainingCategories_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsJobTrainingCategories.Updating
        If e.Exception Is Nothing Then
            Dim l_Connjob = TryCast(e.Entity, AdminPayrollHRModel.JOB_TRAINING_CATEGORIES)
            l_Connjob.JOB_TRN_CAT_CODE = l_Connjob.JOB_TRN_CAT_CODE.ToUpper
            l_Connjob.DESCRIPTION = l_Connjob.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub rgJobTrainingCategories_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgJobTrainingCategories.PreRender
        If jtckey = "" Then
            If rgJobTrainingCategories.Items.Count > 0 And rgJobTrainingCategories.EditIndexes.Count = 0 And Not rgJobTrainingCategories.MasterTableView.IsItemInserted And rgJobTrainingCategories.SelectedIndexes.Count = 0 Then
                rgJobTrainingCategories.Items(0).Selected = True
                rgJobTrainingCategories.SelectedIndexes.Add(0)
                rgJobTrainingCategories.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgJobTrainingCategories.MasterTableView.FindItemByKeyValue("JOB_TRN_CAT_ID", Convert.ToInt32(jtckey)) IsNot Nothing Then
                rgJobTrainingCategories.MasterTableView.FindItemByKeyValue("JOB_TRN_CAT_ID", Convert.ToInt32(jtckey)).Selected = True
            End If
        End If
        If rgJobTrainingCategories.AllowFilteringByColumn Then
            TryCast(rgJobTrainingCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgJobTrainingCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgJobTrainingCategories.AllowFilteringByColumn Then
            TryCast(rgJobTrainingCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgJobTrainingCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgJobTrainingCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgJobTrainingCategories.MasterTableView.GetColumn("JOB_TRN_CAT_CODE").CurrentFilterValue = "" Then
            rgJobTrainingCategories.MasterTableView.GetColumn("JOB_TRN_CAT_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgJobTrainingCategories.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgJobTrainingCategories.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Admin_JobTrainingCategories_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
