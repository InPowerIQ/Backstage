'================================================================================================================================
' Purpose : To Print COBRA Payment History Details.
''
''  User Control used:
''  =====================================
''      ucCobraGroup.ascx
''  =====================================
''
''   Who             When           What
'' --------        -------        -------
''  RamSekar       28-Sep-15       Initial
''  Ramsekar.K     17-Feb-16       Revisit page.
''
''  Freeda.S.N     26-Oct-16       To add Ajax Loading Panel
''
''  Ramsekar.K     21-Jan-2020     For Member ID Changes.  
''
''  Rama.G         09-Mar-2020       Calling CobraPaymentDetailsReport from ReportsWS also vertical alignment changes done.
'' ,Abinaya B
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Cobra_PaymentHistoryDetails
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rdpAsOfDate.Focus()
        Dim rcbGroup As RadComboBox = TryCast(ucCobraGroup.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.TabIndex = 2
        TryCast(ucCobraGroup.FindControl("hfCobraAdmin"), HiddenField).Value = "T"
        rbReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    'Added by Freeda.S.N(26-Oct-16) for Ajax Loading Panel
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    'Added - Calling TelerikReport (CobraPaymentDetail) From ReportsWS  09-Mar-2020   Rama G/Abinaya B
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCobraPaymentDetailReport(ByVal trdxfParam As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "CobraPaymentDetail", trdxfParam, "PDF")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
