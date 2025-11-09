'================================================================================================================================
' Purpose : To Print Cigna NPF Claims.

'   Who             When           What
'' --------        -------        -------
''  Kamatchi       18-Jan-18      Intial
''
''  Kamatchi       25-Jan-18      changed the caption for the date picker
''
''  Priyanka A     13-Nov-18      Changed Report calling path via new webservice
''
''  Priyanka A     17-Jan-2019    To change Excel format into Xlsx
'' ================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services
Imports ReportsWS

Partial Class Support_npfClaimsReport
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim l_connstr As New ConnString
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        If Not IsPostBack Then
            rdpFromDate.SelectedDate = DateTime.Today
            rdpToDate.SelectedDate = DateTime.Today
        End If
        rdpFromDate.Focus()
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbPrintxls.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    '' Added By Priyanka A On 11-13-2018 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunNPFClaimsReport(ByVal ParamList As String, ByVal RptFormat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "NPF_Claims_Report", ParamList, RptFormat)
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
