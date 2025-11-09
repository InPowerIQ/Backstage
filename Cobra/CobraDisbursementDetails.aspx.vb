'================================================================================================================================
' Purpose : To Print COBRA Disbursement Details / COBRA.

'    Who              When            What
'' --------         -------         -------
''  Revathi.G       30-Sep-15       Initial
''
''  Bala.A          20-Jan-16       Revisit
''
''  Freeda.S.N      26-Oct-16       To add Ajax Loading Panel
''
''  Ramsekar.K      17-Jan-2020     For Member ID changes.
''
''  Suresh Kannan.R 27-Feb-2020     Calling Cobra Disbursement Details Report from ReportsWS
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports ReportsWS
Imports System.Web.Services

Partial Class Cobra_CobraDisbursementDetails
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rdpReceiptFrom.Focus()
        Dim rcbGroup As RadComboBox = TryCast(ucCobraGroup.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = 3
        TryCast(ucCobraGroup.FindControl("hfCobraAdmin"), HiddenField).Value = "T"
        rbReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    'Commenetd by Freeda.S.N(26-Oct-16)
    'Protected Sub rbReport_Click(sender As Object, e As System.EventArgs) Handles rbReport.Click
    '    Dim rcbGroup As RadComboBox = TryCast(ucCobraGroup.FindControl("rcbGroup"), RadComboBox)

    '    Dim reportname As String = "cobra_disbursement_detail"
    '    Dim paramlist As String = "+P_grp_id=" + rcbGroup.SelectedValue + "+p_rep_loc_id=" + rcbReportingLocation.SelectedValue + "+p_pty_id=" + rcbSSN.SelectedValue + "+p_start_date=+p_end_date=+p_rcv_start_date=" + Format(Convert.ToDateTime(rdpReceiptFrom.SelectedDate), "MM-dd-yyyy") + "+p_rcv_end_date=" + Format(Convert.ToDateTime(rdpTo.SelectedDate), "MM-dd-yyyy")
    '    report.RunReport(reportname, "PDF", paramlist)
    'End Sub

    'Added by Freeda.S.N(26-Oct-16)
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    'Added - Calling TelerikReport (CobraDisbursementDetails) From ReportsWS on 27-Feb-2020 by Suresh Kannan.R'	
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCobraDisbursementDetailsReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "CobraDisbursementDetail", paramlist, "pdf")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

