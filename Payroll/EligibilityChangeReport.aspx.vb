''========================================================================
' Purpose : To Generate the Address/Eligibility Change Report
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            26-Aug-15        Initial 
'' Ramsekar.K           22-Mar-16        Set DropDown Default value, generate report for 'EXCEL'.
''                                       Remove unwanted codes. Implemented welcome screen redirect.  
'' M.Ushanandhini       13-Sep-2016      To add Stylesheet
'' Freeda.S.N           4-oct-16         To add AjaxLoading Panel.
'' Santhi               02-Mar-17        Changed Report DestFormat as 'DELIMITEDDATA+DELIMITED_HDR=NO'
'' pavithra K ,         24-Feb-2020      Changed Report calling path via ReportsWS webservice(payroll_employment_change_report)
'' Kavitha S
'' Gowtham RK           19-MAY-2020      RDF to TRDX Conversion(payroll_coverage_change_report) and Change alignment in lblReportForChangesin.
'' Priyadharshini P,    20-May-2020      Changed Report calling path via ReportsWS webservice(payroll_address_change_report)
'' Kavitha S
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class Payroll_EligibilityChangeReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbPayrollGroups As RadComboBox = TryCast(ucGroupsPayroll.FindControl("rcbPayrollGroups"), RadComboBox)
        rcbPayrollGroups.OnClientSelectedIndexChanged = "rcbPayrollGroups_SelectedIndexChanged"
        rcbPayrollGroups.OnClientDropDownClosed = "rcbPayrollGroups_DropDownClosed"
        rcbPayrollGroups.Width = "140"
        rbpdf.Focus()
        rcbPayrollGroups.TabIndex = "10"
        rbReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ''Added by Pavithra K, Kavitha S on 27-Feb-2020 for changing Report calling path via ReportsWS webservice.
    ''called PayrollAddressChangeReport in below method by Priyadharshini P, Kavitha S on 20-May-2020
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunEligibilityChangeReport(ByVal paramlist As String, ByVal reportname As String, ByVal Format As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportname, paramlist, Format)
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
