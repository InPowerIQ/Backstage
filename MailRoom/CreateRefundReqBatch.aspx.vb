
'========================================================================
''Purpose : To Create Batch for Refund Request

''Who             When           What
''--------        -------        ----------------------
''Shahithya       31-Aug-15      Initial   
'' Uma            14-Mar-16      Revist, cursor changes in Named routine
'' Freeda         16-sep-16      To add StyleSheet
''
'' Vijaya Vaishnavi   03-Apr-17  Added alert message if no records are there in grid to create batch.
'' Vijaya Vaishnavi   31-Mar-20  Change the datatype of oracleparameter from 'varchar' into 'char'
''                               To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                               Function Name - rbRefCreateBatch_Click
''=======================================================================
' Grid Used
' 1. rgRefundBatch  - SqlDataSource - sdsRefundBatch
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class MailRoom_CreateRefundReqBatch
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
  

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsRefundBatch.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

    End Sub

    Protected Sub rbRefCreateBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbRefCreateBatch.Click
        Dim ErrMsg, l_RefndBatID As New OracleParameter
        Dim l_errmsg As String

        Try
            Dim sQuery As String = " DECLARE " & _
                                         " l_refund_bat_id 	NUMBER ; " & _
                                         " l_tmp_cnt	    NUMBER := 0 ; " & _
                                  " BEGIN " & _
                                        " /* Create New Refund Batch */ " & _
                                            " SELECT " & _
                                                        " cla_ref_bat_seq.nextval " & _
                                            " INTO l_refund_bat_id  " & _
                                            " FROM " & _
                                                        " dual ; " & _
                                            " /* Create Card Batch */ " & _
                                " INSERT INTO " & _
                                    " refund_request_batches ( " & _
                                                        "  REF_BAT_ID	  " & _
                                                        " , DESCRIPTION	 " & _
                                                        " , BATCH_DATE 	 " & _
                                                        " , BATCH_STATUS  " & _
                                                        " ) " & _
                                    " VALUES ( " & _
                                                        " l_refund_bat_id " & _
                                                        " , '" & rtbRefundDesc.Text & "' " & _
                                                        " , TRUNC(SYSDATE) " & _
                                                        " , 'NEW' " & _
                                                        " ) ; " & _
                                                " /* Get the PymID and PayEventID from cursor value */ " & _
                                " FOR rec IN ( " & _
                                    " SELECT " & _
                                        " pym_id " & _
                                        " , pay_eve_typ_id " & _
                                    " FROM " & _
                                        " refund_req_pym_view " & _
                                    " WHERE " & _
                                        " pym_id IN (" & hfPymID.Value & ") " & _
                                " ) " & _
                                " LOOP " & _
                                    " l_tmp_cnt := 0 ; " & _
                                    " SELECT " & _
                                        " COUNT(1) " & _
                                    " INTO " & _
                                        " l_tmp_cnt " & _
                                    " FROM " & _
                                        " payment_event_history " & _
                                    " WHERE " & _
                                        " pym_id = rec.pym_id " & _
                                        " AND pay_eve_typ_id = rec.pay_eve_typ_id ; " & _
                                    " /* Create Payment History record. */ " & _
                                    " If l_tmp_cnt = 0 Then " & _
                                        " INSERT INTO " & _
                                                " payment_event_history ( " & _
                                                        " pay_eve_hist_id " & _
                                                        " , pay_eve_typ_id " & _
                                                        " , pym_id " & _
                                                        " , ref_bat_id " & _
                                                        " ) " & _
                                                " VALUES ( " & _
                                                        " cla_pay_eve_hist_seq.nextval " & _
                                                        " , rec.pay_eve_typ_id " & _
                                                        " , rec.pym_id " & _
                                                        " , l_refund_bat_id " & _
                                                        " ) ; " & _
                                    " END IF ; " & _
                                " END LOOP ; " & _
                                " COMMIT ; " & _
                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                " :P_REF_BAT_ID := l_refund_bat_id ; " & _
                            " EXCEPTION " & _
                                    " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE :='Contact Administrator : ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                            " END; "
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            l_RefndBatID = New OracleParameter("P_REF_BAT_ID", OracleType.Number, 10)
            l_RefndBatID.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_RefndBatID)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            l_errmsg = ErrMsg.Value

            If ErrMsg.Value = "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(" Refund Request Batch " & l_RefndBatID.Value & " is created successfully")
                rtbRefundDesc.Text = ""
                rgRefundBatch.Rebind()
            End If

        Catch ex As Exception
            ramCrtRefReqBatch.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
