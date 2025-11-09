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
'' TryCast(ucPayrollHours.FindControl("hfPayInfoIdHours"), HiddenField).Value = hfPayrollid.Value
''
''================================================================================================================================
''
''Modification History:
''
''
'' Who              When           What
''--------        ---------        -------
''
''Saranya.K       06-Mar-15       Intial
''Palani          05-Oct-15       Added new model PayHoursEarningModel and removed PayrollMOdel for performance issue.
''Uma             07-Oct-15       Made Changes for loading usercontrol Ondemand
''Saranya.R       02-Nov-15       Made changes for multiple filter conditions
''Siddharth       12-Nov-15       In rgTimecode Insert, update, delete fixed.  
''                                In RadGrid while filtering trying to add a new record cleared the filter expresssions-->Implemented
''Saranya         08-Mar-16       Revisit with new documentation
'' Yogesh R       10-May-16        Added the If Condition while assigning the CurrentFilter function in Page_PreRender event.
''Saranya         29-Aug-16       To fix GL ComboBox Selected Index Change problem
'' Ramsekar.K     15-Sep-16       Remove Style - background-color.
'' Saranya. A     23-Sep-16       To fix FrozenColumns issue  
'' Nandhinidevi   07-Dec-16       Fixed issue with grid height.
''Thamarai Selvi  19-Jun-19       Added Worked Hours Flag Column
'' 
'' Kavitha N      25-Jul-19       Changed rate_seq to consider from 0 (for including default in rate combobox) in sdsPayTimeCode 
''                                and changed Additional Amount as Additional Amount / Default Rate.
'' Deepika G      14-Apr-2020     Added new column wage type for COVID19. 
''
'' Nivetha P      07-Oct-2020     Added a new column ALLOW_ONLINE_REQ_FLAG for leave request.

''================================================================================================================================
Imports Telerik.Web.UI

