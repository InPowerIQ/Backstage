'================================================================================================================================
' Purpose : To Print Open Enrollment Report.

'   Who             When           What
'' --------        ---------        -------
'' Saranya.A      06/02/2016      Intial
'  Ruba P ,       27/02/2020      Trdx report calling Via New WebService Call
'  Keerthana D
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class ReportsMenu_OpenEnrollmentReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "Group_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = 1
        rcbGroup.Focus()
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        'added by Ruba P  27-Feb-2020'
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    'Added - Calling TelerikReport (OpenEnrollment) From ReportsWS  02-Feb-2020  Ruba P'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunOpenEnrollmentReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "OpenEnrollment", paramlist, "pdf")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
