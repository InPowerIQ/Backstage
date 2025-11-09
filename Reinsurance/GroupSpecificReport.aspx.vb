'================================================================================================================================
' Purpose : To Create Group Specific Report for Reinsurance.

'   Who             When           What
'' --------        -------        -------
''  Saranya. A    06-Nov-15       Intial
''
''  Ramsekar.K    21-Dec-16       Revisit Page.   
''
''  Madan         27-Mar-2020     Data type changed from varchar to char - Cloud Migration
''  
'' Sruthi V      31-Jan-19       Changed Report path calling from New Server and Added Button for Legacy and New Technology Report Calling.
''
'' Manoj R       15-Dec-2022    Added ReportsWSObj.Timeout = "600000" in RunGroupSpecificReport for Operation Timeout issue.   
'' =======================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Reinsurance_GroupSpecificReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rtbSpecific.Text = "100"
        TryCast(ucReinsuranceReport.FindControl("chkRecalucate"), CheckBox).Focus()
        Dim rcbGroupNum As RadComboBox = TryCast(ucReinsuranceReport.FindControl("rcbGroupNum"), RadComboBox)
        rcbGroupNum.OnClientSelectedIndexChanged = "rcbGroupNum_SelectedIndexChanged"
        TryCast(ucReinsuranceReport.FindControl("hfCallingProgram"), HiddenField).Value = "GroupSpecificReport"
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCreationDetail(ByVal Rag_id As String) As Array
        Dim l_sqlConstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim sdr As OracleDataReader
        Dim result(2) As String

        If Rag_id <> "" Then

            Try
                con.ConnectionString = l_sqlConstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
                Dim Query As String = " SELECT " & _
                                      "     TRUNC(creation_date)  creation_date " & _
                                      "     , created_by " & _
                                      " FROM " & _
                                      "     reins_transactions " & _
                                      " WHERE " & _
                                      "     rtr_id IN ( " & _
                                                " SELECT " & _
                                                "       max(rtr_id) " & _
                                                " FROM " & _
                                                "       reins_transactions " & _
                                                " WHERE " & _
                                                "       rtr_type = 'CLAIM' " & _
                                                "       AND rag_id = " & Rag_id & _
                                                " ) "

                con.Open()
                cmd = New OracleCommand(Query, con)
                sdr = cmd.ExecuteReader

                If sdr.HasRows Then
                    sdr.Read()
                    result(0) = "SUCCESS"
                    result(1) = sdr("created_by").ToString
                    result(2) = sdr("creation_date").ToString
                Else
                    result(0) = "SUCCESS"
                    result(1) = ""
                    result(2) = ""
                End If
                sdr.Close()
            Catch ex As Exception
                result(0) = ex.Message.ToString.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCount(ByVal RAG_ID As String) As Array
        Dim l_sqlConstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(1) As String

        Try
            con.ConnectionString = l_sqlConstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            Dim Count As String = " SELECT " & _
                                        " count(*) " & _
                                  " FROM " & _
                                        " reins_coverages " & _
                                  " WHERE " & _
                                        " rag_id = " & RAG_ID
            con.Open()
            cmd = New OracleCommand(Count, con)
            result(1) = cmd.ExecuteScalar.ToString
            result(0) = "SUCCESS"

        Catch ex As Exception
            result(0) = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function CreateTrans(ByVal Try_id As String, ByVal Rag_id As String, ByVal as_of_date As String) As String
        Dim l_sqlConstr As New ConnString
        Dim con As New OracleConnection
        Dim l_msg As OracleParameter
        Dim cmd As New OracleCommand
        Dim result As String = ""

        Try
            con.ConnectionString = l_sqlConstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            Dim Query As String = " BEGIN " & _
                                        " reins_pkg.reins_create_trans (" & Try_id &
                                                                   " , " & Rag_id &
                                                                   " ,  NULL " & _
                                                                   " , '" & as_of_date & "') ; " & _
                                        " :P_MESSAGE := 'SUCCESS'; " & _
                                  " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'Print_Report: Reins_Pkg.Create_Reins_Bill - ' || SQLERRM ; " & _
                                        " ROLLBACK ; " & _
                                  " END; "

            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            l_msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_msg)
            cmd.ExecuteNonQuery()

            result = l_msg.Value.ToString().Trim()

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunGroupSpecificReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        ReportsWSObj.Timeout = "600000"
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "SpecSumm", paramlist, "PDF")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
