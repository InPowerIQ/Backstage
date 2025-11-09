''========================================================================
' Purpose : To Generate a Report for Headcount State.
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Palani. R           01-Jun-16        Initial 
''
'' Ushanandhini M      28-Sep-16        To add Ajax Loading Panel
''
'' Jeevitha T,
'' Anisha A            06-Feb-2020      Trdx Report Calling Via New Webservice. 
''========================================================================

Imports System.Web.Services
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports ReportsWS
Imports System.Data
Partial Class ReportsMenu_HeadcountByState
    Inherits System.Web.UI.Page
    Dim l_sqlConnString As New ConnString
    Dim report As New wsBackStage


    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        sdsHCTreaty.ConnectionString = l_sqlConnString.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsHCPlanType.ConnectionString = l_sqlConnString.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        Dim rcbGroup As RadComboBox = TryCast(ucGrpForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroupOnClientDropDownClosed"

        rcbGroup.Width = 160
        rcbGroup.TabIndex = 3
        rcbHCTreaty.Focus()
        rbGenReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunHeadCountByStateReport(ByVal format As String, ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "RptHcBystate", paramlist, format)
        Return OutFileName
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
