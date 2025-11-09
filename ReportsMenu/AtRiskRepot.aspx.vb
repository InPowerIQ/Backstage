'===========================================================================================================
' Purpose : To generate Under Writer(At Risk) Report
''==========================================================================================================
''==========================================================================================================
'    Who             When           What
''--------           -------        ----------------------
'' Malathy          07-Jul-16        Initial 
'' Vignesh          22-Sep-16        To Add Ajax Loading Panel.
'' Deepika G        31-Dec-18        Rdf to Trdx Conversion and TrdxReport calling via New Webservice call.
''=========================================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports ReportsWS
Partial Class ReportsMenu_AtRiskRepot
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsPlnFndTyp.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rdpDOSFrom.DateInput.Focus()
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    '' Deepika (12-31-2018 )- RDF to Trdx Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunATRiskReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ATRisk", param, "PDF")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
