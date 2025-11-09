'================================================================================================================================
' Purpose : To Print Active Plans and Lives by Treaty.

'   Who                      When           What
'' --------                 ---------      -------
'' Saravanan Thangaraj      08/04/2016      Initial
''
'' Poorna.K                 09/12/2016     Add Ajax Panel
''
'' k.k.PremKumar            11/04/2016     To Add changed GetServerDate
''
'' Kiruthiga S              12/12/2018     Changed Report Calling Path via New Web Service 
''
'' Kiruthiga S              01/17/2019     To Change the Excel Format to xlsx
'' ================================================================================================================================
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services
Partial Class ReportsMenu_ActivePlansandLivesbyTreaty
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''if session expired redirect to welcome screen
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Not Page.IsPostBack Then
            rdpAsOfDate.SelectedDate = DateAndTime.Now
            rdpAsOfDate.DateInput.Focus()
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbExportExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    '' Added By Kiruthiga S On 12-12-2018 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunActivePlansandLivesbyTreatyReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ActivePlansAndLivesByTreaty", ParamList, "xlsx")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
