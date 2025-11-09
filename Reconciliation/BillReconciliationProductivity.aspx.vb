'================================================================================================================================
' Purpose : To Print Bill Reconciliation Productivity Report

'     Who                       When           What
''   --------                  -------        -------
''  Ramsekar.K                16-Dec-15       Initial

''  Vijaya Vaishnavi.J.M      16-Sep-16       Added Ajax Loading Panel
''
''  Abishek S                 27-Aug-2020     Report calling path via ReportsWS webservice in the pages 
'================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS
Imports System.IO
Imports System.Data
Partial Class Reconciliation_BillReconciliationProductivity
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsOrgUsr.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        If Not Page.IsPostBack Then
            rdpFrom.SelectedDate = Date.Today
            rdpTo.SelectedDate = Date.Today
        End If
        rcbUser.Focus()
        rbGetReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    'Commented By Vijaya Vaishnavi.J.M
    'Protected Sub rbGetReport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetReport.Click

    '    Dim reportname As String = "bill_recon_productivity"
    '    Dim paramlist As String = "+P_USER_NAME=" + rcbUser.Text + "+P_FROM_DATE=" + IIf(rdpFrom.SelectedDate Is Nothing, DBNull.Value, Format(Convert.ToDateTime(rdpFrom.SelectedDate), "dd-MMM-yy")) + "+P_UPTO_DATE=" + IIf(rdpTo.SelectedDate Is Nothing, DBNull.Value, Format(Convert.ToDateTime(rdpTo.SelectedDate), "dd-MMM-yy")) + "+P_SORT_BY=" + rcbRepOrderBy.SelectedValue
    '    report.RunReport(reportname, "PDF", paramlist)
    'End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    'Abishek S added on 27-Aug-2020'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunBillReconProductivityReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "BillReconProductivity", param, "PDF")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
