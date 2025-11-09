'========================================================================
''Purpose : To add Role Management

''Who                   When           What
''--------              -------        -----------------------
''Shahithya             26-Aug-14      Initial 
''Shahithya             25-Aug-15      Alignment Changes
'' Bala                 16-Sep-15      Added in OnClientKeyPressing for combo box.
'' Shahithya            06-Oct-2015    Model Name = TreatiesModel
''
'' Saravanan Thangaraj  02-Nov-2015     implemented Show filter and Filter insensitive Implemented
'' Vignesh              12-Sep-2016    Added Stylesheet Link.
''=======================================================================
' Grid Used
' 1. rgOrgRoles  - EntityDataSource - edsOrgRoles
' 2. rgUserRoles - EntityDataSource - edsUserRole,edsOrgUsers
' 3. rgViewRule  - EntityDataSource - edsViewRule,edsGroups
''=======================================================================
Imports Telerik.Web.UI

Partial Class Admin_RoleManagement
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_RleMagnt As String
    Dim l_UsrRle As String
    Dim l_ViewRul As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsOrgRoles.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        edsUserRole.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        edsOrgUsers.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        edsViewRule.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        edsGroups.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
    End Sub

    Protected Sub rgOrgRoles_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgOrgRoles.ItemCommand

        Dim cbVwAlData As CheckBox = DirectCast(e.Item.FindControl("cbVwAlData"), CheckBox)
        Dim CbAwAlEvents As CheckBox = DirectCast(e.Item.FindControl("CbAwAlEvents"), CheckBox)
        Dim cbDefaultRole As CheckBox = DirectCast(e.Item.FindControl("cbDefaultRole"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsOrgRoles.InsertParameters("VIEW_ALL_DATA_FLAG").DefaultValue = IIf(cbVwAlData.Checked = True, "Y", "N")
            edsOrgRoles.InsertParameters("ALLOW_ALL_EVENTS_FLAG").DefaultValue = IIf(CbAwAlEvents.Checked = True, "Y", "N")
            edsOrgRoles.InsertParameters("DEFAULT_ROLE_FLAG").DefaultValue = IIf(cbDefaultRole.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsOrgRoles.UpdateParameters("VIEW_ALL_DATA_FLAG").DefaultValue = IIf(cbVwAlData.Checked = True, "Y", "N")
            edsOrgRoles.UpdateParameters("ALLOW_ALL_EVENTS_FLAG").DefaultValue = IIf(CbAwAlEvents.Checked = True, "Y", "N")
            edsOrgRoles.UpdateParameters("DEFAULT_ROLE_FLAG").DefaultValue = IIf(cbDefaultRole.Checked = True, "Y", "N")
        End If

        ''For row click while inserting  
        If e.CommandName = "InitInsert" Then
            rgOrgRoles.ClientSettings.Selecting.AllowRowSelect = False
            rgOrgRoles.ClientSettings.EnablePostBackOnRowClick = False
            rgUserRoles.ClientSettings.Selecting.AllowRowSelect = False
            rgUserRoles.ClientSettings.EnablePostBackOnRowClick = False
            rgUserRoles.Rebind()
        Else
            rgOrgRoles.ClientSettings.Selecting.AllowRowSelect = True
            rgOrgRoles.ClientSettings.EnablePostBackOnRowClick = True
        End If

        ''For row click while updating
        If e.CommandName = "RowClick" Then
            rgUserRoles.Rebind()
            rgViewRule.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgOrgRoles.AllowFilteringByColumn = True
            TryCast(rgOrgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOrgzRoleshowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOrgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOrgzRoleshowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgOrgRoles.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgOrgRoles.AllowFilteringByColumn = False
            RleMagntClearFilter(rgOrgRoles)
            TryCast(rgOrgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOrgzRoleshowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOrgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOrgzRoleshowFilter"), LinkButton).CommandName = "ShowFilter"
            rgOrgRoles.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            RleMagntClearFilter(rgOrgRoles)
            rgOrgRoles.Rebind()
            rgOrgRoles.AllowFilteringByColumn = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_RleMagnt = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RLE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_RleMagnt = ""
        End If

    End Sub

    Protected Sub RleMagntClearFilter(filtergrid As RadGrid)
        For Each RleMagntCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf RleMagntCol Is GridTemplateColumn Then
                Dim RleMagntClumn As GridTemplateColumn = TryCast(RleMagntCol, GridTemplateColumn)
                RleMagntClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgOrgRoles_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgOrgRoles.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgOrgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgOrgRoles.EditIndexes.Count > 0 Or rgOrgRoles.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("RoleMgmtEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("RoleMgmtDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Organization Role : " + DataBinder.Eval(e.Item.DataItem, "NAME").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkOrgzRoleshowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkOrgzRolesClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkOrgzRoleshowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkOrgzRolesClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgOrgRoles.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbRoleName"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgOrgRoles.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbRoleName"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub edsOrgRoles_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsOrgRoles.Inserted
        If e.Exception Is Nothing Then
            l_RleMagnt = TryCast(e.Entity, TreatiesModel.ORGANIZATION_ROLES).RLE_ID
        End If
    End Sub

    Protected Sub edsOrgRoles_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsOrgRoles.Updated
        If e.Exception Is Nothing Then
            l_RleMagnt = TryCast(e.Entity, TreatiesModel.ORGANIZATION_ROLES).RLE_ID
        End If
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsOrgRoles_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsOrgRoles.Inserting
        Dim l_RoleMa = TryCast(e.Entity, TreatiesModel.ORGANIZATION_ROLES)
        If l_RoleMa IsNot Nothing Then
            l_RoleMa.NAME = l_RoleMa.NAME.Trim
        End If
    End Sub

    Protected Sub rgOrgRoles_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgOrgRoles.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgOrgRoles_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgOrgRoles.ItemInserted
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

    Protected Sub rgOrgRoles_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgOrgRoles.ItemUpdated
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

    Protected Sub rgOrgRoles_PreRender(sender As Object, e As System.EventArgs) Handles rgOrgRoles.PreRender

        If rgOrgRoles.EditItems.Count <> 0 Then
            rgOrgRoles.SelectedIndexes.Add(rgOrgRoles.EditItems.Item(0).ItemIndex)
            rgOrgRoles.MasterTableView.Items(rgOrgRoles.EditItems.Item(0).ItemIndex).Selected = True
            rgOrgRoles.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If l_RleMagnt = "" Then
            If rgOrgRoles.MasterTableView.Items.Count <> 0 And rgOrgRoles.SelectedIndexes.Count = 0 And rgOrgRoles.EditIndexes.Count = 0 And Not rgOrgRoles.MasterTableView.IsItemInserted Then
                rgOrgRoles.SelectedIndexes.Add(0)
                rgOrgRoles.MasterTableView.Items(0).Selected = True
                rgOrgRoles.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgOrgRoles.MasterTableView.FindItemByKeyValue("RLE_ID", Convert.ToInt32(l_RleMagnt)) IsNot Nothing Then
                rgOrgRoles.MasterTableView.FindItemByKeyValue("RLE_ID", Convert.ToInt32(l_RleMagnt)).Selected = True
            End If
        End If

        If rgOrgRoles.EditIndexes.Count = 1 Then
            rgOrgRoles.ClientSettings.Selecting.AllowRowSelect = False
            rgOrgRoles.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If rgOrgRoles.MasterTableView.IsItemInserted Then
            rgUserRoles.Rebind()
            rgViewRule.Rebind()
        End If

        If rgOrgRoles.AllowFilteringByColumn Then
            TryCast(rgOrgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOrgzRoleshowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOrgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOrgzRoleshowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgOrgRoles.AllowFilteringByColumn Then
            TryCast(rgOrgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOrgzRoleshowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgOrgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOrgzRoleshowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOrgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOrgzRolesClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgUserRoles_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgUserRoles.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgUserRoles.AllowFilteringByColumn = True
            TryCast(rgUserRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUsrRoleshowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgUserRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUsrRoleshowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgUserRoles.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgUserRoles.AllowFilteringByColumn = False
            RleMagntClearFilter(rgOrgRoles)
            TryCast(rgUserRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUsrRoleshowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgUserRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUsrRoleshowFilter"), LinkButton).CommandName = "ShowFilter"
            rgUserRoles.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            RleMagntClearFilter(rgOrgRoles)
            rgUserRoles.Rebind()
            rgUserRoles.AllowFilteringByColumn = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_UsrRle = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("USR_RLE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_UsrRle = ""
        End If
    End Sub

    Protected Sub rgUserRoles_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgUserRoles.ItemDataBound
        'To select first record
        If rgUserRoles.MasterTableView.Items.Count <> 0 And rgUserRoles.MasterTableView.IsItemInserted <> True Then
            If rgUserRoles.SelectedIndexes.Count = 0 And rgUserRoles.EditIndexes.Count = 0 Then
                rgUserRoles.SelectedIndexes.Add(0)
                rgUserRoles.MasterTableView.Items(0).Selected = True
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgUserRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            ''To hide edit and delete button  while editing
            If rgUserRoles.EditIndexes.Count > 0 Or rgUserRoles.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("UserRoleEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("UserRoleDeletColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

             '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit User Role : " + DataBinder.Eval(e.Item.DataItem, "ORGANIZATION_USERS.USERNAME").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkUsrRoleshowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkUsrRolesClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkUsrRoleshowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkUsrRolesClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgUserRoles.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbOrgUsers"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgUserRoles.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbOrgUsers"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsUserRole_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_RoleMan = TryCast(e.Entity, TreatiesModel.ORGANIZATION_USERS)
        If l_RoleMan IsNot Nothing Then
            l_RoleMan.USERNAME = l_RoleMan.USERNAME.Trim
        End If
    End Sub

    Protected Sub rgUserRoles_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgUserRoles.ItemInserted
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

    Protected Sub rgUserRoles_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgUserRoles.ItemUpdated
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

    Protected Sub rgUserRoles_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgUserRoles.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgViewRule_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgViewRule.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgViewRule.AllowFilteringByColumn = True
            TryCast(rgViewRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkViewRulshowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgViewRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkViewRulshowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgViewRule.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgViewRule.AllowFilteringByColumn = False
            RleMagntClearFilter(rgViewRule)
            TryCast(rgViewRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkViewRulshowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgViewRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkViewRulshowFilter"), LinkButton).CommandName = "ShowFilter"
            rgViewRule.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            RleMagntClearFilter(rgViewRule)
            rgViewRule.Rebind()
            rgViewRule.AllowFilteringByColumn = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_ViewRul = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("VR_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_ViewRul = ""
        End If
    End Sub

    Protected Sub rgViewRule_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgViewRule.ItemDataBound
        'To select first record
        If rgViewRule.MasterTableView.Items.Count <> 0 And rgViewRule.MasterTableView.IsItemInserted <> True Then
            If rgViewRule.SelectedIndexes.Count = 0 And rgViewRule.EditIndexes.Count = 0 Then
                rgViewRule.SelectedIndexes.Add(0)
                rgViewRule.MasterTableView.Items(0).Selected = True
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgViewRule.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            ''To hide edit and delete button  while editing
            If rgViewRule.EditIndexes.Count > 0 Or rgViewRule.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("ViewRuleEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("ViewRuleDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit View Rule : " + DataBinder.Eval(e.Item.DataItem, "INCLUDE_EXCLUDE_INDICATOR").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkViewRulshowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkViewRulClearFilter"), LinkButton).Visible = False
            ElseIf e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("ViewRuleDeleteColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this View Rules - {0}?');", TryCast(dataItem.FindControl("lblIncExc"), Label).Text)
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkViewRulshowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkViewRulClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If
        End If

        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgViewRule.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbIncExc"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgViewRule.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                'TryCast(item.FindControl("rcbIncExcs"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgViewRule_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgViewRule.ItemInserted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgViewRule_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgViewRule.ItemUpdated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgViewRule_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgViewRule.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsUserRole_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsUserRole.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgUserRoles.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgUserRoles, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.RLE_ID=" & If(rgOrgRoles.SelectedValue Is Nothing, "0", rgOrgRoles.SelectedValue)
    End Sub

    Protected Sub edsViewRule_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsViewRule.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgViewRule.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgViewRule, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.RLE_ID=" & If(rgOrgRoles.SelectedValue Is Nothing, "0", rgOrgRoles.SelectedValue)
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgOrgRoles.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOrgRoles.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOrgRoles.Columns(3).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOrgRoles.Columns(4).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOrgRoles.Columns(5).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgUserRoles.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgUserRoles.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgUserRoles.Columns(3).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgUserRoles.Columns(4).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgViewRule.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgViewRule.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgViewRule.Columns(3).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgUserRoles_PreRender(sender As Object, e As System.EventArgs) Handles rgUserRoles.PreRender
        If rgUserRoles.AllowFilteringByColumn Then
            TryCast(rgUserRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUsrRoleshowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgUserRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUsrRoleshowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgUserRoles.AllowFilteringByColumn Then
            TryCast(rgUserRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUsrRoleshowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgUserRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUsrRoleshowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgUserRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUsrRolesClearFilter"), LinkButton).Visible = False
        End If

        If l_UsrRle = "" Then
            If rgUserRoles.MasterTableView.Items.Count <> 0 And rgUserRoles.MasterTableView.IsItemInserted <> True Then
                If rgUserRoles.SelectedIndexes.Count = 0 And rgUserRoles.EditIndexes.Count = 0 Then
                    rgUserRoles.SelectedIndexes.Add(0)
                    rgUserRoles.MasterTableView.Items(0).Selected = True
                    rgUserRoles.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgUserRoles.MasterTableView.FindItemByKeyValue("USR_RLE_ID", Convert.ToInt32(l_UsrRle)) IsNot Nothing Then
                rgUserRoles.MasterTableView.FindItemByKeyValue("USR_RLE_ID", Convert.ToInt32(l_UsrRle)).Selected = True
            End If
        End If
    End Sub

    Protected Sub rgViewRule_PreRender(sender As Object, e As System.EventArgs) Handles rgViewRule.PreRender
        If rgViewRule.AllowFilteringByColumn Then
            TryCast(rgViewRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkViewRulshowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgViewRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkViewRulshowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgViewRule.AllowFilteringByColumn Then
            TryCast(rgViewRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkViewRulshowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgViewRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkViewRulshowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgViewRule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkViewRulClearFilter"), LinkButton).Visible = False
        End If

        If l_ViewRul = "" Then
            If rgViewRule.MasterTableView.Items.Count <> 0 And rgViewRule.MasterTableView.IsItemInserted <> True Then
                If rgViewRule.SelectedIndexes.Count = 0 And rgViewRule.EditIndexes.Count = 0 Then
                    rgViewRule.SelectedIndexes.Add(0)
                    rgViewRule.MasterTableView.Items(0).Selected = True
                    rgViewRule.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgViewRule.MasterTableView.FindItemByKeyValue("VR_ID", Convert.ToInt32(l_ViewRul)) IsNot Nothing Then
                rgViewRule.MasterTableView.FindItemByKeyValue("VR_ID", Convert.ToInt32(l_ViewRul)).Selected = True
            End If
        End If
    End Sub

    Protected Sub edsOrgRoles_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsOrgRoles.Selecting
        If e.DataSource.Where <> String.Empty Then
            If rgOrgRoles.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgOrgRoles, e.DataSource.Where).ToUpper
            End If
        End If
    End Sub
End Class
