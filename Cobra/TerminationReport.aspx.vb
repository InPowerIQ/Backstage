'================================================================================================================================
' Purpose : To Print COBRA Termination Report.
''
''  User Controls used:
'' ======================================
''  ucGroupForGrid.ascx
''  ucReportingLocation.ascx
'' ====================================== 
'   Who             When           What
'' --------        -------        -------
''  RamSekar.K     24-Sep-15       Initial
''
''  Siddharth.R    20-Jan-16       Rework on this page
''
''  Ramsekar.K     12-Feb-16       Implemented rcbReportingLocation_DropDownOpening event. Revisit page and verify Document.  
''
''  Nandhinidevi   25-oct-16       Added a Ajax Loading Panel.

''  Rama G         08-Jul-19       To add the common stylesheet and alignment changes.

''  Bilal J,       26-Feb-20       Rdf to trdx conversion and TRDX Report calling via new Webservice call - rbViewPDF_OnClientClicking & rbViewXLS_OnClientClicking.
''  Praveen Kumar S   
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class Cobra_TerminationReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rdpFromDate.Focus()
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.TabIndex = 3
        Dim rcbReportingLocation As RadComboBox = TryCast(ucReportingLocation.FindControl("rcbReportingLocation"), RadComboBox)
        rcbReportingLocation.OnClientSelectedIndexChanged = "rcbReportingLocation_SelectedIndexChanged"
        rcbReportingLocation.OnClientDropDownClosed = "rcbReportingLocation_OnClientDropDownClosed"
        rcbReportingLocation.TabIndex = 4
        rbViewXLS.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~\wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    'Commented by Nandhinidevi(25-oct-2016)
    'Protected Sub rbViewPDF_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbViewPDF.Click
    '    Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
    '    Dim rcbRepLoc As RadComboBox = TryCast(ucReportingLocation.FindControl("rcbReportingLocation"), RadComboBox)

    '    Dim reportname As String = "cobra_term_rep"
    '    Dim paramlist As String = "+P_REP_LOC_ID=" + rcbRepLoc.SelectedValue + "+P_GRP_ID=" + rcbGroup.SelectedValue + "+P_FROM_DATE=" + Format(Convert.ToDateTime(rdpFromDate.SelectedDate), "dd-MMM-yyyy") + "+P_TO_DATE=" + Format(Convert.ToDateTime(rdpToDate.SelectedDate), "dd-MMM-yyyy") + "+P_CONS_GROUP_FLAG=" + IIf(cbConsGrpOnly.Checked = True, "Y", "N")
    '    report.RunReport(reportname, "PDF", paramlist)
    'End Sub
    'Commented by Nandhinidevi (25-oct-2016)
    'Protected Sub rbViewXLS_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbViewXLS.Click
    '    Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
    '    Dim rcbRepLoc As RadComboBox = TryCast(ucReportingLocation.FindControl("rcbReportingLocation"), RadComboBox)

    '    Dim reportname As String = "cobra_term_rep_xls"
    '    Dim paramlist As String = "+P_REP_LOC_ID=" + rcbRepLoc.SelectedValue + "+P_GRP_ID=" + rcbGroup.SelectedValue + "+P_FROM_DATE=" + Format(Convert.ToDateTime(rdpFromDate.SelectedDate), "dd-MMM-yyyy") + "+P_TO_DATE=" + Format(Convert.ToDateTime(rdpToDate.SelectedDate), "dd-MMM-yyyy") + "+P_CONS_GROUP_FLAG=" + IIf(cbConsGrpOnly.Checked = True, "Y", "N")
    '    report.RunReport(reportname, "DELIMITEDDATA", paramlist)
    'End Sub
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfReportName.Value)
    End Sub
    'Added - Calling TelerikReport (Calling CobraTerminationReport) from ReportWS 26-Feb-20 Bilal J & Praveen Kumar S
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCobraTerminationReport(ByVal paramlist As String, ByVal reportformat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "CobraTermRep", paramlist, reportformat)
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
