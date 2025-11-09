'' Purpose : Recipient by Agency report
'' User Control Used
''
'' ucParties.ascx
''
''   Who                    When                What  
'' ----------            -----------            ---------
'' Vigneshwari           24-Sep-2015            Initial
''
'' Jaiyanthi             23-Oct-2015            Added Page_Unload Event,
'' Vignesshwari                                 rcbRecipient as optional parameter,Clear Recipient,Agency textbox if there is no selection
''
'' Vigneshwari           29-Feb-2016            Restrict tabindex after print button
''
'' Divya Priya           13-Sep-2016            To add style sheet
''
'' Poorna.K              19-Oct-2016            To add Ajax Panel
''
'' Pavithra D            29-MAR-2019            Rdf to trdx conversion and TRDX Report calling via new Webservice call.
'====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Commission_RecipientByAgencyRpt
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rcbParties.Focus()
        rbRunReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    'Added by Pavithra D on 29-MAR-2019 for Rdf to trdx conversion and TRDX Report calling via new Webservice call.

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunRecAgencyRptReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "RecipientByAgencyRep", paramlist, "xlsx")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class





