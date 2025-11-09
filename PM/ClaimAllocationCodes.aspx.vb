'=====================================================================================
'' Purpose : To get PM/Provider Titles

''   Who                    When                What  
'' ----------            -----------           -------
'' Jaiyanthi             13-May-2015            Initial
''
'' Jaiyanthi             11-Sep-2015            Set show Filter and Hide Filter,In all Combo Box did changes for dropdown selection using tab
''
'' Saravanan Thangaraj   02-Oct-2015            Changed the Entity Model 'PMModel' as  'PMAdminModel'
''
'' Prasanna              09-Oct-2015            Added Page_Unload Event  
''
''Jaiyanthi              02-Nov-2015            Filter Set to Not Case Sensitive,Show Filte-Hide Filter Width changed
''
''Jaiyanthi              13-Nov-2015            While filtering if we click add means, Hide the filter
''
''Jaiyanthi              07-Dec-2015            Added AR flag,Alignment changed
''
''Vijaya Vaishnavi.J.M   13-Sep-2016            Add StyleSheet
''
''Shabitha S             28-Nov-2016            Added F8 option to filter records
''
''Balkis                 22-Feb-2017            Expose client_exclude_reason_flag.
''
'=====================================================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class ClaimAllocationCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim ClaimKey As String


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        EDSClaimAllocationCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMAdminModel")
        hfSaveChanges.Value = ""
    End Sub

    Protected Sub rgClaimAllocationCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgClaimAllocationCodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                ClaimKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLM_ALLOC_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ClaimKey = ""
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbPRflag As CheckBox = DirectCast(e.Item.FindControl("cbPR_FLAG"), CheckBox)
            Dim cbOnScreenFlag As CheckBox = DirectCast(e.Item.FindControl("cbON_SCREEN_FLAG"), CheckBox)
            Dim cbAR_FLAG As CheckBox = DirectCast(e.Item.FindControl("cbAR_FLAG"), CheckBox)
            Dim cbClientExcRea_FLAG As CheckBox = DirectCast(e.Item.FindControl("cbClientExcRea_FLAG"), CheckBox)

            EDSClaimAllocationCodes.InsertParameters("PR_FLAG").DefaultValue = IIf(cbPRflag.Checked, "Y", "N")
            EDSClaimAllocationCodes.UpdateParameters("PR_FLAG").DefaultValue = IIf(cbPRflag.Checked, "Y", "N")

            EDSClaimAllocationCodes.InsertParameters("ON_SCREEN_FLAG").DefaultValue = IIf(cbOnScreenFlag.Checked, "Y", "N")
            EDSClaimAllocationCodes.UpdateParameters("ON_SCREEN_FLAG").DefaultValue = IIf(cbOnScreenFlag.Checked, "Y", "N")

            EDSClaimAllocationCodes.InsertParameters("AR_FLAG").DefaultValue = IIf(cbAR_FLAG.Checked, "Y", "N")
            EDSClaimAllocationCodes.UpdateParameters("AR_FLAG").DefaultValue = IIf(cbAR_FLAG.Checked, "Y", "N")

            EDSClaimAllocationCodes.InsertParameters("client_exclude_reason_flag").DefaultValue = IIf(cbClientExcRea_FLAG.Checked, "Y", "N")
            EDSClaimAllocationCodes.UpdateParameters("client_exclude_reason_flag").DefaultValue = IIf(cbClientExcRea_FLAG.Checked, "Y", "N")
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "YES"
            rgClaimAllocationCodes.ClientSettings.Selecting.AllowRowSelect = False
            rgClaimAllocationCodes.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgClaimAllocationCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If
        Dim cmdItem As GridCommandItem = DirectCast(rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgClaimAllocationCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgClaimAllocationCodes)
            rgClaimAllocationCodes.Rebind()
            TryCast(rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgClaimAllocationCodes.AllowFilteringByColumn = False
            rgClaimAllocationCodes.Rebind()
            TryCast(rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgClaimAllocationCodes)
        End If

        If e.CommandName = "InitInsert" Then
            rgClaimAllocationCodes.AllowFilteringByColumn = False
            ClearFilterExpression(rgClaimAllocationCodes)
            rgClaimAllocationCodes.MasterTableView.ClearSelectedItems()

        End If
    End Sub
    Protected Sub rgClaimAllocationCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgClaimAllocationCodes.ItemDataBound



        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing

            If rgClaimAllocationCodes.EditIndexes.Count > 0 Or rgClaimAllocationCodes.MasterTableView.IsItemInserted Then

                Dim imgEdit As ImageButton = TryCast(dataitem("ClaimAllocationCodesEditCmdClmn").Controls(0), ImageButton)

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("ClaimAllocationCodesDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkClaimAllocationCodes"), LinkButton).Text = "Edit Claim Allocation Code : " + DataBinder.Eval(e.Item.DataItem, "ALLOCATION_TYPE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkClaimAllocationCodes"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkClaimAllocationCodes"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkClaimAllocationCodes"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkClaimAllocationCodes"), LinkButton).Style.Add("Cursor", "default")

            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgClaimAllocationCodes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbTitle As RadComboBox = TryCast(edititem("ALLOCATION_TYPE").FindControl("rcbALLOCATION_TYPE"), RadComboBox)
                    rtbTitle.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 8
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgClaimAllocationCodes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbTitle As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDESCRIPTION"), RadTextBox)
                    rtbTitle.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If
    End Sub
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgClaimAllocationCodes.MasterTableView.GetColumn("ALLOCATION_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgClaimAllocationCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub EDSClaimAllocationCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSClaimAllocationCodes.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            ClaimKey = DirectCast(e.Entity, PMAdmin.CLAIM_ALLOCATION_CODES).CLM_ALLOC_ID
        End If

    End Sub
    Protected Sub EdsClaimAllocationCodes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles EDSClaimAllocationCodes.Inserting
        TryCast(e.Entity, PMAdmin.CLAIM_ALLOCATION_CODES).ALLOCATION_TYPE = TryCast(e.Entity, PMAdmin.CLAIM_ALLOCATION_CODES).ALLOCATION_TYPE.ToUpper
    End Sub

    Protected Sub EDSClaimAllocationCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles EDSClaimAllocationCodes.Selecting
        If rgClaimAllocationCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgClaimAllocationCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub EDSClaimAllocationCodes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSClaimAllocationCodes.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            ClaimKey = DirectCast(e.Entity, PMAdmin.CLAIM_ALLOCATION_CODES).CLM_ALLOC_ID
        End If

    End Sub


    Protected Sub EdsClaimAllocationCodes_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles EDSClaimAllocationCodes.Updating
        TryCast(e.Entity, PMAdmin.CLAIM_ALLOCATION_CODES).ALLOCATION_TYPE = TryCast(e.Entity, PMAdmin.CLAIM_ALLOCATION_CODES).ALLOCATION_TYPE.ToUpper
    End Sub


    Protected Sub rgClaimAllocationCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgClaimAllocationCodes.ItemInserted
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True

            If e.Exception.InnerException.Message.Contains("ORA-00001") Then

            Else
                lblErrMsg.Text = e.Exception.InnerException.Message
            End If

        End If

    End Sub

    Protected Sub rgClaimAllocationCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgClaimAllocationCodes.ItemUpdated
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)


        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException.Message.Contains("ORA-00001") Then

            Else
                lblErrMsg.Text = e.Exception.InnerException.Message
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

    Protected Sub rgClaimAllocationCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgClaimAllocationCodes.PreRender
        If ClaimKey = "" Then
            If rgClaimAllocationCodes.Items.Count > 0 And rgClaimAllocationCodes.EditIndexes.Count = 0 And Not rgClaimAllocationCodes.MasterTableView.IsItemInserted And rgClaimAllocationCodes.SelectedIndexes.Count = 0 Then
                rgClaimAllocationCodes.Items(0).Selected = True
                rgClaimAllocationCodes.SelectedIndexes.Add(0)
                rgClaimAllocationCodes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgClaimAllocationCodes.MasterTableView.FindItemByKeyValue("CLM_ALLOC_ID", Convert.ToInt32(ClaimKey)) IsNot Nothing Then
                rgClaimAllocationCodes.MasterTableView.FindItemByKeyValue("CLM_ALLOC_ID", Convert.ToInt32(ClaimKey)).Selected = True
            End If
        End If
        If rgClaimAllocationCodes.AllowFilteringByColumn Then
            TryCast(rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgClaimAllocationCodes.AllowFilteringByColumn Then
            TryCast(rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub
    Protected Sub rbGetClaimAllocationCodes_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetClaimAllocationCodes.Click
        
        If rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            Dim rcbALLOCATION_TYPE = DirectCast(rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbALLOCATION_TYPE"), RadComboBox).SelectedValue
            rgClaimAllocationCodes.MasterTableView.GetColumn("ALLOCATION_TYPE").CurrentFilterValue = rcbALLOCATION_TYPE
            rgClaimAllocationCodes.MasterTableView.GetColumn("ALLOCATION_TYPE").CurrentFilterFunction = GridKnownFunction.EqualTo
            If rcbALLOCATION_TYPE = "All" Then
                rgClaimAllocationCodes.MasterTableView.GetColumn("ALLOCATION_TYPE").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If
            Dim rcbPRFlag = DirectCast(rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbPRFlag"), RadComboBox).SelectedValue
            rgClaimAllocationCodes.MasterTableView.GetColumn("PR_FLAG").CurrentFilterValue = rcbPRFlag
            rgClaimAllocationCodes.MasterTableView.GetColumn("PR_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
            If rcbPRFlag = "All" Then
                rgClaimAllocationCodes.MasterTableView.GetColumn("PR_FLAG").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If
            Dim rcbONFlag = DirectCast(rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbONFlag"), RadComboBox).SelectedValue
            rgClaimAllocationCodes.MasterTableView.GetColumn("ON_SCREEN_FLAG").CurrentFilterValue = rcbONFlag
            rgClaimAllocationCodes.MasterTableView.GetColumn("ON_SCREEN_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
            If rcbONFlag = "All" Then
                rgClaimAllocationCodes.MasterTableView.GetColumn("ON_SCREEN_FLAG").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If
            Dim rcbARFlag = DirectCast(rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbARFlag"), RadComboBox).SelectedValue
            rgClaimAllocationCodes.MasterTableView.GetColumn("AR_FLAG").CurrentFilterValue = rcbARFlag
            rgClaimAllocationCodes.MasterTableView.GetColumn("AR_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
            If rcbARFlag = "All" Then
                rgClaimAllocationCodes.MasterTableView.GetColumn("AR_FLAG").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If
            Dim rcbClientExcReaFlag = DirectCast(rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbClientExcReaFlag"), RadComboBox).SelectedValue
            rgClaimAllocationCodes.MasterTableView.GetColumn("CLIENT_EXCLUDE_REASON_FLAG").CurrentFilterValue = rcbClientExcReaFlag
            rgClaimAllocationCodes.MasterTableView.GetColumn("CLIENT_EXCLUDE_REASON_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
            If rcbClientExcReaFlag = "All" Then
                rgClaimAllocationCodes.MasterTableView.GetColumn("CLIENT_EXCLUDE_REASON_FLAG").CurrentFilterFunction = GridKnownFunction.NoFilter
            End If
            For Each item As GridFilteringItem In rgClaimAllocationCodes.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class

