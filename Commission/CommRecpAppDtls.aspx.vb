''=====================================================================================
' Purpose : Commission/ Commission - Receipt - Application Details

''   Who                    When                What  
'' ----------            -----------           -------
'' Yogesh                08-Sep-2015            Initial
''
'' Jaiyanthi             23-Oct-2015           Added Page_Unload Event  
''
'' Divya Priya           13-Sep-2016           To add style sheet
''
'' Reshma.R              20-Oct-2016           To Add Ajax Loading Panel          
''
'' Sathish Kumar S,        25-FEB-2020         Trdx Report calling via New Webservice call.
'' Sruthi V
''====================================================================================
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Imports ReportsWS


Partial Class Commission_CommRecpAppDtls
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    '' Commented by Reshma.R on 20-Oct-2016

    'Protected Sub rbPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPrint.Click
    '    Dim reportType As String = rcbReportType.SelectedValue
    '    Dim reportname As String = "comm_receipt_apply_detail"
    '    Dim paramList As String = "+P_REC_APPLY_AMT_TYPE=" + reportType
    '    report.RunReport(reportname, "PDF", paramList)
    'End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCommRecpAppDtlsReport(ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CommReceiptApplyDetail", paramList, "PDF")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
