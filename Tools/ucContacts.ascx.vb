'' ===============================================================================================================================================================================
'' ===============================================================================================================================================================================
''  Purpose:  To Insert/Update the Contacts for the Reporting Locations, Plans
''
''  Parameters:1. hfContactId        - "REP_LOC_ID" ' Need to pass which type of foreign key need to be use 
''  Parameters:1. hfContactIdValue   - Need to pass the value 
''  Parameters:1. hfContactPtyID     - "PARTY" 
''===============================================================================================================================================================================

'' This user control is being called from the following pages:
'' 
'' Page Name                 Menu Name                           Created By
'' ------------------       --------------------------------     ------------------------------------------
'' SetupGroups.aspx          Groups                               Anandhi
'' SetUpPlans.aspx           Plans                                Balkis
''================================================================================================================================================================================
'' Modification History:
'' 
''
''  Who             When            What
'' --------         ---------       ------------------------------------------
''
'' Shahithya        09-Mar-2015     User Control for Displaying Contacts Based on Reporting Locations
'' Shahithya        24-Aug-2015     ConnectionStrings -Changes 
'' Shahithya        17-Sep-2015     RadComboBox Changes (Added Filter="Startswith" Property) 
''
'' Anandhi          01-Oct-2015     Model Name = ucContactsModel
'' Shahithya        02-Nov-2015     Filter MixedCase Changes
'' Shahithya        12-Nov-2015     To Clear filter while inserting the record.
'' Shahithya        24-Nov-2015     Changes done in prerender for view.
'' Anandhi          14-Jul-2016     Increased Info column width in rgContactsInfo Grid
''=============================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Tools_ucContacts
    Inherits System.Web.UI.UserControl
    Dim l_Connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_Contact As String
    Dim l_ContInfo As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsContacts.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucContactsModel")
        edsContactContact.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucContactsModel")
        edsContactTypes.ConnectionString = l_Connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucContactsModel")
        sdsContactInfo.ConnectionString = l_Connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_Connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        If Request("Context") = "View" Then
            rgContacts.MasterTableView.Columns.FindByUniqueName("ContactEdit").Visible = False
            rgContacts.MasterTableView.Columns.FindByUniqueName("DeleteContact").Visible = False
            rgContactsInfo.MasterTableView.Columns.FindByUniqueName("ContactInfoEdit").Visible = False
            rgContactsInfo.MasterTableView.Columns.FindByUniqueName("DeleteContactInfo").Visible = False
        End If
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub ContactClearFilter(filtergrid As RadGrid)
        For Each ContactCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf ContactCol Is GridTemplateColumn Then
                Dim ContactClumn As GridTemplateColumn = TryCast(ContactCol, GridTemplateColumn)
                ContactClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgContacts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgContacts.ItemCommand

        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim chPortalFlag As CheckBox = DirectCast(e.Item.FindControl("chPortalFlag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsContacts.InsertParameters("CONTACT_PTY_ID").DefaultValue = hfContactPtyID.Value

            If Not edsContacts.InsertParameters(hfContactId.Value) Is Nothing Then
                edsContacts.InsertParameters(hfContactId.Value).DefaultValue = hfContactIdValue.Value
            Else
                edsContacts.InsertParameters.Add(hfContactId.Value, Data.DbType.Int32, hfContactIdValue.Value)
            End If

            edsContacts.InsertParameters("SHOW_IN_PORTAL_FLAG").DefaultValue = IIf(chPortalFlag.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsContacts.UpdateParameters("SHOW_IN_PORTAL_FLAG").DefaultValue = IIf(chPortalFlag.Checked = True, "Y", "N")
            hfContactPtyID.Value = ""
        End If

        ''For row click while inserting  
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfContactChanges.Value = "Yes"
            rgContacts.ClientSettings.Selecting.AllowRowSelect = False
            rgContacts.ClientSettings.EnablePostBackOnRowClick = False
            rgContactsInfo.ClientSettings.Selecting.AllowRowSelect = False
            rgContactsInfo.ClientSettings.EnablePostBackOnRowClick = False
            rgContactsInfo.Rebind()
        Else
            rgContacts.ClientSettings.Selecting.AllowRowSelect = True
            rgContacts.ClientSettings.EnablePostBackOnRowClick = True
        End If

        ''For row click while updating
        If e.CommandName = "RowClick" Then
            rgContactsInfo.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgContacts.AllowFilteringByColumn = True
            TryCast(rgContacts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgContacts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactLnkFilter"), LinkButton).CommandName = "RemoveFilter"
            rgContacts.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgContacts.AllowFilteringByColumn = False
            ContactClearFilter(rgContacts)
            TryCast(rgContacts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgContacts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactLnkFilter"), LinkButton).CommandName = "ShowFilter"
            rgContacts.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ContactClearFilter(rgContacts)
            rgContacts.Rebind()
            rgContacts.AllowFilteringByColumn = True
        ElseIf e.CommandName = "InitInsert" Then
            rgContacts.AllowFilteringByColumn = False
            ContactClearFilter(rgContacts)
            rgContacts.MasterTableView.ClearSelectedItems()
            rgContacts.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Contact = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CON_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Contact = ""
        End If

    End Sub

    Protected Sub rgContacts_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgContacts.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgContacts.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then

                Dim cmdItem As GridCommandItem = DirectCast(rgContacts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                Dim imgEdit As ImageButton = TryCast(dataItem("ContactEdit").Controls(0), ImageButton)
                ''To hide edit and delete button  while editing
                If rgContacts.EditIndexes.Count > 0 Or rgContacts.MasterTableView.IsItemInserted Then
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataItem("DeleteContact").Controls(0), ImageButton).Visible = False
                    End If
                End If

                '' hide add button and show edited field
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Contact : " + DataBinder.Eval(e.Item.DataItem, "CONTACT_TYPES.CON_TYP_CODE").ToString
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkContactLnkFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkContClearFilter"), LinkButton).Visible = False
                End If

                ''hide add button after clicking add new button
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                    DirectCast(cmdItem.FindControl("lnkContactLnkFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkContClearFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                    lnkinsBtn.OnClientClick = "return false"
                    lnkinsBtn.Style.Add("Cursor", "default")
                End If
            End If

        End If

        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
                TryCast(e.Item.FindControl("lblEditConType"), Label).Text = DataBinder.Eval(e.Item.DataItem, "CONTACT_TYPES.CON_TYP_CODE").ToString
            End If
        End If

        If TypeOf e.Item Is GridEditableItem Then
            Dim l_PlnEffectiveDate As Date
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = True Then
                'To set effective date as default in contact effective date 
                Dim rdpConEffDate As RadDatePicker = TryCast(e.Item.FindControl("rdpConEffDate"), RadDatePicker)
                If hfContactId.Value = "PLN_ID" Then
                    Try
                        con.ConnectionString = l_Connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
                        con.Open()
                        cmd = New OracleCommand("SELECT effective_date FROM plans WHERE pln_id = " & hfContactIdValue.Value & "", con)
                        l_PlnEffectiveDate = cmd.ExecuteScalar
                        rdpConEffDate.SelectedDate = l_PlnEffectiveDate
                    Catch ex As Exception
                        lblContactErrMsg.Text = ""
                    Finally
                        cmd.Dispose()
                        con.Close()
                    End Try
                Else
                    rdpConEffDate.SelectedDate = Date.Today
                End If
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgContacts.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CONTACT_TYPES.CON_TYP_CODE").FindControl("rcbContactTypes"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgContacts.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CONTACT_TYPES.CON_TYP_CODE").FindControl("lblEditConType"), Label).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        'If Request("Context") = "View" Then
        '    BindViewPage(rgContacts, "Contacts")
        'End If

    End Sub

    Protected Sub rgContacts_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgContacts.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgContacts_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgContacts.ItemInserted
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

    Protected Sub rgContacts_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgContacts.ItemUpdated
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

    Protected Sub rgContactsInfo_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgContactsInfo.ItemCommand
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfContactChanges.Value = "Yes"
            hfContactInfo.Value = "Yes"
        Else
            hfContactInfo.Value = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_ContInfo = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CON_CON_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_ContInfo = ""
        End If

    End Sub

    Protected Sub rgContactsInfo_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgContactsInfo.ItemDataBound
        'To select first record
        'If rgContactsInfo.MasterTableView.Items.Count <> 0 And rgContactsInfo.MasterTableView.IsItemInserted <> True Then
        '    If rgContactsInfo.SelectedIndexes.Count = 0 And rgContactsInfo.EditIndexes.Count = 0 Then
        '        rgContactsInfo.SelectedIndexes.Add(0)
        '        rgContactsInfo.MasterTableView.Items(0).Selected = True
        '    End If
        'End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgContactsInfo.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then

                Dim cmdItem As GridCommandItem = DirectCast(rgContactsInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                If Not e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    TryCast(dataitem("ContactInfoEdit").Controls(0), ImageButton).Visible = False
                End If

                ''To hide edit and delete button  while editing
                If rgContactsInfo.EditIndexes.Count > 0 Or rgContactsInfo.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataitem("ContactInfoEdit").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataitem("DeleteContactInfo").Controls(0), ImageButton).Visible = False
                    End If
                End If

                ''hide add button after clicking add new button
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                    lnkinsBtn.Text = "Add Contact Info"
                    lnkinsBtn.OnClientClick = "return false"
                    lnkinsBtn.Style.Add("Cursor", "default")
                End If

                ''For Tab Key while Inserting and Saving the record
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgContactsInfo.MasterTableView.IsItemInserted Then    '' Insert
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item("CONTACT_INFO.CONTACT_INFO_TYPES.INF_TYP_CODE").FindControl("rcbConMethod"), RadComboBox).Focus()
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgContactsInfo.MasterTableView.IsItemInserted Then    '' Update
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If

        'If Request("Context") = "View" Then
        '    rgContactsInfo.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
        'End If

    End Sub

    Protected Sub rgContactsInfo_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgContactsInfo.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgContactsInfo_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgContactsInfo.ItemInserted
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

    Protected Sub rgContactsInfo_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgContactsInfo.ItemUpdated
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

    Protected Sub edsContacts_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsContacts.Inserted
        If e.Exception Is Nothing Then
            l_Contact = TryCast(e.Entity, ucContactsModel.CONTACTS).CON_ID
        End If
    End Sub

    Protected Sub edsContacts_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsContacts.Updated
        If e.Exception Is Nothing Then
            l_Contact = TryCast(e.Entity, ucContactsModel.CONTACTS).CON_ID
        End If
    End Sub

    Protected Sub edsContacts_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsContacts.Selecting
        If hfContactId.Value <> "" And hfContactIdValue.Value <> "" Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it." + hfContactId.Value + "=" & hfContactIdValue.Value
            If rgContacts.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_Connstr.GenerateWhereClause(rgContacts, e.DataSource.Where).ToUpper
            End If
        ElseIf hfContactId.Value <> "" And hfContactIdValue.Value = "" Then
            If e.DataSource.Where = String.Empty Then
                e.DataSource.Where += "it." + hfContactId.Value + "=0"
            End If
        End If
    End Sub

    Protected Sub rgContacts_PreRender(sender As Object, e As System.EventArgs) Handles rgContacts.PreRender
        If rgContacts.EditItems.Count <> 0 Then
            rgContacts.SelectedIndexes.Add(rgContacts.EditItems.Item(0).ItemIndex)
            rgContacts.MasterTableView.Items(rgContacts.EditItems.Item(0).ItemIndex).Selected = True
            rgContacts.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        'If rgContacts.MasterTableView.Items.Count > 0 And rgContacts.SelectedIndexes.Count = 0 And rgContacts.EditIndexes.Count = 0 And Not rgContacts.MasterTableView.IsItemInserted Then
        '    rgContacts.SelectedIndexes.Add(0)
        '    rgContacts.MasterTableView.Items(0).Selected = True
        '    rgContacts.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        'End If

        If rgContacts.EditIndexes.Count = 1 Then
            rgContacts.ClientSettings.Selecting.AllowRowSelect = False
            rgContacts.ClientSettings.EnablePostBackOnRowClick = False
            rgContactsInfo.ClientSettings.Selecting.AllowRowSelect = False
            rgContactsInfo.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If l_Contact = "" Then
            If rgContacts.MasterTableView.Items.Count <> 0 And rgContacts.SelectedIndexes.Count = 0 And rgContacts.EditIndexes.Count = 0 And Not rgContacts.MasterTableView.IsItemInserted Then
                rgContacts.SelectedIndexes.Add(0)
                rgContacts.MasterTableView.Items(0).Selected = True
                rgContacts.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgContacts.MasterTableView.FindItemByKeyValue("CON_ID", Convert.ToInt32(l_Contact)) IsNot Nothing Then
                rgContacts.MasterTableView.FindItemByKeyValue("CON_ID", Convert.ToInt32(l_Contact)).Selected = True
            End If
        End If

        If rgContacts.AllowFilteringByColumn Then
            TryCast(rgContacts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgContacts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactLnkFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgContacts.AllowFilteringByColumn Then
            TryCast(rgContacts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactLnkFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgContacts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgContacts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgContacts, "Contacts")
        End If

    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgContacts.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgContacts.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgContacts.Columns(3).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgContacts.Columns(4).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgContacts.Columns(5).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgContacts.Columns(6).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgContactsInfo.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgContactsInfo.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgContactsInfo.Columns(3).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgContactsInfo.Columns(4).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgContactsInfo.Columns(5).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgContactsInfo.Columns(6).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgContactsInfo_PreRender(sender As Object, e As System.EventArgs) Handles rgContactsInfo.PreRender
        If l_ContInfo = "" Then
            If rgContactsInfo.MasterTableView.Items.Count <> 0 And rgContactsInfo.MasterTableView.IsItemInserted <> True Then
                If rgContactsInfo.SelectedIndexes.Count = 0 And rgContactsInfo.EditIndexes.Count = 0 Then
                    rgContactsInfo.SelectedIndexes.Add(0)
                    rgContactsInfo.MasterTableView.Items(0).Selected = True
                    rgContactsInfo.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgContactsInfo.MasterTableView.FindItemByKeyValue("CON_CON_ID", Convert.ToInt32(l_ContInfo)) IsNot Nothing Then
                rgContactsInfo.MasterTableView.FindItemByKeyValue("CON_CON_ID", Convert.ToInt32(l_ContInfo)).Selected = True
            End If
        End If

        'If Request("Context") = "View" Then
        '    rgContactsInfo.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
        'End If

        If Request("Context") = "View" Then
            BindContactInfoViewPage(rgContactsInfo, "Contact Info")
        End If

    End Sub

    Protected Sub edsContactContact_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsContactContact.Inserted
        If e.Exception Is Nothing Then
            l_ContInfo = DirectCast(e.Entity, ucContactsModel.CONTACT_CONTACT_INFO).CON_CON_ID
        End If
    End Sub

    Public Sub BindContactInfoViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
        Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        lnkinsBtn.Text = heading
        lnkinsBtn.OnClientClick = "return false"
        lnkinsBtn.Style.Add("Cursor", "default")
    End Sub

End Class
