'=====================================================================================
'' Purpose : Network Payments Report .

''   Who                    When                What  
'' ----------            -----------           -------
''  Vijayalakshmi.R.S     10-May-2016           Initial
''
''  Nandhinidevi          13-sep-2016           Added Stylesheet
''
''  Nandhinidevi          6-oct-2016            Added a Ajax Loading Panel
''
''  Meena                 10-Jun-2020           Modified in RDF Report calling and Remove the all optional parameters and their conditions
''
''  Shalini K             09-Jul-2020           RDF to Trdx conversion and Report Calling path via ReportsWS webservice (NetworkFeesSF) 
''                                              Removed P_SELF_FUNDED_OVER_PAY parameter in page and TRDX report.
''
''  Bala N                25-Aug-2020           RDF to Trdx conversion - Report Calling via ReportsWS webservice (NetworkFeesForCigna)
'====================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports ReportsWS

Partial Class Claims_NetworkPaymentsReport
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Not Page.IsPostBack Then
            rdpPaidPeriodFrom.Focus()
        End If
        rbPrintCigna.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ''called NetworkFeesSF report in below method by Shalini K on  09-Jul-2020 
    ''called NetworkFeesForCigna report in below method by Bala N on 25-Aug-2020
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunNetworkPaymentsReport(ByVal reportname As String, ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportname, paramList, "PDF")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
