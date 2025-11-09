'================================================================================================================================
' Purpose : To Print Benefit Analysis By type of service report

'    Who              When            What
'' --------         -------          -------
''  Saranya.R       14-Jun-2016       Initial
''
''  Freeda.S.N      20-sep-2016       To add AjaxLoading Panel
''
''  Deepika G       07-Jan-2019       Rdf to Trdx Conversion and TrdxReport calling via New Webservice call.
''
''  Deepika G       22-Apr-2020       Added Excel option and filter for FLEX and HRAPLUS claims.
'' ================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class ReportsMenu_BenefitAnalysisByTOS
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''if session expired redirect to welcome screen
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroupSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = "1"
        rcbGroup.Width = 140
        rcbGroup.Focus()
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    '' Deepika (08-27-2019)- RDF to Trdx Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunBenAnaByBenTypeReport(ByVal param As String, ByVal Format As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "BenAnaByBenType", param, Format)
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
