'================================================================================================================================
'Purpose: To Generate report for Provided services

''   Who                        When                What  
'' ----------              -----------         ----------------------------
'' Amirtha A               02-Apr-2021          Initial
''
'===================================================================================================================================
Imports System.Data.OracleClient
Imports System.Web.Services

Partial Class Groups_ProvidedServices
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbPrint.Focus()
        chkActive.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function CallTRDXStoredProcedure(ByVal chkActive As Boolean) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim retVal As String = ""
        Dim whereCondn As String = ""
        Dim destination_file_name, message As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        If chkActive = True Then
            whereCondn = " WHERE TRUNC(SYSDATE) BETWEEN TRUNC(gap.effective_date) AND TRUNC(NVL(gap.termination_date, SYSDATE))"
        End If

        Try
            query = " SELECT " &
                       " grp.grp_num                                         ""Group Number"" " &
                       " , grp.name                                          ""Group Name"" " &
                       " , asr.adm_serv_code                                 ""Provided Service"" " &
                       " , asr.description                                   ""Description"" " &
                       " , TO_CHAR(gap.effective_date, 'MM-dd-YYYY')         ""Eff Date"" " &
                       " , TO_CHAR(gap.termination_date, 'MM-dd-YYYY')       ""Term Date"" " &
                       " , gap.memo                                          ""Comments"" " &
                    " FROM " &
                        " group_admin_services   gap" &
                        " JOIN groups            grp ON (grp.grp_id = gap.grp_id)" &
                        " JOIN admin_services    asr ON (asr.adm_serv_id = gap.adm_serv_id)" &
                        whereCondn &
                    " ORDER BY " &
                        " grp.name "

            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 200).Value = "ProvidedService"
            cmd.Parameters.Add("P_REPORT_HEADING", OracleType.Clob).Value = "Group Provided Service Report" + Chr(10) + "Runtime Date: " + Format(DateTime.Now(), "MM-dd-yyyy hh:mm:ss tt")
            cmd.Parameters.Add("P_SQL_QUERY", OracleType.Clob).Value = query
            cmd.Parameters.Add("P_FILE_FORMAT", OracleType.VarChar, 20).Value = "XLS"
            cmd.Parameters.Add("P_RPT_SOURCE", OracleType.VarChar, 20).Value = "BS"
            destination_file_name = New OracleParameter("P_DES_FILE_NAME", OracleType.Char, 200)
            destination_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(destination_file_name)
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            destination_file_name.Value = destination_file_name.Value.ToString().Trim()
            If message.Value <> "SUCCESS" Then
                retVal = "ERROR|" + message.Value
            Else
                retVal = message.Value + "|" + destination_file_name.Value
            End If
        Catch ex As Exception
            retVal = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
