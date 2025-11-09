'================================================================================================================================
' Purpose : To Generate Top 30 Diagnosis report

'    Who              When            What
'' --------         -------          -------
''  Saranya.R       27-Jan-2017       Initial
''
''  Saranya.K       12-Dec-2018       Changed Report calling path via New web service
''
''  Saranya.K       17-Jan-2019       To change Excel Format to xlsx  
''=================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class ReportsMenu_Top30Diagnosis
    Inherits System.Web.UI.Page
    Dim TelerikReport As New wsBackStage


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''if session expired redirect to welcome screen
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.TabIndex = "1"
        rcbGroup.Width = 140
        rcbGroup.Focus()
        rbGenerateReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function CalculatePeriod(ByVal ToDate As String, ByVal FromDate As String) As String
        Dim con As New OracleConnection
        Dim l_Connstr As New ConnString
        con.ConnectionString = (l_Connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdCalculate As New OracleCommand
        Dim result As String = ""
        Dim period As String

        Try

            Dim Query As String = " SELECT " &
                                           " ROUND(months_between ( to_date('" & ToDate & "') + 1, to_date( ' " & FromDate & " ' )), 2)  " &
                                " FROM " &
                                          " dual "

            Con.Open()
            cmdCalculate = New OracleCommand(Query, Con)
            period = cmdCalculate.ExecuteScalar()
            result = "SUCCESS" + "|" + period
        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.Replace("""", "'")
        Finally
            cmdCalculate.Dispose()
            Con.Close()
        End Try
        Return result

    End Function
    '' Added by Saranya.K on 12-Dec-2018 for Report calling using New Web service
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunTop30DiagnosisReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportWsObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWsObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ClmTop30DiagCodes", paramlist, "xlsx")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
