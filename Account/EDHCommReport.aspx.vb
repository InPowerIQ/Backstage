'================================================================================================================================
' Purpose : Report for EDH Commission.

'   Who             When           What
'' --------        -------        -------
''  Karthik        21-Dec-15       Intial
''
''  Karthik        29-Sep-16       Revisit, Loading panel changes.
''
''  Sruthi V       07-May-20       Changed report path calling via new webservice.
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class Account_EDHCommReport
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        rcbGroup.TabIndex = 2
        If Not Page.IsPostBack Then
            rdpAsOfDate.Focus()
            rbGenerateReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunEDHCommReport(ByVal param As String, ByVal destformat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "EdhCommission", param, destformat)
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
