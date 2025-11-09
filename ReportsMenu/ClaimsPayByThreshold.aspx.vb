' ''========================================================================
'' Purpose : To Generate report for Claims Pay By Threshold
' ''=======================================================================
' ''=======================================================================
' ''    Who                When            What
' '' -----------         -----------    ----------------------
' '' Saranya. K           07-12-2016        Initial 
'    Reshma.R             09-20-2016        To add Ajax Loading Panel
'    Eileen S             03-13-2020        Trdx Report Calling Via New Webservice Call
''======================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Data
Imports System.Web.Services

Partial Class ReportsMenu_ClaimsPayByThreshold
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rdpPeriodFromDate.Focus()
        rtbThersholdAmt.Text = "10000"
        lblAsOfDate.Text = DateTime.Today.ToString("MM-dd-yyyy")
        rbReport.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    <WebMethod(Enablesession:=True)>
    Public Shared Function RunClaimsPayByThresholdReport(ByVal trdxparamlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "ClaimsPayOverThreshold", trdxparamlist, "pdf")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
