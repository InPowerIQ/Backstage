'=========================================================================================================================
''   Who               When                What  
'' ----------      -----------         ----------------------------
'' Deepika G       10-Dec-2018          Initial
''
'' Kavitha N       19-Dec-2018          Added Next Reattestation Date in rcbExpRepFor Combobox.
''
'' Deepika G       17-Jan-2019          Added Trainer Licence in rcbExpRepFor Combobox and Changed the Excel format to xlsx.
'=========================================================================================================================
Imports System.Web.Services
Imports System.IO
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class PM_ExpirationReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Dim startDate = New DateTime(Now.Year, Now.Month, 1)
        Dim endDate = startDate.AddMonths(1).AddDays(-1)
        rdpDateFrom.SelectedDate = startDate
        rdpDateTo.SelectedDate = endDate
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunExpirationReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ExpirationReport", param, "xlsx")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
