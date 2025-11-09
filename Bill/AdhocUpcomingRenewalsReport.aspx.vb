'====================================================================================================================================
' Purpose : To Print Adhoc Upcoming Renewals Report

'  Who                  When                What
'' -------------        ------------        ---------
''  Rajesh P ,          09-Oct-2019         Initial
''  Sharan M R  
''  Madhumitha M        01-Nov-2019         To Show All Groups in GroupCombobox.
'====================================================================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports ReportsWS
Partial Class PM_AdhocUpcomingRenewalsReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage
    Dim con As New OracleConnection
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_OnDropDownClosed"
        rcbGroup.EmptyMessage = "All Groups"
        rcbGroup.TabIndex = 3
        rdpAsOnDate.Focus()
        rbGenerateReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunAdhocUpcomingRenewalsReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "AdhocUpcomingRenewalsReport", paramlist, "xlsx")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

