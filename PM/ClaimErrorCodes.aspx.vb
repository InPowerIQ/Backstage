'=====================================================================================
'' Purpose : Setup PM/Claim Error Codes

''   Who                    When                  What  
'' ----------             -----------           -------
'' Vigneshwari            06- Mar-2015           Initial
''
'' Vigneshwari            28-Aug-2015            Allow Row selection for grid
''
'' Jaiyanthi              11-Sep-2015            Set show Filter and Hide Filter
''
'' Santhi                 02-Oct-2015            Changed the Entity Model 'PMModel' as  'PMAdminModel'
''
'' Prasanna               09-Oct-2015            Added Page_Unload Event  
''
'' Jaiyanthi              02-Nov-2015            Filter Set to Not Case Sensitive,Show Filter-Hide Filter Width changed
''
'' Jaiyanthi              13-Nov-2015            While filtering if we click add means, Hide the filter
''
'' Vijaya Vaishnavi.J.M   13-Sep-2016            Add StyleSheet
''
'' Nandhinidevi           27-Dec-2016            Added F8 option. 
'====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class PM_ClaimErrorCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim ClaimErrorKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        EDSClaimErrCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PMAdminModel")
        lblClaimError.Text = ""
    End Sub

    Protected Sub rgClaimErrCode_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgClaimErrCode.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                ClaimErrorKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("AMD_ERR_CODE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ClaimErrorKey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgClaimErrCode.AllowFilteringByColumn = False
            ClearFilterExpression(rgClaimErrCode)
            rgClaimErrCode.MasterTableView.ClearSelectedItems()

        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgClaimErrCode.ClientSettings.Selecting.AllowRowSelect = False
            rgClaimErrCode.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgClaimErrCode.ClientSettings.Selecting.AllowRowSelect = True
        End If
        Dim cmdItem As GridCommandItem = DirectCast(rgClaimErrCode.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgClaimErrCode.AllowFilteringByColumn = True
            ClearFilterExpression(rgClaimErrCode)
            rgClaimErrCode.Rebind()
            TryCast(rgClaimErrCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgClaimErrCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgClaimErrCode.AllowFilteringByColumn = False
            rgClaimErrCode.Rebind()
            TryCast(rgClaimErrCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgClaimErrCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgClaimErrCode)
        End If
    End Sub

    Protected Sub rgClaimErrCode_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgClaimErrCode.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgClaimErrCode.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgClaimErrCode.EditIndexes.Count > 0 Or rgClaimErrCode.MasterTableView.IsItemInserted Then

                Dim imgEdit As ImageButton = TryCast(dataitem("ErrorCodeEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("ClaimErrDeleteCmndColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkClaimErrorCodes"), LinkButton).Text = "Edit Claim Error Code : " + DataBinder.Eval(e.Item.DataItem, "ERROR_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkClaimErrorCodes"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkClaimErrorCodes"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkClaimErrorCodes"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkClaimErrorCodes"), LinkButton).Style.Add("Cursor", "default")

            End If


            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgClaimErrCode.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbErrorCode As RadTextBox = TryCast(edititem("ERROR_CODE").FindControl("rtbErrorCode"), RadTextBox)
                    rtbErrorCode.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgClaimErrCode.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbErrorCode As RadTextBox = TryCast(edititem("ERROR_CODE").FindControl("rtbErrorCode"), RadTextBox)
                    rtbErrorCode.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If
    End Sub

    Protected Sub EDSClaimErrCodes_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_error_code As PMAdmin.AMD_ERROR_CODES = TryCast(e.Entity, PMAdmin.AMD_ERROR_CODES)
        l_error_code.ERROR_CODE = l_error_code.ERROR_CODE.Trim
    End Sub

    Protected Sub rgClaimErrCode_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgClaimErrCode.ItemInserted
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgClaimErrCode_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgClaimErrCode.ItemUpdated
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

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

    Protected Sub rgClaimErrCode_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgClaimErrCode.ItemDeleted
       
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If


    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgClaimErrCode.MasterTableView.GetColumn("ERROR_CODE").CurrentFilterValue = "" Then
            rgClaimErrCode.MasterTableView.GetColumn("ERROR_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgClaimErrCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgClaimErrCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgClaimErrCode.MasterTableView.GetColumn("CLIENT_RESOLUTION").CurrentFilterValue = "" Then
            rgClaimErrCode.MasterTableView.GetColumn("CLIENT_RESOLUTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgClaimErrCode.MasterTableView.GetColumn("RESOLUTION").CurrentFilterValue = "" Then
            rgClaimErrCode.MasterTableView.GetColumn("RESOLUTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub EDSClaimErrCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles EDSClaimErrCodes.Selecting
        If rgClaimErrCode.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgClaimErrCode, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub EDSClaimErrCodes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSClaimErrCodes.Inserted, EDSClaimErrCodes.Updated
        If e.Exception Is Nothing Then
            ClaimErrorKey = DirectCast(e.Entity, PMAdmin.AMD_ERROR_CODES).AMD_ERR_CODE_ID
        End If
    End Sub

    Protected Sub EDSClaimErrCodes_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles EDSClaimErrCodes.Inserting
        Dim l_error_code As PMAdmin.AMD_ERROR_CODES = TryCast(e.Entity, PMAdmin.AMD_ERROR_CODES)
        l_error_code.ERROR_CODE = l_error_code.ERROR_CODE.Trim
    End Sub

    Protected Sub EDSClaimErrCodes_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles EDSClaimErrCodes.Updating
        Dim l_error_code As PMAdmin.AMD_ERROR_CODES = TryCast(e.Entity, PMAdmin.AMD_ERROR_CODES)
        l_error_code.ERROR_CODE = l_error_code.ERROR_CODE.Trim
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgClaimErrCode_PreRender(sender As Object, e As System.EventArgs) Handles rgClaimErrCode.PreRender
        If ClaimErrorKey = "" Then
            If rgClaimErrCode.Items.Count > 0 And rgClaimErrCode.EditIndexes.Count = 0 And Not rgClaimErrCode.MasterTableView.IsItemInserted And rgClaimErrCode.SelectedIndexes.Count = 0 Then
                rgClaimErrCode.Items(0).Selected = True
                rgClaimErrCode.SelectedIndexes.Add(0)
                rgClaimErrCode.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgClaimErrCode.MasterTableView.FindItemByKeyValue("AMD_ERR_CODE_ID", Convert.ToInt32(ClaimErrorKey)) IsNot Nothing Then
                rgClaimErrCode.MasterTableView.FindItemByKeyValue("AMD_ERR_CODE_ID", Convert.ToInt32(ClaimErrorKey)).Selected = True
            End If
        End If
        If rgClaimErrCode.AllowFilteringByColumn Then
            TryCast(rgClaimErrCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgClaimErrCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgClaimErrCode.AllowFilteringByColumn Then
            TryCast(rgClaimErrCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgClaimErrCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgClaimErrCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    Protected Sub rbClaimErrorCode_Click(sender As Object, e As System.EventArgs) Handles rbClaimErrorCode.Click
        If rgClaimErrCode.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each item As GridFilteringItem In rgClaimErrCode.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
