'========================================================================
' Purpose : CLI Life Details
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
'' Revathy           29-Oct-15      Initial 
''   
''Manimaran          07-Dec-15      Assign date NameRoutine Implemented

'' Prem              04-May-16      Revisist change Teeleirk run report CLILifeCashRepDetailsNew
''
'' Divya Priya      12-Sep-16        To Add Style Sheet
''
'' Divya Priya      04-Oct-16        To ajax loading panel 
''
'' Poorna.K         09-Nov-16        Use GetServerCurrentDate function for Retriving CurrentDate in rbtnPrint_OnClientClicking function.
''
'' Sridevi K R      07-apr-17       Removed P_EXCEL_FLAG parameters 
''
'' Kavitha N        13-Nov-18       Changed Report calling path via New web service
''
'' Kavitha N        17-Jan-19      Changed Excel format to xlsx.
'' ==============================================
''======================================================================
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Support_CLI_Life_Details
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim l_connstr As New ConnString
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        If Not IsPostBack Then
            rdpFromDate.SelectedDate = New DateTime(Today.Year, Today.Month, 1)
            Dim month As Integer = DateTime.DaysInMonth(Today.Year, Today.Month)
            rdpToDate.SelectedDate = New DateTime(Today.Year, Today.Month, month)
            Dim dt As Date = CDate(rdpFromDate.SelectedDate)
            dt = DateAdd("m", -1, dt)
            Dim LastMonth As String = Format(dt, "MM/yyyy")
            Dim DaysInLastMonth As String = DateDiff("d", dt, DateAdd("m", 1, dt))
            rdpFromDate.SelectedDate = dt
            rdpToDate.SelectedDate = LastMonth & vbCrLf & DaysInLastMonth
        End If
        rdpFromDate.Focus()
        rbtnPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    '' Added By Kavitha N on (13-Nov-2018) for New report conversion 
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCLILifeDetails(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CLILifeCashRepDetailsNew", param, "xlsx")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
