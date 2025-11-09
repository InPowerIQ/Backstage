'================================================================================================================================
' Purpose : To Print Bill Reconciliation Details Report.

'   Who                       When           What
'' --------                 -------        -------
'' Yogesh                  28-Dec-15       Initial
''
'' Vijaya Vaishnavi.J.M    06-Sep-16       Added Ajax Loading Panel
''
'' Anisha A               19-Feb-2020      BillReconciliationDetails Report Rdf to trdx conversion for excel - rbActDtls_OnClientClicking() .
''
'' B.Renuka               03-Mar-2020      BillReconciliationDetails Report Rdf to trdx conversion for Pdf - rbRecDtls_OnClientClicking().
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Web.Services
Imports ReportsWS
Partial Class Reconciliation_BillReconciliationDetails
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim report As New wsBackStage


    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsReconECSBilTyp.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsReconStatus.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsUsrActStatus.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsRecChgCode.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        Dim rcbGroup As RadComboBox = TryCast(ucReconciliationGroup.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.TabIndex = 1
        rcbGroup.Focus()
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_OnClientDropDownClosed"
        rcbGroup.Width = 160

        Dim rcbCarrier As RadComboBox = DirectCast(ucReconciliationCarrier.FindControl("rcbCarrier"), RadComboBox)
        rcbCarrier.OnClientSelectedIndexChanged = "Carrier_OnClientSelectedIndexChanged"
        rcbCarrier.OnClientDropDownClosed = "Carrier_OnClientDropDownClosed"
        rcbCarrier.TabIndex = 2
        rcbCarrier.Width = 160
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbActDtls.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

    End Sub
    ' Added by Anisha A on  19-Feb-2020 for Rdf to Trdx conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function BillReconciliationDetailsXls(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CarrierReconActionDetail", param, "xlsx")
        Return OutFileName
    End Function
    ' Added by B.Renuka on  03-Mar-2020 for Rdf to Trdx conversion Pdf
    <WebMethod(EnableSession:=True)>
    Public Shared Function BillReconciliationDetailsPdf(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CarrierPaymentDetail", param, "pdf")
        Return OutFileName
    End Function
    'Commented by Vijaya Vaishnavi.J.M
    'Protected Sub rbRecDtls_Click(sender As Object, e As System.EventArgs) Handles rbRecDtls.Click
    '    Dim GrpId As String = hfGrpID.Value
    '    Dim CarPtyId As String = hfPtyId.Value
    '    Dim PlnTypId As String = rcbReconPlnTyp.SelectedValue
    '    Dim StartDate As String = Format(rdpRecStartDate.SelectedDate, "MM-dd-yyyy")
    '    Dim EndDate As String = Format(rdpRecEndDate.SelectedDate, "MM-dd-yyyy")
    '    Dim RecStatus As String = rcbReconStatus.Text
    '    Dim BilRecChgId As String = rcbRecChgCode.SelectedValue
    '    Dim UsrActStatus As String = rcbUsrActStatus.Text
    '    Dim CobraFlag As String = ""
    '    If cbCobraOnly.Checked = True Then
    '        CobraFlag = "+P_ECS_COBRA_FLAG=Y"
    '    End If
    '    Dim ECSBilType As String = rcbReconECSBilTyp.Text
    '    Dim FirstName As String = rtbRecFirstName.Text
    '    Dim LastName As String = rtbRecLastName.Text
    '    Dim reportName As String = "carrier_payment_detail"

    '    Dim paramList As String = "+P_GRP_ID=" + GrpId + "+P_CARRIER_PTY_ID=" + CarPtyId + "+P_PLN_TYP_ID=" + PlnTypId + "+P_BILL_START_DATE=" + StartDate + "+P_BILL_END_DATE=" + EndDate + "+P_BRH_STATUS=" + RecStatus + "+P_BIL_REC_CHG_ID=" + BilRecChgId + "+P_USER_ACTION_STATUS=" + UsrActStatus + CobraFlag + "+P_ECS_BILL_TYPE=" + ECSBilType + "+P_first_name=" + FirstName + "+P_last_name=" + LastName
    '    report.RunReport(reportName, "PDF", paramList)
    'End Sub

    'Protected Sub rbActDtls_Click(sender As Object, e As System.EventArgs) Handles rbActDtls.Click
    '    Dim GrpId As String = hfGrpID.Value
    '    Dim CarPtyId As String = hfPtyId.Value
    '    Dim PlnTypId As String = rcbReconPlnTyp.SelectedValue
    '    Dim StartDate As String = Format(rdpRecStartDate.SelectedDate, "MM-dd-yyyy")
    '    Dim EndDate As String = Format(rdpRecEndDate.SelectedDate, "MM-dd-yyyy")
    '    Dim RecStatus As String = rcbReconStatus.Text
    '    Dim BilRecChgId As String = rcbRecChgCode.SelectedValue
    '    Dim UsrActStatus As String = rcbUsrActStatus.Text
    '    Dim CobraFlag As String = ""
    '    If cbCobraOnly.Checked = True Then
    '        CobraFlag = "+P_ECS_COBRA_FLAG=Y"
    '    End If
    '    Dim ECSBilType As String = rcbReconECSBilTyp.Text
    '    Dim FirstName As String = rtbRecFirstName.Text
    '    Dim LastName As String = rtbRecLastName.Text
    '    Dim reportName As String = "carrier_recon_action_detail"


    '    Dim paramList As String = "+P_GRP_ID=" + GrpId + "+P_CARRIER_PTY_ID=" + CarPtyId + "+P_PLN_TYP_ID=" + PlnTypId + "+P_BILL_START_DATE=" + StartDate + "+P_BILL_END_DATE=" + EndDate + "+P_BRH_STATUS=" + RecStatus + "+P_BIL_REC_CHG_ID=" + BilRecChgId + "+P_USER_ACTION_STATUS=" + UsrActStatus + CobraFlag + "+P_ECS_BILL_TYPE=" + ECSBilType + "+P_first_name=" + FirstName + "+P_last_name=" + LastName
    '    report.RunReport(reportName, "DELIMITEDDATA+DELIMITED_HDR=NO", paramList)
    'End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
