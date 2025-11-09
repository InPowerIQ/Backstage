'' Purpose : Upcoming Commission Plan
'' User Controls used:
''
'' User Control Name                        Created By
'' ----------------------------------------------------------------------------------------
''  ucParties                               Vigneshwari
''================================================================================================
''   Who                    When                             What  
'' ----------            -----------                        ---------
'' Jaiyanthi P H         31-Aug-2015                         Initial
''
'' Jaiyanthi             23-Oct-2015                         Added Page_Unload Event  
''
'' Jaiyanthi P H         29-Feb-2016                         Restrict Tab Index after Print Button.Removed Custom validator for Carrier Drop Down
''
'' Divya Priya           13-Sep-2016                         To add style sheet
''
'' Poorna.K              24-Oct-2016                         To add Ajax Loading Panel
''
'' Sruthi V              29-Oct-2019                         Changed report path calling via new web service.
''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class Commission_UpcomingCommissionPlan
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
        TryCast(ucParties.FindControl("hfPartyType"), HiddenField).Value = "'COMM_CARR'"
        Dim rcbGroupParties As RadComboBox = TryCast(ucParties.FindControl("rcbParties"), RadComboBox)
        rcbGroupParties.OnClientSelectedIndexChanged = "rcbParties_OnClientSelectedIndexChanged"
        rcbGroupParties.OnClientDropDownClosed = "rcbGroupParties_OnClientDropDownClosed"
        rcbGroupParties.TabIndex = 1
        rcbGroupParties.Focus()
        rbPrintExcell.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        'Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunUpcomingCommissionPlan(ByVal paramList As String, ByVal destformat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CommUpcomingPlan", paramList, destformat)
        Return OutFileName
    End Function
    Protected Sub rbfile_Click(sender As Object, e As System.EventArgs) Handles rbfile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
