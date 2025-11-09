' =================================================================================================================================
' Purpose : To run W2Electronic Report.

'  Who                  When            What
''------------          ----------      -------
'' Pavithra D           05-07-2020      Initial 
''=================================================================================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Partial Class W2EfileReport
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim wsBackStage As New wsBackStage
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rntbBatchId.Focus()
        rbGenerateReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunW2EfileReport(ByVal BatchId As String) As String
        Dim l_connStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"
        Dim ErrMsg, fileName As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.run_w2_efile_report", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_W2_BATCH_ID", OracleType.Number, 10).Value = BatchId

            fileName = New OracleParameter("P_DEST_FILE_NAME", OracleType.Char, 400)
            fileName.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(fileName)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            fileName.Value = fileName.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + fileName.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
