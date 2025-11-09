

'========================================================================
' Purpose : To Report in the New Hire Report By State
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar       03-Jun-2015     Initial 
'' K.Ramsekar           25-Mar-2016     Welcome screen rebind implemented. Alignment Changes,Enterkey and Backspace restriction.
'' K.Ramsekar           07-Sep-2016     Fixed Date validation(GreaterThanEqual). Implement Loading panel for Report Generation.
''M.Ushanandhini        13-Sep-2016      To add Stylesheet
'' Veeralakshmi S       18-Jun-2020     Rdf to Trdx Conversion.
'' Veeralakshmi S       13-Jun-2020      To change checkin comments.
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class Payroll_NewHireReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Dim rcbPayrollGroups As RadComboBox = TryCast(ucGroupsPayroll.FindControl("rcbPayrollGroups"), RadComboBox)
        rcbPayrollGroups.TabIndex = "3"
        rcbPayrollGroups.OnClientSelectedIndexChanged = "rcbPayrollGroups_SelectedIndexChanged"
        rcbPayrollGroups.OnClientDropDownClosed = "rcbPayrollGroups_DropDownClosed"
        rdpFromdate.Focus()
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        rbReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9)ss || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    'Added by Veeralakshmi On  18-Jun-2020 Calling TelerikReport(FlxAccDetRpt) from ReportWS
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPayNewHireReportBulkReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "PayNewHireReportBulk", paramlist, "pdf")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
   
End Class

