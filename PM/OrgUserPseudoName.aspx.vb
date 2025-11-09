'=======================================================================================================
'' Purpose : To set Pseudo Name to user

''   Who                    When                What  
'' ----------            -----------           -------
'' Jaiyanthi             29-Jan-2016            Initial
''
'' Jaiyanthi             01-Feb-2016            Added Order By in RadGrid Level.And filter Property set to StartsWith
''
'' Vijaya Vaishnavi.J.M  13-Sep-2016            Add StyleSheet
''=========================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class PM_OrgUserPseudoName
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim OrgUserPsedoKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsPsuedoName.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PMAdminModel")
        sdsOrganizationUsers.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub


    Protected Sub rgPsuedoName_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPsuedoName.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                OrgUserPsedoKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ORG_USR_PSEUDO_NAME_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            OrgUserPsedoKey = ""
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgPsuedoName.ClientSettings.Selecting.AllowRowSelect = False
            rgPsuedoName.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgPsuedoName.ClientSettings.Selecting.AllowRowSelect = True
        End If

        Dim cmdItem As GridCommandItem = DirectCast(rgPsuedoName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

        If e.CommandName = "ShowFilter" Then
            rgPsuedoName.AllowFilteringByColumn = True
            ClearFilterExpression(rgPsuedoName)
            rgPsuedoName.Rebind()
            TryCast(rgPsuedoName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPsuedoName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPsuedoName.AllowFilteringByColumn = False
            rgPsuedoName.Rebind()
            TryCast(rgPsuedoName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPsuedoName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPsuedoName)
        End If
        If e.CommandName = "InitInsert" Then
            rgPsuedoName.AllowFilteringByColumn = False
            ClearFilterExpression(rgPsuedoName)
            rgPsuedoName.MasterTableView.ClearSelectedItems()

        End If
    End Sub

    Protected Sub rgPsuedoName_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPsuedoName.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPsuedoName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing

            If rgPsuedoName.EditIndexes.Count > 0 Or rgPsuedoName.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("PseudoNameEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("PseudoNameDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then '' Edit
                DirectCast(cmdItem.FindControl("lnkPseudoName"), LinkButton).Text = "Edit Pseudo Name: " + DataBinder.Eval(e.Item.DataItem, "PSEUDO_NAME").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkPseudoName"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkPseudoName"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then '' Insert
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkPseudoName"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkPseudoName"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPsuedoName.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbUserName As RadComboBox = TryCast(edititem("ORGANIZATION_USERS.USERNAME").FindControl("rcbUserName"), RadComboBox)
                    rcbUserName.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If


            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPsuedoName.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbPseudoName As RadTextBox = TryCast(edititem("PSEUDO_NAME").FindControl("rtbPseudoName"), RadTextBox)
                    rtbPseudoName.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgPsuedoName_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPsuedoName.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPsuedoName_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPsuedoName.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPsuedoName_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPsuedoName.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPsuedoName_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPsuedoName.PreRender
        If OrgUserPsedoKey = "" Then
            If rgPsuedoName.Items.Count > 0 And rgPsuedoName.EditIndexes.Count = 0 And Not rgPsuedoName.MasterTableView.IsItemInserted And rgPsuedoName.SelectedIndexes.Count = 0 Then
                rgPsuedoName.Items(0).Selected = True
                rgPsuedoName.SelectedIndexes.Add(0)
                rgPsuedoName.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgPsuedoName.MasterTableView.FindItemByKeyValue("ORG_USR_PSEUDO_NAME_ID", Convert.ToInt32(OrgUserPsedoKey)) IsNot Nothing Then
                rgPsuedoName.MasterTableView.FindItemByKeyValue("ORG_USR_PSEUDO_NAME_ID", Convert.ToInt32(OrgUserPsedoKey)).Selected = True
            End If
        End If
        If rgPsuedoName.AllowFilteringByColumn Then
            TryCast(rgPsuedoName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPsuedoName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPsuedoName.AllowFilteringByColumn Then
            TryCast(rgPsuedoName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPsuedoName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPsuedoName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsPsuedoName_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPsuedoName.Inserted
        OrgUserPsedoKey = DirectCast(e.Entity, PMAdmin.ORG_USER_PSEUDO_NAMES).ORG_USR_PSEUDO_NAME_ID
    End Sub

    Protected Sub edsPsuedoName_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPsuedoName.Selecting
        If rgPsuedoName.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgPsuedoName, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsPsuedoName_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPsuedoName.Updated
        OrgUserPsedoKey = DirectCast(e.Entity, PMAdmin.ORG_USER_PSEUDO_NAMES).ORG_USR_PSEUDO_NAME_ID
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgPsuedoName.MasterTableView.GetColumn("ORGANIZATION_USERS.USERNAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPsuedoName.MasterTableView.GetColumn("PSEUDO_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
