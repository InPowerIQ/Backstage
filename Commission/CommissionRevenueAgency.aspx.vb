'================================================================================================================================
' Purpose : To get CommissionRevenueAgency Report.

' Who               When           What
''--------         -------        -------
''Nathiya.M      26-Feb-2018       Initial.

''Karthiga.S      13-Dec-2018        Changed Report calling path via New web service
''
''================================================================================================================================

Imports Oracle.DataAccess.Client
Imports ReportsWS
Imports System.Web.Services

Partial Class Commission_CommissionRevenueAgency
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbRunReport.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    '' Added by Karthiga.S on 13-Dec-2018 for Report calling using New Web service
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCommissionRevenueAgencyReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportWsObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWsObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CommRevByAgency", paramlist, "xls")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class


