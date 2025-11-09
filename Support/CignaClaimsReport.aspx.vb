
'========================================================================
' Purpose : To Print cigna Claim Report
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
'' Revathy           28-Oct-15      Initial 
''   
''Manimaran M        08-Dec-15      To Implement validateparameters NameRoutine
''
'' Kavikumar        31-May-2016     RadDatePicker Added and From Date To date  Geting Method Changed
''
'' Divya Priya      12-Sep-16       To Add Style Sheet
''
'' Arantxa J         04-Oct-16      To Add Ajax Loading Panel 
''
'' Poorna.K          09-Nov-16      Use GetServerCurrentDate function for Retriving CurrentDate in rbtnPrint_OnClientClicked function.
'' 
'' Deepika G         12-Nov-18      Changed report calling path via new web service
''
'' Deepika G         17-Jan-2019    Changed Excel format as xlsx
''
''Thamarai Selvi E   05-Mar-2020    Added newreport for show claim with age over 30 days
''
'' Divyaeswari R     07-Apr-2020    Removed checkbox(Show claims with age over 30 days)
''==============================================================================================================================================
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Imports ReportsWS

Partial Class Support_CignaClaimsReport
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Not IsPostBack Then
            rdpMonth.SelectedDate = DateTime.Now.AddMonths(-1).ToString("MMM-yyyy").ToUpper
        End If
        rdpMonth.Focus()
        rbtnPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub
    '' Added by Deepika G (12-Nov-18)for Reports conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCignaClaimsReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "Cigna_Network_Claims_Recvd_Paid_List", ParamList, "xlsx")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
