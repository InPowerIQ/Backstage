'========================================================================
' Purpose : To Admin Model  in the EducationLevels
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar       24-Jun-2015     Initial 
'' k.k. premKumar       21-sep-2015     ClientKeypress & showfilter & hide filter new inserted   
''
'' Malathy              07-Oct-2015     Changed AdminModel to AdminPayrollHRModel
'' Ramsekar.K           02-Nov-15       Filter Condition - Upper and Lower Case.
'' Ramsekar.K           13-Jun-16       Revisit Page
''=======================================================================
''Grid Used
'' 1. rgEducationLevels  - EntityDataSource - edsEducationLevels
''
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_EducationLevels
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim edulevelskey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsEducationLevels.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollHRModel")
    End Sub

    Protected Sub rgEducationLevels_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEducationLevels.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                edulevelskey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EDU_LVL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            edulevelskey = ""
        End If
       
        If e.CommandName = "ShowFilter" Then
            rgEducationLevels.AllowFilteringByColumn = True
            ClearFilterExpression(rgEducationLevels)
            rgEducationLevels.Rebind()
            TryCast(rgEducationLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgEducationLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEducationLevels.AllowFilteringByColumn = False
            rgEducationLevels.Rebind()
            TryCast(rgEducationLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgEducationLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgEducationLevels)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgEducationLevels)
            rgEducationLevels.AllowFilteringByColumn = False
            rgEducationLevels.Rebind()
        End If
    End Sub

    Protected Sub rgEducationLevels_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEducationLevels.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgEducationLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgEducationLevels.EditIndexes.Count > 0 Or rgEducationLevels.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditEducationLevels").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("DeleteEducationLevels").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Education Level : " + DataBinder.Eval(e.Item.DataItem, "EDU_LEVEL_CODE").ToString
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

            If e.Item.IsInEditMode And rgEducationLevels.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(e.Item.FindControl("rtbEducationLevel"), RadTextBox).Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If e.Item.IsInEditMode And Not rgEducationLevels.MasterTableView.IsItemInserted Then    '' Update
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(e.Item.FindControl("rtbEducationLevel"), RadTextBox).Focus()
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each EduLevelCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf EduLevelCol Is GridTemplateColumn Then
                Dim EduLevelClmn As GridTemplateColumn = TryCast(EduLevelCol, GridTemplateColumn)
                EduLevelClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgEducationLevels_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEducationLevels.ItemDeleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEducationLevels_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEducationLevels.ItemInserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEducationLevels_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEducationLevels.ItemUpdated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsEducationLevels_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEducationLevels.Inserted
        If e.Exception Is Nothing Then
            edulevelskey = DirectCast(e.Entity, AdminPayrollHRModel.EDUCATION_LEVELS).EDU_LVL_ID
        End If
    End Sub

    Protected Sub edsEducationLevels_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEducationLevels.Selecting
        If rgEducationLevels.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgEducationLevels, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsEducationLevels_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEducationLevels.Updated
        If e.Exception Is Nothing Then
            edulevelskey = DirectCast(e.Entity, AdminPayrollHRModel.EDUCATION_LEVELS).EDU_LVL_ID
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgEducationLevels.MasterTableView.GetColumn("EDU_LEVEL_CODE").CurrentFilterValue = "" Then
            rgEducationLevels.MasterTableView.GetColumn("EDU_LEVEL_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEducationLevels.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgEducationLevels.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgEducationLevels_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEducationLevels.PreRender
        If edulevelskey = "" Then
            If rgEducationLevels.Items.Count > 0 And rgEducationLevels.EditIndexes.Count = 0 And Not rgEducationLevels.MasterTableView.IsItemInserted And rgEducationLevels.SelectedIndexes.Count = 0 Then
                rgEducationLevels.Items(0).Selected = True
                rgEducationLevels.SelectedIndexes.Add(0)
            End If
        Else
            If rgEducationLevels.MasterTableView.FindItemByKeyValue("EDU_LVL_ID", Convert.ToInt32(edulevelskey)) IsNot Nothing Then
                rgEducationLevels.MasterTableView.FindItemByKeyValue("EDU_LVL_ID", Convert.ToInt32(edulevelskey)).Selected = True
            End If
        End If

        If rgEducationLevels.EditIndexes.Count = 1 Or rgEducationLevels.MasterTableView.IsItemInserted Then
            rgEducationLevels.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgEducationLevels.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgEducationLevels.AllowFilteringByColumn Then
            TryCast(rgEducationLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEducationLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEducationLevels.AllowFilteringByColumn Then
            TryCast(rgEducationLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEducationLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEducationLevels.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Admin_EducationLevels_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
