'================================================================================================================================
' Purpose : To View In Eligible Codes.

'   Who             When             What
'' --------        -------          -------
''  Revathy          19-Oct-15       Intial
''
''  Manimaran        08-Dec-15      To change PDF Report to Excel Report
''
''  Manimaran,      17-Mar-16       To change from Report to Telerik Report
''
''  Prem            10-May-16       To Change WelcomeScreen Code Added
''
'' Divya Priya      12-Sep-16       To Add Style Sheet
''
'' Surendar         06-Oct-16       Made Changes on Button By Adding Ajax Loading panel
''
'' Poorna.K         08-Nov-16       Use GetServerCurrentDate function for Retriving CurrentDate in rbPrint_OnClientClicked function.
''
'' Kavitha N        13-Nov-18      Changed Report calling path via New web service
''
'' Kavitha N        17-Jan-19      Changed Excel format to xlsx.
'' ================================================================================================================================
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Imports ReportsWS
Partial Class Support_InEligibleCodes
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    '' Added By Kavitha N on (13-Nov-2018) for New report conversion 
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunInEligibleCodes(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "Inelgible_Codes", ParamList, "xlsx")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
