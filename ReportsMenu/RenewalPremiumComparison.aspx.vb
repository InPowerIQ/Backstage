'================================================================================================================================
' Purpose : To Generate Renewal Premium Comparison report

'    Who              When            What
'' --------         -------          -------
''  Saranya.R       07-Jul-2016       Initial
''  Reshma.R        19-Jul-2016       To add Ajax Loading Panel
''  Karthika.K.K    08-Feb-2019       Report calling path via ReportsWS webservice
'' ================================================================================================================================

Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports Telerik.Web.UI
Imports ReportsWS

Partial Class ReportsMenu_RenewalPremiumComparison
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rdpRenewalMonth.Focus()

        If Not Page.IsPostBack Then
            rdpRenewalMonth.SelectedDate = Date.Today
        End If

        rbGenerateReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    ''Added by Karthika K.K on 08-Feb-2019 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunRenewalPremiumComparisonReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "RenewalPremiumComparison", ParamList, "pdf")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
