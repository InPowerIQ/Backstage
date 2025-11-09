'================================================================================================================================
' Purpose : To Print COBRA Rejected Claim Details / COBRA.

'   Who             When           What
'' --------        -------        -------
''  RamSekar       30-Sep-15       Initial
''
''  Bala.A         09-Feb-16       Revisit
''
''  Poorna.K       26-Oct-16       To add Ajax Loading Panel
''
''  Vijay.B        09-Jul-19       To Add Common Stylesheet And Alignment Changes
''
'' Praveen Kumar S,02-Aug-2019     Calling CobraRejectedClaimsReport from ReportsWS 
'' Bilal J

'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class Cobra_RejectedClaimDetails
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rcbCobraSSN.Focus()
        rcbCobraSSN.TabIndex = 1
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rbfile_Click(sender As Object, e As System.EventArgs) Handles rbfile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    'Added - Calling TelerikReport (CobraRejectedClaimsReport) from ReportWS 02-Aug-2019 Praveen Kumar S & Bilal J
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCobraRejectedClaimsReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "CobraRejectedClaimsRep", paramlist, "pdf")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
