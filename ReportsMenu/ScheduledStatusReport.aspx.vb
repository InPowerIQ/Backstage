'=====================================================================================
'' Purpose :To Print Scheduled Status Report.

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   30-Jun-2016          Initial
''
''  Freeda                26-sep-2016          TO add AjaxLoading Panel
''
''  Swathy N              08-Aug-2019          Rdf to Trdx Conversion and Trdx Report calling via New Webservice call.

''  Swathy N              09-Mar-2020          Made changes in rbReport_OnClientClicked() for report conversion.
''====================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services
Imports ReportsWS
Partial Class ReportsMenu_ScheduledStatusReport
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim rcbGroup As RadComboBox
    Dim Report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        sdsReportCode.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        rcbGroup = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroupSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = "4"
        rcbGroup.Width = 130
        rdpFrmDate.Focus()
        rbReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        ''Added by Swathy N 08-08-2019.
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    '' Added By Swathy N On 08-08-2019 - New WebService Call For Report Conversion.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunScheduledStatusReport(ByVal trdxParam As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ScheduledStatus", trdxParam, "PDF")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbfile_Click(ByVal sender As Object, e As System.EventArgs) Handles rbfile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
