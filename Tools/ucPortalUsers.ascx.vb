''================================================================================================================================
' Purpose : PortalUsers Tab in SetupADSGroupLists.aspx and SetupPMGrouplists.aspx
''
''  This user control is being called from the following pages:
'' 
'' Page Name                         Menu Name
'' -------------------------------------------------------------------------------------------
'' SetupPMGrouplists.aspx               PM
'' SetupADSGroupLists.aspx              ADS

''  Assign the values to following Parameters

''     hfApplicationName - Assign Default value as 'PM' or 'ADS' to run the query according to run this usercontrol in SetupADSGroupLists.aspx or  SetupPMGrouplists.aspx
''     hfGrpId           - Assign GroupID 
''     hfBrowserHt       - Assign Browser height

'      Who                  When           What
''   --------              -------         -------
'' Yogesh & Bala         08-Apr-15        Intial

'' Yogesh                26-Aug-15        Fixed the row select issue

' Yogesh                14-Sep-15        Fixed the dropdown tab and enter key issue.

'' Yogesh                02-Oct-15        Ontab click loaded this user control and also fix the performance issue 
''
'' Balkis                02-Nov-2015     Fix Show/Hide filter Alignment, allow upper and lower cases in filters.

'' Yogesh                23-Dec-2015       Removed the PortalRoles() function in page load event and put it in rgRoles - InitInsert
''                                         Fix the ajax issuue while adding and again click the link button and also while adding clear the filters.
''                                         Modification history Reviewed by Prasanna.
''
'' Bala.A               04-Mar-2016     Revisit page.
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Partial Class Tools_ucPortalUsers
    Inherits System.Web.UI.UserControl
    Dim Query As String
    Dim l_sqlConnStr As New ConnString
    Dim portusrroleid As String = ""
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        hfSaveChange.Value = ""
        PortalUsers()
        ''    PortalRoles()
        sdsPortalUsers.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsRole.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        edsRoles.ConnectionString = l_sqlConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PortalUsersModel")
    End Sub
    Protected Sub PortalRoles()

        Query = " SELECT " & _
                       " pr.port_role_id " & _
                       " ,pr.port_role " & _
                       " ,pr.description " & _
                       " ,pr.application_name " & _
           " FROM " & _
                       " portal_roles pr " & _
            " WHERE " & _
                       " pr.port_role_id IN ( " & _
                                                    " SELECT " & _
                                                              " port_role_id " & _
                                                    " FROM " & _
                                                             " group_admin_services gas " & _
                                                             " , menu_admin_services mas " & _
                                                             " , portal_menu_roles pmr " & _
                                                    " WHERE " & _
                                                             " grp_id = " & hfGrpId.Value & _
                                                             " AND TRUNC(sysdate) BETWEEN gas.effective_date AND NVL(gas.termination_date, TRUNC(sysdate)) " & _
                                                             " AND mas.adm_serv_id = gas.adm_serv_id " & _
                                                             " AND pmr.port_menu_id = mas.port_menu_id " & _
                                           "  ) " & _
                                                            " AND application_name IN ('COUNSEL', 'PM', 'ADS') " & _
                                                            " AND NOT EXISTS ( " & _
                                                                               " SELECT " & _
                                                                                            " 1 " & _
                                                                                  " FROM " & _
                                                                                            " portal_user_roles pur " & _
                                                                                 " WHERE " & _
                                                                                            " pur.port_role_id = pr.port_role_id " & _
                                                                                             " And pur.port_user_id = " & rgPortalUsers.SelectedValue & _
                                                                              " ) " & _
           " ORDER BY " & _
                           " pr.application_name, pr.port_role "

        sdsRole.SelectCommand = Query
    End Sub
    Protected Sub PortalUsers()
        If hfApplicationName.Value = "PM" Then

            Query = " SELECT " & _
                            " pu.port_user_id " & _
                            " ,pu.username " & _
                            " ,pu.active_flag " & _
                 " FROM " & _
                          " portal_users pu " & _
                 " WHERE " & _
                          " pu.port_user_id IN ( " & _
                                                      " SELECT " & _
                                                                  " pul.port_user_id " & _
                                                       " FROM " & _
                                                                   " portal_user_locations pul " & _
                                                                   " , reporting_locations rl " & _
                                                       " WHERE " & _
                                                                   " rl.rep_loc_id = pul.rep_loc_id " & _
                                                                   " AND rl.grp_id = " & hfGrpId.Value & _
                                            " ) " & _
                          " AND port_user_id IN ( " & _
                                                     " SELECT " & _
                                                                     " port_user_id " & _
                                                      " FROM " & _
                                                                   " portal_user_roles pur " & _
                                                                   " , portal_roles pr " & _
                                                     " WHERE " & _
                                                                   " pur.port_role_id = pr.port_role_id " & _
                                                                   " AND application_name IN ( 'COUNSEL','PM' )" & _
                                               " )" & _
                          " AND internal_user = 'N' " & _
                 " ORDER BY " & _
                                " pu.active_flag DESC, pu.username "
        ElseIf hfApplicationName.Value = "ADS" Then

            Query = " SELECT " & _
                                " pu.port_user_id " & _
                                " ,pu.username " & _
                                " ,pu.active_flag " & _
                     " FROM " & _
                              " portal_users pu " & _
                     " WHERE " & _
                                 " pu.port_user_id IN " & _
                                                        " ( " & _
                                                       " SELECT " & _
                                                        " pul.port_user_id " & _
                                                                    " FROM " & _
                                                                            " portal_user_locations pul " & _
                                                                            " , reporting_locations rl " & _
                                                                    " WHERE " & _
                                                                            " rl.rep_loc_id = pul.rep_loc_id " & _
                                                                            " AND rl.grp_id = " & hfGrpId.Value & _
                                                        " ) " & _
                                " AND port_user_id IN " & _
                                                        " ( " & _
                                                                " SELECT " & _
                                                                         " port_user_id " & _
                                                                " FROM " & _
                                                                         " portal_user_roles pur " & _
                                                                         " , portal_roles pr " & _
                                                                " WHERE " & _
                                                                         " pur.port_role_id = pr.port_role_id " & _
                                                                         " AND application_name = 'ADS' " & _
                                                        " ) " & _
                                " AND internal_user = 'N' " & _
                  " ORDER BY " & _
                                " pu.active_flag DESC, pu.username "

        End If
        sdsPortalUsers.SelectCommand = Query
    End Sub

    Protected Sub rgPortalUsers_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPortalUsers.ItemCommand
        rgPortalUsers.ClientSettings.Selecting.AllowRowSelect = True
        rgPortalUsers.ClientSettings.EnablePostBackOnRowClick = True

        If e.CommandName = "RowClick" Then
            rgRoles.MasterTableView.IsItemInserted = False
            If rgRoles.EditItems.Count > 0 Then
                rgRoles.EditItems(0).Edit = False
            End If
            portusrroleid = ""
            rgRoles.DataSourceID = edsRoles.ID
            rgRoles.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgPortalUsers.AllowFilteringByColumn = True
            TryCast(rgPortalUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortUserShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPortalUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortUserShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPortalUsers.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPortalUsers.AllowFilteringByColumn = False
            HCClearFilter(rgPortalUsers)
            TryCast(rgPortalUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortUserShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPortalUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortUserShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgPortalUsers.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgPortalUsers)
            rgPortalUsers.Rebind()
            rgPortalUsers.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub HCClearFilter(filtergrid As RadGrid)
        For Each HCCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf HCCol Is GridTemplateColumn Then
                Dim HCClumn As GridTemplateColumn = TryCast(HCCol, GridTemplateColumn)
                HCClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPortalUsers_PreRender(sender As Object, e As System.EventArgs) Handles rgPortalUsers.PreRender
        If rgPortalUsers.MasterTableView.Items.Count <> 0 And rgPortalUsers.SelectedIndexes.Count = 0 And Not rgPortalUsers.MasterTableView.IsItemInserted Then
            rgPortalUsers.SelectedIndexes.Add(0)
            rgPortalUsers.MasterTableView.Items(0).Selected = True
            rgPortalUsers.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgPortalUsers.MasterTableView.Items.Count = 0 Then
            rgRoles.DataSourceID = edsRoles.ID
            rgRoles.Rebind()
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgPortalUsers.AllowFilteringByColumn Then
                TryCast(rgPortalUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortUserShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgPortalUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortUserShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgPortalUsers.AllowFilteringByColumn Then
                TryCast(rgPortalUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortUserShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgPortalUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortUserShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgPortalUsers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortUserClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgRoles_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRoles.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgRoles.AllowFilteringByColumn = True
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgRoles.DataSourceID = edsRoles.ID
            rgRoles.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRoles.AllowFilteringByColumn = False
            HCClearFilter(rgRoles)
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgRoles.DataSourceID = edsRoles.ID
            rgRoles.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgRoles)
            rgRoles.DataSourceID = edsRoles.ID
            rgRoles.Rebind()
            rgRoles.AllowFilteringByColumn = True
        End If


        If e.CommandName = "InitInsert" Then
            PortalRoles()
            HCClearFilter(rgRoles)
            rgRoles.AllowFilteringByColumn = False
            rgRoles.MasterTableView.ClearSelectedItems()
            rgRoles.Rebind()
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgRoles.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgRoles.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            hfSaveChange.Value = "PortalUser"
        Else
            hfSaveChange.Value = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                portusrroleid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PORT_USER_ROLE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            portusrroleid = ""
        End If
    End Sub

    Protected Sub rgRoles_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgRoles.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgRoles.EditIndexes.Count > 0 Or rgRoles.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("RolesEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("RolesDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.OwnerTableView.IsItemInserted = False And e.Item.IsInEditMode = False Then
                rgRoles.MasterTableView.GetColumn("RolesEditCmdClmn").Visible = False
            End If


            If e.Item.OwnerTableView.IsItemInserted Then
                rgRoles.MasterTableView.GetColumn("RolesEditCmdClmn").Visible = True
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRoleShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRoleClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkRoleCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkRoleCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRoles.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbRole As RadComboBox = TryCast(editItem("PORTAL_ROLES.PORT_ROLE").FindControl("rcbRole"), RadComboBox)
                rcbRole.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub edsRoles_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRoles.Inserted
        If e.Exception Is Nothing Then
            portusrroleid = DirectCast(e.Entity, PortalUsers.PORTAL_USER_ROLES).PORT_USER_ROLE_ID
        End If
    End Sub

    
    Protected Sub edsRoles_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRoles.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgRoles.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgRoles, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += " it.PORT_USER_ID= " & If(rgPortalUsers.SelectedValue Is Nothing, "0", rgPortalUsers.SelectedValue)
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgPortalUsers.MasterTableView.GetColumn("USERNAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPortalUsers.MasterTableView.GetColumn("ACTIVE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRoles.MasterTableView.GetColumn("PORTAL_ROLES.PORT_ROLE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRoles.MasterTableView.GetColumn("PORTAL_ROLES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

    End Sub
    Protected Sub rgRoles_PreRender(sender As Object, e As System.EventArgs) Handles rgRoles.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgRoles.AllowFilteringByColumn Then
                TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgRoles.AllowFilteringByColumn Then
                TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleClearFilter"), LinkButton).Visible = False
            End If
        End If

        If portusrroleid = "" Then
            If rgRoles.Items.Count > 0 And rgRoles.EditIndexes.Count = 0 And Not rgRoles.MasterTableView.IsItemInserted And rgRoles.SelectedIndexes.Count = 0 Then
                rgRoles.Items(0).Selected = True
                rgRoles.SelectedIndexes.Add(0)
                rgRoles.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgRoles.MasterTableView.FindItemByKeyValue("PORT_USER_ROLE_ID", Convert.ToInt32(portusrroleid)) IsNot Nothing Then
                rgRoles.MasterTableView.FindItemByKeyValue("PORT_USER_ROLE_ID", Convert.ToInt32(portusrroleid)).Selected = True
            End If

        End If
    End Sub

    Protected Sub rgRoles_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRoles.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRoles_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRoles.ItemInserted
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

    Protected Sub rgRoles_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRoles.ItemUpdated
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

   
End Class
