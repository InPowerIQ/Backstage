'' Purpose : Group By Carrier Report
''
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
'' Vigneshwari           14-Dec-2015                         Validation for As of date
''
'' Jaiyanthi P H         29-Feb-2016                         Restrict Tab Index after Print Button.Removed Custom validator for Carrier Drop Down
''
'' Divya Priya           13-Sep-2016                         To add style sheet
''
'' Vignesh Babu.S.S      21-Oct-2016                         To Add Ajax Loading Panel for Print Button
''
'' Keerthana D, 
'' Sangeetha K           19-Mar-2020                        Changed Report calling path via ReportsWS web service
''================================================================================================================================
Imports Telerik.Web.UI
Imports ReportsWS
Imports System.Web.Services
Imports System.Data.OracleClient

Partial Class Commission_GroupByCarrierReport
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
        rcbGroupParties.OnClientDropDownClosed = "rcbParties_OnClientDropDownClosed"

        '' Updated By Vignesh Babu.S.S on 10-21-2016 To Add Focus and Tab Index
        rcbGroupParties.TabIndex = "1"
        rcbGroupParties.Focus()

        rbGroupByCarrierPrint.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")

    End Sub
    ''Added by  Keerthana D on 19-Mar-2020 to Change Report calling path via ReportsWS web service.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunGroupByCarrierReport(ByVal Param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSOBj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSOBj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CommGroupByCarrier", Param, "xlsx")
        Return OutFileName
    End Function

    'Protected Sub rbGroupByCarrierPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGroupByCarrierPrint.Click
    '    Dim partyId As String = TryCast(ucParties.FindControl("rcbParties"), RadComboBox).SelectedValue
    '    Dim AsofDate As String = rdpDate.SelectedDate
    '    Dim reportName As String = "comm_group_by_carrier"
    '    Dim paramList As String = "+P_CARRIER_PTY_ID=" + partyId + "+P_AS_OF_DATE=" + AsofDate
    '    report.RunReport(reportName, "DELIMITEDDATA", paramList)
    'End Sub

    '' Added by Vignesh Babu.S.S on 10-21-2016 To Retrieve The Report File

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
