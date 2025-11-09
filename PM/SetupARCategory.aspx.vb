'' Purpose : To  Setup AR Category

''      Who                       When              What  
''   ----------                -----------         ---------
''     ManiMaran               18-Nov-2015         Initial
''
''    Jaiyanthi P H            13-Jan-2016         Added DISPLAY_FLAG in  RadGrid:rgARActions and rgARResponses
''
''    Kavikumar                 07-Apr-2016         Added New Columns (ATHLETIC,HEALTH,COUNSEL FLAG) In AR Allocation Code Grid (rgARAllocationCode)
''
''    Sridevi K R               08-aug-2016         Added STATE constraint in REASON column
''
''    Sridevi K R               06-Sep-2016         Added NO_INS_CHECK_FLAG in ar_responses
''
''    Vijaya Vaishnavi.J.M      13-Sep-2016         Add StyleSheet
''
''    Krishnamoorthy            07-Dec-2017         Add Nutrition? Column In rgARResponses and rgARAllocationCode
''=============================================================================================================================================
Imports System.Data
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.IO
Imports System.Web.Services
Partial Class PM_SetupARQueue
    Inherits System.Web.UI.Page
    Dim l_constr As New ConnString
    Dim ARCategory As String
    Dim ARAction As String
    Dim ARResponse As String
    Dim ARAllocationCode As String
    Dim ARResPattern As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsARCategories.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ARQueueModel")
        edsARResponses.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ARQueueModel")
        edsARActions.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ARQueueModel")
        sdsCategory.ConnectionString = l_constr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        edsARAllocationCode.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ARQueueModel")
        edsARResPattern.ConnectionString = l_constr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ARQueueModel")
        hfSaveChanges.Value = ""
    End Sub

    Protected Sub rgSetupARQueue_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSetupARQueue.ItemCommand
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cbAccMngr As CheckBox = DirectCast(e.Item.FindControl("cbAccMngr"), CheckBox)

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ARCategory = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_AR_CAT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ARCategory = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgSetupARQueue.ClientSettings.Selecting.AllowRowSelect = False
            rgSetupARQueue.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgSetupARQueue.ClientSettings.Selecting.AllowRowSelect = True
        End If

        Dim cbSystemDefined As CheckBox = DirectCast(e.Item.FindControl("cbSystemDefined"), CheckBox)
        Dim cbCombine As CheckBox = DirectCast(e.Item.FindControl("cbCombine"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsARCategories.InsertParameters("SYS_DEFINED_FLAG").DefaultValue = IIf(cbSystemDefined.Checked, "Y", "N")
            edsARCategories.InsertParameters("DEF_TO_ACC_MGR_FLAG").DefaultValue = IIf(cbAccMngr.Checked = True, "Y", "N")
            edsARCategories.InsertParameters("AR_COMBINE_FLAG").DefaultValue = IIf(cbCombine.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsARCategories.UpdateParameters("SYS_DEFINED_FLAG").DefaultValue = IIf(cbSystemDefined.Checked, "Y", "N")
            edsARCategories.UpdateParameters("DEF_TO_ACC_MGR_FLAG").DefaultValue = IIf(cbAccMngr.Checked = True, "Y", "N")
            edsARCategories.UpdateParameters("AR_COMBINE_FLAG").DefaultValue = IIf(cbCombine.Checked = True, "Y", "N")
        End If

        If e.CommandName = "InitInsert" Then
            HCClearFilter(rgSetupARQueue)
            rgSetupARQueue.AllowFilteringByColumn = False
            rgSetupARQueue.MasterTableView.ClearSelectedItems()
            If rgSetupARQueue.EditIndexes.Count = 0 Then
                rgSetupARQueue.EditItemStyle.BackColor = Drawing.Color.FromArgb(115, 183, 206)
            End If
            rgSetupARQueue.Rebind()
            rgARActions.Rebind()
            rgARResponses.Rebind()
            rgARAllocationCode.Rebind()
            rgResPattern.Rebind()

        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgSetupARQueue.ClientSettings.Selecting.AllowRowSelect = False
            rgSetupARQueue.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgSetupARQueue.ClientSettings.EnablePostBackOnRowClick = True
            rgSetupARQueue.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "RowClick" Then
            rgARActions.Rebind()
            rgARResponses.Rebind()
            rgARAllocationCode.Rebind()
            rgResPattern.Rebind()
        End If

        If e.CommandName = "RebindGrid" Then
            rgSetupARQueue.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgSetupARQueue.AllowFilteringByColumn = True
            TryCast(rgSetupARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARQueueShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSetupARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARQueueShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgSetupARQueue.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSetupARQueue.AllowFilteringByColumn = False
            rgSetupARQueue.Rebind()
            TryCast(rgSetupARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARQueueShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSetupARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARQueueShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgSetupARQueue)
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

    Protected Sub rgSetupARQueue_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSetupARQueue.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgSetupARQueue As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgSetupARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

            Dim imgEdit As ImageButton = TryCast(dataItem("ARCategoryEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("ARCategoryDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkARQueue"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkARQueueShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkARQueueClearFilter"), LinkButton).Visible = False
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkARQueue As LinkButton = DirectCast(cmdItem.FindControl("lnkARQueue"), LinkButton)
                lnkARQueue.Text = "Edit AR Categories : " + DataBinder.Eval(e.Item.DataItem, "CATEGORY_CODE".ToString)
                lnkARQueue.OnClientClick = "return false"
                lnkARQueue.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkARQueueClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkARQueueShowFilter"), LinkButton).Visible = False
            End If

            If rgSetupARQueue.EditIndexes.Count > 0 Or rgSetupARQueue.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSetupARQueue.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbCategory As RadTextBox = TryCast(edititem("CATEGORY_CODE").FindControl("rtbCategory"), RadTextBox)
                    rtbCategory.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSetupARQueue.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbDescription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDescription"), RadTextBox)
                    rtbDescription.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If
    End Sub

    Protected Sub rgSetupARQueue_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSetupARQueue.PreRender
        If ARCategory = "" Then
            If rgSetupARQueue.Items.Count > 0 And rgSetupARQueue.EditIndexes.Count = 0 And Not rgSetupARQueue.MasterTableView.IsItemInserted And rgSetupARQueue.SelectedIndexes.Count = 0 Then
                rgSetupARQueue.SelectedIndexes.Add(0)
                rgSetupARQueue.Items(0).Selected = True
                rgSetupARQueue.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgSetupARQueue.MasterTableView.FindItemByKeyValue("PM_AR_CAT_ID", Convert.ToInt32(ARCategory)) IsNot Nothing Then
                rgSetupARQueue.MasterTableView.FindItemByKeyValue("PM_AR_CAT_ID", Convert.ToInt32(ARCategory)).Selected = True
                rgSetupARQueue.MasterTableView.FindItemByKeyValue("PM_AR_CAT_ID", Convert.ToInt32(ARCategory)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgSetupARQueue.MasterTableView.Items.Count = 0 Then
            rgARActions.Rebind()
            rgARResponses.Rebind()
            rgARAllocationCode.Rebind()
            rgResPattern.Rebind()
        End If

        If rgSetupARQueue.EditIndexes.Count = 1 Or rgSetupARQueue.MasterTableView.IsItemInserted Then
            rgSetupARQueue.ClientSettings.Selecting.AllowRowSelect = False
            rgSetupARQueue.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgSetupARQueue.AllowFilteringByColumn Then
                TryCast(rgSetupARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARQueueShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgSetupARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARQueueShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgSetupARQueue.AllowFilteringByColumn Then
                TryCast(rgSetupARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARQueueShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgSetupARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARQueueShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgSetupARQueue.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARQueueClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub


    Protected Sub edsARCategories_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsARCategories.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            ARCategory = DirectCast(e.Entity, ARQueueModel.PM_AR_CATEGORIES).PM_AR_CAT_ID
        End If
    End Sub

    Protected Sub rgSetupARQueue_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSetupARQueue.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSetupARQueue_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSetupARQueue.ItemInserted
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

    Protected Sub rgSetupARQueue_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSetupARQueue.ItemUpdated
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

    Protected Sub rgARActions_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgARActions.ItemCommand
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgARActions As RadGrid = TryCast(sender, RadGrid)
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ARAction = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("AR_ACTION_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ARAction = ""
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbDisplayAR As CheckBox = DirectCast(e.Item.FindControl("cbDisplayAR"), CheckBox)

            edsARActions.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbDisplayAR.Checked = True, "Y", "N")
            edsARActions.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbDisplayAR.Checked = True, "Y", "N")
        End If


        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgARActions.ClientSettings.Selecting.AllowRowSelect = False
            rgARActions.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgARActions.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgARActions.AllowFilteringByColumn = False
            HCClearFilter(rgARActions)
            rgARActions.MasterTableView.ClearSelectedItems()
            If rgARActions.EditIndexes.Count = 0 Then
                rgARActions.EditItemStyle.BackColor = Drawing.Color.FromArgb(115, 183, 206)
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgARActions.AllowFilteringByColumn = True
            TryCast(rgARActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARActionsShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgARActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARActionsShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgARActions.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgARActions.AllowFilteringByColumn = False
            rgARActions.Rebind()
            TryCast(rgARActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARActionsShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgARActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARActionsShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgARActions)
        End If
    End Sub

    Protected Sub rgARActions_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgARActions.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgARActions.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

            Dim imgEdit As ImageButton = TryCast(dataItem("ARActionEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("ARActionDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkARActions"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkARActionsShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkARActionsClearFilter"), LinkButton).Visible = False
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")

            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkARActions As LinkButton = DirectCast(cmdItem.FindControl("lnkARActions"), LinkButton)
                lnkARActions.Text = "Edit AR Actions : " + DataBinder.Eval(e.Item.DataItem, "ACTION_CODE".ToString)
                lnkARActions.OnClientClick = "return false"
                lnkARActions.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkARActionsClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkARActionsShowFilter"), LinkButton).Visible = False
            End If

            If rgARActions.EditIndexes.Count > 0 Or rgARActions.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgARActions.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbAction As RadTextBox = TryCast(edititem("ACTION_CODE").FindControl("rtbAction"), RadTextBox)
                    rtbAction.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgARActions.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbDescription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDescription"), RadTextBox)
                    rtbDescription.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If
    End Sub

    Protected Sub rgARActions_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgARActions.PreRender
        If ARAction = "" Then
            If rgARActions.Items.Count > 0 And rgARActions.EditIndexes.Count = 0 And Not rgARActions.MasterTableView.IsItemInserted And rgARActions.SelectedIndexes.Count = 0 Then
                rgARActions.SelectedIndexes.Add(0)
                rgARActions.Items(0).Selected = True

            End If
        Else
            If rgARActions.MasterTableView.FindItemByKeyValue("AR_ACTION_ID", Convert.ToInt32(ARAction)) IsNot Nothing Then
                rgARActions.MasterTableView.FindItemByKeyValue("AR_ACTION_ID", Convert.ToInt32(ARAction)).Selected = True
            End If
        End If


        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgARActions.AllowFilteringByColumn Then
                TryCast(rgARActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARActionsShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgARActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARActionsShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgARActions.AllowFilteringByColumn Then
                TryCast(rgARActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARActionsShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgARActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARActionsShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgARActions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARActionsClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgARActions_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgARActions.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgARActions_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgARActions.ItemInserted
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

    Protected Sub rgARActions_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgARActions.ItemUpdated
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

    Protected Sub edsARActions_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsARActions.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            ARAction = DirectCast(e.Entity, ARQueueModel.AR_ACTIONS).AR_ACTION_ID
        End If
    End Sub

    Protected Sub rgARResponses_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgARResponses.ItemCommand
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim rgARResponses As RadGrid = TryCast(sender, RadGrid)
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim cbEditDay As CheckBox = DirectCast(e.Item.FindControl("cbEditDay"), CheckBox)
        Dim cbNeedAction As CheckBox = DirectCast(e.Item.FindControl("cbNeedAction"), CheckBox)

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ARResponse = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("AR_RESP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ARResponse = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgARResponses.ClientSettings.Selecting.AllowRowSelect = False
            rgARResponses.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgARResponses.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then

            Dim cbAthletic As CheckBox = DirectCast(e.Item.FindControl("cbAthletic"), CheckBox)
            Dim cbNutrition As CheckBox = DirectCast(e.Item.FindControl("cbNutrition"), CheckBox)
            Dim cbHealthCenter As CheckBox = DirectCast(e.Item.FindControl("cbHealthCenter"), CheckBox)
            Dim cbCounsel As CheckBox = DirectCast(e.Item.FindControl("cbCounsel"), CheckBox)
            Dim cbCarryOver As CheckBox = DirectCast(e.Item.FindControl("cbCarryOver"), CheckBox)
            Dim cbDisplay As CheckBox = DirectCast(e.Item.FindControl("cbDisplay"), CheckBox)
            '' Sridevi added on 09-06-2016
            Dim cbNoInsChk As CheckBox = DirectCast(e.Item.FindControl("cbNoInsChk"), CheckBox)

            edsARResponses.InsertParameters("ALLOWED_TO_EDIT_DAYS").DefaultValue = IIf(cbEditDay.Checked = True, "Y", "N")
            edsARResponses.InsertParameters("NEED_OUTBOUND_ACTION").DefaultValue = IIf(cbNeedAction.Checked = True, "Y", "N")
            edsARResponses.InsertParameters("ATHLETIC_FLAG").DefaultValue = IIf(cbAthletic.Checked = True, "Y", "N")
            edsARResponses.InsertParameters("NUTRITION_FLAG").DefaultValue = IIf(cbNutrition.Checked = True, "Y", "N")
            edsARResponses.InsertParameters("HEALTH_FLAG").DefaultValue = IIf(cbHealthCenter.Checked, "Y", "N")
            edsARResponses.InsertParameters("COUNSEL_FLAG").DefaultValue = IIf(cbCounsel.Checked, "Y", "N")
            edsARResponses.InsertParameters("CARRY_OVER_RESP_FLAG").DefaultValue = IIf(cbCarryOver.Checked, "Y", "N")
            edsARResponses.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbDisplay.Checked, "Y", "N")
            '' Sridevi added on 09-06-2016
            edsARResponses.InsertParameters("NO_INS_CHECK_FLAG").DefaultValue = IIf(cbNoInsChk.Checked = True, "Y", "N")

            edsARResponses.UpdateParameters("CARRY_OVER_RESP_FLAG").DefaultValue = IIf(cbCarryOver.Checked, "Y", "N")
            edsARResponses.UpdateParameters("COUNSEL_FLAG").DefaultValue = IIf(cbCounsel.Checked, "Y", "N")
            edsARResponses.UpdateParameters("HEALTH_FLAG").DefaultValue = IIf(cbHealthCenter.Checked, "Y", "N")
            edsARResponses.UpdateParameters("ATHLETIC_FLAG").DefaultValue = IIf(cbAthletic.Checked, "Y", "N")
            edsARResponses.UpdateParameters("NUTRITION_FLAG").DefaultValue = IIf(cbNutrition.Checked, "Y", "N")
            edsARResponses.UpdateParameters("ALLOWED_TO_EDIT_DAYS").DefaultValue = IIf(cbEditDay.Checked = True, "Y", "N")
            edsARResponses.UpdateParameters("NEED_OUTBOUND_ACTION").DefaultValue = IIf(cbNeedAction.Checked = True, "Y", "N")
            edsARResponses.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbDisplay.Checked = True, "Y", "N")
            '' Sridevi added on 09-06-2016
            edsARResponses.UpdateParameters("NO_INS_CHECK_FLAG").DefaultValue = IIf(cbNoInsChk.Checked = True, "Y", "N")
        End If

        If e.CommandName = "InitInsert" Then
            rgARResponses.AllowFilteringByColumn = False
            HCClearFilter(rgARResponses)
            rgARResponses.MasterTableView.ClearSelectedItems()
            If rgARResponses.EditIndexes.Count = 0 Then
                rgARResponses.EditItemStyle.BackColor = Drawing.Color.FromArgb(115, 183, 206)
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgARResponses.AllowFilteringByColumn = True
            TryCast(rgARResponses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARRespShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgARResponses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARRespShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgARResponses.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgARResponses.AllowFilteringByColumn = False
            rgARResponses.Rebind()
            TryCast(rgARResponses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARRespShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgARResponses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARRespShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgARResponses)
        End If
    End Sub

    Protected Sub rgARResponses_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgARResponses.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgARResponses As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgARResponses.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim rntbActionDays As RadNumericTextBox = TryCast(e.Item.FindControl("rntbActionDays"), RadNumericTextBox)

            Dim imgEdit As ImageButton = TryCast(dataItem("ARRespEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("ARRespDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkARRespons"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkARRespShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkARRespClearFilter"), LinkButton).Visible = False
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkARRespons"), LinkButton)
                lnkAddBtn.Text = "Edit AR Responses : " + DataBinder.Eval(e.Item.DataItem, "AR_RESP_CODE".ToString)
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkARRespClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkARRespShowFilter"), LinkButton).Visible = False
            End If

            If rgARResponses.EditIndexes.Count > 0 Or rgARResponses.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgARResponses.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbRespCode As RadTextBox = TryCast(edititem("AR_RESP_CODE").FindControl("rtbRespCode"), RadTextBox)
                    'rtbRespCode.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 13
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 14
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgARResponses.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim cbEditDay As CheckBox = DirectCast(e.Item.FindControl("cbEditDay"), CheckBox)
                    Dim rtbDescription As RadTextBox = TryCast(edititem("DESCRIPTION").FindControl("rtbDescription"), RadTextBox)

                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 13
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 14
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If
    End Sub

    Protected Sub rgARResponses_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgARResponses.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgARResponses_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgARResponses.ItemInserted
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

    Protected Sub rgARResponses_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgARResponses.ItemUpdated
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

    Protected Sub rgARResponses_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgARResponses.PreRender
        If ARResponse = "" Then
            If rgARResponses.Items.Count > 0 And rgARResponses.EditIndexes.Count = 0 And Not rgARResponses.MasterTableView.IsItemInserted And rgARResponses.SelectedIndexes.Count = 0 Then
                rgARResponses.SelectedIndexes.Add(0)
                rgARResponses.Items(0).Selected = True
            End If
        Else
            If rgARResponses.MasterTableView.FindItemByKeyValue("AR_RESP_ID", Convert.ToInt32(ARResponse)) IsNot Nothing Then
                rgARResponses.MasterTableView.FindItemByKeyValue("AR_RESP_ID", Convert.ToInt32(ARResponse)).Selected = True

            End If
        End If


        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgARResponses.AllowFilteringByColumn Then
                TryCast(rgARResponses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARRespShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgARResponses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARRespShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgARResponses.AllowFilteringByColumn Then
                TryCast(rgARResponses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARRespShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgARResponses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARRespShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgARResponses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARRespClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsARResponses_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsARResponses.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            ARResponse = DirectCast(e.Entity, ARQueueModel.AR_RESPONSES).AR_RESP_ID
        End If
    End Sub

    Protected Sub edsARActions_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsARActions.Selecting
        If rgSetupARQueue.SelectedValue IsNot Nothing Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += " it.PM_AR_CAT_ID = " & If(rgSetupARQueue.SelectedValue Is Nothing, "0", rgSetupARQueue.SelectedValue)
        Else
            e.DataSource.Where = " it.PM_AR_CAT_ID = 0"
        End If

        If rgARActions.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_constr.GenerateWhereClause(rgARActions, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsARResponses_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsARResponses.Selecting
        If rgSetupARQueue.SelectedValue IsNot Nothing Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += " it.PM_AR_CAT_ID = " & If(rgSetupARQueue.SelectedValue Is Nothing, "0", rgSetupARQueue.SelectedValue)
        Else
            e.DataSource.Where = " it.PM_AR_CAT_ID = 0"
        End If

        If rgARResponses.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_constr.GenerateWhereClause(rgARResponses, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsARCategories_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsARCategories.Inserting

    End Sub

    Protected Sub edsARCategories_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsARCategories.Selecting
        If rgSetupARQueue.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_constr.GenerateWhereClause(rgSetupARQueue, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgSetupARQueue.MasterTableView.GetColumn("CATEGORY_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgSetupARQueue.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgSetupARQueue.MasterTableView.GetColumn("PRIORITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgSetupARQueue.MasterTableView.GetColumn("DEF_TO_ACC_MGR_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgSetupARQueue.MasterTableView.GetColumn("SYS_DEFINED_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgSetupARQueue.MasterTableView.GetColumn("AR_COMBINE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith


        rgARActions.MasterTableView.GetColumn("ACTION_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgARActions.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgARResponses.MasterTableView.GetColumn("AR_RESP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgARResponses.MasterTableView.GetColumn("NEXT_ACTION_IN_DAYS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgARResponses.MasterTableView.GetColumn("ALLOWED_TO_EDIT_DAYS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgARResponses.MasterTableView.GetColumn("NEED_OUTBOUND_ACTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgARResponses.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgARResponses.MasterTableView.GetColumn("PM_AR_CATEGORIES1.CATEGORY_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgARAllocationCode.MasterTableView.GetColumn("CLAIM_ALLOCATION_CODES.ALLOCATION_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgARAllocationCode.MasterTableView.GetColumn("CLAIM_ALLOCATION_CODES.ALLOCATION_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgARAllocationCode.MasterTableView.GetColumn("CLAIM_ALLOCATION_CODES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgResPattern.MasterTableView.GetColumn("RESPONSE_PATTERN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

    End Sub

    Protected Sub edsARResponses_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsARResponses.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            ARResponse = DirectCast(e.Entity, ARQueueModel.AR_RESPONSES).AR_RESP_ID
        End If
    End Sub

    Protected Sub edsARCategories_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsARCategories.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            ARCategory = DirectCast(e.Entity, ARQueueModel.PM_AR_CATEGORIES).PM_AR_CAT_ID
        End If
    End Sub

    Protected Sub edsARActions_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsARActions.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            ARAction = DirectCast(e.Entity, ARQueueModel.AR_ACTIONS).AR_ACTION_ID
        End If
    End Sub
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAllocCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String = ""
        Dim matchStr As String = ""
        Dim l_connstr As New ConnString

        matchStr = context("matchStr").ToString.ToUpper & "%"

        If context("matchStr").ToString <> "" Then
            If Not context("matchStr").ToString = "" Then
                If context("Pm_ARcategory_id") <> "" Then
                    query = "SELECT " & _
                      " cac.allocation_type " & _
                      " , cac.allocation_code " & _
                      " , cac.description " & _
                      " , cac.clm_alloc_id " & _
               " FROM " & _
                       "  claim_allocation_codes cac " & _
               " WHERE " & _
                       " cac.ar_flag = 'Y' " & _
                       " AND NOT EXISTS " & _
                                    " (SELECT " & _
                                                " 1 " & _
                                       " FROM " & _
                                                " pm_ar_cat_alloc_codes pacac " & _
                                       " WHERE " & _
                                                " pacac.clm_alloc_id = cac.clm_alloc_id " & _
                                                " AND pacac.pm_ar_cat_id = " & context("Pm_ARcategory_id") & " ) " & _
                       "  AND ( cac.allocation_type LIKE '" & matchStr & "'" & _
                       "    OR cac.allocation_code LIKE '" & matchStr & "'" & _
                       "    OR cac.description LIKE '" & matchStr & "'" & _
                       ")"
                End If
            End If
            Dim con As New OracleConnection
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPlanNum As New OracleDataAdapter(cmd)
            Dim dtPlanNum As New DataTable()

            Try
                Dim items As New Generic.List(Of ComboBoxItem)()
                con.Open()
                daPlanNum.Fill(dtPlanNum)

                For Each dtRow As DataRow In dtPlanNum.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("allocation_type").ToString()
                    itemData.Value = dtRow("clm_alloc_id").ToString()

                    itemData.Attributes("AllocationType") = dtRow("allocation_type").ToString()
                    itemData.Attributes("AllocationCode") = dtRow("allocation_code").ToString()
                    itemData.Attributes("Description") = dtRow("description").ToString()
                    itemData.Attributes("ClmAllcId") = dtRow("clm_alloc_id").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtPlanNum.Dispose()
                daPlanNum.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Public Class ComboBoxItem
        Private _text As String
        Private _value As String

        Public Property Text() As String
            Get
                Return _text
            End Get
            Set(ByVal value As String)
                _text = value
            End Set
        End Property

        Public Property Value() As String
            Get
                Return _value
            End Get
            Set(ByVal value As String)
                _value = value
            End Set
        End Property
    End Class

    Protected Sub rgARAllocationCode_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgARAllocationCode.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ARAllocationCode = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_AR_CAT_ALLOC_CODE_ID").ToString
            End If
        End If

        If e.CommandName = "PerformInsert" Then
            edsARAllocationCode.InsertParameters("CLM_ALLOC_ID").DefaultValue = TryCast(e.Item.FindControl("rcbAllocCode"), RadComboBox).SelectedValue
            edsARAllocationCode.InsertParameters("PM_AR_CAT_ID").DefaultValue = rgSetupARQueue.SelectedValue
            edsARAllocationCode.InsertParameters("ATHLETIC_FLAG").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbAthlectic"), CheckBox).Checked = True, "Y", "N")
            edsARAllocationCode.InsertParameters("HEALTH_FLAG").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbHealth"), CheckBox).Checked = True, "Y", "N")
            edsARAllocationCode.InsertParameters("NUTRITION_FLAG").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbNutrition"), CheckBox).Checked = True, "Y", "N")
            edsARAllocationCode.InsertParameters("COUNSEL_FLAG").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbCounsel"), CheckBox).Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsARAllocationCode.UpdateParameters("ATHLETIC_FLAG").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbAthlectic"), CheckBox).Checked = True, "Y", "N")
            edsARAllocationCode.UpdateParameters("NUTRITION_FLAG").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbNutrition"), CheckBox).Checked = True, "Y", "N")
            edsARAllocationCode.UpdateParameters("HEALTH_FLAG").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbHealth"), CheckBox).Checked = True, "Y", "N")
            edsARAllocationCode.UpdateParameters("COUNSEL_FLAG").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbCounsel"), CheckBox).Checked = True, "Y", "N")
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ARAllocationCode = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgARAllocationCode.ClientSettings.Selecting.AllowRowSelect = False
            rgARAllocationCode.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgARAllocationCode.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgARAllocationCode.AllowFilteringByColumn = False
            HCClearFilter(rgARAllocationCode)
            rgARAllocationCode.MasterTableView.ClearSelectedItems()
            If rgARAllocationCode.EditIndexes.Count = 0 Then
                rgARAllocationCode.EditItemStyle.BackColor = Drawing.Color.FromArgb(115, 183, 206)
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgARAllocationCode.AllowFilteringByColumn = True
            TryCast(rgARAllocationCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARAllocShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgARAllocationCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARAllocShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgARAllocationCode.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgARAllocationCode.AllowFilteringByColumn = False
            rgARAllocationCode.Rebind()
            TryCast(rgARAllocationCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARAllocShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgARAllocationCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARAllocShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgARAllocationCode)
        End If


    End Sub



    Protected Sub rgARAllocationCode_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgARAllocationCode.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgARAllocationCode.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkARAllocCode"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkARAllocShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkARAllocClearFilter"), LinkButton).Visible = False
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkARAllocCode"), LinkButton)
                lnkAddBtn.Text = "Edit AR Allocation Code : " + DataBinder.Eval(e.Item.DataItem, "CLAIM_ALLOCATION_CODES.ALLOCATION_CODE".ToString)
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkARAllocClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkARAllocShowFilter"), LinkButton).Visible = False
            End If

            If rgARAllocationCode.EditIndexes.Count > 0 Or rgARAllocationCode.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("ARAllocEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("ARAllocDelcmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgARAllocationCode.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbAllocCode As RadComboBox = TryCast(edititem("CLAIM_ALLOCATION_CODES.ALLOCATION_TYPE").FindControl("rcbAllocCode"), RadComboBox)
                    rcbAllocCode.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgARAllocationCode.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgARAllocationCode_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgARAllocationCode.ItemInserted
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

    Protected Sub rgARAllocationCode_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgARAllocationCode.PreRender
        If ARAllocationCode = "" Then
            If rgARAllocationCode.Items.Count > 0 And rgARAllocationCode.EditIndexes.Count = 0 And Not rgARAllocationCode.MasterTableView.IsItemInserted And rgARAllocationCode.SelectedIndexes.Count = 0 Then
                rgARAllocationCode.SelectedIndexes.Add(0)
                rgARAllocationCode.Items(0).Selected = True
            End If
        Else
            If rgARAllocationCode.MasterTableView.FindItemByKeyValue("PM_AR_CAT_ALLOC_CODE_ID", Convert.ToInt32(ARAllocationCode)) IsNot Nothing Then
                rgARAllocationCode.MasterTableView.FindItemByKeyValue("PM_AR_CAT_ALLOC_CODE_ID", Convert.ToInt32(ARAllocationCode)).Selected = True
            End If
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgARAllocationCode.AllowFilteringByColumn Then
                TryCast(rgARAllocationCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARAllocShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgARAllocationCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARAllocShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgARAllocationCode.AllowFilteringByColumn Then
                TryCast(rgARAllocationCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARAllocShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgARAllocationCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARAllocShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgARAllocationCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARAllocClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsARAllocationCode_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsARAllocationCode.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            ARAllocationCode = DirectCast(e.Entity, ARQueueModel.PM_AR_CAT_ALLOC_CODES).PM_AR_CAT_ALLOC_CODE_ID
        End If
    End Sub

    Protected Sub edsARAllocationCode_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsARAllocationCode.Selecting
        If rgSetupARQueue.SelectedValue IsNot Nothing Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += " it.PM_AR_CAT_ID = " & If(rgSetupARQueue.SelectedValue Is Nothing, "0", rgSetupARQueue.SelectedValue)
        Else
            e.DataSource.Where = " it.PM_AR_CAT_ID = 0"
        End If

        If rgARAllocationCode.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_constr.GenerateWhereClause(rgARAllocationCode, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgResPattern_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgResPattern.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ARResPattern = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_AR_CAT_CLAIM_RESP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ARResPattern = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgResPattern.ClientSettings.Selecting.AllowRowSelect = False
            rgResPattern.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgResPattern.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgResPattern.AllowFilteringByColumn = False
            HCClearFilter(rgResPattern)
            rgResPattern.MasterTableView.ClearSelectedItems()
            If rgResPattern.EditIndexes.Count = 0 Then
                rgResPattern.EditItemStyle.BackColor = Drawing.Color.FromArgb(115, 183, 206)
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgResPattern.AllowFilteringByColumn = True
            TryCast(rgResPattern.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARResPatternShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgResPattern.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARResPatternShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgResPattern.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgResPattern.AllowFilteringByColumn = False
            rgResPattern.Rebind()
            TryCast(rgResPattern.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARResPatternShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgResPattern.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARResPatternShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgResPattern)
        End If
    End Sub



    Protected Sub rgResPattern_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgResPattern.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgResPattern.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editedItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkARResPattern"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkARResPatternShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkARResPatternClearFilter"), LinkButton).Visible = False
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkARResPattern"), LinkButton)
                lnkAddBtn.Text = "Edit EDI Response Code : " + DataBinder.Eval(e.Item.DataItem, "RESPONSE_PATTERN".ToString)
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkARResPatternClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkARResPatternShowFilter"), LinkButton).Visible = False
            End If


            If rgResPattern.EditIndexes.Count > 0 Or rgResPattern.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("AREDIRespEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("AREDIRespDelcmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If


            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgResPattern.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbResPattern As RadTextBox = TryCast(edititem("RESPONSE_PATTERN").FindControl("rtbResPattern"), RadTextBox)
                    rtbResPattern.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgResPattern.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbResPattern As RadTextBox = TryCast(edititem("RESPONSE_PATTERN").FindControl("rtbResPattern"), RadTextBox)
                    rtbResPattern.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub edsARResPattern_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsARResPattern.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            ARResPattern = DirectCast(e.Entity, ARQueueModel.PM_AR_CAT_CLM_RES_PATTERNS).PM_AR_CAT_CLAIM_RESP_ID
        End If
    End Sub

    Protected Sub edsARResPattern_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsARResPattern.Selecting
        If rgSetupARQueue.SelectedValue IsNot Nothing Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += " it.PM_AR_CAT_ID = " & If(rgSetupARQueue.SelectedValue Is Nothing, "0", rgSetupARQueue.SelectedValue)
        Else
            e.DataSource.Where = " it.PM_AR_CAT_ID = 0"
        End If

        If rgResPattern.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_constr.GenerateWhereClause(rgResPattern, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgResPattern_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgResPattern.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgResPattern_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgResPattern.ItemInserted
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

    Protected Sub rgResPattern_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgResPattern.ItemUpdated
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

    Protected Sub rgResPattern_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgResPattern.PreRender
        If ARResPattern = "" Then
            If rgResPattern.Items.Count > 0 And rgResPattern.EditIndexes.Count = 0 And Not rgResPattern.MasterTableView.IsItemInserted And rgResPattern.SelectedIndexes.Count = 0 Then
                rgResPattern.SelectedIndexes.Add(0)
                rgResPattern.Items(0).Selected = True
            End If
        Else
            If rgResPattern.MasterTableView.FindItemByKeyValue("PM_AR_CAT_CLAIM_RESP_ID", Convert.ToInt32(ARResPattern)) IsNot Nothing Then
                rgResPattern.MasterTableView.FindItemByKeyValue("PM_AR_CAT_CLAIM_RESP_ID", Convert.ToInt32(ARResPattern)).Selected = True
            End If
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgResPattern.AllowFilteringByColumn Then
                TryCast(rgResPattern.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARResPatternShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgResPattern.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARResPatternShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgResPattern.AllowFilteringByColumn Then
                TryCast(rgResPattern.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARResPatternShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgResPattern.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARResPatternShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgResPattern.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkARResPatternClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsARResPattern_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsARResPattern.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            ARResPattern = DirectCast(e.Entity, ARQueueModel.PM_AR_CAT_CLM_RES_PATTERNS).PM_AR_CAT_CLAIM_RESP_ID
        End If
    End Sub
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAllocationCodes(ByVal AllocID As String, ByVal AthleticFlag As String, ByVal NutritionFlag As String, ByVal HealthFlag As String, ByVal CounselFlag As String) As System.Collections.Generic.IList(Of CategoryList)
        Dim Con As New OracleConnection
        Dim Cmd As New OracleCommand
        Dim l_Sqlconnstr As New ConnString
        Dim CategoryList As New System.Collections.Generic.List(Of CategoryList)
        Dim daCategory As New OracleDataAdapter
        Dim dsCategory As New DataSet()
        Dim l_Category As New CategoryList

        Con.ConnectionString = l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try


            Dim Query As String = String.Format(" SELECT " &
                                                " pac.category_code             category_code " &
                                                " ,pacac.Athletic_flag             Athletic_flag" &
                                                " ,pacac.Health_flag               Health_flag" &
                                                " ,pacac.Counsel_flag              Counsel_flag" &
                                                " ,pacac.nutrition_flag          Nutrition_flag " &
                                  " FROM " &
                                                " pm_ar_cat_alloc_codes                pacac " &
                                                " JOIN pm_Ar_categories                pac         ON  (pac.pm_ar_cat_id = pacac.pm_ar_cat_id ) " &
                                  " WHERE " &
                                                " pacac.clm_alloc_id = " & AllocID & " " &
                                                " AND EXISTS (" &
                                                    " SELECT " &
                                                    "       1 " &
                                                    " FROM " &
                                                    "       pm_ar_cat_alloc_codes s_pac " &
                                                    " WHERE " &
                                                    "       s_pac.clm_alloc_id =  pacac.clm_alloc_id" &
                                                    "       AND ( " &
                                                    "               ( s_pac.Counsel_flag = '" & CounselFlag & "' AND '" & CounselFlag & "'  = 'Y' ) " &
                                                    "           OR " &
                                                    "               ( s_pac.athletic_flag = '" & AthleticFlag & "' AND '" & AthleticFlag & "'  = 'Y' ) " &
                                                    "           OR " &
                                                    "               ( s_pac.health_flag  =  '" & HealthFlag & "' AND '" & HealthFlag & "' = 'Y' )" &
                                                    "           OR " &
                                                    "               ( s_pac.nutrition_flag  =  '" & NutritionFlag & "' AND '" & NutritionFlag & "' = 'Y' )" &
                                                    "       ) " &
                                                " )" &
                                  "ORDER BY" &
                                            " pac.category_code ")


            Con.Open()
            Cmd = New OracleCommand(Query, Con)
            daCategory.SelectCommand = Cmd
            daCategory.Fill(dsCategory)

            For Each drCategory As DataRow In dsCategory.Tables(0).Rows
                l_Category = New CategoryList
                l_Category.Category = drCategory("category_code").ToString
                l_Category.AthleticFlag = drCategory("Athletic_flag").ToString
                l_Category.NutritionFlag = drCategory("Nutrition_flag").ToString
                l_Category.HealthFlag = drCategory("Health_flag").ToString
                l_Category.CounselFlag = drCategory("Counsel_flag").ToString
                l_Category.ErrMsg = "SUCCESS"
                l_Category.RowCount = dsCategory.Tables(0).Rows.Count
                CategoryList.Add(l_Category)
            Next
            If dsCategory.Tables(0).Rows.Count = 0 Then
                l_Category = New CategoryList
                l_Category.Category = ""
                l_Category.ErrMsg = "SUCCESS"
                l_Category.RowCount = 0
                CategoryList.Add(l_Category)
            End If

        Catch ex As Exception
            l_Category = New CategoryList
            l_Category.ErrMsg = ex.Message
            l_Category.RowCount = dsCategory.Tables(0).Rows.Count
            Con.Close()
            Cmd.Dispose()
        Finally
            Con.Close()
            Cmd.Dispose()
            dsCategory.Clear()
            dsCategory.Dispose()
        End Try
        Return CategoryList
    End Function

    Public Class CategoryList
        Private _Category As String
        Private _AthleticFlag As String
        Private _NutritionFlag As String
        Private _HealthFlag As String
        Private _CounselFlag As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property Category() As String
            Get
                Return Me._Category
            End Get
            Set(ByVal value As String)
                If Me._Category <> value Then
                    Me._Category = value
                End If
            End Set
        End Property
        Public Property AthleticFlag() As String
            Get
                Return Me._AthleticFlag
            End Get
            Set(ByVal value As String)
                If Me._AthleticFlag <> value Then
                    Me._AthleticFlag = value
                End If
            End Set
        End Property

        Public Property NutritionFlag() As String
            Get
                Return Me._NutritionFlag
            End Get
            Set(ByVal value As String)
                If Me._NutritionFlag <> value Then
                    Me._NutritionFlag = value
                End If
            End Set
        End Property
        Public Property CounselFlag() As String
            Get
                Return Me._CounselFlag
            End Get
            Set(ByVal value As String)
                If Me._CounselFlag <> value Then
                    Me._CounselFlag = value
                End If
            End Set
        End Property
        Public Property HealthFlag() As String
            Get
                Return Me._HealthFlag
            End Get
            Set(ByVal value As String)
                If Me._HealthFlag <> value Then
                    Me._HealthFlag = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEditAllocations(ByVal AllocID As String, ByVal ARCatID As String, ByVal AthleticFlag As String, ByVal NutritionFlag As String, ByVal HealthFlag As String, ByVal CounselFlag As String, ByVal PmARAllocId As String) As System.Collections.Generic.IList(Of CategoryList)
        Dim Con As New OracleConnection
        Dim Cmd As New OracleCommand
        Dim l_Sqlconnstr As New ConnString
        Dim CategoryList As New System.Collections.Generic.List(Of CategoryList)
        Dim daCategory As New OracleDataAdapter
        Dim dsCategory As New DataSet()
        Dim l_Category As New CategoryList

        Con.ConnectionString = l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try

            Dim Query As String = String.Format(" SELECT " & _
                                                " pac.category_code             category_code " & _
                                                " ,pacac.Athletic_flag             Athletic_flag" & _
                                                " ,pacac.Health_flag               Health_flag" & _
                                                " ,pacac.Counsel_flag              Counsel_flag" & _
                                                " ,pacac.Nutrition_Flag            Nutrition_flag" & _
                                  " FROM " & _
                                                " pm_ar_cat_alloc_codes                pacac " & _
                                                " JOIN pm_Ar_categories                pac         ON  (pac.pm_ar_cat_id = pacac.pm_ar_cat_id ) " & _
                                  " WHERE " & _
                                                " pacac.clm_alloc_id = " & AllocID & " " & _
                                                "AND EXISTS (" & _
                                                            " SELECT " & _
                                                                        "  1 " & _
                                                            " FROM " & _
                                                                        " pm_ar_cat_alloc_codes s_pac " & _
                                                             " WHERE " & _
                                                                        " s_pac.clm_alloc_id =  pacac.clm_alloc_id" & _
                                                                        " AND s_pac.pm_ar_cat_id <> " & ARCatID & " " & _
                                                                  " AND( " & _
                                                                        " ( s_pac.Counsel_flag = '" & CounselFlag & "' AND '" & CounselFlag & "'  = 'Y' ) " & _
                                                                 " OR " & _
                                                                        " ( s_pac.athletic_flag = '" & AthleticFlag & "' AND '" & AthleticFlag & "'  = 'Y' ) " & _
                                                                 " OR " & _
                                                                        "( s_pac.health_flag  =  '" & HealthFlag & "' AND '" & HealthFlag & "' = 'Y' )" & _
                                                                 " OR " & _
                                                                        "( s_pac.nutrition_flag = '" & NutritionFlag & "' AND '" & NutritionFlag & "' = 'Y' )" & _
                                                                 " ))" & _
                                  "ORDER BY" & _
                                            " pac.category_code ")


            Con.Open()
            Cmd = New OracleCommand(Query, Con)
            daCategory.SelectCommand = Cmd
            daCategory.Fill(dsCategory)

            For Each drCategory As DataRow In dsCategory.Tables(0).Rows
                l_Category = New CategoryList
                l_Category.Category = drCategory("category_code").ToString
                l_Category.AthleticFlag = drCategory("Athletic_flag").ToString
                l_Category.NutritionFlag = drCategory("Nutrition_flag").ToString
                l_Category.HealthFlag = drCategory("Health_flag").ToString
                l_Category.CounselFlag = drCategory("Counsel_flag").ToString
                l_Category.ErrMsg = "SUCCESS"
                l_Category.RowCount = dsCategory.Tables(0).Rows.Count
                CategoryList.Add(l_Category)
            Next
            If dsCategory.Tables(0).Rows.Count = 0 Then
                l_Category = New CategoryList
                l_Category.Category = ""
                l_Category.ErrMsg = "SUCCESS"
                l_Category.RowCount = 0
                CategoryList.Add(l_Category)
            End If

        Catch ex As Exception
            l_Category = New CategoryList
            l_Category.ErrMsg = ex.Message
            l_Category.RowCount = dsCategory.Tables(0).Rows.Count
            Con.Close()
            Cmd.Dispose()
        Finally
            Con.Close()
            Cmd.Dispose()
            dsCategory.Clear()
            dsCategory.Dispose()
        End Try

        Return CategoryList
    End Function

    
End Class
