'' Purpose : To Claim/Generate ACH Files

''      Who                   When                What  
''   ----------             -----------           -------
''  Padmanaban R            11-21-2022           Initial.
''
''  Govindaraj M            12-06-2023           Update 0$ Amt Transaction Status

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class MailRoom_GenerateACHClaimFiles
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If



        sdsACHClaimTotal.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        Dim con As New OracleConnection(l_connstr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim achFileCount As String

        Try
            con.Open()
            Dim achFileBatchCountQry As String = "  SELECT " &
                                                       "  COUNT(*) AchFileBatchCount" &
                                              " FROM " &
                                                       " ach_claim_file_batches " &
                                              " WHERE " &
                                                       " status = 'NEW' "

            cmd = con.CreateCommand
            cmd = New OracleCommand(achFileBatchCountQry, con)
            achFileCount = cmd.ExecuteScalar().ToString

            If CInt(achFileCount) = 0 Then
                Dim PopQuery As String = " SELECT " &
                                                 " ach_entity_id " &
                                                 " , (SELECT ach_entity_code FROM ach_entities WHERE ach_entity_id = vacf.ach_entity_id) ach_entity_code " &
                                                 " , ach_origin_id " &
                                                 " , ach_origin_name " &
                                                 " , SUM(CASE " &
                                                               " WHEN grouping_multiply_factor * SIGN(amount) = 1 THEN ABS(amount) " &
                                                               " END) db_amount " &
                                                 " , SUM(CASE " &
                                                               " WHEN grouping_multiply_factor * SIGN(amount) = -1 THEN ABS(amount) " &
                                                               " END) cr_amount " &
                                        " FROM " &
                                                " vw_ach_claim_file_txns vacf " &
                                        " WHERE " &
                                                " vacf.era_txn_id IS NOT NULL " &
                                        " GROUP BY " &
                                                " ach_entity_id " &
                                                " , ach_origin_id " &
                                                " , ach_origin_name "

                sdsACHClaimTotal.SelectCommand = PopQuery
                rgACHClaimTotal.DataSourceID = sdsACHClaimTotal.ID
                rgACHClaimTotal.DataBind()

            ElseIf CInt(achFileCount) > 0 Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("There are ACH files with NEW Status. Please contact administrator to check/update the status")
            End If
        Catch ex As Exception
            ramGenerateACHClaim.Alert(ex.Message.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try

    End Sub

    Public Sub updateZeroAmtStatus()
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result As String = "SUCCESS"
        Try
            con.Open()
            cmd = New OracleCommand("EFT_PKG.UPD_ZERO_AMT_TXNS", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = String.Format(ErrMsg.Value)
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub


    Protected Sub rbGenACHClaim_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGenACHClaim.Click
        Dim ErrorMsg As OracleParameter
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        If rgACHClaimTotal.MasterTableView.Items.Count > 0 Then
            updateZeroAmtStatus()
            Try
                Dim genACHClaimQuery As String = " BEGIN " &
                                                   "  /* -- Populate ACH Record in table ach_claim_file_batches and ach_claim_file_details table */  " &
                                                   " ach_claim_pkg.ach_pop_claim_file; " &
                                                   " /* -- Generate ACH file and send the files to end user via email */ " &
                                                   " ach_claim_pkg.ach_claim_gen_file; " &
                                                   " /* -- Save the record */ " &
                                                   " COMMIT; " &
                                                   " :P_MESSAGE :='SUCCESS'; " &
                                             " EXCEPTION " &
                                                   " WHEN OTHERS THEN " &
                                                        " :P_MESSAGE := 'Contact Administartor : ' || SQLERRM ; " &
                                                        " ROLLBACK; " &
                                             " END; "

                con.Open()
                cmd = New OracleCommand(genACHClaimQuery, con)
                cmd.CommandType = Data.CommandType.Text
                ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrorMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrorMsg)
                cmd.ExecuteNonQuery()

                ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()

                If ErrorMsg.Value = "SUCCESS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("ACH Claim files have been generated. Please see in your Email Inbox.")

                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ErrorMsg.Value.ToString.Replace("""", "'"))
                End If

            Catch ex As Exception
                ramGenerateACHClaim.Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        rgACHClaimTotal.Rebind()
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class