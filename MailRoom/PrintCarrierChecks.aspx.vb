
''================================================================================================================================
'' Purpose : PrintCarrier Check Batch.

''   Who                        When             What
'' --------                    -------          -------
''  Kavi,Sethu                 28-Jan-16        Intial
''
''  Uma                        22-Mar-16        Revisit
''
''  Freeda.S.N                 16-sep-16        To add StyleSheet
'' 
''  Freeda.S.N                 12-Dec-16        To add Ajax Loading Panel
''
''  Saranya. A                 03-Mar-17        To add checkboxitems ComboBox  for Status in Find window
''
''  Vijaya Vaishnavi.J.M       03-Mar-17        Added Creation Date in RadWindow (rwCarrierCheckes)
''
''  Ramsekar.K                 04-Apr-17        Adjust Grid height based on brower window height. Restrict enter key in memo column.
''
''  Vijaya Vaishnavi. J.M      07-Jul-17        Changed the alert message in print_batchSuccess
''
''  Nithya.R                   16-Jan-18        Converted EDS (edsCheckBatches) into SDS (sdsCheckBatches)
''
''  Vijaya Vaishnavi J M       31-Mar-20        Change the datatype of oracleparameter from 'varchar' into 'char'
''                                              To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                              Function Name - GetDefalutWhere, UpdateMemo, print_batch
'' Sridevi K R, Subashree S    14-Jul-20        Rdf to Trdx conversion and Changed Report calling path via ReportsWS webservice.
''
'' Subashree S                 01-Sep-20        To rename the trdx report "CheckCarrier" to "CarrierCheck"
'' ================================================================================================================================
Imports System.Web.UI
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class MailRoom_PrintCarrierChecks
    Inherits System.Web.UI.Page
    Dim l_constr As New ConnString
    Dim con As New OracleConnection
    Dim chkRegKey As String
    Dim Report As New wsBackStage
    Dim GetLogoPath As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If Not Page.IsPostBack Then
            hideReprintCheck()
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsMailRoom.asmx"))
        sdsCheckregister.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsStatus.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        '' Added by Nithya.R on 01-16-2018
        sdsCheckBatches.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        rbRePrintChecks.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbCheckFind.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        hfLogoPath.Value = GetLogoPath.GetServerPath()
    End Sub

    ''Added by Sridevi on 28-Apr-2020 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPrintCarrierChecksReport(ByVal trdxparamlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CarrierCheck", trdxparamlist, "pdf")
        Return OutFileName
    End Function
    Protected Sub btnCheckReturn_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnCheckReturn.Click
        rdfCarrierChecks.IsItemInserted = False
        rdfCarrierChecks.Rebind()
        GetDefalutWhere()
        GetCheckCount()
    End Sub

    Protected Sub rcbViewOnly_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbViewOnly.SelectedIndexChanged
        If hfCheckBatId.Value <> "" Then
            GetDefalutWhere()
            GetCheckCount()
        End If
    End Sub

    Protected Sub GetDefalutWhere()
        Dim cmd As New OracleCommand
        Dim Errmsg As OracleParameter
        Dim l_where As OracleParameter
        Try
            Dim Query As String = " DECLARE " & _
                                            " l_where varchar2(1024) ; " & _
                                            " l_chk_stat_id check_register.chk_status_id%TYPE ; " & _
                                  " BEGIN   " & _
                                            " /* Construct a WHERE clause based on user selection and display check Register info  */ " & _
                                            " /* on the screen. Otherwise, display all the entries of the batch number. */ " & _
                                            " IF :P_VIEW_OPTION IS NULL THEN    " & _
                                                    " l_where := '' ;           " & _
                                            " ELSE  " & _
                                                    " l_chk_stat_id := chk_pkg.get_chk_stat_id(:P_VIEW_OPTION) ; " & _
                                                    " l_where := 'cr.chk_status_id = ' || l_chk_stat_id ; " & _
                                                    " :P_WHERE := l_where;      " & _
                                            " END IF ;      " & _
                                            " :P_MESSAGE := 'SUCCESS' ;         " & _
                                            " EXCEPTION     " & _
                                                 " WHEN OTHERS THEN             " & _
                                                 " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " & _
                                                 "  ROLLBACK ; " & _
                                  " END; "

            con.ConnectionString = l_constr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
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
                ramPrintCarrierCheck.Alert(Errmsg.Value)
            ElseIf Errmsg.Value = "SUCCESS" Then
                If l_where.Value <> "" Then
                    sdsCheckregister.SelectCommand = sdsCheckregister.SelectCommand & " AND " & l_where.Value & " ORDER BY bil_rec_pkg.get_brh_sort_str(cr.chk_reg_id) "
                Else
                    sdsCheckregister.SelectCommand = sdsCheckregister.SelectCommand & " ORDER BY bil_rec_pkg.get_brh_sort_str(cr.chk_reg_id) "
                End If
                rgCheckRegister.DataSourceID = sdsCheckregister.ID
                rgCheckRegister.DataBind()

                '' Added by Nithya.R on 01-17-2018
                If rgCheckRegister.MasterTableView.Items.Count > 0 Then
                    rntbTotal.Text = rgCheckRegister.MasterTableView.Items(0).GetDataKeyValue("BatchTotal").ToString()
                Else
                    rntbTotal.Text = "0"
                End If
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()

        End Try
    End Sub

    Protected Sub GetCheckCount()
        Dim cmd As New OracleCommand
        Try
            con.Open()
            Dim CountQuery As String = " SELECT " & _
                                                "  COUNT(*) " & _
                                      "  FROM   " & _
                                                " check_register cr " & _
                                                " , check_status cs " & _
                                      " WHERE   " & _
                                                " cr.chk_bat_id = " & hfCheckBatId.Value & " " & _
                                                " AND cr.chk_status_id = cs.chk_status_id " & _
                                                " AND NVL(cr.amount_chk, 0) > 0 " & _
                                                " AND cs.chk_status = NVL('" & rcbViewOnly.SelectedValue & "', cs.chk_status) "
            cmd = New OracleCommand(CountQuery, con)
            rtbCheckCount.Text = cmd.ExecuteScalar()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    Protected Sub rgCheckRegister_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCheckRegister.ItemCommand
        If e.CommandName = "Update" Then
            Dim rtbMemo As String = TryCast(e.Item.FindControl("rtbMemo"), RadTextBox).Text
            chkRegKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("chk_reg_id").ToString
            UpdateMemo(chkRegKey, rtbMemo)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                chkRegKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("chk_reg_id").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            chkRegKey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Sort" Or e.CommandName = "RebindGrid" Or e.CommandName = "Cancel" Then
            GetDefalutWhere()
        End If

    End Sub

    Protected Sub UpdateMemo(ByVal chkRegKey As String, ByVal rtbMemo As String)
        Dim ErrorMsg As OracleParameter
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand

        Try
            Dim updateQuery As String = " BEGIN " & _
                                                " UPDATE " & _
                                                " 	    check_register " & _
                                                " SET " & _
                                                " 	    memo = :P_MEMO " & _
                                                " WHERE " & _
                                                " 	    chk_reg_id = :P_CHK_REG_ID ; " & _
                                                "       :P_MESSAGE := 'SUCCESS' ; " & _
                                                " EXCEPTION " & _
                                                "       WHEN OTHERS THEN " & _
                                                "       :P_MESSAGE := 'Error in Updating - ' || SQLERRM ; " & _
                                        " END ; "

            con.Open()
            cmd = New OracleCommand(updateQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_MEMO", OracleType.VarChar, 80).Value = rtbMemo
            cmd.Parameters.Add("P_CHK_REG_ID", OracleType.Number, 10).Value = chkRegKey

            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)
            cmd.ExecuteNonQuery()
            rgCheckRegister.EditIndexes.Clear()
            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
            If ErrorMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrorMsg.Value)
            Else
                GetDefalutWhere()
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rgCheckRegister_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCheckRegister.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCheckRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgCheckRegister.EditIndexes.Count > 0 Or rgCheckRegister.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("Edit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lblCheckHdr As Label = DirectCast(cmdItem.FindControl("lblCheckHdr"), Label)
                lblCheckHdr.Text = "Edit Check : " + DataBinder.Eval(e.Item.DataItem, "RecipientName").ToString
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCheckRegister.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 101
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 102
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                    '' Added by Nithya.R on 01-22-18
                    TryCast(edititem.FindControl("rtbMemo"), RadTextBox).Focus()
                End If
            End If
        End If

    End Sub

    Protected Sub rdfCarrierChecks_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfCarrierChecks.PreRender
        If rdfCarrierChecks.Items.Count > 0 Then
            rdfCarrierChecks.Items(0).FireCommandEvent("Edit", "")
            rdfCarrierChecks.Rebind()
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCheckIsDePosit(ByVal ChkBatId As String) As String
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
            ValResult = "ERROR|" + ex.Message.ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return ValResult
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function print_batch(ByVal ChkBatId As String, ByVal ChkregId As String, ByVal action As String) As String
        Dim ValTermResult As String = ""
        Dim ErrMsg, l_prt_bat_id As OracleParameter
        Dim l_Sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand

        Try

            Dim PrintQuery As String = " DECLARE        " & _
                                                        " l_view_only       varchar2(1)       :=  'N'; " & _
                                                        " l_prt_bat_id      number            :=  0;   " & _
                                                        " l_is_selected     varchar2(10)      :=  ecs_pkg.const_false ; " & _
                                                        " l_true_false      varchar2(10)      :=  ecs_pkg.const_false ; " & _
                                                        " l_chk_bat_id      NUMBER ;                                    " & _
                                                        " p_action          varchar2(10)  := '" & action & "'; " & _
                                                        " l_message 		varchar2(4000); " & _
                                       " BEGIN          " & _
                                                        " :P_PRT_BAT_ID   :=  NULL ;    " & _
                                                        "  FOR rec IN                   " & _
                                                        " (     " & _
                                                                " SELECT    " & _
                                                                            " cr.chk_reg_id      " & _
                                                                            " , cr.bnk_acc_id    " & _
                                                                            " , cr.amount_chk    " & _
                                                                            " , cr.chk_status_id " & _
                                                                            " , cr.chk_bat_id    " & _
                                                                            " , (SELECT fid_ssn FROM parties WHERE pty_id = cr.pty_id) fid_ssn " & _
                                                                            " , cr.pty_id        " & _
                                                                " FROM      " & _
                                                                            " check_register cr  " & _
                                                                " WHERE     " & _
                                                                            " cr.chk_reg_id IN (" & ChkregId & ")	 " & _
                                                        " ) " & _
                                                " LOOP      " & _
                                                        "  /* Verify whether if check has a valid payee address, bank address as well as not VOID. */ " & _
                                                        "  /* If present, create record into check printing table. */   " & _
                                                        "  l_true_false := backst_mailroom_pkg.validate_checks (        " & _
                                                                            " p_action            => p_action           " & _
                                                                            " , p_chk_reg_id      => rec.chk_reg_id     " & _
                                                                            " , p_bnk_acc_id      => rec.bnk_acc_id     " & _
                                                                            " , p_amount_chk      => rec.amount_chk     " & _
                                                                            " , p_chk_status_id   => rec.chk_status_id  " & _
                                                                            " , p_pty_fid_ssn     => rec.fid_ssn        " & _
                                                                            " , p_pty_id          => rec.pty_id         " & _
                                                                      "   );  " & _
                                                        " IF l_true_false = ECS_PKG.CONST_TRUE THEN " & _
                                                             "  /* Get next check batch print sequence number in order to print the batch items */ " & _
                                                             " IF l_prt_bat_id = 0 THEN             " & _
                                                                    " SELECT cla_prt_bat_seq.nextval INTO l_prt_bat_id FROM DUAL; " & _
                                                             " END IF;      " & _
                                                             " INSERT INTO  " & _
                                                                    " check_batch_print (           " & _
                                                                                    "  prt_bat_id   " & _
                                                                                    "  , chk_reg_id " & _
                                                                                    "  )            " & _
                                                                    " VALUES ( " & _
                                                                                "   l_prt_bat_id    " & _
                                                                                "  , rec.chk_reg_id " & _
                                                                            " );  " & _
                                                            "  END IF; " & _
                                                            " l_is_selected := ECS_PKG.CONST_TRUE;  " & _
                                                            " l_chk_bat_id  := rec.chk_bat_id ;     " & _
                                                " END LOOP; " & _
                                                    " /* Verify if user has been selected any items or not. if not, pop up the message on the screen */ " & _
                                                    " IF l_is_selected = ECS_PKG.CONST_FALSE THEN " & _
                                                                " :P_MESSAGE := 'No batch items has been selected..' ;  " & _
                                                                " ROLLBACK; " & _
                                                                " RETURN;   " & _
                                                    " END IF; " & _
                                                    " /*  Generate the check number before printing the checks */ " & _
                                                    " IF p_action = 'check' AND l_prt_bat_id > 0 THEN " & _
                                                            " BEGIN " & _
                                                                        " backst_mailroom_pkg.issue_check_number (   " & _
                                                                        "   p_chk_bat_id    =>  l_chk_bat_id    " & _
                                                                        " ,  p_prt_bat_id   =>  l_prt_bat_id    " & _
                                                                        "   , p_message     => l_message        " & _
                                                                        "  );  " & _
                                                                        " IF l_message <> 'SUCCESS' THEN        " & _
                                                                            " :P_MESSAGE := l_message ; " & _
                                                                          "	ROLLBACK ;  " & _
                                                                          "RETURN ;     " & _
                                                                          "	END IF ;    " & _
                                                            " EXCEPTION " & _
                                                                        "  WHEN OTHERS THEN     " & _
                                                                        " :P_MESSAGE := 'CHK_NUM_ISSUE err=' || sqlerrm ; " & _
                                                                        "ROLLBACK;  " & _
                                                                        " RETURN ;  " & _
                                                            " END ; " & _
                                                    " END IF; " & _
                                                    " /*  Update the check batch status as PROCESSED if it is a REISSUE batch. */ " & _
                                                "  BEGIN    " & _
                                                            " UPDATE    " & _
                                                                        " check_batches " & _
                                                            " SET       " & _
                                                                        " chk_bat_status_id = chk_pkg.get_chk_bat_stat_id('PROCESSED') " & _
                                                            " WHERE     " & _
                                                                        " chk_bat_id = l_chk_bat_id ; " & _
                                                            " EXCEPTION " & _
                                                                        " WHEN OTHERS THEN " & _
                                                                        " :P_MESSAGE :=  'UPDATE check_batches err='|| sqlerrm ; " & _
                                                                        " ROLLBACK; " & _
                                                                        " RETURN ;  " & _
                                                " END;      " & _
                                                " :P_PRT_BAT_ID :=  l_prt_bat_id ;  " & _
                                                " :P_MESSAGE := 'SUCCESS' ;         " & _
                                                " EXCEPTION                 " & _
                                                     " WHEN OTHERS THEN     " & _
                                                     "	:P_MESSAGE := 'ERROR IN PRINT BATCH' || SQLERRM ; " & _
                                                     "ROLLBACK ; " & _
                                       " END; "
            con.Open()
            cmd = New OracleCommand(PrintQuery, con)
            cmd.CommandType = Data.CommandType.Text

            l_prt_bat_id = New OracleParameter("P_PRT_BAT_ID", OracleType.Number, 10)
            l_prt_bat_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_prt_bat_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                If action = "check" Or action = "reprint" And l_prt_bat_id.Value > 0 Then
                    ValTermResult = "SUCCESS" + "|" + l_prt_bat_id.Value.ToString

                ElseIf action = "reprint" And l_prt_bat_id.Value = 0 Then
                    ValTermResult = "REPRINT" + "|" + l_prt_bat_id.Value.ToString
                End If
            Else
                ValTermResult = "ERROR" + "|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            ValTermResult = "ERROR" + "|" + ex.Message.ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return ValTermResult
    End Function

    Protected Sub hideReprintCheck()
        '''' To hide reprint Button based on User 
        Dim l_sqlconnstr As New ConnString
        Dim result As String
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db")))

        Try
            Dim hideReprintCheckQry As String = "SELECT chk_pkg.user_can_reprint('" & Session("userName") & "') FROM DUAL"

            con.Open()
            cmd = New OracleCommand(hideReprintCheckQry, con)
            result = cmd.ExecuteScalar.ToString()

            If result = "TRUE" Then
                rbRePrintChecks.Visible = True
            Else
                rbRePrintChecks.Visible = False
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub rgCheckRegister_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCheckRegister.PreRender
        If chkRegKey <> "" Then
            If rgCheckRegister.MasterTableView.FindItemByKeyValue("chk_reg_id", Convert.ToDecimal(chkRegKey)) IsNot Nothing Then
                rgCheckRegister.MasterTableView.FindItemByKeyValue("chk_reg_id", Convert.ToDecimal(chkRegKey)).Selected = True
            End If
        End If
    End Sub

    'Added by Freeda.S.N(12-Dec-16) for Ajax Loading Panel
    <WebMethod(EnableSession:=True)>
    Public Shared Function PrintChk(ByVal BatchID As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_BatchId As String = ""
        Dim result As String = "SUCCESS"
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            Dim qury As String = " SELECT " & _
                                 " cla_mail_sort_page_seq.nextval " & _
                          " from " & _
                                 " dual "
            con.Open()
            cmd = New OracleCommand(qury, con)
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

    'Added by Freeda.S.N(12-Dec-16)for Ajax Loading Panel
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
