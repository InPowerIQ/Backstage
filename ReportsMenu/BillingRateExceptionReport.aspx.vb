'================================================================================================================================
' Purpose : To Generate Billing Rate Exception Report.

'   Who             When           What
'' --------        ---------        -------
'' Saranya.A      07/15/2016      Intial
''
'' Prem K.K.      09/27/2016      Revisit ajax loading added
'' 
''Jeevithamary T  12/03/2019      Report calling path via ReportsWS webservice in the pages.
''
''Jeevithamary T 08/26/2019      To assign  the hfDefaultToTrdx value.
''
'' ================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports ReportsWS
Partial Class ReportsMenu_BillingRateExceptionReport
    Inherits System.Web.UI.Page
    Dim wsBackstage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rdpEffectiveDate.Focus()
        rbReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

   

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunBillingRateExceptionReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "BillingRateException", ParamList, "PDF")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackstage.ShowBlobDirFile(hfReportName.Value)
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
