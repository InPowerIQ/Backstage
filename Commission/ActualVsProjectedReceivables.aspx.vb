'' Purpose : Actual Vs Projected Receivables
''User Controls used:
''
'' User Control Name                        Created By
'' ----------------------------------------------------------------------------------------
''  ucParties                               Vigneshwari
''================================================================================================
''
''   Who                    When                             What  
'' ----------            -----------                        ---------
'' Jaiyanthi             24-Sep-2015                         Initial
''
'' Jaiyanthi             23-Oct-2015                        Added Page_Unload Event   
''
'' Jaiyanthi             24-Mar-2016                        Set * for Mandatory Fields
''
'' Divya Priya           13-Sep-2016                        To add style sheet
''
'' Poorna.K              20-Oct-2016                        To add Ajax Loading Panel
''
'' Uma Maheswari K
'' , Monica B            24-Feb-2020                        Change report calling path via new webservice.
'====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class Commission_ActualVsProjectedReceivables
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))

        TryCast(ucParties.FindControl("hfPartyType"), HiddenField).Value = "'AGN','BRO'"
        Dim rcbGroupParties As RadComboBox = TryCast(ucParties.FindControl("rcbParties"), RadComboBox)
        rcbGroupParties.OnClientSelectedIndexChanged = "rcbParties_OnClientSelectedIndexChanged"
        rcbGroupParties.OnClientDropDownClosed = "rcbGroupParties_OnClientDropDownClosed"
        rcbGroupParties.TabIndex = "1"
        rcbGroupParties.Focus()
        rbPrint.TabIndex = "2"
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rbfile_Click(sender As Object, e As System.EventArgs) Handles rbfile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunActualVsProjectedReceivablesReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CommActualVsProjected", paramlist, "PDF")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

