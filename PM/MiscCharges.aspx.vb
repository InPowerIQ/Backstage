'=======================================================================================================
'' Purpose : To get PM/Provider Titles

''   Who                    When                What  
'' ----------            -----------           -------
'' Jaiyanthi             09-May-2015            Initial
'' Jaiyanthi             24-Aug-2015            Set condition to avoid row select during Insert and Edit
'' Jaiyanthi             11-Sep-2015            Set show Filter and Hide Filter,In all Combo Box did changes for dropdown selection using tab
''
'' Prasanna              09-Oct-2015            Added Page_Unload Event  
''
'' Jaiyanthi             02-Nov-2015            Filter Set to Not Case Sensitive,Show Filte-Hide Filter Width changed.
'' Jaiyanthi             13-Nov-2015            While filtering if we click add means, Hide the 
''
'' Vijaya Vaishnavi.J.M  13-Sep-2016            Add StyleSheet
''
'' Vignesh Babu.S.S      24-Nov-2016            To Change GL Account Template Column to Charge Type Template Column also added Display_flag,Display_seq
'======================================================================================================


Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class PM_MiscCharges
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim MiscKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        EdsMiscCharges.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PMAdminModel")
        sdsChargeType.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        lblErrMsg.Text = ""
    End Sub

    Protected Sub rgMiscCharges_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMiscCharges.ItemCommand

        '' Added By Vignesh Babu.S.S on 11-23-2016
        If e.CommandName = "Update" Then
            Dim cbDisFlag As CheckBox = DirectCast(e.Item.FindControl("cbDisFlagEdit"), CheckBox)
            EdsMiscCharges.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbDisFlag.Checked = True, "Y", "N")
        End If

        '' Added By Vignesh Babu.S.S on 11-23-2016
        If e.CommandName = "PerformInsert" Then
            Dim cbDisFlag As CheckBox = DirectCast(e.Item.FindControl("cbDisFlagEdit"), CheckBox)
            EdsMiscCharges.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbDisFlag.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                MiscKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_MISC_CHARGE_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            MiscKey = ""
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgMiscCharges.ClientSettings.Selecting.AllowRowSelect = False
            rgMiscCharges.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgMiscCharges.ClientSettings.Selecting.AllowRowSelect = True
        End If
        Dim cmdItem As GridCommandItem = DirectCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgMiscCharges.AllowFilteringByColumn = True
            ClearFilterExpression(rgMiscCharges)
            rgMiscCharges.Rebind()
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgMiscCharges.AllowFilteringByColumn = False
            rgMiscCharges.Rebind()
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgMiscCharges)
        End If
        If e.CommandName = "InitInsert" Then
            rgMiscCharges.AllowFilteringByColumn = False
            ClearFilterExpression(rgMiscCharges)
            rgMiscCharges.MasterTableView.ClearSelectedItems()

        End If

    End Sub

    Protected Sub rgMiscCharges_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgMiscCharges.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing

            If rgMiscCharges.EditIndexes.Count > 0 Or rgMiscCharges.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("MiscChargesEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("MiscChargesDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then '' Edit
                DirectCast(cmdItem.FindControl("lnkMiscCharge"), LinkButton).Text = "Edit Miscellaneous Charge: " + DataBinder.Eval(e.Item.DataItem, "PM_MISC_CHARGE_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkMiscCharge"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkMiscCharge"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then '' Insert
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkMiscCharge"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkMiscCharge"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgMiscCharges.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbTitle As RadTextBox = TryCast(edititem("PM_MISC_CHARGE_CODE").FindControl("rtbPM_MISC_CHARGE_CODE"), RadTextBox)
                    rtbTitle.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If


            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgMiscCharges.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbCode As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDESCRIPTION"), RadTextBox)
                    rtbCode.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If

        '' Added By Vignesh Babu.S.S on 11-23-2016
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgMiscCharges.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
            TryCast(item.FindControl("rntbDisSeqEdit"), RadNumericTextBox).Value = "0"
        End If

    End Sub

    Protected Sub rgMiscCharges_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgMiscCharges.ItemInserted
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If

            If e.Exception.InnerException.Message.Contains("ORA-00001") Then

            Else
                lblErrMsg.Text = e.Exception.InnerException.Message
            End If

        End If

    End Sub

    Protected Sub rgMiscCharges_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgMiscCharges.ItemUpdated
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)


        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If

            If e.Exception.InnerException.Message.Contains("ORA-00001") Then

            Else
                lblErrMsg.Text = e.Exception.InnerException.Message
            End If

        End If

    End Sub

    Protected Sub rgMiscCharges_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgMiscCharges.ItemDeleted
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
        '' Updated By Vignesh Babu.S.S on 11-24-2016
        If rgMiscCharges.MasterTableView.GetColumn("PM_MISC_CHARGE_CODE").CurrentFilterValue = "" Then
            rgMiscCharges.MasterTableView.GetColumn("PM_MISC_CHARGE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        '' Updated By Vignesh Babu.S.S on 11-24-2016
        If rgMiscCharges.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgMiscCharges.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        '' Added By Vignesh Babu.S.S on 11-24-2016
        If rgMiscCharges.MasterTableView.GetColumn("PM_MISC_CHARGE_TYPES.DESCRIPTION").CurrentFilterValue = "" Then
            rgMiscCharges.MasterTableView.GetColumn("PM_MISC_CHARGE_TYPES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub EdsMiscCharges_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EdsMiscCharges.Inserted
        If e.Exception Is Nothing Then
            MiscKey = DirectCast(e.Entity, PMAdmin.PM_MISC_CHARGES).PM_MISC_CHARGE_ID
        End If
    End Sub

    Protected Sub EdsMiscCharges_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles EdsMiscCharges.Inserting
        If e.Exception Is Nothing Then
            TryCast(e.Entity, PMAdmin.PM_MISC_CHARGES).PM_MISC_CHARGE_CODE = TryCast(e.Entity, PMAdmin.PM_MISC_CHARGES).PM_MISC_CHARGE_CODE.ToUpper.Trim
        End If
    End Sub

    Protected Sub EdsMiscCharges_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles EdsMiscCharges.Updating
        TryCast(e.Entity, PMAdmin.PM_MISC_CHARGES).PM_MISC_CHARGE_CODE = TryCast(e.Entity, PMAdmin.PM_MISC_CHARGES).PM_MISC_CHARGE_CODE.ToUpper
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgMiscCharges_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgMiscCharges.PreRender
        If MiscKey = "" Then
            If rgMiscCharges.Items.Count > 0 And rgMiscCharges.EditIndexes.Count = 0 And Not rgMiscCharges.MasterTableView.IsItemInserted And rgMiscCharges.SelectedIndexes.Count = 0 Then
                rgMiscCharges.Items(0).Selected = True
                rgMiscCharges.SelectedIndexes.Add(0)
                rgMiscCharges.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgMiscCharges.MasterTableView.FindItemByKeyValue("PM_MISC_CHARGE_ID", Convert.ToInt32(MiscKey)) IsNot Nothing Then
                rgMiscCharges.MasterTableView.FindItemByKeyValue("PM_MISC_CHARGE_ID", Convert.ToInt32(MiscKey)).Selected = True
            End If
        End If
        If rgMiscCharges.AllowFilteringByColumn Then
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgMiscCharges.AllowFilteringByColumn Then
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub EdsMiscCharges_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EdsMiscCharges.Updated
        MiscKey = DirectCast(e.Entity, PMAdmin.PM_MISC_CHARGES).PM_MISC_CHARGE_ID
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub EdsMiscCharges_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles EdsMiscCharges.Selecting
        If rgMiscCharges.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgMiscCharges, e.DataSource.Where).ToUpper
        End If
    End Sub

End Class

