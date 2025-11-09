'================================================================================================================================
' Purpose : To Print Commission Revenue by Carrier.

'   Who                      When           What
'' --------                 ---------      -------
'' Saravanan Thangaraj      08/05/2016      Initial
'' Poorna.K                 10/20/2016      To add Ajax Loading Panel
''
''  Rathika                 12-Dec-18       Changed Report calling path via ReportsWS webservice.
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class Commission_CommissionRevenuebyCarrier
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''if session expired redirect to welcome screen
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Not Page.IsPostBack Then
            Dim aDate As DateTime = DateAndTime.Now
            Dim StartDate As DateTime = aDate.AddMonths(-1).AddDays(-(aDate.Day - 1))
            Dim EndDate As DateTime = StartDate.AddDays(DateTime.DaysInMonth(StartDate.Year, StartDate.Month) - 1)
            rdpPeriodFrom.SelectedDate = StartDate
            rdpPeriodTo.SelectedDate = EndDate
            rdpPeriodFrom.DateInput.Focus()
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbExportToExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    ''Added by Rathika on 12-Dec-2018 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCommissionRevenuebyCarrierReport(ByVal Param As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CommRevByCarrier", Param, "xls")
        Return OutFileName
    End Function


    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
