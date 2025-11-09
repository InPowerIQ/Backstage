'================================================================================================================================
' Purpose : To  Generate Report for refund request followup

'    Who              When            What
'' --------         -------          -------
''  Saranya.R       21-Jun-2016       Initial
''  Vignesh         14-Sep-2016       To Add Ajax Loading Panel.
''  Shabitha S      06-Sep-2017       Added Date Pickers for From Date and To date.
''  Sarulatha T S   13-Sep-2018       Changed report calling path via new web service
''  Sarulatha T S   17-Jan-2019       To change DesFormat xls to xlsx
''  Meena B,Eileen S 24-Feb-2020      Rdf to Trdx Conversion and TrdxReport calling via New Webservice call
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class ReportsMenu_RefundRequestFollowup
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''if session expired redirect to welcome screen
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub
    '' Added by Sarulatha (13-Dec-18) for Reports conversion
    '' Modified by Eileen S (15-May-20) for Reports Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunRefundRequestFollowupReport(ByVal format As String, ByVal trdxParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "RefundReqFollowup", trdxParamList, format)
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
