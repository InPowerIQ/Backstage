'=====================================================================================
'' Purpose : To get PM/Provider Titles

''   Who                    When                What  
'' ----------            -----------           -------
'' Vijayalakshmi        16-Mar-2015            Initial
''
'' vijayalakshmi        24-Aug-2015            Add a allow row select condition[while insert and edit,the rows are not selected]
''
'' Jaiyanthi             11-Sep-2015            Set show Filter and Hide Filter,In all Combo Box did changes for dropdown selection using tab
''
'' Santhi               02-Oct-2015             Changed the Entity Model 'PMModel' as  'PMAdminModel'
''
'' Jeyashree            09-Oct-2015             Added Page_Unload Event  
''
'' Vijayalakshmi        02-Nov-2015             Filter Case sensitive changes and ShowFilter width changes
''
'' Jaiyanthi            13-Nov-2015             While filtering if we click add means, Hide the filter
''
'' Vijaya Vaishnavi.J.M 13-Sep-2016             Add StyleSheet
''
'' Shabitha S           09-Nov-2016             Added F8 option to filter records.
''
'' R.MANOHARAN          13-AUG-2018             Change the Caption, User Editable? To Non-Medical Provider?. Added new label having message about Certify provider
''
'' M.H.Kavitha          20-Aug- 2018            Changed the Caption in lblCertifyMessage

