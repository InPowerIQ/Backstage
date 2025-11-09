'================================================================================================================================
' Purpose : To view Flex Election Summary of Group
' This page using (ucGroupforGrid.ascx) Usercontrol
' Modification history
'
' Who              When           What
''--------        -------        -------
''Siddharth      30-Nov-15        Intial
''Anandhi
''Uma            25-Jan-16        Tab Index Changes for Button
''Sethu. A       12-Feb-16        ToolTip Implemented
''
''Poorna.K       13-Sep-16         Add StyleSheeet

''Shabitha.S     28-Oct-16         Added Ajax Loading Panel for PDF and Excel Buttons.

''Muthukaalai G  24-Aug-2019     To Change the report calling method from ReportsWS.
''===============================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class Flex_FlexElectionSummary
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_OnDropDownClosed"
        rcbGroup.TabIndex = "1"
        rcbGroup.Focus()
        rbExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    'Protected Sub rbPDF_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPDF.Click
    '    Dim report_name As String = "flex_election_rpt"
    '    Dim paramlist As String = "+P_GRP_ID=" + rcbGroup.SelectedValue + "+P_MASK_SSN=" & IIf(cbSSN.Checked = True, "Y", "N") & "+P_AS_OF_DATE=" + Format(rdpAsOfDate.SelectedDate, "dd-MMM-yyyy") + ""
    '    report.RunReport(report_name, "PDF", paramlist)
    'End Sub

    'Protected Sub rbExcel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbExcel.Click
    '    Dim report_name As String = "flex_election_rpt"
    '    Dim paramlist As String = "+P_GRP_ID=" + rcbGroup.SelectedValue + "+P_MASK_SSN=" & IIf(cbSSN.Checked = True, "Y", "N") & "+P_AS_OF_DATE=" + Format(rdpAsOfDate.SelectedDate, "dd-MMM-yyyy") + ""
    '    report.RunReport(report_name, "DELIMITEDDATA_ONLY", paramlist)
    'End Sub
    'Commented by Shabitha S (28-Oct-16)
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfparam.Value)
    End Sub
    '' Added by Muthukaalai G on 24-Aug-2019 - To Change the report calling method
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFlexElectionRptReport(ByVal trdxFormat As String, ByVal trdxParamlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "FlexElectionRpt", trdxParamlist, trdxFormat)
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
