'================================================================================================================================
' Purpose : To Generate CIGNA – C4/DED600 List  .

'   Who                      When           What
'' --------                  -------        -------
''  Sabintaj J              13-Oct-2020       Initial
''
''  Roselin Monica J        20-Oct-2021       Changed the CignaC4Ded600List file name as RxClaimsList in RunCignaC4DED600ListReport function.
'' ================================================================================================================================

Imports System.Web.Services
Imports ReportsWS
Imports System.Data.OracleClient
Imports Telerik.Web.UI

Partial Class Claims_CignaC4DED600List
    Inherits System.Web.UI.Page
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroupDropDownClosed"
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCignaC4DED600ListReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "RxClaimsList", param, "TABTXT")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
