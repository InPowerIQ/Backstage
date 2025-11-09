'========================================================================
' Purpose : To Print Reconciliation By Status
''=======================================================================
''=======================================================================
'    Who                     When           What
''--------                  -------        ----------------------
'' Ramsekar.K               23-Dec-15       Initial 
''
'' Vijaya Vaishnavi.J.M     07-Sep-16       Added Ajax Loading Panel
''  Kasi Priyanka.V         01-Nov-19       Rdf to Trdx conversion and Report Calling path via ReportsWs webservice.
''======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Reconciliation_ReconciliationByStatus
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        Dim rcbGroup As RadComboBox = DirectCast(ucReconciliationGroup.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "Group_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = 3

        Dim rcbCarrier As RadComboBox = DirectCast(ucReconciliationCarrier.FindControl("rcbCarrier"), RadComboBox)
        rcbCarrier.OnClientSelectedIndexChanged = "Carrier_OnClientSelectedIndexChanged"
        rcbCarrier.OnClientDropDownClosed = "Carrier_OnClientDropDownClosed"
        rcbCarrier.TabIndex = 4
        rdpStartDate.Focus()
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    'Commented by Vijaya Vaishnavi.J.M
    'Protected Sub rbPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPrint.Click
    '    Dim rcbGroup As RadComboBox = DirectCast(ucReconciliationGroup.FindControl("rcbGroup"), RadComboBox)
    '    Dim rcbCarrier As RadComboBox = DirectCast(ucReconciliationCarrier.FindControl("rcbCarrier"), RadComboBox)

    '    Dim reportname As String = "bill_reconciliation_by_status"
    '    Dim paramlist As String = "+P_GRP_ID=" + rcbGroup.SelectedValue + "+P_CARRIER_PTY_ID=" + rcbCarrier.SelectedValue + "+P_BILL_START_DATE=" + Format(Convert.ToDateTime(rdpStartDate.SelectedDate), "MM-dd-yyyy") + "+P_BILL_END_DATE=" + Format(Convert.ToDateTime(rdpEndDate.SelectedDate), "MM-dd-yyyy") + "+P_BRH_STATUS=" + rcbStatus.SelectedValue
    '    report.RunReport(reportname, "PDF", paramlist)

    'End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    ''Added by Kasi Priyanka V on 01-NOV-2019 for changing Report calling path via ReportsWS webservice
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunReconciliationByStatusReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "BillReconciliationByStatus", param, "pdf")
        Return OutFileName
    End Function
End Class
