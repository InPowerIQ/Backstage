'' Purpose : Group By Agent Report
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
'' Jaiyanthi P H         29-Feb-2016                         Restrict Tab Index after Print Button..Removed Custom validator for Agent Drop Down.
''
'' Divya Priya           13-Sep-2016                        To add style sheet
''
'' Vignesh Babu.S.S      24-Oct-2016                        To Add Ajax Loading Panel in Print Button To Generate The Report 
''
'' Sruthi V              12-Nov-2019                        Changed the report Calling method for trdx report(CommGroupByAgent).
''
'' Yohapriya S           31-Mar-2020                        Added Excel report option.
''==================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports ReportsWS

Partial Class Commission_GroupByAgentReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rbGroupByAgentPrintPdf.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
        TryCast(ucParties.FindControl("hfPartyType"), HiddenField).Value = "'AGN','BRO'"
        Dim rcbGroupParties As RadComboBox = TryCast(ucParties.FindControl("rcbParties"), RadComboBox)
        rcbGroupParties.OnClientSelectedIndexChanged = "rcbParties_OnClientSelectedIndexChanged"
        rcbGroupParties.OnClientDropDownClosed = "rcbParties_OnClientDropDownClosed"

        '' Updated By Vignesh Babu.S.S on 10-24-2016 To Add Focus and Tab Index
        rcbGroupParties.TabIndex = 1
        rcbGroupParties.Focus()
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    'Protected Sub rbGroupByAgentPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGroupByAgentPrint.Click
    '    Dim partyId As String = TryCast(ucParties.FindControl("rcbParties"), RadComboBox).SelectedValue
    '    Dim AsofDate As String = rdpDate.SelectedDate
    '    Dim reportName As String = "comm_group_by_agent"
    '    Dim paramList As String = "+P_AGENT_PTY_ID=" + partyId + "+P_AS_OF_DATE=" + AsofDate
    '    report.RunReport(reportName, "PDF", paramList)
    'End Sub

    '' Added by Vignesh Babu.S.S on 10-24-2016 To Retrieve The Report File
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunGroupByAgentReport(ByVal paramList As String, ByVal DestFormat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CommGroupByAgent", paramList, DestFormat)
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
