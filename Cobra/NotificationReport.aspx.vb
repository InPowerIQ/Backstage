'================================================================================================================================
' Purpose : To Print Notification Report for Cobra.
''  User Controls used:
'' ======================================
''  ucGroupForGrid.ascx
''  ucReportingLocation.ascx
'' ======================================
''   Who                 When           What
'' --------             -------        -------
''  RamSekar            22-Sep-15       Initial
''  Ramsekar            10-Feb-16       Revisit page and verify Document.  
''  Vignesh Babu.S.S    24-Oct-16       To Add Ajax Loading Panel in Print Button.
''  Sathish kumar.S     05-Jul-19       To Add Common Stylesheet.
''  Kowsalya L          14-Jan-20       Calling CobraNotificationReport From ReportsWS and Alignment Changes
''  Kowsalya L          26-Feb-20       To fix the error in paramlist while downloading a report.
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports ReportsWS

Partial Class Cobra_NotificationReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.TabIndex = 1
        rcbGroup.Focus()
        Dim rcbReportingLocation As RadComboBox = TryCast(ucReportingLocation.FindControl("rcbReportingLocation"), RadComboBox)
        rcbReportingLocation.OnClientSelectedIndexChanged = "rcbReportingLocation_OnClientSelectedIndexChanged"
        rcbReportingLocation.OnClientDropDownClosed = "rcbReportingLocation_OnClientDropDownClosed"
        rcbReportingLocation.TabIndex = 2
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    'Protected Sub rbPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPrint.Click
    '    Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
    '    Dim rcbRepLoc As RadComboBox = TryCast(ucReportingLocation.FindControl("rcbReportingLocation"), RadComboBox)

    '    Dim reportname As String = "cobra_notifi_let_rep"
    '    Dim paramlist As String = "+P_GRP_ID=" + rcbGroup.SelectedValue + "+P_REP_LOC_ID=" + rcbRepLoc.SelectedValue + "+P_FROM_DT=" + Format(Convert.ToDateTime(rdpFromDate.SelectedDate), "MM/dd/yyyy") + "+P_TO_DT=" + Format(Convert.ToDateTime(rdpToDate.SelectedDate), "MM/dd/yyyy")
    '    report.RunReport(reportname, "PDF", paramlist)
    'End Sub

    '' Added by Vignesh Babu.S.S on 10-24-2016 To Retrieve The Report File
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    'Added - Calling TelerikReport (CobraNotificationReport) From ReportsWS  02-Aug-2019   kowsalya L'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCobraNotificationReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "CobraNotifiLetRep", paramlist, "pdf")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
