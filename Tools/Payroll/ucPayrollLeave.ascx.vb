''================================================================================================================================
''================================================================================================================================
' This user control is being called from the following pages:
'' Page Name                           Menu Name                           Created By
'' ------------------           --------------------------------     ------------------------------------------
'' PayrollClientInfo.aspx              Payroll                              Saranya
''================================================================================================================================
''Following code should be added in calling programs :
''
'' Pass CLIENT_PAY_INFO_ID while calling the usercontrol as a hiddenfield(hfPayInfoIdLeave)
'' TryCast(ucPayrollLeave.FindControl("hfPayInfoIdLeave"), HiddenField).Value = hfPayrollid.Value
''
''================================================================================================================================
''
''Modification History:
''
''
'' Who              When           What
''--------        ---------        -------
''
''Saranya.K       08-April-14      Intial
''Palani          05-Oct-15        Added new model PayLeaveWorkCompModel and removed PayrollModel for performance issue.
''  Uma             07-Oct-15       Made Changes for loading usercontrol Ondemand
'' KaviKumar        11-Nov_15       To Fix the Filter Issue and Save Changes cancel Changes alert issue
'' Yogesh R         11-March-16     Rework
'' Ramsekar.K       26-Aug-16       Remove Mandatory Field for Excess CarryOver column(rcbExcessOver) in rgLeaveAccrual grid.
'' Ramsekar.K       29-Aug-16       Fixed Spelling mistake in Leave Accrual and Accrual Tier Grid. Fixed Scrolling problem in Leave Accrual.
'' Ramsekar.K       30-Aug-16       Fixed Spelling mistake in View Payroll Client Info (Accrue For and Accrual Tiers Grid).
'' Ramsekar.K       31-Aug-16       Binding Problem fixed - Number Format changes from {0:#,###} to {0:n0}.
'' Ramsekar.K       15-Sep-16       Remove Style - background-color.
''
'' Vignesh Babu.S.S 02-Dec-16       To Set Grid Min Height 
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Partial Class Tools_Payroll_ucPayrollLeave
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim leaveKey As String = ""
    Dim LeaveAccurKey As String = ""
    Dim TimeCodeKey As String = ""
    Dim AccurTiersKey As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        edsAccrualTiers.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLeaveWorkCompModel")
        edsLeaveAccrual.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLeaveWorkCompModel")
        sdsLeaveType.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsExcessCarryOver.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsLeaveAccrualClasses.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLeaveWorkCompModel")
        edsClientPayTimeCode.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLeaveWorkCompModel")
        sdsClientPayTimeCodes.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        hfLeaveSaveChanges.Value = ""
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")

        rgLeave.MasterTableView.Columns.FindByUniqueName("EditLeave").Visible = False
        rgLeave.MasterTableView.Columns.FindByUniqueName("DeleteLeave").Visible = False

        rgLeaveAccrual.MasterTableView.Columns.FindByUniqueName("EditLeaveAccrual").Visible = False
        rgLeaveAccrual.MasterTableView.Columns.FindByUniqueName("DeleteLeaveAccrual").Visible = False

        rgAccrueFor.MasterTableView.Columns.FindByUniqueName("EditTimeCodes").Visible = False
        rgAccrueFor.MasterTableView.Columns.FindByUniqueName("DeleteTimeCodes").Visible = False

        rgAccrualTiers.MasterTableView.Columns.FindByUniqueName("EditAccrualTiers").Visible = False
        rgAccrualTiers.MasterTableView.Columns.FindByUniqueName("DeleteAccrualTiers").Visible = False
    End Sub
    Protected Sub ClearPayLeaveFilterFunction(ByVal filtergrid As RadGrid)
        For Each GridPayLeaveCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf GridPayLeaveCol Is GridTemplateColumn Then
                Dim PayLeaveTemplaClmn As GridTemplateColumn = TryCast(GridPayLeaveCol, GridTemplateColumn)
                PayLeaveTemplaClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgLeave_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgLeave.ItemCommand


        If e.CommandName = "RowClick" Then
            rgLeaveAccrual.Rebind()
        End If

        Dim cmdItem As GridCommandItem = DirectCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgLeave.AllowFilteringByColumn = True
            ClearPayLeaveFilterFunction(rgLeave)
            rgLeave.Rebind()
            TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgLeave.AllowFilteringByColumn = False
            rgLeave.Rebind()
            TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearPayLeaveFilterFunction(rgLeave)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                leaveKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("LEAVE_ACCR_CLS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            leaveKey = ""
        End If
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfLeaveSaveChanges.Value = "yes"
        ElseIf e.CommandName = "Cancel" Then
            hfLeaveSaveChanges.Value = ""
        End If


        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkActive As CheckBox = DirectCast(e.Item.FindControl("chkActive"), CheckBox)

            edsLeaveAccrualClasses.InsertParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActive.Checked, "Y", "N")

            edsLeaveAccrualClasses.UpdateParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActive.Checked, "Y", "N")
        End If

        If e.CommandName = "InitInsert" Then
            ClearPayLeaveFilterFunction(rgLeave)
            rgLeave.AllowFilteringByColumn = False
            rgLeave.Rebind()
        End If
    End Sub

    Protected Sub rgLeave_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgLeave.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgLeave.EditIndexes.Count > 0 Or rgLeave.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditLeave").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteLeave").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Leave: " + DataBinder.Eval(e.Item.DataItem, "LEAVE_ACCR_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgLeave.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("LEAVE_ACCR_CODE").FindControl("rtbLeaveAccrCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgLeave.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("LEAVE_ACCR_CODE").FindControl("rtbLeaveAccrCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgLeave_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgLeave.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgLeave_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgLeave.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfLeaveSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub rgLeave_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgLeave.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfLeaveSaveChanges.Value = ""
        End If
    End Sub



    Protected Sub rgLeave_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgLeave.PreRender
        If leaveKey = "" Then
            If rgLeave.MasterTableView.Items.Count <> 0 And rgLeave.SelectedItems.Count = 0 And rgLeave.EditIndexes.Count = 0 And Not rgLeave.MasterTableView.IsItemInserted Then
                rgLeave.SelectedIndexes.Add(0)
                rgLeave.Items(0).Selected = True
                rgLeave.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgLeave.MasterTableView.FindItemByKeyValue("LEAVE_ACCR_CLS_ID", Convert.ToInt32(leaveKey)) IsNot Nothing Then
                rgLeave.MasterTableView.FindItemByKeyValue("LEAVE_ACCR_CLS_ID", Convert.ToInt32(leaveKey)).Selected = True
            End If
        End If

        If rgLeave.EditIndexes.Count = 1 Or rgLeave.MasterTableView.IsItemInserted Then
            rgLeave.ClientSettings.Selecting.AllowRowSelect = False
            rgLeave.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgLeave.ClientSettings.Selecting.AllowRowSelect = True
            rgLeave.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If rgLeave.MasterTableView.IsItemInserted Or rgLeave.MasterTableView.Items.Count = 0 Then
            rgLeaveAccrual.Rebind()
        End If

        If rgLeave.AllowFilteringByColumn Then
            TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgLeave.AllowFilteringByColumn Then
            TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
        If Request("Context") = "View" Then
            BindViewPage(rgLeave, "Leave")
        End If
    End Sub

    Protected Sub rgLeaveAccrual_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgLeaveAccrual.ItemCommand
        If e.CommandName = "RowClick" Then
            rgAccrueFor.Rebind()
            rgAccrualTiers.Rebind()
        End If

        Dim cmdItem As GridCommandItem = DirectCast(rgLeaveAccrual.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgLeaveAccrual.AllowFilteringByColumn = True
            ClearPayLeaveFilterFunction(rgLeaveAccrual)
            rgLeaveAccrual.Rebind()
            TryCast(rgLeaveAccrual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgLeaveAccrual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgLeaveAccrual.AllowFilteringByColumn = False
            rgLeaveAccrual.Rebind()
            TryCast(rgLeaveAccrual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgLeaveAccrual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearPayLeaveFilterFunction(rgLeaveAccrual)
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkPrintOnCheckFlag As CheckBox = DirectCast(e.Item.FindControl("chkPrintOnCheckFlag"), CheckBox)
            Dim chkPrintBeforeAvailableFlag As CheckBox = DirectCast(e.Item.FindControl("chkPrintBeforeAvailableFlag"), CheckBox)

            edsLeaveAccrual.InsertParameters("PRINT_ON_CHECK_FLAG").DefaultValue = IIf(chkPrintOnCheckFlag.Checked, "Y", "N")
            edsLeaveAccrual.InsertParameters("PRINT_BEFORE_AVAILABLE_FLAG").DefaultValue = IIf(chkPrintBeforeAvailableFlag.Checked, "Y", "N")
            edsLeaveAccrual.InsertParameters("CLI_PAY_TIME_ID").DefaultValue = TryCast(e.Item.FindControl("rcbLeaveType"), RadComboBox).SelectedValue

            edsLeaveAccrual.UpdateParameters("PRINT_ON_CHECK_FLAG").DefaultValue = IIf(chkPrintOnCheckFlag.Checked, "Y", "N")
            edsLeaveAccrual.UpdateParameters("PRINT_BEFORE_AVAILABLE_FLAG").DefaultValue = IIf(chkPrintBeforeAvailableFlag.Checked, "Y", "N")
            edsLeaveAccrual.UpdateParameters("CLI_PAY_TIME_ID").DefaultValue = TryCast(e.Item.FindControl("rcbLeaveType"), RadComboBox).SelectedValue

        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfLeaveSaveChanges.Value = "yes"
        ElseIf e.CommandName = "Cancel" Then
            hfLeaveSaveChanges.Value = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                LeaveAccurKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLIENT_LEAVE_INFO_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            LeaveAccurKey = ""
        End If
        If e.CommandName = "InitInsert" Then
            ClearPayLeaveFilterFunction(rgLeaveAccrual)
            rgLeaveAccrual.AllowFilteringByColumn = False
            rgLeaveAccrual.Rebind()
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgLeaveAccrual.ClientSettings.Scrolling.FrozenColumnsCount = 2
            rgLeaveAccrual.ClientSettings.Scrolling.ScrollLeft = True
        End If

    End Sub

    Protected Sub rgLeaveAccrual_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgLeaveAccrual.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgLeaveAccrual.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgLeaveAccrual.EditIndexes.Count > 0 Or rgLeaveAccrual.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditLeaveAccrual").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteLeaveAccrual").Controls(0), ImageButton).Visible = False
                End If
            End If

            If Not e.Item.IsInEditMode Then
                TryCast(e.Item.FindControl("lblExcsCarryOverType"), Label).Text = GetExcess(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CARRYOVER_CLI_PAY_TIME_ID"))
                TryCast(e.Item.FindControl("lblClientLeaveType"), Label).Text = GetLeave(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_PAY_TIME_ID"))
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                rgLeaveAccrual.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Leave Accrual: " + DataBinder.Eval(e.Item.DataItem, "ACCRUAL_TYPE").ToString
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If
            If Not e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("DeleteLeaveAccrual").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Leave Type - {0}?');", TryCast(dataItem.FindControl("lblClientLeaveType"), Label).Text)
            End If
            If e.Item.OwnerTableView.IsItemInserted Then
                rgLeaveAccrual.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If


            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgLeaveAccrual.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("CLI_PAY_TIME_ID").FindControl("rcbLeaveType"), RadComboBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 313
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 314
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgLeaveAccrual.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 313
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 314
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem And Not e.Item.OwnerTableView.IsItemInserted Then
                If e.Item.IsInEditMode Then
                    Dim rcbLeaveType As RadComboBox = TryCast(e.Item.FindControl("rcbLeaveType"), RadComboBox)
                    Dim LeaveType As New RadComboBoxItem()
                    If DirectCast(e.Item.DataItem, PayLeaveWorkCompModel.CLIENT_LEAVE_INFO) IsNot Nothing Then
                        LeaveType.Value = DirectCast(e.Item.DataItem, PayLeaveWorkCompModel.CLIENT_LEAVE_INFO).CLI_PAY_TIME_ID
                        LeaveType.Text = GetLeave(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_PAY_TIME_ID"))
                        LeaveType.Selected = True
                        rcbLeaveType.Items.Add(LeaveType)
                    End If
                End If
            End If

        End If
    End Sub

    Public Function GetLeave(ByVal cli_pay_time_id As String) As String
        Dim l_Leave As String = String.Empty
        Dim L_query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

        Try
            L_query = String.Format(" SELECT " & _
                                                    "       leave_type " & _
                                                   " FROM " & _
                                                    "       client_leave_types_view " & _
                                                    " WHERE " & _
                                                           " cli_pay_time_id = {0} ", cli_pay_time_id)

            con.Open()
            cmd = New OracleCommand(L_query, con)
            l_Leave = cmd.ExecuteScalar.ToString

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return l_Leave
    End Function

    Public Function GetExcess(ByVal carryover_cli_pay_time_id As String) As String
        Dim l_Excess As String = String.Empty
        Dim L_query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

        Try
            con.Open()
            If carryover_cli_pay_time_id IsNot Nothing Then
                L_query = String.Format(" SELECT " & _
                                                        "       leave_type " & _
                                                         " FROM " & _
                                                        "       client_leave_types_view " & _
                                                        " WHERE " & _
                                                               " cli_pay_time_id = {0} ", carryover_cli_pay_time_id)

                cmd = New OracleCommand(L_query, con)
                l_Excess = cmd.ExecuteScalar.ToString

            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return l_Excess
    End Function

    Protected Sub rgLeaveAccrual_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgLeaveAccrual.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgLeaveAccrual_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgLeaveAccrual.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfLeaveSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub rgLeaveAccrual_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgLeaveAccrual.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfLeaveSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub rgLeaveAccrual_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgLeaveAccrual.PreRender
        If LeaveAccurKey = "" Then
            If rgLeaveAccrual.MasterTableView.Items.Count > 0 And rgLeaveAccrual.SelectedItems.Count = 0 And rgLeaveAccrual.EditIndexes.Count = 0 And Not rgLeaveAccrual.MasterTableView.IsItemInserted Then
                rgLeaveAccrual.SelectedIndexes.Add(0)
                rgLeaveAccrual.Items(0).Selected = True
                rgLeaveAccrual.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgLeaveAccrual.MasterTableView.FindItemByKeyValue("CLIENT_LEAVE_INFO_ID", Convert.ToInt32(LeaveAccurKey)) IsNot Nothing Then
                rgLeaveAccrual.MasterTableView.FindItemByKeyValue("CLIENT_LEAVE_INFO_ID", Convert.ToInt32(LeaveAccurKey)).Selected = True
            End If
        End If
        If rgLeaveAccrual.EditIndexes.Count = 1 Or rgLeaveAccrual.MasterTableView.IsItemInserted Then
            rgLeaveAccrual.ClientSettings.Selecting.AllowRowSelect = False
            rgLeaveAccrual.ClientSettings.EnablePostBackOnRowClick = False
        Else

            rgLeaveAccrual.ClientSettings.Selecting.AllowRowSelect = True
            rgLeaveAccrual.ClientSettings.EnablePostBackOnRowClick = True
        End If
        If rgLeaveAccrual.MasterTableView.Items.Count = 0 Or rgLeaveAccrual.MasterTableView.IsItemInserted Then
            rgAccrualTiers.Rebind()
            rgAccrueFor.Rebind()
        End If
        If rgLeaveAccrual.AllowFilteringByColumn Then
            TryCast(rgLeaveAccrual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgLeaveAccrual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgLeaveAccrual.AllowFilteringByColumn Then
            TryCast(rgLeaveAccrual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgLeaveAccrual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgLeaveAccrual.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgLeaveAccrual, "Leave Accrual")
        End If
    End Sub

    Protected Sub edsLeaveAccrualClasses_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsLeaveAccrualClasses.Inserted
        If e.Exception Is Nothing Then
            leaveKey = DirectCast(e.Entity, PayLeaveWorkCompModel.LEAVE_ACCRUAL_CLASSES).LEAVE_ACCR_CLS_ID
        End If
    End Sub

    Protected Sub edsLeaveAccrualClasses_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsLeaveAccrualClasses.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgLeave.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgLeave, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdLeave.Value = "", "0", hfPayInfoIdLeave.Value)
    End Sub

    Protected Sub edsLeaveAccrual_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsLeaveAccrual.Inserted
        If e.Exception Is Nothing Then
            LeaveAccurKey = DirectCast(e.Entity, PayLeaveWorkCompModel.CLIENT_LEAVE_INFO).CLIENT_LEAVE_INFO_ID
        End If
    End Sub

    Protected Sub edsLeaveAccrual_Selected(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsLeaveAccrual.Selected
        edsLeaveAccrual.Where = ""
    End Sub

    Protected Sub edsLeaveAccrual_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsLeaveAccrual.Selecting

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgLeaveAccrual.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgLeaveAccrual, e.DataSource.Where).ToUpper
            End If

        End If

        If hfPayInfoIdLeave.Value <> "" And rgLeave.SelectedValue IsNot Nothing Then
            e.DataSource.Where += String.Format("it.CLIENT_PAY_INFO_ID = {0} AND it.LEAVE_ACCR_CLS_ID = {1}", hfPayInfoIdLeave.Value, rgLeave.SelectedValue)
        Else
            e.DataSource.Where += String.Format("it.CLIENT_PAY_INFO_ID = {0} AND it.LEAVE_ACCR_CLS_ID = {1}", "0", "0")
        End If

    End Sub


    Protected Sub rgAccrueFor_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAccrueFor.ItemCommand
        Dim cmdItem As GridCommandItem = DirectCast(rgAccrueFor.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgAccrueFor.AllowFilteringByColumn = True
            ClearPayLeaveFilterFunction(rgAccrueFor)
            rgAccrueFor.Rebind()
            TryCast(rgAccrueFor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgAccrueFor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAccrueFor.AllowFilteringByColumn = False
            rgAccrueFor.Rebind()
            TryCast(rgAccrueFor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgAccrueFor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearPayLeaveFilterFunction(rgAccrueFor)
        End If


        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfLeaveSaveChanges.Value = "yes"
        ElseIf e.CommandName = "Cancel" Then
            hfLeaveSaveChanges.Value = ""
        End If
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                TimeCodeKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_LEAVE_PAY_TIME_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            TimeCodeKey = ""
        End If
        If e.CommandName = "InitInsert" Then
            ClearPayLeaveFilterFunction(rgAccrueFor)
            rgAccrueFor.AllowFilteringByColumn = False
            rgAccrueFor.Rebind()
        End If

    End Sub

    Protected Sub rgAccrueFor_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAccrueFor.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgAccrueFor.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgAccrueFor.EditIndexes.Count > 0 Or rgAccrueFor.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditTimeCodes").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteTimeCodes").Controls(0), ImageButton).Visible = False
                End If
            End If
            If Not e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                rgAccrueFor.MasterTableView.GetColumn("EditTimeCodes").Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim imgEdit As ImageButton = TryCast(dataItem("EditTimeCodes").Controls(0), ImageButton)
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                rgAccrueFor.MasterTableView.GetColumn("EditTimeCodes").Visible = True
            Else
                Dim imgEdit As ImageButton = TryCast(dataItem("EditTimeCodes").Controls(0), ImageButton)
                imgEdit.Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAccrueFor.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC").FindControl("rcbClientPayTimeDesc"), RadComboBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 302
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 303
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgAccrueFor_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAccrueFor.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAccrueFor_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAccrueFor.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfLeaveSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub rgAccrueFor_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAccrueFor.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfLeaveSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub edsClientPayTimeCode_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientPayTimeCode.Inserted
        If e.Exception Is Nothing Then
            TimeCodeKey = DirectCast(e.Entity, PayLeaveWorkCompModel.CLIENT_LEAVE_PAY_TIMES).CLI_LEAVE_PAY_TIME_ID
        End If
    End Sub

    Protected Sub edsClientPayTimeCode_Selected(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsClientPayTimeCode.Selected
        edsClientPayTimeCode.Where = ""
    End Sub

    Protected Sub edsClientPayTimeCode_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientPayTimeCode.Selecting

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgAccrueFor.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgAccrueFor, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += "it.CLIENT_LEAVE_INFO_ID=" & If(rgLeaveAccrual.SelectedValue Is Nothing, "0", rgLeaveAccrual.SelectedValue)
    End Sub

    Protected Sub edsAccrualTiers_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAccrualTiers.Inserted
        If e.Exception Is Nothing Then
            AccurTiersKey = DirectCast(e.Entity, PayLeaveWorkCompModel.LEAVE_ACCRUAL_TIERS).LEAVE_ACCR_TIER_ID
        End If
    End Sub

    Protected Sub edsAccrualTiers_Selected(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsAccrualTiers.Selected
        edsAccrualTiers.Where = ""
    End Sub

    Protected Sub edsAccrualTiers_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAccrualTiers.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.CLIENT_LEAVE_INFO_ID=" & If(rgLeaveAccrual.SelectedValue Is Nothing, "0", rgLeaveAccrual.SelectedValue)
    End Sub


    Protected Sub rgAccrueFor_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAccrueFor.PreRender
        If TimeCodeKey = "" Then
            If rgAccrueFor.MasterTableView.Items.Count <> 0 And rgAccrueFor.SelectedItems.Count = 0 And rgAccrueFor.EditIndexes.Count = 0 And Not rgAccrueFor.MasterTableView.IsItemInserted Then
                rgAccrueFor.SelectedIndexes.Add(0)
                rgAccrueFor.Items(0).Selected = True
            End If
        Else
            If rgAccrueFor.MasterTableView.FindItemByKeyValue("CLI_LEAVE_PAY_TIME_ID", Convert.ToInt32(TimeCodeKey)) IsNot Nothing Then
                rgAccrueFor.MasterTableView.FindItemByKeyValue("CLI_LEAVE_PAY_TIME_ID", Convert.ToInt32(TimeCodeKey)).Selected = True
            End If
        End If


        If rgAccrueFor.AllowFilteringByColumn Then
            TryCast(rgAccrueFor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAccrueFor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAccrueFor.AllowFilteringByColumn Then
            TryCast(rgAccrueFor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAccrueFor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAccrueFor.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgAccrueFor, "Accrue For")
        End If

        If rgAccrueFor.MasterTableView.IsItemInserted Or rgAccrueFor.EditIndexes.Count = 1 Then
            rgAccrueFor.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAccrueFor.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgAccrualTiers_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAccrualTiers.ItemCommand
        Dim cmdItem As GridCommandItem = DirectCast(rgAccrueFor.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgAccrualTiers.AllowFilteringByColumn = True
            ClearPayLeaveFilterFunction(rgAccrualTiers)
            rgAccrualTiers.Rebind()
            TryCast(rgAccrualTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgAccrualTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAccrualTiers.AllowFilteringByColumn = False
            rgAccrualTiers.Rebind()
            TryCast(rgAccrualTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgAccrualTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearPayLeaveFilterFunction(rgAccrualTiers)
        End If
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfLeaveSaveChanges.Value = "yes"
        ElseIf e.CommandName = "Cancel" Then
            hfLeaveSaveChanges.Value = ""
        End If
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                AccurTiersKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("LEAVE_ACCR_TIER_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            AccurTiersKey = ""
        End If

        If e.CommandName = "InitInsert" Then
            ClearPayLeaveFilterFunction(rgAccrualTiers)
            rgAccrualTiers.AllowFilteringByColumn = False
            rgAccrualTiers.Rebind()
        End If
    End Sub

    Protected Sub rgAccrualTiers_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAccrualTiers.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgAccrualTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgAccrualTiers.EditIndexes.Count > 0 Or rgAccrualTiers.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditAccrualTiers").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteAccrualTiers").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Accrual Tier: " + DataBinder.Eval(e.Item.DataItem, "ACCRUAL_FACTOR_PER_HOUR").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                lnkClearFilter.Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAccrualTiers.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("ACCRUAL_FACTOR_PER_HOUR").FindControl("rtbAccrualFactorPerHour"), RadNumericTextBox).Focus()
                TryCast(edititem.FindControl("rtbPayPeriodLimits"), RadNumericTextBox).Text = 0
                TryCast(edititem.FindControl("rtbYTDLimit"), RadNumericTextBox).Text = 0
                TryCast(edititem.FindControl("rtbMaxBalanceLimit"), RadNumericTextBox).Text = 99999
                TryCast(edititem.FindControl("rtbCarryoverLimit"), RadNumericTextBox).Text = 0
                TryCast(edititem.FindControl("rtbExcessCarryover"), RadNumericTextBox).Text = 0
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 408
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 409
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAccrualTiers.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 408
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 409
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgAccrualTiers_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAccrualTiers.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAccrualTiers_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAccrualTiers.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfLeaveSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub rgAccrualTiers_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAccrualTiers.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfLeaveSaveChanges.Value = ""
        End If
    End Sub



    Protected Sub rgAccrualTiers_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAccrualTiers.PreRender
        If AccurTiersKey = "" Then
            If rgAccrualTiers.MasterTableView.Items.Count <> 0 And rgAccrualTiers.SelectedItems.Count = 0 And rgAccrualTiers.EditIndexes.Count = 0 And Not rgAccrualTiers.MasterTableView.IsItemInserted Then
                rgAccrualTiers.SelectedIndexes.Add(0)
                rgAccrualTiers.Items(0).Selected = True
            End If
        Else
            If rgAccrualTiers.MasterTableView.FindItemByKeyValue("LEAVE_ACCR_TIER_ID", Convert.ToInt32(AccurTiersKey)) IsNot Nothing Then
                rgAccrualTiers.MasterTableView.FindItemByKeyValue("LEAVE_ACCR_TIER_ID", Convert.ToInt32(AccurTiersKey)).Selected = True
            End If
        End If
        If rgAccrualTiers.AllowFilteringByColumn Then
            TryCast(rgAccrualTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAccrualTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAccrualTiers.AllowFilteringByColumn Then
            TryCast(rgAccrualTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAccrualTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAccrualTiers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgAccrualTiers, "Accrual Tiers")
        End If

        If rgAccrualTiers.MasterTableView.IsItemInserted Or rgAccrualTiers.EditIndexes.Count = 1 Then
            rgAccrualTiers.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAccrualTiers.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub


    Protected Sub edsLeaveAccrualClasses_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsLeaveAccrualClasses.Updated
        If e.Exception Is Nothing Then
            leaveKey = DirectCast(e.Entity, PayLeaveWorkCompModel.LEAVE_ACCRUAL_CLASSES).LEAVE_ACCR_CLS_ID
        End If
    End Sub

    Protected Sub edsLeaveAccrual_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsLeaveAccrual.Updated
        If e.Exception Is Nothing Then
            LeaveAccurKey = DirectCast(e.Entity, PayLeaveWorkCompModel.CLIENT_LEAVE_INFO).CLIENT_LEAVE_INFO_ID
        End If
    End Sub


    Protected Sub edsClientPayTimeCode_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientPayTimeCode.Updated
        If e.Exception Is Nothing Then
            TimeCodeKey = DirectCast(e.Entity, PayLeaveWorkCompModel.CLIENT_LEAVE_PAY_TIMES).CLI_LEAVE_PAY_TIME_ID
        End If
    End Sub

    Protected Sub edsAccrualTiers_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAccrualTiers.Updated
        If e.Exception Is Nothing Then
            AccurTiersKey = DirectCast(e.Entity, PayLeaveWorkCompModel.LEAVE_ACCRUAL_TIERS).LEAVE_ACCR_TIER_ID
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgLeave.MasterTableView.GetColumn("LEAVE_ACCR_CODE").CurrentFilterValue = "" Then
            rgLeave.MasterTableView.GetColumn("LEAVE_ACCR_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgLeave.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgLeave.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgLeave.MasterTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue = "" Then
            rgLeave.MasterTableView.GetColumn("ACTIVE_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgLeaveAccrual.MasterTableView.GetColumn("CLI_PAY_TIME_ID").CurrentFilterValue = "" Then
            rgLeaveAccrual.MasterTableView.GetColumn("CLI_PAY_TIME_ID").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgLeaveAccrual.MasterTableView.GetColumn("ACCRUAL_TYPE").CurrentFilterValue = "" Then
            rgLeaveAccrual.MasterTableView.GetColumn("ACCRUAL_TYPE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgLeaveAccrual.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgLeaveAccrual.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgLeaveAccrual.MasterTableView.GetColumn("YTD_TYPE").CurrentFilterValue = "" Then
            rgLeaveAccrual.MasterTableView.GetColumn("YTD_TYPE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgLeaveAccrual.MasterTableView.GetColumn("ACCRUAL_WAITING_PERIOD_DAYS").CurrentFilterValue = "" Then
            rgLeaveAccrual.MasterTableView.GetColumn("ACCRUAL_WAITING_PERIOD_DAYS").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgLeaveAccrual.MasterTableView.GetColumn("WAITING_DAYS_TO_AVAIL").CurrentFilterValue = "" Then
            rgLeaveAccrual.MasterTableView.GetColumn("WAITING_DAYS_TO_AVAIL").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgLeaveAccrual.MasterTableView.GetColumn("ACCRUE_ON_THIS_MONTH").CurrentFilterValue = "" Then
            rgLeaveAccrual.MasterTableView.GetColumn("ACCRUE_ON_THIS_MONTH").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgLeaveAccrual.MasterTableView.GetColumn("ACCRUE_ON_THIS_DAY").CurrentFilterValue = "" Then
            rgLeaveAccrual.MasterTableView.GetColumn("ACCRUE_ON_THIS_DAY").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgLeaveAccrual.MasterTableView.GetColumn("CARRYOVER_YTD_TYPE").CurrentFilterValue = "" Then
            rgLeaveAccrual.MasterTableView.GetColumn("CARRYOVER_YTD_TYPE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgLeaveAccrual.MasterTableView.GetColumn("CARRYOVER_CLI_PAY_TIME_ID").CurrentFilterValue = "" Then
            rgLeaveAccrual.MasterTableView.GetColumn("CARRYOVER_CLI_PAY_TIME_ID").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgLeaveAccrual.MasterTableView.GetColumn("PRINT_ON_CHECK_FLAG").CurrentFilterValue = "" Then
            rgLeaveAccrual.MasterTableView.GetColumn("PRINT_ON_CHECK_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgLeaveAccrual.MasterTableView.GetColumn("PRINT_BEFORE_AVAILABLE_FLAG").CurrentFilterValue = "" Then
            rgLeaveAccrual.MasterTableView.GetColumn("PRINT_BEFORE_AVAILABLE_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If


        If rgAccrueFor.MasterTableView.GetColumn("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC").CurrentFilterValue = "" Then
            rgAccrueFor.MasterTableView.GetColumn("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If


        If rgAccrualTiers.MasterTableView.GetColumn("ACCRUAL_FACTOR_PER_HOUR").CurrentFilterValue = "" Then
            rgAccrualTiers.MasterTableView.GetColumn("ACCRUAL_FACTOR_PER_HOUR").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAccrualTiers.MasterTableView.GetColumn("TIER_TO_MONTHS").CurrentFilterValue = "" Then
            rgAccrualTiers.MasterTableView.GetColumn("TIER_TO_MONTHS").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAccrualTiers.MasterTableView.GetColumn("PAY_PERIOD_LIMIT").CurrentFilterValue = "" Then
            rgAccrualTiers.MasterTableView.GetColumn("PAY_PERIOD_LIMIT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAccrualTiers.MasterTableView.GetColumn("YTD_LIMIT").CurrentFilterValue = "" Then
            rgAccrualTiers.MasterTableView.GetColumn("YTD_LIMIT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAccrualTiers.MasterTableView.GetColumn("MAX_BALANCE_LIMIT").CurrentFilterValue = "" Then
            rgAccrualTiers.MasterTableView.GetColumn("MAX_BALANCE_LIMIT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAccrualTiers.MasterTableView.GetColumn("CARRYOVER_LIMIT").CurrentFilterValue = "" Then
            rgAccrualTiers.MasterTableView.GetColumn("CARRYOVER_LIMIT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAccrualTiers.MasterTableView.GetColumn("EXCESS_CARRYOVER_LIMIT").CurrentFilterValue = "" Then
            rgAccrualTiers.MasterTableView.GetColumn("EXCESS_CARRYOVER_LIMIT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If



    End Sub

End Class
