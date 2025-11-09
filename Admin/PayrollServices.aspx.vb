''========================================================================
' Purpose : To enter the Payroll Services
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            23-Jun-15        Initial 
'' Ramsekar.K           02-Nov-15        Filter Condition - Upper and Lower Case.
'' Ramsekar.K           03-Jun-16        Revisit Page
'' Keerthana.D          24-Jul-20        To add Txn Category column in rgPayrollServices.
''=======================================================================
''Grid Used
'' 1. rgPayrollServices  - EntityDataSource - edsPayrollServices
''
''=======================================================================


Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_PayrollServices
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim PSkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsPayrollServices.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
        edsPayrollInterfaceGL.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollCycleModel")
    End Sub

    Protected Sub rgPayrollServices_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPayrollServices.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PSkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PAY_SRV_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PSkey = ""
        End If
        
        If e.CommandName = "ShowFilter" Then
            rgPayrollServices.AllowFilteringByColumn = True
            ClearFilterExpression(rgPayrollServices)
            rgPayrollServices.Rebind()
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPayrollServices.AllowFilteringByColumn = False
            rgPayrollServices.Rebind()
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPayrollServices)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgPayrollServices)
            rgPayrollServices.AllowFilteringByColumn = False
            rgPayrollServices.Rebind()
        End If

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each PaySrvCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf PaySrvCol Is GridTemplateColumn Then
                Dim PaySrvClmn As GridTemplateColumn = TryCast(PaySrvCol, GridTemplateColumn)
                PaySrvClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPayrollServices_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPayrollServices.ItemDataBound
        Dim cmdItem As GridCommandItem = DirectCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            'Hide edit and delete button while insert/edit
            If rgPayrollServices.EditIndexes.Count > 0 Or rgPayrollServices.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditPayrollServices").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeletePayrollServices").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Payroll Service : " + DataBinder.Eval(e.Item.DataItem, "PAY_SRV_CODE").ToString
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

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPayrollServices.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("DISPLAY_ORDER").FindControl("rntbSeq"), RadNumericTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPayrollServices.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgPayrollServices.MasterTableView.GetColumn("DISPLAY_ORDER").CurrentFilterValue = "" Then
            rgPayrollServices.MasterTableView.GetColumn("DISPLAY_ORDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPayrollServices.MasterTableView.GetColumn("PAY_SRV_CODE").CurrentFilterValue = "" Then
            rgPayrollServices.MasterTableView.GetColumn("PAY_SRV_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPayrollServices.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgPayrollServices.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPayrollServices.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.DESCRIPTION").CurrentFilterValue = "" Then
            rgPayrollServices.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPayrollServices.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.GL_ACCOUNT").CurrentFilterValue = "" Then
            rgPayrollServices.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.GL_ACCOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsPayrollServices_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPayrollServices.Inserted
        If e.Exception Is Nothing Then
            PSkey = DirectCast(e.Entity, AdminPayrollCycleModel.PAYROLL_SERVICES).PAY_SRV_ID
        End If
    End Sub

    Protected Sub edsPayrollServices_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPayrollServices.Selecting
        If rgPayrollServices.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgPayrollServices, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsPayrollServices_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPayrollServices.Updated
        If e.Exception Is Nothing Then
            PSkey = DirectCast(e.Entity, AdminPayrollCycleModel.PAYROLL_SERVICES).PAY_SRV_ID
        End If
    End Sub

    Protected Sub rgPayrollServices_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPayrollServices.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPayrollServices_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPayrollServices.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPayrollServices_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPayrollServices.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPayrollServices_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPayrollServices.PreRender
        If PSkey = "" Then
            If rgPayrollServices.Items.Count > 0 And rgPayrollServices.EditIndexes.Count = 0 And Not rgPayrollServices.MasterTableView.IsItemInserted And rgPayrollServices.SelectedIndexes.Count = 0 Then
                rgPayrollServices.Items(0).Selected = True
                rgPayrollServices.SelectedIndexes.Add(0)
            End If
        Else
            If rgPayrollServices.MasterTableView.FindItemByKeyValue("PAY_SRV_ID", Convert.ToInt32(PSkey)) IsNot Nothing Then
                rgPayrollServices.MasterTableView.FindItemByKeyValue("PAY_SRV_ID", Convert.ToInt32(PSkey)).Selected = True
            End If
        End If

        If rgPayrollServices.EditIndexes.Count = 1 Or rgPayrollServices.MasterTableView.IsItemInserted Then
            rgPayrollServices.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPayrollServices.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgPayrollServices.AllowFilteringByColumn Then
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPayrollServices.AllowFilteringByColumn Then
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPayrollServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Admin_PayrollServices_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
