'================================================================================================================================
' Purpose : To CreateRMILetters.

'   Who             When            What
'' --------        -------        ----------
''  Sethu. A       21-Aug-2015      Intial
''  Uma            28-Mar-2016      Revisit
''  Freeda         16-sep-2016      To add StyleSheet
''  Vijaya Vaishnavi  31-Mar-2017   Added Ajax Loading Panel and changed rbPrint_click to PrintPdf function
''  Vijaya Vaishnavi  31-Mar-2020   Change the datatype of oracleparameter from 'varchar' into 'char'
''                                  To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                  Function Name - UpdateStatus
''  Anusha S          12-Jun-2020    Changed Report calling path via ReportsWS webservice.
'' ==============================================================================================================================
'  sqlDatasource
'  1. rgPrintRMILetters - SqlDataSource - sdsPrintRMILetters
'  2. rgRMIBatchLetter - SqlDataSource -  sdsRMIBatchLetter

''===============================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services

Partial Class MailRoom_PrintRMILetters
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim l_connstr As New ConnString
    Dim Report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsMailRoom.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsRMIBatchLetter.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsPrintRMILetters.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function UpdateStatus(ByVal RmiBatId As String) As String
        Dim ErrMsg As OracleParameter
        Dim RequestPrintQry As String
        Dim l_Sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ramPrintRMI As String = ""

        Try
            con.Open()

            RequestPrintQry = " BEGIN " & _
                                    " UPDATE " & _
                                             " request_more_info_batches " & _
                                    " SET    " & _
                                             " batch_date = TRUNC(SYSDATE) " & _
                                             ", status = 'PRINTED' " & _
                                    " WHERE  " & _
                                             " rmi_bat_id = " & RmiBatId & "; " & _
                                    " UPDATE " & _
                                             " request_more_info_hdrs " & _
                                    " SET    " & _
                                             " status = 'PRINTED' " & _
                                             " , rmi_printed_date = TRUNC (SYSDATE) " & _
                                    " WHERE  " & _
                                             " rmi_bat_id = " & RmiBatId & ";" & _
                                             " :P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                             " WHEN OTHERS THEN " & _
                                             " :P_MESSAGE := 'ERROR = ' || SQLERRM ; " & _
                                             " ROLLBACK ; " & _
                                " END ; "
            cmd = New OracleCommand(RequestPrintQry, con)
            cmd.CommandType = Data.CommandType.Text


            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            ramPrintRMI = ErrMsg.Value.ToString.Replace("""", "'")

        Catch ex As Exception
            ramPrintRMI = ex.Message.ToString.Replace("""", "'")

        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return ramPrintRMI
    End Function

    Protected Sub btnRebind_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRebind.Click
        rgPrintRMILetters.Rebind()
        rgRMIBatchLetter.Rebind()
        ScriptManager.RegisterClientScriptBlock(Me.Page, [GetType](), "Script", "printpdf();", True)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub
    ''Added by Anusha S on 12-Jun-2020 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPrintRMILettersReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "RmiLetter", ParamList, "pdf")
        Return OutFileName
    End Function
End Class
