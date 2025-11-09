'================================================================================================================================
' Purpose : Using this screen to Void-Replace, Void-Reprocess, Void-Cancel a check.
'
''  Who             When          What
''--------        -------         -------
''Siddharth      04-Sep-2015      Intial
''Siddharth.R    17-Mar-2016      Removed the loop in process_reissue and process_cancel_reprocess named routines
''Anandhi.V      21-OCT-2016      Ask confirmation to user when bank account mismatch between plan claim info and check register
''Ramsekar.K     31-Mar-2017      Added Style sheet. Adjust the Grid Height. Restrict Enter Key in memo column.
''Saranya. A     16-Jan-2020      MemberID Changes in rgChkRegister Grid and Details window rdfCheckDetails RadWindow.
''Vijaya Vaishnavi J M 31-Mar-2020 Change the datatype of oracleparameter from 'varchar' into 'char'
'                                  To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
'                                  Function Name - process_reissue, btnConfirm_Click
''================================================================================================================================
' Grid used
' 1.rgChkRegister - SQLDataSource - sdsCheckRegister
'
' RadDataform used
' 1.rdfCheckDetails - SQLDataSource - sdsCheckDetails
'================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services

Partial Class MailRoom_CheckRegisterOperation
    Inherits System.Web.UI.Page
    Dim l_Where As String
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim msg As New OracleParameter
    Dim l_chk_reg_id As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbBatch As RadComboBox = TryCast(ucCheckBatch.FindControl("rcbBatch"), RadComboBox)
        rcbBatch.OnClientSelectedIndexChanged = "rcbBatch_OnClientSelectedIndexChanged"
        rcbBatch.OnClientTextChange = "rcbBatch_OnClientTextChange"
        rcbBatch.OnClientKeyPressing = "OnClientKeyPressing"
        rcbBatch.OnClientDropDownOpening = "rcbBatch_DropDownOpening"
        rcbBatch.TabIndex = 1

        sdsEmpty.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsCheckRegister.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsCheckDetails.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        rwCheckDetails.VisibleOnPageLoad = False

        If rgChkRegister.MasterTableView.Items.Count = 0 Then
            rgChkRegister.DataSourceID = sdsEmpty.ID
        End If

        rbGetChecks.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Public Sub GetChecks()
        Dim rcbBatch As RadComboBox = TryCast(ucCheckBatch.FindControl("rcbBatch"), RadComboBox)

        If rcbBatch.SelectedValue <> "" Then
            l_Where += "cr.chk_bat_id=" + rcbBatch.SelectedValue + " AND "
        End If

        If rtbCheck.Text <> "" Then
            l_Where += "cr.chk_number=" + rtbCheck.Text + " AND "
        End If

        If rdpFromDate.SelectedDate IsNot Nothing Or rdpToDate.SelectedDate IsNot Nothing Then
            l_Where += "cr.chk_date>='" + Format(Convert.ToDateTime(rdpFromDate.SelectedDate), "dd-MMM-yyyy").ToString + "' AND "
        End If

        If rdpToDate.SelectedDate IsNot Nothing Then
            l_Where += "cr.chk_date<='" + Format(Convert.ToDateTime(rdpToDate.SelectedDate), "dd-MMM-yyyy").ToString + "' AND "
        End If

        l_Where += "cr.reconciliation_date is null AND NOT EXISTS (SELECT 1 FROM check_batches cb JOIN check_batch_types cbt ON ( cb.chk_bat_typ_id = cbt.chk_bat_typ_id AND (cbt.chk_bat_typ_code = 'CARR_PAY' OR cbt.chk_bat_typ_code = 'MBI' OR cbt.chk_bat_typ_code = 'UNIV_PAY')) WHERE cb.chk_bat_id = cr.chk_bat_id)"

        If l_Where <> String.Empty Then
            sdsCheckRegister.SelectCommand = sdsCheckRegister.SelectCommand & " WHERE " & l_Where
            rgChkRegister.DataSourceID = sdsCheckRegister.ID
            rgChkRegister.DataBind()
        End If
    End Sub

    Protected Sub rbGetChecks_Click(sender As Object, e As System.EventArgs) Handles rbGetChecks.Click
        GetChecks()
    End Sub

    Protected Sub rgChkRegister_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgChkRegister.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            GetChecks()
        End If

        If e.CommandName = "Page" Or e.CommandName = "ChangePageSize" Then
            GetChecks()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Or e.CommandName = "Update" Then
            If e.Item.ItemIndex <> -1 Then
                l_chk_reg_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("chk_reg_id").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_chk_reg_id = ""
        End If

        If e.CommandName = "RowClick" Then
            hfChkRegID.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("chk_reg_id").ToString
        End If

        If e.CommandName = "Update" Then
            Dim rtbMemo As RadTextBox = TryCast(e.Item.FindControl("rtbMemo"), RadTextBox)

            Try
                Dim MemoQuery As String = " DECLARE " & _
                                         " BEGIN " & _
                                        " UPDATE " & _
                                                 " check_register " & _
                                           " SET " & _
                                                 " memo = :P_MEMO " & _
                                         " WHERE " & _
                                                 " chk_reg_id = :P_CHK_REG_ID ; " & _
                                         " END ; "

                con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(MemoQuery, con)
                cmd.Parameters.Add("P_CHK_REG_ID", OracleType.Int32, 10).Value = hfChkRegID.Value
                If rtbMemo.Text IsNot Nothing Then
                    cmd.Parameters.Add("P_MEMO", OracleType.VarChar, 80).Value = rtbMemo.Text
                End If
                cmd.ExecuteNonQuery()
            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    ramChkRegister.Alert(ex.Message.Replace("""", "'"))
                Else
                    ramChkRegister.Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            GetChecks()
        End If
    End Sub

    Protected Sub rgChkRegister_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgChkRegister.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgChkRegister.EditIndexes.Count > 0 Or rgChkRegister.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("ChkEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                End If
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgChkRegister.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 52
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 53
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rdfCheckDetails_PreRender(sender As Object, e As System.EventArgs) Handles rdfCheckDetails.PreRender
        If rdfCheckDetails.Items.Count > 0 Then
            rdfCheckDetails.Items(0).FireCommandEvent("Edit", "")
            rdfCheckDetails.Rebind()
        End If
    End Sub

    '------Created by siddharth.R (03-08-2016)---------'
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetDetails() As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim Details_count As String = ""
        Dim DetailQuery As String = ""
        Dim l_connstsr As New ConnString
        Dim drDetails As OracleDataReader

        Try
            con.ConnectionString = l_connstsr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            DetailQuery = String.Format(" SELECT " & _
                                           " chk_pkg.get_chk_stat_id('NEW')           Chknew" & _
                                           ", chk_pkg.get_chk_stat_id('RE-ISSUE')      ChkReissue" & _
                                    " FROM " & _
                                           " dual ")
            cmd = New OracleCommand(DetailQuery, con)
            drDetails = cmd.ExecuteReader()

            If drDetails.HasRows Then
                drDetails.Read()
                Details_count = String.Format("{0}|{1}", drDetails("Chknew").ToString, drDetails("ChkReissue").ToString)
                drDetails.Close()
            End If
        Catch ex As Exception
            Details_count = "ERROR"
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return Details_count
    End Function

    Protected Sub rbProcess_Click(sender As Object, e As System.EventArgs) Handles rbProcess.Click
        If rgChkRegister.MasterTableView.Items.Count > 0 Then
            If rcbCheck.SelectedValue = "Void-Replace" Then
                process_reissue()
            ElseIf rcbCheck.SelectedValue = "Void-Cancel" Then
                btnConfirm_Click(e, New System.EventArgs)
            End If
        End If
    End Sub

    '' Modified by Anandhi on 21-OCT-2016 to ask confirmation when bank account mismatch
    Public Sub process_reissue()
        Dim REISS_BNK_ID As New OracleParameter
        Try
            Dim ReissueQuery As String = " DECLARE " & _
                                             "	l_chk_result	VARCHAR2(100) ; " & _
                                             "  l_action        VARCHAR2(20) ; " & _
                                             "  l_bnk_acc_id    NUMBER ; " & _
                                             "  l_void_account  VARCHAR2(10) ; " & _
                                             "  l_reissue_account VARCHAR2(10) ;" & _
                                     " BEGIN " & _
                                              " IF pym_pkg.is_credit_card_pym( :P_CHK_REG_ID ) = ecs_pkg.const_true THEN " & _
                                                     " l_chk_result := 'CREDIT_CARD' ; " & _
                                              " ELSE " & _
                                                     " l_chk_result := pym_pkg.chk_cancel_msg( :P_CHK_REG_ID , l_action );  " & _
                                              " END IF; " & _
                                              " IF l_chk_result IS NOT NULL THEN " & _
                                                    " IF  l_chk_result   = 'DEPOSIT' THEN " & _
                                                          " :P_MESSAGE :='This operation can not be performed on a deposit. Please De-Select and try again.' ; " & _
                                                                " ROLLBACK ; " & _
                                                                " RETURN ; " & _
                                                    " ELSIF l_chk_result   = 'UN_PRINTED_CHECK' THEN " & _
                                                          " :P_MESSAGE :='This operation can only be performed FOR PRINTED checks.' ;" & _
                                                                " ROLLBACK ; " & _
                                                                " RETURN ; " & _
                                                    " ELSIF l_chk_result   = 'RECONCILED_CHECK' THEN " & _
                                                          " :P_MESSAGE :='This operation can not be performed.  This check has already been reconciled.' ;" & _
                                                                " ROLLBACK ; " & _
                                                                " RETURN ; " & _
                                                    " ELSIF l_chk_result   = 'CREDIT_CARD' THEN " & _
                                                         " :P_MESSAGE :='This operation can not be performed on a CREDIT CARD Payment.' ; " & _
                                                               " ROLLBACK ; " & _
                                                               " RETURN ; " & _
                                                    " END IF ; " & _
                                             " ELSE " & _
                                                    "  /* -- Void the check AND Negate check Register payment details */ " & _
                                                    "  /* -- Allow ADJUSTED claims as well */ " & _
                                                    "  /* -- 10/19/2016; Jambu; Check to see if the bank account number has changed */ " & _
                                                    "  /* -- Check the present bank account defined in plan_claim_info */ " & _
                                                          "  BEGIN " & _
                                                                   " SELECT UNIQUE " & _
                                                                        " pym_pkg.get_pym_bnk_acc_id(clm_hdr_id) " & _
                                                                        "   INTO " & _
                                                                        "   l_bnk_acc_id " & _
                                                                    " FROM " & _
                                                                           "  claim_hdrs " & _
                                                                  " WHERE  " & _
                                                                           " clm_hdr_id IN (SELECT clm_hdr_id FROM check_reg_payment_details WHERE chk_reg_id = :P_CHK_REG_ID ) ; " & _
                                                                 " EXCEPTION " & _
                                                                         "   WHEN OTHERS THEN  " & _
                                                                         " :P_MESSAGE :=' Could not get correct bank account ';  " & _
                                                                         " ROLLBACK;  " & _
                                                                         " RETURN ; " & _
                                                            " END ;  " & _
                                                    "  /* -- Check the present bank account defined in plan_claim_info */ " & _
                                                    "  /* -- Now see if the old bank account in the check register is different from now */ " & _
                                                    "  IF :P_BNK_ACC_ID <> l_bnk_acc_id THEN " & _
                                                        " SELECT bnk_acc_code INTO l_void_account FROM bank_accounts WHERE bnk_acc_id =  :P_BNK_ACC_ID ;" & _
                                                        " SELECT bnk_acc_code INTO l_reissue_account FROM bank_accounts WHERE bnk_acc_id =  l_bnk_acc_id ;" & _
                                                              " :P_MESSAGE := ' CONFIRM| The bank accounts are different. Void:  ' || l_void_account || '; Reissue: ' || l_reissue_account || '. Please confirm' ;" & _
                                                              " :P_REISS_BNK_ID := l_bnk_acc_id ; " & _
                                                              " RETURN ; " & _
                                                    " ELSE " & _
                                                            " chk_pkg.void_reissue_check (  p_chk_reg_id => :P_CHK_REG_ID); " & _
                                                    " END IF; " & _
                                            " END IF; " & _
                                             " /* -- Time to commit */ " & _
                                            " COMMIT ; " & _
                                            " :P_MESSAGE :='Check Operation Completed '; " & _
                                        " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                                        " END ; "


            con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(ReissueQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CHK_REG_ID", OracleType.Int32).Value = hfChkRegID.Value
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Int32).Value = rgChkRegister.MasterTableView.GetSelectedItems(0).GetDataKeyValue("bnk_acc_id")
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            REISS_BNK_ID = New OracleParameter("P_REISS_BNK_ID", OracleType.Int32, 10)
            REISS_BNK_ID.Direction = ParameterDirection.Output
            cmd.Parameters.Add(REISS_BNK_ID)

            cmd.ExecuteNonQuery()
            msg.Value = msg.Value.ToString().Trim()
            If msg.Value.ToString <> "" Then
                If msg.Value.ToString.Split("|").Length > 1 Then
                    hfChkBnkMsg.Value = msg.Value.ToString.Split("|")(1)
                    hfReissueBnkId.Value = REISS_BNK_ID.Value
                    ScriptManager.RegisterStartupScript(Me, Page.GetType, "Script", "chkBankAccount() ;", True)
                Else
                    ramChkRegister.Alert(msg.Value.ToString)
                End If

            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        GetChecks()
    End Sub

    'Using the method to get a Claim count
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetClaimCount(ByVal chk_reg_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ClaimCountquery As String = ""
        Dim clm_count As String = ""
        Dim l_ConnStr As New ConnString

        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()
            ClaimCountquery = " SELECT chk_pkg.get_clm_count('" & chk_reg_id & "') FROM dual "
            cmd = New OracleCommand(ClaimCountquery, con)
            clm_count = cmd.ExecuteScalar
        Catch ex As Exception
            clm_count = "ERROR"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return clm_count
    End Function

    ''Used to Reissue check if bank account mismatch 
    '' Added by Anandhi on 21-Oct-2016
    <WebMethod(EnableSession:=True)> _
    Public Shared Function chkReissue(ByVal chk_reg_id As String, ByVal bnk_acc_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ChkReissuequery As String = ""
        Dim result As String = ""
        Dim l_ConnStr As New ConnString

        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()
            cmd = New OracleCommand("chk_pkg.void_reissue_check", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CHK_REG_ID", OracleType.Number, 10).Value = chk_reg_id
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number, 10).Value = bnk_acc_id
            cmd.ExecuteNonQuery()
        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub btnConfirm_Click(sender As Object, e As System.EventArgs) Handles btnConfirm.Click
        Try
            Dim ReprocessQuery As String = " DECLARE " & _
                                             " l_chk_result    varchar2(100); " & _
                                             " l_pym_result    varchar2(100); " & _
                                             " l_clm_result    varchar2(100); " & _
                                             " l_rep_result    varchar2(100); " & _
                                             " l_repr_clm_hdr_id  number(10); " & _
                                             " l_cnt            number := 0; " & _
                                     " BEGIN " & _
                                                    " /* --Ensure IF check IS voidable. IF not, raise an error message. */  " & _
                                                    " l_chk_result := pym_pkg.chk_cancel_msg( :P_CHK_REG_ID , :P_ACTION); " & _
                                                    " IF l_chk_result IS NOT NULL THEN " & _
                                                          " IF  l_chk_result   = 'DEPOSIT' THEN  " & _
                                                                " :P_MESSAGE :='This operation can not be performed on a deposit. Please De-Select and try again.' ; " & _
                                                                " ROLLBACK;  " & _
                                                                " RETURN;  " & _
                                                          " ELSIF l_chk_result   = 'UN_PRINTED_CHECK' THEN " & _
                                                                " :P_MESSAGE :='This operation can only be performed FOR PRINTED checks.'; " & _
                                                                " ROLLBACK;  " & _
                                                                " RETURN;  " & _
                                                          " ELSIF l_chk_result   = 'RECONCILED_CHECK' THEN " & _
                                                                " :P_MESSAGE :='This operation can not be performed.  This check has already been reconciled. '; " & _
                                                                " ROLLBACK;  " & _
                                                                " RETURN;  " & _
                                                          " ELSIF l_chk_result   = 'ADJUSTED_CLAIM' THEN  " & _
                                                                " :P_MESSAGE :='This operation can not be performed.  This check contains an adjusted claim. '; " & _
                                                                " ROLLBACK;  " & _
                                                                " RETURN;  " & _
                                                          " ELSE  " & _
                                                                " :P_MESSAGE :='This operation can not be performed due to ' || l_chk_result ; " & _
                                                                " ROLLBACK;  " & _
                                                                " RETURN; " & _
                                                         " END IF ;  " & _
                                                " ELSE  " & _
                                                              " /* -- Void the check AND Negate check Register payment details */ " & _
                                                      " BEGIN  " & _
                                                               " chk_pkg.void_check (  p_chk_reg_id => :P_CHK_REG_ID, p_action  =>  :P_ACTION );  " & _
                                                          " EXCEPTION  WHEN OTHERS THEN  " & _
                                                                " :P_MESSAGE :='Void Check failed for chk_reg_id ' || :P_CHK_REG_ID || ' Error=' || sqlerrm ;  " & _
                                                                " ROLLBACK; " & _
                                                                " RETURN;  " & _
                                                         " END; " & _
                                                                " /* -- check to see IF any claims came FROM FACTS  FOR the given check register ID. */  " & _
                                                                " /* -- IF THEN, popup user error message. FACTS claims will NOT be allowed to change. */  " & _
                                                          " SELECT  " & _
                                                                    " count(*)  " & _
                                                            " INTO  " & _
                                                                    " l_cnt " & _
                                                             " FROM " & _
                                                                    " claim_hdrs ch  " & _
                                                                    " , check_reg_payment_details crpd " & _
                                                           " WHERE  " & _
                                                                    " crpd.chk_reg_id = :P_CHK_REG_ID " & _
                                                                    " AND ch.clm_hdr_id = crpd.clm_hdr_id " & _
                                                                    " AND ch.reject_status_change_flag = 'Y'    ;  " & _
                                                          " /* --UPDATEs claim status as PAY AND 'N' IF there IS no FACTS claim . */  " & _
                                                          " /* --This routine has been added based on discussion had with Russ AND Jambu */  " & _
                                                          " IF l_cnt = 0  THEN  " & _
                                                                  " BEGIN  " & _
                                                                           " UPDATE " & _
                                                                                    " claim_hdrs  " & _
                                                                             " SET  " & _
                                                                                    " complete_flag = 'N'  " & _
                                                                                    " , clm_sta_id = clm_pkg.get_clm_sta_id('PAY') " & _
                                                                          " WHERE   " & _
                                                                                    " clm_sta_id = clm_pkg.get_clm_sta_id('PAID')  " & _
                                                                                    " AND complete_flag = 'Y'  " & _
                                                                                    " AND clm_hdr_id in   " & _
                                                                                    " (   SELECT  " & _
                                                                                                  " clm_hdr_id  " & _
                                                                                         " FROM   " & _
                                                                                                  " check_reg_payment_details  " & _
                                                                                         " WHERE  " & _
                                                                                                  " chk_reg_id  = :P_CHK_REG_ID  ) ;  " & _
                                                                   " EXCEPTION  WHEN OTHERS THEN  " & _
                                                                   " :P_MESSAGE := 'Claim update(s) to PAY status failed for chk_reg_id ' || :P_CHK_REG_ID || ' Error=' || sqlerrm ; " & _
                                                                  " ROLLBACK;  " & _
                                                                  " RETURN;  " & _
                                                           " END; " & _
                                                " END IF;  " & _
                                     " END IF; " & _
                                                         " IF  :P_ACTION  IN (  'VOID-CANCEL' , 'VOID-REPROCESS' ) THEN " & _
                                                                " /* --Ensure IF payment IS voidable. IF not, raise an error message. */  " & _
                                                                " FOR pym IN ( " & _
                                                                               " SELECT DISTINCT  " & _
                                                                                                  " pym_id  " & _
                                                                                                  " FROM   claim_detail_payments           cdp  " & _
                                                                                                  " , check_reg_payment_details     crpd  " & _
                                                                                         " WHERE  " & _
                                                                                                  " crpd.chk_reg_id = :P_CHK_REG_ID  AND crpd.cdp_id = cdp.cdp_id " & _
                                                                " ) " & _
                                                                " LOOP " & _
                                                                    " l_pym_result := pym_pkg.pym_cancel_msg ( p_pym_id => pym.pym_id ) ; " & _
                                                                    " IF l_pym_result IS NOT NULL THEN  " & _
                                                                         " IF l_pym_result = 'VOIDED' THEN  " & _
                                                                                " :P_MESSAGE :=' This operation can not be performed. Payment has already been Voided.'; " & _
                                                                                " ROLLBACK;  " & _
                                                                                " RETURN;  " & _
                                                                         " ELSIF l_pym_result = 'PARTIAL_PAYMENT' THEN  " & _
                                                                                " :P_MESSAGE :=' This operation can not be performed. Some payments are existing.';  " & _
                                                                                " ROLLBACK;  " & _
                                                                                " RETURN;  " & _
                                                                        " ELSIF l_pym_result = 'UNVOIDED_CHECK' THEN  " & _
                                                                                " :P_MESSAGE :=' This operation can not be performed. Un-Voided Checks exist.';  " & _
                                                                                " ROLLBACK;  " & _
                                                                                " RETURN;  " & _
                                                                        " ELSE  " & _
                                                                                " :P_MESSAGE :='This operation can not be performed due to ' || l_pym_result ; " & _
                                                                                " ROLLBACK;  " & _
                                                                                " RETURN;  " & _
                                                                                " END IF;  " & _
                                                           " ELSE  " & _
                                                                    " /* -- Void the payments AND Negate Claim detail payment details */ " & _
                                                                " BEGIN  pym_pkg.void_payment (  p_pym_id => pym.pym_id  );  " & _
                                                                " EXCEPTION  " & _
                                                                             " WHEN OTHERS THEN   " & _
                                                                             " :P_MESSAGE :='Void Payment failed for pym_id ' || pym.pym_id   || ' Error=' || sqlerrm ; " & _
                                                                             " ROLLBACK; " & _
                                                                             " RETURN;  " & _
                                                                     " END;  " & _
                                                           " END IF;  " & _
                                                           " /* --Ensure IF claim can be cancelled. IF not, raise an error message. */   " & _
                                                           " FOR clm_hdr IN  " & _
                                                                             " (  SELECT DISTINCT  " & _
                                                                                                   " clm_hdr_id  " & _
                                                                                          " FROM   " & _
                                                                                                   " claim_details cd  " & _
                                                                                                   " , claim_detail_payments cdp  " & _
                                                                                         " WHERE   " & _
                                                                                                   " cdp.pym_id = pym.pym_id  " & _
                                                                                                   " AND  cdp.clm_det_id = cd.clm_det_id  ) " & _
                                                                                           " LOOP  " & _
                                                            " l_clm_result :=  clm_pkg.clm_cancel_msg( p_clm_hdr_id => clm_hdr.clm_hdr_id ) ; " & _
                                                                " IF l_clm_result IS NOT NULL THEN  " & _
                                                                    " IF l_clm_result = 'REVERSED' THEN  " & _
                                                                        " :P_MESSAGE :='This operation can not be performed. This claim has been Reversed.';" & _
                                                                        " ROLLBACK; " & _
                                                                        " RETURN;  " & _
                                                                   " ELSIF l_clm_result = 'ADJUSTED' THEN " & _
                                                                        " :P_MESSAGE :='This operation can not be performed. This claim has been Adjusted.'; " & _
                                                                        " ROLLBACK;  " & _
                                                                        " RETURN;  " & _
                                                                  " ELSIF l_clm_result = 'UNVOIDED_PAYMENTS' THEN  " & _
                                                                        " :P_MESSAGE :='This operation can not be performed. Some Un-Voided payments exist.'; " & _
                                                                        " ROLLBACK; " & _
                                                                        " RETURN;  " & _
                                                                  " ELSIF l_clm_result = 'UNVOIDED_SIBLING_PAYMENTS' THEN  " & _
                                                                        " :P_MESSAGE :='This operation can not be performed. ' || 'Some Un-Voided payments exist for the sibling Adjustment/Reversal.' ; " & _
                                                                        " ROLLBACK; " & _
                                                                        " RETURN;  " & _
                                                             " ELSE  " & _
                                                                        " :P_MESSAGE :='This operation can not be performed due to ' || l_clm_result ; " & _
                                                                        " ROLLBACK;  " & _
                                                                        " RETURN ; " & _
                                                            " END IF ;  " & _
                                                            " ELSE  " & _
                                                             " /* --Ensure IF claim can be reprocessed. IF not, raise an error message. */  " & _
                                                                    " IF :P_ACTION = 'VOID-REPROCESS' THEN  " & _
                                                              " BEGIN " & _
                                                                      " clm_pkg.set_status_ovr_adj ( 'Y');  " & _
                                                                      " l_repr_clm_hdr_id :=  clm_pkg.clm_copy(clm_hdr.clm_hdr_id, 'REPROCESS' ); " & _
                                                                      " clm_pkg.set_status_ovr_adj ( 'N');  " & _
                                                              " EXCEPTION  WHEN OTHERS THEN  " & _
                                                                     " :P_MESSAGE :='Reprocessed Claim Copy failed for clm_hdr_id ' || clm_hdr.clm_hdr_id || ' Error=' || sqlerrm;  	" & _
                                                                     " ROLLBACK;  " & _
                                                                     " RETURN;  " & _
                                                              " END ; " & _
                                                              " /* --  ??? Why handle refund claims dIFferently? */  " & _
                                                              " IF exm_pkg.is_refund_claim(l_repr_clm_hdr_id) = ecs_pkg.const_true THEN " & _
                                                                " BEGIN  " & _
                                                                         " UPDATE  " & _
                                                                                   " claim_hdrs  " & _
                                                                            " SET  " & _
                                                                                   " clm_sta_id = clm_pkg.get_clm_sta_id('PAY')  " & _
                                                                                   " , complete_flag = 'N'  " & _
                                                                          " WHERE  " & _
                                                                                   " clm_hdr_id = l_repr_clm_hdr_id;  " & _
                                                             " EXCEPTION  " & _
                                                               " WHEN OTHERS THEN   " & _
                                                                 " :P_MESSAGE :='Reprocessed Claim Update to PAY status failed for clm_hdr_id ' || l_repr_clm_hdr_id || ' Error=' || sqlerrm ;  " & _
                                                                 " ROLLBACK;  " & _
                                                                 " RETURN; " & _
                                                               " END ; " & _
                                                      " ELSE   " & _
                                                               " /* --  ??? why are we routing?  what status/owner IS it created with? */ " & _
                                                               " BEGIN  " & _
                                                                             " /* -- Always assign the ADJUDICATE Status for GREEN/REPROCESS Claims */  " & _
                                                                         " clm_rou_pkg.route_claim(l_repr_clm_hdr_id, NULL, 'ADJUDICATE'); " & _
                                                               " EXCEPTION  " & _
                                                                 " WHEN OTHERS THEN " & _
                                                                 " :P_MESSAGE :='Reprocessed Claim Routing failed for clm_hdr_id ' ||  l_repr_clm_hdr_id  || ' Error=' || sqlerrm ; " & _
                                                                 " ROLLBACK;  " & _
                                                                 " RETURN;  " & _
                                                       " END ;  " & _
                                            " END IF;  " & _
                                " END IF ;  " & _
                                                             " /* -- Cancel the claim by updating claim status as 'CANCEL' */  " & _
                                                             " BEGIN  " & _
                                                                      " UPDATE  " & _
                                                                                " claim_hdrs  " & _
                                                                          " SET " & _
                                                                                " clm_sta_id    = clm_pkg.get_clm_sta_id ( 'CANCEL' )  , complete_flag = 'Y' " & _
                                                                      " WHERE  " & _
                                                                               " clm_hdr_id = clm_hdr.clm_hdr_id  ; " & _
                                                             " EXCEPTION  " & _
                                                              " WHEN OTHERS THEN  " & _
                                                               " :P_MESSAGE := 'Claim update to CANCEL status failed for clm_hdr_id '  || clm_hdr.clm_hdr_id || ' Error=' ||sqlerrm ; " & _
                                                               " ROLLBACK; " & _
                                                               " RETURN;  " & _
                                                             " END ; " & _
                                                    " END IF ; " & _
                                                   " END LOOP ;  " & _
                                                 " END LOOP ;  " & _
                                              " END IF ;  " & _
                                                         " /* -- The back END process_check routines has NOT been called by RUSS' advice on 12/15/2003 */  " & _
                                                         " /* -- since the */  " & _
                                                         " /* -- chk_pkg.process_checks(:P_CHK_REG_ID, :P_ACTION); */  " & _
                                                         " /* -- Count no. of SELECTion. */   " & _
                                                         " /* --  It has successfully made it this far, so commit_form */  " & _
                                                                     " :P_MESSAGE :=' Check Operation Completed ';  " & _
                                                        " EXCEPTION  " & _
                                                         " WHEN OTHERS THEN   " & _
                                                                  " :P_MESSAGE :='Problem in Process Check = ' || SQLERRM ; " & _
                                                                  " ROLLBACK;  " & _
                                                                  " RETURN;  " & _
                                                         " END; "


            con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(ReprocessQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CHK_REG_ID", OracleType.Int32).Value = hfChkRegID.Value
            cmd.Parameters.Add("P_ACTION", OracleType.VarChar, 20).Value = rcbCheck.SelectedValue.ToUpper

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()
            msg.Value = msg.Value.ToString().Trim()
            If msg.Value.ToString <> "" Then
                ramChkRegister.Alert(msg.Value.ToString)
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        GetChecks()
    End Sub

    Protected Sub rgChkRegister_PreRender(sender As Object, e As System.EventArgs) Handles rgChkRegister.PreRender
        If l_chk_reg_id IsNot Nothing Then
            If rgChkRegister.MasterTableView.FindItemByKeyValue("chk_reg_id", Convert.ToDecimal(l_chk_reg_id)) IsNot Nothing Then
                rgChkRegister.MasterTableView.FindItemByKeyValue("chk_reg_id", Convert.ToDecimal(l_chk_reg_id)).Selected = True
            End If
        End If
    End Sub

    Protected Sub btnDetails_Click(sender As Object, e As System.EventArgs) Handles btnDetails.Click
        rdfCheckDetails.Rebind()
        rwCheckDetails.VisibleOnPageLoad = True
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
