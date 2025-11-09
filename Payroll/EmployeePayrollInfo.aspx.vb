''================================================================================================================================
' Purpose : View the Employee Payroll Information
'
' Who              When                 What
''--------       -------              -------
''Siddharth      12-02-2015            Intial
''================================================================================================================================
' RadDataForm used
'
' 1. rdfEmployee         - EntityDataSource     - edsEmployee 
' 2. rdfEmployment       - EntityDataSource     - edsEmpmnt
' 3. rdfAddress          - EntityDataSource     - edsAddress
'
' RadGrid used
' 1. rgState             - EntityDataSource     - edsState
' 2. rgLeave             - EntityDataSource     - edsLeave
' 3. rgleaveTransactions - EntityDataSource     - edsTransaction
'
'' Saravanan Thangaraj      09-01-2016           Changed Employment and Address module components from RadDataform to RadGrid.
''
'' Saravanan Thangaraj      09-23-2016           Added Insert Option, Removed Additional WHERE Condition in rgGroupInsured RadGrid.
''
'' Saravanan Thangaraj      10-07-2016           Removed Hire Date, Termination Date validation in Employment.
''
'' Saravanan Thangaraj      10-10-2016           Added update option in employee.
''
'' Saranya                  10-18-2016           Added Active Flag, eff_date,term_date, portal flag and remove required field valator for 
''                                               Annual salary and added Payroll tab only filing column.
'' Reshma                   11-15-2016           Added  Rates Tab  
''
'' Karthik                  11-28-2016           Implemented CRUD operations in rgBaseRateHistory as per Lynette's request.
''
'' Shabitha S               02-13-2017           Added Deposit tab.
'' 
'' Vignesh Babu.S.S         03-30-2017           To make page as "view only" while the Request("context") is "view"
''
'' Nandhinidevi             08-10-2017           Added new tab Predecessor Wages.
''
'' Nandhinidevi             10-24-2017           In Employment Grid Portal flag as a Editable Column.
''
'' Dhamu                    08-Feb-2019          Added ORDER BY Active Payroll Group, TermDate Desc, HireDate Desc for Employment Record
''
'' Madan                    01-Mar-2019          Updated the PTY_NUM whlile changing the SSN
''
'' Azhagu Subramaniyan      24-Dec-2019          Payroll W4 2020 Changes in Fed Filing Tab.
''
'' Saranya A                25-Mar-2020          Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration 
''
'' Sarulatha T S            01-Jul-2020          Added owner? flag in Payroll tab
'' , Vijaya Vaishnavi J M
''
'' Roselin Monica J         12-Jan-2023           To add VI, VII, VIII in Suffix combobox.
''
'' Nivetha P                19-Dec-2023         Added 1099-MISC,1099-NEC and NOTW2/1099 in rcbFiling
''
'' Uma Maheswari K          05-Apr-2024         Added Department Column in rgGroupInsured grid.
''
'' Prema Latha S            25-Jul-2024         Added validation for department field in add employment grid.
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Payroll_PayrollEmployeeInfo
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_State As String
    Dim l_LeaveAccrual As String
    Dim l_LeaveTransaction As String
    Dim l_EmpAdditionalRates As String
    Dim l_EmpAdditionalUnitRate As String
    Dim l_BaseRateHistID As String
    Dim l_Earnings As String
    Dim l_Deductions As String
    Dim l_Payroll As String
    Dim l_Deposit As String
    ' Dim l_Recipients As String
    Dim GRP_INS_ID As String = ""
    Dim ADD_ID As String = ""
    Dim drClaimssEntry As OracleDataReader

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        '' Added By Vignesh Babu.S.S on 03-30-2017
        If Request("Context") = "View" Then
            hfMakeReadOnlyPage.Value = "True"
            rgProdecessorWage.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            rgProdecessorWage.MasterTableView.Columns.FindByUniqueName("DeleteCommandPredecessor").Visible = False
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        edsEmployee.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        edsRate.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        edsUnitRate.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayWorkQueueModel")
        edsBaseRateHistory.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        sdsClientRateSchedules.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsClientEarningsView.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        'edsEmpmnt.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        'edsAddress.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucAddress")
        edsTaxFiling.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        sdsParameter.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsState.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdminPayrollModel")
        edsDeposit.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayWorkQueueModel")
        edsLeave.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdminPayrollModel")
        edsTransaction.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayWorkQueueModel")
        sdsTimecode.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsEarnings.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayWorkQueueModel")
        sdsClientEarning.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsDeduction.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayWorkQueueModel")
        sdsClientDeduction.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsMatcth.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsEmpFrqCode.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        ' sdsErFrqCode.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPayee.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPayrollStates.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsRecipients.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayWorkQueueModel")
        TryCast(ucPayPartySearch.FindControl("hfShowGrpIns"), HiddenField).Value = "Y"
        edsGroupInsured.ConnectionString = l_connStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        edsAddresses.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucAddress")
        edsPayroll.ConnectionString = l_connStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayrollEmpHrInfo")
        edsDeposit.ConnectionString = l_connStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayWorkQueueModel")
        hfSaveChanges.Value = ""
    End Sub

    Protected Sub rdfEmployee_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfEmployee.ItemCommand
        If e.CommandName = "Update" Then
            edsEmployee.UpdateParameters("PTY_NUM").DefaultValue = DirectCast(e.DataFormItem.FindControl("rtbSSN"), RadTextBox).Text
        End If
    End Sub

    Protected Sub rdfEmployee_ItemDeleted(sender As Object, e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfEmployee.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
            End If
        End If
    End Sub

    Protected Sub rdfEmployee_ItemUpdated(sender As Object, e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfEmployee.ItemUpdated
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

    '' Modified By Vignesh Babu.S.S on 03-30-2017 for view only
    Protected Sub rdfEmployee_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfEmployee.PreRender
        If rdfEmployee.Items.Count > 0 Then
            rdfEmployee.Items(0).FireCommandEvent("Edit", "")
            rdfEmployee.Rebind()

            If (hfMakeReadOnlyPage.Value = "True") Then
                TryCast(rdfEmployee.Items(0).FindControl("rtbSSN"), RadTextBox).ReadOnly = True
                TryCast(rdfEmployee.Items(0).FindControl("rtbFstName"), RadTextBox).ReadOnly = True
                TryCast(rdfEmployee.Items(0).FindControl("rtbMI"), RadTextBox).ReadOnly = True
                TryCast(rdfEmployee.Items(0).FindControl("rtbLastName"), RadTextBox).ReadOnly = True
                TryCast(rdfEmployee.Items(0).FindControl("rcbSuffix"), RadComboBox).Enabled = False
                TryCast(rdfEmployee.Items(0).FindControl("rcbGender"), RadComboBox).Enabled = False
                TryCast(rdfEmployee.Items(0).FindControl("rdpDOB"), RadDatePicker).Enabled = False
                TryCast(rdfEmployee.Items(0).FindControl("rcbMaritalStatus"), RadComboBox).Enabled = False
                rdfEmployee.Items(0).FindControl("imgSave").Visible = False
                rdfEmployee.Items(0).FindControl("rtbCancel").Visible = False

            End If

        End If

        ' If rdfEmployee.Items.Count > 0 Then
        'hfPtySelID.Value = rdfEmployee.DataKeyValues(rdfEmployee.EditIndex)("PTY_ID")
        ' hfAddId.Value = rdfEmployee.DataKeyValues(rdfEmployee.EditIndex)("PTY_ID")
        ' rdfEmployment.Rebind()
        'rdfAddress.Rebind()            
        ' End If

    End Sub

    Protected Sub edsEmployee_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEmployee.Inserted
        If e.Exception Is Nothing Then
            hfPtyID.Value = DirectCast(e.Entity, PayrollEmpHR.PARTIES).PTY_ID
            If hfPtyID.Value <> "" Then
                Try
                    con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
                    cmd.Connection = con
                    Dim sQuery As String = String.Format(" BEGIN " &
                                                             " pty_pkg.insert_ins_pty_usage(" & hfPtyID.Value & ") ;" &
                                                             " :P_MESSAGE := 'SUCCESS' ; " &
                                                     " EXCEPTION " &
                                                                " WHEN OTHERS THEN " &
                                                                    " :P_MESSAGE := SQLERRM ; " &
                                                                    " ROLLBACK ;" &
                                                    " END ; ")
                    con.Open()
                    cmd = New OracleCommand(sQuery, con)
                    cmd.CommandType = Data.CommandType.Text
                    Dim pMessage As New OracleParameter
                    pMessage = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                    pMessage.Direction = ParameterDirection.Output
                    cmd.Parameters.Add(pMessage)
                    cmd.ExecuteNonQuery()
                    pMessage.Value = pMessage.Value.ToString().Trim()
                    rgGroupInsured.Rebind()
                    rgAddress.Rebind()
                Catch ex As Exception
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try

            End If
        End If
    End Sub

    Protected Sub edsEmployee_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEmployee.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        If hfPtyID.Value <> "" Then
            e.DataSource.Where += "it.PTY_id=" + hfPtyID.Value
        Else
            e.DataSource.Where += "it.PTY_id=0"
        End If
    End Sub

    Protected Sub btnRebind_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRebind.Click
        rdfEmployee.IsItemInserted = False
        rdfEmployee.Rebind()
        rgGroupInsured.Rebind()
        rgAddress.Rebind()

        'If rdfEmployee.Items.Count > 0 Then
        '    rtsEmpPayroll.FindTabByText("Earnings").Selected = True
        '    rpvEarnings.Selected = True
        'End If

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgGroupInsured.MasterTableView.GetColumn("GROUPS.GRP_NUM").CurrentFilterValue = "" Then
            rgGroupInsured.MasterTableView.GetColumn("GROUPS.GRP_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgGroupInsured.MasterTableView.GetColumn("GROUPS.NAME").CurrentFilterValue = "" Then
            rgGroupInsured.MasterTableView.GetColumn("GROUPS.NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgGroupInsured.MasterTableView.GetColumn("ANNUAL_SALARY").CurrentFilterValue = "" Then
            rgGroupInsured.MasterTableView.GetColumn("ANNUAL_SALARY").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgGroupInsured.MasterTableView.GetColumn("HIRE_DATE").CurrentFilterValue = "" Then
            rgGroupInsured.MasterTableView.GetColumn("HIRE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgGroupInsured.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgGroupInsured.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgGroupInsured.MasterTableView.GetColumn("REPORTING_LOCATIONS1.DESCRIPTION").CurrentFilterValue = "" Then
            rgGroupInsured.MasterTableView.GetColumn("REPORTING_LOCATIONS1.DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If


        If rgAddress.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgAddress.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If


        If rgAddress.MasterTableView.GetColumn("CITY").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("CITY").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgAddress.MasterTableView.GetColumn("STATE").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("STATE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgAddress.MasterTableView.GetColumn("ZIP").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgAddress.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgAddress.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgRate.MasterTableView.GetColumn("CLIENT_RATE_SCHEDULES.DESCRIPTION").CurrentFilterValue = "" Then
            rgRate.MasterTableView.GetColumn("CLIENT_RATE_SCHEDULES.DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgRate.MasterTableView.GetColumn("AMOUNT").CurrentFilterValue = "" Then
            rgRate.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgUnitRate.MasterTableView.GetColumn("CLIENT_EARNINGS.EARNINGS.EARNING_CODE").CurrentFilterValue = "" Then
            rgUnitRate.MasterTableView.GetColumn("CLIENT_EARNINGS.EARNINGS.EARNING_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgUnitRate.MasterTableView.GetColumn("AMOUNT").CurrentFilterValue = "" Then
            rgUnitRate.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgBaseRateHistory.MasterTableView.GetColumn("BASE_RATE").CurrentFilterValue = "" Then
            rgBaseRateHistory.MasterTableView.GetColumn("BASE_RATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgBaseRateHistory.MasterTableView.GetColumn("RATE_TYPE").CurrentFilterValue = "" Then
            rgBaseRateHistory.MasterTableView.GetColumn("RATE_TYPE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgBaseRateHistory.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgBaseRateHistory.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgBaseRateHistory.MasterTableView.GetColumn("END_DATE").CurrentFilterValue = "" Then
            rgBaseRateHistory.MasterTableView.GetColumn("END_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgEarnings.MasterTableView.GetColumn("CLIENT_EARNINGS.EARNINGS.EARNING_CODE").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("CLIENT_EARNINGS.EARNINGS.EARNING_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgEarnings.MasterTableView.GetColumn("CLIENT_EARNINGS.DATA_TYPE").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("CLIENT_EARNINGS.DATA_TYPE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgEarnings.MasterTableView.GetColumn("UNITS").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("UNITS").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgEarnings.MasterTableView.GetColumn("AMOUNT").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgEarnings.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgEarnings.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgEarnings.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgDeduction.MasterTableView.GetColumn("CLIENT_DEDUCTIONS.DEDUCTIONS.DEDUCTION_CODE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("CLIENT_DEDUCTIONS.DEDUCTIONS.DEDUCTION_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgDeduction.MasterTableView.GetColumn("CLIENT_DEDUCTIONS.DATA_TYPE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("CLIENT_DEDUCTIONS.DATA_TYPE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgDeduction.MasterTableView.GetColumn("PERCENTAGE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("PERCENTAGE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgDeduction.MasterTableView.GetColumn("AMOUNT").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgDeduction.MasterTableView.GetColumn("CLIENT_MATCH_HDRS.MATCH_CODE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("CLIENT_MATCH_HDRS.MATCH_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgDeduction.MasterTableView.GetColumn("ER_PERCENT").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("ER_PERCENT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgDeduction.MasterTableView.GetColumn("ER_AMOUNT").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("ER_AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgDeduction.MasterTableView.GetColumn("ER_PERCENT").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("ER_PERCENT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgDeduction.MasterTableView.GetColumn("GARNISHMENT_MIN_WAGE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("GARNISHMENT_MIN_WAGE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgDeduction.MasterTableView.GetColumn("PAY_RECIPIENTS.PAYEE_SHORT_NAME").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("PAY_RECIPIENTS.PAYEE_SHORT_NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgDeduction.MasterTableView.GetColumn("GARNISHMENT_PRIORITY").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("GARNISHMENT_PRIORITY").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgDeduction.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgDeduction.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgDeduction.MasterTableView.GetColumn("EMP_LIMIT_AMOUNT").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("EMP_LIMIT_AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgDeduction.MasterTableView.GetColumn("EARN_DED_FREQUENCIES.FRQ_CODE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("EARN_DED_FREQUENCIES.FRQ_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgDeduction.MasterTableView.GetColumn("EARN_DED_FREQUENCIES1.FRQ_CODE").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("EARN_DED_FREQUENCIES1.FRQ_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgDeduction.MasterTableView.GetColumn("ER_LIMIT_AMOUNT").CurrentFilterValue = "" Then
            rgDeduction.MasterTableView.GetColumn("ER_LIMIT_AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgState.MasterTableView.GetColumn("STATE_LOCAL_PARAMETERS.TAX_AUTHORITIES.TAX_AUTH_CODE").CurrentFilterValue = "" Then
            rgState.MasterTableView.GetColumn("STATE_LOCAL_PARAMETERS.TAX_AUTHORITIES.TAX_AUTH_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgState.MasterTableView.GetColumn("STATE_LOCAL_PARAMETERS.PAYROLL_STATES.STATE_CODE").CurrentFilterValue = "" Then
            rgState.MasterTableView.GetColumn("STATE_LOCAL_PARAMETERS.PAYROLL_STATES.STATE_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgState.MasterTableView.GetColumn("STATE_LOCAL_PARAMETERS.DESCRIPTION").CurrentFilterValue = "" Then
            rgState.MasterTableView.GetColumn("STATE_LOCAL_PARAMETERS.DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgState.MasterTableView.GetColumn("STATE_PARAM_VALUES.DESCRIPTION").CurrentFilterValue = "" Then
            rgState.MasterTableView.GetColumn("STATE_PARAM_VALUES.DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgState.MasterTableView.GetColumn("PARAM_NAME").CurrentFilterValue = "" Then
            rgState.MasterTableView.GetColumn("PARAM_NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgState.MasterTableView.GetColumn("PARAM_VALUE").CurrentFilterValue = "" Then
            rgState.MasterTableView.GetColumn("PARAM_VALUE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgLeave.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgLeave.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgLeave.MasterTableView.GetColumn("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC").CurrentFilterValue = "" Then
            rgLeave.MasterTableView.GetColumn("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgLeave.MasterTableView.GetColumn("OPENING_BALANCE").CurrentFilterValue = "" Then
            rgLeave.MasterTableView.GetColumn("OPENING_BALANCE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgLeave.MasterTableView.GetColumn("AWARDED_BALANCE").CurrentFilterValue = "" Then
            rgLeave.MasterTableView.GetColumn("AWARDED_BALANCE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgLeave.MasterTableView.GetColumn("AVAILABLE_BALANCE").CurrentFilterValue = "" Then
            rgLeave.MasterTableView.GetColumn("AVAILABLE_BALANCE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgLeave.MasterTableView.GetColumn("LIABILITY_AMOUNT").CurrentFilterValue = "" Then
            rgLeave.MasterTableView.GetColumn("LIABILITY_AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgLeave.MasterTableView.GetColumn("AVAILABLE_DATE").CurrentFilterValue = "" Then
            rgLeave.MasterTableView.GetColumn("AVAILABLE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgLeaveTransactions.MasterTableView.GetColumn("TXN_CATEGORY").CurrentFilterValue = "" Then
            rgLeaveTransactions.MasterTableView.GetColumn("TXN_CATEGORY").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgLeaveTransactions.MasterTableView.GetColumn("OPENING_BALANCE").CurrentFilterValue = "" Then
            rgLeaveTransactions.MasterTableView.GetColumn("OPENING_BALANCE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgLeaveTransactions.MasterTableView.GetColumn("ACCRUED_AMOUNT").CurrentFilterValue = "" Then
            rgLeaveTransactions.MasterTableView.GetColumn("ACCRUED_AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgLeaveTransactions.MasterTableView.GetColumn("AWARDED_AMOUNT").CurrentFilterValue = "" Then
            rgLeaveTransactions.MasterTableView.GetColumn("AWARDED_AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgLeaveTransactions.MasterTableView.GetColumn("LIABILITY_AMOUNT").CurrentFilterValue = "" Then
            rgLeaveTransactions.MasterTableView.GetColumn("LIABILITY_AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgLeaveTransactions.MasterTableView.GetColumn("PAYROLL_HDRS.PAYROLL_TXNS.CHECK_DATE").CurrentFilterValue = "" Then
            rgLeaveTransactions.MasterTableView.GetColumn("PAYROLL_HDRS.PAYROLL_TXNS.CHECK_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgLeaveTransactions.MasterTableView.GetColumn("COMMENTS").CurrentFilterValue = "" Then
            rgLeaveTransactions.MasterTableView.GetColumn("COMMENTS").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgLeaveTransactions.MasterTableView.GetColumn("TXN_TYPE").CurrentFilterValue = "" Then
            rgLeaveTransactions.MasterTableView.GetColumn("TXN_TYPE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgLeaveTransactions.MasterTableView.GetColumn("PORTAL_SESSIONS.PORTAL_USERS.USERNAME").CurrentFilterValue = "" Then
            rgLeaveTransactions.MasterTableView.GetColumn("PORTAL_SESSIONS.PORTAL_USERS.USERNAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgLeaveTransactions.MasterTableView.GetColumn("CREATED_BY").CurrentFilterValue = "" Then
            rgLeaveTransactions.MasterTableView.GetColumn("CREATED_BY").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgLeaveTransactions.MasterTableView.GetColumn("CREATION_DATE").CurrentFilterValue = "" Then
            rgLeaveTransactions.MasterTableView.GetColumn("CREATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgDeposit.MasterTableView.GetColumn("ACCOUNT_TYPE").CurrentFilterValue = "" Then
            rgDeposit.MasterTableView.GetColumn("ACCOUNT_TYPE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgDeposit.MasterTableView.GetColumn("BANK_NAME").CurrentFilterValue = "" Then
            rgDeposit.MasterTableView.GetColumn("BANK_NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgDeposit.MasterTableView.GetColumn("ROUTING_NUMBER").CurrentFilterValue = "" Then
            rgDeposit.MasterTableView.GetColumn("ROUTING_NUMBER").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgDeposit.MasterTableView.GetColumn("ACCOUNT_NUMBER").CurrentFilterValue = "" Then
            rgDeposit.MasterTableView.GetColumn("ACCOUNT_NUMBER").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgDeposit.MasterTableView.GetColumn("DISTRIBUTION_AMOUNT").CurrentFilterValue = "" Then
            rgDeposit.MasterTableView.GetColumn("DISTRIBUTION_AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgDeposit.MasterTableView.GetColumn("DISTRIBUTION_PERCENT").CurrentFilterValue = "" Then
            rgDeposit.MasterTableView.GetColumn("DISTRIBUTION_PERCENT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgDeposit.MasterTableView.GetColumn("DEPOSIT_TO_TYPE").CurrentFilterValue = "" Then
            rgDeposit.MasterTableView.GetColumn("DEPOSIT_TO_TYPE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgDeposit.MasterTableView.GetColumn("DISTRIBUTION_SEQ").CurrentFilterValue = "" Then
            rgDeposit.MasterTableView.GetColumn("DISTRIBUTION_SEQ").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    'Protected Sub edsEmpmnt_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEmpmnt.Selecting
    '    If e.DataSource.Where <> String.Empty Then
    '        e.DataSource.Where += " AND "
    '    End If

    '    If hfPtyID.Value <> "" Then
    '        e.DataSource.Where += "it.PTY_id=" + hfPtySelID.Value + "AND it.COBRA_FLAG='N'"
    '    Else
    '        e.DataSource.Where += "it.PTY_id=0"
    '    End If
    'End Sub

    '  Protected Sub rdfEmployment_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfEmployment.PreRender
    'If rdfEmployment.Items.Count > 0 Then
    '    rdfEmployment.Items(0).FireCommandEvent("Edit", "")
    '    rdfEmployment.Rebind()
    'End If

    'If rdfEmployment.Items.Count > 0 Then
    '    hfGrpInsID.Value = rdfEmployment.DataKeyValues(rdfEmployment.EditIndex)("GRP_INS_ID")
    '    'rdfTaxFiling.Rebind()
    '    rgEarnings.Rebind()
    'End If

    ' Getting a EMP_PAY_INFO_ID and assign a value into a hfEmpPayInfoID for Attachment Context ID. '
    'If hfGrpInsID.Value <> "" Then

    '    Try
    '        con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    '        cmd.Connection = con

    '        cmd.CommandText = String.Format(" SELECT " & _
    '                                                 " emp_pay_info_id " & _
    '                                          " FROM " & _
    '                                                 " emp_payroll_info " & _
    '                                         " WHERE " & _
    '                                                 " grp_ins_id= " & hfGrpInsID.Value)
    '        con.Open()
    '        hfEmpPayInfoID.Value = cmd.ExecuteScalar()

    '    Catch ex As Exception
    '        RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
    '    Finally
    '        cmd.Dispose()
    '        con.Close()
    '    End Try


    '    Try
    '        con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    '        cmd.Connection = con

    '        cmd.CommandText = String.Format(" SELECT " & _
    '                                                 " grp_id " & _
    '                                          " FROM " & _
    '                                                 " group_insured " & _
    '                                         " WHERE " & _
    '                                                 " grp_ins_id= " & hfGrpInsID.Value)
    '        con.Open()
    '        hfGrpID.Value = cmd.ExecuteScalar()

    '    Catch ex As Exception
    '        RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
    '    Finally
    '        cmd.Dispose()
    '        con.Close()
    '    End Try
    'End If
    'End Sub

    ' Protected Sub rdfAddress_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfAddress.PreRender
    'If rdfAddress.Items.Count > 0 Then
    '    rdfAddress.Items(0).FireCommandEvent("Edit", "")
    '    rdfAddress.Rebind()
    'End If

    'If rdfAddress.Items.Count > 0 Then
    '    hfStateCode.Value = rdfAddress.DataKeyValues(rdfEmployment.EditIndex)("STATE")
    'End If
    ' End Sub

    'Protected Sub edsAddress_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAddress.Selecting
    '    If e.DataSource.Where <> String.Empty Then
    '        e.DataSource.Where += " AND "
    '    End If

    '    If hfPtyID.Value <> "" Then
    '        e.DataSource.Where += "it.PTY_id=" + hfAddId.Value
    '    Else
    '        e.DataSource.Where += "it.PTY_id=0"
    '    End If
    'End Sub

    Protected Sub rdfTaxFiling_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfTaxFiling.ItemCommand
        Dim cbExempt As CheckBox = DirectCast(e.DataFormItem.FindControl("cbExempt"), CheckBox)
        Dim cbFICA As CheckBox = DirectCast(e.DataFormItem.FindControl("cbFICA"), CheckBox)
        Dim cbFUTA As CheckBox = DirectCast(e.DataFormItem.FindControl("cbFUTA"), CheckBox)
        Dim cbSUTA As CheckBox = DirectCast(e.DataFormItem.FindControl("cbSUTA"), CheckBox)
        Dim cbStatutory As CheckBox = DirectCast(e.DataFormItem.FindControl("cbStatutory"), CheckBox)
        Dim cbThirdPty As CheckBox = DirectCast(e.DataFormItem.FindControl("cbThirdPty"), CheckBox)
        Dim cbPlan As CheckBox = DirectCast(e.DataFormItem.FindControl("cbPlan"), CheckBox)
        Dim cbHire As CheckBox = DirectCast(e.DataFormItem.FindControl("cbHire"), CheckBox)
        Dim cb2020Flag As CheckBox = DirectCast(e.DataFormItem.FindControl("cb2020Flag"), CheckBox)
        Dim cbTwoJobs As CheckBox = DirectCast(e.DataFormItem.FindControl("cbTwoJobs"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsTaxFiling.InsertParameters("IGNORE_CALC_FLAG").DefaultValue = IIf(cbExempt.Checked = True, "Y", "N")
            edsTaxFiling.InsertParameters("FICA_EXEMPT_FLAG").DefaultValue = IIf(cbFICA.Checked = True, "Y", "N")
            edsTaxFiling.InsertParameters("FUTA_EXEMPT_FLAG").DefaultValue = IIf(cbFUTA.Checked = True, "Y", "N")
            edsTaxFiling.InsertParameters("SUTA_EXEMPT_FLAG").DefaultValue = IIf(cbSUTA.Checked = True, "Y", "N")
            edsTaxFiling.InsertParameters("STATUTORY_EMPLOYEE_FLAG").DefaultValue = IIf(cbStatutory.Checked = True, "Y", "N")
            edsTaxFiling.InsertParameters("THIRD_PTY_SICKPAY_FLAG").DefaultValue = IIf(cbThirdPty.Checked = True, "Y", "N")
            edsTaxFiling.InsertParameters("RETIREMENT_PLAN_FLAG").DefaultValue = IIf(cbPlan.Checked = True, "Y", "N")
            edsTaxFiling.InsertParameters("HIREACT_ELIGIBLE_FLAG").DefaultValue = IIf(cbHire.Checked = True, "Y", "N")
            edsTaxFiling.InsertParameters("W4_2020_FLAG").DefaultValue = IIf(cb2020Flag.Checked = True, "Y", "N")
            edsTaxFiling.InsertParameters("TWO_JOBS_FLAG").DefaultValue = IIf(cbTwoJobs.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsTaxFiling.UpdateParameters("IGNORE_CALC_FLAG").DefaultValue = IIf(cbExempt.Checked = True, "Y", "N")
            edsTaxFiling.UpdateParameters("FICA_EXEMPT_FLAG").DefaultValue = IIf(cbFICA.Checked = True, "Y", "N")
            edsTaxFiling.UpdateParameters("FUTA_EXEMPT_FLAG").DefaultValue = IIf(cbFUTA.Checked = True, "Y", "N")
            edsTaxFiling.UpdateParameters("SUTA_EXEMPT_FLAG").DefaultValue = IIf(cbSUTA.Checked = True, "Y", "N")
            edsTaxFiling.UpdateParameters("STATUTORY_EMPLOYEE_FLAG").DefaultValue = IIf(cbStatutory.Checked = True, "Y", "N")
            edsTaxFiling.UpdateParameters("THIRD_PTY_SICKPAY_FLAG").DefaultValue = IIf(cbThirdPty.Checked = True, "Y", "N")
            edsTaxFiling.UpdateParameters("RETIREMENT_PLAN_FLAG").DefaultValue = IIf(cbPlan.Checked = True, "Y", "N")
            edsTaxFiling.UpdateParameters("HIREACT_ELIGIBLE_FLAG").DefaultValue = IIf(cbHire.Checked = True, "Y", "N")
            edsTaxFiling.UpdateParameters("W4_2020_FLAG").DefaultValue = IIf(cb2020Flag.Checked = True, "Y", "N")
            edsTaxFiling.UpdateParameters("TWO_JOBS_FLAG").DefaultValue = IIf(cbTwoJobs.Checked = True, "Y", "N")
        End If
    End Sub

    Protected Sub rdfTaxFiling_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfTaxFiling.ItemCreated
        If TypeOf e.Item Is RadDataFormInsertItem Then
            Dim InsertItem As RadDataFormInsertItem = DirectCast(e.Item, RadDataFormInsertItem)
            TryCast(InsertItem.FindControl("rntbAddlamt"), RadNumericTextBox).Text = 0
        End If

        If TypeOf e.Item Is RadDataFormEditableItem Then
            Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)
            If TryCast(edititem.FindControl("rbDelete"), RadButton) IsNot Nothing Then
                TryCast(edititem.FindControl("rbDelete"), RadButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is RadDataFormInsertItem Then
            Dim edititem As RadDataFormInsertItem = DirectCast(e.Item, RadDataFormInsertItem)
            TryCast(edititem.FindControl("rbCancel"), RadButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rdfTaxFiling_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfTaxFiling.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rdfTaxFiling_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfTaxFiling.ItemInserted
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

    Protected Sub rdfTaxFiling_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfTaxFiling.ItemUpdated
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

    '' Modified By Vignesh Babu.S.S on 03-30-2017 for view only
    Protected Sub rdfTaxFiling_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfTaxFiling.PreRender
        If rdfTaxFiling.Items.Count > 0 Then
            rdfTaxFiling.Items(0).FireCommandEvent("Edit", "")
            rdfTaxFiling.Rebind()

            If (hfMakeReadOnlyPage.Value = "True") Then
                TryCast(rdfTaxFiling.Items(0).FindControl("rcbFilingStatus"), RadComboBox).Enabled = False
                TryCast(rdfTaxFiling.Items(0).FindControl("rntbAllowance"), RadNumericTextBox).ReadOnly = True
                TryCast(rdfTaxFiling.Items(0).FindControl("rntbAddl"), RadNumericTextBox).ReadOnly = True
                TryCast(rdfTaxFiling.Items(0).FindControl("rntbAddlamt"), RadNumericTextBox).ReadOnly = True
                TryCast(rdfTaxFiling.Items(0).FindControl("rcbEIC"), RadComboBox).Enabled = False
                TryCast(rdfTaxFiling.Items(0).FindControl("cbExempt"), CheckBox).Enabled = False
                TryCast(rdfTaxFiling.Items(0).FindControl("cbFICA"), CheckBox).Enabled = False
                TryCast(rdfTaxFiling.Items(0).FindControl("cbFUTA"), CheckBox).Enabled = False
                TryCast(rdfTaxFiling.Items(0).FindControl("cbSUTA"), CheckBox).Enabled = False
                TryCast(rdfTaxFiling.Items(0).FindControl("cbStatutory"), CheckBox).Enabled = False
                TryCast(rdfTaxFiling.Items(0).FindControl("cbThirdPty"), CheckBox).Enabled = False
                TryCast(rdfTaxFiling.Items(0).FindControl("cbPlan"), CheckBox).Enabled = False
                TryCast(rdfTaxFiling.Items(0).FindControl("cbHire"), CheckBox).Enabled = False
                TryCast(rdfTaxFiling.Items(0).FindControl("rcbNewFilingStatus"), RadComboBox).Enabled = False
                TryCast(rdfTaxFiling.Items(0).FindControl("cb2020Flag"), CheckBox).Enabled = False
                TryCast(rdfTaxFiling.Items(0).FindControl("cbTwoJobs"), CheckBox).Enabled = False
                TryCast(rdfTaxFiling.Items(0).FindControl("rntbDepenAmount"), RadNumericTextBox).ReadOnly = True
                TryCast(rdfTaxFiling.Items(0).FindControl("rntbOtherIncAmount"), RadNumericTextBox).ReadOnly = True
                TryCast(rdfTaxFiling.Items(0).FindControl("rntbDeductAmount"), RadNumericTextBox).ReadOnly = True
                rdfTaxFiling.Items(0).FindControl("rbUpdate").Visible = False
                rdfTaxFiling.Items(0).FindControl("rbDelete").Visible = False
                rdfTaxFiling.Items(0).FindControl("rbCancel").Visible = False
            End If

        End If
    End Sub

    Protected Sub edsTaxFiling_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTaxFiling.Inserting
        'Try
        '    con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        '    cmd.Connection = con

        '    cmd.CommandText = String.Format(" SELECT " & _
        '                                             " emp_pay_info_id " & _
        '                                      " FROM " & _
        '                                             " emp_payroll_info " & _
        '                                     " WHERE " & _
        '                                             " grp_ins_id= " & hfGrpInsID.Value)
        '    con.Open()
        '    TryCast(e.Entity, PayrollEmpHR.EMP_TAX_FILING_STATUS).EMP_PAY_INFO_ID = cmd.ExecuteScalar()

        'Catch ex As Exception
        '    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        'Finally
        '    cmd.Dispose()
        '    con.Close()
        'End Try
        If e.Exception Is Nothing Then
            TryCast(e.Entity, PayrollEmpHR.EMP_TAX_FILING_STATUS).EMP_PAY_INFO_ID = hfEmpPayInfoID.Value

            Try
                con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
                cmd.Connection = con

                cmd.CommandText = String.Format(" SELECT " &
                                                         " tax_auth_id " &
                                                  " FROM " &
                                                         " tax_authorities " &
                                                 " WHERE " &
                                                         " tax_auth_code='FEDERAL' ")
                con.Open()
                TryCast(e.Entity, PayrollEmpHR.EMP_TAX_FILING_STATUS).TAX_AUTH_ID = cmd.ExecuteScalar()


            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try

            TryCast(e.Entity, PayrollEmpHR.EMP_TAX_FILING_STATUS).DEDUCTIONS = "0"
        End If
    End Sub

    Protected Sub edsTaxFiling_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTaxFiling.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        If hfEmpPayInfoID.Value <> "" Then
            e.DataSource.Where += "it.EMP_PAY_INFO_ID= " + hfEmpPayInfoID.Value
        Else
            e.DataSource.Where += "it.EMP_PAY_INFO_ID=0"
        End If
    End Sub

    Protected Sub rtsEmpPayroll_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsEmpPayroll.TabClick
        If rtsEmpPayroll.SelectedTab.Text = "Payroll" Then
            rgPayroll.Rebind()
        ElseIf rtsEmpPayroll.SelectedTab.Text = "Rates" Then
            rgRate.Rebind()
            rgBaseRateHistory.Rebind()
            rgUnitRate.Rebind()
        ElseIf rtsEmpPayroll.SelectedTab.Text = "Earnings" Then
            rgEarnings.Rebind()
        ElseIf rtsEmpPayroll.SelectedTab.Text = "Deductions" Then
            rgDeduction.Rebind()
        ElseIf rtsEmpPayroll.SelectedTab.Text = "Fed Filing" Then
            rdfTaxFiling.Rebind()
        ElseIf rtsEmpPayroll.SelectedTab.Text = "State/ Local" Then
            rgState.Rebind()
        ElseIf rtsEmpPayroll.SelectedTab.Text = "Leave" Then
            rgLeave.Rebind()
        ElseIf rtsEmpPayroll.SelectedTab.Text = "Deposit" Then
            rgDeposit.Rebind()
        End If
    End Sub

    Protected Sub edsState_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsState.Inserted
        If e.Exception Is Nothing Then
            l_State = TryCast(e.Entity, AdminPayrollModel.EMP_STATE_LOCAL_PARAMS).EMP_STATE_LOC_PRM_ID
        End If
    End Sub

    Protected Sub edsState_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsState.Inserting
        If e.Exception Is Nothing Then
            'If hfParamValID.Value <> "" Then
            '    TryCast(e.Entity, AdminPayrollModel.EMP_STATE_LOCAL_PARAMS).STATE_PARAM_VALUE_ID = hfParamValID.Value
            'End If

            'If hfParamID.Value <> "" Then
            '    TryCast(e.Entity, AdminPayrollModel.EMP_STATE_LOCAL_PARAMS).STATE_PARAM_ID = hfParamID.Value
            'End If

            'If hfParamName.Value <> "" Then
            '    TryCast(e.Entity, AdminPayrollModel.EMP_STATE_LOCAL_PARAMS).PARAM_NAME = hfParamName.Value
            'End If
            If hfEmpPayInfoID.Value <> "" Then
                TryCast(e.Entity, AdminPayrollModel.EMP_STATE_LOCAL_PARAMS).EMP_PAY_INFO_ID = hfEmpPayInfoID.Value
            End If
        End If

        'Try
        '    con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        '    cmd.Connection = con

        '    cmd.CommandText = String.Format(" SELECT " & _
        '                                             " emp_pay_info_id " & _
        '                                      " FROM " & _
        '                                             " emp_payroll_info " & _
        '                                     " WHERE " & _
        '                                             " grp_ins_id= " & hfGrpInsID.Value)
        '    con.Open()
        '    TryCast(e.Entity, AdminPayrollModel.EMP_STATE_LOCAL_PARAMS).EMP_PAY_INFO_ID = cmd.ExecuteScalar()

        'Catch ex As Exception
        '    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        'Finally
        '    cmd.Dispose()
        '    con.Close()
        'End Try



    End Sub

    Protected Sub edsState_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsState.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        If rgState.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connStr.GenerateWhereClause(rgState, e.DataSource.Where).ToUpper
        End If

        If hfEmpPayInfoID.Value <> "" Then
            e.DataSource.Where += "it.EMP_PAY_INFO_ID= " + hfEmpPayInfoID.Value
        Else
            e.DataSource.Where += "it.EMP_PAY_INFO_ID=0"
        End If
    End Sub

    Protected Sub rgState_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgState.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_State = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EMP_STATE_LOC_PRM_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_State = ""
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgState)
            rgState.AllowFilteringByColumn = False
            rgState.Rebind()
            hfParamID.Value = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgState.AllowFilteringByColumn = True
            ClearFilterExpression(rgState)
            rgState.Rebind()
            TryCast(rgState.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgState.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgState.AllowFilteringByColumn = False
            rgState.Rebind()
            TryCast(rgState.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgState.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgState)
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            sender.ClientSettings.Selecting.AllowRowSelect = False
        Else
            sender.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Then
            hfParamID.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("STATE_PARAM_ID").ToString
        End If

        If e.CommandName = "Update" Then
            If TryCast(e.Item.FindControl("rcbParamValue"), RadComboBox).SelectedValue <> Nothing Then
                edsState.UpdateParameters("STATE_PARAM_VALUE_ID").DefaultValue = TryCast(e.Item.FindControl("rcbParamValue"), RadComboBox).SelectedValue
            Else
                edsState.UpdateParameters("STATE_PARAM_VALUE_ID").DefaultValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("STATE_PARAM_VALUE_ID").ToString
            End If
        End If

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
            If TypeOf Col Is GridBoundColumn Then
                Dim Clmn As GridBoundColumn = TryCast(Col, GridBoundColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function ParamValue(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("state_param_id") <> "" Then


            query = " SELECT " &
                            " spv.state_param_value_id " &
                            " , spv.state_param_value_desc " &
                            " , spv.state_param_value " &
                    " FROM " &
                            " state_param_values_view	spv	 " &
                    "  WHERE " &
                            " state_param_id= '" & context("state_param_id") & " ' "



            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daBenCls As New OracleDataAdapter(cmd)
            Dim dtBenCls As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daBenCls.Fill(dtBenCls)
                For Each dtRow As DataRow In dtBenCls.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("state_param_value_id").ToString()
                    itemData.Text = dtRow("state_param_value_desc").ToString()
                    itemData.Attributes("state_param_value_desc") = dtRow("state_param_value_desc").ToString()
                    itemData.Attributes("state_param_value") = dtRow("state_param_value").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtBenCls.Dispose()
                daBenCls.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroupsEmpPayrollInfo(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        Dim EnterKeyCond As String = ""
        Dim matchStr As String = ""

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)
        If context("matchStr").ToString <> "" Then


            query = " SELECT " &
                            "   g.grp_id " &
                            " , g.grp_num " &
                            " , g.name " &
                    " FROM " &
                            " groups	g	 " &
                    "  WHERE " &
                     EnterKeyCond &
                            " AND EXISTS (SELECT 1 FROM client_payroll_info WHERE grp_id = g.grp_id) " &
                    " ORDER BY " &
                            " g.grp_num "



            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daBenCls As New OracleDataAdapter(cmd)
            Dim dtBenCls As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daBenCls.Fill(dtBenCls)
                For Each dtRow As DataRow In dtBenCls.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtBenCls.Dispose()
                daBenCls.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub rgState_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgState.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgState.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgState.EditIndexes.Count > 0 Or rgState.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("StateEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("StateDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit State/ Local: " + DataBinder.Eval(e.Item.DataItem, "STATE_LOCAL_PARAMETERS.TAX_AUTHORITIES.TAX_AUTH_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add State/ Local"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If


            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgState.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item("STATE_LOCAL_PARAMETERS.DESCRIPTION").FindControl("rcbParameter"), RadComboBox).Focus()
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 703
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 704
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgState.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item("STATE_PARAM_VALUES.DESCRIPTION").FindControl("rcbParamValue"), RadComboBox).Focus()
                    TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 703
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 704
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgState_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgState.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgState_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgState.ItemInserted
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

    Protected Sub rgState_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgState.ItemUpdated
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

    '' Modified By Vignesh Babu.S.S on 03-30-2017 for view only
    Protected Sub rgState_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgState.PreRender

        If (hfMakeReadOnlyPage.Value = "True") Then
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton"), ImageButton).Visible = False
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).Text = "State/ Local"
            rgState.MasterTableView.Columns.FindByUniqueName("StateEditColumn").Visible = False
            rgState.MasterTableView.Columns.FindByUniqueName("StateDeleteColumn").Visible = False
        End If

        If l_State = "" Then
            If rgState.MasterTableView.Items.Count <> 0 And rgState.MasterTableView.IsItemInserted <> True Then
                If rgState.SelectedIndexes.Count = 0 And rgState.EditIndexes.Count = 0 Then
                    rgState.SelectedIndexes.Add(0)
                    rgState.MasterTableView.Items(0).Selected = True
                    rgState.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgState.MasterTableView.FindItemByKeyValue("EMP_STATE_LOC_PRM_ID", Convert.ToInt32(l_State)) IsNot Nothing Then
                rgState.MasterTableView.FindItemByKeyValue("EMP_STATE_LOC_PRM_ID", Convert.ToInt32(l_State)).Selected = True
            End If
        End If

        If rgState.EditIndexes.Count = 1 Or rgState.MasterTableView.IsItemInserted Then
            rgState.ClientSettings.Selecting.AllowRowSelect = False
            rgState.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgState.ClientSettings.Selecting.AllowRowSelect = True
            'rgState.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgState.AllowFilteringByColumn Then
                TryCast(rgState.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgState.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgState.AllowFilteringByColumn Then
                TryCast(rgState.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgState.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgState.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsState_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsState.Updated
        If e.Exception Is Nothing Then
            l_State = TryCast(e.Entity, AdminPayrollModel.EMP_STATE_LOCAL_PARAMS).EMP_STATE_LOC_PRM_ID
        End If
    End Sub

    Protected Sub rgLeave_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgLeave.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_LeaveAccrual = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("LEAVE_ACCRUAL_ID").ToString
            End If
        End If

        If e.CommandName = "RowClick" Then
            rgLeaveTransactions.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChanges.Value = "yes"
            sender.ClientSettings.Selecting.AllowRowSelect = False
            sender.ClientSettings.EnablePostBackOnRowClick = False
        Else
            sender.ClientSettings.Selecting.AllowRowSelect = True
            sender.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_LeaveAccrual = ""
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgLeave)
            rgLeave.AllowFilteringByColumn = False
            rgLeave.Rebind()
        End If



        If e.CommandName = "ShowFilter" Then
            rgLeave.AllowFilteringByColumn = True
            ClearFilterExpression(rgLeave)
            rgLeave.Rebind()
            TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilters"), LinkButton).Text = "HideFilter"
            TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilters"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgLeave.AllowFilteringByColumn = False
            rgLeave.Rebind()
            TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilters"), LinkButton).Text = "ShowFilter"
            TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilters"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgLeave)
        End If



    End Sub

    Protected Sub rgLeave_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgLeave.ItemDataBound
        If TypeOf e.Item Is GridDataInsertItem Then
            TryCast(e.Item.FindControl("lblOpnBalance"), Label).Text = 0.0
            TryCast(e.Item.FindControl("lblAccrBalance"), Label).Text = 0.0
            TryCast(e.Item.FindControl("lblAwarBalance"), Label).Text = 0.0
            TryCast(e.Item.FindControl("lblAvaBlnce"), Label).Text = 0.0
            TryCast(e.Item.FindControl("lblLiabAmount"), Label).Text = 0.0
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgLeave.EditIndexes.Count > 0 Or rgLeave.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("LeaveEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("LeaveDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButtons"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtns"), LinkButton)
                lnkinsBtn.Text = "Edit Leave: " + Format(Convert.ToDateTime(DataBinder.Eval(e.Item.DataItem, "EFFECTIVE_DATE")), "yyyy")
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilters"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilters"), LinkButton).Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataitem("LeaveDeleteColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Year - {0}?');", TryCast(dataitem.FindControl("lblEffectiveDate"), Label).Text)
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then

                DirectCast(cmditem.FindControl("AddNewRecordButtons"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtns"), LinkButton)
                lnkinsBtn.Text = "Add Leave"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilters"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilters"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgLeave.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rdpEffDate As RadDatePicker = TryCast(edititem("EFFECTIVE_DATE").FindControl("rdpEffDate"), RadDatePicker)
                rdpEffDate.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 1004
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 1005
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgLeave.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 1004
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 1005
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
        End If
    End Sub

    '' Modified By Vignesh Babu.S.S on 03-30-2017 for view only
    Protected Sub rgLeave_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgLeave.PreRender

        If (hfMakeReadOnlyPage.Value = "True") Then
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButtons"), ImageButton).Visible = False
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtns"), LinkButton).Text = "Leave"
            rgLeave.MasterTableView.Columns.FindByUniqueName("LeaveEditColumn").Visible = False
            rgLeave.MasterTableView.Columns.FindByUniqueName("LeaveDeleteColumn").Visible = False
        End If

        If l_LeaveAccrual = "" Then
            If rgLeave.MasterTableView.Items.Count <> 0 And rgLeave.SelectedIndexes.Count = 0 And rgLeave.EditIndexes.Count = 0 And Not rgLeave.MasterTableView.IsItemInserted Then
                rgLeave.SelectedIndexes.Add(0)
                rgLeave.MasterTableView.Items(0).Selected = True
                rgLeave.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgLeave.MasterTableView.FindItemByKeyValue("LEAVE_ACCRUAL_ID", Convert.ToInt32(l_LeaveAccrual)) IsNot Nothing Then
                rgLeave.MasterTableView.FindItemByKeyValue("LEAVE_ACCRUAL_ID", Convert.ToInt32(l_LeaveAccrual)).Selected = True
            End If
        End If

        If rgLeave.MasterTableView.IsItemInserted Or rgLeave.MasterTableView.Items.Count = 0 Then
            rgLeaveTransactions.Rebind()
        End If

        If rgLeave.EditIndexes.Count = 1 Or rgLeave.MasterTableView.IsItemInserted Then
            rgLeave.ClientSettings.Selecting.AllowRowSelect = False
            rgLeave.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgLeave.ClientSettings.Selecting.AllowRowSelect = True
            rgLeave.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgLeave.AllowFilteringByColumn Then
                TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilters"), LinkButton).Text = "Hide Filter"
                TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilters"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgLeave.AllowFilteringByColumn Then
                TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilters"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilters"), LinkButton).Text = "Show Filter"
                TryCast(rgLeave.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilters"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsLeave_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsLeave.Inserted
        If e.Exception Is Nothing Then
            l_LeaveAccrual = TryCast(e.Entity, AdminPayrollModel.LEAVE_ACCRUALS).LEAVE_ACCRUAL_ID
        End If
    End Sub

    Protected Sub edsLeave_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsLeave.Inserting
        If e.Exception Is Nothing Then
            TryCast(e.Entity, AdminPayrollModel.LEAVE_ACCRUALS).EMP_PAY_INFO_ID = hfEmpPayInfoID.Value
            TryCast(e.Entity, AdminPayrollModel.LEAVE_ACCRUALS).OPENING_BALANCE = "0"
            TryCast(e.Entity, AdminPayrollModel.LEAVE_ACCRUALS).ACCRUED_BALANCE = "0"
            TryCast(e.Entity, AdminPayrollModel.LEAVE_ACCRUALS).AWARDED_BALANCE = "0"
            TryCast(e.Entity, AdminPayrollModel.LEAVE_ACCRUALS).AVAILABLE_BALANCE = "0"
            TryCast(e.Entity, AdminPayrollModel.LEAVE_ACCRUALS).LIABILITY_AMOUNT = "0"
        End If
        'Try
        '    con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        '    cmd.Connection = con

        '    cmd.CommandText = String.Format(" SELECT " & _
        '                                             " emp_pay_info_id " & _
        '                                      " FROM " & _
        '                                             " emp_payroll_info " & _
        '                                     " WHERE " & _
        '                                             " grp_ins_id= " & hfGrpInsID.Value)
        '    con.Open()
        '    TryCast(e.Entity, AdminPayrollModel.LEAVE_ACCRUALS).EMP_PAY_INFO_ID = cmd.ExecuteScalar()
        'Catch ex As Exception
        '    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        'Finally
        '    cmd.Dispose()
        '    con.Close()
        'End Try

    End Sub

    Protected Sub edsLeave_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsLeave.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If e.DataSource.Where.Contains("it.EFFECTIVE_DATE") = True Then
                e.DataSource.Where = e.DataSource.Where.Replace("it.EFFECTIVE_DATE", "Year(it.EFFECTIVE_DATE)")
            End If
        End If

        If rgLeave.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connStr.GenerateWhereClause(rgLeave, e.DataSource.Where).ToUpper
        End If

        If hfEmpPayInfoID.Value <> "" Then
            e.DataSource.Where += "it.EMP_PAY_INFO_ID= " + hfEmpPayInfoID.Value
        Else
            e.DataSource.Where += "it.EMP_PAY_INFO_ID=0"
        End If
    End Sub

    Protected Sub edsState_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsState.Updating
        'If hfParamValID.Value <> "" Then
        '    TryCast(e.Entity, AdminPayrollModel.EMP_STATE_LOCAL_PARAMS).STATE_PARAM_VALUE_ID = hfParamValID.Value
        'End If

        'If hfParamID.Value <> "" Then
        '    TryCast(e.Entity, AdminPayrollModel.EMP_STATE_LOCAL_PARAMS).STATE_PARAM_ID = hfParamID.Value
        'End If

        'If hfParamName.Value <> "" Then
        '    TryCast(e.Entity, AdminPayrollModel.EMP_STATE_LOCAL_PARAMS).PARAM_NAME = hfParamName.Value
        'End If


    End Sub

    Protected Sub rgLeaveTransactions_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgLeaveTransactions.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_LeaveTransaction = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("LEAVE_ACCR_TXN_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_LeaveTransaction = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgLeaveTransactions.AllowFilteringByColumn = True
            ClearFilterExpression(rgLeaveTransactions)
            rgLeaveTransactions.Rebind()
            TryCast(rgLeaveTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgLeaveTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgLeaveTransactions.AllowFilteringByColumn = False
            rgLeaveTransactions.Rebind()
            TryCast(rgLeaveTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgLeaveTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgLeaveTransactions)
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChanges.Value = "yes"
            rgLeaveTransactions.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgLeaveTransactions.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgLeaveTransactions)
            rgLeaveTransactions.AllowFilteringByColumn = False
            rgLeaveTransactions.Rebind()
        End If


    End Sub

    Protected Sub rgLeaveTransactions_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgLeaveTransactions.ItemDataBound
        If TypeOf e.Item Is GridDataInsertItem Then
            'Default values PREV_OPEN_BALANCE, PREV_LIABILITY_AMOUNT, PREV_AWARDED_AMOUNT, PREV_ACCRUED_AMOUNT and TXN_TYPE
            TryCast(e.Item.FindControl("lblTxnType"), Label).Text = "MANUAL"
            TryCast(e.Item.FindControl("rntbOpeningBal"), RadNumericTextBox).Text = 0
            TryCast(e.Item.FindControl("rntbAccruedAmt"), RadNumericTextBox).Text = 0
            TryCast(e.Item.FindControl("rntbAwarAmt"), RadNumericTextBox).Text = 0
            TryCast(e.Item.FindControl("rntbliability"), RadNumericTextBox).Text = 0
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgLeaveTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgLeaveTransactions.EditIndexes.Count > 0 Or rgLeaveTransactions.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("LeaveTranEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("LeaveTranEditColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            rgLeaveTransactions.MasterTableView.Columns.FindByUniqueName("LeaveTranEditColumn").Visible = False
            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Transaction"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgLeaveTransactions.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbOpeningBal As RadNumericTextBox = TryCast(edititem("OPENING_BALANCE").FindControl("rntbOpeningBal"), RadNumericTextBox)
                rntbOpeningBal.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2006
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 2007
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                rgLeaveTransactions.MasterTableView.Columns.FindByUniqueName("LeaveTranEditColumn").Visible = True
            End If
        End If
    End Sub

    Protected Sub rgLeaveTransactions_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgLeaveTransactions.ItemInserted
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

    '' Modified By Vignesh Babu.S.S on 03-30-2017 for view only
    Protected Sub rgLeaveTransactions_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgLeaveTransactions.PreRender

        If (hfMakeReadOnlyPage.Value = "True") Then
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddButton"), ImageButton).Visible = False
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).Text = "Transaction"
            rgLeaveTransactions.MasterTableView.Columns.FindByUniqueName("LeaveTranEditColumn").Visible = False
        End If

        If l_LeaveTransaction = "" Then
            If rgLeaveTransactions.MasterTableView.Items.Count <> 0 And rgLeaveTransactions.MasterTableView.IsItemInserted <> True Then
                rgLeaveTransactions.Items(0).Selected = True
                rgLeaveTransactions.SelectedIndexes.Add(0)
                rgLeaveTransactions.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgLeaveTransactions.MasterTableView.FindItemByKeyValue("LEAVE_ACCR_TXN_ID", Convert.ToInt32(l_LeaveTransaction)) IsNot Nothing Then
                rgLeaveTransactions.MasterTableView.FindItemByKeyValue("LEAVE_ACCR_TXN_ID", Convert.ToInt32(l_LeaveTransaction)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgLeaveTransactions.AllowFilteringByColumn Then
                TryCast(rgLeaveTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgLeaveTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgLeaveTransactions.AllowFilteringByColumn Then
                TryCast(rgLeaveTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgLeaveTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgLeaveTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If


        If rgLeaveTransactions.EditIndexes.Count = 1 Or rgLeaveTransactions.MasterTableView.IsItemInserted Then
            rgLeaveTransactions.ClientSettings.Selecting.AllowRowSelect = False
            rgLeaveTransactions.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgLeaveTransactions.ClientSettings.Selecting.AllowRowSelect = True

        End If
    End Sub

    Protected Sub edsTransaction_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTransaction.Inserted
        If e.Exception Is Nothing Then
            l_LeaveTransaction = TryCast(e.Entity, PayWork.LEAVE_ACCRUAL_TXNS).LEAVE_ACCR_TXN_ID
        End If
    End Sub

    Protected Sub edsTransaction_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTransaction.Inserting
        If e.Exception Is Nothing Then
            TryCast(e.Entity, PayWork.LEAVE_ACCRUAL_TXNS).TXN_TYPE = "MANUAL"
            TryCast(e.Entity, PayWork.LEAVE_ACCRUAL_TXNS).PREV_OPEN_BALANCE = "0"
            TryCast(e.Entity, PayWork.LEAVE_ACCRUAL_TXNS).PREV_LIABILITY_AMOUNT = "0"
            TryCast(e.Entity, PayWork.LEAVE_ACCRUAL_TXNS).PREV_AWARDED_AMOUNT = "0"
            TryCast(e.Entity, PayWork.LEAVE_ACCRUAL_TXNS).PREV_ACCRUED_AMOUNT = "0"
        End If
    End Sub

    Protected Sub edsTransaction_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTransaction.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.LEAVE_ACCRUAL_ID=" & If(rgLeave.SelectedValue Is Nothing, "0", rgLeave.SelectedValue)

        If rgLeaveTransactions.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connStr.GenerateWhereClause(rgLeaveTransactions, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsTransaction_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTransaction.Updated
        If e.Exception Is Nothing Then
            l_LeaveTransaction = TryCast(e.Entity, PayWork.LEAVE_ACCRUAL_TXNS).LEAVE_ACCR_TXN_ID
        End If
    End Sub

    Protected Sub edsLeave_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsLeave.Updated
        If e.Exception Is Nothing Then
            l_LeaveAccrual = TryCast(e.Entity, AdminPayrollModel.LEAVE_ACCRUALS).LEAVE_ACCRUAL_ID
        End If
    End Sub

    Protected Sub btnAttch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnAttch.Click
        GRP_INS_ID = hfGrpInsID.Value
        'TryCast(ucAttachment.FindControl("rwAttachment"), RadWindow).VisibleOnPageLoad = True

    End Sub
    '' Added by Reshma.R on 11-15-2016 --------Start

    Protected Sub rgRate_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRate.ItemCommand
        If e.CommandName = "PerformInsert" Then
            edsRate.InsertParameters("CLI_RATE_SCH_ID").DefaultValue = TryCast(e.Item.FindControl("rcbHourlyRate"), RadComboBox).SelectedValue
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_EmpAdditionalRates = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EMP_ADD_RATE_ID").ToString
            End If
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgRate)
            rgRate.AllowFilteringByColumn = False
            rgRate.Rebind()
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_EmpAdditionalRates = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgRate.AllowFilteringByColumn = True
            ClearFilterExpression(rgRate)
            TryCast(rgRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgRate.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRate.AllowFilteringByColumn = False
            rgRate.Rebind()
            TryCast(rgRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgRate)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            sender.ClientSettings.Selecting.AllowRowSelect = False
        Else
            sender.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub
    Protected Sub rgRate_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgRate.ItemDataBound
        If TypeOf e.Item Is GridDataInsertItem Then
            TryCast(e.Item.FindControl("rntbAmount"), RadNumericTextBox).Text = 0
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgRate.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgRate.EditIndexes.Count > 0 Or rgRate.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("RateEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("RateDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Rate: " + DataBinder.Eval(e.Item.DataItem, "CLIENT_RATE_SCHEDULES.DESCRIPTION").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Rate"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If


            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRate.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item("CLIENT_RATE_SCHEDULES.DESCRIPTION").FindControl("rcbHourlyRate"), RadComboBox).Focus()
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 303
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 304
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRate.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item("AMOUNT").FindControl("rntbAmount"), RadNumericTextBox).Focus()
                    TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 303
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 304
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If
    End Sub
    Protected Sub rgRate_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRate.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    Protected Sub rgRate_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRate.ItemInserted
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

    Protected Sub rgRate_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRate.ItemUpdated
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

    '' Modified By Vignesh Babu.S.S on 03-30-2017 for view only
    Protected Sub rgRate_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgRate.PreRender

        If (hfMakeReadOnlyPage.Value = "True") Then
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton"), ImageButton).Visible = False
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).Text = "Rate"
            rgRate.MasterTableView.Columns.FindByUniqueName("RateEdit").Visible = False
            rgRate.MasterTableView.Columns.FindByUniqueName("RateDeleteColumn").Visible = False
        End If


        If l_EmpAdditionalRates = "" Then
            If rgRate.MasterTableView.Items.Count <> 0 And rgRate.MasterTableView.IsItemInserted <> True Then
                If rgRate.SelectedIndexes.Count = 0 And rgRate.EditIndexes.Count = 0 Then
                    rgRate.SelectedIndexes.Add(0)
                    rgRate.MasterTableView.Items(0).Selected = True
                    rgRate.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgRate.MasterTableView.FindItemByKeyValue("EMP_ADD_RATE_ID", Convert.ToInt32(l_EmpAdditionalRates)) IsNot Nothing Then
                rgRate.MasterTableView.FindItemByKeyValue("EMP_ADD_RATE_ID", Convert.ToInt32(l_EmpAdditionalRates)).Selected = True
            End If
        End If
        If rgRate.EditIndexes.Count = 1 Or rgRate.MasterTableView.IsItemInserted Then
            rgRate.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgRate.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgRate.AllowFilteringByColumn Then
                TryCast(rgRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgRate.AllowFilteringByColumn Then
                TryCast(rgRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsRate_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRate.Inserted
        If e.Exception Is Nothing Then
            l_EmpAdditionalRates = TryCast(e.Entity, PayrollEmpHR.EMP_ADDITIONAL_RATES).EMP_ADD_RATE_ID
        End If
    End Sub
    Protected Sub edsRate_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsRate.Inserting

        If e.Exception Is Nothing Then
            TryCast(e.Entity, PayrollEmpHR.EMP_ADDITIONAL_RATES).EMP_PAY_INFO_ID = hfEmpPayInfoID.Value
        End If
    End Sub
    Protected Sub edsRate_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRate.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        If rgRate.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connStr.GenerateWhereClause(rgRate, e.DataSource.Where).ToUpper
        End If

        If hfEmpPayInfoID.Value <> "" Then
            e.DataSource.Where += "it.EMP_PAY_INFO_ID= " + hfEmpPayInfoID.Value + " AND it.cli_rate_sch_id IS NOT NULL "
        Else
            e.DataSource.Where += "it.EMP_PAY_INFO_ID=0"
        End If
    End Sub

    Protected Sub edsRate_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRate.Updated
        If e.Exception Is Nothing Then
            l_EmpAdditionalRates = TryCast(e.Entity, PayrollEmpHR.EMP_ADDITIONAL_RATES).EMP_ADD_RATE_ID
        End If
    End Sub

    Protected Sub edsBaseRateHistory_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBaseRateHistory.Inserted
        If e.Exception Is Nothing Then
            l_BaseRateHistID = TryCast(e.Entity, PayrollEmpHR.PAYROLL_RATE_HISTORY).PAY_RATE_HISTORY_ID
        End If
    End Sub

    Protected Sub edsBaseRateHistory_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBaseRateHistory.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        If rgBaseRateHistory.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connStr.GenerateWhereClause(rgBaseRateHistory, e.DataSource.Where).ToUpper
        End If

        If hfEmpPayInfoID.Value <> "" Then
            e.DataSource.Where += "it.EMP_PAY_INFO_ID = " + hfEmpPayInfoID.Value
        Else
            e.DataSource.Where += "it.EMP_PAY_INFO_ID = 0"
        End If
    End Sub

    Protected Sub edsBaseRateHistory_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBaseRateHistory.Updated
        If e.Exception Is Nothing Then
            l_BaseRateHistID = TryCast(e.Entity, PayrollEmpHR.PAYROLL_RATE_HISTORY).PAY_RATE_HISTORY_ID
        End If
    End Sub

    Protected Sub rgUnitRate_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgUnitRate.ItemCommand
        If e.CommandName = "PerformInsert" Then
            edsUnitRate.InsertParameters("CLIENT_EARNING_ID").DefaultValue = TryCast(e.Item.FindControl("rcbUnitRate"), RadComboBox).SelectedValue
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_EmpAdditionalUnitRate = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EMP_ADD_RATE_ID").ToString
            End If
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgUnitRate)
            rgUnitRate.AllowFilteringByColumn = False
            rgUnitRate.Rebind()
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_EmpAdditionalUnitRate = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgUnitRate.AllowFilteringByColumn = True
            ClearFilterExpression(rgUnitRate)
            TryCast(rgUnitRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgUnitRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgUnitRate.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgUnitRate.AllowFilteringByColumn = False
            rgUnitRate.Rebind()
            TryCast(rgUnitRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgUnitRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgUnitRate)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            sender.ClientSettings.Selecting.AllowRowSelect = False
        Else
            sender.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub
    Protected Sub rgUnitRate_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgUnitRate.ItemDataBound
        If TypeOf e.Item Is GridDataInsertItem Then
            TryCast(e.Item.FindControl("rntbUnitRateAmount"), RadNumericTextBox).Text = 0
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgUnitRate.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgUnitRate.EditIndexes.Count > 0 Or rgUnitRate.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("UnitRatesEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("UnitRatesDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Unit Rate: " + DataBinder.Eval(e.Item.DataItem, "CLIENT_EARNINGS.EARNINGS.EARNING_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Unit Rate"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If


            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgUnitRate.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item("CLIENT_EARNINGS.EARNINGS.EARNING_CODE").FindControl("rcbUnitRate"), RadComboBox).Focus()
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 303
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 304
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgUnitRate.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item("AMOUNT").FindControl("rntbUnitRateAmount"), RadNumericTextBox).Focus()
                    TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 303
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 304
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If
    End Sub
    Protected Sub rgUnitRate_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgUnitRate.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    Protected Sub rgUnitRate_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgUnitRate.ItemInserted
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

    Protected Sub rgUnitRate_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgUnitRate.ItemUpdated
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

    '' Modified By Vignesh Babu.S.S on 03-30-2017 for view only
    Protected Sub rgUnitRate_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgUnitRate.PreRender

        If (hfMakeReadOnlyPage.Value = "True") Then
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton"), ImageButton).Visible = False
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).Text = "Unit Rate"
            rgUnitRate.MasterTableView.Columns.FindByUniqueName("UnitRatesEdit").Visible = False
            rgUnitRate.MasterTableView.Columns.FindByUniqueName("UnitRatesDeleteColumn").Visible = False
        End If

        If l_EmpAdditionalUnitRate = "" Then
            If rgUnitRate.MasterTableView.Items.Count <> 0 And rgUnitRate.MasterTableView.IsItemInserted <> True Then
                If rgUnitRate.SelectedIndexes.Count = 0 And rgUnitRate.EditIndexes.Count = 0 Then
                    rgUnitRate.SelectedIndexes.Add(0)
                    rgUnitRate.MasterTableView.Items(0).Selected = True
                    rgUnitRate.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgUnitRate.MasterTableView.FindItemByKeyValue("EMP_ADD_RATE_ID", Convert.ToInt32(l_EmpAdditionalUnitRate)) IsNot Nothing Then
                rgUnitRate.MasterTableView.FindItemByKeyValue("EMP_ADD_RATE_ID", Convert.ToInt32(l_EmpAdditionalUnitRate)).Selected = True
            End If
        End If
        If rgUnitRate.EditIndexes.Count = 1 Or rgUnitRate.MasterTableView.IsItemInserted Then
            rgUnitRate.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgUnitRate.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgUnitRate.AllowFilteringByColumn Then
                TryCast(rgUnitRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgUnitRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgUnitRate.AllowFilteringByColumn Then
                TryCast(rgUnitRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgUnitRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgUnitRate.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub
    Protected Sub edsUnitRate_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsUnitRate.Inserted
        If e.Exception Is Nothing Then
            l_EmpAdditionalUnitRate = TryCast(e.Entity, PayWork.EMP_ADDITIONAL_RATES).EMP_ADD_RATE_ID
        End If
    End Sub
    Protected Sub edsUnitRate_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsUnitRate.Inserting

        If e.Exception Is Nothing Then
            TryCast(e.Entity, PayWork.EMP_ADDITIONAL_RATES).EMP_PAY_INFO_ID = hfEmpPayInfoID.Value
        End If
    End Sub
    Protected Sub edsUnitRate_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsUnitRate.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        If rgUnitRate.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connStr.GenerateWhereClause(rgUnitRate, e.DataSource.Where).ToUpper
        End If

        If hfEmpPayInfoID.Value <> "" Then
            e.DataSource.Where += "it.EMP_PAY_INFO_ID= " + hfEmpPayInfoID.Value + " AND it.client_earning_id IS NOT NULL "
        Else
            e.DataSource.Where += "it.EMP_PAY_INFO_ID=0"
        End If
    End Sub

    Protected Sub edsUnitRate_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsUnitRate.Updated
        If e.Exception Is Nothing Then
            l_EmpAdditionalUnitRate = TryCast(e.Entity, PayWork.EMP_ADDITIONAL_RATES).EMP_ADD_RATE_ID
        End If
    End Sub

    Protected Sub rgBaseRateHistory_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBaseRateHistory.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_BaseRateHistID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PAY_RATE_HISTORY_ID").ToString
            End If
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgBaseRateHistory)
            rgBaseRateHistory.AllowFilteringByColumn = False
            rgBaseRateHistory.Rebind()
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_BaseRateHistID = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgBaseRateHistory.AllowFilteringByColumn = True
            ClearFilterExpression(rgBaseRateHistory)
            TryCast(rgBaseRateHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgBaseRateHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgBaseRateHistory.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBaseRateHistory.AllowFilteringByColumn = False
            ClearFilterExpression(rgBaseRateHistory)
            rgBaseRateHistory.Rebind()
            TryCast(rgBaseRateHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgBaseRateHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgBaseRateHistory)
        End If
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChanges.Value = "yes"
        End If
    End Sub

    Protected Sub rgBaseRateHistory_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBaseRateHistory.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgBaseRateHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgBaseRateHistory.EditIndexes.Count > 0 Or rgBaseRateHistory.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("RateHistoryEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("RateHistDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Rate History: " + DataBinder.Eval(e.Item.DataItem, "BASE_RATE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Rate History"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBaseRateHistory.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item("BASE_RATE").FindControl("rntbBaseRate"), RadNumericTextBox).Value = 0
                    TryCast(item("BASE_RATE").FindControl("rntbBaseRate"), RadNumericTextBox).Focus()
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 355
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 356
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBaseRateHistory.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item("BASE_RATE").FindControl("rntbBaseRate"), RadNumericTextBox).Focus()
                    TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 355
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 356
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgBaseRateHistory_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBaseRateHistory.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBaseRateHistory_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBaseRateHistory.ItemInserted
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

    Protected Sub rgBaseRateHistory_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBaseRateHistory.ItemUpdated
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

    '' Modified By Vignesh Babu.S.S on 03-30-2017 for view only
    Protected Sub rgBaseRateHistory_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBaseRateHistory.PreRender

        If (hfMakeReadOnlyPage.Value = "True") Then
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton"), ImageButton).Visible = False
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).Text = "Rate History"
            rgBaseRateHistory.MasterTableView.Columns.FindByUniqueName("RateHistoryEdit").Visible = False
            rgBaseRateHistory.MasterTableView.Columns.FindByUniqueName("RateHistDeleteColumn").Visible = False
        End If

        If l_BaseRateHistID = "" Then
            If rgBaseRateHistory.MasterTableView.Items.Count <> 0 And rgBaseRateHistory.MasterTableView.IsItemInserted <> True Then
                If rgBaseRateHistory.SelectedIndexes.Count = 0 And rgBaseRateHistory.EditIndexes.Count = 0 Then
                    rgBaseRateHistory.SelectedIndexes.Add(0)
                    rgBaseRateHistory.MasterTableView.Items(0).Selected = True
                    rgBaseRateHistory.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgBaseRateHistory.MasterTableView.FindItemByKeyValue("PAY_RATE_HISTORY_ID", Convert.ToInt32(l_BaseRateHistID)) IsNot Nothing Then
                rgBaseRateHistory.MasterTableView.FindItemByKeyValue("PAY_RATE_HISTORY_ID", Convert.ToInt32(l_BaseRateHistID)).Selected = True
            End If
        End If
        If rgBaseRateHistory.EditIndexes.Count = 1 Or rgBaseRateHistory.MasterTableView.IsItemInserted Then
            rgBaseRateHistory.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgBaseRateHistory.ClientSettings.Selecting.AllowRowSelect = True
        End If
        If rgBaseRateHistory.AllowFilteringByColumn Then
            TryCast(rgBaseRateHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBaseRateHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        End If
        If Not rgBaseRateHistory.AllowFilteringByColumn Then
            TryCast(rgBaseRateHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgBaseRateHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBaseRateHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
        End If

    End Sub
    '' --------End

    Protected Sub rgEarnings_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEarnings.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Earnings = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EMP_SCH_EARN_ID").ToString
            End If
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgEarnings)
            rgEarnings.AllowFilteringByColumn = False
            rgEarnings.Rebind()
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Earnings = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgEarnings.AllowFilteringByColumn = True
            ClearFilterExpression(rgEarnings)
            rgEarnings.Rebind()
            TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEarnings.AllowFilteringByColumn = False
            rgEarnings.Rebind()
            TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgEarnings)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            sender.ClientSettings.Selecting.AllowRowSelect = False
        Else
            sender.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgEarnings_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEarnings.ItemDataBound
        If TypeOf e.Item Is GridDataInsertItem Then
            TryCast(e.Item.FindControl("rntbUnits"), RadNumericTextBox).Text = 0
            TryCast(e.Item.FindControl("rntbAmount"), RadNumericTextBox).Text = 0
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgEarnings.EditIndexes.Count > 0 Or rgEarnings.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EarningsEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("EarningsDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Earning: " + DataBinder.Eval(e.Item.DataItem, "CLIENT_EARNINGS.EARNINGS.EARNING_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Earning"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If


            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEarnings.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item("CLIENT_EARNINGS.EARNINGS.EARNING_CODE").FindControl("rcbClientEarning"), RadComboBox).Focus()
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 10005
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 10006
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEarnings.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item("UNITS").FindControl("rntbUnits"), RadNumericTextBox).Focus()
                    TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 10005
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 10006
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If
    End Sub

    Protected Sub rgEarnings_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEarnings.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEarnings_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEarnings.ItemInserted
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

    Protected Sub rgEarnings_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEarnings.ItemUpdated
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

    '' Modified By Vignesh Babu.S.S on 03-30-2017 for view only
    Protected Sub rgEarnings_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEarnings.PreRender

        If (hfMakeReadOnlyPage.Value = "True") Then
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton"), ImageButton).Visible = False
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).Text = "Earning"
            rgEarnings.MasterTableView.Columns.FindByUniqueName("EarningsEdit").Visible = False
            rgEarnings.MasterTableView.Columns.FindByUniqueName("EarningsDeleteColumn").Visible = False
        End If


        If l_Earnings = "" Then
            If rgEarnings.MasterTableView.Items.Count <> 0 And rgEarnings.MasterTableView.IsItemInserted <> True Then
                If rgEarnings.SelectedIndexes.Count = 0 And rgEarnings.EditIndexes.Count = 0 Then
                    rgEarnings.SelectedIndexes.Add(0)
                    rgEarnings.MasterTableView.Items(0).Selected = True
                    rgEarnings.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgEarnings.MasterTableView.FindItemByKeyValue("EMP_SCH_EARN_ID", Convert.ToInt32(l_Earnings)) IsNot Nothing Then
                rgEarnings.MasterTableView.FindItemByKeyValue("EMP_SCH_EARN_ID", Convert.ToInt32(l_Earnings)).Selected = True
            End If
        End If

        If rgEarnings.EditIndexes.Count = 1 Or rgEarnings.MasterTableView.IsItemInserted Then
            rgEarnings.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgEarnings.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgEarnings.AllowFilteringByColumn Then
                TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgEarnings.AllowFilteringByColumn Then
                TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgEarnings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsEarnings_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEarnings.Inserted
        If e.Exception Is Nothing Then
            l_Earnings = TryCast(e.Entity, PayWork.EMP_SCH_EARNINGS).EMP_SCH_EARN_ID
        End If
    End Sub

    Protected Sub edsEarnings_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsEarnings.Inserting
        'Try
        '    con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        '    cmd.Connection = con

        '    cmd.CommandText = String.Format(" SELECT " & _
        '                                             " emp_pay_info_id " & _
        '                                      " FROM " & _
        '                                             " emp_payroll_info " & _
        '                                     " WHERE " & _
        '                                             " grp_ins_id= " & hfGrpInsID.Value)
        '    con.Open()
        '    TryCast(e.Entity, PayWork.EMP_SCH_EARNINGS).EMP_PAY_INFO_ID = cmd.ExecuteScalar()

        'Catch ex As Exception
        '    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        'Finally
        '    cmd.Dispose()
        '    con.Close()
        'End Try
        If e.Exception Is Nothing Then
            TryCast(e.Entity, PayWork.EMP_SCH_EARNINGS).EMP_PAY_INFO_ID = hfEmpPayInfoID.Value
        End If
    End Sub

    Protected Sub edsEarnings_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEarnings.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        If rgEarnings.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connStr.GenerateWhereClause(rgEarnings, e.DataSource.Where).ToUpper
        End If

        If hfEmpPayInfoID.Value <> "" Then
            e.DataSource.Where += "it.EMP_PAY_INFO_ID= " + hfEmpPayInfoID.Value
        Else
            e.DataSource.Where += "it.EMP_PAY_INFO_ID=0"
        End If
    End Sub

    Protected Sub edsEarnings_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEarnings.Updated
        If e.Exception Is Nothing Then
            l_Earnings = TryCast(e.Entity, PayWork.EMP_SCH_EARNINGS).EMP_SCH_EARN_ID
        End If
    End Sub

    Protected Sub rgDeduction_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDeduction.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Deductions = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EMP_SCH_DED_ID").ToString
            End If
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgDeduction)
            rgDeduction.AllowFilteringByColumn = False
            rgDeduction.Rebind()
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Deductions = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgDeduction.AllowFilteringByColumn = True
            ClearFilterExpression(rgDeduction)
            rgDeduction.Rebind()
            TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgDeduction.AllowFilteringByColumn = False
            rgDeduction.Rebind()
            TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgDeduction)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            sender.ClientSettings.Selecting.AllowRowSelect = False
        Else
            sender.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgDeduction_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgDeduction.ItemDataBound
        If TypeOf e.Item Is GridDataInsertItem Then
            TryCast(e.Item.FindControl("rntbAmount"), RadNumericTextBox).Text = 0
            TryCast(e.Item.FindControl("rntbERPercent"), RadNumericTextBox).Text = 0
            TryCast(e.Item.FindControl("rntbERAmt"), RadNumericTextBox).Text = 0
            TryCast(e.Item.FindControl("rntbGarMinWage"), RadNumericTextBox).Text = 0
            TryCast(e.Item.FindControl("rntbGarPriority"), RadNumericTextBox).Text = 0
            TryCast(e.Item.FindControl("rntbLimitAmt"), RadNumericTextBox).Text = 0
            TryCast(e.Item.FindControl("rntbErLimitAmt"), RadNumericTextBox).Text = 0
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgDeduction.EditIndexes.Count > 0 Or rgDeduction.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("DedcutionEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeductionDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Deduction: " + DataBinder.Eval(e.Item.DataItem, "CLIENT_DEDUCTIONS.DEDUCTIONS.DEDUCTION_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Deduction"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgDeduction.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CLIENT_DEDUCTIONS.DEDUCTIONS.DEDUCTION_CODE").FindControl("rcbClientDeduction"), RadComboBox).Focus()
                Dim rcbMatch As RadComboBox = TryCast(item("CLIENT_MATCH_HDRS.MATCH_CODE").FindControl("rcbMatch"), RadComboBox)
                rcbMatch.Items.Insert(0, New RadComboBoxItem("Select", String.Empty))
                Dim rcbEmpFreq As RadComboBox = TryCast(item("EARN_DED_FREQUENCIES.FRQ_CODE").FindControl("rcbEmpFreq"), RadComboBox)
                rcbEmpFreq.Items.Insert(0, New RadComboBoxItem("Select", String.Empty))
                Dim rcbErFreq As RadComboBox = TryCast(item("EARN_DED_FREQUENCIES1.FRQ_CODE").FindControl("rcbErFreq"), RadComboBox)
                rcbErFreq.Items.Insert(0, New RadComboBoxItem("Select", String.Empty))
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6015
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6016
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgDeduction.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbMatch As RadComboBox = TryCast(item("CLIENT_MATCH_HDRS.MATCH_CODE").FindControl("rcbMatch"), RadComboBox)
                rcbMatch.Items.Insert(0, New RadComboBoxItem("Select", String.Empty))
                Dim rcbEmpFreq As RadComboBox = TryCast(item("EARN_DED_FREQUENCIES.FRQ_CODE").FindControl("rcbEmpFreq"), RadComboBox)
                rcbEmpFreq.Items.Insert(0, New RadComboBoxItem("Select", String.Empty))
                Dim rcbErFreq As RadComboBox = TryCast(item("EARN_DED_FREQUENCIES1.FRQ_CODE").FindControl("rcbErFreq"), RadComboBox)
                rcbErFreq.Items.Insert(0, New RadComboBoxItem("Select", String.Empty))
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 6015
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6016
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If



    End Sub

    Protected Sub rgDeduction_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgDeduction.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgDeduction_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgDeduction.ItemInserted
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

    Protected Sub rgDeduction_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgDeduction.ItemUpdated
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

    '' Modified By Vignesh Babu.S.S on 03-30-2017 for view only
    Protected Sub rgDeduction_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDeduction.PreRender

        If (hfMakeReadOnlyPage.Value = "True") Then
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton"), ImageButton).Visible = False
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).Text = "Deduction"
            rgDeduction.MasterTableView.Columns.FindByUniqueName("DedcutionEdit").Visible = False
            rgDeduction.MasterTableView.Columns.FindByUniqueName("DeductionDeleteColumn").Visible = False
        End If

        If l_Deductions = "" Then
            If rgDeduction.MasterTableView.Items.Count <> 0 And rgDeduction.MasterTableView.IsItemInserted <> True Then
                If rgDeduction.SelectedIndexes.Count = 0 And rgDeduction.EditIndexes.Count = 0 Then
                    rgDeduction.SelectedIndexes.Add(0)
                    rgDeduction.MasterTableView.Items(0).Selected = True
                    rgDeduction.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgDeduction.MasterTableView.FindItemByKeyValue("EMP_SCH_DED_ID", Convert.ToInt32(l_Deductions)) IsNot Nothing Then
                rgDeduction.MasterTableView.FindItemByKeyValue("EMP_SCH_DED_ID", Convert.ToInt32(l_Deductions)).Selected = True
            End If
        End If

        If rgDeduction.EditIndexes.Count = 1 Or rgDeduction.MasterTableView.IsItemInserted Then
            rgDeduction.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgDeduction.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgDeduction.AllowFilteringByColumn Then
                TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgDeduction.AllowFilteringByColumn Then
                TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsDeduction_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDeduction.Inserted
        If e.Exception Is Nothing Then
            l_Deductions = TryCast(e.Entity, PayWork.EMP_SCH_DEDUCTIONS).EMP_SCH_DED_ID
        End If
    End Sub

    Protected Sub edsDeduction_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsDeduction.Inserting
        'Try
        '    con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        '    cmd.Connection = con

        '    cmd.CommandText = String.Format(" SELECT " & _
        '                                             " emp_pay_info_id " & _
        '                                      " FROM " & _
        '                                             " emp_payroll_info " & _
        '                                     " WHERE " & _
        '                                             " grp_ins_id= " & hfGrpInsID.Value)
        '    con.Open()
        '    TryCast(e.Entity, PayWork.EMP_SCH_DEDUCTIONS).EMP_PAY_INFO_ID = cmd.ExecuteScalar()

        'Catch ex As Exception
        '    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        'Finally
        '    cmd.Dispose()
        '    con.Close()
        'End Try
        If e.Exception Is Nothing Then
            TryCast(e.Entity, PayWork.EMP_SCH_DEDUCTIONS).EMP_PAY_INFO_ID = hfEmpPayInfoID.Value
        End If
    End Sub

    Protected Sub edsDeduction_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsDeduction.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        If rgDeduction.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connStr.GenerateWhereClause(rgDeduction, e.DataSource.Where).ToUpper
        End If

        If hfEmpPayInfoID.Value <> "" Then
            e.DataSource.Where += "it.EMP_PAY_INFO_ID= " + hfEmpPayInfoID.Value
        Else
            e.DataSource.Where += "it.EMP_PAY_INFO_ID=0"
        End If
    End Sub

    Protected Sub edsDeduction_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDeduction.Updated
        If e.Exception Is Nothing Then
            l_Deductions = TryCast(e.Entity, PayWork.EMP_SCH_DEDUCTIONS).EMP_SCH_DED_ID
        End If
    End Sub

    Protected Sub rgRecipient_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRecipient.ItemCommand
        'If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
        '    If e.Item.ItemIndex <> -1 Then
        '        l_Recipients = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PAY_REC_ID").ToString
        '    End If
        'End If

        'If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
        '    l_Recipients = ""
        'End If

        'If e.CommandName = "InitInsert" Then
        '    ClearFilterExpression(rgState)
        '    rgRecipient.AllowFilteringByColumn = False
        '    rgRecipient.Rebind()
        'End If

        'If e.CommandName = "ShowFilter" Then
        '    rgRecipient.AllowFilteringByColumn = True
        '    ClearFilterExpression(rgRecipient)
        '    rgRecipient.Rebind()
        '    TryCast(rgRecipient.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
        '    TryCast(rgRecipient.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        'ElseIf e.CommandName = "RemoveFilter" Then
        '    rgRecipient.AllowFilteringByColumn = False
        '    rgRecipient.Rebind()
        '    TryCast(rgRecipient.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
        '    TryCast(rgRecipient.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        'ElseIf e.CommandName = "ClearFilter" Then
        '    ClearFilterExpression(rgRecipient)
        'End If

        If e.CommandName = "ShowFilter" Then
            sender.AllowFilteringByColumn = True
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            sender.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            sender.AllowFilteringByColumn = False
            ClearFilterExpression(sender)
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
            sender.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(sender)
            sender.Rebind()
            sender.AllowFilteringByColumn = True
        End If

    End Sub

    'Protected Sub rgRecipient_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgRecipient.ItemDataBound
    '    If TypeOf e.Item Is GridDataItem Then
    '        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
    '        Dim cmditem As GridCommandItem = DirectCast(rgRecipient.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

    '        ''To hide edit and delete button  while editing
    '        If rgRecipient.EditIndexes.Count > 0 Or rgRecipient.MasterTableView.IsItemInserted Then
    '            Dim imgEdit As ImageButton = TryCast(dataitem("RecipientEdit").Controls(0), ImageButton)
    '            If Not e.Item.IsInEditMode Then
    '                imgEdit.Visible = False
    '                TryCast(dataitem("ReceipientDeleteColumn").Controls(0), ImageButton).Visible = False
    '            End If
    '        End If

    '        '' hide add button and show edited field
    '        If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
    '            DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
    '            Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
    '            lnkinsBtn.Text = "Edit Recipient: " + DataBinder.Eval(e.Item.DataItem, "PAYEE_SHORT_NAME").ToString
    '            lnkinsBtn.OnClientClick = "return false"
    '            lnkinsBtn.Style.Add("Cursor", "default")
    '            DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
    '            DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
    '        End If

    '        ''hide add button after clicking add new button
    '        If e.Item.OwnerTableView.IsItemInserted Then
    '            DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
    '            Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
    '            lnkinsBtn.Text = "Add Recipient"
    '            lnkinsBtn.OnClientClick = "return false"
    '            lnkinsBtn.Style.Add("Cursor", "default")
    '            DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
    '            DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
    '        End If


    '        If TypeOf e.Item Is GridDataItem Then
    '            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRecipient.MasterTableView.IsItemInserted Then
    '                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
    '                'TryCast(item("PAYEE_SHORT_NAME").FindControl("rtbShortName"), RadTextBox).Focus()
    '                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 70
    '                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 71
    '                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

    '            End If
    '        End If
    '        If TypeOf e.Item Is GridDataItem Then
    '            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRecipient.MasterTableView.IsItemInserted Then
    '                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
    '                'TryCast(item("PAYEE_SHORT_NAME").FindControl("rtbShortName"), RadTextBox).Focus()
    '                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 70
    '                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 71
    '                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    '            End If

    '        End If
    '    End If
    'End Sub

    'Protected Sub edsRecipients_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRecipients.Inserted
    '    If e.Exception Is Nothing Then
    '        l_Recipients = TryCast(e.Entity, PayWork.PAY_RECIPIENTS).PAY_REC_ID
    '    End If
    'End Sub

    Protected Sub edsRecipients_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsRecipients.Inserting
        'Try
        '    con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        '    cmd.Connection = con

        '    cmd.CommandText = String.Format(" SELECT " & _
        '                                             " emp_pay_info_id " & _
        '                                      " FROM " & _
        '                                             " emp_payroll_info " & _
        '                                     " WHERE " & _
        '                                             " grp_ins_id= " & hfGrpInsID.Value)
        '    con.Open()
        '    TryCast(e.Entity, PayWork.PAY_RECIPIENTS).EMP_PAY_INFO_ID = cmd.ExecuteScalar()
        '    TryCast(e.Entity, PayWork.PAY_RECIPIENTS).DISBURSE_METHOD = "CHECK"

        'Catch ex As Exception
        '    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        'Finally
        '    cmd.Dispose()
        '    con.Close()
        'End Try
        If e.Exception Is Nothing Then
            TryCast(e.Entity, PayWork.PAY_RECIPIENTS).EMP_PAY_INFO_ID = hfEmpPayInfoID.Value
            TryCast(e.Entity, PayWork.PAY_RECIPIENTS).DISBURSE_METHOD = "CHECK"
        End If
    End Sub

    Protected Sub edsRecipients_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRecipients.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        If rgRecipient.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connStr.GenerateWhereClause(rgRecipient, e.DataSource.Where).ToUpper
        End If

        If hfEmpPayInfoID.Value <> "" Then
            e.DataSource.Where += "it.EMP_PAY_INFO_ID= " + hfEmpPayInfoID.Value
        Else
            e.DataSource.Where += "it.EMP_PAY_INFO_ID=0"
        End If
    End Sub

    'Protected Sub edsRecipients_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRecipients.Updated
    '    If e.Exception Is Nothing Then
    '        l_Recipients = TryCast(e.Entity, PayWork.PAY_RECIPIENTS).PAY_REC_ID
    '    End If
    'End Sub

    Protected Sub rgRecipient_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgRecipient.PreRender
        'If l_Recipients = "" Then
        '    If rgRecipient.MasterTableView.Items.Count <> 0 And rgRecipient.MasterTableView.IsItemInserted <> True Then
        '        If rgRecipient.SelectedIndexes.Count = 0 And rgRecipient.EditIndexes.Count = 0 Then
        '            rgRecipient.SelectedIndexes.Add(0)
        '            rgRecipient.MasterTableView.Items(0).Selected = True
        '            rgRecipient.Items(0).FireCommandEvent("RowClick", "")
        '        End If
        '    End If
        'Else
        '    If rgRecipient.MasterTableView.FindItemByKeyValue("PAY_REC_ID", Convert.ToInt32(l_Recipients)) IsNot Nothing Then
        '        rgRecipient.MasterTableView.FindItemByKeyValue("PAY_REC_ID", Convert.ToInt32(l_Recipients)).Selected = True
        '    End If
        'End If

        'If rgRecipient.EditIndexes.Count = 1 Or rgRecipient.MasterTableView.IsItemInserted Then
        '    rgRecipient.ClientSettings.Selecting.AllowRowSelect = False
        '    rgRecipient.ClientSettings.EnablePostBackOnRowClick = False
        'Else
        '    rgRecipient.ClientSettings.Selecting.AllowRowSelect = True
        'End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgRecipient.AllowFilteringByColumn Then
                TryCast(rgRecipient.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgRecipient.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgRecipient.AllowFilteringByColumn Then
                TryCast(rgRecipient.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgRecipient.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgRecipient.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub btnReceipient_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnReceipient.Click
        rgRecipient.Rebind()
        rwRecipients.VisibleOnPageLoad = True

    End Sub

    Protected Sub edsGroupInsured_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGroupInsured.Inserted
        If e.Exception Is Nothing Then
            GRP_INS_ID = DirectCast(e.Entity, PayrollEmpHR.GROUP_INSURED).GRP_INS_ID
        End If
    End Sub

    Protected Sub edsGroupInsured_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsGroupInsured.Selecting

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgGroupInsured.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connStr.GenerateWhereClause(rgGroupInsured, e.DataSource.Where).ToUpper
            End If
        End If

        If hfPtyID.Value <> "" Then
            '' Jambu give the additional WHERE condition, shankari provided the query.
            ' e.DataSource.Where += "it.PTY_id=" + hfPtyID.Value + " AND it.COBRA_FLAG='N' AND EXISTS (SELECT 1 FROM emp_payroll_info AS epi WHERE epi.grp_ins_id = it.grp_ins_id)"
            e.DataSource.Where += "it.PTY_id=" + hfPtyID.Value + " AND it.COBRA_FLAG='N'"
        Else
            e.DataSource.Where += "it.PTY_id=0"
        End If

    End Sub

    Protected Sub edsAddresses_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAddresses.Inserted
        If e.Exception Is Nothing Then
            ADD_ID = DirectCast(e.Entity, ucAddressModel.ADDRESSES).ADD_ID
        End If
    End Sub

    Protected Sub edsAddresses_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsAddresses.Inserting

        If e.Exception Is Nothing Then
            Dim ADD_TYPE_ID As String = ""
            Try
                Dim Query As String = ""

                con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                Query = "SELECT " &
                                " ADD_TYPE_ID" &
                        " FROM  " &
                                " ADDRESS_TYPES " &
                        " WHERE " &
                                " ADD_TYPE_CODE ='STREET'"
                cmd = New OracleCommand(Query, con)
                ADD_TYPE_ID = cmd.ExecuteScalar().ToString
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try

            DirectCast(e.Entity, ucAddressModel.ADDRESSES).EFFECTIVE_DATE = String.Format(DateTime.Now().ToString("dd-MMM-yyyy"))
            If ADD_TYPE_ID <> "" Then
                DirectCast(e.Entity, ucAddressModel.ADDRESSES).ADD_TYPE_ID = ADD_TYPE_ID
            End If

        End If

    End Sub

    Protected Sub edsAddresses_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAddresses.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgAddress.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connStr.GenerateWhereClause(rgAddress, e.DataSource.Where).ToUpper
            End If
        End If

        If hfPtyID.Value <> "" Then
            e.DataSource.Where += "it.PTY_id=" + hfPtyID.Value
        Else
            e.DataSource.Where += "it.PTY_id=0"
        End If
    End Sub

    Protected Sub rgGroupInsured_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGroupInsured.ItemCommand
        If e.CommandName = "ShowFilter" Then
            sender.AllowFilteringByColumn = True
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            sender.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            sender.AllowFilteringByColumn = False
            ClearFilterExpression(sender)
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            sender.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(sender)
            sender.Rebind()
            sender.AllowFilteringByColumn = True
        End If


        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            sender.ClientSettings.Selecting.AllowRowSelect = True
            Dim cbPortal As CheckBox = DirectCast(e.Item.FindControl("cbPortal"), CheckBox)
            If e.CommandName = "PerformInsert" Then
                edsGroupInsured.InsertParameters("PORTAL_VIEW_FLAG").DefaultValue = IIf(cbPortal.Checked = True, "Y", "N")
            End If
            If e.CommandName = "Update" Then
                edsGroupInsured.UpdateParameters("PORTAL_VIEW_FLAG").DefaultValue = IIf(cbPortal.Checked = True, "Y", "N")
            End If

        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            sender.ClientSettings.Selecting.AllowRowSelect = False
            sender.ClientSettings.EnablePostBackOnRowClick = False
        Else
            sender.ClientSettings.Selecting.AllowRowSelect = True
            sender.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                GRP_INS_ID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GRP_INS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            GRP_INS_ID = ""
        End If
        If e.CommandName = "InitInsert" Then
            sender.AllowFilteringByColumn = False
            ClearFilterExpression(sender)
            sender.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Then
            Try

                con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                Dim Query As String = ""
                Query = "SELECT " &
                                " COUNT(*)" &
                        " FROM  " &
                                " PLAN_PARTICIPANTS" &
                        " WHERE " &
                                " GRP_INS_ID= " & e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GRP_INS_ID").ToString
                cmd = New OracleCommand(Query, con)
                hfPlanParticipantCnt.Value = cmd.ExecuteScalar().ToString
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        If e.CommandName = "RowClick" Then
            hfGrpInsID.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GRP_INS_ID").ToString


            ' Getting a EMP_PAY_INFO_ID and assign a value into a hfEmpPayInfoID for Attachment Context ID. '
            If hfGrpInsID.Value <> "" Then

                Try
                    con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
                    cmd.Connection = con

                    cmd.CommandText = String.Format(" SELECT " &
                                                             " emp_pay_info_id " &
                                                      " FROM " &
                                                             " emp_payroll_info " &
                                                     " WHERE " &
                                                             " grp_ins_id= " & hfGrpInsID.Value)
                    con.Open()
                    hfEmpPayInfoID.Value = cmd.ExecuteScalar()

                Catch ex As Exception
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try


                If hfEmpPayInfoID.Value <> "" Then
                    Try
                        con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
                        cmd.Connection = con

                        cmd.CommandText = String.Format(" SELECT " &
                                                                 " client_pay_info_id " &
                                                          " FROM " &
                                                                 " emp_payroll_info " &
                                                         " WHERE " &
                                                                 " grp_ins_id= " & hfGrpInsID.Value)
                        con.Open()
                        hfClientPayInfoId.Value = cmd.ExecuteScalar()

                    Catch ex As Exception
                        RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                    Finally
                        cmd.Dispose()
                        con.Close()
                    End Try
                End If

                'Try
                '    con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
                '    cmd.Connection = con
                '    Dim Query As String = String.Format(" SELECT " & _
                '                                             "  emp_pay_info_id  " & _
                '                                             " ,client_pay_info_id" & _                                                           
                '                                      " FROM " & _
                '                                             " emp_payroll_info " & _
                '                                     " WHERE " & _
                '                                             " grp_ins_id= " & hfGrpInsID.Value)
                '    con.Open()
                '    cmd = New OracleCommand(Query, con)
                '    drClaimssEntry = cmd.ExecuteReader
                '    If drClaimssEntry.HasRows Then
                '        drClaimssEntry.Read()
                '        hfEmpPayInfoID.Value = drClaimssEntry("emp_pay_info_id").ToString
                '        hfClientPayInfoId.Value = drClaimssEntry("client_pay_info_id").ToString
                '    End If
                'Catch ex As Exception
                '    If ex.Message IsNot Nothing Then
                '        RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                '    Else
                '        RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                '    End If
                'Finally
                '    drClaimssEntry.Dispose()
                '    drClaimssEntry.Close()
                '    cmd.Dispose()
                '    con.Close()
                'End Try


                Try
                    con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
                    cmd.Connection = con

                    cmd.CommandText = String.Format(" SELECT " &
                                                             " grp_id " &
                                                      " FROM " &
                                                             " group_insured " &
                                                     " WHERE " &
                                                             " grp_ins_id= " & hfGrpInsID.Value)
                    con.Open()
                    hfGrpID.Value = cmd.ExecuteScalar()

                Catch ex As Exception
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
            End If




            If rtsEmpPayroll.SelectedTab.Text = "Payroll" Then
                rgPayroll.Rebind()
            ElseIf rtsEmpPayroll.SelectedTab.Text = "Rates" Then
                rgRate.Rebind()
                rgBaseRateHistory.Rebind()
                rgUnitRate.Rebind()
            ElseIf rtsEmpPayroll.SelectedTab.Text = "Earnings" Then
                rgEarnings.Rebind()
            ElseIf rtsEmpPayroll.SelectedTab.Text = "Deductions" Then
                rgDeduction.Rebind()
            ElseIf rtsEmpPayroll.SelectedTab.Text = "Fed Filing" Then
                rdfTaxFiling.Rebind()
            ElseIf rtsEmpPayroll.SelectedTab.Text = "State/ Local" Then
                rgState.Rebind()
            ElseIf rtsEmpPayroll.SelectedTab.Text = "Leave" Then
                rgLeave.Rebind()
            ElseIf rtsEmpPayroll.SelectedTab.Text = "Deposit" Then
                rgDeposit.Rebind()
            End If
        End If



    End Sub


    Protected Sub rgGroupInsured_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgGroupInsured.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide edit and delete button while editing
            If sender.EditIndexes.Count > 0 Or sender.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If


            'hide edit and delete imagebutton while editing
            If sender.EditIndexes.Count > 0 Or sender.MasterTableView.IsItemInserted Then
                Dim imgEditCommand As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                Dim imgAttachments As ImageButton = DirectCast(dataitem.FindControl("imgAttachment"), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEditCommand.Visible = False
                    imgAttachments.Visible = False
                End If
            End If
            If TypeOf e.Item Is GridDataItem Then
                If e.Item.IsInEditMode Then
                    DirectCast(dataitem.FindControl("imgAttachment"), ImageButton).Visible = False
                End If
            End If
            Dim EmpPayInfoID As String = ""
            If DataBinder.Eval(e.Item.DataItem, "GRP_INS_ID").ToString <> "" Then
                Try
                    con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
                    cmd.Connection = con

                    cmd.CommandText = String.Format(" SELECT " &
                                                             " emp_pay_info_id " &
                                                      " FROM " &
                                                             " emp_payroll_info " &
                                                     " WHERE " &
                                                             " grp_ins_id= " & DataBinder.Eval(e.Item.DataItem, "GRP_INS_ID").ToString)
                    con.Open()
                    EmpPayInfoID = cmd.ExecuteScalar()
                Catch ex As Exception
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
            End If

            Dim imgAttachment As ImageButton = TryCast(e.Item.FindControl("imgAttachment"), ImageButton)
            imgAttachment.Attributes.Add("onclick", String.Format("javascript: return imgAttachement_OnClientClick('{0}','{1}','{2}');", e.Item.ItemIndex, EmpPayInfoID, DataBinder.Eval(e.Item.DataItem, "GRP_INS_ID").ToString))

            ''hide edit and delete button while editing
            If sender.EditIndexes.Count > 0 Or sender.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    ' TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linInsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linInsBtn.Text = "Edit Group Num: " + DataBinder.Eval(e.Item.DataItem, "GROUPS.GRP_NUM").ToString
                linInsBtn.OnClientClick = "return false"
                linInsBtn.Style.Add("Cursor", "default")

                If hfPlanParticipantCnt.Value <> "" And hfPlanParticipantCnt.Value <> "0" Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item.FindControl("rdpTerminationDate"), RadDatePicker).Enabled = False
                ElseIf hfPlanParticipantCnt.Value = "0" Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item.FindControl("rdpTerminationDate"), RadDatePicker).Enabled = True
                End If

            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linkinsBtn.Text = "Add Employment"
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("Cursor", "default")

            End If


            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And sender.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("GROUPS.GRP_NUM").FindControl("rcbGroup"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 505
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 506
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not sender.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ANNUAL_SALARY").FindControl("rtbAnnualSalary"), RadNumericTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 505
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 506
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub


    Protected Sub rgGroupInsured_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgGroupInsured.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
            End If
        End If
    End Sub

    Protected Sub rgGroupInsured_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgGroupInsured.ItemInserted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgGroupInsured_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgGroupInsured.ItemUpdated
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    '' Modified By Vignesh Babu.S.S on 03-30-2017 for view only
    Protected Sub rgGroupInsured_PreRender(sender As Object, e As System.EventArgs) Handles rgGroupInsured.PreRender

        If (hfMakeReadOnlyPage.Value = "True") Then
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton"), ImageButton).Visible = False
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).Text = "Employment"
            rgGroupInsured.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgGroupInsured.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
        End If

        If GRP_INS_ID = "" Then
            If sender.MasterTableView.Items.Count <> 0 And sender.MasterTableView.IsItemInserted <> True Then
                If sender.SelectedIndexes.Count = 0 And sender.EditIndexes.Count = 0 Then
                    sender.SelectedIndexes.Add(0)
                    sender.MasterTableView.Items(0).Selected = True
                    sender.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If sender.MasterTableView.FindItemByKeyValue("GRP_INS_ID", Convert.ToInt32(GRP_INS_ID)) IsNot Nothing Then
                sender.MasterTableView.FindItemByKeyValue("GRP_INS_ID", Convert.ToInt32(GRP_INS_ID)).Selected = True
                sender.MasterTableView.FindItemByKeyValue("GRP_INS_ID", Convert.ToInt32(GRP_INS_ID)).FireCommandEvent("RowClick", "")
            End If
        End If

        If sender.SelectedIndexes.Count = 0 Then
            hfGrpInsID.Value = ""
            hfEmpPayInfoID.Value = ""
            hfClientPayInfoId.Value = ""
            If rtsEmpPayroll.SelectedTab.Text = "Earnings" Then
                rgEarnings.Rebind()
            ElseIf rtsEmpPayroll.SelectedTab.Text = "Deductions" Then
                rgDeduction.Rebind()
            ElseIf rtsEmpPayroll.SelectedTab.Text = "Fed Filing" Then
                rdfTaxFiling.Rebind()
            ElseIf rtsEmpPayroll.SelectedTab.Text = "State/ Local" Then
                rgState.Rebind()
            ElseIf rtsEmpPayroll.SelectedTab.Text = "Leave" Then
                rgLeave.Rebind()
            End If
        End If


        If sender.AllowFilteringByColumn Then
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not sender.AllowFilteringByColumn Then
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgAddress_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAddress.ItemCommand
        If e.CommandName = "ShowFilter" Then
            sender.AllowFilteringByColumn = True
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            sender.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            sender.AllowFilteringByColumn = False
            ClearFilterExpression(sender)
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            sender.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(sender)
            sender.Rebind()
            sender.AllowFilteringByColumn = True
        End If


        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            sender.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            sender.ClientSettings.Selecting.AllowRowSelect = False
        Else
            sender.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                ADD_ID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADD_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ADD_ID = ""
        End If
        If e.CommandName = "InitInsert" Then
            sender.AllowFilteringByColumn = False
            ClearFilterExpression(sender)
            sender.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "RowClick" Then
            hfStateCode.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("STATE").ToString
        End If
    End Sub

    Protected Sub rgAddress_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgAddress.ItemDataBound
        If TypeOf e.Item Is GridDataInsertItem Then
            TryCast(e.Item.FindControl("rdpEffDate"), RadDatePicker).SelectedDate = Date.Today
        End If

        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide edit and delete button while editing
            If sender.EditIndexes.Count > 0 Or sender.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linInsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linInsBtn.Text = "Edit Address: " + DataBinder.Eval(e.Item.DataItem, "ADDRESS_1").ToString
                linInsBtn.OnClientClick = "return false"
                linInsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linkinsBtn.Text = "Add Address"
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("Cursor", "default")

            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And sender.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ADDRESS_1").FindControl("rtbAddress"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 509
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 510
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not sender.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ADDRESS_1").FindControl("rtbAddress"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 509
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 510
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgAddress_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAddress.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
            End If
        End If
    End Sub

    Protected Sub rgAddress_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAddress.ItemInserted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgAddress_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAddress.ItemUpdated
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    '' Modified By Vignesh Babu.S.S on 03-30-2017 for view only
    Protected Sub rgAddress_PreRender(sender As Object, e As System.EventArgs) Handles rgAddress.PreRender

        If (hfMakeReadOnlyPage.Value = "True") Then
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton"), ImageButton).Visible = False
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("InitInsertButton"), LinkButton).Text = "Address"
            rgAddress.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgAddress.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
        End If

        If ADD_ID = "" Then
            If sender.MasterTableView.Items.Count <> 0 And sender.MasterTableView.IsItemInserted <> True Then
                If sender.SelectedIndexes.Count = 0 And sender.EditIndexes.Count = 0 Then
                    sender.SelectedIndexes.Add(0)
                    sender.MasterTableView.Items(0).Selected = True
                    sender.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If sender.MasterTableView.FindItemByKeyValue("ADD_ID", Convert.ToInt32(ADD_ID)) IsNot Nothing Then
                sender.MasterTableView.FindItemByKeyValue("ADD_ID", Convert.ToInt32(ADD_ID)).Selected = True
                sender.MasterTableView.FindItemByKeyValue("ADD_ID", Convert.ToInt32(ADD_ID)).FireCommandEvent("RowClick", "")
            End If
        End If

        If sender.AllowFilteringByColumn Then
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not sender.AllowFilteringByColumn Then
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsGroupInsured_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGroupInsured.Updated
        If e.Exception Is Nothing Then
            GRP_INS_ID = DirectCast(e.Entity, PayrollEmpHR.GROUP_INSURED).GRP_INS_ID
        End If
    End Sub

    Protected Sub edsAddresses_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAddresses.Updated
        If e.Exception Is Nothing Then
            ADD_ID = DirectCast(e.Entity, ucAddressModel.ADDRESSES).ADD_ID
        End If
    End Sub

    Protected Sub rgPayroll_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPayroll.ItemCommand

        If e.CommandName = "Cancel" Or e.CommandName = "Update" Then
            sender.ClientSettings.Selecting.AllowRowSelect = True
            Dim cbOwnerFlag As CheckBox = DirectCast(e.Item.FindControl("cbOwnerFlag"), CheckBox)
            If e.CommandName = "Update" Then
                edsPayroll.UpdateParameters("OWNER_FLAG").DefaultValue = IIf(cbOwnerFlag.Checked = True, "Y", "N")
            End If
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Payroll = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EMP_PAY_INFO_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "Delete" Then
            l_Payroll = ""
        End If

        If e.CommandName = "Edit" Then
            hfSaveChanges.Value = "yes"
            rgPayroll.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPayroll.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgPayroll_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPayroll.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgDeduction.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgPayroll.EditIndexes.Count > 0 Or rgDeduction.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("PayrollEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Payroll: " + DataBinder.Eval(e.Item.DataItem, "FILING_STATUS_TYPE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPayroll.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("FILING_STATUS_TYPE").FindControl("rcbFiling"), RadComboBox).Focus()
            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 201
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 202
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    '' Modified By Vignesh Babu.S.S on 03-30-2017 for view only
    Protected Sub rgPayroll_PreRender(sender As Object, e As System.EventArgs) Handles rgPayroll.PreRender

        If (hfMakeReadOnlyPage.Value = "True") Then
            rgPayroll.MasterTableView.Columns.FindByUniqueName("PayrollEdit").Visible = False
        End If

        If l_Payroll = "" Then
            If rgPayroll.Items.Count > 0 And rgPayroll.EditIndexes.Count = 0 And Not rgPayroll.MasterTableView.IsItemInserted And rgPayroll.SelectedIndexes.Count = 0 Then
                If rgPayroll.SelectedIndexes.Count = 0 And rgPayroll.EditIndexes.Count = 0 Then
                    rgPayroll.SelectedIndexes.Add(0)
                    rgPayroll.MasterTableView.Items(0).Selected = True
                End If
            End If

        Else
            If rgPayroll.MasterTableView.FindItemByKeyValue("EMP_PAY_INFO_ID", Convert.ToInt32(l_Payroll)) IsNot Nothing Then
                rgPayroll.MasterTableView.FindItemByKeyValue("EMP_PAY_INFO_ID", Convert.ToInt32(l_Payroll)).Selected = True
            End If
        End If
    End Sub

    Protected Sub edsDeposit_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDeposit.Inserted
        If e.Exception Is Nothing Then
            l_Deposit = TryCast(e.Entity, PayWork.DIRECT_DEPOSITS).DIR_DEP_ID
        End If
    End Sub

    Protected Sub edsDeposit_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsDeposit.Inserting
        If e.Exception Is Nothing Then
            TryCast(e.Entity, PayWork.DIRECT_DEPOSITS).EMP_PAY_INFO_ID = hfEmpPayInfoID.Value
        End If
    End Sub
    Protected Sub edsDeposit_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsDeposit.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        If rgDeposit.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connStr.GenerateWhereClause(rgDeposit, e.DataSource.Where).ToUpper
        End If

        If hfEmpPayInfoID.Value <> "" Then
            e.DataSource.Where += "it.EMP_PAY_INFO_ID= " + hfEmpPayInfoID.Value
        Else
            e.DataSource.Where += "it.EMP_PAY_INFO_ID=0"
        End If
    End Sub

    Protected Sub edsDeposit_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDeposit.Updated
        If e.Exception Is Nothing Then
            l_Deposit = TryCast(e.Entity, PayWork.DIRECT_DEPOSITS).DIR_DEP_ID
        End If
    End Sub

    Protected Sub rgDeposit_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDeposit.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Deposit = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DIR_DEP_ID").ToString
            End If
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgDeposit)
            rgDeposit.AllowFilteringByColumn = False
            rgDeposit.Rebind()
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Deposit = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgDeposit.AllowFilteringByColumn = True
            ClearFilterExpression(rgDeposit)
            rgDeposit.Rebind()
            TryCast(rgDeposit.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilterDeposit"), LinkButton).Text = "HideFilter"
            TryCast(rgDeposit.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilterDeposit"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgDeposit.AllowFilteringByColumn = False
            rgDeposit.Rebind()
            TryCast(rgDeposit.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilterDeposit"), LinkButton).Text = "ShowFilter"
            TryCast(rgDeposit.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilterDeposit"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgDeposit)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            sender.ClientSettings.Selecting.AllowRowSelect = False
        Else
            sender.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgDeposit_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgDeposit.ItemDataBound
        If TypeOf e.Item Is GridDataInsertItem Then
            TryCast(e.Item.FindControl("rntbDistAmt"), RadNumericTextBox).Text = 0.0
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgDeposit.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            '' to hide edit and delete button while editing added by shabtha S (22-Feb-2017)
            If rgDeposit.EditIndexes.Count > 0 Or rgDeposit.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("DepositEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DepositDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If


            ''hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButtonDeposit"), ImageButton).Visible = False
                Dim lnkinsbutton As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtnDeposit"), LinkButton)
                lnkinsbutton.Text = "Edit Deposit: " + DataBinder.Eval(e.Item.DataItem, "ACCOUNT_TYPE").ToString
                lnkinsbutton.OnClientClick = "return false"
                lnkinsbutton.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilterDeposit"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilterDeposit"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgDeposit.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item.FindControl("rcbAccntType"), RadComboBox).Focus()
                    TryCast(item.FindControl("rntbDistSeq"), RadNumericTextBox).Value = "999"
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 408
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 409
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgDeposit.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 408
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 409
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keycode == 9) || (event.keycode == 38)) && (!event.shiftkey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgDeposit_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgDeposit.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgDeposit_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgDeposit.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgDeposit_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgDeposit.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    '' Modified By Vignesh Babu.S.S on 03-30-2017 for view only
    Protected Sub rgDeposit_PreRender(sender As Object, e As System.EventArgs) Handles rgDeposit.PreRender

        If (hfMakeReadOnlyPage.Value = "True") Then
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButtonDeposit"), ImageButton).Visible = False
            TryCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtnDeposit"), LinkButton).Text = "Deposit"
            rgDeposit.MasterTableView.Columns.FindByUniqueName("DepositEdit").Visible = False
            rgDeposit.MasterTableView.Columns.FindByUniqueName("DepositDeleteColumn").Visible = False
        End If

        If l_Deposit = "" Then
            If rgDeposit.MasterTableView.Items.Count <> 0 And rgDeposit.MasterTableView.IsItemInserted <> True Then
                If rgDeposit.SelectedIndexes.Count = 0 And rgDeposit.EditIndexes.Count = 0 Then
                    rgDeposit.SelectedIndexes.Add(0)
                    rgDeposit.MasterTableView.Items(0).Selected = True
                    rgDeposit.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgDeposit.MasterTableView.FindItemByKeyValue("DIR_DEP_ID", Convert.ToInt32(l_Deposit)) IsNot Nothing Then
                rgDeposit.MasterTableView.FindItemByKeyValue("DIR_DEP_ID", Convert.ToInt32(l_Deposit)).Selected = True
            End If
        End If

        If rgDeposit.EditIndexes.Count = 1 Or rgDeposit.MasterTableView.IsItemInserted Then
            rgDeposit.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgDeposit.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgDeposit.AllowFilteringByColumn Then
            TryCast(rgDeposit.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilterDeposit"), LinkButton).Text = "Hide Filter"
            TryCast(rgDeposit.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilterDeposit"), LinkButton).CommandName = "RemoveFilter"
            'TryCast(rgDeposit.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilterDeposit"), LinkButton).Visible = True
            'TryCast(rgDeposit.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilterDeposit"), LinkButton).CommandName = "CleaFilter"
        ElseIf Not rgDeposit.AllowFilteringByColumn Then
            TryCast(rgDeposit.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilterDeposit"), LinkButton).Text = "Show Filter"
            TryCast(rgDeposit.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilterDeposit"), LinkButton).Visible = False
        End If
    End Sub

    '' ---------------- PredecesssorWages tab  -  begin -----------------------------

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPredecessorWages(ByVal emppayid As String, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PredecessorWageInfo)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim PredecessorWageInfo As New PredecessorWageInfo
        Dim query As String = String.Empty
        Dim PredecessorWageInfoList As New System.Collections.Generic.List(Of PredecessorWageInfo)
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim whereCond As String = ""
        Dim l_sortExpression As String

        If HttpContext.Current.Session("username") Is Nothing Then
            PredecessorWageInfo = New PredecessorWageInfo
            PredecessorWageInfo.ErrMsg = "Session Expired"
            PredecessorWageInfoList.Add(PredecessorWageInfo)
            Return PredecessorWageInfoList
        End If

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY TAX_YEAR desc" & ""
        End If

        Try
            If emppayid <> "" Then
                query = " SELECT " &
                                                     " TAX_YEAR " &
                                                     " , WAGES " &
                                                     " , EE_FICA_TAX " &
                                                     " , ER_FICA_TAX " &
                                                     " , EE_MEDICARE_TAX " &
                                                     " , EE_MEDICARE2_TAX " &
                                                     " , EMP_PRED_WAGE_ID " &
                                       " FROM " &
                                                  " EMP_PREDECESSOR_WAGES " &
                                       "WHERE " &
                                                   " emp_pay_info_id = " & emppayid & l_filterExpression.ToUpper & l_sortExpression


                con.Open()
                cmd = New OracleCommand(query, con)
                da.SelectCommand = cmd
                da.Fill(ds)

                For Each dr As DataRow In ds.Tables(0).Rows
                    PredecessorWageInfo = New PredecessorWageInfo
                    PredecessorWageInfo.TAX_YEAR = dr("TAX_YEAR").ToString()
                    PredecessorWageInfo.WAGES = String.Format("{0:n2}", dr("WAGES"))
                    PredecessorWageInfo.EE_FICA_TAX = String.Format("{0:n2}", dr("EE_FICA_TAX"))
                    PredecessorWageInfo.ER_FICA_TAX = String.Format("{0:n2}", dr("ER_FICA_TAX"))
                    PredecessorWageInfo.EE_MEDICARE_TAX = String.Format("{0:n2}", dr("EE_MEDICARE_TAX"))
                    PredecessorWageInfo.EE_MEDICARE2_TAX = String.Format("{0:n2}", dr("EE_MEDICARE2_TAX"))
                    PredecessorWageInfo.EMP_PRED_WAGE_ID = dr("EMP_PRED_WAGE_ID").ToString()
                    PredecessorWageInfo.ErrMsg = "SUCCESS"
                    PredecessorWageInfoList.Add(PredecessorWageInfo)
                Next
            End If
        Catch ex As Exception
            PredecessorWageInfo = New PredecessorWageInfo
            PredecessorWageInfo.ErrMsg = ex.Message.Replace("""", "'")
            PredecessorWageInfoList.Add(PredecessorWageInfo)
        Finally
            ds.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PredecessorWageInfoList
    End Function

    Public Class PredecessorWageInfo
        Private _ErrMsg As String
        Private _TAX_YEAR As String
        Private _WAGES As String
        Private _EE_FICA_TAX As String
        Private _ER_FICA_TAX As String
        Private _EE_MEDICARE_TAX As String
        Private _EE_MEDICARE2_TAX As String
        Private _EMP_PRED_WAGE_ID As String

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
        Public Property TAX_YEAR As String
            Get
                Return Me._TAX_YEAR
            End Get
            Set(ByVal value As String)
                If Me._TAX_YEAR <> value Then
                    Me._TAX_YEAR = value
                End If
            End Set
        End Property
        Public Property WAGES As String
            Get
                Return Me._WAGES
            End Get
            Set(ByVal value As String)
                If Me._WAGES <> value Then
                    Me._WAGES = value
                End If
            End Set
        End Property
        Public Property EE_FICA_TAX As String
            Get
                Return Me._EE_FICA_TAX
            End Get
            Set(ByVal value As String)
                If Me._EE_FICA_TAX <> value Then
                    Me._EE_FICA_TAX = value
                End If
            End Set
        End Property
        Public Property ER_FICA_TAX As String
            Get
                Return Me._ER_FICA_TAX
            End Get
            Set(ByVal value As String)
                If Me._ER_FICA_TAX <> value Then
                    Me._ER_FICA_TAX = value
                End If
            End Set
        End Property
        Public Property EE_MEDICARE_TAX As String
            Get
                Return Me._EE_MEDICARE_TAX
            End Get
            Set(ByVal value As String)
                If Me._EE_MEDICARE_TAX <> value Then
                    Me._EE_MEDICARE_TAX = value
                End If
            End Set
        End Property
        Public Property EE_MEDICARE2_TAX As String
            Get
                Return Me._EE_MEDICARE2_TAX
            End Get
            Set(ByVal value As String)
                If Me._EE_MEDICARE2_TAX <> value Then
                    Me._EE_MEDICARE2_TAX = value
                End If
            End Set
        End Property
        Public Property EMP_PRED_WAGE_ID As String
            Get
                Return Me._EMP_PRED_WAGE_ID
            End Get
            Set(ByVal value As String)
                If Me._EMP_PRED_WAGE_ID <> value Then
                    Me._EMP_PRED_WAGE_ID = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function InsUpdPredecessorWages(ByVal emp_Pred_wageWagesXML As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection(l_constr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim InsUpdQuery As String = " DECLARE " &
                                            "   l_err_point NUMBER := 0 ;" &
                                            " BEGIN " &
                                                " FOR rec IN " &
                                                    " ( " &
                                                        " SELECT  " &
                                                            " TRIM(EXTRACTVALUE(VALUE(X), '/PRED_WAGES/EMP_PRED_WAGE_ID'))     		        EMP_PRED_WAGE_ID " &
                                                            " ,TRIM(EXTRACTVALUE(VALUE(X), '/PRED_WAGES/TAX_YEAR'))    	                    TAX_YEAR " &
                                                            " ,TRIM(EXTRACTVALUE(VALUE(X), '/PRED_WAGES/WAGES'))		                        WAGES " &
                                                            " ,TRIM(EXTRACTVALUE(VALUE(X), '/PRED_WAGES/EE_FICA_TAX'))		                EE_FICA_TAX " &
                                                            " ,TRIM(EXTRACTVALUE(VALUE(X), '/PRED_WAGES/ER_FICA_TAX'))    	                ER_FICA_TAX " &
                                                            " ,TRIM(EXTRACTVALUE(VALUE(X), '/PRED_WAGES/EE_MEDICARE_TAX')) 		            EE_MEDICARE_TAX " &
                                                            " ,TRIM(EXTRACTVALUE(VALUE(X), '/PRED_WAGES/EE_MEDICARE2_TAX')) 		            EE_MEDICARE2_TAX " &
                                                            " ,TRIM(EXTRACTVALUE(VALUE(X), '/PRED_WAGES/EMP_PAY_INFO_ID')) 		            EMP_PAY_INFO_ID " &
                                                            " ,TRIM(EXTRACTVALUE(VALUE(X), '/PRED_WAGES/rec_mode'))	        	                rec_mode " &
                                                        " FROM " &
                                                            " TABLE(XMLSEQUENCE(XMLTYPE(:P_pred_Wages_XML).extract('/EMP_PRED_WAGE/PRED_WAGES'))) X " &
                                                    " )  " &
                                                " LOOP " &
                                                    " l_err_point := 1 ;" &
                                                    " IF rec.rec_mode = 'INSERT' THEN " &
                                                            " INSERT INTO  " &
                                                                " emp_predecessor_Wages " &
                                                                    " ( " &
                                                                        " tax_year " &
                                                                        " , wages  " &
                                                                        " , ee_fica_tax	 " &
                                                                        " , er_fica_tax " &
                                                                        " , ee_medicare_tax " &
                                                                        " , ee_medicare2_tax " &
                                                                        " , emp_pay_info_id " &
                                                                    "   ) " &
                                                            "  VALUES ( " &
                                                                        "  rec.tax_year " &
                                                                        " , rec.wages  " &
                                                                        " , rec.ee_fica_tax  " &
                                                                        " , rec.er_fica_tax " &
                                                                        " , rec.ee_medicare_tax " &
                                                                        " , rec.ee_medicare2_tax " &
                                                                        " , rec.emp_pay_info_id " &
                                                                    " ) ; " &
                                                    " ELSIF rec.rec_mode = 'UPDATE' THEN " &
                                                            " l_err_point := 2 ; " &
                                                             " UPDATE " &
                                                                     " emp_predecessor_Wages	 " &
                                                             " SET " &
                                                                      " tax_year              = rec.tax_year  " &
                                                                      " , wages               = rec.wages " &
                                                                      " , ee_fica_tax         = rec.ee_fica_tax  " &
                                                                      " , er_fica_tax         = rec.er_fica_tax " &
                                                                      " , ee_medicare_tax     = rec.ee_medicare_tax " &
                                                                      " , ee_medicare2_tax    = rec.ee_medicare2_tax " &
                                                             " WHERE " &
                                                                      "   EMP_PRED_WAGE_ID = rec.EMP_PRED_WAGE_ID ; " &
                                                    " ELSIF rec.rec_mode = 'DELETE' THEN " &
                                                            " l_err_point := 3 ; " &
                                                            "   DELETE FROM emp_predecessor_Wages WHERE emp_pred_wage_id = rec.emp_pred_wage_id ; " &
                                                    " END IF ; " &
                                                " END LOOP ; " &
                                            " :P_MESSAGE := 'SUCCESS' ;  " &
                                        " EXCEPTION " &
                                            " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN SAVING EMP_PRED_WAGES - ' || SQLERRM ; " &
                                                " ROLLBACK ; " &
                                        " END ; "

            cmd = New OracleCommand(InsUpdQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_pred_Wages_XML", OracleType.Clob).Value = emp_Pred_wageWagesXML
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    Protected Sub rgProdecessorWage_PreRender(sender As Object, e As System.EventArgs) Handles rgProdecessorWage.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgProdecessorWage.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("AddNewRecordButtonPreWage"), ImageButton).Visible = False
            TryCast(cmdItem.FindControl("lnkAddBtnPreWages"), LinkButton).Text = "View Predecessor Wage"
            TryCast(cmdItem.FindControl("lnkAddBtnPreWages"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtnPreWages"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Style.Add("display", "none")
        End If

    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPayReportingLocation(ByVal context As String)
        Dim l_sqlconnstr As New ConnString
        Dim query As String
        Dim obj As New SelfCensusRepLocData()
        Dim list = New List(Of SelfCensusRepLocData)()

        If HttpContext.Current.Session("UserName") Is Nothing Then
            obj = New SelfCensusRepLocData()
            obj.description = "Session Expired"
            obj.pay_rep_loc_id = "0"
            list.Add(obj)
        End If

        query = " SELECT 																							                            " &
                "  	rl.rep_loc_id  			pay_rep_loc_id   															                            " &
                " 	, rl.rep_loc_code		rep_loc_code 															                            " &
                " 	, rl.parent_rep_loc_id	parent_rep_loc_id             											                            " &
                " 	, rl.description    		description           													                        " &
                " 	, LEVEL             		rep_loc_level															                        " &
                "   , DECODE(( SELECT COUNT (*) FROM reporting_locations WHERE parent_rep_loc_id = rl.rep_loc_id ) ,0,'N','Y')  parent_flag     " &
                " FROM 																								                            " &
                " 	reporting_locations 	rl 																		                            " &
                " WHERE 																							                            " &
                "	rl.grp_id = :P_GRP_ID																			                            " &
                "   AND rl.client_dept_flag = 'Y'                                                                                               " &
                " CONNECT BY PRIOR 																					                            " &
                " 	rl.rep_loc_id = rl.parent_rep_loc_id  															                            " &
                " START WITH 																						                            " &
                "	( rl.parent_rep_loc_id IS NULL AND rl.client_dept_flag =  'Y'  ) 	                                                        " &
                " ORDER BY 																							                            " &
                " 	rep_loc_level 																					                            " &
                "	,description													                                "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = context
        Dim daBenCls As New OracleDataAdapter(cmd)
        Dim dtBenCls As New DataTable()
        list = New List(Of SelfCensusRepLocData)()
        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daBenCls.Fill(dtBenCls)

            For Each dtRow As DataRow In dtBenCls.Rows
                obj = New SelfCensusRepLocData()
                obj.description = dtRow("description").ToString()
                obj.pay_rep_loc_id = dtRow("pay_rep_loc_id").ToString()
                obj.parent_rep_loc_id = dtRow("parent_rep_loc_id").ToString()
                obj.rep_loc_code = dtRow("rep_loc_code").ToString()
                list.Add(obj)
            Next

        Catch ex As Exception
            obj = New SelfCensusRepLocData()
            obj.description = "ERROR"
            obj.pay_rep_loc_id = "0"
            list.Add(obj)
        Finally
            dtBenCls.Dispose()
            daBenCls.Dispose()
            con.Close()
        End Try
        Return list.ToArray()
    End Function

    Public Class SelfCensusRepLocData
        Private _description As String
        Private _rep_loc_code As String
        Private _pay_rep_loc_id As String
        Private _parent_rep_loc_id As String
        Public Property description As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property
        Public Property rep_loc_code As String
            Get
                Return _rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
                End If
            End Set
        End Property
        Public Property pay_rep_loc_id As String
            Get
                Return _pay_rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._pay_rep_loc_id <> value Then
                    Me._pay_rep_loc_id = value
                End If
            End Set
        End Property
        Public Property parent_rep_loc_id As String
            Get
                Return _parent_rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._parent_rep_loc_id <> value Then
                    Me._parent_rep_loc_id = value
                End If
            End Set
        End Property
    End Class
    Protected Sub rddtPayReportingLocation_NodeDataBound(sender As Object, e As Telerik.Web.UI.DropDownTreeNodeDataBoundEventArguments)
        If e.DropDownTreeNode.Level = 0 Then
            e.DropDownTreeNode.Checkable = False
        End If
    End Sub
End Class
