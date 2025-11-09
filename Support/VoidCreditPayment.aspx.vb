'================================================================================================================================
' Purpose : To Generate Void CreditPayment.

'   Who             When           What
'' --------        -------        -------
''  Revathy         28-Oct-15        Intial
''  Prem            05-Apr_16        Remove Validation Group vgCobra
''  Prem            13-Apr-16        Changing rbID and vb parameter and exception messaged added 
''  Prem            13-May-16        Changing MaxLenth add tool Tip
''  Divya Priya      12-Sep-16        To Add Style Sheet
''  Suganya R        26-Mar-20        Change the datatype of oracleparameter from 'varchar' into 'char' for OracleMigration 
'' ================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web

Partial Class Support_VoidCreditPayment
    Inherits System.Web.UI.Page

    Protected Sub rbtnVoidCreditCard_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbtnVoidCreditCard.Click
        Dim ClaimRef As String = rtbClaimRef.Text
        voidcredit(ClaimRef)
    End Sub

    Protected Sub voidcredit(ByVal p_ClaimRef As String)

        Dim ErrMsg As OracleParameter
        Dim l_Sqlconnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try
            Dim query As String = " DECLARE " & _
                                    " l_claim_ref	   VARCHAR2(20)  ; " & _
                                    " l_cc_paid_count  NUMBER ;" & _
                                    " l_chk_reg_id	   NUMBER ; " & _
                                    " l_pym_id		   NUMBER ; " & _
                                    " l_clm_hdr_id	   NUMBER ; " & _
                                    " l_clm_sta_id     NUMBER ; " & _
                                " BEGIN " & _
                                    " l_claim_ref  := :P_CLAIM_REF ; " & _
                                    "  /* First check if the claim is in PAID status and is paid by credit card */ " & _
                                    " SELECT  " & _
                                        " COUNT(*) " & _
                                    " INTO " & _
                                        " l_cc_paid_count " & _
                                    " FROM " & _
                                        " claim_hdrs		ch " & _
                                        " , claim_status	cs " & _
                                        " , cc_claim_payments	    ccp " & _
                                    " WHERE " & _
                                        " cs.clm_sta_id = ch.clm_sta_id " & _
                                        " AND ccp.clm_hdr_id = ch.clm_hdr_id  " & _
                                        " AND clm_sta_code = 'PAID' " & _
                                        " AND ccp.status = 'PAID' " & _
                                        " AND ch.claim_ref = l_claim_ref ; " & _
                                    " IF l_cc_paid_count = 0 THEN " & _
                                        "  :P_MESSAGE := 'Cannot void payment. Claim must be in PAID status and paid by credit card';" & _
                                        "  RETURN;" & _
                                    " END IF ; " & _
                                    "  /* Get chk_reg_id, pym_id and clm_hdr_id */ " & _
                                    " BEGIN " & _
                                        " SELECT " & _
                                            " DISTINCT crpd.chk_reg_id, cdp.pym_id, ch.clm_hdr_id " & _
                                        " INTO " & _
                                            " l_chk_reg_id " & _
                                            " ,l_pym_id " & _
                                            " ,l_clm_hdr_id " & _
                                        " FROM " & _
                                            " claim_hdrs	 ch " & _
                                            " , check_reg_payment_details	crpd " & _
                                            " , claim_detail_payments		cdp " & _
                                        " WHERE " & _
                                            " crpd.clm_hdr_id = ch.clm_hdr_id " & _
                                            " AND cdp.cdp_id = crpd.cdp_id " & _
                                            " AND ch.claim_ref = l_claim_ref ; " & _
                                    " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                        " :P_MESSAGE := 'Cannot void payment. More than one check found' ; " & _
                                        " RETURN ; " & _
                                    " END ; " & _
                                    " BEGIN " & _
                                        "  /* Void payment */ " & _
                                        " pym_pkg.void_payment(l_pym_id );" & _
                                        "  /* Void check register */ " & _
                                        " UPDATE " & _
                                            " check_register " & _
                                        " SET " & _
                                            " chk_void_date   = TRUNC(sysdate) " & _
                                            " ,amount_chk    = 0 " & _
                                            " ,chk_status_id = chk_pkg.get_chk_stat_id('VOID') " & _
                                        " WHERE " & _
                                            " chk_reg_id = l_chk_reg_id ; " & _
                                        "  /* Reverse check_reg_payment_details */ " & _
                                        " FOR rec IN  " & _
                                            " (SELECT " & _
                                                            " amount " & _
                                                            " ,chk_reg_id " & _
                                                            " ,cdp_id " & _
                                                            " ,clm_det_id " & _
                                                            " ,txn_factor " & _
                                            " FROM " & _
                                                            " check_reg_payment_details " & _
                                            " WHERE " & _
                                                            " chk_reg_id = l_chk_reg_id " & _
                                        " ) LOOP  " & _
                                            "  /* Reverse all entries */ " & _
                                            " INSERT INTO check_reg_payment_details " & _
                                            " ( " & _
                                                " amount " & _
                                                " , chk_reg_id " & _
                                                " , cdp_id " & _
                                                " , clm_det_id " & _
                                                "  , txn_factor " & _
                                            " ) " & _
                                            " VALUES " & _
                                            " ( " & _
                                                " rec.amount " & _
                                                " , rec.chk_reg_id " & _
                                                " , rec.cdp_id " & _
                                                " , rec.clm_det_id " & _
                                                " , rec.txn_factor * -1 " & _
                                            " ) ; " & _
                                        " END LOOP ; " & _
                                    "   /* Update cc_claim_payments */ " & _
                                        " UPDATE " & _
                                            " cc_claim_payments " & _
                                        " SET " & _
                                            " status ='DENIED' " & _
                                            " , current_status_date = trunc(sysdate) " & _
                                        " WHERE " & _
                                            " clm_hdr_id = l_clm_hdr_id ; " & _
                                        "  /* Get the Pay Status ID from claim_status  */ " & _
                                        " BEGIN " & _
                                            " SELECT " & _
                                                " clm_sta_id " & _
                                            " INTO " & _
                                                " l_clm_sta_id " &
                                            " FROM " & _
                                                " claim_status " & _
                                            " WHERE " & _
                                                " clm_sta_code = 'PAY' ; " & _
                                        " Exception " & _
                                                "   WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := 'CONTACT ADMINISTRATOR -' || SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                                                " RETURN ; " & _
                                        " END ; " & _
                                        "  /* Update claim_hdrs */ " & _
                                        " UPDATE " & _
                                            " claim_hdrs " & _
                                        " SET " & _
                                            " clm_sta_id = l_clm_sta_id " & _
                                            " ,complete_flag ='N' " & _
                                        " WHERE " & _
                                            " clm_hdr_id = l_clm_hdr_id ; " & _
                                     " :P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                        " :P_MESSAGE := 'CONTACT ADMINISTRATOR -' || SQLERRM ; " & _
                                        " ROLLBACK ; " & _
                                    " END ; " & _
                                 " END ; "



            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CLAIM_REF", OracleType.VarChar).Value = p_ClaimRef
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            ramVoidCreditCard.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
        Catch ex As Exception
            ramVoidCreditCard.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
End Class
