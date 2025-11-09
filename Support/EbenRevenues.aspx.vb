
'================================================================================================================================
' Purpose : To Generate EbenRevenues.

'   Who             When           What
'' --------        -------        -------
''  Revathy         27-Oct-15        Intial
''
'' Manimaran        07-Dec-15        To fix Date RequiredFieldValidator Problem and Restrict EnterKey
'' Prem             12-05-16         Add Welcome screen Code change with Raddatepicker
'' Divya Priya      12-Sep-16        To Add Style Sheet
'' Vijaya Vaishnavi 05-Oct-16        Added Ajax Loading Panel
'' Poorna.K         09-Nov-16        Use GetServerCurrentDate function for Retriving CurrentDate in rbGenerate_OnClientClicking function.
'' Sarulatha        12-Nov-18        Changed report calling path via new web service
'' Sarulatha        17-Jan-19        To change Desformat xls to xlsx
'' ================================================================================================================================
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services
Partial Class Support_EbenRevenues
    Inherits System.Web.UI.Page
    Dim TelerikReport As New wsBackStage

    'Commented by Vijaya Vaishnavi.J.M
    'Protected Sub rbGenerate_Click(sender As Object, e As System.EventArgs) Handles rbGenerate.Click

    '    Dim fromdate As String = Format(rdpFromDate.SelectedDate, "dd-MMM-yy")
    '    Dim ToDate As String = Format(rdpToDate.SelectedDate, "dd-MMM-yy")
    '    Dim paramlist As String = "+P_FROM_DATE=" + fromdate + "+P_TO_DATE=" + ToDate
    '    TelerikReport.RunTelerikReport("Eben_Revenue_Report", paramlist, "eben_revenue_report_" & Format(System.DateTime.Now, "MMddHmmss"), "xls")
    'End Sub

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rdpFromDate.Focus()
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbGenerate.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    '' Added by Sarulatha (15-Nov-18) for Reports conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunEbenRevenuesReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "Eben_Revenue_Report", param, "xlsx")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class

