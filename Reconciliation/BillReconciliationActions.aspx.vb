'===============================================================================================================================================================================================
' Purpose : To Print Bill Reconciliation Action 
''==============================================================================================================================================================================================
''==============================================================================================================================================================================================
'    Who                      When           What
''--------                  -------        ----------------------
'' Saranya.A                28-Dec-15       Initial 
''
'' Vijaya Vaishnavi.J.M     07-Sep-16       Added Ajax Loading Panel
''
'' Naveen Kumar S           30-Jan-20       Report calling path via ReportsWS webservice in the pages
''
''==============================================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS
Partial Class Reconciliation_BillReconciliationActions
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsBillReconChangeCode.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsECSBillType.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsrcbUserActionStatus.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsrcbStatus.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim rcbGroup As RadComboBox = DirectCast(ucReconciliationGroup.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_OnClientDropDownClosed"
        rcbGroup.TabIndex = 1
        rcbGroup.Focus()
        Dim rcbCarrier As RadComboBox = DirectCast(ucReconciliationCarrier.FindControl("rcbCarrier"), RadComboBox)
        rcbCarrier.OnClientSelectedIndexChanged = "rcbCarrier_OnClientSelectedIndexChanged"
        rcbCarrier.OnClientDropDownClosed = "rcbCarrier_OnClientDropDownClosed"
        rcbCarrier.TabIndex = 2
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    'Comented by Vijaya Vaishnavi.J.M
    'Protected Sub rbPrint_Click(sender As Object, e As System.EventArgs) Handles rbPrint.Click
    '    Dim rcbGroup As RadComboBox = DirectCast(ucReconciliationGroup.FindControl("rcbGroup"), RadComboBox)
    '    Dim rcbCarrier As RadComboBox = DirectCast(ucReconciliationCarrier.FindControl("rcbCarrier"), RadComboBox)

    '    Dim Cobraflag As String = ""
    '    If chkCobra.Checked = True Then
    '        Cobraflag = "Y"
    '        Dim reportname As String = "carrier_bill_recon_action"
    '        Dim paramlist As String = "+P_GRP_ID=" + rcbGroup.SelectedValue + "+P_CARRIER_PTY_ID=" + rcbCarrier.SelectedValue + "+P_BILL_START_DATE=" + Format(Convert.ToDateTime(rdpStartDate.SelectedDate), "MM-dd-yyyy") + "+P_BILL_END_DATE=" + Format(Convert.ToDateTime(rdpEndDate.SelectedDate), "MM-dd-yyyy") + "+P_BRH_STATUS=" + rcbStatus.SelectedValue + "+P_BIL_REC_CHG_ID=" + rcbBilRecChgCode.SelectedValue + "+P_USER_ACTION_STATUS=" + rcbUserActionStatus.SelectedValue + "+P_ECS_COBRA_FLAG=" + Cobraflag + "+P_ECS_BILL_TYPE=" + rcbECSBillType.SelectedValue
    '        report.RunReport(reportname, "PDF", paramlist)
    '    Else
    '        Cobraflag = "N"
    '        Dim reportname As String = "carrier_bill_recon_action"
    '        Dim paramlist As String = "+P_GRP_ID=" + rcbGroup.SelectedValue + "+P_CARRIER_PTY_ID=" + rcbCarrier.SelectedValue + "+P_BILL_START_DATE=" + Format(Convert.ToDateTime(rdpStartDate.SelectedDate), "MM-dd-yyyy") + "+P_BILL_END_DATE=" + Format(Convert.ToDateTime(rdpEndDate.SelectedDate), "MM-dd-yyyy") + "+P_BRH_STATUS=" + rcbStatus.SelectedValue + "+P_BIL_REC_CHG_ID=" + rcbBilRecChgCode.SelectedValue + "+P_USER_ACTION_STATUS=" + rcbUserActionStatus.SelectedValue + "+P_ECS_BILL_TYPE=" + rcbECSBillType.SelectedValue
    '        report.RunReport(reportname, "PDF", paramlist)
    '    End If

    'End Sub
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Dim report As New wsBackStage
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    ' Added by Naveen Kumar S on  30-Jan-20  for Rdf to Trdx conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function CarrierBillReconAction(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CarrierBillReconAction", param, "PDF")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
