''========================================================================
' Purpose : To enter the Interface GLs
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            22-Jun-15        Initial 
''
'' Anandhi               06-Oct-2015     Changed Model Name to increase Performance
''
'' Malathy              06-Jun-2016     Revisit
''=======================================================================
''Grid Used
'' 1. rgInterfaceGLs  - EntityDataSource - edsInterfaceGLs
''Entity Used
'' AdminPayrollCycleModel   - EntityModel Name
''=======================================================================


Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_InterfaceGLs
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim IGkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsInterfaceGLs.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
    End Sub

    Protected Sub rgInterfaceGLs_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInterfaceGLs.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                IGkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PAY_INT_GL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            IGkey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgInterfaceGLs.AllowFilteringByColumn = False
            ClearFilterExpression(rgInterfaceGLs)
            rgInterfaceGLs.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgInterfaceGLs.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgInterfaceGLs.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgInterfaceGLs.AllowFilteringByColumn = True
            ClearFilterExpression(rgInterfaceGLs)
            rgInterfaceGLs.Rebind()
            TryCast(rgInterfaceGLs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgInterfaceGLs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"


        ElseIf e.CommandName = "RemoveFilter" Then
            rgInterfaceGLs.AllowFilteringByColumn = False
            rgInterfaceGLs.Rebind()
            TryCast(rgInterfaceGLs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgInterfaceGLs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgInterfaceGLs)
        End If
    End Sub

    Protected Sub rgInterfaceGLs_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInterfaceGLs.ItemDataBound
        Dim cmdItem As GridCommandItem = DirectCast(rgInterfaceGLs.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)


            'Hide edit and delete button while insert/edit
            If rgInterfaceGLs.EditIndexes.Count > 0 Or rgInterfaceGLs.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditInterfaceGLs").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.Text = "Edit GL Account : " + DataBinder.Eval(e.Item.DataItem, "GL_ACCOUNT").ToString
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton).Visible = False
            End If
        End If

        'Hide add new record button while insert
        If e.Item.OwnerTableView.IsItemInserted Then
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton).Visible = False
            Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
            lnkAddBtn.OnClientClick = "return false"
            lnkAddBtn.Style.Add("Cursor", "default")
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgInterfaceGLs.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("GL_ACCOUNT").FindControl("rtbGLAccount"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgInterfaceGLs.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("GL_ACCOUNT").FindControl("rtbGLAccount"), RadTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgInterfaceGLs.MasterTableView.GetColumn("GL_ACCOUNT").CurrentFilterValue = "" Then
            rgInterfaceGLs.MasterTableView.GetColumn("GL_ACCOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInterfaceGLs.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgInterfaceGLs.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsInterfaceGLs_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInterfaceGLs.Inserted
        If e.Exception Is Nothing Then
            IGkey = DirectCast(e.Entity, AdminPayrollCycleModel.PAYROLL_INTERFACE_GL).PAY_INT_GL_ID
        End If

    End Sub

    Protected Sub edsInterfaceGLs_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsInterfaceGLs.Inserting
        Dim l_GLAccount = TryCast(e.Entity, AdminPayrollCycleModel.PAYROLL_INTERFACE_GL)
        If l_GLAccount IsNot Nothing Then
            l_GLAccount.DESCRIPTION = l_GLAccount.DESCRIPTION.Trim.ToUpper
            l_GLAccount.GL_ACCOUNT = l_GLAccount.GL_ACCOUNT.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsInterfaceGLs_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsInterfaceGLs.Selecting
        If rgInterfaceGLs.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgInterfaceGLs, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsInterfaceGLs_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInterfaceGLs.Updated
        If e.Exception Is Nothing Then
            IGkey = DirectCast(e.Entity, AdminPayrollCycleModel.PAYROLL_INTERFACE_GL).PAY_INT_GL_ID
        End If

    End Sub

    Protected Sub edsInterfaceGLs_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsInterfaceGLs.Updating
        Dim l_GLAccount = TryCast(e.Entity, AdminPayrollCycleModel.PAYROLL_INTERFACE_GL)
        If l_GLAccount IsNot Nothing Then
            l_GLAccount.DESCRIPTION = l_GLAccount.DESCRIPTION.Trim.ToUpper
            l_GLAccount.GL_ACCOUNT = l_GLAccount.GL_ACCOUNT.Trim.ToUpper
        End If
    End Sub

    Protected Sub rgInterfaceGLs_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgInterfaceGLs.ItemInserted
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

    Protected Sub rgInterfaceGLs_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgInterfaceGLs.ItemUpdated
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

    Protected Sub rgInterfaceGLs_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInterfaceGLs.PreRender
        If IGkey = "" Then
            If rgInterfaceGLs.Items.Count > 0 And rgInterfaceGLs.EditIndexes.Count = 0 And Not rgInterfaceGLs.MasterTableView.IsItemInserted And rgInterfaceGLs.SelectedIndexes.Count = 0 Then
                rgInterfaceGLs.Items(0).Selected = True
                rgInterfaceGLs.SelectedIndexes.Add(0)
                rgInterfaceGLs.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgInterfaceGLs.MasterTableView.FindItemByKeyValue("PAY_INT_GL_ID", Convert.ToInt32(IGkey)) IsNot Nothing Then
                rgInterfaceGLs.MasterTableView.FindItemByKeyValue("PAY_INT_GL_ID", Convert.ToInt32(IGkey)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgInterfaceGLs.AllowFilteringByColumn Then
                TryCast(rgInterfaceGLs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgInterfaceGLs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgInterfaceGLs.AllowFilteringByColumn Then
                TryCast(rgInterfaceGLs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgInterfaceGLs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgInterfaceGLs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
End Class
