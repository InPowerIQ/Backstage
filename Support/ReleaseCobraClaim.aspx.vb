'================================================================================================================================
' Purpose : To Generate ReleaseCobraClaim.

'   Who             When           What
'' --------        -------        -------
''  Revathy         28-Oct-15        Intial
''  Prem K          13-May-16       Revisit 
''  Divya Priya      12-Sep-16        To Add Style Sheet
''  Suganya R        25-Mar-20        Change the datatype of oracleparameter from 'varchar' into 'char' for OracleMigration 
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Support_ReleaseCobraClaim
    Inherits System.Web.UI.Page
    Dim ClaimRef As String
    Protected Sub rbtnPrint_Click(sender As Object, e As System.EventArgs) Handles rbtnPrint.Click

        Dim Claim_Refer As String = rtbClaimRef.Text.ToString.Trim
        Claim_Ref(Claim_Refer)
    End Sub
    Protected Sub Claim_Ref(ByVal p_ClaimRef As String)

        Dim ErrMsg As OracleParameter
        Dim l_Sqlconnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try
            Dim query As String = " DECLARE " & _
                                        "  l_count             NUMBER ; " & _
                                        "  l_adj_clm_sta_id    NUMBER ; " & _
                                        "  l_pay_clm_sta_id    NUMBER ; " & _
                                        "  l_org_usr_id        NUMBER ; " & _
                                  " BEGIN " & _
                                        " l_adj_clm_sta_id := clm_pkg.get_clm_sta_id('ADJUDICATE') ; " & _
                                        " SELECT  " & _
                                             " COUNT(*) " & _
                                        " INTO " & _
                                             " l_count " & _
                                        " FROM " & _
                                             " claim_hdrs " & _
                                        " WHERE " & _
                                            " claim_ref = :P_CLAIM_REF " & _
                                            " AND clm_sta_id = l_adj_clm_sta_id " & _
                                            " AND complete_flag = 'Y' " & _
                                            " AND COBRA_PKG.IS_CLM_SUSPENDED(CLM_HDR_ID) = ecs_pkg.const_true ; " & _
                                        " IF l_count > 0  THEN " & _
                                                " l_pay_clm_sta_id := clm_pkg.get_clm_sta_id('PAY') ; " & _
                                                " l_org_usr_id     := ecs_pkg.get_org_usr_id('ECS') ; " & _
                                                " UPDATE " & _
                                                        " claim_hdrs " & _
                                                " SET " & _
                                                        " clm_sta_id = l_pay_clm_sta_id " & _
                                                        "  , complete_flag ='N' " & _
                                                        "  , org_usr_id = l_org_usr_id " & _
                                                " WHERE " & _
                                                        " claim_ref = :P_CLAIM_REF ; " & _
                                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                                        "ELSE" & _
                                             " :P_MESSAGE := 'SUS_COB_CLAIM';" & _
                                        " END IF;  " & _
                                 " EXCEPTION " & _
                                    " WHEN OTHERS THEN " & _
                                        " :P_MESSAGE := 'CONTACT ADMINISTRATOR - ' || SQLERRM ; " & _
                                        " ROLLBACK ; " & _
                                 " END ; "


            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CLAIM_REF", OracleType.VarChar, 20).Value = p_ClaimRef
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                ramReleaseCobra.Alert("Claim released successfully")
            ElseIf ErrMsg.Value = "SUS_COB_CLAIM" Then
                ramReleaseCobra.Alert("Please give a suspended COBRA claim")
            Else
                ramReleaseCobra.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If


        Catch ex As Exception
            ramReleaseCobra.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

End Class
