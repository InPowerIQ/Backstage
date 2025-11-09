''=====================================================================================
' Purpose : Commission/ Commission Statement
'' User Controls used:
''
'' User Control Name                        Created By
'' ----------------------------------------------------------------------------------------
''  ucParties                               Vigneshwari
''================================================================================================
''   Who                    When                         What  
'' ----------            -----------                    -------
'' Yogesh               09-Sep-2015                      Initial
''
'' Jaiyanthi            23-Oct-2015                      Added Page_Unload Event  
''
'' Jaiyanthi            03-21-2016                       Revisit- Restrict Tab Index after Print Button.
''
'' Divya Priya          13-Sep-2016                      To add style sheet

'' Reshma.R             19-Oct-2016                      To add Ajax Loading Panel
''
'' Yohapriya S,         04-Oct-2019                      Rdf to trdx conversion and Trdx Report calling path via new webservice call.
'' Pavithra D                                            (comm_sales_commission, comm_sales_commission_xls, comm_statement_summary)
''
'' Yohapriya S          12-Jun-2020                      Added excel option for comm_statement_summary report.
''
'' Pavithra D           18-Sep-2020                     Changed P_FOR_EXCEL as P_FOR_TRDX_EXCEL for CommSalesCommission
'=====================================================================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports ReportsWS

Partial Class Commission_CommissionStatement
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
        Dim rcbCommGroup As RadComboBox = TryCast(ucCommGroupForGrid.FindControl("rcbCommGroups"), RadComboBox)
        rcbCommGroup.Width = 300
        rcbCommGroup.TabIndex = 2

        TryCast(ucParties.FindControl("hfPartyType"), HiddenField).Value = "'AGN','BRO'"
        Dim rcbParties As RadComboBox = TryCast(ucParties.FindControl("rcbParties"), RadComboBox)
        rcbParties.OnClientSelectedIndexChanged = "rcbParties_OnClientSelectedIndexChanged"
        rcbParties.OnClientDropDownClosed = "rcbParties_OnClientDropDownClosed"
        rcbParties.Width = 200
        rcbParties.TabIndex = 3

        rbViewinXLS.TabIndex = "8"
        rbViewinXLS.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    'Protected Sub rbViewinPDF_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbViewinPDF.Click
    '    Dim CommGrpId As String = TryCast(ucCommGroupForGrid.FindControl("rcbCommGroups"), RadComboBox).SelectedValue
    '    Dim PtyId As String = TryCast(ucParties.FindControl("rcbParties"), RadComboBox).SelectedValue
    '    Dim StartDate As String = rdpStateStartDate.SelectedDate
    '    Dim EndDate As String = rdpStateEndDate.SelectedDate
    '    Dim reportName As String = ""
    '    If rcbReportType.SelectedValue = "D" Then
    '        reportName = "comm_sales_commission"
    '    Else
    '        reportName = "comm_statement_summary"
    '    End If
    '    Dim paramList As String = "+P_START_DATE=" + StartDate + "+P_END_DATE=" + EndDate + "+P_RECIPIENT_PTY_ID=" + PtyId + "+P_COMM_GRP_ID=" + CommGrpId
    '    report.RunReport(reportName, "PDF", paramList)
    'End Sub

    'Protected Sub rbViewinXLS_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbViewinXLS.Click
    '    Dim CommGrpId As String = TryCast(ucCommGroupForGrid.FindControl("rcbCommGroups"), RadComboBox).SelectedValue
    '    Dim PtyId As String = TryCast(ucParties.FindControl("rcbParties"), RadComboBox).SelectedValue
    '    Dim StartDate As String = rdpStateStartDate.SelectedDate
    '    Dim EndDate As String = rdpStateEndDate.SelectedDate
    '    Dim reportName As String = ""
    '    If rcbReportType.SelectedValue = "D" Then
    '        reportName = "comm_sales_commission_xls"
    '        Dim paramList As String = "+P_START_DATE=" + StartDate + "+P_END_DATE=" + EndDate + "+P_RECIPIENT_PTY_ID=" + PtyId + "+P_COMM_GRP_ID=" + CommGrpId
    '        report.RunReport(reportName, "DELIMITEDDATA+DELIMITED_HDR=NO", paramList)
    '    Else
    '        reportName = "comm_statement_summary"
    '        Dim paramList As String = "+P_START_DATE=" + StartDate + "+P_END_DATE=" + EndDate + "+P_RECIPIENT_PTY_ID=" + PtyId + "+P_COMM_GRP_ID=" + CommGrpId
    '        report.RunReport(reportName, "PDF", paramList)
    '    End If


    'End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCommStatementSummaryRpt(ByVal paramlist As String, ByVal reportname As String, ByVal destFormat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportname, paramlist, destFormat)
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
