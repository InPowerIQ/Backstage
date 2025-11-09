'================================================================================================================================
' Purpose : To Generate ResetCardBatch.

'   Who             When           What
'' --------        -------        -------
''  Revathy         28-Oct-15        Intial
''  Manimaran       27-Jan-16       Testing and Modifing page
''  Prem            06-Apr-16      Remove Validation group and change with Radtextbox
''  Divya Priya      12-Sep-16        To Add Style Sheet
''  Suganya R        26-Mar-20        Change the datatype of oracleparameter from 'varchar' into 'char' for OracleMigration 
'' ================================================================================================================================
Imports System.Data.OracleClient

Partial Class Support_ResetCardBatch
    Inherits System.Web.UI.Page

    Protected Sub rbResetBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbResetBatch.Click
        Dim ClaimRef As Int32 = rntbPaymentBatch.Text
        voidcredit(ClaimRef)
    End Sub

    Protected Sub voidcredit(ByVal p_ClaimRef As Int32)
        Dim ErrMsg As OracleParameter
        Dim l_Sqlconnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try
            Dim query As String = " DECLARE " & _
                                                 "         l_crd_bat_status    VARCHAR2(1) :=  NULL; " & _
                                  " BEGIN " & _
                                                  " SELECT status INTO l_crd_bat_status FROM card_batches WHERE crd_bat_id = :P_CRD_BAT_ID; " & _
                                                  "  IF l_crd_bat_status <> 'P' THEN  " & _
                                                                   "  :P_MESSAGE := 'Card Batch status is already in NEW status';" & _
                                                                   "  RETURN;" & _
                                                  " END IF ; " & _
                                        " UPDATE card_batches SET status = 'N' where crd_bat_id = :P_CRD_BAT_ID ; " & _
                                                                    "  :P_MESSAGE := ('Card Batch ID ' || :P_CRD_BAT_ID || ' status reset to NEW');" & _
                                                   " EXCEPTION " & _
                                                                              " WHEN NO_DATA_FOUND THEN " & _
                                                                              " :P_MESSAGE := 'Card Batch ID - Does not exist -' ; " & _
                                                                              " RETURN ; " & _
                                                                              " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CRD_BAT_ID", OracleType.Number).Value = p_ClaimRef

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            ramResetCardBatch.Alert(ErrMsg.Value)
        Catch ex As Exception
            ramResetCardBatch.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbResetBatch.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rntbPaymentBatch.Focus()
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
