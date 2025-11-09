'================================================================================================================================
' Purpose : To Print Notification Report for Cobra.

'   Who                 When           What
'' --------            -------        -------
''  Bala              29-Sep-15       Intial
''  Saranya           02-19-2016      Revisit
''  Vignesh Babu.S.S  10-26-2016      To Add Ajax Loading Panel while Generating Report
''  Ramsekar.K        01-22-2020      For Member ID Changes.    
''  Muthukaalai G,    03-02-2020      To Change the report calling method from ReportsWS
''  Monica V K
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class Cobra_ParticipantBreakDown
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        TryCast(ucGroupForGrid.FindControl("hfCobraAdmin"), HiddenField).Value = "T"
        rcbGroup.OnClientSelectedIndexChanged = "Group_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = 1
        rcbGroup.Focus()
        rbGenerateReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    'Protected Sub rbGenerateReport_Click(sender As Object, e As System.EventArgs) Handles rbGenerateReport.Click
    '    Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
    '    Dim reportname As String = "cobra_pcp_pay_brk"
    '    Dim Paramlist As String = "+P_grp_id=" + rcbGroup.SelectedValue + "+p_rep_loc_id=" + rcbReportingLocation.SelectedValue + "+p_pty_id=" + rcbSSN.SelectedValue + "+p_from_date=" & rdpFromDate.SelectedDate & "+p_End_date=" & rdpToDate.SelectedDate & "+p_rec_from_date=" & rdpCheckFromDate.SelectedDate & "+p_rec_End_date=" & rdpCheckToDate.SelectedDate
    '    report.RunReport(reportname, "PDF", Paramlist)
    'End Sub

    '' Added By Vignesh Babu.S.S on 10-26-2016 To Retrieve the Report File 
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    'Added by Muthukaalai G On 02-Mar-2020) - Calling TelerikReport (CobraPcpPayBrk) From ReportsWS'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCobraPcpPayBrkReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "CobraPcpPayBrk", paramlist, "pdf")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
