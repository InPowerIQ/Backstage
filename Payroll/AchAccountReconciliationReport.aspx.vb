

'=======================================================================
' Purpose : To  Report in the ACH Account Reconciliation 
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar       20-Aug-2015    Initial 
'' K.Ramsekar           18-Nov-2015    Set Default Date and Alignment Changes. 
'' k.k.prem kumar       23.Nov-2015    Change vb.side excel to delimedtedata_only 
'' K.Ramsekar           21-Mar-2016    Implemented welcome screen rebind. Remove unwanted codes.
'' K.Ramsekar           07-Sep-2016    Fixed Date validation (GreaterThanEqual). Implement Loading panel for Report Generation. 
'' M.Ushanandhini       13-Sep-2016    To add Stylesheet  
'' Monica B             11-Jan-2021    Changed report Calling path via ReportsWS webservice.
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Payroll_Ach_Account_Reconciliation
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rdpFromDate.Focus()
        rbReport.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")

        If Not Page.IsPostBack Then
            rdpFromDate.SelectedDate = Date.Today.AddDays(-10)
            rdptoDate.SelectedDate = Date.Today
        End If
    End Sub
    ' Added by Monica B on 11-Jan-2021 for Rdf to Trdx conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunAchAccountReconciliationReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "AchBankAccRecon", paramlist, "xlsx")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
