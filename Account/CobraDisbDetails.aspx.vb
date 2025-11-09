'================================================================================================================================
' Purpose : Report for Cobra Disbursements.

'   Who             When           What
'' --------        -------        -------
''  Karthik       21-Dec-15       Intial
''
''  Karthik       06-Sep-16       Revisit, loading panel changes.
''
''  Madan S       31-Dec-2019     Telerik report conversion
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class Account_CobraDisbDetails
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        rcbGroup.TabIndex = 3
        TryCast(ucGroupForGrid.FindControl("hfAddWhere"), HiddenField).Value = "AND g.cobra_admin='T'"
        If Not Page.IsPostBack Then
            rcbDisbType.Focus()
            rbViewDisb.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCobraDisbDetailsReport(ByVal trdxParam As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CobraReimbDetail", trdxParam, "pdf")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
