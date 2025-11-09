'================================================================================================================================
' Purpose : Report for Account Receivable.

'   Who             When           What
'' --------        -------        -------
''  Saranya. A,    30-Nov-15       Intial
''  Karthik
''
''  Karthik        02-Sep-16       Revisit, loading panel changes.
'' 
''  PRIYANKA C.S.  26-Jul-17       Added two New Buttons(Bill Details Excel,Receipt Details Excel) to call telerik reports.
''
''  Monica V K     16-Nov-2018     Changed report calling path via new webservice.
''
''  Monica V K     24-Jan-2019     Changed excel format from xls to xlsx. 
''
''  Monica V K     01-Feb-2019     Changed webmethod of xlsx report. 
''
''  Monica V K     27-Feb-2019     Changed alert message for rbXLBillDetails and rbXLReceiptDetails buttons.
''
'' GnanaJothi S   06-May-2020      Rdf to Telerik Report Conversion (EcsReceiptsAr). 
''                                 Changed function name from RunXlsxReport to RunAccountReceivableDetailReport.
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class Account_AccountReceivableDetail
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        rcbGroup.TabIndex = "2"
        If Not Page.IsPostBack Then
            rdpAsOfDate.Focus()
            rbXLReceiptDetails.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ''Added by Monica V.K on 16-Nov-2018 for changing report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunAccountReceivableDetailReport(ByVal reportName As String, ByVal ParamList As String, ByVal reportFormat As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportName, ParamList, reportFormat)
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
