'================================================================================================================================
'purpose To Generate report to get the count of Active App Users.

''   Who                         When                What  
'' ----------                 -----------         ----------------------------
'' ArunPrasad                 02-27-2020            Initial
'' Balabhuvana                09-10-2020            Added KONGIQ Admin and MYORCHR Admin in the dropdown and restricted the AppUsersReport using session_source.   
'===================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports ReportsWS
Imports System.Data.OracleClient
Partial Class Support_AppUsers
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Not Page.IsPostBack Then
            rcbAppName.Focus()
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        rbGenReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunAppUsersReport(ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "AppUsers", paramList, "xlsx")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(sender As Object, e As EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
