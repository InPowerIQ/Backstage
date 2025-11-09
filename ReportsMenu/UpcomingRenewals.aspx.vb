
'================================================================================================================================
' Purpose : To Print Upcoming Renewals

'    Who                        When            What
'' --------                     -------         -------
''  Saranya.R                   11-May-2016     Initial

''  prem k.k.                   20-Sep-16       Revisit Ajax Loading Panel Add

''  Swathy N , Keerthana D      06-Feb-2020     Changed Report calling path via ReportsWS web service

'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class ReportsMenu_UpcomingRenewals
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''if session expired redirect to welcome screen
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        sdsPlanTypCode.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        If Not Page.IsPostBack Then
            rdpAsOnDate.SelectedDate = Date.Today
            rdpAsOnDate.Focus()
            rntbUpcomingDays.Value = "15"
        End If
        Dim rcbGroup As RadComboBox = TryCast(ucCobraGroup.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        TryCast(ucCobraGroup.FindControl("hfCobraAdmin"), HiddenField).Value = "T"
        rcbGroup.TabIndex = "3"
        rcbGroup.Width = 140

        rbRenewalDistributionListEXCEL.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    ''Added by Swathy N & Keerthana D on 06-Feb-2020 for Changed Report calling path via ReportsWS web service.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunUpcomingRenewalsReport(ByVal param As String, ByVal RptFormat As String, ByVal trdxname As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSOBj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSOBj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", trdxname, param, RptFormat)
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
