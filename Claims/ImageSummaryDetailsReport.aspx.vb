'========================================================================
' Purpose : Image Summary/Details Report
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
'' Malathy          23-Mar-15        Initial 
''   
'' Nandhinidevi     13-sep-2016      Added Stylesheet
''
'' Freeda.S.N       05-sep-2016      To add Ajax Loading Panel 
''
'' Surya K          29-Jul-2020      Rdf to Trdx conversion and Report Calling path via ReportsWS webservice and added event for rdpFrom
''
'' Surya K          11-Nov-2020      To fix page Methos Calling Issue
''=======================================================================
Imports System.IO
Imports System.Web.Services
Imports Telerik.Web.UI
Imports ReportsWS
Partial Class Claims_ImageSummaryDetailsReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rdpFrom.Focus()
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    ''Commented by Freeda
    'Protected Sub rbPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPrint.Click
    '    Dim report As New wsBackStage
    '    Dim FromReceivedDate As String = rdpFrom.SelectedDate
    '    Dim UptoDate As String = rdpUpto.SelectedDate
    '    Dim RepBy As String = rcbReportBy.SelectedValue
    '    Dim DeatilReport As String = If(cbShowDeatilReport.Checked, "Y", "N")
    '    Dim reportname As String = "att_report"
    '    Dim paramlist As String = "+P_FROM_RECEIVED_DATE=" + FromReceivedDate + "+P_UPTO_RECEIVED_DATE=" + UptoDate + "+P_REP_TYPE=" + RepBy + "+P_REP_DETAIL_FLAG=" + DeatilReport
    '    report.RunReport(reportname, "PDF", paramlist)
    'End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    '' Added by Surya K on 29-Jul-2020 for changing report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunImageSummaryDetailsReport(ByVal ReportName As String, ByVal trdxParam As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                      HttpContext.Current.Session("login_pwd"), "BS", ReportName, trdxParam, "pdf")
        Return OutFileName
    End Function
End Class
