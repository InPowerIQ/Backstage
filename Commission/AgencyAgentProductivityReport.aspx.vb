' =================================================================================================================================
' Purpose : To get CommissionRevenueByAgencyAgent Report.

'  Who             When           What
''--------        -------        -------
'' Nandhini A     10-Feb-2020    Initial
''
'' Saranya R      30-Mar-2020    Changed DataType from Varchar to Char for output parameter, double the size - ODAC Cloud Migration 12.2 
''
'' Nandhini A     18-Jan-2021   Changed the Date format of fromdate and todate for CommRevenueByAgentAgency Report
''
'' Nandhini A     22-Jan-2021   Removed CommRevenueByAgentAgency trdx Report and generate that report via procedure.
''
'' Nandhini A     29-Jan-2021   Reverted the changes
''=================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS
Imports System.Data

Partial Class Commission_AgencyAgentProductivityReport
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim wsBackStage As New wsBackStage
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsAgent.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsAgency.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function CalculatePeriod(ByVal ToDate As String, ByVal FromDate As String) As Array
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
    Public Shared Function RunAgyAgtXlsxReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CommRevenueByAgentAgency", ParamList, "xlsx")
        Return OutFileName
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetOutFile(ByVal AgtID As String, ByVal AgyID As String, ByVal fromDate As String, ByVal toDate As String, ByVal repType As String) As String
        Dim l_connStr As New ConnString
        Dim con As New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim retMsg As String = "SUCCESS|"
        Dim ErrMsg, fileName As New OracleParameter

        Try
            con.Open()
            cmd = New OracleCommand("comm_pkg.run_comm_dtl_rpt", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_AGENT_PTY_ID", OracleType.Number).Value = IIf(AgtID <> "", AgtID, DBNull.Value)
            cmd.Parameters.Add("P_AGENCY_PTY_ID", OracleType.Number).Value = IIf(AgyID <> "", AgyID, DBNull.Value)
            cmd.Parameters.Add("P_START_DATE", OracleType.VarChar).Value = fromDate
            cmd.Parameters.Add("P_END_DATE", OracleType.VarChar).Value = toDate
            cmd.Parameters.Add("P_REP_TYPE", OracleType.VarChar).Value = repType
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            fileName = New OracleParameter("P_DEST_FILE_NAME", OracleType.Char, 400)
            fileName.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(fileName)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            fileName.Value = fileName.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                retMsg = "SUCCESS|" + fileName.Value.ToString
            End If

        Catch ex As Exception
            retMsg = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return retMsg
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
