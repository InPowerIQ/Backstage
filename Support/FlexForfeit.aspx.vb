'================================================================================================================================
' Purpose : To View Flex Summary.

'   Who             When           What
'' --------        -------        -------
''  Revathy          19-Oct-15        Intial
''
''  Manimaran       27-Jan-16       Testing and Modifing page
''
''  Divya Priya     12-Sep-16        To Add Style Sheet
''
''  Arantxa.J        04-Oct-16       To Add Ajax Loading Panel 
''
''  Poorna.K        08-Nov-16        Use GetServerCurrentDate function for Retriving CurrentDate in rbReporting_OnClientClicked function.
''
''  Karthika.R      12-Nov-18        Changed Report calling path via New Web Service
'' ================================================================================================================================
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS
Partial Class Support_FlexForfeit
    Inherits System.Web.UI.Page
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbReporting.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    '' Added By Karthika R On 11-16-2018 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFlexForfeitReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "FlexForfeitureLetterSummary", ParamList, "xls")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
