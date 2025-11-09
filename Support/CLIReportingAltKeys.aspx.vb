'================================================================================================================================
' Purpose : To View CLI Reporting.

'     Who             When            What
'' --------         -------         -------
''  Revathy         20-Oct-15        Intial
''
''  Bala.A          09-Mar-15        Revisit
''
''  Divya Priya     12-Sep-16        To Add Style Sheet
''
''  Surendar.R      06-Oct-16        Made Changes on Button By Adding Ajax Loading panel     
''
''  Poorna.K        09-Nov-16        Use GetServerCurrentDate function for Retriving CurrentDate in rbReporting_OnClientClicked function.
''
''  Priyanka A      13-Nov-18        Changed Report calling path via new webservice
''
''  Priyanka A      17-Jan-2019      To change Excel format into Xlsx
'' ================================================================================================================================
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Support_CLIReportingAltKeys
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
    '' Added By Priyanka A On 11-13-2018 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCLIReportingAltKeysReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CliAltKeyMapping", ParamList, "xlsx")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
