'========================================================================================
' Purpose : To Generate Benefit Analysis Report.

'   Who              When            What
'' --------         -------         -------
'' Kavikumar        13-Jun-2016     Initial           
''
'' prem              09-Sep-2016     Revisit Ajax Loading Panel Changed
''
'' Kavitha N        17-Jan-2019     Rdf to Trdx Conversion and TrdxReport calling via New Webservice call 
'' ======================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS
Partial Class ReportsMenu_BenefitAnalysis
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Dim rcbGroup As RadComboBox = TryCast(ucGrpForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientTextChange = "rcbGroup_OnClientTextChange"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"

        rcbGroup.Width = 120
        rcbGroup.TabIndex = 1
        rcbGroup.Focus()
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ''Added by kavitha N on(08-19-2019)  - RDF to Trdx Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunBenefitAnalysisReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "BenefitAnalysis", paramlist, "PDF")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
