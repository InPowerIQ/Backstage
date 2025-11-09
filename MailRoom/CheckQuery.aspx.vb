'=====================================================================================
'' Purpose : Check Query for view the Check Details
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar           15-Sep-2015            Initial
''  Siddharth           28-Mar-2016            Revisit
''  Freeda              16-sep-2016            To add StyleSheet
''  Vignesh Babu.S.S    17-Oct-2016            To Add Ajax Loading Panel.
''  Ramsekar.K          13-Mar-2017            Remove Check Num and Batch Id text box filter option. Implemented F8 option and Clear filter option.
''                                             Change RDF to Telerik Report. 
''  Saranya. A          30-Dec-2019            MemberID Changes in GetFileName(), rgCheckRegister Grid and rgClaimsPaid Grid
''  Divyaeswari R       17-Feb-2021            CheckQueryRep report Calling path via ReportsWS webservice.
'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.IO
Imports System.Web.Services
Imports Telerik.Reporting
Imports Telerik.ReportViewer
Imports Telerik.ReportViewer.WebForms
Imports System.Xml

Partial Class MailRoom_CheckQuery
    Inherits System.Web.UI.Page
    Dim Report As New wsBackStage
    Dim ReportsWSObj As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsMailRoom.asmx"))
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    '' Added by Vignesh Babu.S.S on 10-13-2016 To Retrieve The Report File
    '' Changed By Ramsekar.K on 03-15-2016 - RDF to Telerik Report
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfFileName.Value)
    End Sub
    '' Changed By Saranya A on 30-Dec-2019 for MemberID changes
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFileName(ByVal whereCond As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstsr As New ConnString
        Dim l_InsErrMsg, l_DelErrMsg As New OracleParameter
        Dim result = "SUCCESS"
        Dim ErrorMessage As String = ""
        Dim DeleteQuery, Query As String
        Dim OutFileName As String = ""
        Dim ParamList As String = ""
        con.ConnectionString = l_connstsr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            Query = " DECLARE " &
                                " l_seq       Number; " &
                    " BEGIN " &
                                " SELECT CLA_PRT_BAT_SEQ.NEXTVAL INTO l_seq FROM dual; " &
                                    " FOR chk_rec IN ( " &
                                    " SELECT " &
                                            " chk_reg_id1 " &
                                    " FROM " &
                                           " ( " &
                                                 " SELECT " &
                                                        " CHK_PKG.GET_BANK_CODE(CHK_REG.BNK_ACC_ID)                 BankCode " &
                                                        " , CHK_REG.CHK_NUMBER                                      Chk_Number " &
                                                        " , clm_pkg.get_pty_fid_ssn(CHK_REG.PTY_ID)                 fid_ssn " &
                                                        " , clm_pkg.get_pty_mem_id(CHK_REG.PTY_ID)                  member_id " &
                                                        " , substr(PTY_PKG.GET_PTY_NAME(CHK_REG.PTY_ID),1, 255)   	RecipientName " &
                                                        " , CHK_PKG.GET_CHK_STATUS(CHK_REG.CHK_STATUS_ID)           chk_status " &
                                                        " , CHK_REG.AMOUNT_CHK                                      amount_chk " &
                                                        " , CHK_REG.CHK_DATE                                        CheckDate " &
                                                        " , CHK_REG.CHK_VOID_DATE                                   chk_void_date " &
                                                        " , CHK_REG.CHK_BAT_ID                                      chk_bat_id " &
                                                        " , CHK_REG.CHK_REG_TYPE                                    chk_reg_type " &
                                                        " , CHK_REG.MEMO                                            memo " &
                                                        " , CHK_REG.CHK_REG_ID                                      CHK_REG_ID1 " &
                                                        " , CHK_REG.PTY_ID                                          PTY_ID " &
                                                        " , CHK_REG.BNK_ACC_ID                                      BNK_ACC_ID " &
                                                        " , CHK_REG.CHK_STATUS_ID                                   CHK_STATUS_ID " &
                                                 " FROM " &
                                                        " CHECK_REGISTER        CHK_REG " &
                                                " ) " &
                                    " WHERE " &
                                            " 1 = 1	" & whereCond.ToUpper &
                                " ) " &
                                " LOOP " &
                                " INSERT INTO " &
                                        " check_batch_print( " &
                                        " prt_bat_id " &
                                        " , chk_reg_id " &
                                        " ) " &
                                " VALUES( " &
                                        " l_seq " &
                                        " ,chk_rec.chk_reg_id1 " &
                                        " ) ; " &
                                " END LOOP; " &
                                        " :P_MESSAGE := 'SUCCESS|' || l_seq ; " &
                    " EXCEPTION " &
                                " WHEN OTHERS THEN " &
                                        " :P_MESSAGE := 'ERROR|' || SQLERRM ; " &
                                        " ROLLBACK ; " &
                    " END; "

            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            l_InsErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            l_InsErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_InsErrMsg)
            cmd.ExecuteNonQuery()
            l_InsErrMsg.Value = l_InsErrMsg.Value.ToString().Trim()

            If l_InsErrMsg.Value.Split("|")(0) = "SUCCESS" Then
                result = l_InsErrMsg.Value.Split("|")(1)
                Dim ReportsWSObj As New ReportsWS.wsTelerikReport
                ParamList = "+P_PRT_BAT_ID=" + result
                OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CheckQueryRep", ParamList, "pdf")
            Else
                result = l_InsErrMsg.Value.ToString
                Return result
            End If

        Catch ex As Exception
            ErrorMessage = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        If l_InsErrMsg.Value IsNot Nothing Then
            If l_InsErrMsg.Value.Split("|")(0) = "SUCCESS" And result <> "" Then
                Try
                    DeleteQuery = " BEGIN " &
                                                        "   DELETE FROM " &
                                                        "       check_batch_print " &
                                                        "   WHERE " &
                                                        "       prt_bat_id = :P_PRT_BAT_ID; " &
                                                        "   :P_MESSAGE := 'SUCCESS' ;" &
                                                        " EXCEPTION " &
                                                        " WHEN OTHERS THEN " &
                                                        "   :P_MESSAGE := SQLERRM ; " &
                                                        "  ROLLBACK ; " &
                                                        " END; "
                    con.Open()
                    cmd = New OracleCommand(DeleteQuery, con)
                    cmd.CommandType = Data.CommandType.Text
                    cmd.Parameters.Add("P_PRT_BAT_ID", OracleType.Number, 10).Value = result
                    l_DelErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                    l_DelErrMsg.Direction = Data.ParameterDirection.Output
                    cmd.Parameters.Add(l_DelErrMsg)
                    cmd.ExecuteNonQuery()
                    l_DelErrMsg.Value = l_DelErrMsg.Value.ToString().Trim()

                    If l_DelErrMsg.Value.ToString = "SUCCESS" Then
                        If OutFileName.Split("|")(0) = "SUCCESS" Then
                            result = OutFileName
                        Else
                            result = ErrorMessage
                        End If
                    Else
                        result = "ERROR|" + l_DelErrMsg.Value.ToString
                    End If

                Catch ex As Exception
                    result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
                Finally
                    con.Close()
                    cmd.Dispose()
                End Try
            End If
        Else
            Return ErrorMessage
        End If
        Return result
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
