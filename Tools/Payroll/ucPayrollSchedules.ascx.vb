''================================================================================================================================
''================================================================================================================================
' This user control is being called from the following pages:
'' Page Name                           Menu Name                           Created By
'' ------------------           --------------------------------     ------------------------------------------
'' PayrollClientInfo.aspx              Payroll                              Saranya
''================================================================================================================================
''Following code should be added in calling programs :
''
'' Pass CLIENT_PAY_INFO_ID while calling the usercontrol as a hiddenfield(hfPayInfoIdWorkComp)
'' TryCast(ucPayrollSchedules.FindControl("hfPayInfoIdPayroll"), HiddenField).Value = hfPayrollid.Value
''
''================================================================================================================================
''
''Modification History:
''
''
'' Who              When           What
''--------        ---------        -------
''  Uma            31-Jul-15       Alignment Changes,Changes made in grid created
''  Uma            07-Oct-15       Made Changes for loading usercontrol Ondemand
''  Uma            02-Nov-15       Made changes for filtering 
''  Uma            19-Nov-15       changed view only from itemdatabound to preRender, Hide filter on inserting
''  Ramsekar.K     01-Mar-16       Cycle Dropdown alignment fixed, Number column right alignment fixed, remove rowselect code from
''                                 rgSchedule_itemCommand and Added that code in rgSchedule_prerender, system check date column center alignment.
'' Yogesh R       11-May-16        Added the If Condition while assigning the CurrentFilter function in Page_PreRender event.
'' Saranya. A     16-Sep-16        To fix FrozenColumns issue  
'' 
'' Karthik        04-Nov-16        Fixed grid height issue.
'' Divya V           01-Apr-2020   Cloud Migration - Changed Varchar as char with size 2000
'' Priyadharshini P  15-Jan-2021   Changed char size as 500 for Cloud Migration
''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient



