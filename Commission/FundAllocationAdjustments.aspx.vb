''Purpose  To Allocate Adjustments
''
''   Who                    When                What  
'' ----------            -----------           -------
'' Jaiyanthi             12-Oct-2015           Initial
''
'' Jaiyanthi             23-Oct-2015           Added Page_Unload Event  
''
'' Divya Priya           13-Sep-2016           To add style sheet
''
'' Poorna.K              10-21-2016            To add Ajax Loading Panel

'' J.Bilal               08-Jan-2019           Changed Report path calling from New Server and Added Button for Legacy and New Technology Report Calling
''================================================================================================================================
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS


Partial Class Commission_FundAllocationAdjustments
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''if session expired redirect to welcome screen
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbFundadjPrint.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCommFund() As String
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        Dim OutFileName As String = ""
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CommFaAdjTrns", "", "PDF")
        Return OutFileName
    End Function
    Protected Sub rbfile_Click(sender As Object, e As System.EventArgs) Handles rbfile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
