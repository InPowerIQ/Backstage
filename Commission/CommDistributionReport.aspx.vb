'' Purpose : Commission Distribution Report
''
''======================================================================================================================================
''   Who                    When                             What  
'' ----------            -----------                        ---------
'' Vijayalakshmi.R.S     31-Aug-2015                        Initial
''
'' Jaiyanthi             23-Oct-2015                        Added Page_Unload Event 
''
'' Jaiyanthi             24-Mar-2016                        Set * for Mandatory Fields
''
'' Divya Priya           13-Sep-2016                        To add style sheet
''
'' Freeda.S.N            21-Oct-2016                        To add AjaxLoading Panel
''
'' Pavithra D            08-Jan-2019                        Removed Agent combobox and added FromDate, ToDate to print report.
''                                                          Rdf to trdx conversion and Trdx Report calling path via new webservice call.
''=======================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Commission_CommDistributionReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rdpFromDate.Focus()
        rbCommPrint.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    'Added by Pavithra to Change Report path calling via New Webservice call
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCommDistributionReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CommDistributionSummary", paramlist, "PDF")
        Return OutFileName
    End Function

    'Added by Freeda.S.N for AjaxLoading panel in 21-oct-16
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
