'========================================================================
' Purpose :Image Productivity - Summary/Details Report
''=======================================================================
''=======================================================================
'    Who               When           What
''--------            -------        ----------------------
'' Malathy           06-May-16         Initial 
''   
'' Nandhinidevi      13-sep-2016        Added Stylesheet
''
'' Vignesh Babu.S.S  06-Oct-2016        To Add Ajax Loading Panel. 
''
'' Sruthi G          17-Jan-2019        Changed Report calling path via ReportsWS webservice.
''=======================================================================
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS


Partial Class Claims_ImageProductivitySummaryReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    '' Updated by Vignesh Babu.S.S on 10-07-2016 To Add wsBackStage.asmx File and To Stop Tab Index 
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rdpFrom.Focus()
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ''Added by Sruthi G on 17-Jan-2019 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunImageProductivitySummaryReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "AttProductivity", ParamList, "pdf")
        Return OutFileName
    End Function

    '' Added by Vignesh Babu.S.S on 10-06-2016 to Retrieve The Report
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class

