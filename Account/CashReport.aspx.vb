'================================================================================================================================
' Purpose : Report for cash flow.

'   Who             When           What
'' --------        -------        -------
''  Karthik        25-Dec-15       Intial
''  
''  Karthik        19-Sep-16       Revisit, Loading panel changes.
''
''  Anusha S       05-Dec-18        Changed Report calling path via ReportsWS webservice and code alignment. 
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class Account_CashReport
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbTreaty As RadComboBox = TryCast(ucTreaties.FindControl("rcbTreaties"), RadComboBox)
        rcbTreaty.OnClientSelectedIndexChanged = "rcbTreaty_OnClientSelectedIndexChanged"
        rcbTreaty.OnClientBlur = "rcbTreaty_OnClientBlur"
        rcbTreaty.Width = 250
        rcbTreaty.TabIndex = 2
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        rcbGroup.TabIndex = 3
        If Not Page.IsPostBack Then
            rcbRepType.Focus()
            rbGenerateReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    'Added by Anusha S on 05-Dec-2018 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCashReport(ByVal Format As String, ByVal Param As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CashReport", Param, Format)
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
