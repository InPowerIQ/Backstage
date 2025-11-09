'================================================================================================================================
' Purpose : Unapplied Receipts Report for Account.

'   Who             When           What
'' --------        -------        -------
''  Saranya. A,    03-Nov-15       Intial
''  Karthik
''
''  Karthik        08-Jul-16       Revisit.
''  
''  Rubina. A      15-Feb-2019     Added Excel Button to view the report in xlsx format and changed the Print button to PDF button.
''  Meena B        09-July-2020    Rdf to Trdx Conversion and TrdxReport calling via New Webservice call(PDF)
'' ==============================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Account_UnappliedReceiptsReport
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~\wsBackStage.asmx"))
        If Not Page.IsPostBack Then
            rdpFromDate.Focus()
            rbExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    ''Added by Meena B (07-07-2020) for Reports Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunUnappliedReport(ByVal format As String, ByVal param As String) As String
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        Dim OutFileName As String = ""
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "Unapplied", param, format)
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
