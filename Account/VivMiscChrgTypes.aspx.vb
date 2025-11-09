'============================================================================================================================================
' Purpose : To Manage Vivature Miscellaneous Charge Types.

'  Who                   When                What
''------                -------              -----
'' Nandhinidevi       23-Nov-2016           Initial  
''
'' Nandhinidevi       08-Dec-2016           GL_account Only shows GL_account number not a description and this column change in to Editable 
''                                          When edit button is clicked.
''
'' Vijay.B            09-Oct-2019           Added one new column Exclude_flag.
''===========================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Account_VivMiscChrgTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim VivMiscKey As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsVivMiscChargeTypes.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "PMContractSetup")
        sdsGLAccMisc.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgVivMiscCharge.MasterTableView.GetColumn("MISC_CHARGE_TYPE").CurrentFilterValue = "" Then
            rgVivMiscCharge.MasterTableView.GetColumn("MISC_CHARGE_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgVivMiscCharge.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgVivMiscCharge.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgVivMiscCharge.MasterTableView.GetColumn("INTERFACE_ACCOUNTS.GL_ACCOUNT").CurrentFilterValue = "" Then
            rgVivMiscCharge.MasterTableView.GetColumn("INTERFACE_ACCOUNTS.GL_ACCOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgVivMiscCharge.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgVivMiscCharge.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub rgVivMiscCharge_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgVivMiscCharge.ItemCommand
        ''Added by Vijay.B - 09-Oct-2019 - Pass parameter EXCLUDE_FLAG for insert and update.
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkExcludeFlag As CheckBox = DirectCast(e.Item.FindControl("chkExcludeFlag"), CheckBox)

            edsVivMiscChargeTypes.InsertParameters("EXCLUDE_FLAG").DefaultValue = IIf(chkExcludeFlag.Checked, "Y", "N")

            edsVivMiscChargeTypes.UpdateParameters("EXCLUDE_FLAG").DefaultValue = IIf(chkExcludeFlag.Checked, "Y", "N")
        End If
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                VivMiscKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_MISC_CHRG_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            VivMiscKey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgVivMiscCharge.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgVivMiscCharge.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgVivMiscCharge.AllowFilteringByColumn = True
            ClearFilterExpression(rgVivMiscCharge)
            rgVivMiscCharge.Rebind()
            TryCast(rgVivMiscCharge.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgVivMiscCharge.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgVivMiscCharge.AllowFilteringByColumn = False
            rgVivMiscCharge.Rebind()
            TryCast(rgVivMiscCharge.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgVivMiscCharge.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgVivMiscCharge)
        End If

        If e.CommandName = "InitInsert" Then
            rgVivMiscCharge.AllowFilteringByColumn = False
            ClearFilterExpression(rgVivMiscCharge)
            rgVivMiscCharge.MasterTableView.ClearSelectedItems()
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each VivMiscCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf VivMiscCol Is GridTemplateColumn Then
                Dim VivMiscClmn As GridTemplateColumn = TryCast(VivMiscCol, GridTemplateColumn)
                VivMiscClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgVivMiscCharge_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgVivMiscCharge.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgVivMiscCharge.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            ''To hide edit and delete button  while editing

            If rgVivMiscCharge.EditIndexes.Count > 0 Or rgVivMiscCharge.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditVivMisccharge").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then '' Edit
                DirectCast(cmdItem.FindControl("lnkVivMiscCharge"), LinkButton).Text = "Edit Vivature Miscellaneous Charge Type: " + DataBinder.Eval(e.Item.DataItem, "MISC_CHARGE_TYPE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkVivMiscCharge"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkVivMiscCharge"), LinkButton).Style.Add("Cursor", "default")
            End If
            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then '' Insert
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkVivMiscCharge"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkVivMiscCharge"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgVivMiscCharge.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbMISC_CHARGE_TYPE As RadTextBox = TryCast(edititem("MISC_CHARGE_TYPE").FindControl("rtbMISC_CHARGE_TYPE"), RadTextBox)
                rtbMISC_CHARGE_TYPE.Focus()
                Dim rntbDisplayseq As RadNumericTextBox = TryCast(edititem("DISPLAY_SEQ").FindControl("rntbDisplayseq"), RadNumericTextBox)
                rntbDisplayseq.Value = 0
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgVivMiscCharge.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbDescription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDescription"), RadTextBox)
                rtbDescription.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgVivMiscCharge_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgVivMiscCharge.ItemInserted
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

    Protected Sub rgVivMiscCharge_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgVivMiscCharge.ItemUpdated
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

    Protected Sub rgVivMiscCharge_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgVivMiscCharge.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsVivMiscChargeTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsVivMiscChargeTypes.Inserted
        If e.Exception Is Nothing Then
            VivMiscKey = DirectCast(e.Entity, PMContractSetupModel.PM_MISC_CHARGE_TYPES).PM_MISC_CHRG_TYP_ID
        End If
    End Sub

    Protected Sub edsVivMiscChargeTypes_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsVivMiscChargeTypes.Inserting
        Dim Misc_charge_types = TryCast(e.Entity, PMContractSetupModel.PM_MISC_CHARGE_TYPES)
        If Misc_charge_types.MISC_CHARGE_TYPE IsNot Nothing Then
            Misc_charge_types.MISC_CHARGE_TYPE = Misc_charge_types.MISC_CHARGE_TYPE.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsVivMiscChargeTypes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsVivMiscChargeTypes.Selecting
        If rgVivMiscCharge.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgVivMiscCharge, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsVivMiscChargeTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsVivMiscChargeTypes.Updated
        If e.Exception Is Nothing Then
            VivMiscKey = DirectCast(e.Entity, PMContractSetupModel.PM_MISC_CHARGE_TYPES).PM_MISC_CHRG_TYP_ID
        End If
    End Sub

    Protected Sub edsVivMiscChargeTypes_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsVivMiscChargeTypes.Updating
        Dim Misc_charge_types = TryCast(e.Entity, PMContractSetupModel.PM_MISC_CHARGE_TYPES)
        If Misc_charge_types.MISC_CHARGE_TYPE IsNot Nothing Then
            Misc_charge_types.MISC_CHARGE_TYPE = Misc_charge_types.MISC_CHARGE_TYPE.Trim.ToUpper
        End If
    End Sub

    Protected Sub rgVivMiscCharge_PreRender(sender As Object, e As System.EventArgs) Handles rgVivMiscCharge.PreRender
        If VivMiscKey = "" Then
            If rgVivMiscCharge.Items.Count > 0 And rgVivMiscCharge.EditIndexes.Count = 0 And Not rgVivMiscCharge.MasterTableView.IsItemInserted And rgVivMiscCharge.SelectedIndexes.Count = 0 Then
                rgVivMiscCharge.Items(0).Selected = True
                rgVivMiscCharge.SelectedIndexes.Add(0)
            End If
        Else
            If rgVivMiscCharge.MasterTableView.FindItemByKeyValue("PM_MISC_CHRG_TYP_ID", Convert.ToInt32(VivMiscKey)) IsNot Nothing Then
                rgVivMiscCharge.MasterTableView.FindItemByKeyValue("PM_MISC_CHRG_TYP_ID", Convert.ToInt32(VivMiscKey)).Selected = True
            End If
        End If

        If rgVivMiscCharge.AllowFilteringByColumn Then
            TryCast(rgVivMiscCharge.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgVivMiscCharge.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgVivMiscCharge.AllowFilteringByColumn Then
            TryCast(rgVivMiscCharge.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgVivMiscCharge.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgVivMiscCharge.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
