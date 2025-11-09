'=============================================================================================
'' Purpose : To Generate Report Claim Details by Employer

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            22-Jun-2016           Initial
''
''  Poorna.K             19-Sep-2016           Add Ajax Panel
''
''  Nishanthi            29-sep-2017           To Add the CheckBox ( Mask SSN? ) for Report
''
''  Eileen S             12-Aug-2019           Adding optional parameter Injury date From and Injury date To
''
''  Kiruthiga S          27-Dec-2019           Rdf to Trdx Conversion and Report Calling via new webservice
''
''  Kiruthiga S          03-Nov-2020           Added timeout Property to Increase time while downloading trdx report
''  
''  Padmanaban R         11-Aug-2023           Added member_id column in rcbParties while downloading trdx report
'=============================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class ReportsMenu_ClaimDetailsByEmployer
    Inherits System.Web.UI.Page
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
        rcbGroup.TabIndex = 1
        rcbGroup.Focus()
        Dim rcbNetworks As RadComboBox = TryCast(ucCBNetworks.FindControl("rcbNetworks"), RadComboBox)

        rcbNetworks.Width = 130
        rcbNetworks.TabIndex = 10
        rcbNetworks.OnClientSelectedIndexChanged = "rcbNetworks_SelectedIndexChanged"
        rcbNetworks.OnClientTextChange = "rcbNetworks_OnClientTextChange"

        rbPrintPDF.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    '' Added By Kiruthiga S On 12-27-2019 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunClaimDetailsByEmployerReport(ByVal param As String, ByVal RptFormat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        ReportsWSObj.Timeout = "600000"
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ClaimDetByEmployer", param, RptFormat)
        Return OutFileName
    End Function
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
