'================================================================================================================================
' Purpose : To Check Register Report for Account.

'   Who             When           What
'' --------        -------        -------
''  Saranya. A,    03-Nov-15       Intial
''  Karthik
''
''  Karthik        08-Jul-16       Revisit.
''
''  Gowtham RK     02-Jan-19       changed Report calling path via ReportsWS webservice.
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS


Partial Class Account_CheckregisterReport
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "Group_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = 2
        Dim rcbBankAcc As RadComboBox = TryCast(ucBankAccForGrid.FindControl("rcbBankAcc"), RadComboBox)
        rcbBankAcc.OnClientSelectedIndexChanged = "rcbBankAcc_OnClientSelectedIndexChanged"
        rcbBankAcc.OnClientDropDownClosed = "rcbBankAcc_OnClientDropDownClosed"
        rcbBankAcc.TabIndex = 1
        rcbBankAcc.Width = 150
        If Not Page.IsPostBack Then
            rcbBankAcc.Focus()
            rbGenerateExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    ''Added by Gowtham on 02-Jan-2019 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCheckRegisterReport(ByVal trdxparam As String, ByVal trdxformat As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ChkRegAcc", trdxparam, trdxformat)
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
