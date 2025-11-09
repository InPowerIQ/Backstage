'=====================================================================================
'' Purpose : To Generate Report Claim Details By Provider

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            17-Jun-2016           Initial
''
''  Poorna.K             16-Sep-2015           Add Ajax Panel
''
'' Vijayalakshmi         18-Nov-2016           Remove btnReport code.
''
'' Karthika R            16-Jun-2020           Rdf to Trdx Conversion and Report Calling via new webservice 
'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS
Partial Class ReportsMenu_ClaimDetailsByProvider
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim Report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsReportClaims.asmx"))

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientTextChange = "rcbGroup_OnClientTextChange"
        rcbGroup.Width = 130
        rcbGroup.TabIndex = 4
        rtbProviderTIN.Focus()

        Dim rcbNetworks As RadComboBox = TryCast(ucCBNetworks.FindControl("rcbNetworks"), RadComboBox)

        rcbNetworks.Width = 130
        rcbNetworks.TabIndex = 7
        rcbNetworks.OnClientSelectedIndexChanged = "rcbNetworks_SelectedIndexChanged"
        rcbNetworks.OnClientTextChange = "rcbNetworks_OnClientTextChange"

        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    '' Added By Karthika R On 06-16-2020 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunClaimDetailsByProvider(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ClaimDetByProvider", param, "PDF")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
