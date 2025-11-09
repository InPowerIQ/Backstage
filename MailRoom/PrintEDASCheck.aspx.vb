'================================================================================================================================
' Purpose : To Create PrintEDAS Check Batch.

'   Who             When           What
'' --------        -------        -------
'' Kavi                           Intial
'' Sethu          30-Dec-15         
'' Siddharth.R    21-Mar-16       Revisit on this page.
'' Freeda         16-sep-2016      To add StyleSheet
'' Poorna.K       14-Oct-16       To add Ajax Panel
'' Ramsekar.K     17-Mar-17       Additionally implemented Type combo box filter option in rwCarrierCheckes window (Find Button).
''                                Change Status hotcoded dropdown into SQL dropdown in rwCarrierCheckes window.
''                                Changed  rwCarrierCheckes Window Title Name - List of Carrier Check Batches to List of EDAS Checks. 
'' Saranya. A     07-Apr-17       To Fix the populating Check Number issue in Print EDAS Checks Page.
'' Vijaya Vaishnavi J M 31-Mar-2020 Change the datatype of oracleparameter from 'varchar' into 'char'
''                                  To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                  Function Name - GetDefalutWhere, print_batch
'' Sridevi K R     28-Apr-2020     Rdf to Trdx conversion and Changed Report calling path via ReportsWS webservice.
'' ================================================================================================================================
'  RadGrid used
'  1. rgCheckRegister - SqlDataSource - sdsCheckRegister
'
'  RadDataForm used 
'  1. rdfCarrierChecks - SqlDataSource -  sdsCheckBatches
''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class MailRoom_PrintEDASCheck
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim Report As New wsBackStage
    Dim Errmsg, l_where As New OracleParameter
    Dim GetLogoPath As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rbPrintChecks.Visible = True

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsMailRoom.asmx"))

        sdsCheckRegister.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsCheckBatches.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsStatus.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsTypes.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        rbRePrintChecks.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        HideReprintCheck()
        GetCheckCount()
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        hfLogoPath.Value = GetLogoPath.GetServerPath()
    End Sub

    ''Added by Sridevi on 28-Apr-2020 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPrintEDASCheckReport(ByVal trdxparamlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CheckEdas", trdxparamlist, "pdf")
        Return OutFileName
    End Function
    Protected Sub btnCheckReturn_Click(sender As Object, e As System.EventArgs) Handles btnCheckReturn.Click
        rdfCarrierChecks.IsItemInserted = False
        rdfCarrierChecks.Rebind()
        rgCheckRegister.Rebind()
        GetDefalutWhere()
    End Sub

    Protected Sub rcbViewOnly_SelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbViewOnly.SelectedIndexChanged
        GetDefalutWhere()
        GetCheckCount()
    End Sub

    Protected Sub GetDefalutWhere()

        Try
            Dim Query As String = " DECLARE " & _
                                                 " l_where varchar2(1024) ; " & _
                                                 " l_chk_stat_id check_register.chk_status_id%TYPE ; " & _
                                  " BEGIN " & _
                                                 " /* Construct a WHERE clause based on user selection and display check Register info  */ " & _
                                                 " /* on the screen. Otherwise, display all the entries of the batch number. */ " & _
                                                 " IF :P_VIEW_OPTION IS NULL THEN " & _
                                                      " l_where := '' ; " & _
                                                 " ELSE " & _
                                                      " l_chk_stat_id := chk_pkg.get_chk_stat_id(:P_VIEW_OPTION) ; " & _
                                                      " l_where := 'cr.chk_status_id = ' || l_chk_stat_id ; " & _
                                                      " :P_WHERE := l_where; " & _
                                                 " END IF ; " & _
                                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                         " EXCEPTION " & _
                                           " WHEN OTHERS THEN " & _
                                                 " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " & _
                                                        "  ROLLBACK ; " & _
                                  " END; "

            con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_VIEW_OPTION", OracleType.VarChar).Value = rcbViewOnly.SelectedValue

            l_where = New OracleParameter("P_WHERE", OracleType.Char, 500)
            l_where.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_where)

            Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            Errmsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Errmsg)

            cmd.ExecuteNonQuery()
            Errmsg.Value = Errmsg.Value.ToString().Trim()
            l_where.Value = l_where.Value.ToString().Trim()
            If Errmsg.Value <> "SUCCESS" Then
                ramPrintChecks.Alert(Errmsg.Value)
            ElseIf Errmsg.Value = "SUCCESS" Then
                If l_where.Value <> "" Then
                    sdsCheckRegister.SelectCommand = sdsCheckRegister.SelectCommand & " AND " & l_where.Value & " ORDER BY bil_rec_pkg.get_brh_sort_str(cr.chk_reg_id) "
                    rgCheckRegister.DataSourceID = sdsCheckRegister.ID
                    rgCheckRegister.DataBind()
                End If
            End If
        Catch ex As Exception
            ramPrintChecks.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    Protected Sub GetCheckCount()
        Try
            con.Open()
            Dim CountQuery As String = " SELECT " & _
                                                    "  COUNT(*) " & _
                                      " FROM " & _
                                                    " check_register cr " & _
                                                    " , check_status cs " & _
                                      " WHERE " & _
                                                    " cr.chk_bat_id = '" & hfCheckBatId.Value & "'" & _
                                                    " AND cr.chk_status_id = cs.chk_status_id " & _
                                                    " AND NVL(cr.amount_chk, 0) > 0 " & _
                                                    " AND cs.chk_status = NVL('" & rcbViewOnly.SelectedValue & "', cs.chk_status) "
            cmd = New OracleCommand(CountQuery, con)
            rtbCheckCount.Text = cmd.ExecuteScalar()

        Catch ex As Exception
            ramPrintChecks.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    Protected Sub rgCheckRegister_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgCheckRegister.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            rntbTotal.Text = DataBinder.Eval(e.Item.DataItem, "BatchTotal").ToString
        End If
    End Sub

    Protected Sub rdfCarrierChecks_PreRender(sender As Object, e As System.EventArgs) Handles rdfCarrierChecks.PreRender
        If rdfCarrierChecks.Items.Count > 0 Then
            rdfCarrierChecks.Items(0).FireCommandEvent("Edit", "")
            rdfCarrierChecks.Rebind()
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCheckIsDeposit(ByVal ChkBatId As String) As String
        Dim ValResult As String
        Dim l_Sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand

        Try
            con.Open()
            Dim WhenValidate As String = String.Format("select chk_pkg.is_deposit_chk({0}) from dual", ChkBatId)
            cmd = New OracleCommand(WhenValidate, con)
            ValResult = "SUCCESS|" + cmd.ExecuteScalar().ToString

        Catch ex As Exception
            ValResult = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return ValResult
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function print_batch(ByVal ChkregId As String, ByVal ViewValue As String, ByVal p_action As String) As Array
        Dim ValTermResult(2) As String
        Dim ErrMsg, l_prt_bat_id As New OracleParameter
        Dim l_Sqlconnstr As New ConnString
        Dim Report As New wsBackStage
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand

        Try
            Dim PrintBatchQuery As String = " DECLARE " & _
                                                       " l_prt_bat_id        number             :=  0; " & _
                                                       " l_is_selected       varchar2(10)       :=  ecs_pkg.const_false ; " & _
                                                       " l_true_false        varchar2(10)       :=  ecs_pkg.const_false ; " & _
                                                       " l_chk_bat_id        NUMBER ;" & _
                                                       " l_message 		    varchar2(4000); " & _
                                       " BEGIN " & _
                                                       "  FOR rec IN " & _
                                                       " ( " & _
                                                             " SELECT  " & _
                                                                           " cr.chk_reg_id " & _
                                                                           " , cr.bnk_acc_id " & _
                                                                           " , cr.amount_chk " & _
                                                                           " , cr.chk_status_id " & _
                                                                           " , cr.chk_bat_id " & _
                                                                           " , (SELECT fid_ssn FROM parties WHERE pty_id = cr.pty_id) fid_ssn " & _
                                                                           " , cr.pty_id " & _
                                                              " FROM " & _
                                                                           " check_register cr " & _
                                                              " WHERE " & _
                                                                            " cr.chk_reg_id IN (" & ChkregId & ")	 " & _
                                                   " ) " & _
                                       " LOOP " & _
                                                   "  /* Verify whether if check has a valid payee address, bank address as well as not VOID. */ " & _
                                                   " /* If present, create record into check printing table. */ " & _
                                                   " l_true_false := backst_mailroom_pkg.validate_checks (   " & _
                                                                            " p_action            => :P_ACTION_CHK " & _
                                                                            " , p_chk_reg_id      => rec.chk_reg_id " & _
                                                                            " , p_bnk_acc_id      => rec.bnk_acc_id " & _
                                                                            " , p_amount_chk      => rec.amount_chk " & _
                                                                            " , p_chk_status_id   => rec.chk_status_id  " & _
                                                                            " , p_pty_fid_ssn     => rec.fid_ssn   " & _
                                                                            " , p_pty_id          => rec.pty_id  " & _
                                                                      "   );  " & _
                                                    " IF l_true_false = ECS_PKG.CONST_TRUE THEN " & _
                                                             "  /* Get next check batch print sequence number in order to print the batch items */ " & _
                                                             " IF l_prt_bat_id = 0 THEN " & _
                                                                    " SELECT cla_prt_bat_seq.nextval INTO l_prt_bat_id FROM DUAL; " & _
                                                             " END IF; " & _
                                                            " INSERT INTO  " & _
                                                                    " check_batch_print (  " & _
                                                                                        "  prt_bat_id " & _
                                                                                        "  , chk_reg_id  " & _
                                                                                        "  ) " & _
                                                                        " VALUES ( " & _
                                                                                    "   l_prt_bat_id " & _
                                                                                    "  , rec.chk_reg_id  " & _
                                                                                " );  " & _
                                                    "  END IF; " & _
                                             " l_is_selected := ECS_PKG.CONST_TRUE;  " & _
                                             " l_chk_bat_id  := rec.chk_bat_id ;" & _
                                       " END LOOP; " & _
                                         " /* Verify if user has been selected any items or not. if not, pop up the message on the screen */ " & _
                                                    " IF l_is_selected = ECS_PKG.CONST_FALSE THEN " & _
                                                                " :P_MESSAGE := 'No batch items has been selected..' ;  " & _
                                                                "ROLLBACK;" & _
                                                                "  RETURN; " & _
                                                    " END IF; " & _
                                             " /*  Generate the check number before printing the checks */ " & _
                                                 " IF :P_ACTION_CHK = 'check' AND l_prt_bat_id > 0 THEN " & _
                                                            " BEGIN " & _
                                                                    " backst_mailroom_pkg.edas_issue_chk_num (   " & _
                                                                        "   p_chk_bat_id    =>  l_chk_bat_id " & _
                                                                        " ,  p_prt_bat_id =>  l_prt_bat_id " & _
                                                                        "   , p_message     => l_message " & _
                                                                        "  );  " & _
                                                                       " IF l_message <> 'SUCCESS' THEN " & _
                                                                          "	ROLLBACK ; " & _
                                                                          "RETURN ;" & _
                                                                          "	END IF ; " & _
                                                            " EXCEPTION " & _
                                                                        "  WHEN OTHERS THEN  " & _
                                                                        " :P_MESSAGE := 'CHK_NUM_ISSUE err=' || sqlerrm ; " & _
                                                                        "ROLLBACK;" & _
                                                                        " RETURN ; " & _
                                                            " END ; " & _
                                                 " END IF; " & _
                                                 " /*  Update the check batch status as PROCESSED if it is a REISSUE batch. */ " & _
                                               "  BEGIN " & _
                                                            "  UPDATE  " & _
                                                                        " check_batches " & _
                                                            " SET " & _
                                                                        " chk_bat_status_id = chk_pkg.get_chk_bat_stat_id('PROCESSED') " & _
                                                            " WHERE " & _
                                                                        " chk_bat_id = l_chk_bat_id ; " & _
                                                            " EXCEPTION " & _
                                                                        "  WHEN OTHERS THEN " & _
                                                                        " :P_MESSAGE :=  'UPDATE check_batches err='|| sqlerrm ; " & _
                                                                        "ROLLBACK;" & _
                                                                        " RETURN ; " & _
                                                            " END; " & _
                                                            " :P_PRT_BAT_ID :=  l_prt_bat_id ; " & _
                                                            " :P_MESSAGE := 'SUCCESS' ;  " & _
                                                           " EXCEPTION " & _
                                                            "WHEN OTHERS THEN " & _
                                                          "	:P_MESSAGE := 'ERROR IN PRINT BATCH' || SQLERRM ; " & _
                                                           "ROLLBACK ; " & _
                                       " END; "
            con.Open()
            cmd = New OracleCommand(PrintBatchQuery, con)
            cmd.CommandType = Data.CommandType.Text

            l_prt_bat_id = New OracleParameter("P_PRT_BAT_ID", OracleType.Char, 500)
            l_prt_bat_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_prt_bat_id)

            Dim p_action_chk As New OracleParameter("P_ACTION_CHK", OracleType.VarChar)
            p_action_chk.Value = p_action
            cmd.Parameters.Add(p_action_chk)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            l_prt_bat_id.Value = l_prt_bat_id.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                ValTermResult(0) = "SUCCESS"
                If l_prt_bat_id.Value <> "" Then
                    ValTermResult(1) = l_prt_bat_id.Value
                End If
            Else
                ValTermResult(0) = "ERROR"
                ValTermResult(1) = ErrMsg.Value
            End If

        Catch ex As Exception
            ValTermResult(0) = "ERROR"
            ValTermResult(1) = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return ValTermResult
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBatchID(ByVal BatchID As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_BatchId As String = ""
        Dim result As String = "SUCCESS"
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            Dim PrintQuery As String = " SELECT " & _
                                       " cla_mail_sort_page_seq.nextval " & _
                                " FROM " & _
                                       " dual "
            con.Open()
            cmd = New OracleCommand(PrintQuery, con)
            l_BatchId = cmd.ExecuteScalar()
            result = "SUCCESS|" + l_BatchId
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    Protected Sub HideReprintCheck()
        Dim result As String
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db")))

        Try
            Dim hideReprintCheckQry As String = " SELECT " & _
                                                         " chk_pkg.user_can_reprint('" & Session("userName") & "') " & _
                                                  " FROM " & _
                                                         " dual "

            con.Open()
            Dim cmd As New OracleCommand(hideReprintCheckQry, con)
            result = cmd.ExecuteScalar.ToString()

            If result = "TRUE" Then
                rbRePrintChecks.Visible = True
            Else
                rbRePrintChecks.Visible = False
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
