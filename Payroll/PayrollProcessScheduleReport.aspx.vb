


'=======================================================================
' Purpose : To  Report in the Payroll Process Schedule Report
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar         15-Jun-2015    Initial
'' k.k. Premkumar         23-Nov-2015    Change Excel to Delimiteddata_only vb.side
'' K.Ramsekar             28-Mar-2016    Alignment Changes, enterkey and backspace restriction.
'' K.Ramsekar             07-Sep-2016    Fixed Date validation(GreaterThanEqual). Implement Loading panel for Report Generation.
'' M.Ushanandhini         13-Sep-2016    To add Stylesheet
'' R.Divyaeswari         08-Jun-2020    Rdf to Trdx conversion and Report Calling path via ReportsWs webservice.
'' ,V.Kasi Priyanka
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS
Imports System.IO

Partial Class PayrollProcessScheduleReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Dim rcbPayrollGroups As RadComboBox = TryCast(ucGroupsPayroll.FindControl("rcbPayrollGroups"), RadComboBox)
        rcbPayrollGroups.OnClientSelectedIndexChanged = "rcbPayrollGroups_SelectedIndexChanged"
        rcbPayrollGroups.OnClientDropDownClosed = "rcbPayrollGroups_DropDownClosed"
        rcbPayrollGroups.TabIndex = "3"
        rdpFromDate.Focus()
        rbReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    ''Added by Divyaeswari R,Kasi Priyanka V on 08-Jun-20 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPayrollProcessScheduleReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "PayrollProcessSchRep", paramlist, "xlsx")
        Return OutFileName
    End Function

End Class
