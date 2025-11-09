'=======================================================================================================================================
' Purpose : To Print ClaimAnt Age Analysis report

'    Who              When            What
'' --------         -------          -------
''  Saranya.R       20-Jun-2016       Initial
''
''  Poorna.K        15-Sep-2016       Add Ajax Panel
''
''  Naveen Kumar S  22-Aug-2019       Report calling path via ReportsWS webservice in the pages
''
'' Naveen Kumar S   13-Feb-2020       Changed the page method ClaimAntageAnalysis To ClaimAntAgeAnalysis.
'' =====================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class ReportsMenu_ClaimAntAgeAnalysis
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''if session expired redirect to welcome screen
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroupSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        '   rcbGroup.OnClientKeyPressing = "rcbGroup_OnClientKeyPressing"
        rcbGroup.TabIndex = "1"
        rcbGroup.Width = 140
        rcbGroup.Focus()
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ' Added by Naveen Kumar S on  22-Aug-2019 for Rdf to Trdx conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function ClaimAntAgeAnalysis(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ClaimantAgeAnalysis", param, "Pdf")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
