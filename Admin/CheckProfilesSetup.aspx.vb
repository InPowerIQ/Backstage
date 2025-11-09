'' Purpose : To add Admin/CheckProfileSetup

''      Who                 When           What  
''   ----------          -----------      -------
''  Umamaheshwari         20-05-2015      Initial
''  Ramsekar              18-09-2015      Combobox Changes.    
'' Anandhi               06-Oct-2015     Changed Model Name to increase Performance
'' Ramsekar.K            08-Jun-2016     Revisit Page.   
'' Jeevithamary T        11-Nov-2021     to change the combobox edsBankAccounts into sdsPayRoll.
''=======================================================================
''Entity Used
'' AdminPayrollModel   - EntityModel Name
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_CheckProfilesSetup
    Inherits System.Web.UI.Page
    Dim CPSkey As String
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsBankAccounts.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsCheckProfileSetup.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollModel")
    End Sub

    Protected Sub rgCheckProfileSetup_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCheckProfileSetup.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCheckProfileSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgCheckProfileSetup.EditIndexes.Count > 0 Or rgCheckProfileSetup.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditCheckProfileSetup").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteCheckProfileSetup").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Check Profiles Setup : " + DataBinder.Eval(e.Item.DataItem, "PAYROLL_SERVICE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCheckProfileSetup.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("PAYROLL_SERVICE").FindControl("rcbPayService"), RadComboBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCheckProfileSetup.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
       
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgCheckProfileSetup.MasterTableView.GetColumn("BANK_ACCOUNTS1.BNK_ACC_CODE").CurrentFilterValue = "" Then
            rgCheckProfileSetup.MasterTableView.GetColumn("BANK_ACCOUNTS1.BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCheckProfileSetup.MasterTableView.GetColumn("BANK_ACCOUNTS2.BNK_ACC_CODE").CurrentFilterValue = "" Then
            rgCheckProfileSetup.MasterTableView.GetColumn("BANK_ACCOUNTS2.BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCheckProfileSetup.MasterTableView.GetColumn("BANK_ACCOUNTS3.BNK_ACC_CODE").CurrentFilterValue = "" Then
            rgCheckProfileSetup.MasterTableView.GetColumn("BANK_ACCOUNTS3.BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCheckProfileSetup.MasterTableView.GetColumn("BANK_ACCOUNTS.BNK_ACC_CODE").CurrentFilterValue = "" Then
            rgCheckProfileSetup.MasterTableView.GetColumn("BANK_ACCOUNTS.BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgCheckProfileSetup_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCheckProfileSetup.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                CPSkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CHK_PRO_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            CPSkey = ""
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkUseClientBankFlag As CheckBox = DirectCast(e.Item.FindControl("chkUseClientBankFlag"), CheckBox)

            edsCheckProfileSetup.InsertParameters("USE_CLIENT_BANK_FLAG").DefaultValue = IIf(chkUseClientBankFlag.Checked = True, "Y", "N")

            edsCheckProfileSetup.UpdateParameters("USE_CLIENT_BANK_FLAG").DefaultValue = IIf(chkUseClientBankFlag.Checked = True, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgCheckProfileSetup.AllowFilteringByColumn = True
            ClearFilterExpression(rgCheckProfileSetup)
            rgCheckProfileSetup.Rebind()
            TryCast(rgCheckProfileSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgCheckProfileSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCheckProfileSetup.AllowFilteringByColumn = False
            rgCheckProfileSetup.Rebind()
            TryCast(rgCheckProfileSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgCheckProfileSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgCheckProfileSetup)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgCheckProfileSetup)
            rgCheckProfileSetup.AllowFilteringByColumn = False
            rgCheckProfileSetup.Rebind()
        End If

    End Sub

    Protected Sub rgCheckProfileSetup_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCheckProfileSetup.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCheckProfileSetup_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCheckProfileSetup.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsCheckProfileSetup_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCheckProfileSetup.Inserted
        If e.Exception Is Nothing Then
            CPSkey = DirectCast(e.Entity, AdminPayrollModel.CHECK_PROFILES).CHK_PRO_ID
        End If
    End Sub

    Protected Sub edsCheckProfileSetup_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCheckProfileSetup.Selecting
        If rgCheckProfileSetup.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgCheckProfileSetup, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsCheckProfileSetup_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCheckProfileSetup.Updated
        If e.Exception Is Nothing Then
            CPSkey = DirectCast(e.Entity, AdminPayrollModel.CHECK_PROFILES).CHK_PRO_ID
        End If
    End Sub

    Protected Sub rgCheckProfileSetup_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCheckProfileSetup.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCheckProfileSetup_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCheckProfileSetup.PreRender
        If CPSkey = "" Then
            If rgCheckProfileSetup.Items.Count > 0 And rgCheckProfileSetup.EditIndexes.Count = 0 And Not rgCheckProfileSetup.MasterTableView.IsItemInserted And rgCheckProfileSetup.SelectedIndexes.Count = 0 Then
                rgCheckProfileSetup.Items(0).Selected = True
                rgCheckProfileSetup.SelectedIndexes.Add(0)
            End If
        Else
            If rgCheckProfileSetup.MasterTableView.FindItemByKeyValue("CHK_PRO_ID", Convert.ToInt32(CPSkey)) IsNot Nothing Then
                rgCheckProfileSetup.MasterTableView.FindItemByKeyValue("CHK_PRO_ID", Convert.ToInt32(CPSkey)).Selected = True
            End If
        End If

        If rgCheckProfileSetup.EditIndexes.Count = 1 Or rgCheckProfileSetup.MasterTableView.IsItemInserted Then
            rgCheckProfileSetup.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgCheckProfileSetup.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgCheckProfileSetup.AllowFilteringByColumn Then
            TryCast(rgCheckProfileSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCheckProfileSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCheckProfileSetup.AllowFilteringByColumn Then
            TryCast(rgCheckProfileSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCheckProfileSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCheckProfileSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgCheckProfileSetup, "Check Profile Setup")
        End If
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim InitInsertButton As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        InitInsertButton.Text = "Check Profile Setup"
        InitInsertButton.OnClientClick = "return false"
        InitInsertButton.Style.Add("Cursor", "default")
        GridName.MasterTableView.GetColumn("EditCheckProfileSetup").Visible = False
        GridName.MasterTableView.GetColumn("DeleteCheckProfileSetup").Visible = False
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each CheckProfCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf CheckProfCol Is GridTemplateColumn Then
                Dim CheckProfClmn As GridTemplateColumn = TryCast(CheckProfCol, GridTemplateColumn)
                CheckProfClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