'' M.Rekha              25-Sep- 2020            Added default value for ALLOW_CERTIFY_FLAG.
'=====================================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class PM_ProviderTitles
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim ProviderKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        EDSProviderTitles.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PMAdminModel")
        lblErrMsg.Text = ""
    End Sub

    Protected Sub rgProviderTitles_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgProviderTitles.ItemCommand

        ''while insert and edit to select a record
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                ProviderKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PRO_TIT_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ProviderKey = ""
        End If


        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbDisplay As CheckBox = DirectCast(e.Item.FindControl("cbDisplay"), CheckBox)
            Dim cbUserEdit As CheckBox = DirectCast(e.Item.FindControl("cbUserEdit"), CheckBox)

            EDSProviderTitles.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbDisplay.Checked, "Y", "N")
            EDSProviderTitles.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbDisplay.Checked, "Y", "N")

            EDSProviderTitles.InsertParameters("ALLOW_CREATION_BY_USER_FLAG").DefaultValue = IIf(cbUserEdit.Checked, "Y", "N")
            EDSProviderTitles.UpdateParameters("ALLOW_CREATION_BY_USER_FLAG").DefaultValue = IIf(cbUserEdit.Checked, "Y", "N")

        End If

        If e.CommandName = "InitInsert" Then
            rgProviderTitles.AllowFilteringByColumn = False
            ClearFilterExpression(rgProviderTitles)
            rgProviderTitles.MasterTableView.ClearSelectedItems()

        End If


        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgProviderTitles.ClientSettings.Selecting.AllowRowSelect = False
            rgProviderTitles.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgProviderTitles.ClientSettings.Selecting.AllowRowSelect = True
        End If
        Dim cmdItem As GridCommandItem = DirectCast(rgProviderTitles.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgProviderTitles.AllowFilteringByColumn = True
            ClearFilterExpression(rgProviderTitles)
            rgProviderTitles.Rebind()
            TryCast(rgProviderTitles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgProviderTitles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgProviderTitles.AllowFilteringByColumn = False
            rgProviderTitles.Rebind()
            TryCast(rgProviderTitles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgProviderTitles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgProviderTitles)
        End If

    End Sub

    Protected Sub rgProviderTitles_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgProviderTitles.ItemDataBound

      

        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgProviderTitles.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgProviderTitles.EditIndexes.Count > 0 Or rgProviderTitles.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("ProvidTitEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("ProvidTitDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If

            End If

            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkProvoider"), LinkButton).Text = "Edit Provider Title : " + DataBinder.Eval(e.Item.DataItem, "TITLE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkProvoider"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkProvoider"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then

                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkProvoider"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkProvoider"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgProviderTitles.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbTitle As RadTextBox = TryCast(edititem("TITLE").FindControl("rtbTitle"), RadTextBox)
                    rtbTitle.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgProviderTitles.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbTitle As RadTextBox = TryCast(edititem("TITLE").FindControl("rtbTitle"), RadTextBox)
                    rtbTitle.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If

    End Sub

    Protected Sub rgProviderTitles_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgProviderTitles.ItemInserted
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
        End If

    End Sub

    Protected Sub rgProviderTitles_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgProviderTitles.ItemUpdated
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
        End If

    End Sub

    Protected Sub rgProviderTitles_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgProviderTitles.ItemDeleted
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        Title = TryCast(dataitem.FindControl("lblTitle"), Label).Text

        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
        End If

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgProviderTitles.MasterTableView.GetColumn("TITLE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgProviderTitles.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
       
    End Sub

    Protected Sub EDSProviderTitles_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSProviderTitles.Deleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub EDSProviderTitles_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSProviderTitles.Inserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            ProviderKey = DirectCast(e.Entity, PMAdmin.PROVIDER_TITLES).PRO_TIT_ID
        End If
    End Sub

    Protected Sub EDSProviderTitles_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles EDSProviderTitles.Inserting
       
        If e.Exception IsNot Nothing Then
            ''   e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))

            End If
        Else
            Dim l_title As PMAdmin.PROVIDER_TITLES = TryCast(e.Entity, PMAdmin.PROVIDER_TITLES)
            l_title.TITLE = l_title.TITLE.Trim
        End If
    End Sub

    Protected Sub EDSProviderTitles_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles EDSProviderTitles.Selecting
        '' Filter Case sensitive changes
        If rgProviderTitles.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgProviderTitles, e.DataSource.Where).ToUpper
        End If

    End Sub

    Protected Sub EDSProviderTitles_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSProviderTitles.Updated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            ProviderKey = DirectCast(e.Entity, PMAdmin.PROVIDER_TITLES).PRO_TIT_ID
        End If
    End Sub

    Protected Sub EDSProviderTitles_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles EDSProviderTitles.Updating
        Dim l_title As PMAdmin.PROVIDER_TITLES = TryCast(e.Entity, PMAdmin.PROVIDER_TITLES)
        l_title.TITLE = l_title.TITLE.Trim
    End Sub
    
    Protected Sub rgProviderTitles_PreRender(sender As Object, e As System.EventArgs) Handles rgProviderTitles.PreRender
        If ProviderKey = "" Then
            If rgProviderTitles.Items.Count > 0 And rgProviderTitles.EditIndexes.Count = 0 And Not rgProviderTitles.MasterTableView.IsItemInserted And rgProviderTitles.SelectedIndexes.Count = 0 Then
                rgProviderTitles.Items(0).Selected = True
                rgProviderTitles.SelectedIndexes.Add(0)
                rgProviderTitles.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgProviderTitles.MasterTableView.FindItemByKeyValue("PRO_TIT_ID", Convert.ToInt32(ProviderKey)) IsNot Nothing Then
                rgProviderTitles.MasterTableView.FindItemByKeyValue("PRO_TIT_ID", Convert.ToInt32(ProviderKey)).Selected = True
            End If
        End If
        If rgProviderTitles.AllowFilteringByColumn Then
            TryCast(rgProviderTitles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgProviderTitles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgProviderTitles.AllowFilteringByColumn Then
            TryCast(rgProviderTitles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgProviderTitles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgProviderTitles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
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

    Protected Sub rbProviderTitles_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbProviderTitles.Click
        If rgProviderTitles.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            Dim rcbDisplay = DirectCast(rgProviderTitles.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbDisplay"), RadComboBox).SelectedValue
            rgProviderTitles.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue = rcbDisplay
            rgProviderTitles.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
            If rcbDisplay = "All" Then
                rgProviderTitles.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If
            Dim rcbAllowCreation = DirectCast(rgProviderTitles.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbAllowCreation"), RadComboBox).SelectedValue
            rgProviderTitles.MasterTableView.GetColumn("ALLOW_CREATION_BY_USER_FLAG").CurrentFilterValue = rcbAllowCreation
            rgProviderTitles.MasterTableView.GetColumn("ALLOW_CREATION_BY_USER_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
            If rcbAllowCreation = "All" Then
                rgProviderTitles.MasterTableView.GetColumn("ALLOW_CREATION_BY_USER_FLAG").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If
            For Each item As GridFilteringItem In rgProviderTitles.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class

