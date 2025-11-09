'=====================================================================================
'' Purpose : To Create Commission Interface Accounts.

''   Who                    When                What  
'' ----------            -----------           -------
''  Yogesh               08-Dec-2014           Initial
''
''  Vijayalakshmi        06-Oct-2015           Changed the Entity Model 'AdminModel' as  'AdminBillCommissionModel' and Added AllowRowSelect 
''  Ramsekar.K           02-Nov-2015           Filter Condition - All Changes. 
''  Sridevi K R          27-Jun-2016           Revisit
'======================================================================================
'' Grid Used          
'' 1. rgCommInterAcc -  EntityDataSource - edsComInterAcc
''
''
'=======================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_CommissionInterfaceAccounts
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim comaccid As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsComInterAcc.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminBillCommissionModel")

    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender

        If rgCommInterAcc.MasterTableView.GetColumn("COMM_GL_NUMBER").CurrentFilterValue = "" Then
            rgCommInterAcc.MasterTableView.GetColumn("COMM_GL_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgCommInterAcc.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgCommInterAcc.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub rgCommInterAcc_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCommInterAcc.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                comaccid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("COMM_ACC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            comaccid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgCommInterAcc.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgCommInterAcc.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgCommInterAcc.AllowFilteringByColumn = False
            ClearFilterExpression(rgCommInterAcc)
            rgCommInterAcc.MasterTableView.ClearSelectedItems()
            rgCommInterAcc.Rebind()
        End If

        Dim cmdItem As GridCommandItem = DirectCast(rgCommInterAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgCommInterAcc.AllowFilteringByColumn = True
            ClearFilterExpression(rgCommInterAcc)
            rgCommInterAcc.Rebind()
            TryCast(rgCommInterAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgCommInterAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCommInterAcc.AllowFilteringByColumn = False
            rgCommInterAcc.Rebind()
            TryCast(rgCommInterAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgCommInterAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            rgCommInterAcc.MasterTableView.FilterExpression = ""
            rgCommInterAcc.AllowFilteringByColumn = True
            rgCommInterAcc.Rebind()
            ClearFilterExpression(rgCommInterAcc)
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each CommIntAccCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf CommIntAccCol Is GridTemplateColumn Then
                Dim CommIntAccColumn As GridTemplateColumn = TryCast(CommIntAccCol, GridTemplateColumn)
                CommIntAccColumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgCommInterAcc_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgCommInterAcc.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgCommInterAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgCommInterAcc.EditIndexes.Count > 0 Or rgCommInterAcc.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("ComInterAccEditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("CommInAccDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkCommissionInterface"), LinkButton).Text = "Edit Commission Interface Account : " + DataBinder.Eval(e.Item.DataItem, "COMM_GL_NUMBER").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCommissionInterface"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkCommissionInterface"), LinkButton).Style.Add("Cursor", "default")
            End If


            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCommissionInterface"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkCommissionInterface"), LinkButton).Style.Add("Cursor", "default")
            End If


            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCommInterAcc.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rntbGLNumber As RadNumericTextBox = TryCast(item("COMM_GL_NUMBER").FindControl("rntbGLNumber"), RadNumericTextBox)
                    rntbGLNumber.Focus()
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If


            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCommInterAcc.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rntbGLNumber As RadNumericTextBox = TryCast(item("COMM_GL_NUMBER").FindControl("rntbGLNumber"), RadNumericTextBox)
                    rntbGLNumber.Focus()
                    TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If


    End Sub

    Protected Sub rgCommInterAcc_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCommInterAcc.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCommInterAcc_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCommInterAcc.ItemInserted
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

    Protected Sub rgCommInterAcc_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCommInterAcc.ItemUpdated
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

    Protected Sub rgCommInterAcc_PreRender(sender As Object, e As System.EventArgs) Handles rgCommInterAcc.PreRender
        If comaccid = "" Then
            If rgCommInterAcc.Items.Count > 0 And rgCommInterAcc.EditIndexes.Count = 0 And Not rgCommInterAcc.MasterTableView.IsItemInserted And rgCommInterAcc.SelectedIndexes.Count = 0 Then
                rgCommInterAcc.Items(0).Selected = True
                rgCommInterAcc.SelectedIndexes.Add(0)
            End If
        Else
            If rgCommInterAcc.MasterTableView.FindItemByKeyValue("COMM_ACC_ID", Convert.ToInt32(comaccid)) IsNot Nothing Then
                rgCommInterAcc.MasterTableView.FindItemByKeyValue("COMM_ACC_ID", Convert.ToInt32(comaccid)).Selected = True
            End If

        End If

        If rgCommInterAcc.AllowFilteringByColumn Then
            TryCast(rgCommInterAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCommInterAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCommInterAcc.AllowFilteringByColumn Then
            TryCast(rgCommInterAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCommInterAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCommInterAcc.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsComInterAcc_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsComInterAcc.Selecting
        If rgCommInterAcc.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgCommInterAcc, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsComInterAcc_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsComInterAcc.Inserted
        If e.Exception Is Nothing Then
            comaccid = DirectCast(e.Entity, AdminBillCommissionModel.COMM_INTERFACE_ACCOUNTS).COMM_ACC_ID
        End If
    End Sub

    Protected Sub Admin_CommissionInterfaceAccounts_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub edsComInterAcc_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsComInterAcc.Updated
        If e.Exception Is Nothing Then
            comaccid = DirectCast(e.Entity, AdminBillCommissionModel.COMM_INTERFACE_ACCOUNTS).COMM_ACC_ID
        End If
    End Sub
End Class
