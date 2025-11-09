
''========================================================================
' Purpose : To Generate a Report for Portal Applied Txns.
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Palani. R            08-Jun-16        Initial 
''
'' Ushanandhini. M      09-Sep-16        To add ajax Loading Panel
''
'' Anisha A             08-Aug-19        Rdf to trdx conversion and TRDX Report calling via new Webservice call -  EcsPortalTxns Report. 

''========================================================================================================================


Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS
Partial Class ReportsMenu_PortalAppliedTxns
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub ReportsMenu_PortalAppliedTxns_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        rdpTxnAppliedDateFrom.Focus()
        rbPortalAppliedPrint.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub
    ' Added by Anisha A on  08-Aug-19 for Rdf to Trdx conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function PortalAppliedTxns(ByVal paralist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "EcsPortalTxns", paralist, "pdf")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
