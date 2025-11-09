'========================================================================
' Purpose : To Admin Model in theClient Default GL Codes
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar         23-Jun-2015    Initial 
'' k.k.premkumar          07.10.2015   adminmodel change to adminpayrollcyclemodel
'' Ramsekar.K             02-Nov-15        Filter Condition - Upper and Lower Case.
'' Santhi                 08-Jun-2016    Revisit  
''=======================================================================
''Grid Used
'' 1. rgClientDefaultGLCodes  - EntityDataSource - edsClient Default GL Codes
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_ClientDefaultGlCodes
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim CGCkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsClientDefaultGlCodes.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
        edsERLiabilityGL.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
        edsClientGlCategory.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
    End Sub

    Protected Sub rgClientDefaultGlCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgClientDefaultGlCodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                CGCkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_DEF_PAY_GL_ID").ToString
            End If
            If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
                CGCkey = ""
            End If
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgClientDefaultGlCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgClientDefaultGlCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgClientDefaultGlCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgClientDefaultGlCodes)
            rgClientDefaultGlCodes.Rebind()
            TryCast(rgClientDefaultGlCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgClientDefaultGlCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgClientDefaultGlCodes.AllowFilteringByColumn = False
            rgClientDefaultGlCodes.Rebind()
            TryCast(rgClientDefaultGlCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgClientDefaultGlCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgClientDefaultGlCodes)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgClientDefaultGlCodes)
            rgClientDefaultGlCodes.AllowFilteringByColumn = False
            rgClientDefaultGlCodes.Rebind()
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

    Protected Sub rgClientDefaultGlCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgClientDefaultGlCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgClientDefaultGlCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgClientDefaultGlCodes.EditIndexes.Count > 0 Or rgClientDefaultGlCodes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditClientDefaultGlCodes").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("DeleteClientDefaultGlCodes").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkClientDefaultCode"), LinkButton)
                lnkinsBtn.Text = "Edit Client Default Gl Code: " + DataBinder.Eval(e.Item.DataItem, "GL_TYPE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkClientDefaultCode"), LinkButton)
                lnkinsBtn.Text = "Add Client Default Gl Code "
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode And rgClientDefaultGlCodes.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(e.Item.FindControl("rcbGLTYPE"), RadComboBox).Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If e.Item.IsInEditMode And Not rgClientDefaultGlCodes.MasterTableView.IsItemInserted Then    '' Update
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(e.Item.FindControl("rcbGLTYPE"), RadComboBox).Focus()
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If
        End If
    End Sub

    Protected Sub rgClientDefaultGlCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgClientDefaultGlCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgClientDefaultGlCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgClientDefaultGlCodes.ItemInserted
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

    Protected Sub rgClientDefaultGlCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgClientDefaultGlCodes.ItemUpdated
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

    Protected Sub edsClientDefaultGlCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientDefaultGlCodes.Inserted
        If e.Exception Is Nothing Then
            CGCkey = DirectCast(e.Entity, AdminPayrollCycleModel.CLIENT_DEFAULT_PAYROLL_GL).CLI_DEF_PAY_GL_ID
        End If
    End Sub

    Protected Sub edsClientDefaultGlCodes_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientDefaultGlCodes.Inserting
        If e.Exception Is Nothing Then
            Dim l_ClientDefaultGlCode = TryCast(e.Entity, AdminPayrollCycleModel.CLIENT_DEFAULT_PAYROLL_GL)
            l_ClientDefaultGlCode.GL_NUMBER = l_ClientDefaultGlCode.GL_NUMBER.ToUpper
        End If
    End Sub

    Protected Sub edsClientDefaultGlCodes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientDefaultGlCodes.Selecting
        If rgClientDefaultGlCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgClientDefaultGlCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsClientDefaultGlCodes_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientDefaultGlCodes.Updating
        If e.Exception Is Nothing Then
            Dim l_ClientDefaultGlCode = TryCast(e.Entity, AdminPayrollCycleModel.CLIENT_DEFAULT_PAYROLL_GL)
            l_ClientDefaultGlCode.GL_NUMBER = l_ClientDefaultGlCode.GL_NUMBER.ToUpper
        End If
    End Sub

    Protected Sub edsClientDefaultGlCodes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientDefaultGlCodes.Updated
        If e.Exception Is Nothing Then
            CGCkey = DirectCast(e.Entity, AdminPayrollCycleModel.CLIENT_DEFAULT_PAYROLL_GL).CLI_DEF_PAY_GL_ID
        End If
    End Sub

    Protected Sub rgClientDefaultGlCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgClientDefaultGlCodes.PreRender
        If CGCkey = "" Then
            If rgClientDefaultGlCodes.Items.Count > 0 And rgClientDefaultGlCodes.EditIndexes.Count = 0 And Not rgClientDefaultGlCodes.MasterTableView.IsItemInserted And rgClientDefaultGlCodes.SelectedIndexes.Count = 0 Then
                rgClientDefaultGlCodes.Items(0).Selected = True
                rgClientDefaultGlCodes.SelectedIndexes.Add(0)
                rgClientDefaultGlCodes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgClientDefaultGlCodes.MasterTableView.FindItemByKeyValue("CLI_DEF_PAY_GL_ID", Convert.ToInt32(CGCkey)) IsNot Nothing Then
                rgClientDefaultGlCodes.MasterTableView.FindItemByKeyValue("CLI_DEF_PAY_GL_ID", Convert.ToInt32(CGCkey)).Selected = True
            End If
        End If

        If rgClientDefaultGlCodes.AllowFilteringByColumn Then
            TryCast(rgClientDefaultGlCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgClientDefaultGlCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgClientDefaultGlCodes.AllowFilteringByColumn Then
            TryCast(rgClientDefaultGlCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgClientDefaultGlCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgClientDefaultGlCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgClientDefaultGlCodes.MasterTableView.GetColumn("GL_NUMBER").CurrentFilterValue = "" Then
            rgClientDefaultGlCodes.MasterTableView.GetColumn("GL_NUMBER").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgClientDefaultGlCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgClientDefaultGlCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgClientDefaultGlCodes.MasterTableView.GetColumn("CLIENT_GL_CATEGORY.CATEGORY_CODE").CurrentFilterValue = "" Then
            rgClientDefaultGlCodes.MasterTableView.GetColumn("CLIENT_GL_CATEGORY.CATEGORY_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgClientDefaultGlCodes.MasterTableView.GetColumn("CLIENT_GL_CATEGORY.DESCRIPTION").CurrentFilterValue = "" Then
            rgClientDefaultGlCodes.MasterTableView.GetColumn("CLIENT_GL_CATEGORY.DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Admin_ClientDefaultGlCodes_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
