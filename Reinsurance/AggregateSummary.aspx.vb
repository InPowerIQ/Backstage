'================================================================================================================================
' Purpose : To Aggregate Summary Report for Reinsurance.

'       Who                   When           What
''    --------              ---------        -------
''  Saranya. A              02-Dec-15       Intial
''
''  Vijaya Vaishnavi.J.M    14-Dec-16       Revisit
''
''  Madan                   26-Mar-2020     Data type changed from varchar to char(CreateTrans) - Cloud Migration
''
''  ArunPrasad              02-Jul-2020     RDF-TRDX Conversion. Report calling path via ReportsWS webservice in the page.
''                                          Carrier Name and Group Num are changed to mandatory.
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS
Partial Class Reinsurance_AggregateSummary
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbGroupNum As RadComboBox = TryCast(ucReinsuranceReport.FindControl("rcbGroupNum"), RadComboBox)
        rcbGroupNum.OnClientSelectedIndexChanged = "rcbGroupNum_SelectedIndexChanged"
        Dim chkRecalucate As CheckBox = TryCast(ucReinsuranceReport.FindControl("chkRecalucate"), CheckBox)
        chkRecalucate.Focus()
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        TryCast(ucReinsuranceReport.FindControl("hfCallingProgram"), HiddenField).Value = "AggregateSummary"
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCount(ByVal RAG_ID As String) As Array
        Dim l_sqlConstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(2) As String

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
    Public Shared Function GetCreationDetail(ByVal Rag_id As String) As Array
        Dim l_sqlConstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim sdr As OracleDataReader
        Dim result(2) As String
        If Rag_id = "" Then

        Else

            Try
                Dim Query As String = ""
                con.ConnectionString = l_sqlConstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
                Query = "SELECT " & _
                            " TO_CHAR(creation_date, 'mm-dd-yyyy')  creation_date " & _
                            " , created_by " & _
                        " FROM " & _
                            " reins_transactions " & _
                        " WHERE " & _
                                " rtr_id IN ( " & _
                                                " SELECT max(rtr_id ) " & _
                                                " FROM reins_transactions " & _
                                                " WHERE rtr_type = 'CLAIM' " & _
                                                " AND  rag_id = " & Rag_id & _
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
    Public Shared Function CreateTrans(ByVal Try_id As String, ByVal Rag_id As String, ByVal as_of_date As String) As String
        Dim l_sqlConstr As New ConnString
        Dim con As New OracleConnection
        Dim l_msg As OracleParameter
        Dim cmd As New OracleCommand
        Dim result As String = ""

        Try
            con.ConnectionString = l_sqlConstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim Query As String = ""

            Query = "BEGIN" & _
                        " reins_pkg.reins_create_trans (" & Try_id &
                                                       " , " & Rag_id &
                                                       " ,  NULL " & _
                                                       " , '" & as_of_date & "') ; " & _
                        " :P_MESSAGE := 'SUCCESS';" & _
                    " EXCEPTION " & _
                        " WHEN OTHERS THEN " & _
                        " :P_MESSAGE := 'Print_Report: Reins_Pkg.Create_Reins_Bill - ' || SQLERRM ;" & _
                        " ROLLBACK ;" & _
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
    ' Added by ArunPrasad on 07-02-2020 - Begin
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunAggSumm(ByVal paramTrdx As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "AggSumm", paramTrdx, "PDF")
        Return OutFileName
    End Function
    ' Added by ArunPrasad on 07-02-2020 - End

    Protected Sub rbfile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbfile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
