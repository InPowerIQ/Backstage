'========================================================================
' Purpose : To Print Reconciliation Missing List.
''=======================================================================
''=======================================================================
'    Who             When           What
''  --------        ------        ----------------------
''  Manimaran       20-Oct-15      Initial 
''  Ramsekar.K      09-Sep-16      Revisit Page.
''  Balabhuvana     11-Feb-2020    RDF to TRDX conversion
''=======================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports ReportsWS
Imports System.Web.Services


Partial Class Reconciliation_ReconciliationMissListReport
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsPlanType.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

        rdpBillDate.Focus()

        rbPrintExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    '' Added by Balabhuvana on 11-Feb-2020

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunReconciliationMissListReport(ByVal paramlist As String, ByVal format As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ReconcMissingList", paramlist, format)
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
