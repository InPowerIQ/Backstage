'================================================================================================================================
' Purpose : To Generate ReleaseRefundBatch.

'   Who             When           What
'' --------        -------        -------
''  Revathy         28-Oct-15        Intial
''
''  Prem            18-May-2016     Revisit
''
''  Divya Priya      12-Sep-16        To Add Style Sheet
''
''  Suganya R        26-Mar-20        Change the datatype of oracleparameter from 'varchar' into 'char' for OracleMigration 
'' ================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI

Partial Class Support_ReleaseRefundBatch
    Inherits System.Web.UI.Page

    Protected Sub rbtnPrint_Click(sender As Object, e As System.EventArgs) Handles rbtnPrint.Click
        Dim ReleaseRefund As String = rtbClaimRef.Text.Trim
        Dim payemntbatch As String = rtbPaymentBatch.Text.Trim

        Release_Ref(ReleaseRefund, payemntbatch)
    End Sub

    Protected Sub Release_Ref(ByVal p_ClaimRef As String, ByVal p_payemntbatch As String)

        Dim ErrMsg As OracleParameter
        Dim l_Sqlconnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try
            Dim query As String = " DECLARE " & _
                                                   "  l_pay_bat_id        NUMBER ; " & _
                                                   "  l_claim_ref         VARCHAR2(20) ;" & _
                                                   "  l_crpd_count        NUMBER ;" & _
                                                   "  l_clm_sta_count        NUMBER ;" & _
                                                   "  l_pym_id            NUMBER ; " & _
                                    " BEGIN " & _
                                                    " l_claim_ref  := :P_CLAIM_REF ; " & _
                                                    " l_pay_bat_id := :P_PAYMENT_BATCH; " & _
                                                    " SELECT  " & _
                                                                    " COUNT(*) " & _
                                                    " INTO " & _
                                                                    " l_clm_sta_count " & _
                                                    " FROM " & _
                                                                    " claim_hdrs		ch " & _
                                                                    " , claim_status	cs " & _
                                                    " WHERE " & _
                                                                     " cs.clm_sta_id = ch.clm_sta_id " & _
                                                                     " AND clm_sta_code  = 'PAY' " & _
                                                                     " AND ch.claim_ref = l_claim_ref " & _
                                                                     " AND ch.orig_clm_hdr_id IS NOT NULL ; " & _
                                                    " IF l_clm_sta_count = 0  THEN " & _
                                                            " :P_MESSAGE := 'CANNOT_VOID_PAYMENT';" & _
                                                            " RETURN;" & _
                                                    " END IF ;  " & _
                                                  " SELECT " & _
                                                                " COUNT(*)  " & _
                                                  " INTO " & _
                                                                " l_crpd_count " & _
                                                  " FROM " & _
                                                                " check_reg_payment_details 	crpd " & _
                                                                " ,claim_detail_payments	    cdp " & _
                                                                " ,payments		    	        pym " & _
                                                                " ,claim_details                cd " & _
                                                                " ,claim_hdrs                   ch " & _
                                                 " WHERE " & _
                                                                "  cdp.cdp_id = crpd.cdp_id " & _
                                                                " AND pym.pym_id = cdp.pym_id  " & _
                                                                " AND cd.clm_det_id = cdp.clm_det_id  " & _
                                                                " AND ch.clm_hdr_id = cd.clm_hdr_id " & _
                                                                " AND pym.pay_bat_id = l_pay_bat_id " & _
                                                                " AND ch.claim_ref = l_claim_ref ; " & _
                                                " IF l_crpd_count > 0 THEN " & _
                                                            "  :P_MESSAGE := 'CANNOT_VOID_REGISTER';" & _
                                                            "  RETURN;" & _
                                                " ELSE " & _
                                                        " BEGIN " & _
                                                            " SELECT " & _
                                                                            " DISTINCT cdp.pym_id " & _
                                                            " INTO " & _
                                                                            " l_pym_id " & _
                                                            " FROM " & _
                                                                            " claim_hdrs	ch " & _
                                                                            " , claim_details  cd " & _
                                                                            " , claim_detail_payments cdp " & _
                                                            " WHERE " & _
                                                                        " cd.clm_hdr_id = ch.clm_hdr_id " & _
                                                                        " AND cdp.clm_det_id = cd.clm_det_id " & _
                                                                        " AND ch.claim_ref = l_claim_ref ; " & _
                                                                        " pym_pkg.void_payment( l_pym_id ) ; " & _
                                                                        " COMMIT; " & _
                                                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                                                             " EXCEPTION " & _
                                                                        " WHEN OTHERS THEN " & _
                                                                         " :P_MESSAGE := 'CANNOT_RELEASE_CLAIM'; " & _
                                                                         " ROLLBACK ; " & _
                                                            " END ; " & _
                                                    " END IF ; " & _
                                                              " EXCEPTION " & _
                                                                        " WHEN OTHERS THEN " & _
                                                                         " :P_MESSAGE := 'CONTACT ADMINISTRATOR -' || SQLERRM ; " & _
                                                                         " ROLLBACK ; " & _
                                                                         " END ; "


            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CLAIM_REF", OracleType.VarChar, 20).Value = p_ClaimRef
            cmd.Parameters.Add("P_PAYMENT_BATCH", OracleType.Number).Value = p_payemntbatch
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                ramReleaseBatch.Alert("Claim released from payment batch")
            ElseIf ErrMsg.Value = "CANNOT_VOID_PAYMENT" Then
                ramReleaseBatch.Alert("Cannot void this payment - Claim should be in PAY status and must be an adjustment")
            ElseIf ErrMsg.Value = "CANNOT_VOID_REGISTER" Then
                ramReleaseBatch.Alert("Cannot void this payment - Check register entries found")
            ElseIf ErrMsg.Value = "CANNOT_RELEASE_CLAIM" Then
                ramReleaseBatch.Alert("Claim cannot be released.Please check the Claim Ref Num")
            Else
                ramReleaseBatch.Alert(ErrMsg.Value.ToString().Replace("""", "'"))
            End If

        Catch ex As Exception
            ramReleaseBatch.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

End Class
