'================================================================================================================================
' Purpose : To Print Provider Changes report

'    Who              When            What
'' --------         -------          -------
''  Saranya.R       16-Jun-2016       Initial
''
''  Poorna.K        14-Sep-2016       Add Ajax Panel
''
''  Santhi          27-Feb-2017       Give AutoPostback = 'false' for rbPrint button.
''
''  Abishek S       27-Aug-2019       Report calling path via ReportsWS webservice in the pages and P_USER_NAME has been changed into P_USERNAME while converting rdf to trdx.
''
'' ================================================================================================================================
Imports System.Data
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS


Partial Class ReportsMenu_ProviderChanges
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''if session expired redirect to welcome screen
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rdpFromDate.Focus()
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    'Abishek S added on 27-Aug-2019'      
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunProviderChangesReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ProviderChanges", param, "PDF")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class