'================================================================================================================================
' Purpose : To Print HR Reminder Contacts.

'   Who                       When           What
'' --------                  -------        -------
''  Saranya. A              25-Jun-15       Intial
'' 
''  Deepika G               12-Nov-18       Changed report calling path via new web service
''
''  Deepika G               17-Jan-2019     Changed Excel format as xlsx
''
''  Naveen Kumar S          05-Jul-2019     Added Common Style Sheet 
'=================================================================================================================================
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Imports ReportsWS

Partial Class Support_HRReminderContacts
    Inherits System.Web.UI.Page
    Dim TelerikReport As New wsBackStage

    Protected Sub frmHrContacts_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles frmHrContacts.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

    End Sub
    '' Added by Deepika G (12-Nov-18)for Reports conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunHRReminderContactsReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "HRReminderContacts", ParamList, "xlsx")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub frmHrContacts_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles frmHrContacts.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