Partial Class Tools_Payroll_ucPayrollHours
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim l_Rates As String
    Dim l_Codes As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsClientPayTimeCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayHoursEarningModel")
        edsClientRateSchedules.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayHoursEarningModel")
        edsClientShiftCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayHoursEarningModel")
        edsClientShiftTimeRates.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayHoursEarningModel")
        edsHoursPayrollGL.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayHoursEarningModel")
        edsPayTimeCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayHoursEarningModel")
        sdsTimeCodes.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPayTimeCode.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPayrollTimeCodes.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsClientShiftCodes.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        hfSaveChanges.Value = ""
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgTimeCodes.MasterTableView.GetColumn("PAY_TIME_CODES.PAY_TIME_CODE").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("PAY_TIME_CODES.PAY_TIME_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodes.MasterTableView.GetColumn("CLIENT_PAY_TIME_DESC").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("CLIENT_PAY_TIME_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodes.MasterTableView.GetColumn("TIME_CLOCK_PAY_TIME_CODE").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("TIME_CLOCK_PAY_TIME_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodes.MasterTableView.GetColumn("ADDITIONAL_AMOUNT").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("ADDITIONAL_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgTimeCodes.MasterTableView.GetColumn("CLIENT_RATE_FACTOR").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("CLIENT_RATE_FACTOR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgTimeCodes.MasterTableView.GetColumn("WC_REDUCTION_FACTOR").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("WC_REDUCTION_FACTOR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgTimeCodes.MasterTableView.GetColumn("CLIENT_RATE_SCHEDULES.DESCRIPTION").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("CLIENT_RATE_SCHEDULES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodes.MasterTableView.GetColumn("W2_TARGET_BOX").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("W2_TARGET_BOX").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodes.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.GL_NUMBER").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.GL_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodes.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.GL_TYPE").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.GL_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodes.MasterTableView.GetColumn("ACCRUE_FLAG").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("ACCRUE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodes.MasterTableView.GetColumn("TAXABLE_FLAG").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("TAXABLE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodes.MasterTableView.GetColumn("DEFAULT_SALARY_FLAG").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("DEFAULT_SALARY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodes.MasterTableView.GetColumn("INCLUDE_IN_AVG_HOURS_REPORT").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("INCLUDE_IN_AVG_HOURS_REPORT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodes.MasterTableView.GetColumn("WORKED_HOURS_FLAG").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("WORKED_HOURS_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodes.MasterTableView.GetColumn("PAY_TIME_CODES.DESCRIPTION").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("PAY_TIME_CODES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodes.MasterTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("ACTIVE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodes.MasterTableView.GetColumn("ALLOW_ONLINE_REQ_FLAG").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("ALLOW_ONLINE_REQ_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodes.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.DESCRIPTION").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodes.MasterTableView.GetColumn("PAY_TIME_CODES.WAGE_TYPE").CurrentFilterValue = "" Then
            rgTimeCodes.MasterTableView.GetColumn("PAY_TIME_CODES.WAGE_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgRateShift.MasterTableView.GetColumn("CLIENT_SHIFT_CODES.CLIENT_SHIFT_CODE").CurrentFilterValue = "" Then
            rgRateShift.MasterTableView.GetColumn("CLIENT_SHIFT_CODES.CLIENT_SHIFT_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRateShift.MasterTableView.GetColumn("CLIENT_RATE_SCHEDULES.DESCRIPTION").CurrentFilterValue = "" Then
            rgRateShift.MasterTableView.GetColumn("CLIENT_RATE_SCHEDULES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRateShift.MasterTableView.GetColumn("ADDITIONAL_AMOUNT").CurrentFilterValue = "" Then
            rgRateShift.MasterTableView.GetColumn("ADDITIONAL_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgRateShift.MasterTableView.GetColumn("CLIENT_RATE_FACTOR").CurrentFilterValue = "" Then
            rgRateShift.MasterTableView.GetColumn("CLIENT_RATE_FACTOR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgRateShift.MasterTableView.GetColumn("CLIENT_SHIFT_CODES.DESCRIPTION").CurrentFilterValue = "" Then
            rgRateShift.MasterTableView.GetColumn("CLIENT_SHIFT_CODES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub ClearFilterFunction(ByVal filtergrid As RadGrid)
        For Each HoursCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf HoursCol Is GridTemplateColumn Then
                Dim HoursClmn As GridTemplateColumn = TryCast(HoursCol, GridTemplateColumn)
                HoursClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgTimeCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTimeCodes.ItemCommand


        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkAccureFlag As CheckBox = DirectCast(e.Item.FindControl("chkAccureFlag"), CheckBox)
            Dim chkTaxableFlag As CheckBox = DirectCast(e.Item.FindControl("chkTaxableFlag"), CheckBox)
            Dim chkEmployerContrib As CheckBox = DirectCast(e.Item.FindControl("chkEmployerContrib"), CheckBox)
            Dim chkEmployeeContrib As CheckBox = DirectCast(e.Item.FindControl("chkEmployeeContrib"), CheckBox)
            Dim chkSavingsExcludeFlag As CheckBox = DirectCast(e.Item.FindControl("chkSavingsExcludeFlag"), CheckBox)
            Dim chkDefaultHourFlag As CheckBox = DirectCast(e.Item.FindControl("chkDefaultHourFlag"), CheckBox)
            Dim chkDefaultSalaryFlag As CheckBox = DirectCast(e.Item.FindControl("chkDefaultSalaryFlag"), CheckBox)
            Dim chkIncludeinAvgHrsRep As CheckBox = DirectCast(e.Item.FindControl("chkIncludeinAvgHrsRep"), CheckBox)
            Dim chkWorkedHours As CheckBox = DirectCast(e.Item.FindControl("chkWorkedHours"), CheckBox)
            Dim chkActive As CheckBox = DirectCast(e.Item.FindControl("chkActive"), CheckBox)
            Dim cbOnlineReqFlag As CheckBox = DirectCast(e.Item.FindControl("cbOnlineReqFlag"), CheckBox)

            edsClientPayTimeCodes.InsertParameters("ACCRUE_FLAG").DefaultValue = IIf(chkAccureFlag.Checked = True, "Y", "N")
            edsClientPayTimeCodes.InsertParameters("TAXABLE_FLAG").DefaultValue = IIf(chkTaxableFlag.Checked = True, "Y", "N")
            edsClientPayTimeCodes.InsertParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(chkEmployerContrib.Checked = True, "Y", "N")
            edsClientPayTimeCodes.InsertParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(chkEmployeeContrib.Checked = True, "Y", "N")
            edsClientPayTimeCodes.InsertParameters("SAVINGS_EXCLUDE_FLAG").DefaultValue = IIf(chkSavingsExcludeFlag.Checked = True, "Y", "N")
            edsClientPayTimeCodes.InsertParameters("DEFAULT_HOUR_FLAG").DefaultValue = IIf(chkDefaultHourFlag.Checked = True, "Y", "N")
            edsClientPayTimeCodes.InsertParameters("DEFAULT_SALARY_FLAG").DefaultValue = IIf(chkDefaultSalaryFlag.Checked = True, "Y", "N")
            edsClientPayTimeCodes.InsertParameters("INCLUDE_IN_AVG_HOURS_REPORT").DefaultValue = IIf(chkIncludeinAvgHrsRep.Checked = True, "Y", "N")
            edsClientPayTimeCodes.InsertParameters("WORKED_HOURS_FLAG").DefaultValue = IIf(chkWorkedHours.Checked = True, "Y", "N")
            edsClientPayTimeCodes.InsertParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActive.Checked = True, "Y", "N")
            edsClientPayTimeCodes.InsertParameters("ALLOW_ONLINE_REQ_FLAG").DefaultValue = IIf(cbOnlineReqFlag.Checked = True, "Y", "N")

            edsClientPayTimeCodes.UpdateParameters("ACCRUE_FLAG").DefaultValue = IIf(chkAccureFlag.Checked = True, "Y", "N")
            edsClientPayTimeCodes.UpdateParameters("TAXABLE_FLAG").DefaultValue = IIf(chkTaxableFlag.Checked = True, "Y", "N")
            edsClientPayTimeCodes.UpdateParameters("EMPLOYER_CONTRIB_FLAG").DefaultValue = IIf(chkEmployerContrib.Checked = True, "Y", "N")
            edsClientPayTimeCodes.UpdateParameters("EMPLOYEE_CONTRIB_FLAG").DefaultValue = IIf(chkEmployeeContrib.Checked = True, "Y", "N")
            edsClientPayTimeCodes.UpdateParameters("SAVINGS_EXCLUDE_FLAG").DefaultValue = IIf(chkSavingsExcludeFlag.Checked = True, "Y", "N")
            edsClientPayTimeCodes.UpdateParameters("DEFAULT_HOUR_FLAG").DefaultValue = IIf(chkDefaultHourFlag.Checked = True, "Y", "N")
            edsClientPayTimeCodes.UpdateParameters("DEFAULT_SALARY_FLAG").DefaultValue = IIf(chkDefaultSalaryFlag.Checked = True, "Y", "N")
            edsClientPayTimeCodes.UpdateParameters("INCLUDE_IN_AVG_HOURS_REPORT").DefaultValue = IIf(chkIncludeinAvgHrsRep.Checked = True, "Y", "N")
            edsClientPayTimeCodes.UpdateParameters("WORKED_HOURS_FLAG").DefaultValue = IIf(chkWorkedHours.Checked = True, "Y", "N")
            edsClientPayTimeCodes.UpdateParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActive.Checked = True, "Y", "N")
            edsClientPayTimeCodes.UpdateParameters("ALLOW_ONLINE_REQ_FLAG").DefaultValue = IIf(cbOnlineReqFlag.Checked = True, "Y", "N")
        End If

        If e.CommandName = "RowClick" Then
            rgRateShift.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChanges.Value = "yes"
        Else
            hfSaveChanges.Value = ""
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgTimeCodes.ClientSettings.Scrolling.FrozenColumnsCount = 2
            rgTimeCodes.ClientSettings.Scrolling.ScrollLeft = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgTimeCodes.AllowFilteringByColumn = True
            ClearFilterFunction(rgTimeCodes)
            rgTimeCodes.Rebind()
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgTimeCodes.AllowFilteringByColumn = False
            rgTimeCodes.Rebind()
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterFunction(rgTimeCodes)
            rgTimeCodes.Rebind()
            rgTimeCodes.AllowFilteringByColumn = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Codes = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_PAY_TIME_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Codes = ""
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterFunction(rgTimeCodes)
            rgTimeCodes.AllowFilteringByColumn = False
            rgTimeCodes.MasterTableView.ClearSelectedItems()
            rgTimeCodes.Rebind()
        End If
    End Sub

    Protected Sub rgTimeCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTimeCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            ''To hide edit and delete button  while editing
            If rgTimeCodes.EditIndexes.Count > 0 Or rgTimeCodes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditTimeCodes").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteTimeCodes").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                rgTimeCodes.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Time Code: " + DataBinder.Eval(e.Item.DataItem, "PAY_TIME_CODES.PAY_TIME_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton)
                lnkShowFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                rgTimeCodes.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTimeCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("PAY_TIME_CODES.PAY_TIME_CODE").FindControl("rcbPayTimeCode"), RadComboBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 20
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 21
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                TryCast(e.Item.FindControl("rntbAdditionalAmount"), RadNumericTextBox).Text = 0
                TryCast(e.Item.FindControl("rntbClientRateFactor"), RadNumericTextBox).Text = 0
                TryCast(e.Item.FindControl("rntbWCReductionFactor"), RadNumericTextBox).Text = 0
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTimeCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 20
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 21
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim InitInsertButton As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        InitInsertButton.Text = heading
        InitInsertButton.OnClientClick = "return false"
        InitInsertButton.Style.Add("Cursor", "default")

        rgTimeCodes.MasterTableView.Columns.FindByUniqueName("EditTimeCodes").Visible = False
        rgTimeCodes.MasterTableView.Columns.FindByUniqueName("DeleteTimeCodes").Visible = False
        rgRateShift.MasterTableView.Columns.FindByUniqueName("EditRateShift").Visible = False
        rgRateShift.MasterTableView.Columns.FindByUniqueName("DeleteRateShift").Visible = False
    End Sub

    Protected Sub rgTimeCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTimeCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTimeCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTimeCodes.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub rgTimeCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTimeCodes.ItemUpdated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub rgTimeCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTimeCodes.PreRender

        If rgTimeCodes.EditIndexes.Count = 1 Or rgTimeCodes.MasterTableView.IsItemInserted Then
            rgTimeCodes.ClientSettings.Selecting.AllowRowSelect = False
            rgTimeCodes.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgTimeCodes.ClientSettings.Selecting.AllowRowSelect = True
            rgTimeCodes.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If rgTimeCodes.MasterTableView.IsItemInserted Or rgTimeCodes.MasterTableView.Items.Count = 0 Then
            rgRateShift.Rebind()
        End If

        If rgTimeCodes.AllowFilteringByColumn Then
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTimeCodes.AllowFilteringByColumn Then
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTimeCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If l_Codes = "" Then
            If rgTimeCodes.MasterTableView.Items.Count <> 0 And rgTimeCodes.SelectedIndexes.Count = 0 And rgTimeCodes.EditIndexes.Count = 0 And Not rgTimeCodes.MasterTableView.IsItemInserted Then
                rgTimeCodes.SelectedIndexes.Add(0)
                rgTimeCodes.MasterTableView.Items(0).Selected = True
                rgTimeCodes.Items(0).FireCommandEvent("RowClick", "")

            End If
        Else
            If rgTimeCodes.MasterTableView.FindItemByKeyValue("CLI_PAY_TIME_ID", Convert.ToInt32(l_Codes)) IsNot Nothing Then
                rgTimeCodes.MasterTableView.FindItemByKeyValue("CLI_PAY_TIME_ID", Convert.ToInt32(l_Codes)).Selected = True
            End If
            rgTimeCodes.MasterTableView.Items(rgTimeCodes.SelectedItems(0).ItemIndex).FireCommandEvent("RowClick", "")
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgTimeCodes, "Time Code")
        End If
    End Sub

    Protected Sub edsClientShiftTimeRates_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientShiftTimeRates.Inserted
        If e.Exception Is Nothing Then
            l_Rates = TryCast(e.Entity, PayHoursEarningModel.CLIENT_SHIFT_TIME_RATES).CLI_SHI_RATE_ID
        End If
    End Sub

    Protected Sub edsClientShiftTimeRates_Selected(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsClientShiftTimeRates.Selected
        edsClientShiftTimeRates.Where = ""
    End Sub

    Protected Sub edsClientShiftTimeRates_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientShiftTimeRates.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.CLI_PAY_TIME_ID=" & If(rgTimeCodes.SelectedValue Is Nothing, "0", rgTimeCodes.SelectedValue)

        If rgRateShift.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgRateShift, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsClientPayTimeCodes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientPayTimeCodes.Inserted
        If e.Exception Is Nothing Then
            l_Codes = TryCast(e.Entity, PayHoursEarningModel.CLIENT_PAY_TIME_CODES).CLI_PAY_TIME_ID
        End If
    End Sub

    Protected Sub edsClientPayTimeCodes_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientPayTimeCodes.Inserting
        Dim Hours = TryCast(e.Entity, PayHoursEarningModel.CLIENT_PAY_TIME_CODES)
        If Hours IsNot Nothing Then
            If Hours.W2_TARGET_BOX IsNot Nothing Then
                Hours.W2_TARGET_BOX = Hours.W2_TARGET_BOX.Trim.ToUpper
            End If
            If Hours.TIME_CLOCK_PAY_TIME_CODE IsNot Nothing Then
                Hours.TIME_CLOCK_PAY_TIME_CODE = Hours.TIME_CLOCK_PAY_TIME_CODE.Trim.ToUpper
            End If
        End If
    End Sub

    Protected Sub edsClientPayTimeCodes_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientPayTimeCodes.Updating
        Dim Hours = TryCast(e.Entity, PayHoursEarningModel.CLIENT_PAY_TIME_CODES)
        If Hours IsNot Nothing Then
            If Hours.W2_TARGET_BOX IsNot Nothing Then
                Hours.W2_TARGET_BOX = Hours.W2_TARGET_BOX.ToUpper
            End If
            If Hours.TIME_CLOCK_PAY_TIME_CODE IsNot Nothing Then
                Hours.TIME_CLOCK_PAY_TIME_CODE = Hours.TIME_CLOCK_PAY_TIME_CODE.ToUpper
            End If

        End If
    End Sub

    Protected Sub edsClientPayTimeCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientPayTimeCodes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgTimeCodes.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgTimeCodes, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdHours.Value = "", "0", hfPayInfoIdHours.Value)
    End Sub

    Protected Sub rgRateShift_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRateShift.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgRateShift.AllowFilteringByColumn = True
            ClearFilterFunction(rgRateShift)
            rgRateShift.Rebind()
            TryCast(rgRateShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRateShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgRateShift.AllowFilteringByColumn = False
            rgRateShift.Rebind()
            TryCast(rgRateShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRateShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterFunction(rgRateShift)
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChanges.Value = "yes"
            rgRateShift.ClientSettings.Selecting.AllowRowSelect = False
            rgRateShift.ClientSettings.EnablePostBackOnRowClick = False
        Else
            hfSaveChanges.Value = ""
            rgRateShift.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Rates = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_SHI_RATE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Rates = ""
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterFunction(rgRateShift)
            rgRateShift.AllowFilteringByColumn = False
            rgRateShift.Rebind()
        End If
    End Sub

    Protected Sub rgRateShift_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgRateShift.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgRateShift.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgRateShift.EditIndexes.Count > 0 Or rgRateShift.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditRateShift").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteRateShift").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Shift Rate: " + DataBinder.Eval(e.Item.DataItem, "CLIENT_SHIFT_CODES.CLIENT_SHIFT_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton)
                lnkShowFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRateShift.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbClientShiftCode As RadComboBox = TryCast(edititem("CLIENT_SHIFT_CODES.CLIENT_SHIFT_CODE").FindControl("rcbClientShiftCode"), RadComboBox)
                rcbClientShiftCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                TryCast(e.Item.FindControl("rntbAdditionalAmounts"), RadNumericTextBox).Text = 0
                TryCast(e.Item.FindControl("rntbRateFactors"), RadNumericTextBox).Text = 0
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRateShift.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbRateSeqe As RadComboBox = TryCast(edititem("CLIENT_RATE_SCHEDULES.DESCRIPTION").FindControl("rcbRateSeqe"), RadComboBox)
                rcbRateSeqe.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Public Sub BindRateViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim InitInsertButton As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        InitInsertButton.Text = heading
        InitInsertButton.OnClientClick = "return false"
        InitInsertButton.Style.Add("Cursor", "default")
    End Sub

    Protected Sub rgRateShift_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRateShift.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRateShift_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRateShift.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub rgRateShift_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRateShift.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub rgRateShift_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgRateShift.PreRender
        If rgRateShift.AllowFilteringByColumn Then
            TryCast(rgRateShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRateShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRateShift.AllowFilteringByColumn Then
            TryCast(rgRateShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRateShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRateShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If


        If l_Rates = "" Then
            If rgRateShift.MasterTableView.Items.Count <> 0 And rgRateShift.MasterTableView.IsItemInserted <> True Then
                If rgRateShift.SelectedIndexes.Count = 0 And rgRateShift.EditIndexes.Count = 0 Then
                    rgRateShift.SelectedIndexes.Add(0)
                    rgRateShift.MasterTableView.Items(0).Selected = True
                    rgRateShift.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgRateShift.MasterTableView.FindItemByKeyValue("CLI_SHI_RATE_ID", Convert.ToInt32(l_Rates)) IsNot Nothing Then
                rgRateShift.MasterTableView.FindItemByKeyValue("CLI_SHI_RATE_ID", Convert.ToInt32(l_Rates)).Selected = True
            End If
        End If

        If Request("Context") = "View" Then
            BindRateViewPage(rgRateShift, "Shift Rate")
        End If
    End Sub

    Protected Sub edsClientShiftTimeRates_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientShiftTimeRates.Updated
        If e.Exception Is Nothing Then
            l_Rates = TryCast(e.Entity, PayHoursEarningModel.CLIENT_SHIFT_TIME_RATES).CLI_SHI_RATE_ID
        End If
    End Sub

    Protected Sub edsClientPayTimeCodes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientPayTimeCodes.Updated
        If e.Exception Is Nothing Then
            l_Codes = TryCast(e.Entity, PayHoursEarningModel.CLIENT_PAY_TIME_CODES).CLI_PAY_TIME_ID
        End If
    End Sub

End Class
