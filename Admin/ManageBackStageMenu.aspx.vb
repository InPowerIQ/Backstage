''=======================================================================================================
''
'    Who              When              Purpose
''--------            -------           ------
'' Ashok                                Initial
''
'' Kumar, Anandhi     06-13-2014        To add Roles to Menu using Entity Data Model
''
'' kavi kumar                           To changes in Auto Select First Records
''
'' Bala               16-Sep-15         Added in OnClientKeyPressing for (rcbRole,rcbMenus) combo box.

'' Shankari           02-Nov-15         Filter Changes - Upper Case
''
''  Anandhi           25-Nov-15         Added Menu Name in Attachment Window and also select particular row
''
'' Vignesh            12-Sep-16        Added Stylesheet Link.
''
'' Freeda.S.N         03-Jan-16        Changed ucAttachment to ucClientAttachments  
'' 
'' Saranya.K          07-Nov-2018      Added two columns (Show Report Button?,Default to Trdx?) for Report Conversion 
''=======================================================================================================
'' Grid Used
'' 1.rgMasterMenu    - EntityDataSource    - edsMenu , edsParentMenu
'' 2.rgMenuAccess    - EntityDataSource    - edsRole , sdsRole(SqlDataSource)
''                  
''=======================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class BackMenus
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim MenuName As String = ""
    Dim l_BackStageMenuInsertCount As String = ""
    Dim l_BackStageMenuUpdateCount As String = ""
    Dim l_BackStageRoleCount As String = ""
    Dim RoleName As String = ""
    Dim MenuKey As String = ""
    Dim MenuAccessKey As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsMenu.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "BackstageMenuModel")
        edsRole.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "BackstageMenuModel")
        edsParentMenu.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "BackstageMenuModel")
        con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsRoles.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfRoleEdit.Value = ""
    End Sub

    Protected Sub rgMasterMenu_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMasterMenu.ItemCommand
        Dim cbNeedSepFlag As CheckBox = DirectCast(e.Item.FindControl("ChkNeedSepFlag"), CheckBox)
        Dim ChkViewFlag As CheckBox = DirectCast(e.Item.FindControl("ChkViewFlag"), CheckBox)
        Dim ChkShowRptTypSelOptFlag As CheckBox = DirectCast(e.Item.FindControl("ChkShowRptTypSelOptFlag"), CheckBox)
        Dim ChkDefaultToTrdx As CheckBox = DirectCast(e.Item.FindControl("ChkDefaultToTrdx"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsMenu.InsertParameters("NEED_SEPERATOR_BEFORE_FLAG").DefaultValue = IIf(cbNeedSepFlag.Checked = True, "Y", "N")
            edsMenu.InsertParameters("VIEW_FLAG").DefaultValue = IIf(ChkViewFlag.Checked = True, "Y", "N")
            edsMenu.InsertParameters("SHOW_RPT_TYP_SEL_OPT_FLAG").DefaultValue = IIf(ChkShowRptTypSelOptFlag.Checked = True, "Y", "N")
            edsMenu.InsertParameters("DEFAULT_TO_TRDX").DefaultValue = IIf(ChkDefaultToTrdx.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsMenu.UpdateParameters("NEED_SEPERATOR_BEFORE_FLAG").DefaultValue = IIf(cbNeedSepFlag.Checked = True, "Y", "N")
            edsMenu.UpdateParameters("VIEW_FLAG").DefaultValue = IIf(ChkViewFlag.Checked = True, "Y", "N")
            edsMenu.UpdateParameters("SHOW_RPT_TYP_SEL_OPT_FLAG").DefaultValue = IIf(ChkShowRptTypSelOptFlag.Checked = True, "Y", "N")
            edsMenu.UpdateParameters("DEFAULT_TO_TRDX").DefaultValue = IIf(ChkDefaultToTrdx.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                MenuKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("BAC_MEN_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            MenuKey = ""

        End If
        If e.CommandName = "RowClick" Then
            rgMenuAccess.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgMasterMenu.AllowFilteringByColumn = True
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMenuShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMenuShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgMasterMenu.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgMasterMenu.AllowFilteringByColumn = False
            MenuClearFilter(rgMasterMenu)
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMenuShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMenuShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgMasterMenu.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            MenuClearFilter(rgMasterMenu)
            rgMasterMenu.Rebind()
            rgMasterMenu.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgMasterMenu.Rebind()
        End If
    End Sub

    Protected Sub rgMasterMenu_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgMasterMenu.ItemDataBound
        If TypeOf e.Item Is GridEditableItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide edit and delete button while editing 
            If rgMasterMenu.EditIndexes.Count > 0 Or rgMasterMenu.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("MenuEditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("MenuDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                linkinsBtn.Text = "Edit Menu  : " + DataBinder.Eval(e.Item.DataItem, "MENU_NAME").ToString
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Menu "
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If


            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgMasterMenu.MasterTableView.IsItemInserted Then  ''Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("MENU_NAME").FindControl("rtbBsMenuName"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 10
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 11
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgMasterMenu.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("MENU_NAME").FindControl("rtbBsMenuName"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 10
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 11
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub MenuClearFilter(ByVal filtergrid As RadGrid)
        For Each MenuCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf MenuCol Is GridTemplateColumn Then
                Dim MenuTempCol As GridTemplateColumn = TryCast(MenuCol, GridTemplateColumn)
                MenuTempCol.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub


    Protected Sub rgMasterMenu_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgMasterMenu.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgMasterMenu_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgMasterMenu.ItemInserted

        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        MenuName = TryCast(edititem.FindControl("rtbBsMenuName"), RadTextBox).Text.ToUpper
        If l_BackStageMenuInsertCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            rampManageMenu.Alert(MenuName + " - Menu Name already exists")
        End If

    End Sub

    Protected Sub rgMasterMenu_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgMasterMenu.ItemUpdated
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        MenuName = TryCast(edititem.FindControl("rtbBsMenuName"), RadTextBox).Text.ToUpper
        If l_BackStageMenuUpdateCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            rampManageMenu.Alert(MenuName + " - Menu Name already exists")
        End If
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

    Protected Sub rgMasterMenu_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgMasterMenu.PreRender
        If MenuKey = "" Then

            If rgMasterMenu.MasterTableView.Items.Count <> 0 And rgMasterMenu.SelectedIndexes.Count = 0 And rgMasterMenu.EditIndexes.Count = 0 And Not rgMasterMenu.MasterTableView.IsItemInserted Then
                rgMasterMenu.SelectedIndexes.Add(0)
                rgMasterMenu.MasterTableView.Items(0).Selected = True
                rgMasterMenu.MasterTableView.Items(0).FireCommandEvent("RowClick", "")

            End If
        Else
            If rgMasterMenu.MasterTableView.FindItemByKeyValue("BAC_MEN_ID", Convert.ToInt32(MenuKey)) IsNot Nothing Then
                rgMasterMenu.MasterTableView.FindItemByKeyValue("BAC_MEN_ID", Convert.ToInt32(MenuKey)).Selected = True
                rgMasterMenu.MasterTableView.FindItemByKeyValue("BAC_MEN_ID", Convert.ToInt32(MenuKey)).FireCommandEvent("RowClick", "")
            End If
        End If
        If rgMasterMenu.EditItems.Count <> 0 Then
            rgMasterMenu.SelectedIndexes.Add(rgMasterMenu.EditItems.Item(0).ItemIndex)
            rgMasterMenu.MasterTableView.Items(rgMasterMenu.EditItems.Item(0).ItemIndex).Selected = True
            rgMasterMenu.MasterTableView.Items(rgMasterMenu.EditItems.Item(0).ItemIndex).FireCommandEvent("RowClick", "")

        End If

        If rgMasterMenu.EditIndexes.Count = 1 Or rgMasterMenu.MasterTableView.IsItemInserted Then
            rgMasterMenu.ClientSettings.Selecting.AllowRowSelect = False
            rgMasterMenu.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgMasterMenu.ClientSettings.Selecting.AllowRowSelect = True
            rgMasterMenu.ClientSettings.EnablePostBackOnRowClick = True

        End If

        If rgMasterMenu.MasterTableView.IsItemInserted Or rgMasterMenu.MasterTableView.Items.Count = 0 Then
            rgMenuAccess.Rebind()
        End If

        If rgMasterMenu.AllowFilteringByColumn Then
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMenuShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMenuShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgMasterMenu.AllowFilteringByColumn Then
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMenuShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMenuShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkMenuClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsMenu_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsMenu.Inserted
        If e.Exception Is Nothing Then
            MenuKey = DirectCast(e.Entity, BackstageMenuModel.BACKSTAGE_MENUS).BAC_MEN_ID
        End If
    End Sub


    Protected Sub edsMenu_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsMenu.Inserting
        Dim l_BackStageNew As BackstageMenuModel.BACKSTAGE_MENUS = TryCast(e.Entity, BackstageMenuModel.BACKSTAGE_MENUS)
        If l_BackStageNew IsNot Nothing Then
            Try
                con.Open()

                Dim BackStageQuery As String = "SELECT  " & _
                                                        " COUNT(*) " & _
                                               " FROM " & _
                                                          " BACKSTAGE_MENUS " & _
                                               " WHERE " & _
                                                          "MENU_NAME =  '" & l_BackStageNew.MENU_NAME.Trim.ToUpper & "' "


                cmd = New OracleCommand(BackStageQuery, con)
                l_BackStageMenuInsertCount = cmd.ExecuteScalar()
                If l_BackStageMenuInsertCount <> "0" Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                rampManageMenu.Alert(ex.Message)
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        l_BackStageNew.MENU_NAME = l_BackStageNew.MENU_NAME.Trim.ToUpper
    End Sub

    Protected Sub edsMenu_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsMenu.Updated
        If e.Exception Is Nothing Then
            MenuKey = DirectCast(e.Entity, BackstageMenuModel.BACKSTAGE_MENUS).BAC_MEN_ID
        End If
    End Sub

    Protected Sub edsMenu_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsMenu.Updating
        Dim l_BackStageUpdate As BackstageMenuModel.BACKSTAGE_MENUS = TryCast(e.Entity, BackstageMenuModel.BACKSTAGE_MENUS)
        If l_BackStageUpdate IsNot Nothing Then

            Try
                con.Open()
                Dim BackStageMenuUpdateQuery As String = "SELECT  " & _
                                                                  " COUNT(*) " & _
                                                        " FROM " & _
                                                                  " BACKSTAGE_MENUS " & _
                                                        " WHERE " & _
                                                                " MENU_NAME =  '" & l_BackStageUpdate.MENU_NAME.Trim.ToUpper & "' " & _
                                                                " AND BAC_MEN_ID <> " & l_BackStageUpdate.BAC_MEN_ID & ""

                cmd = New OracleCommand(BackStageMenuUpdateQuery, con)
                l_BackStageMenuUpdateCount = cmd.ExecuteScalar()
                If l_BackStageMenuUpdateCount <> "0" Then
                    e.Cancel = True
                End If

            Catch ex As Exception
                rampManageMenu.Alert(ex.Message)

            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        l_BackStageUpdate.MENU_NAME = l_BackStageUpdate.MENU_NAME.Trim.ToUpper
    End Sub

    Protected Sub rgMenuAccess_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMenuAccess.ItemCommand
        If e.CommandName = "InitInsert" Then
            rgMenuAccess.MasterTableView.GetColumn("RoleEditCommandColumn").Display = True
            hfRoleEdit.Value = "YES"
        End If

        If e.CommandName = "ShowFilter" Then
            rgMenuAccess.AllowFilteringByColumn = True
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgMenuAccess.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgMenuAccess.AllowFilteringByColumn = False
            MenuClearFilter(rgMenuAccess)
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgMenuAccess.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            MenuClearFilter(rgMenuAccess)
            rgMenuAccess.Rebind()
            rgMenuAccess.AllowFilteringByColumn = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                MenuAccessKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("BAC_MEN_ACC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            MenuAccessKey = ""


        End If
        If e.CommandName = "RebindGrid" Then
            '    rgMenuAccess.Rebind()
        End If
    End Sub

    Protected Sub rgMenuAccess_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgMenuAccess.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("RoleEditCommandColumn").Controls(0), ImageButton)

            If rgMenuAccess.MasterTableView.IsItemInserted = True Then
                TryCast(dataItem("RoleDeleteColumn").Controls(0), ImageButton).Visible = False
            End If


            If e.Item.OwnerTableView.IsItemInserted = True Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Role "
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "none")
                imgEdit.Visible = True
            Else
                imgEdit.Visible = False
            End If

            If e.Item.IsInEditMode Then
                imgEdit.Visible = True
            Else
                imgEdit.Visible = False
            End If
        End If

    End Sub

    Protected Sub rgMenuAccess_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgMenuAccess.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgMenuAccess_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgMenuAccess.ItemInserted
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        RoleName = TryCast(e.Item.FindControl("rcbRole"), RadComboBox).SelectedItem.Text
        If l_BackStageRoleCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            rampManageMenu.Alert(RoleName + " - Role already exists")
        End If

    End Sub

    Protected Sub edsRole_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRole.Inserted
        If e.Exception Is Nothing Then
            MenuAccessKey = DirectCast(e.Entity, BackstageMenuModel.BACKSTAGE_MENU_ACCESS).BAC_MEN_ACC_ID
        End If
    End Sub


    Protected Sub edsRole_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsRole.Inserting
        Dim l_BackStageRoleNew As BackstageMenuModel.BACKSTAGE_MENU_ACCESS = TryCast(e.Entity, BackstageMenuModel.BACKSTAGE_MENU_ACCESS)

        If l_BackStageRoleNew IsNot Nothing Then
            Try
                con.Open()

                Dim BackStageRoleQuery As String = "SELECT  " & _
                                                           " COUNT(*) " & _
                                                   " FROM " & _
                                                            " BACKSTAGE_MENU_ACCESS " & _
                                                  " WHERE " & _
                                                            " GRANTED_ROLE =  '" & l_BackStageRoleNew.GRANTED_ROLE & "'  " & _
                                                            "AND BAC_MEN_ID = " & l_BackStageRoleNew.BAC_MEN_ID & ""


                cmd = New OracleCommand(BackStageRoleQuery, con)
                l_BackStageRoleCount = cmd.ExecuteScalar()
                If l_BackStageRoleCount <> "0" Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                rampManageMenu.Alert(ex.Message)
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub edsRole_Selected(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsRole.Selected
        '' edsRole.Where = ""
    End Sub
    Protected Sub edsMenu_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsMenu.Selecting
        If rgMasterMenu.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgMasterMenu, e.DataSource.Where).ToUpper
        End If
    End Sub
    Protected Sub edsRole_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRole.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgMenuAccess.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgMenuAccess, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.BAC_MEN_ID=" & If(rgMasterMenu.SelectedValue Is Nothing, "0", rgMasterMenu.SelectedValue)

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgMasterMenu.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMasterMenu.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMasterMenu.Columns(3).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMasterMenu.Columns(4).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMasterMenu.Columns(5).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMasterMenu.Columns(6).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMasterMenu.Columns(7).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMasterMenu.Columns(8).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMasterMenu.Columns(9).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgMasterMenu.Columns(10).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMenuAccess.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub


    Protected Sub rgMenuAccess_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgMenuAccess.PreRender
        If MenuAccessKey = "" Then
            If rgMenuAccess.MasterTableView.Items.Count <> 0 And rgMenuAccess.SelectedIndexes.Count = 0 And Not rgMenuAccess.MasterTableView.IsItemInserted Then
                rgMenuAccess.SelectedIndexes.Add(0)
                rgMenuAccess.MasterTableView.Items(0).Selected = True
                rgMenuAccess.MasterTableView.Items(0).FireCommandEvent("RowClick", "")

            End If
        Else
            If rgMenuAccess.MasterTableView.FindItemByKeyValue("BAC_MEN_ACC_ID", Convert.ToInt32(MenuAccessKey)) IsNot Nothing Then
                rgMenuAccess.MasterTableView.FindItemByKeyValue("BAC_MEN_ACC_ID", Convert.ToInt32(MenuAccessKey)).Selected = True
                rgMenuAccess.MasterTableView.FindItemByKeyValue("BAC_MEN_ACC_ID", Convert.ToInt32(MenuAccessKey)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgMenuAccess.AllowFilteringByColumn Then
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgMenuAccess.AllowFilteringByColumn Then
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleClearFilter"), LinkButton).Visible = False
        End If
    End Sub


    'Protected Sub btnAttach_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnAttach.Click
    '    MenuKey = TryCast(ucAttachment.FindControl("hfBacMenId"), HiddenField).Value
    '    TryCast(ucAttachment.FindControl("rwAttachment"), RadWindow).VisibleOnPageLoad = True
    '    If MenuKey <> "" Then
    '        If rgMasterMenu.MasterTableView.FindItemByKeyValue("BAC_MEN_ID", Convert.ToInt32(MenuKey)) IsNot Nothing Then
    '            rgMasterMenu.MasterTableView.FindItemByKeyValue("BAC_MEN_ID", Convert.ToInt32(MenuKey)).Selected = True
    '        End If
    '        rgMasterMenu.MasterTableView.Items(rgMasterMenu.SelectedItems(0).ItemIndex).FireCommandEvent("RowClick", "")
    '    End If
    '    Dim MenuName As String = TryCast(rgMasterMenu.MasterTableView.Items(rgMasterMenu.SelectedItems(0).ItemIndex).FindControl("lblBsMenuName"), Label).Text
    '    TryCast(ucAttachment.FindControl("rwAttachment"), RadWindow).Title = "Attachment For Menu: " + MenuName

    'End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
