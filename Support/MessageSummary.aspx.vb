'=====================================================================================
'' Purpose :To Print Message Summary.

''   Who                    When                 What  
'' ----------            -----------            -------
''  B.Renuka             05-Sep-2019            Initial
''
''  B.Renuka             16-Oct-2019            To change the FromDate,Todate parameter.
'======================================================================================
Imports System.Web.Services
Imports System.Data.OracleClient
Imports ReportsWS
Partial Class ReportsMenu_MessageSummary
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage
    Private Sub ReportsMenu_MessageSummary_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
    End Sub

    Private Sub rbFile_Click(sender As Object, e As EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
    '' To check from and to date between one year
    <WebMethod(EnableSession:=True)>
    Public Shared Function CalculatePeriod(ByVal FromDate As String, ByVal ToDate As String) As Array
        Dim l_ConnStr As New ConnString
        Dim Con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdCalculate As New OracleCommand
        Dim result(2) As String

        Try
            Con.Open()
            Dim Query As String = " SELECT " &
                                          " ROUND(months_between ( to_date( ' " & ToDate & " ' ) + 1, to_date( '" & FromDate & "' )), 2) " &
                                  " FROM " &
                                          " dual "


            cmdCalculate = New OracleCommand(Query, Con)
            result(1) = cmdCalculate.ExecuteScalar()
            result(0) = "SUCCESS"
        Catch ex As Exception
            result(0) = ex.Message.Replace("""", "'")
        Finally
            cmdCalculate.Dispose()
            Con.Close()
        End Try
        Return result

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunMessageSummary(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "MessageSummary", param, "xlsx")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
