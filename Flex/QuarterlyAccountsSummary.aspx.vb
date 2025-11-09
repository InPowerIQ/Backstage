'================================================================================================================================
' Purpose : Quarterly Accounts Summary
'
' Modification history
'
' Who              When           What
''--------        -------        -------
'' Uma           07-Dec-15        Initial 
''
'' Uma           25-Jan-15        orderby, Report Changes
''
'' Poorna.K      13-Sep-16        Add StyleSheeet
''
'' Poorna.K      28-Oct-16        Added Ajax Loading Panel
''
'' Abinaya B     09-Jan-2020      Calling FlxQtlyAccSumRpt report from ReportsWS.
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Flex_QuarterlyAccountsSummary
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage
    Dim rcbGroup As RadComboBox
    Dim rcbReportingLocation As RadComboBox
    Dim rcbPlans As RadComboBox

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rcbGroup = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.TabIndex = "1"
        rcbGroup.Focus()

        rcbReportingLocation = TryCast(ucReportingLocation.FindControl("rcbReportingLocation"), RadComboBox)
        rcbReportingLocation.OnClientSelectedIndexChanged = "rcbReportingLocation_OnClientSelectedIndexChanged"
        rcbReportingLocation.TabIndex = "2"
        rcbReportingLocation.OnClientDropDownClosed = "rcbReportingLocation_OnClientDropDownClosed"
        rcbReportingLocation.OnClientDropDownOpening = "rcbReportingLocation_OnClientDropDownOpening"

        rcbPlans = TryCast(ucCbPlanSearch.FindControl("rcbPlans"), RadComboBox)
        rcbPlans.OnClientSelectedIndexChanged = "rcbPlans_OnClientSelectedIndexChanged"
        rcbPlans.OnClientDropDownClosed = "rcbPlans_OnClientDropDownClosed"
        rcbPlans.TabIndex = "3"
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    'Protected Sub rbPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPrint.Click
    '    Dim Param As String
    '    Dim characters As Char() = New Char() {" ", ","}
    '    Dim sb As New StringBuilder()

    '    Dim collection As IList(Of RadListBoxItem) = rlbBenefit.CheckedItems
    '    For Each item As RadListBoxItem In collection
    '        sb.Append(item.Value + ",")
    '    Next

    '    Param = "and fb.flx_ben_id in (select flx_ben_id from flex_benefit_types where flx_ben_type in (" & (sb.ToString().TrimEnd(characters)) & "))"

    '    '' Param is not sent, W.R.T. to repository, there this condition is not considered for generating Report
    '    Dim paramlist As String = "+P_GRP_ID=" + rcbGroup.SelectedValue + "+P_REP_LOC_ID=" + rcbReportingLocation.SelectedValue + "+P_PLN_ID=" + rcbPlans.SelectedValue + "+P_PTY_ID=" + rcbSSN.SelectedValue + "+P_PARAMETERS=" + "+P_START_DATE=" + Format(rdpFromDate.SelectedDate, "dd-MMM-yyyy") & "+P_END_DATE=" + Format(rdpToDate.SelectedDate, "dd-MMM-yyyy") + "+P_MED_CHK_BOX=" & IIf(rlbBenefit.FindItemByValue("MEDICAL").Checked = True, "Y", "N") + "+P_DEP_CARE_CHK_BOX=" & IIf(rlbBenefit.FindItemByValue("DEP-CARE").Checked = True, "Y", "N") + "+P_PREM_CHK_BOX=" & IIf(rlbBenefit.FindItemByValue("PREMIUM").Checked = True, "Y", "N") + "+P_PREM2_CHK_BOX=" & IIf(rlbBenefit.FindItemByValue("PREMIUM2").Checked = True, "Y", "N") + "+P_HSA_CHK_BOX=" & IIf(rlbBenefit.FindItemByText("HSA").Checked = True, "Y", "N") + "+P_MASK_SSN=" & IIf(cbMaskSSN.Checked = True, "Y", "N")
    '    report.RunReport("flx_qtly_acc_sum_rpt", "PDF", paramlist)

    'End Sub

    'Added - Calling TelerikReport (FlxQtlyAccSumRpt) form From ReportsWS  09-Jan-2020   Abinaya B'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFlxQtlyAccSumRptReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "FlxQtlyAccSumRpt", paramlist, "pdf")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbfile_Click(sender As Object, e As System.EventArgs) Handles rbfile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
