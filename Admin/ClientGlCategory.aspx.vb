
'========================================================================
' Purpose : To Admin Model in the Client GL Category 
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar         18-Jun-2015    Initial 
'' k.k. premKumar         21-sep-2015 ClientKeypress & showfilter & hide filter new inserted  
'' Ramsekar.K           02-Nov-15        Filter Condition - Upper and Lower Case.
'' Santhi                 03-Jun-2016    Revisit
''=======================================================================
''Grid Used
'' 1. rgClientGlCategory  - EntityDataSource - edsClientGlCategory
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_ClientGlCategory
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim CGCkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsClientGlCategory.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
    End Sub

    Protected Sub rgClientGlCategory_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgClientGlCategory.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                CGCkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GL_CATEGORY_ID").ToString
            End If

            If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
                CGCkey = ""
            End If
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgClientGlCategory.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgClientGlCategory.ClientSettings.Selecting.AllowRowSelect = True
        End If
        If e.CommandName = "ShowFilter" Then
            rgClientGlCategory.AllowFilteringByColumn = True
            ClearFilterExpression(rgClientGlCategory)
            rgClientGlCategory.Rebind()
            TryCast(rgClientGlCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgClientGlCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgClientGlCategory.AllowFilteringByColumn = False
            rgClientGlCategory.Rebind()
            TryCast(rgClientGlCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgClientGlCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgClientGlCategory)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgClientGlCategory)
            rgClientGlCategory.AllowFilteringByColumn = False
            rgClientGlCategory.Rebind()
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

    Protected Sub rgClientGlCategory_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgClientGlCategory.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgClientGlCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgClientGlCategory.EditIndexes.Count > 0 Or rgClientGlCategory.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditClientGlCategory").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("DeleteClientGlCategory").Controls(0), ImageButton).Visible = False
                End If

                'Hide add new record button while edit 
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkclientglCategoryCode"), LinkButton)
                    lnkinsBtn.Text = "Edit GL Category : " + DataBinder.Eval(e.Item.DataItem, "CATEGORY_CODE").ToString
                    lnkinsBtn.OnClientClick = "return false"
                    lnkinsBtn.Style.Add("Cursor", "default")
                    DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                End If
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkclientglCategoryCode"), LinkButton)
                lnkinsBtn.Text = "Add GL Category "
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
            If TypeOf e.Item Is GridEditableItem Then
                If e.Item.IsInEditMode And rgClientGlCategory.MasterTableView.IsItemInserted Then
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("rtbCategoryCode"), RadTextBox).Focus()
                    TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
                If e.Item.IsInEditMode And Not rgClientGlCategory.MasterTableView.IsItemInserted Then    '' Update
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("rtbCategoryCode"), RadTextBox).Focus()
                    TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If
        End If

    End Sub

    Protected Sub rgClientGlCategory_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgClientGlCategory.ItemDeleted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgClientGlCategory_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgClientGlCategory.ItemInserted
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

    Protected Sub rgClientGlCategory_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgClientGlCategory.ItemUpdated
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

    Protected Sub edsClientGlCategory_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientGlCategory.Inserted
        If e.Exception Is Nothing Then
            CGCkey = DirectCast(e.Entity, AdminPayrollCycleModel.CLIENT_GL_CATEGORY).GL_CATEGORY_ID
        End If
    End Sub

    Protected Sub edsClientGlCategory_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientGlCategory.Inserting
        If e.Exception Is Nothing Then
            Dim l_CLIENTGLCATEGORY = TryCast(e.Entity, AdminPayrollCycleModel.CLIENT_GL_CATEGORY)
            l_CLIENTGLCATEGORY.CATEGORY_CODE = l_CLIENTGLCATEGORY.CATEGORY_CODE.ToUpper
            l_CLIENTGLCATEGORY.DESCRIPTION = l_CLIENTGLCATEGORY.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub edsClientGlCategory_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientGlCategory.Selecting
        If rgClientGlCategory.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgClientGlCategory, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsClientGlCategory_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientGlCategory.Updated
        If e.Exception Is Nothing Then
            CGCkey = DirectCast(e.Entity, AdminPayrollCycleModel.CLIENT_GL_CATEGORY).GL_CATEGORY_ID
        End If

    End Sub

    Protected Sub edsClientGlCategory_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientGlCategory.Updating
        If e.Exception Is Nothing Then
            Dim l_CLIENTGLCATEGORY = TryCast(e.Entity, AdminPayrollCycleModel.CLIENT_GL_CATEGORY)
            l_CLIENTGLCATEGORY.CATEGORY_CODE = l_CLIENTGLCATEGORY.CATEGORY_CODE.ToUpper
            l_CLIENTGLCATEGORY.DESCRIPTION = l_CLIENTGLCATEGORY.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub rgClientGlCategory_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgClientGlCategory.PreRender
        If CGCkey = "" Then
            If rgClientGlCategory.Items.Count > 0 And rgClientGlCategory.EditIndexes.Count = 0 And Not rgClientGlCategory.MasterTableView.IsItemInserted And rgClientGlCategory.SelectedIndexes.Count = 0 Then
                rgClientGlCategory.Items(0).Selected = True
                rgClientGlCategory.SelectedIndexes.Add(0)
                rgClientGlCategory.Items(0).FireCommandEvent("RowClick", "")

            End If
        Else
            If rgClientGlCategory.MasterTableView.FindItemByKeyValue("GL_CATEGORY_ID", Convert.ToInt32(CGCkey)) IsNot Nothing Then
                rgClientGlCategory.MasterTableView.FindItemByKeyValue("GL_CATEGORY_ID", Convert.ToInt32(CGCkey)).Selected = True
            End If
        End If
        If rgClientGlCategory.AllowFilteringByColumn Then
            TryCast(rgClientGlCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgClientGlCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgClientGlCategory.AllowFilteringByColumn Then
            TryCast(rgClientGlCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgClientGlCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgClientGlCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgClientGlCategory.MasterTableView.GetColumn("CATEGORY_CODE").CurrentFilterValue = "" Then
            rgClientGlCategory.MasterTableView.GetColumn("CATEGORY_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgClientGlCategory.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgClientGlCategory.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Admin_ClientGlCategory_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
