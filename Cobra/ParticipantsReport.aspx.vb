'================================================================================================================================
'' Purpose : To Print Notification Report for Cobra.
''
''  User Controls used:
'' =======================================
''  ucGroupForGrid.ascx
''  ucReportingLocation.ascx
'' =======================================
''  Who                 When           What
'' --------           -------        -------
''  Bala              23-Sep-15       Intial.
''  Siddharth.R       18-Jan-16       Rework on this page.
''  Ramsekar.K        12-Feb-16       Revisit page and verify Document.  
''  Vignesh Babu.S.S  25-Oct-16       To Add Ajax Loading Panel in Generate Report Button
''  Nathiya           05-Mar-18       To add from date and to date instead of as of date.
''  Haris             29-Jun-2020     Rdf to Trdx conversion
''  Haris             25-Aug-2020     Reverted rdf to trdx conversion 
''  Haris             26-Aug-2020     To implement rdf to trdx conversion and removed commented lines
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports ReportsWS

Partial Class Cobra_ParticipantsReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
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
        rbGenerateReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    'Added by Haris on 26-Aug-2020 - Calling TelerikReport (CobraParticipantRep) From ReportsWS'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCobraParticipantReport(ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "CobraParticipantRep", paramList, "pdf")
        Return OutFileName
    End Function
    '' Added by Vignesh Babu.S.S on 10-25-2016 To Retrieve The Report File
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