Partial Class Tools_ucPayrollSchedules
    Inherits System.Web.UI.UserControl
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim PRkey, PSkey As String


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsPayrollCycle.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLegalGLModel")
        edsClientPayrollCycle.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLegalGLModel")
        edsSchedules.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLegalGLModel")
        hfCycle.Value = ""
        hfSaveSchChanges.Value = ""

    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim InitInsertButton As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        InitInsertButton.Text = heading
        InitInsertButton.OnClientClick = "return false"
        InitInsertButton.Style.Add("Cursor", "default")
        rbGenerateSchdule.Enabled = False
        rgPayroll.MasterTableView.Columns.FindByUniqueName("PayrollEdit").Visible = False
        rgPayroll.MasterTableView.Columns.FindByUniqueName("PayrollDelete").Visible = False

        rgSchedule.MasterTableView.Columns.FindByUniqueName("EditSchedule").Visible = False
        rgSchedule.MasterTableView.Columns.FindByUniqueName("DeleteSchedule").Visible = False
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgPayroll.MasterTableView.GetColumn("PAYROLL_CYCLES.PRC_CODE").CurrentFilterValue = "" Then
            rgPayroll.MasterTableView.GetColumn("PAYROLL_CYCLES.PRC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPayroll.MasterTableView.GetColumn("PAYROLL_NAME").CurrentFilterValue = "" Then
            rgPayroll.MasterTableView.GetColumn("PAYROLL_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPayroll.MasterTableView.GetColumn("DAYS_TO_PROCESS").CurrentFilterValue = "" Then
            rgPayroll.MasterTableView.GetColumn("DAYS_TO_PROCESS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPayroll.MasterTableView.GetColumn("FIRST_CHECK_DATE").CurrentFilterValue = "" Then
            rgPayroll.MasterTableView.GetColumn("FIRST_CHECK_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPayroll.MasterTableView.GetColumn("FIRST_CHECK_DOM").CurrentFilterValue = "" Then
            rgPayroll.MasterTableView.GetColumn("FIRST_CHECK_DOM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPayroll.MasterTableView.GetColumn("SECOND_CHECK_DOM").CurrentFilterValue = "" Then
            rgPayroll.MasterTableView.GetColumn("SECOND_CHECK_DOM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPayroll.MasterTableView.GetColumn("DAYS_TO_DEBIT").CurrentFilterValue = "" Then
            rgPayroll.MasterTableView.GetColumn("DAYS_TO_DEBIT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPayroll.MasterTableView.GetColumn("FIRST_CHECK_PERIOD_START_DATE").CurrentFilterValue = "" Then
            rgPayroll.MasterTableView.GetColumn("FIRST_CHECK_PERIOD_START_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPayroll.MasterTableView.GetColumn("FIRST_CHECK_PERIOD_END_DATE").CurrentFilterValue = "" Then
            rgPayroll.MasterTableView.GetColumn("FIRST_CHECK_PERIOD_END_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPayroll.MasterTableView.GetColumn("PERIOD_START_MTD").CurrentFilterValue = "" Then
            rgPayroll.MasterTableView.GetColumn("PERIOD_START_MTD").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPayroll.MasterTableView.GetColumn("PERIOD_START_YTD").CurrentFilterValue = "" Then
            rgPayroll.MasterTableView.GetColumn("PERIOD_START_YTD").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPayroll.MasterTableView.GetColumn("PAY_PERIODS_PER_YEAR").CurrentFilterValue = "" Then
            rgPayroll.MasterTableView.GetColumn("PAY_PERIODS_PER_YEAR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgSchedule.MasterTableView.GetColumn("PAYROLL_STATUS").CurrentFilterValue = "" Then
            rgSchedule.MasterTableView.GetColumn("PAYROLL_STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSchedule.MasterTableView.GetColumn("PAYROLL_DATE").CurrentFilterValue = "" Then
            rgSchedule.MasterTableView.GetColumn("PAYROLL_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgSchedule.MasterTableView.GetColumn("PAYROLL_CHECK_DATE").CurrentFilterValue = "" Then
            rgSchedule.MasterTableView.GetColumn("PAYROLL_CHECK_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgSchedule.MasterTableView.GetColumn("CLIENT_DEBIT_DATE").CurrentFilterValue = "" Then
            rgSchedule.MasterTableView.GetColumn("CLIENT_DEBIT_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgSchedule.MasterTableView.GetColumn("PAY_PERIOD_START_DATE").CurrentFilterValue = "" Then
            rgSchedule.MasterTableView.GetColumn("PAY_PERIOD_START_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgSchedule.MasterTableView.GetColumn("PAY_PERIOD_END_DATE").CurrentFilterValue = "" Then
            rgSchedule.MasterTableView.GetColumn("PAY_PERIOD_END_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgSchedule.MasterTableView.GetColumn("PAY_PERIOD_NUMBER").CurrentFilterValue = "" Then
            rgSchedule.MasterTableView.GetColumn("PAY_PERIOD_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgSchedule.MasterTableView.GetColumn("PAY_PERIOD_NUMBER_MTD").CurrentFilterValue = "" Then
            rgSchedule.MasterTableView.GetColumn("PAY_PERIOD_NUMBER_MTD").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgSchedule.MasterTableView.GetColumn("SYSTEM_CHECK_DATE").CurrentFilterValue = "" Then
            rgSchedule.MasterTableView.GetColumn("SYSTEM_CHECK_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

    End Sub

    Protected Sub ClearFilterFunction(ByVal filtergrid As RadGrid)
        For Each PayrollCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf PayrollCol Is GridTemplateColumn Then
                Dim PayrollClmn As GridTemplateColumn = TryCast(PayrollCol, GridTemplateColumn)
                PayrollClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPayroll_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPayroll.PreRender
        If rgPayroll.AllowFilteringByColumn Then
            TryCast(rgPayroll.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPayroll.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPayroll.AllowFilteringByColumn Then
            TryCast(rgPayroll.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPayroll.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPayroll.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If PRkey = "" Then
            If rgPayroll.MasterTableView.Items.Count <> 0 And rgPayroll.SelectedItems.Count = 0 And Not rgPayroll.MasterTableView.IsItemInserted And rgPayroll.EditIndexes.Count = 0 Then
                rgPayroll.SelectedIndexes.Add(0)
                rgPayroll.Items(0).Selected = True
                rgPayroll.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgPayroll.MasterTableView.FindItemByKeyValue("CLIENT_PRC_ID", Convert.ToInt32(PRkey)) IsNot Nothing Then
                rgPayroll.MasterTableView.FindItemByKeyValue("CLIENT_PRC_ID", Convert.ToInt32(PRkey)).Selected = True
                rgPayroll.MasterTableView.FindItemByKeyValue("CLIENT_PRC_ID", Convert.ToInt32(PRkey)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgPayroll.MasterTableView.IsItemInserted Or rgPayroll.MasterTableView.Items.Count = 0 Then
            rgSchedule.Rebind()
        End If

        If rgPayroll.EditIndexes.Count = 1 Or rgPayroll.MasterTableView.IsItemInserted Then
            rgPayroll.ClientSettings.Selecting.AllowRowSelect = False
            rgPayroll.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgPayroll.ClientSettings.Selecting.AllowRowSelect = True
            rgPayroll.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgPayroll, "Payroll")
        End If

    End Sub

    Protected Sub rgPayroll_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPayroll.ItemCommand
        If e.CommandName = "RowClick" Then
            PSkey = ""
            rgSchedule.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgPayroll.AllowFilteringByColumn = False
            ClearFilterFunction(rgPayroll)
            rgPayroll.MasterTableView.ClearSelectedItems()
            rgSchedule.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveSchChanges.Value = "yes"
            hfCycle.Value = "Cycle"
        ElseIf e.CommandName = "Cancel" Then
            hfSaveSchChanges.Value = ""
            hfCycle.Value = ""
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgPayroll.ClientSettings.Scrolling.FrozenColumnsCount = 3
            rgPayroll.ClientSettings.Scrolling.ScrollLeft = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                PRkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLIENT_PRC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PRkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgPayroll.AllowFilteringByColumn = True
            ClearFilterFunction(rgPayroll)
            rgPayroll.Rebind()
            TryCast(rgPayroll.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPayroll.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPayroll.AllowFilteringByColumn = False
            rgPayroll.Rebind()
            TryCast(rgPayroll.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPayroll.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterFunction(rgPayroll)
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkActive As CheckBox = DirectCast(e.Item.FindControl("chkActive"), CheckBox)
            edsClientPayrollCycle.InsertParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActive.Checked, "Y", "N")

            edsClientPayrollCycle.UpdateParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActive.Checked, "Y", "N")
        End If

    End Sub

    Protected Sub rgPayroll_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPayroll.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPayroll.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgPayroll.EditIndexes.Count > 0 Or rgPayroll.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("PayrollEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("PayrollDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                rgPayroll.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Payroll: " + DataBinder.Eval(e.Item.DataItem, "PAYROLL_CYCLES.PRC_CODE").ToString
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton)
                lnkShowFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                rgPayroll.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPayroll.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("PAYROLL_CYCLES.PRC_CODE").FindControl("rcbProcessCycle"), RadComboBox).Focus()
                TryCast(edititem("DAYS_TO_PROCESS").FindControl("rntbDayToProcss"), RadNumericTextBox).Text = 2
                TryCast(edititem("DAYS_TO_DEBIT").FindControl("rntbDaysToDebit"), RadNumericTextBox).Text = 1
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 17
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 18
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPayroll.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 17
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 18
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgPayroll_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPayroll.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPayroll_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPayroll.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfSaveSchChanges.Value = ""
            hfCycle.Value = ""
        End If
    End Sub

    Protected Sub rgPayroll_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPayroll.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfSaveSchChanges.Value = ""
            hfCycle.Value = ""
        End If
    End Sub

    Public Sub pop_payroll_schedule(ByVal p_client_prc_id As Int32, ByVal p_first_check_period_start_date As Date, ByVal p_first_check_period_end_date As Date, ByVal p_first_check_date As Date, ByVal p_period_start_MTD As Int32, ByVal p_period_start_YTD As Int32)
        Dim ErrMsg As OracleParameter
        Try
            Dim sQuery As String = " DECLARE " & _
                                              " l_count NUMBER ; " & _
                                        " BEGIN " & _
                                             " /*  See if there are any records in the schedule;  */ " & _
                                              " SELECT COUNT(*) INTO l_count FROM payroll_schedules " & _
                                               " WHERE client_prc_id = :P_CLIENT_PRC_ID ; " & _
                                                  " IF l_count > 0 THEN " & _
                                                      "  :P_MESSAGE := 'Schedules already exist' ;  " & _
                                                      " RETURN ; " & _
                                                  " ELSE " & _
                                                      " pay_sch_pkg.pop_payroll_schedule( " & _
                                                          " P_CLIENT_PRC_ID => :P_CLIENT_PRC_ID " & _
                                                          " ,P_INITIAL_OR_RENEWAL   =>  'INITIAL' " & _
                                                          " ,P_PERIOD_START_DATE    =>  :P_FIRST_CHECK_START_DATE " & _
                                                          " ,P_PERIOD_END_DATE      =>  :P_FIRST_CHECK_END_DATE " & _
                                                          " ,P_SYSTEM_CHECK_DATE    =>  :P_FIRST_CHECK_DATE " & _
                                                          " ,P_MTD_NUMBER           =>  :P_PERIOD_START_MTD " & _
                                                          " ,P_YTD_NUMBER           =>  :P_PERIOD_START_YTD " & _
                                                      " ); " & _
                                                    " COMMIT ; " & _
                                                    "  :P_MESSAGE :=  'SUCCESS' ;  " & _
                                                    " END IF ; " & _
                                                " EXCEPTION " & _
                                                    " WHEN OTHERS THEN " & _
                                                        " :P_MESSAGE := SQLERRM; " & _
                                                        " ROLLBACK ; " & _
                                            " END; "
            con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CLIENT_PRC_ID", OracleType.Number, 10).Value = p_client_prc_id
            cmd.Parameters.Add("P_FIRST_CHECK_START_DATE", OracleType.DateTime).Value = p_first_check_period_start_date
            cmd.Parameters.Add("P_FIRST_CHECK_END_DATE", OracleType.DateTime).Value = p_first_check_period_end_date
            cmd.Parameters.Add("P_FIRST_CHECK_DATE", OracleType.DateTime).Value = p_first_check_date
            cmd.Parameters.Add("P_PERIOD_START_MTD", OracleType.Number, 1).Value = p_period_start_MTD
            cmd.Parameters.Add("P_PERIOD_START_YTD", OracleType.Number, 2).Value = p_period_start_YTD
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                rgSchedule.Rebind()
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rbGenerateSchdule_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGenerateSchdule.Click
        Dim client_prc_id As Integer = rgPayroll.MasterTableView.GetSelectedItems(0).GetDataKeyValue("CLIENT_PRC_ID")
        Dim first_check_period_start_date As Date = rgPayroll.MasterTableView.GetSelectedItems(0).GetDataKeyValue("FIRST_CHECK_PERIOD_START_DATE")
        Dim first_check_period_end_date As Date = rgPayroll.MasterTableView.GetSelectedItems(0).GetDataKeyValue("FIRST_CHECK_PERIOD_END_DATE")
        Dim first_check_date As Date = rgPayroll.MasterTableView.GetSelectedItems(0).GetDataKeyValue("FIRST_CHECK_DATE")
        Dim period_start_MTD As Integer = rgPayroll.MasterTableView.GetSelectedItems(0).GetDataKeyValue("PERIOD_START_MTD")
        Dim period_start_YTD As Integer = rgPayroll.MasterTableView.GetSelectedItems(0).GetDataKeyValue("PERIOD_START_YTD")
        pop_payroll_schedule(client_prc_id, Convert.ToDateTime(first_check_period_start_date), Convert.ToDateTime(first_check_period_end_date), Convert.ToDateTime(first_check_date), period_start_MTD, period_start_YTD)
    End Sub

    Protected Sub rgSchedule_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSchedule.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PSkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PAYROLL_SCH_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PSkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgSchedule.AllowFilteringByColumn = True
            ClearFilterFunction(rgSchedule)
            rgSchedule.Rebind()
            TryCast(rgSchedule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSchedule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSchedule.AllowFilteringByColumn = False
            rgSchedule.Rebind()
            TryCast(rgSchedule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSchedule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterFunction(rgSchedule)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveSchChanges.Value = "yes"
        ElseIf e.CommandName = "Cancel" Then
            hfSaveSchChanges.Value = ""
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgSchedule.ClientSettings.Scrolling.FrozenColumnsCount = 3
        End If

        If e.CommandName = "InitInsert" Then
            rgSchedule.AllowFilteringByColumn = False
            ClearFilterFunction(rgSchedule)
            rgSchedule.MasterTableView.ClearSelectedItems()
        End If

    End Sub

    Protected Sub rgSchedule_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSchedule.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgSchedule.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgSchedule.EditIndexes.Count > 0 Or rgSchedule.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditSchedule").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteSchedule").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                rgSchedule.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Schedule: " + DataBinder.Eval(e.Item.DataItem, "PAYROLL_STATUS").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                Dim lnkShowFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton)
                lnkShowFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                rgSchedule.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSchedule.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("PAYROLL_DATE").FindControl("rdpPayDate"), RadDatePicker).Focus()
                TryCast(e.Item.FindControl("rtbPayrollStatus"), RadTextBox).Text = "OPEN"
                TryCast(e.Item.FindControl("rntbperiodMtd"), RadNumericTextBox).Text = 0
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 9
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 10
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSchedule.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 9
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 10
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgSchedule_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSchedule.PreRender
        If PSkey = "" Then
            If rgSchedule.Items.Count > 0 And rgSchedule.EditIndexes.Count = 0 And Not rgSchedule.MasterTableView.IsItemInserted And rgSchedule.SelectedIndexes.Count = 0 Then
                rgSchedule.Items(0).Selected = True
                rgSchedule.SelectedIndexes.Add(0)
            End If
        Else
            If rgSchedule.MasterTableView.FindItemByKeyValue("PAYROLL_SCH_ID", Convert.ToInt32(PSkey)) IsNot Nothing Then
                rgSchedule.MasterTableView.FindItemByKeyValue("PAYROLL_SCH_ID", Convert.ToInt32(PSkey)).Selected = True
            End If
        End If

        If rgSchedule.MasterTableView.IsItemInserted Or rgSchedule.EditIndexes.Count = 1 Then
            rgSchedule.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgSchedule.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgSchedule.AllowFilteringByColumn Then
            TryCast(rgSchedule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSchedule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSchedule.AllowFilteringByColumn Then
            TryCast(rgSchedule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSchedule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSchedule.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgSchedule, "Schedule")
        End If
    End Sub

    Protected Sub rgSchedule_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSchedule.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSchedule_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSchedule.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfSaveSchChanges.Value = ""
        End If
    End Sub

    Protected Sub rgSchedule_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSchedule.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfSaveSchChanges.Value = ""
        End If
    End Sub

    Protected Sub edsClientPayrollCycle_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientPayrollCycle.Inserted
        If e.Exception Is Nothing Then
            PRkey = DirectCast(e.Entity, PayLegalGLModel.CLIENT_PAYROLL_CYCLES).CLIENT_PRC_ID
        End If
    End Sub

    Protected Sub edsClientPayrollCycle_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientPayrollCycle.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdPayroll.Value = "", "0", hfPayInfoIdPayroll.Value)
        If rgPayroll.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPayroll, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsSchedules_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSchedules.Inserted
        If e.Exception Is Nothing Then
            PSkey = DirectCast(e.Entity, PayLegalGLModel.PAYROLL_SCHEDULES).PAYROLL_SCH_ID
        End If
    End Sub

    Protected Sub edsSchedules_Selected(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsSchedules.Selected
        edsSchedules.Where = ""
    End Sub

    Protected Sub edsSchedules_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSchedules.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += String.Format("it.CLIENT_PRC_ID = {0}", If(rgPayroll.SelectedValue Is Nothing, "0", rgPayroll.SelectedValue))
        If rgSchedule.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgSchedule, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsClientPayrollCycle_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientPayrollCycle.Updated
        If e.Exception Is Nothing Then
            PRkey = DirectCast(e.Entity, PayLegalGLModel.CLIENT_PAYROLL_CYCLES).CLIENT_PRC_ID
        End If
    End Sub

    Protected Sub edsSchedules_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSchedules.Updated
        If e.Exception Is Nothing Then
            PSkey = DirectCast(e.Entity, PayLegalGLModel.PAYROLL_SCHEDULES).PAYROLL_SCH_ID
        End If
    End Sub
End Class
