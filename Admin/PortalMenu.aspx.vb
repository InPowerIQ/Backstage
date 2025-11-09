''=======================================================================================================
''
'    Who              When            Purpose
''--------            -------         ------
'' Ashok              03-31-2015       Initial
'' P.Revathy          08-24-2015      Changes Made For Connection
'' Sethupathi         10-08-2015      AdminPortalModel
''
'' Bala               02-Nov-2015     Done changes for case sensitivity in entity grid filter, commanditemtemplate alignment.
'' Ramsekar.K         28-Jun-2016     Revisit Page.     
''
'' Dhamu                28-Aug-2017     Changed DISP_SEQ max length 5 from 3
''
'' Karthika R         12-Apr-2019     Added two columns (Show Report Button?,Default to Trdx?) for Report Conversion 
''=======================================================================================================
'' Grid Used
'' 1.rgMasterMenu    - EntityDataSource    - edsMenu , edsParentMenu
'' 2.rgMenuAccess    - EntityDataSource    - edsRole , sdsRole(SqlDataSource)
'' 3.rgAdminServices - EntityDataSource    - edsAdminServices, sdsAdminServices(SqlDataSource)
''                  
''=======================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_PortalMenu
    Inherits System.Web.UI.Page
    Dim PortMnukey As String
    Dim PortRolekey As String
    Dim MnuAdmSrvkey As String
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim l_PortalMenuInsertCount As String = ""
    Dim l_PortalMenuUpdateCount As String = ""
    Dim l_PortalAdminCount As String = ""
    Dim MenuName As String = ""
    Dim RoleName As String = ""
    Dim AdminName As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsMenu.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPortalModel")
        edsParentMenu.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPortalModel")
        edsRole.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPortalModel")
        edsAdminServices.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPortalModel")
        sdsRoles.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsAdminServices.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub rgMasterMenu_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMasterMenu.ItemCommand

        If e.CommandName = "RowClick" Then
            rgMenuAccess.Rebind()
            rgAdminServices.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PortMnukey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PORT_MENU_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PortMnukey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgMasterMenu.AllowFilteringByColumn = True
            ClearFilterExpression(rgMasterMenu)
            rgMasterMenu.Rebind()
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalMenuShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalMenuShwFiltr"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgMasterMenu.AllowFilteringByColumn = False
            rgMasterMenu.Rebind()
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalMenuShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalMenuShwFiltr"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgMasterMenu)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgMasterMenu)
            rgMasterMenu.AllowFilteringByColumn = False
            rgMasterMenu.Rebind()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbSportsEdit As CheckBox = DirectCast(e.Item.FindControl("cbSportsEdit"), CheckBox)
            Dim cbMenuEdit As CheckBox = DirectCast(e.Item.FindControl("cbMenuEdit"), CheckBox)
            Dim cbEmployeeEdit As CheckBox = DirectCast(e.Item.FindControl("cbEmployeeEdit"), CheckBox)
            Dim cbTermEdit As CheckBox = DirectCast(e.Item.FindControl("cbTermEdit"), CheckBox)
            Dim cbShowRptTypSelOptFlag As CheckBox = DirectCast(e.Item.FindControl("cbShowRptTypSelOptFlag"), CheckBox)
            Dim cbDefaultToTrdx As CheckBox = DirectCast(e.Item.FindControl("cbDefaultToTrdx"), CheckBox)

            edsMenu.InsertParameters("SPORTS_CONTEXT_FLAG").DefaultValue = IIf(cbSportsEdit.Checked, "Y", "N")
            edsMenu.InsertParameters("SHOW_MENU_IN_PORTAL").DefaultValue = IIf(cbMenuEdit.Checked, "Y", "N")
            edsMenu.InsertParameters("EMPLOYEE_CONTEXT_FLAG").DefaultValue = IIf(cbEmployeeEdit.Checked, "Y", "N")
            edsMenu.InsertParameters("SHOW_TERM_EMP").DefaultValue = IIf(cbTermEdit.Checked, "Y", "N")
            edsMenu.InsertParameters("SHOW_RPT_TYP_SEL_OPT_FLAG").DefaultValue = IIf(cbShowRptTypSelOptFlag.Checked, "Y", "N")
            edsMenu.InsertParameters("DEFAULT_TO_TRDX").DefaultValue = IIf(cbDefaultToTrdx.Checked, "Y", "N")

            edsMenu.UpdateParameters("SPORTS_CONTEXT_FLAG").DefaultValue = IIf(cbSportsEdit.Checked, "Y", "N")
            edsMenu.UpdateParameters("SHOW_MENU_IN_PORTAL").DefaultValue = IIf(cbMenuEdit.Checked, "Y", "N")
            edsMenu.UpdateParameters("EMPLOYEE_CONTEXT_FLAG").DefaultValue = IIf(cbEmployeeEdit.Checked, "Y", "N")
            edsMenu.UpdateParameters("SHOW_TERM_EMP").DefaultValue = IIf(cbTermEdit.Checked, "Y", "N")
            edsMenu.UpdateParameters("SHOW_RPT_TYP_SEL_OPT_FLAG").DefaultValue = IIf(cbShowRptTypSelOptFlag.Checked, "Y", "N")
            edsMenu.UpdateParameters("DEFAULT_TO_TRDX").DefaultValue = IIf(cbDefaultToTrdx.Checked, "Y", "N")
        End If
    End Sub

    Protected Sub ClearFilterExpression(ByVal filtergrid As RadGrid)
        For Each PortMnuCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf PortMnuCol Is GridColumn Then
                Dim PortMnuClmn As GridColumn = TryCast(PortMnuCol, GridColumn)
                PortMnuClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgMasterMenu_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgMasterMenu.ItemDataBound
        If TypeOf e.Item Is GridEditableItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide edit and delete button while editing 
            If rgMasterMenu.EditIndexes.Count > 0 Or rgMasterMenu.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("MenuEditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("MenuDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Portal Menu : " + DataBinder.Eval(e.Item.DataItem, "MENU_NAME").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAdmPortalMenuShwFiltr"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAdmPortMenuClrFiltr"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAdmPortalMenuShwFiltr"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAdmPortMenuClrFiltr"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgMasterMenu.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("DISP_SEQ").FindControl("rntbDispSeq"), RadNumericTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 13
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 14
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgMasterMenu.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 13
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 14
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgMasterMenu_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgMasterMenu.ItemDeleted
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        MenuName = TryCast(dataitem.FindControl("lblBsMenuName"), Label).Text.ToUpper
        '' If Dependent records exist, give error message, while trying to delete the reocrd
        If Not e.Exception Is Nothing Then
            If e.Exception.InnerException.Message.Contains("ORA-02292") Then
                e.ExceptionHandled = True
                ramPortalMenu.Alert("Cannot delete the record-'" + MenuName + "', since it has dependency.")
            End If
        End If
    End Sub

    Protected Sub rgMasterMenu_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgMasterMenu.ItemInserted
        '' Convert Menu name to Uppercase when inserted into database
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        MenuName = TryCast(edititem.FindControl("rtbBsMenuName"), RadTextBox).Text.ToUpper
        If l_PortalMenuInsertCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            ramPortalMenu.Alert(MenuName + " - Menu Name already exists")
        End If
    End Sub

    Protected Sub rgMasterMenu_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgMasterMenu.ItemUpdated
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        '' Convert Menu name to Uppercase when updated into database
        MenuName = TryCast(edititem.FindControl("rtbBsMenuName"), RadTextBox).Text.ToUpper
        If l_PortalMenuUpdateCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            ramPortalMenu.Alert(MenuName + " - Menu Name already exists")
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
        If PortMnukey = "" Then
            If rgMasterMenu.MasterTableView.Items.Count <> 0 And rgMasterMenu.SelectedItems.Count = 0 And rgMasterMenu.EditItems.Count = 0 And Not rgMasterMenu.MasterTableView.IsItemInserted Then
                rgMasterMenu.SelectedIndexes.Add(0)
                rgMasterMenu.Items(0).Selected = True
                rgMasterMenu.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgMasterMenu.MasterTableView.FindItemByKeyValue("PORT_MENU_ID", Convert.ToInt32(PortMnukey)) IsNot Nothing Then
                rgMasterMenu.MasterTableView.FindItemByKeyValue("PORT_MENU_ID", Convert.ToInt32(PortMnukey)).Selected = True
                rgMasterMenu.MasterTableView.FindItemByKeyValue("PORT_MENU_ID", Convert.ToInt32(PortMnukey)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgMasterMenu.MasterTableView.IsItemInserted Or rgMasterMenu.MasterTableView.Items.Count = 0 Then
            rgMenuAccess.Rebind()
            rgAdminServices.Rebind()
        End If

        If rgMasterMenu.EditIndexes.Count = 1 Or rgMasterMenu.MasterTableView.IsItemInserted Then
            rgMasterMenu.ClientSettings.Selecting.AllowRowSelect = False
            rgMasterMenu.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgMasterMenu.ClientSettings.Selecting.AllowRowSelect = True
            rgMasterMenu.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If rgMasterMenu.AllowFilteringByColumn Then
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalMenuShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalMenuShwFiltr"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgMasterMenu.AllowFilteringByColumn Then
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalMenuShwFiltr"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalMenuShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgMasterMenu.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortMenuClrFiltr"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsMenu_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsMenu.Inserted
        If e.Exception Is Nothing Then
            PortMnukey = DirectCast(e.Entity, AdminPortalModel.PORTAL_MENU).PORT_MENU_ID
        End If
    End Sub

    Protected Sub edsMenu_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsMenu.Inserting
        Dim l_PortalNew As AdminPortalModel.PORTAL_MENU = TryCast(e.Entity, AdminPortalModel.PORTAL_MENU)
        '' Check for Duplicate Menu Name while inserting the Menu record
        If l_PortalNew IsNot Nothing Then

            Try
                Dim PortalQuery As String = "SELECT  " & _
                                                        " COUNT(*) " & _
                                               " FROM " & _
                                                          " PORTAL_MENU " & _
                                               " WHERE " & _
                                                          " MENU_NAME = '" & l_PortalNew.MENU_NAME.Trim.ToUpper & "' "

                con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(PortalQuery, con)
                l_PortalMenuInsertCount = cmd.ExecuteScalar()

                If l_PortalMenuInsertCount <> "0" Then
                    e.Cancel = True
                End If

            Catch ex As Exception
                ramPortalMenu.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        l_PortalNew.MENU_NAME = l_PortalNew.MENU_NAME.Trim.ToUpper
    End Sub

    Protected Sub edsMenu_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsMenu.Selecting
        If e.DataSource.Where IsNot Nothing Then
            If rgMasterMenu.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgMasterMenu, e.DataSource.Where).ToUpper
            End If
        End If
    End Sub

    Protected Sub edsMenu_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsMenu.Updated
        If e.Exception Is Nothing Then
            PortMnukey = DirectCast(e.Entity, AdminPortalModel.PORTAL_MENU).PORT_MENU_ID
        End If
    End Sub

    Protected Sub edsMenu_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsMenu.Updating
        Dim l_PortalUpdate As AdminPortalModel.PORTAL_MENU = TryCast(e.Entity, AdminPortalModel.PORTAL_MENU)
        '' Check for Duplicate Menu Name while updating the Menu record
        If l_PortalUpdate IsNot Nothing Then

            Try

                Dim PortalMenuUpdateQuery As String = "SELECT  " & _
                                                                  " COUNT(*) " & _
                                                        " FROM " & _
                                                                  " PORTAL_MENU " & _
                                                        " WHERE " & _
                                                                " MENU_NAME =  '" & l_PortalUpdate.MENU_NAME.Trim.ToUpper & "' " & _
                                                                " AND PORT_MENU_ID <> " & l_PortalUpdate.PORT_MENU_ID & ""

                con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(PortalMenuUpdateQuery, con)
                l_PortalMenuUpdateCount = cmd.ExecuteScalar()

                If l_PortalMenuUpdateCount <> "0" Then
                    e.Cancel = True
                End If

            Catch ex As Exception
                ramPortalMenu.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        l_PortalUpdate.MENU_NAME = l_PortalUpdate.MENU_NAME.Trim.ToUpper
    End Sub

    Protected Sub rgMenuAccess_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMenuAccess.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PortRolekey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PORT_ROLE_MENU_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PortRolekey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgMenuAccess.AllowFilteringByColumn = True
            ClearFilterExpression(rgMenuAccess)
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShwFiltr"), LinkButton).CommandName = "RemoveFilter"
            rgMenuAccess.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgMenuAccess.AllowFilteringByColumn = False
            rgMenuAccess.Rebind()
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShwFiltr"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgMenuAccess)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgMenuAccess)
            rgMenuAccess.AllowFilteringByColumn = False
            rgMenuAccess.Rebind()
        End If
    End Sub

    Protected Sub rgMenuAccess_PreRender(sender As Object, e As System.EventArgs) Handles rgMenuAccess.PreRender
        If PortRolekey = "" Then
            If rgMenuAccess.Items.Count > 0 And rgMenuAccess.EditIndexes.Count = 0 And Not rgMenuAccess.MasterTableView.IsItemInserted And rgMenuAccess.SelectedIndexes.Count = 0 Then
                rgMenuAccess.Items(0).Selected = True
                rgMenuAccess.SelectedIndexes.Add(0)
            End If
        Else
            If rgMenuAccess.MasterTableView.FindItemByKeyValue("PORT_ROLE_MENU_ID", Convert.ToInt32(PortRolekey)) IsNot Nothing Then
                rgMenuAccess.MasterTableView.FindItemByKeyValue("PORT_ROLE_MENU_ID", Convert.ToInt32(PortRolekey)).Selected = True
            End If
        End If

        If rgMenuAccess.EditIndexes.Count = 1 Or rgMenuAccess.MasterTableView.IsItemInserted Then
            rgMenuAccess.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgMenuAccess.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgMenuAccess.AllowFilteringByColumn Then
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShwFiltr"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgMenuAccess.AllowFilteringByColumn Then
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShwFiltr"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgMenuAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleClrFiltr"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgMenuAccess_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgMenuAccess.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If Not e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("RoleEditCommandColumn").Controls(0), ImageButton).Visible = False
            End If

            ''To hide edit and delete button  while editing
            If rgMenuAccess.EditIndexes.Count > 0 Or rgMenuAccess.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("RoleEditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("RoleDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRoleShwFiltr"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRoleClrFiltr"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgMenuAccess.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbRole"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgMenuAccess_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgMenuAccess.ItemDeleted
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        RoleName = TryCast(dataitem.FindControl("lblRole"), Label).Text.ToUpper
        '' If Dependent records exist, give error message, while trying to delete the reocrd
        If Not e.Exception Is Nothing Then
            If e.Exception.InnerException.Message.Contains("ORA-02292") Then
                e.ExceptionHandled = True
                MsgBox("Cannot delete the record-'" + RoleName + "', since it has dependency.")
            End If
        End If
    End Sub

    Protected Sub rgMenuAccess_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgMenuAccess.ItemInserted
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

    Protected Sub edsRole_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRole.Inserted
        If e.Exception Is Nothing Then
            PortRolekey = DirectCast(e.Entity, AdminPortalModel.PORTAL_MENU_ROLES).PORT_ROLE_MENU_ID
        End If
    End Sub

    Protected Sub edsRole_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRole.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.PORT_MENU_ID=" & If(rgMasterMenu.SelectedValue Is Nothing, "0", rgMasterMenu.SelectedValue)

        If rgMenuAccess.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgMenuAccess, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgAdminServices_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAdminServices.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                MnuAdmSrvkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("MNU_ADM_SERV_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            MnuAdmSrvkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgAdminServices.AllowFilteringByColumn = True
            ClearFilterExpression(rgAdminServices)
            TryCast(rgAdminServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkServiceShowFltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgAdminServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkServiceShowFltr"), LinkButton).CommandName = "RemoveFilter"
            rgAdminServices.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAdminServices.AllowFilteringByColumn = False
            TryCast(rgAdminServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkServiceShowFltr"), LinkButton).Text = "Show Filter"
            TryCast(rgAdminServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkServiceShowFltr"), LinkButton).CommandName = "ShowFilter"
            rgAdminServices.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAdminServices)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgAdminServices)
            rgAdminServices.AllowFilteringByColumn = False
            rgAdminServices.Rebind()
        End If

    End Sub

    Protected Sub rgAdminServices_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAdminServices.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If Not e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("AdminEditCommandColumn").Controls(0), ImageButton).Visible = False
            End If

            If rgAdminServices.EditIndexes.Count > 0 Or rgAdminServices.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("AdminEditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("AdminDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkServiceShowFltr"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkServiceCClrFltr"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAdminServices.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbAdminServ"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgAdminServices_PreRender(sender As Object, e As System.EventArgs) Handles rgAdminServices.PreRender
        If MnuAdmSrvkey = "" Then
            If rgAdminServices.Items.Count > 0 And rgAdminServices.EditIndexes.Count = 0 And Not rgAdminServices.MasterTableView.IsItemInserted And rgAdminServices.SelectedIndexes.Count = 0 Then
                rgAdminServices.Items(0).Selected = True
                rgAdminServices.SelectedIndexes.Add(0)
            End If
        Else
            If rgAdminServices.MasterTableView.FindItemByKeyValue("MNU_ADM_SERV_ID", Convert.ToInt32(MnuAdmSrvkey)) IsNot Nothing Then
                rgAdminServices.MasterTableView.FindItemByKeyValue("MNU_ADM_SERV_ID", Convert.ToInt32(MnuAdmSrvkey)).Selected = True
            End If
        End If

        If rgAdminServices.EditIndexes.Count = 1 Or rgAdminServices.MasterTableView.IsItemInserted Then
            rgAdminServices.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAdminServices.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgAdminServices.AllowFilteringByColumn Then
            TryCast(rgAdminServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkServiceShowFltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgAdminServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkServiceShowFltr"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAdminServices.AllowFilteringByColumn Then
            TryCast(rgAdminServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkServiceShowFltr"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAdminServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkServiceShowFltr"), LinkButton).Text = "Show Filter"
            TryCast(rgAdminServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkServiceCClrFltr"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgAdminServices_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAdminServices.ItemDeleted
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        AdminName = TryCast(dataitem.FindControl("lblAdminServ"), Label).Text.ToUpper
        '' If Dependent records exist, give error message, while trying to delete the reocrd
        If Not e.Exception Is Nothing Then
            If e.Exception.InnerException.Message.Contains("ORA-02292") Then
                e.ExceptionHandled = True
                MsgBox("Cannot delete the record-'" + AdminName + "', since it has dependency.")
            End If
        End If
    End Sub

    Protected Sub rgAdminServices_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAdminServices.ItemInserted
        '' Set the Admin Service name to Selected item in the Admin Services Combobox
        AdminName = TryCast(e.Item.FindControl("rcbAdminServ"), RadComboBox).SelectedItem.Text
        If l_PortalAdminCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            ramPortalMenu.Alert(AdminName + " - Service already exists")
        End If
    End Sub

    Protected Sub edsAdminServices_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAdminServices.Inserted
        If e.Exception Is Nothing Then
            MnuAdmSrvkey = DirectCast(e.Entity, AdminPortalModel.MENU_ADMIN_SERVICES).MNU_ADM_SERV_ID
        End If
    End Sub

    Protected Sub edsAdminServices_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAdminServices.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.PORT_MENU_ID=" & If(rgMasterMenu.SelectedValue Is Nothing, "0", rgMasterMenu.SelectedValue)
        If rgAdminServices.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgAdminServices, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsAdminServices_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsAdminServices.Inserting
        Dim l_PortalAdminNew As AdminPortalModel.MENU_ADMIN_SERVICES = TryCast(e.Entity, AdminPortalModel.MENU_ADMIN_SERVICES)
        '' Check for Duplicate Admin Service Name while updating the Menu Admin Services record
        If l_PortalAdminNew IsNot Nothing Then
            Try

                Dim PortalAdminQuery As String = "SELECT  " & _
                                                           " COUNT(*) " & _
                                                   " FROM " & _
                                                            " MENU_ADMIN_SERVICES " & _
                                                  " WHERE " & _
                                                            " ADM_SERV_ID =  '" & l_PortalAdminNew.ADM_SERV_ID & "'  " & _
                                                            "AND PORT_MENU_ID = " & l_PortalAdminNew.PORT_MENU_ID & ""

                con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(PortalAdminQuery, con)
                l_PortalAdminCount = cmd.ExecuteScalar()

                If l_PortalAdminCount <> "0" Then
                    e.Cancel = True
                End If

            Catch ex As Exception
                ramPortalMenu.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgMasterMenu.MasterTableView.GetColumn("DISP_SEQ").CurrentFilterValue = "" Then
            rgMasterMenu.MasterTableView.GetColumn("DISP_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgMasterMenu.MasterTableView.GetColumn("MENU_NAME").CurrentFilterValue = "" Then
            rgMasterMenu.MasterTableView.GetColumn("MENU_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgMasterMenu.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgMasterMenu.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgMasterMenu.MasterTableView.GetColumn("PORTAL_MENU2.menu_name").CurrentFilterValue = "" Then
            rgMasterMenu.MasterTableView.GetColumn("PORTAL_MENU2.menu_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgMasterMenu.MasterTableView.GetColumn("MENU_ACTION").CurrentFilterValue = "" Then
            rgMasterMenu.MasterTableView.GetColumn("MENU_ACTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgMenuAccess.MasterTableView.GetColumn("PORTAL_ROLES.PORT_ROLE").CurrentFilterValue = "" Then
            rgMenuAccess.MasterTableView.GetColumn("PORTAL_ROLES.PORT_ROLE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgMenuAccess.MasterTableView.GetColumn("PORTAL_ROLES.DESCRIPTION").CurrentFilterValue = "" Then
            rgMenuAccess.MasterTableView.GetColumn("PORTAL_ROLES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAdminServices.MasterTableView.GetColumn("ADMIN_SERVICES.ADM_SERV_CODE").CurrentFilterValue = "" Then
            rgAdminServices.MasterTableView.GetColumn("ADMIN_SERVICES.ADM_SERV_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAdminServices.MasterTableView.GetColumn("ADMIN_SERVICES.DESCRIPTION").CurrentFilterValue = "" Then
            rgAdminServices.MasterTableView.GetColumn("ADMIN_SERVICES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
