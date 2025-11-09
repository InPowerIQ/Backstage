'================================================================================================================================
' Purpose : To Print Bill Reconciliation summary Report.

'   Who                       When           What
'' --------                 -------        -------
''  Ramsekar.K              15-Dec-15       Initial

''  Vijaya Vaishnavi.J.M    02-Sep-16       Added Ajax Loading Panel    
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO

Partial Class Reconciliation_BillReconciliationSummary
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Dim rcbGroup As RadComboBox = TryCast(ucReconciliationGroup.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "Group_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGrp_OnClientDropDownClosed"
        rcbGroup.TabIndex = 1
        rcbGroup.Focus()

        Dim rcbCarrier As RadComboBox = DirectCast(ucReconciliationCarrier.FindControl("rcbCarrier"), RadComboBox)
        rcbCarrier.OnClientSelectedIndexChanged = "Carrier_OnClientSelectedIndexChanged"
        rcbCarrier.OnClientDropDownClosed = "Carrier_OnClientDropDownClosed"
        rcbCarrier.TabIndex = 2
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsBillReconSummary.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
    End Sub
    'Commented by Vijaya Vaishnavi.J.M
    'Protected Sub rbPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPrint.Click
    '    Dim rcbGroup As RadComboBox = TryCast(ucReconciliationGroup.FindControl("rcbGroup"), RadComboBox)
    '    Dim rcbCarrier As RadComboBox = DirectCast(ucReconciliationCarrier.FindControl("rcbCarrier"), RadComboBox)

    '    Dim reportname As String = "carrier_premium_stmt"
    '    Dim paramlist As String = "+P_GRP_ID=" + rcbGroup.SelectedValue + "+P_CARRIER_PTY_ID=" + rcbCarrier.SelectedValue + "+P_BILL_START_DATE=" + Format(Convert.ToDateTime(rdpStartDate.SelectedDate), "MM-dd-yyyy") + "+P_BILL_END_DATE=" + Format(Convert.ToDateTime(rdpEndDate.SelectedDate), "MM-dd-yyyy") + "+P_BRH_STATUS=" + rcbStatus.SelectedValue
    '    report.RunReport(reportname, "PDF", paramlist)

    'End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
