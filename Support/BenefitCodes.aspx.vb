'================================================================================================================================
' Purpose : To Print Benefit Codes.

'   Who                      When           What
'' --------                  -------        -------
''  Revathy                 19-Oct-15       Intial
''
''  Manimaran               08-Dec-15       To change PDF Report to Excel Report
''
''  Manimaran               17-Mar-16       To change parameters from Report to Telerik Report
''  Prem                    10-May-16       Revisit
''
''  Divya Priya             12-Sep-16       To Add Style Sheet  
''
''  Vijaya Vaishnavi.J.M    05-Oct-16       Added Ajax Loading Panel
''  
''  Poorna.K                02-Nov-16       Use GetServerCurrentDate function for Retreiving currentDate in rbPrint_OnClientClicked function
''
''  Sarulatha               12-Nov-18       Changed report calling path via new web service
''
''  Sarulatha               17-Jan-19       To change Desformat xls to xlsx
'' ================================================================================================================================
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Support_BenefitCodes
    Inherits System.Web.UI.Page
    Dim TelerikReport As New wsBackStage

    'Commented by Vijaya Vaishnavi.J.M
    'Protected Sub rbPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPrint.Click
    '    TelerikReport.RunTelerikReport("BenefitCodes", "", "benefit_codes_" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    '' Added by Sarulatha (15-Nov-18) for Reports conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunBenefitCodesReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "BenefitCodes", ParamList, "xlsx")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class