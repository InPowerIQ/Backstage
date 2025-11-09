''========================================================================
' Purpose : To Generate Profit and Loss Report.
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Saranya. K           07-11-16        Initial 
''
'' poorna.K             09-22-16        To add Ajax Panel

'' Sabintaj J           08-21-2019    Rdf to Trdx Conversion and TrdxReport calling via New Webservice call.
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services
Partial Class ReportsMenu_ProfitandLoss
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbPayrollGroups As RadComboBox = TryCast(FromGroups.FindControl("rcbGroup"), RadComboBox)
        Dim rcbPayrollToGroups As RadComboBox = TryCast(ToGroups.FindControl("rcbGroup"), RadComboBox)

        rcbPayrollGroups.OnClientSelectedIndexChanged = "FromGroup_SelectedIndexChanged"
        rcbPayrollGroups.OnClientDropDownClosed = "FromGroup_DropDownClosed"
        rcbPayrollToGroups.OnClientSelectedIndexChanged = "ToGroup_SelectedIndexChanged"
        rcbPayrollToGroups.OnClientDropDownClosed = "ToGroup_DropDownClosed"
        rcbPayrollGroups.TabIndex = "1"
        rcbPayrollGroups.Focus()
        rcbPayrollToGroups.TabIndex = "2"

        rbReport.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    ''Added by Sabintaj J on 08-21-2019 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunUwPremiumLagClaimReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "UwPremiumLagClaim", ParamList, "pdf")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
