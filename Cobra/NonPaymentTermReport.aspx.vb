'================================================================================================================================
' Purpose : To Print Notification Report for Cobra.
''
''  User Control used:
''  =====================================
''  ucCobraGroup.ascx
''  =====================================
''
''   Who                 When           What
'' --------             -------        -------
''  Bala                23-Sep-15       Intial
''  Ramsekar.K          16-Feb-16       Revisit page and verify Document.   
''  Vignesh Babu.S.S    26-Oct-16       To Add Ajax Loading Panel.
''  Ramsekar.K          21-Jan-2020     For Member ID Changes.
''  Haris               19-Mar-2020     Calling TelerikReport (CobraNonPayment) From ReportsWS
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports ReportsWS
Imports System.Web.Services

Partial Class Cobra_NonPaymentTermReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rdpFromDate.Focus()
        Dim rcbGroup As RadComboBox = TryCast(ucCobraGroup.FindControl("rcbGroup"), RadComboBox)
        TryCast(ucCobraGroup.FindControl("hfCobraAdmin"), HiddenField).Value = "T"
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.TabIndex = 3
        rbGenerateReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    'Added by Haris on 19-Mar-2020 - Calling TelerikReport (CobraNonPayment) From ReportsWS'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunNonPaymentTermReport(ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "CobraNonPayment", paramList, "pdf")
        Return OutFileName
    End Function
    'Protected Sub rbGenerateReport_Click(sender As Object, e As System.EventArgs) Handles rbGenerateReport.Click
    '    Dim rcbGroup As RadComboBox = TryCast(ucCobraGroup.FindControl("rcbGroup"), RadComboBox)

    '    Dim reportname As String = "cobra_non_payment"
    '    Dim paramlist As String = "+P_grp_id=" + rcbGroup.SelectedValue + "+p_rep_loc_id=" + rcbReportingLocation.SelectedValue + "+p_pty_id=" + rcbSSN.SelectedValue + "+p_from_date=" + Format(Convert.ToDateTime(rdpFromDate.SelectedDate), "MM-dd-yyyy") + "+p_to_date=" + Format(Convert.ToDateTime(rdpToDate.SelectedDate), "MM-dd-yyyy")
    '    report.RunReport(reportname, "PDF", paramlist)
    'End Sub

    '' Added by Vignesh Babu.S.S on 10-26-2016 To Retrieve The Report File
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
