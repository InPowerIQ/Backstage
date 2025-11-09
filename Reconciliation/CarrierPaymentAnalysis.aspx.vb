'' Purpose : To Generate Carrier Payment Analysis
'' ------------------------------------------------------------------------------
''      Who                   When                What  
''   ----------             -----------          -------
''  Manimaran.M             29-Oct-2015         Initial
''
''  Vijaya Vaishnavi.J.M    14-Sep-16           Added Ajax Loading Panel
''
''  Jeevithamary T          01-13-2021          Rdf to Trdx conversion.
'' -------------------------------------------------------------------------------
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.IO
Imports System.Web.Services

Partial Class Reconciliation_CarrierPaymentAnalysis
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsStatus.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGrp As RadComboBox = TryCast(ucReconciliationGroup.FindControl("rcbGroup"), RadComboBox)
        rcbGrp.OnClientSelectedIndexChanged = "rcbGrpNum_OnClientSelectedIndexChanged"
        rcbGrp.OnClientDropDownClosed = "rcbGrp_OnClientDropDownClosed"
        rcbGrp.TabIndex = "1"
        rcbGrp.Focus()

        Dim rcbCarrier As RadComboBox = TryCast(ucReconciliationCarrier.FindControl("rcbCarrier"), RadComboBox)
        rcbCarrier.OnClientSelectedIndexChanged = "rcbCarrier_OnClientSelectedIndexChanged"
        rcbCarrier.OnClientDropDownClosed = "rcbCarrier_OnClientDropDownClosed"
        rcbCarrier.TabIndex = "2"

        rbprint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub
    'commented by Vijaya Vaishnavi.J.M
    'Protected Sub rbprint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbprint.Click
    '    Dim reportname As String = "carrier_premium_stmt"
    '    Dim paramlist As String = "+p_grp_id=" + hfGrpId.Value + "+p_carrier_pty_id=" + hfPtyId.Value + "+p_bill_start_date=" + Format(Convert.ToDateTime(rdpstartdate.SelectedDate), "MM-dd-yyyy") + "+p_bill_end_date=" + Format(Convert.ToDateTime(rdpenddate.SelectedDate), "MM-dd-yyyy") + "+p_brh_status=" + rcbstatus.SelectedValue
    '    report.RunReport(reportname, "PDF", paramlist)
    'End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCarrierPremiumStatement(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CarrierPremiumStmt", param, "PDF")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
