'' Purpose : To add Payroll/PayrollClientInfo

''       Who                   When                What  
''   ----------             -----------           -------
''     Saranya.K           13-Nov-14               Intial
''
''================================================================================================================================
''Modification History:
''
''
'' Who              When            What
''--------        ---------         -------
''  Uma            31-Jul-15        Alignment Changes
''  Uma            07-Oct-15        Made Changes for loading usercontrol Ondemand
''  Uma            19-Oct-15        Made text box Changes height for ShiptoAddress & CheckHandling instruction textbox
''  Uma            02-Nov-15        Made changes for clear Pool
''  Uma            13-Nov-15        changes made for clearing & readonly Controls
''  Saranya        29-Feb-16        Revisit with new documentation
''  Saranya        21-Jul-16        To fix Import Format Combo box Problem
''  Saranya        29-Aug-16        To fix Payroll State Combo box Problem
''  Ramsekar.K     15-Sep-16        Added Link Style. Hold Reason and Exchange Data window Behaviors - Move Added.
''  Nandhinidevi   15-Dec-16        Change ucAttachment to ucClientAttachments user control.
''  Nandhinidevi   30-Mar-17        Added PSD code, NAICS code, Business Desc columns in Legal tab.
''  Sowndarya AN   10-Apr-17        Show ajax while loading report.
''  Renuga Devi G  12-Jan-18        Restricted entries in the MI field to a single alpha character
''  Monica B       28-Apr-19        Rdf to Trdx Conversion
''  Monica B       05-09-19         To Remove Password Button and Report options
''  Saranya A      25-Mar-2020      Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration 
''  Priyadharshini P  05-May-2022   Made changes in rcbPayrollGroups_DropDownClosed() for loading panel issue.
''==================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Partial Class Payroll_PayrollClientInfo
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim report As New wsBackStage
    Dim l_connstr As New ConnString
    Dim ucPayrollSchedules, ucPayrollGL, ucPayrollBank, ucPayrollSites, ucPayrollCosting, ucPayrollTax, ucPayrollShift, ucPayrollHours As System.Web.UI.UserControl
    Dim ucOptionalReporting, ucPayrollEarnings, ucPayrollDeduction, ucPayrollERMatch, ucPayrollLeave, ucPayrollTimeSheet As System.Web.UI.UserControl
    Dim ucPayrollBilling, ucPayrollReport, ucEarningSets, ucPayrollWorkComp, ucAltKeys As System.Web.UI.UserControl

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        edsACHMethods.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLegalGLModel")
        edsPayrollStates.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLegalGLModel")

        Dim rcbPayrollGroups As RadComboBox = TryCast(ucCbPayrollGroups.FindControl("rcbPayrollGroups"), RadComboBox)
        rcbPayrollGroups.OnClientSelectedIndexChanged = "rcbPayrollGroups_SelectedIndexChanged"
        TryCast(ucCbPayrollGroups.FindControl("hfPayCliInfo"), HiddenField).Value = "Y"
        rcbPayrollGroups.OnClientDropDownClosed = "rcbPayrollGroups_DropDownClosed"


        If hfGroupid.Value <> "0" Then
            Try
                con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                Dim query As String = "SELECT client_pay_info_id FROM client_payroll_info WHERE grp_id = " & hfGroupid.Value & " "
                cmd = New OracleCommand(query, con)
                hfPayrollid.Value = cmd.ExecuteScalar.ToString
            Catch ex As Exception
                cmd.Dispose()
                con.Close()
            Finally
                cmd.Dispose()
                con.Close()
            End Try

            hfRateSeq.Value = rntbRates.Text
            rcbGroup.Visible = False
            rcbGroup.SelectedValue = ""
            ucCbPayrollGroups.Visible = True
        Else
            hfRateSeq.Value = rntbRates.Text
            ucCbPayrollGroups.Visible = False
            rcbGroup.Visible = True
            rcbPayrollGroups.SelectedValue = ""
        End If

        If Request("Context") = "View" Then
            viewonly()
        End If

        If rtsPayrollClientInfo.SelectedIndex = 1 Then
            ucPayrollSchedules = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollSchedules.ascx"), Web.UI.UserControl)
            TryCast(ucPayrollSchedules.FindControl("hfPayInfoIdPayroll"), HiddenField).Value = hfPayrollid.Value
            divPayrollSchedule.Controls.Add(ucPayrollSchedules)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 2 Then
            ucPayrollGL = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollGL.ascx"), Web.UI.UserControl)
            TryCast(ucPayrollGL.FindControl("hfGrpIDGL"), HiddenField).Value = hfGroupid.Value
            TryCast(ucPayrollGL.FindControl("hfPayInfoIdGL"), HiddenField).Value = hfPayrollid.Value
            divPayrollGL.Controls.Add(ucPayrollGL)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 3 Then
            ucPayrollBank = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollBank.ascx"), Web.UI.UserControl)
            TryCast(ucPayrollBank.FindControl("hfGrpIDBank"), HiddenField).Value = hfGroupid.Value
            TryCast(ucPayrollBank.FindControl("hfPayInfoIdBank"), HiddenField).Value = hfPayrollid.Value
            divPayrollBank.Controls.Add(ucPayrollBank)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 4 Then
            ucPayrollSites = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollSites.ascx"), Web.UI.UserControl)
            TryCast(ucPayrollSites.FindControl("hfPayInfoIdSites"), HiddenField).Value = hfPayrollid.Value
            divPayrollSites.Controls.Add(ucPayrollSites)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 5 Then
            ucPayrollCosting = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollCosting.ascx"), Web.UI.UserControl)
            TryCast(ucPayrollCosting.FindControl("hfPayInfoIdCosting"), HiddenField).Value = hfPayrollid.Value
            divPayrollCosting.Controls.Add(ucPayrollCosting)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 6 Then
            ucPayrollTax = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollTax.ascx"), Web.UI.UserControl)
            TryCast(ucPayrollTax.FindControl("hfPayInfoIdTax"), HiddenField).Value = hfPayrollid.Value
            divPayrollTax.Controls.Add(ucPayrollTax)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 7 Then
            ucPayrollShift = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollShift.ascx"), Web.UI.UserControl)
            TryCast(ucPayrollShift.FindControl("hfPayInfoIdShift"), HiddenField).Value = hfPayrollid.Value
            divPayrollShift.Controls.Add(ucPayrollShift)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 8 Then
            ucPayrollHours = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollHours.ascx"), Web.UI.UserControl)
            TryCast(ucPayrollHours.FindControl("hfPayInfoIdHours"), HiddenField).Value = hfPayrollid.Value
            divPayrollHours.Controls.Add(ucPayrollHours)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 9 Then
            ucPayrollEarnings = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollEarnings.ascx"), Web.UI.UserControl)
            TryCast(ucPayrollEarnings.FindControl("hfPayInfoIdEarnings"), HiddenField).Value = hfPayrollid.Value
            divPayrollEarnings.Controls.Add(ucPayrollEarnings)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 10 Then
            ucPayrollDeduction = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollDeductions.ascx"), Web.UI.UserControl)
            TryCast(ucPayrollDeduction.FindControl("hfPayInfoIdDeduction"), HiddenField).Value = hfPayrollid.Value
            divPayrollDeduction.Controls.Add(ucPayrollDeduction)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 11 Then
            ucPayrollERMatch = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollERMatch.ascx"), Web.UI.UserControl)
            TryCast(ucPayrollERMatch.FindControl("hfPayInfoIdERMatch"), HiddenField).Value = hfPayrollid.Value
            divPayrollERMatch.Controls.Add(ucPayrollERMatch)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 12 Then
            ucPayrollLeave = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollLeave.ascx"), Web.UI.UserControl)
            TryCast(ucPayrollLeave.FindControl("hfPayInfoIdLeave"), HiddenField).Value = hfPayrollid.Value
            divPayrollLeave.Controls.Add(ucPayrollLeave)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 13 Then
            ucPayrollTimeSheet = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollTimeSheet.ascx"), Web.UI.UserControl)
            TryCast(ucPayrollTimeSheet.FindControl("hfPayInfoIdTimeSheet"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucPayrollTimeSheet.FindControl("hfClientID"), HiddenField).Value = hfPayrollid.Value
            divPayrollTimesheet.Controls.Add(ucPayrollTimeSheet)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 14 Then
            ucPayrollWorkComp = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollWorkComp.ascx"), Web.UI.UserControl)
            TryCast(ucPayrollWorkComp.FindControl("hfPayInfoIdWorkComp"), HiddenField).Value = hfPayrollid.Value
            divPayrollWorkComp.Controls.Add(ucPayrollWorkComp)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 15 Then
            ucPayrollBilling = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollBilling.ascx"), Web.UI.UserControl)
            TryCast(ucPayrollBilling.FindControl("hfPayInfoIdBilling"), HiddenField).Value = hfPayrollid.Value
            divPayrollBilling.Controls.Add(ucPayrollBilling)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 16 Then
            ucPayrollReport = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollReports.ascx"), Web.UI.UserControl)
            TryCast(ucPayrollReport.FindControl("hfPayInfoIdReports"), HiddenField).Value = hfPayrollid.Value
            divPayrollReport.Controls.Add(ucPayrollReport)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 17 Then
            ucEarningSets = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollEarningSet.ascx"), Web.UI.UserControl)
            TryCast(ucEarningSets.FindControl("hfPayInfoIdEarnSet"), HiddenField).Value = hfPayrollid.Value
            divEarningSets.Controls.Add(ucEarningSets)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 18 Then
            ucAltKeys = DirectCast(Page.LoadControl("~/Tools/ucAltKeys.ascx"), Web.UI.UserControl)
            TryCast(ucAltKeys.FindControl("hfAltKeyContextID"), HiddenField).Value = "CLIENT_PAY_INFO_ID"
            TryCast(ucAltKeys.FindControl("hfObjectType"), HiddenField).Value = "PAYROLL"
            TryCast(ucAltKeys.FindControl("hfAltKeyContextValue"), HiddenField).Value = hfPayrollid.Value
            divAltKeys.Controls.Add(ucAltKeys)

        ElseIf rtsPayrollClientInfo.SelectedIndex = 19 Then
            ucOptionalReporting = DirectCast(Page.LoadControl("~/Tools/Payroll/ucPayrollOptionalReporting.ascx"), Web.UI.UserControl)
            TryCast(ucOptionalReporting.FindControl("hfPayInfoIdOR"), HiddenField).Value = hfPayrollid.Value
            divOptionalReporting.Controls.Add(ucOptionalReporting)
        End If
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackstage.asmx"))
    End Sub

    Protected Sub clear()
        rtbBusinessExt.Text = ""
        rtbBusinessFax.Text = ""
        rtbBusinessPhone.Text = ""
        rtbCheckHandlingInstruction.Text = ""
        rtbClientID.Text = ""
        rtbContactEmail.Text = ""
        rtbContactFax.Text = ""
        rtbContactFirstName.Text = ""
        rtbContactLastName.Text = ""
        rtbContactMI.Text = ""
        rtbContactPhone.Text = ""
        rtbContactPhoneExt.Text = ""
        rtbContactTitle.Text = ""
        rtbCostCenterLabourLevelNum.Text = ""
        rtbDepartmentLabourLevelNum.Text = ""
        rtbFTPPassword.Text = ""
        rtbFTPSiteName.Text = ""
        rtbFTPUsername.Text = ""
        rtbHoldReason.Text = ""
        rtbLegalAddress1.Text = ""
        rtbLegalAddress2.Text = ""
        rtbLegalCity.Text = ""
        rtbLegalName.Text = ""
        rtbLegalZip.Text = ""
        rtbShipToAddress.Text = ""
        rtbShipToCheckEmail.Text = ""
        rtbShipToContactName.Text = ""
        rtbShipToContactPhone.Text = ""
        rtbSSOWebkey.Text = ""
        rtbStratusPassword.Text = ""
        rtbStratusUsername.Text = ""
        rtbWebKey.Text = ""
        rtbWebserviceKey.Text = ""
        rtbWorkLabourLevelNum.Text = ""
        rtbpsdcode.Text = ""
        rtbNaicsCode.Text = ""
        rtbBusinessCode.Text = ""
        hfPayrollid.Value = ""

        Dim rcbPayrollGroups As RadComboBox = TryCast(ucCbPayrollGroups.FindControl("rcbPayrollGroups"), RadComboBox)
        rcbPayrollGroups.Text = ""
        rcbGroup.Text = ""
        rcbService.ClearSelection()
        rcbAchThrough.ClearSelection()
        rcbAchMethod.ClearSelection()
        rcbAchThrough.ClearSelection()
        rcbGroup.ClearSelection()
        rcbPayrollStateID.ClearSelection()
        rcbService.ClearSelection()
        rcbTimeSheetImportFormat.ClearSelection()


        cbBlockDirectDeposit.Checked = False
        cbDataExchange.Checked = False
        cbEEOC.Checked = False
        cbHold.Checked = True
        cbIncludeDataInMTFlag.Checked = False
        cbManual.Checked = True
        cbPrintACH.Checked = False
        cbUseClientBankFlag.Checked = False

        rntbHoursYears.Text = 2080
        rntbRates.Text = 1
        hfRateSeq.Value = rntbRates.Text
    End Sub

    Protected Sub viewonly()
        imgSave.Visible = False
        imgbtnAdd.Visible = False
        imgCancel.Visible = False
        imgBtnDel.Visible = False
        hfView.Value = "View"
        imgbtnAdd.Enabled = False

        cbBlockDirectDeposit.Enabled = False
        cbDataExchange.Enabled = False
        cbEEOC.Enabled = False
        cbHold.Enabled = False
        cbIncludeDataInMTFlag.Enabled = False
        cbManual.Enabled = False
        cbPrintACH.Enabled = False
        cbUseClientBankFlag.Enabled = False


        rcbAchMethod.Enabled = False
        rcbAchThrough.Enabled = False
        rcbGroup.Enabled = False
        rcbPayrollStateID.Enabled = False
        rcbService.Enabled = False
        rcbTimeSheetImportFormat.Enabled = False

        rtbBusinessExt.ReadOnly = True
        rtbBusinessFax.ReadOnly = True
        rtbBusinessPhone.ReadOnly = True
        rtbCheckHandlingInstruction.ReadOnly = True
        rtbClientID.ReadOnly = True
        rtbContactEmail.ReadOnly = True
        rtbContactFax.ReadOnly = True
        rtbContactFirstName.ReadOnly = True
        rtbContactLastName.ReadOnly = True
        rtbContactMI.ReadOnly = True
        rtbContactPhone.ReadOnly = True
        rtbContactPhoneExt.ReadOnly = True
        rtbContactTitle.ReadOnly = True
        rtbCostCenterLabourLevelNum.ReadOnly = True
        rtbDepartmentLabourLevelNum.ReadOnly = True
        rtbFTPPassword.ReadOnly = True
        rtbFTPSiteName.ReadOnly = True
        rtbFTPUsername.ReadOnly = True
        rtbHoldReason.ReadOnly = True
        rtbLegalAddress1.ReadOnly = True
        rtbLegalAddress2.ReadOnly = True
        rtbLegalCity.ReadOnly = True
        rtbLegalName.ReadOnly = True
        rtbLegalZip.ReadOnly = True
        rtbShipToAddress.ReadOnly = True
        rtbShipToCheckEmail.ReadOnly = True
        rtbShipToContactName.ReadOnly = True
        rtbShipToContactPhone.ReadOnly = True
        rtbSSOWebkey.ReadOnly = True
        rtbStratusPassword.ReadOnly = True
        rtbStratusUsername.ReadOnly = True
        rtbWebKey.ReadOnly = True
        rtbWebserviceKey.ReadOnly = True
        rtbWorkLabourLevelNum.ReadOnly = True
        rtbpsdcode.ReadOnly = True
        rtbNaicsCode.ReadOnly = True
        rtbBusinessCode.ReadOnly = True

        rntbHoursYears.ReadOnly = True
        rntbRates.ReadOnly = True
    End Sub

    Protected Sub rtsPayrollClientInfo_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsPayrollClientInfo.TabClick

        If rtsPayrollClientInfo.SelectedIndex = 1 Then
            TryCast(ucPayrollSchedules.FindControl("hfPayInfoIdPayroll"), HiddenField).Value = hfPayrollid.Value
            TryCast(divPayrollSchedule.Controls(1).FindControl("rgPayroll"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 2 Then
            TryCast(ucPayrollGL.FindControl("hfGrpIDGL"), HiddenField).Value = hfGroupid.Value
            TryCast(ucPayrollGL.FindControl("hfPayInfoIdGL"), HiddenField).Value = hfPayrollid.Value
            TryCast(divPayrollGL.Controls(1).FindControl("rgGL"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 3 Then
            TryCast(ucPayrollBank.FindControl("hfGrpIDBank"), HiddenField).Value = hfGroupid.Value
            TryCast(ucPayrollBank.FindControl("hfPayInfoIdBank"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucPayrollBank.FindControl("rgBank"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 4 Then
            TryCast(ucPayrollSites.FindControl("hfPayInfoIdSites"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucPayrollSites.FindControl("rgSites"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 5 Then
            TryCast(ucPayrollCosting.FindControl("hfPayInfoIdCosting"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucPayrollCosting.FindControl("rgCostCenter"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 6 Then
            TryCast(ucPayrollTax.FindControl("hfPayInfoIdTax"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucPayrollTax.FindControl("rdfMasterTax"), RadDataForm).Rebind()
            TryCast(ucPayrollTax.FindControl("rgTax"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 7 Then
            TryCast(ucPayrollShift.FindControl("hfPayInfoIdShift"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucPayrollShift.FindControl("rgShift"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 8 Then
            TryCast(ucPayrollHours.FindControl("hfRates"), HiddenField).Value = rntbRates.Text.ToString
            TryCast(ucPayrollHours.FindControl("hfPayInfoIdHours"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucPayrollHours.FindControl("rgTimeCodes"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 9 Then
            TryCast(ucPayrollEarnings.FindControl("hfPayInfoIdEarnings"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucPayrollEarnings.FindControl("rgEarnings"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 10 Then
            TryCast(ucPayrollDeduction.FindControl("hfPayInfoIdDeduction"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucPayrollDeduction.FindControl("rgDeduction"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 11 Then
            TryCast(ucPayrollERMatch.FindControl("hfPayInfoIdERMatch"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucPayrollERMatch.FindControl("rgERMatch"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 12 Then
            TryCast(ucPayrollLeave.FindControl("hfPayInfoIdLeave"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucPayrollLeave.FindControl("rgLeave"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 13 Then
            TryCast(ucPayrollTimeSheet.FindControl("hfPayInfoIdTimeSheet"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucPayrollTimeSheet.FindControl("hfClientID"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucPayrollTimeSheet.FindControl("rdfTimeSheet"), RadDataForm).Rebind()
            TryCast(ucPayrollTimeSheet.FindControl("rgAllowedIPAddress"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 14 Then
            TryCast(ucPayrollWorkComp.FindControl("hfPayInfoIdWorkComp"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucPayrollWorkComp.FindControl("rgWorkComp"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 15 Then
            TryCast(ucPayrollBilling.FindControl("hfPayInfoIdBilling"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucPayrollBilling.FindControl("rgBilling"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 16 Then
            TryCast(ucPayrollReport.FindControl("hfPayInfoIdReports"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucPayrollReport.FindControl("rgReports"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 17 Then
            TryCast(ucEarningSets.FindControl("hfPayInfoIdEarnSet"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucEarningSets.FindControl("rgEarningSets"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 18 Then
            TryCast(ucAltKeys.FindControl("hfAltKeyContextID"), HiddenField).Value = "CLIENT_PAY_INFO_ID"
            TryCast(ucAltKeys.FindControl("hfObjectType"), HiddenField).Value = "PAYROLL"
            TryCast(ucAltKeys.FindControl("hfAltKeyContextValue"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucAltKeys.FindControl("rgAltKeys"), RadGrid).Rebind()

        ElseIf rtsPayrollClientInfo.SelectedIndex = 19 Then
            TryCast(ucOptionalReporting.FindControl("hfPayInfoIdOR"), HiddenField).Value = hfPayrollid.Value
            TryCast(ucOptionalReporting.FindControl("rgOptionalReporting"), RadGrid).Rebind()

        End If


    End Sub

    Protected Sub imgbtnFind_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        rcbGroup.Visible = False
    End Sub

    Protected Sub imgAdd_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        hfGroupid.Value = 0
        hfPayrollid.Value = ""
        Dim tabLegal As RadTab = rtsPayrollClientInfo.Tabs.FindTabByText("Legal")
        tabLegal.Selected = True
        tabLegal.PageView.Selected = True
        clear()
    End Sub

    Protected Sub imgCancel_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs) Handles imgCancel.Click
        imgbtnFind.Visible = True
        'ScriptManager.RegisterStartupScript(Me, Page.GetType, "Script", "ClearAll();", True)
        clear()
        ucCbPayrollGroups.Visible = True
        rcbGroup.Visible = False
        LoadClientPayrollInfo()
    End Sub

    Protected Sub btnClr_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnClr.Click
        Dim tabLegal As RadTab = rtsPayrollClientInfo.Tabs.FindTabByText("Legal")
        tabLegal.Selected = True
        tabLegal.PageView.Selected = True
        clear()
        ucCbPayrollGroups.Visible = True
        rcbGroup.Visible = False
    End Sub

    Protected Sub btnAddGrp_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnAddGrp.Click
        Dim tabLegal As RadTab = rtsPayrollClientInfo.Tabs.FindTabByText("Legal")
        tabLegal.Selected = True
        tabLegal.PageView.Selected = True
    End Sub

    Protected Sub btnRebindData_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRebindData.Click
        LoadClientPayrollInfo()
        Dim rcbPayrollGroups As RadComboBox = TryCast(ucCbPayrollGroups.FindControl("rcbPayrollGroups"), RadComboBox)
        rcbPayrollGroups.Focus()
        rcbGroup.Visible = False
        Dim tabLegal As RadTab = rtsPayrollClientInfo.Tabs.FindTabByText("Legal")
        tabLegal.Selected = True
        tabLegal.PageView.Selected = True
    End Sub

    Private Sub Insert_Update_Delete_ClientPayrollInfo(ByVal p_mode As String)
        Dim ErrMsg As New OracleParameter
        Dim l_ClientPayInfoID As New OracleParameter

        Try
            Dim grpid As String

            con.Open()
            cmd = New OracleCommand("backstage_pkg.mng_client_pay_info", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            l_ClientPayInfoID = New OracleParameter("P_CLIENT_PAY_INFO_ID", OracleType.Number, 10)
            l_ClientPayInfoID.Direction = ParameterDirection.InputOutput
            If p_mode.ToString = "INSERT" Then
                l_ClientPayInfoID.Value = DBNull.Value
                grpid = hfGroupid.Value
            Else
                l_ClientPayInfoID.Value = hfPayrollid.Value
                grpid = ""
            End If

            cmd.Parameters.Add(l_ClientPayInfoID)
            cmd.Parameters.Add("P_LEGAL_NAME", OracleType.VarChar).Value = rtbLegalName.Text
            cmd.Parameters.Add("P_LEGAL_ADDRESS1", OracleType.VarChar).Value = rtbLegalAddress1.Text
            cmd.Parameters.Add("P_LEGAL_ADDRESS2", OracleType.VarChar).Value = IIf(rtbLegalAddress2.Text = "", DBNull.Value, rtbLegalAddress2.Text)
            cmd.Parameters.Add("P_LEGAL_CITY", OracleType.VarChar).Value = rtbLegalCity.Text
            cmd.Parameters.Add("P_LEGAL_ZIP", OracleType.VarChar).Value = rtbLegalZip.Text
            cmd.Parameters.Add("P_BUSINESS_PHONE", OracleType.VarChar).Value = rtbBusinessPhone.Text
            cmd.Parameters.Add("P_BUSINESS_FAX", OracleType.VarChar).Value = IIf(rtbBusinessFax.Text = "", DBNull.Value, rtbBusinessFax.Text)
            cmd.Parameters.Add("P_CONTACT_FIRST_NAME", OracleType.VarChar).Value = rtbContactFirstName.Text
            cmd.Parameters.Add("P_CONTACT_MIDDLE_INITIAL", OracleType.VarChar).Value = IIf(rtbContactMI.Text = "", DBNull.Value, rtbContactMI.Text)

            cmd.Parameters.Add("P_CONTACT_LAST_NAME", OracleType.VarChar).Value = rtbContactLastName.Text
            cmd.Parameters.Add("P_CONTACT_TITLE", OracleType.VarChar).Value = IIf(rtbContactTitle.Text = "", DBNull.Value, rtbContactTitle.Text)
            cmd.Parameters.Add("P_CONTACT_PHONE", OracleType.VarChar).Value = IIf(rtbContactPhone.Text = "", DBNull.Value, rtbContactPhone.Text)
            cmd.Parameters.Add("P_CONTACT_FAX", OracleType.VarChar).Value = IIf(rtbContactFax.Text = "", DBNull.Value, rtbContactFax.Text)
            cmd.Parameters.Add("P_CONTACT_EMAIL", OracleType.VarChar).Value = IIf(rtbContactEmail.Text = "", DBNull.Value, rtbContactEmail.Text)
            cmd.Parameters.Add("P_PAYROLL_STATE_ID", OracleType.VarChar).Value = IIf(rcbPayrollStateID.SelectedValue = "", DBNull.Value, rcbPayrollStateID.SelectedValue)
            cmd.Parameters.Add("P_GRP_ID", OracleType.VarChar).Value = grpid
            cmd.Parameters.Add("P_SERVICE_TYPE", OracleType.VarChar).Value = IIf(rcbService.SelectedValue = "", DBNull.Value, rcbService.SelectedValue)
            cmd.Parameters.Add("P_NO_OF_RATES", OracleType.VarChar).Value = rntbRates.Text
            cmd.Parameters.Add("P_EEOC_INFO_REQUIRED", OracleType.VarChar).Value = IIf(cbEEOC.Checked, "Y", "N")

            cmd.Parameters.Add("P_WORK_HOURS_PER_YEAR", OracleType.VarChar).Value = rntbHoursYears.Text
            cmd.Parameters.Add("P_INCLUDE_DATA_IN_MT_FLAG", OracleType.VarChar).Value = IIf(cbIncludeDataInMTFlag.Checked, "Y", "N")
            cmd.Parameters.Add("P_CONTACT_PHONE_EXT", OracleType.VarChar).Value = IIf(rtbContactPhoneExt.Text = "", DBNull.Value, rtbContactPhoneExt.Text)
            cmd.Parameters.Add("P_BUSINESS_PHONE_EXT", OracleType.VarChar).Value = IIf(rtbBusinessExt.Text = "", DBNull.Value, rtbBusinessExt.Text)
            cmd.Parameters.Add("P_HOLD_CLIENT_PAYROLL_GEN_REQ", OracleType.VarChar).Value = IIf(cbHold.Checked, "Y", "N")
            cmd.Parameters.Add("P_MANUAL_EXAMINE_NEEDED", OracleType.VarChar).Value = IIf(cbManual.Checked, "Y", "N")
            cmd.Parameters.Add("P_PRINT_ACH_STUB_FLAG", OracleType.VarChar).Value = IIf(cbPrintACH.Checked, "Y", "N")
            cmd.Parameters.Add("P_CHECK_HANDLING_INSTRUCTION", OracleType.VarChar).Value = IIf(rtbCheckHandlingInstruction.Text = "", DBNull.Value, rtbCheckHandlingInstruction.Text)
            cmd.Parameters.Add("P_TIMESHEET_IMPORT_FORMAT", OracleType.VarChar).Value = IIf(rcbTimeSheetImportFormat.SelectedValue = "", DBNull.Value, rcbTimeSheetImportFormat.SelectedValue)
            cmd.Parameters.Add("P_SHIP_TO_ADDRESS", OracleType.VarChar).Value = IIf(rtbShipToAddress.Text = "", DBNull.Value, rtbShipToAddress.Text)

            cmd.Parameters.Add("P_SHIP_TO_CONTACT_NAME", OracleType.VarChar).Value = IIf(rtbShipToContactName.Text = "", DBNull.Value, rtbShipToContactName.Text)
            cmd.Parameters.Add("P_SHIP_TO_CONTACT_PHONE", OracleType.VarChar).Value = IIf(rtbShipToContactPhone.Text = "", DBNull.Value, rtbShipToContactPhone.Text)
            cmd.Parameters.Add("P_SHIP_TO_CONTACT_EMAIL", OracleType.VarChar).Value = IIf(rtbShipToCheckEmail.Text = "", DBNull.Value, rtbShipToCheckEmail.Text)
            cmd.Parameters.Add("P_ACH_THROUGH", OracleType.VarChar).Value = IIf(rcbAchThrough.SelectedValue = "", DBNull.Value, rcbAchThrough.SelectedValue)
            cmd.Parameters.Add("P_HOLD_REASON", OracleType.VarChar).Value = IIf(rtbHoldReason.Text = "", DBNull.Value, rtbHoldReason.Text)
            cmd.Parameters.Add("P_WEB_KEY", OracleType.VarChar).Value = IIf(rtbWebKey.Text = "", DBNull.Value, rtbWebKey.Text)
            cmd.Parameters.Add("P_NETTIME_DATA_EXCHG_FLAG", OracleType.VarChar).Value = IIf(cbDataExchange.Checked, "Y", "N")
            cmd.Parameters.Add("P_FTP_SITE_NAME", OracleType.VarChar).Value = IIf(rtbFTPSiteName.Text = "", DBNull.Value, rtbFTPSiteName.Text)
            cmd.Parameters.Add("P_FTP_USERNAME", OracleType.VarChar).Value = IIf(rtbFTPUsername.Text = "", DBNull.Value, rtbFTPUsername.Text)
            cmd.Parameters.Add("P_FTP_PASSWORD", OracleType.VarChar).Value = IIf(rtbFTPPassword.Text = "", DBNull.Value, rtbFTPPassword.Text)

            cmd.Parameters.Add("P_CLIENT_ID", OracleType.VarChar).Value = IIf(rtbClientID.Text = "", DBNull.Value, rtbClientID.Text)
            cmd.Parameters.Add("P_USE_CLIENT_BANK_FLAG", OracleType.VarChar).Value = IIf(cbUseClientBankFlag.Checked, "Y", "N")
            cmd.Parameters.Add("P_PSD_CODE", OracleType.VarChar).Value = rtbpsdcode.Text
            cmd.Parameters.Add("P_NAICS_CODE", OracleType.VarChar).Value = rtbNaicsCode.Text
            cmd.Parameters.Add("P_BUSINESS_DESC", OracleType.VarChar).Value = rtbBusinessCode.Text
            cmd.Parameters.Add("P_ACH_METHOD_ID", OracleType.VarChar).Value = IIf(rcbAchMethod.SelectedValue = "", DBNull.Value, rcbAchMethod.SelectedValue)
            cmd.Parameters.Add("P_BLOCK_DIRECT_DEPOSIT_FLAG", OracleType.VarChar).Value = IIf(cbBlockDirectDeposit.Checked, "Y", "N")
            cmd.Parameters.Add("P_WEBSERVICE_KEY", OracleType.VarChar).Value = IIf(rtbWebserviceKey.Text = "", DBNull.Value, rtbWebserviceKey.Text)
            cmd.Parameters.Add("P_SSO_WEBKEY", OracleType.VarChar).Value = IIf(rtbSSOWebkey.Text = "", DBNull.Value, rtbSSOWebkey.Text)
            cmd.Parameters.Add("P_USERNAME", OracleType.VarChar).Value = IIf(rtbStratusUsername.Text = "", DBNull.Value, rtbStratusUsername.Text)
            cmd.Parameters.Add("P_PASSWORD", OracleType.VarChar).Value = IIf(rtbStratusPassword.Text = "", DBNull.Value, rtbStratusPassword.Text)
            cmd.Parameters.Add("P_LABOUR_LVL_COST_CEN_STRATUS", OracleType.VarChar).Value = IIf(rtbCostCenterLabourLevelNum.Text = "", DBNull.Value, rtbCostCenterLabourLevelNum.Text)
            cmd.Parameters.Add("P_LABOUR_LVL_WORKSITE_STRATUS", OracleType.VarChar).Value = IIf(rtbWorkLabourLevelNum.Text = "", DBNull.Value, rtbWorkLabourLevelNum.Text)
            cmd.Parameters.Add("P_LABOUR_LVL_DEPART_STRATUS", OracleType.VarChar).Value = IIf(rtbDepartmentLabourLevelNum.Text = "", DBNull.Value, rtbDepartmentLabourLevelNum.Text)

            cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = p_mode

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            hfPayrollid.Value = l_ClientPayInfoID.Value

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If p_mode = "DELETE" Then
                If ErrMsg.Value = "SUCCESS" Then
                    clear()
                    hfPayrollid.Value = ""
                Else
                    rampPayClientInfo.Alert("Cannot delete Client Payroll info while dependent Portal Audit Log exists.")
                End If

            End If
            If ErrMsg.Value = "SUCCESS" Then
                If p_mode = "INSERT" Then
                    con.Close()
                    getGrpNum(l_ClientPayInfoID.Value)
                End If
            End If
        Catch ex As Exception
            rampPayClientInfo.Alert(ErrMsg.Value.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try

    End Sub

    Protected Sub getGrpNum(ByVal l_ClientPayInfoID As String)
        rcbGroup.Visible = False
        ucCbPayrollGroups.Visible = True
        Dim cmdgrp As New OracleCommand
        Dim GetGrpNum As String = String.Empty

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            Dim cmdtxt As String = "SELECT " & _
                                        " g.grp_num " & _
                                   "FROM " & _
                                        " client_payroll_info   cp " & _
                                        " JOIN groups           g   ON (g.grp_id = cp.grp_id)" & _
                                   "WHERE " & _
                                         " cp.client_pay_info_id =" & l_ClientPayInfoID

            cmdgrp = New OracleCommand(cmdtxt, con)

            GetGrpNum = cmdgrp.ExecuteScalar

            Dim rcbPayrollGroups As RadComboBox = TryCast(ucCbPayrollGroups.FindControl("rcbPayrollGroups"), RadComboBox)
            rcbPayrollGroups.SelectedValue = l_ClientPayInfoID
            rcbPayrollGroups.Text = GetGrpNum.ToString()
        Catch ex As Exception
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function Validate_no_of_rates(ByVal ClientPayInfoID As String, ByVal RateSeq As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim count As String
        Dim retVal As String = "SUCCESS"

        query = "Select count(*) from client_pay_time_codes cptc,client_rate_schedules crs where cptc.client_pay_info_id= : P_CLIENT_PAY_INFO_ID and crs.cli_rate_sch_id = cptc.cli_rate_sch_id and crs.rate_seq > :P_RATE_SEQ"
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CLIENT_PAY_INFO_ID", OracleType.VarChar).Value = ClientPayInfoID
            cmd.Parameters.Add("P_RATE_SEQ", OracleType.VarChar).Value = RateSeq
            count = cmd.ExecuteScalar
            If count > 0 Then
                retVal = "SUCCESS|" + count
            Else
                retVal = "SUCCESS|" + count
            End If
        Catch ex As Exception
            retVal = "FAILURE|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPayrollClientInfoReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "PortalUsersPWD", param, "PDF")
        Return OutFileName
    End Function

    Protected Sub validatenoofrates()
        Dim result As String = ""
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            Dim CobraCheckChanded As String = String.Format("Select count(*) from client_pay_time_codes cptc,client_rate_schedules crs where cptc.client_pay_info_id= {0} and crs.cli_rate_sch_id = cptc.cli_rate_sch_id and crs.rate_seq > {1}", hfPayrollid.Value, hfRateSeq.Value)
            cmd = New OracleCommand(CobraCheckChanded, con)
            result = cmd.ExecuteScalar().ToString
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        If result > "0" Then
            rampPayClientInfo.Alert("Please check client record. Can not change")
        End If


    End Sub
    
    Protected Sub imgSave_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs) Handles imgSave.Click
        If hfPayrollid.Value = "" Then
            Insert_Update_Delete_ClientPayrollInfo("INSERT")
        End If
        Insert_Update_Delete_ClientPayrollInfo("UPDATE")
    End Sub

    Protected Sub LoadClientPayrollInfo()
        Dim p_client_pay_info_id As String = hfPayrollid.Value
        Dim dtClientPayrollInfo As New DataTable

        Try
            con.Open()
            Dim cmdtxt As String = "SELECT" & _
                                            " cpi.legal_name" & _
                                            " , cpi.client_pay_info_id" & _
                                            " , cpi.grp_id" & _
                                            " , grp.grp_num " & _
                                            " , grp.name " & _
                                            " , cpi.service_type " & _
                                            " , cpi.no_of_rates " & _
                                            " , cpi.eeoc_info_required " & _
                                            " , cpi.work_hours_per_year " & _
                                            " , cpi.ach_method_id " & _
                                            " , ach.description " & _
                                            " , cpi.ach_through " & _
                                            " , cpi.hold_client_payroll_gen_req " & _
                                            " , cpi.block_direct_deposit_flag " & _
                                            " , cpi.manual_examine_needed " & _
                                            " , cpi.hold_reason " & _
                                            " , cpi.legal_address1 " & _
                                            " , cpi.legal_address2 " & _
                                            " , cpi.legal_city" & _
                                            " , cpi.payroll_state_id " & _
                                            " , ps.state_code " & _
                                            " , ps.state_name " & _
                                            " , cpi.legal_zip " & _
                                            " , cpi.business_phone " & _
                                            " , cpi.business_phone_ext" & _
                                            " , cpi.business_fax" & _
                                            " , cpi.contact_first_name" & _
                                            " , cpi.contact_last_name" & _
                                            " , cpi.contact_middle_initial " & _
                                            " , cpi.contact_title " & _
                                            " , cpi.contact_phone " & _
                                            " , cpi.contact_phone_ext " & _
                                            " , cpi.contact_email " & _
                                            " , cpi.contact_fax " & _
                                            " , cpi.use_client_bank_flag " & _
                                            " , cpi.include_data_in_mt_flag " & _
                                            " , cpi.check_handling_instruction " & _
                                            " , cpi.ship_to_address " & _
                                            " , cpi.ship_to_contact_name " & _
                                            " , cpi.ship_to_contact_email " & _
                                            " , cpi.ship_to_contact_phone " & _
                                            " , cpi.print_ach_stub_flag " & _
                                            " , cpi.timesheet_import_format " & _
                                            " , cpi.nettime_data_exchg_flag " & _
                                            " , cpi.web_key " & _
                                            " , cpi.ftp_site_name " & _
                                            " , cpi.ftp_username " & _
                                            " , cpi.ftp_password " & _
                                            " , cpi.ach_method_id " & _
                                            " , cpi.webservice_key " & _
                                            " , cpi.sso_webkey " & _
                                            " , cpi.client_id " & _
                                            " , cpi.username " & _
                                            " , cpi.password " & _
                                            " , cpi.service_type " & _
                                            " , cpi.labour_lvl_cost_cen_stratus " & _
                                            " , cpi.labour_lvl_depart_stratus " & _
                                            " , cpi.labour_lvl_worksite_stratus " & _
                                            " , cpi.PSD_code " & _
                                            " , cpi.Business_desc " & _
                                            " , cpi.NAICS_code " & _
                                   " FROM " & _
                                            " client_payroll_info cpi " & _
                                            " JOIN groups grp ON (grp.grp_id=cpi.grp_id) " & _
                                            " JOIN ach_methods ach ON (ach.ach_method_id=cpi.ach_method_id) " & _
                                            " JOIN payroll_states ps ON (ps.payroll_state_id=cpi.payroll_state_id) " & _
                                   " WHERE " & _
                                            " cpi.client_pay_info_id =" & p_client_pay_info_id
            cmd = con.CreateCommand
            cmd.CommandText = cmdtxt
            dtClientPayrollInfo.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
            cmd.ExecuteReader()
            If dtClientPayrollInfo.Rows.Count > 0 Then
                Dim rcbPayrollGroups As RadComboBox = TryCast(ucCbPayrollGroups.FindControl("rcbPayrollGroups"), RadComboBox)
                rcbPayrollGroups.Text = dtClientPayrollInfo.Rows(0)("grp_num").ToString

                rtbLegalName.Text = dtClientPayrollInfo.Rows(0)("legal_name").ToString
                rcbService.SelectedValue = dtClientPayrollInfo.Rows(0)("service_type").ToString
                rntbRates.Text = dtClientPayrollInfo.Rows(0)("no_of_rates").ToString
                If dtClientPayrollInfo.Rows(0)("eeoc_info_required").ToString = "Y" Then
                    cbEEOC.Checked = True
                    cbEEOCOld.Checked = True
                Else
                    cbEEOC.Checked = False
                    cbEEOCOld.Checked = False
                End If

                rntbHoursYears.Text = dtClientPayrollInfo.Rows(0)("work_hours_per_year").ToString
                rcbAchMethod.SelectedValue = dtClientPayrollInfo.Rows(0)("ach_method_id").ToString
                rcbAchThrough.SelectedValue = dtClientPayrollInfo.Rows(0)("ach_through").ToString
                If dtClientPayrollInfo.Rows(0)("hold_client_payroll_gen_req").ToString = "Y" Then
                    cbHold.Checked = True
                    cbHoldOld.Checked = True
                Else
                    cbHold.Checked = False
                    cbHoldOld.Checked = False
                End If

                If dtClientPayrollInfo.Rows(0)("block_direct_deposit_flag").ToString = "Y" Then
                    cbBlockDirectDeposit.Checked = True
                    cbBlockDirectDepositOld.Checked = True
                Else
                    cbBlockDirectDeposit.Checked = False
                    cbBlockDirectDepositOld.Checked = False
                End If

                If dtClientPayrollInfo.Rows(0)("manual_examine_needed").ToString = "Y" Then
                    cbManual.Checked = True
                    cbManualOld.Checked = True
                Else
                    cbManual.Checked = False
                    cbManualOld.Checked = False
                End If

                rtbHoldReason.Text = dtClientPayrollInfo.Rows(0)("hold_reason").ToString
                rtbLegalAddress1.Text = dtClientPayrollInfo.Rows(0)("legal_address1").ToString
                rtbLegalAddress2.Text = dtClientPayrollInfo.Rows(0)("legal_address2").ToString
                rtbLegalCity.Text = dtClientPayrollInfo.Rows(0)("legal_city").ToString
                rcbPayrollStateID.SelectedValue = dtClientPayrollInfo.Rows(0)("payroll_state_id").ToString
                rcbPayrollStateID.Text = dtClientPayrollInfo.Rows(0)("state_code").ToString
                rtbLegalZip.Text = dtClientPayrollInfo.Rows(0)("legal_zip").ToString
                rtbBusinessPhone.Text = dtClientPayrollInfo.Rows(0)("business_phone").ToString
                rtbBusinessExt.Text = dtClientPayrollInfo.Rows(0)("business_phone_ext").ToString
                rtbBusinessFax.Text = dtClientPayrollInfo.Rows(0)("business_fax").ToString
                rtbContactFirstName.Text = dtClientPayrollInfo.Rows(0)("contact_first_name").ToString
                rtbContactMI.Text = dtClientPayrollInfo.Rows(0)("contact_middle_initial").ToString
                rtbContactLastName.Text = dtClientPayrollInfo.Rows(0)("contact_last_name").ToString
                rtbContactTitle.Text = dtClientPayrollInfo.Rows(0)("contact_title").ToString
                rtbContactPhone.Text = dtClientPayrollInfo.Rows(0)("contact_phone").ToString
                rtbContactPhoneExt.Text = dtClientPayrollInfo.Rows(0)("contact_phone_ext").ToString
                rtbContactFax.Text = dtClientPayrollInfo.Rows(0)("contact_fax").ToString
                rtbContactEmail.Text = dtClientPayrollInfo.Rows(0)("contact_email").ToString
                If dtClientPayrollInfo.Rows(0)("use_client_bank_flag").ToString = "Y" Then
                    cbUseClientBankFlag.Checked = True
                    cbUseClientBankFlagOld.Checked = True
                Else
                    cbUseClientBankFlag.Checked = False
                    cbUseClientBankFlagOld.Checked = False
                End If
                If dtClientPayrollInfo.Rows(0)("include_data_in_mt_flag").ToString = "Y" Then
                    cbIncludeDataInMTFlag.Checked = True
                    cbIncludeDataInMTFlagOld.Checked = True
                Else
                    cbIncludeDataInMTFlag.Checked = False
                    cbIncludeDataInMTFlagOld.Checked = False
                End If
                rtbpsdcode.Text = dtClientPayrollInfo.Rows(0)("PSD_code").ToString
                rtbNaicsCode.Text = dtClientPayrollInfo.Rows(0)("NAICS_code").ToString
                rtbBusinessCode.Text = dtClientPayrollInfo.Rows(0)("Business_desc").ToString
                rtbCheckHandlingInstruction.Text = dtClientPayrollInfo.Rows(0)("check_handling_instruction").ToString
                rtbShipToAddress.Text = dtClientPayrollInfo.Rows(0)("ship_to_address").ToString
                rtbShipToContactName.Text = dtClientPayrollInfo.Rows(0)("ship_to_contact_name").ToString
                rtbShipToContactPhone.Text = dtClientPayrollInfo.Rows(0)("ship_to_contact_phone").ToString
                rtbShipToCheckEmail.Text = dtClientPayrollInfo.Rows(0)("ship_to_contact_email").ToString
                If dtClientPayrollInfo.Rows(0)("print_ach_stub_flag").ToString = "Y" Then
                    cbPrintACH.Checked = True
                    cbPrintACHOld.Checked = True
                Else
                    cbPrintACH.Checked = False
                    cbPrintACHOld.Checked = False
                End If

                rcbTimeSheetImportFormat.SelectedValue = dtClientPayrollInfo.Rows(0)("timesheet_import_format").ToString
             
                If dtClientPayrollInfo.Rows(0)("nettime_data_exchg_flag").ToString = "Y" Then
                    cbDataExchange.Checked = True
                    cbDataExchangeOld.Checked = True
                Else
                    cbDataExchange.Checked = False
                    cbDataExchangeOld.Checked = False
                End If

                cbDataExchange.Attributes.Add("old_nettime_data_exchg_flag", dtClientPayrollInfo.Rows(0)("nettime_data_exchg_flag").ToString)
                rtbWebKey.Text = dtClientPayrollInfo.Rows(0)("web_key").ToString
                rtbFTPSiteName.Text = dtClientPayrollInfo.Rows(0)("ftp_site_name").ToString
                rtbFTPUsername.Text = dtClientPayrollInfo.Rows(0)("ftp_username").ToString
                rtbFTPPassword.Text = dtClientPayrollInfo.Rows(0)("ftp_password").ToString
                rtbClientID.Text = dtClientPayrollInfo.Rows(0)("client_id").ToString
                rtbSSOWebkey.Text = dtClientPayrollInfo.Rows(0)("sso_webkey").ToString
                rtbWebserviceKey.Text = dtClientPayrollInfo.Rows(0)("webservice_key").ToString
                rtbStratusUsername.Text = dtClientPayrollInfo.Rows(0)("username").ToString
                rtbStratusPassword.Text = dtClientPayrollInfo.Rows(0)("password").ToString
                rtbWorkLabourLevelNum.Text = dtClientPayrollInfo.Rows(0)("labour_lvl_worksite_stratus").ToString
                rtbDepartmentLabourLevelNum.Text = dtClientPayrollInfo.Rows(0)("labour_lvl_depart_stratus").ToString
                rtbCostCenterLabourLevelNum.Text = dtClientPayrollInfo.Rows(0)("labour_lvl_cost_cen_stratus").ToString

            End If
        Catch ex As Exception
            cmd.Dispose()
            con.Close()

        End Try
    End Sub

    Protected Sub rbExchangeData_Click(ByVal sender As Object, ByVal e As System.EventArgs)
        rwExchangeData.VisibleOnPageLoad = True
        rwExchangeData.Visible = True
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub imgBtnDel_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs) Handles imgBtnDel.Click
        Insert_Update_Delete_ClientPayrollInfo("DELETE")
    End Sub

End Class
