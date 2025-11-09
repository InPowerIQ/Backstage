''================================================================================================================================
' Purpose : UserAccess Tab in SetupADSGroupLists.aspx and SetupPMGrouplists.aspx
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

'' Yogesh                14-Sep-15        Fixed the dropdown tab and enter key issue.

'' Yogesh                02-Oct-15        Ontab click loaded this user control and also fix the performance issue 
''
'' Balkis                02-Nov-2015         Fix Show/Hide filter Alignment, allow upper and lower cases in filters.

'' Yogesh                23-Dec-2015         Fix the ajax issuue while adding and again click the link button and also while adding clear the filters.
''                                           Removed the InternalUser() function in page load event and put in rgInteralUser - InitInsert
''                                           Modification history Reviewed by Prasanna.
'' Yogesh                07-Jan-2015         Removed the InternalUser() function in the rgInteralUser - InitInsert event and put it in the rcbInternalUser_OnItemsRequested event. 
''
'' Bala.A                04-Mar-2016         Revisit page.      
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Partial Class Tools_ucUserAccess
    Inherits System.Web.UI.UserControl
    Dim query As String
    Dim l_sqlConnStr As New ConnString
    Dim portusrlocid As String = ""
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        ''  InternalUser()
        sdsInternalUser.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        edsUserAccess.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "UserAccessModel")
        edsInteralUser.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "UserAccessModel")
        hfSaveChanges.Value = ""
    End Sub

    Protected Sub InternalUser()

        If hfApplicationName.Value = "PM" Then

            query = " SELECT " & _
                                          " pu.port_user_id " & _
                                          " ,pu.username " & _
                              " FROM " & _
                                          " portal_users pu " & _
                              " WHERE " & _
                                          " pu.internal_user='Y' " & _
                                          " AND exists ( " & _
                                                         " SELECT " & _
                                                                  " 1 " & _
                                                         " FROM " & _
                                                                  " PORTAL_USER_ROLES pur " & _
                                                                  " JOIN portal_roles pr ON ( pur.port_role_id = pr.port_role_id ) " & _
                                                         " WHERE " & _
                                                                  " pr.application_name IN ('COUNSEL', 'PM') " & _
                                                                  " AND pu.port_user_id = pur.port_user_id " & _
                                                      " ) " & _
                                          " AND NOT EXISTS  " & _
                                                            " (SELECT " & _
                                                                      "  1 " & _
                                                            " FROM " & _
                                                                      " portal_user_locations pul " & _
                                                                      " JOIN reporting_locations rl ON ( rl.rep_loc_id = pul.rep_loc_id )" & _
                                                            " WHERE " & _
                                                                      " pul.port_user_id = pu.port_user_id " & _
                                                                      " AND rl.grp_id = " & hfGrpId.Value & _
                                                            "  ) " & _
                                " ORDER BY " & _
                                               " pu.username"
        ElseIf hfApplicationName.Value = "ADS" Then

            query = " SELECT " & _
                                    " pu.port_user_id " & _
                                    " ,pu.username " & _
                    " FROM " & _
                                   " portal_users pu " & _
                     " WHERE " & _
                                              " pu.internal_user='Y' " & _
                                              " AND pu.active_flag = 'Y' " & _
                                              " AND pu.port_user_id IN ( " & _
                                                                     " SELECT " & _
                                                                      " pur.port_user_id " & _
                                                                     " FROM " & _
                                                                      " portal_user_roles pur " & _
                                                                      " JOIN portal_roles pr ON ( pur.port_role_id = pr.port_role_id ) " & _
                                                                     " WHERE " & _
                                                                      " pr.application_name = 'ADS' " & _
                                                                      " AND pu.port_user_id = pur.port_user_id " & _
                                                                     " ) " & _
                                                    " AND NOT EXISTS( " & _
                                                                       " SELECT " & _
                                                                        " 1 " & _
                                                                    " FROM " & _
                                                                        " portal_user_locations pul " & _
                                                                        " JOIN reporting_locations rl ON ( rl.rep_loc_id = pul.rep_loc_id ) " & _
                                                                    " WHERE " & _
                                                                        " pul.port_user_id = pu.port_user_id " & _
                                                                        " AND rl.grp_id = " & hfGrpId.Value & _
                                                                "  ) " & _
                                        " ORDER BY " & _
                                                 " pu.username"

        End If
        sdsInternalUser.SelectCommand = query
    End Sub

    Protected Sub rgUserAccess_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgUserAccess.ItemCommand
        rgUserAccess.ClientSettings.Selecting.AllowRowSelect = True
        rgUserAccess.ClientSettings.EnablePostBackOnRowClick = True

        If e.CommandName = "RowClick" Then
            rgInteralUser.MasterTableView.IsItemInserted = False
            If rgInteralUser.EditItems.Count > 0 Then
                rgInteralUser.EditItems(0).Edit = False
            End If
            portusrlocid = ""
            rgInteralUser.DataSourceID = "edsInteralUser"
            rgInteralUser.Rebind()
        End If


        If e.CommandName = "ShowFilter" Then
            rgUserAccess.AllowFilteringByColumn = True
            TryCast(rgUserAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgUserAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgUserAccess.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgUserAccess.AllowFilteringByColumn = False
            HCClearFilter(rgUserAccess)
            TryCast(rgUserAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgUserAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgUserAccess.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgUserAccess)
            rgUserAccess.Rebind()
            rgUserAccess.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub HCClearFilter(ByVal filtergrid As RadGrid)
        For Each HCCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf HCCol Is GridTemplateColumn Then
                Dim HCClumn As GridTemplateColumn = TryCast(HCCol, GridTemplateColumn)
                HCClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsUserAccess_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsUserAccess.Selecting

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgUserAccess.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgUserAccess, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += " it.GRP_ID =" & If(hfGrpId.Value = "", "0", hfGrpId.Value)
    End Sub

    Protected Sub edsInteralUser_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInteralUser.Inserted
        If e.Exception Is Nothing Then
            portusrlocid = DirectCast(e.Entity, UserAccess.PORTAL_USER_LOCATIONS).PORT_USER_LOC_ID
        End If
    End Sub

    Protected Sub edsInteralUser_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsInteralUser.Selecting
        If hfApplicationName.Value = "PM" Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "

                If rgInteralUser.MasterTableView.FilterExpression <> "" Then
                    e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgInteralUser, e.DataSource.Where).ToUpper
                End If
            End If
            e.DataSource.Where += " it.PORTAL_USERS.internal_user='Y' AND exists (SELECT 1 FROM portal_user_roles AS pur JOIN portal_roles AS pr ON ( pur.port_role_id = pr.port_role_id ) WHERE it.port_user_id = pur.port_user_id AND (pr.application_name = 'COUNSEL' OR pr.application_name = 'PM')  AND it.REP_LOC_ID= " & If(rgUserAccess.SelectedValue Is Nothing, "0", rgUserAccess.SelectedValue) & ")"
            ''e.DataSource.OrderBy += "(SELECT username FROM PORTAL_USERS AS pu WHERE pu.port_user_id = it.port_user_id)"
        ElseIf hfApplicationName.Value = "ADS" Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "

                If rgInteralUser.MasterTableView.FilterExpression <> "" Then
                    e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgInteralUser, e.DataSource.Where).ToUpper
                End If
            End If
            e.DataSource.Where += " it.PORTAL_USERS.internal_user='Y' AND exists ( SELECT  1 FROM  portal_user_roles AS pur JOIN portal_roles AS pr ON ( pur.port_role_id = pr.port_role_id ) WHERE pr.application_name = 'ADS' AND it.port_user_id = pur.port_user_id AND it.REP_LOC_ID= " & If(rgUserAccess.SelectedValue Is Nothing, "0", rgUserAccess.SelectedValue) & ")"
        End If

    End Sub

    Protected Sub rgInteralUser_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInteralUser.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgInteralUser.AllowFilteringByColumn = True
            TryCast(rgInteralUser.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIntUserShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInteralUser.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIntUserShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgInteralUser.DataSourceID = "edsInteralUser"
            rgInteralUser.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgInteralUser.AllowFilteringByColumn = False
            HCClearFilter(rgInteralUser)
            TryCast(rgInteralUser.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIntUserShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInteralUser.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIntUserShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgInteralUser.DataSourceID = "edsInteralUser"
            rgInteralUser.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgInteralUser)
            rgInteralUser.DataSourceID = "edsInteralUser"
            rgInteralUser.Rebind()
            rgInteralUser.AllowFilteringByColumn = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgInteralUser.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgInteralUser.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "UserAccess"
        Else
            hfSaveChanges.Value = ""
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgInteralUser)
            rgInteralUser.AllowFilteringByColumn = False
            rgInteralUser.MasterTableView.ClearSelectedItems()
            rgInteralUser.Rebind()
        End If

        If e.CommandName = "PerformInsert" Then
            edsInteralUser.InsertParameters("PORT_USER_ID").DefaultValue = TryCast(e.Item.FindControl("rcbInternalUser"), RadComboBox).SelectedValue
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                portusrlocid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PORT_USER_LOC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            portusrlocid = ""
        End If
    End Sub

    Protected Sub rgInteralUser_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgInteralUser.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgInteralUser.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgInteralUser.EditIndexes.Count > 0 Or rgInteralUser.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("UserEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("UserDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.OwnerTableView.IsItemInserted = False And e.Item.IsInEditMode = False Then
                rgInteralUser.MasterTableView.GetColumn("UserEditCmdClmn").Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                rgInteralUser.MasterTableView.GetColumn("UserEditCmdClmn").Visible = True
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkIntUserShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkIntUserClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkIntUserCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkIntUserCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgInteralUser.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbInternalUser As RadComboBox = TryCast(editItem("USERNAME").FindControl("rcbInternalUser"), RadComboBox)
                rcbInternalUser.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgUserAccess_PreRender(sender As Object, e As System.EventArgs) Handles rgUserAccess.PreRender
        If rgUserAccess.MasterTableView.Items.Count <> 0 And rgUserAccess.SelectedIndexes.Count = 0 And Not rgUserAccess.MasterTableView.IsItemInserted Then
            rgUserAccess.SelectedIndexes.Add(0)
            rgUserAccess.MasterTableView.Items(0).Selected = True
            rgUserAccess.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgUserAccess.MasterTableView.Items.Count = 0 Then
            rgInteralUser.DataSourceID = "edsInteralUser"
            rgInteralUser.Rebind()
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgUserAccess.AllowFilteringByColumn Then
                TryCast(rgUserAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgUserAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgUserAccess.AllowFilteringByColumn Then
                TryCast(rgUserAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgUserAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgUserAccess.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgInteralUser.MasterTableView.GetColumn("USERNAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgUserAccess.MasterTableView.GetColumn("REP_LOC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgUserAccess.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgInteralUser_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgInteralUser.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInteralUser_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgInteralUser.ItemInserted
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

    Protected Sub rgInteralUser_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgInteralUser.ItemUpdated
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

    Protected Sub rgInteralUser_PreRender(sender As Object, e As System.EventArgs) Handles rgInteralUser.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgInteralUser.AllowFilteringByColumn Then
                TryCast(rgInteralUser.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIntUserShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgInteralUser.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIntUserShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgInteralUser.AllowFilteringByColumn Then
                TryCast(rgInteralUser.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIntUserShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgInteralUser.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIntUserShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgInteralUser.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkIntUserClearFilter"), LinkButton).Visible = False
            End If

        End If

        If portusrlocid = "" Then
            If rgInteralUser.Items.Count > 0 And rgInteralUser.EditIndexes.Count = 0 And Not rgInteralUser.MasterTableView.IsItemInserted And rgInteralUser.SelectedIndexes.Count = 0 Then
                rgInteralUser.Items(0).Selected = True
                rgInteralUser.SelectedIndexes.Add(0)
                rgInteralUser.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgInteralUser.MasterTableView.FindItemByKeyValue("PORT_USER_LOC_ID", Convert.ToInt32(portusrlocid)) IsNot Nothing Then
                rgInteralUser.MasterTableView.FindItemByKeyValue("PORT_USER_LOC_ID", Convert.ToInt32(portusrlocid)).Selected = True
            End If

        End If
      
    End Sub

    Protected Sub rcbInternalUser_OnItemsRequested(ByVal sender As Object, ByVal e As RadComboBoxItemsRequestedEventArgs)
        Dim rcbInternalUser As RadComboBox = TryCast(sender, RadComboBox)
        rcbInternalUser.DataSourceID = sdsInternalUser.ID
        InternalUser()
        rcbInternalUser.DataBind()
    End Sub
End Class
