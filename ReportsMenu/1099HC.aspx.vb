'    Who             When                 What
''------------------------------------------------------------
'' Saranya          08-Feb-2017         Initial
''
'' Priyanka A       13-Dec-2018         Changed Report calling path via new webservice
''
'' Priyanka A       17-Jan-2019         To change Excel format into Xlsx
''=============================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class ReportsMenu_1099HC
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''if session expired redirect to welcome screen
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsPayrollStates.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        rbGenerateReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub
    '' Added By Priyanka A On 12-13-2018 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunForm1099HCReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "Form1099HC", ParamList, "xlsx")
        Return OutFileName
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function CalculatePeriod(ByVal ToDate As String, ByVal FromDate As String) As String
        Dim con As New OracleConnection
        Dim l_Connstr As New ConnString
        con.ConnectionString = (l_Connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdCalculate As New OracleCommand
        Dim result As String = ""
        Dim period As String

        Try

            Dim Query As String = " SELECT " & _
                                           " ROUND(months_between ( to_date('" & ToDate & "') + 1, to_date( ' " & FromDate & " ' )), 2)  " & _
                                " FROM " & _
                                          " dual "

            Con.Open()
            cmdCalculate = New OracleCommand(Query, Con)
            period = cmdCalculate.ExecuteScalar()
            result = "SUCCESS|" + period
        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmdCalculate.Dispose()
            Con.Close()
        End Try
        Return result
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
