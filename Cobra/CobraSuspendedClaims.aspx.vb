'=================================================================================================================================
' Purpose : To Print COBRA Suspended Claims Report.
''
'' ================================================================================================================================
'' User control used for this page
'' ucCobraGroup
''
'   Who             When           What
'' --------        -------        -------
''  RamSekar       29-Sep-15       Initial
''  
''  Saranya.A      25-Jan-16       Revisit
''
'' Reshma.R        26-Oct-2016     Add Ajax Loading Panel
''
'' Praveen Kumar S 09-Jul-2019     To add common stylesheet and Alignment changes
''
'' Ramsekar.K      21-Jan-2020     For Member ID Changes.  
''
'' Haris         20-Feb-2020    Calling TelerikReport (CobraSuspendedClm) From ReportsWS
''=================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Cobra_CobraSuspendedClaims
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rdpAsOfDate.Focus()
        Dim rcbGroup As RadComboBox = TryCast(ucCobraGroup.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "Group_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = 2
        TryCast(ucCobraGroup.FindControl("hfCobraAdmin"), HiddenField).Value = "T"
        rbReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    'Added by Haris on 20-Feb-2020  - Calling TelerikReport (CobraSuspendedClm) From ReportsWS'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCobraSuspendedClaimReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "CobraSuspendedClm", paramlist, "pdf")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
