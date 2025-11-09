'================================================================================================================================
' Purpose : To Create EDAS Check Batch.

'   Who             When           What
'' --------        -------        -------
''  Kavi                            Intial
''  Sethu. A       28-Dec-15        NamedRoutine implemented
''  Sethu. A       08-March-16      Revisit Added Tooltip 
''  Freeda         16-sep-2016      To add StyleSheet
''  Vijaya Vaishnavi J M 13-Apr-2020 Change the datatype of oracleparameter from 'varchar' into 'char'
''                                   To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                   Function Name - rbCreateBatch_Click
''                                   Added :P_CHK_BAT_ID := 0 ; in exception block.
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO

Partial Class MailRoom_CreateEDASCheckBatch
    Inherits System.Web.UI.Page
    Dim l_constr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        sdsEdasPayments.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If Not Page.IsPostBack Then
            rgEdasPayments.DataSource = String.Empty
            rdpProcessThorugh.SelectedDate = Date.Now.AddDays(-1)
            rgEdasPayments.Rebind()
        End If

        rbCreateBatch.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rtbDesc.Focus()
    End Sub

    Protected Sub rbCreateBatch_Click(sender As Object, e As System.EventArgs) Handles rbCreateBatch.Click

        If hfAsoId.Value <> "" Then
            Dim Errmsg, l_check_batch_id As OracleParameter
            Try
                Dim ChechQuery As String = " DECLARE " &
                                                     " l_chk_bat_id		         NUMBER ; " &
                                                     " l_chk_bat_typ_id   	     NUMBER ; " &
                                                     " l_chk_bat_status_id 		 NUMBER ; " &
                                                     " l_chk_reg_id		         NUMBER ; " &
                                                     " l_chk_status_id		     NUMBER ; " &
                                                        " BEGIN " &
                                                     " /* Get the Refund Request Batch Id to assign for the Selected Requests */ " &
                                                        " SELECT cla_chk_bat_seq.nextval INTO l_chk_bat_id FROM DUAL ; " &
                                                     " /* Default Chk_Bat_Typ_ID to ALL */ " &
                                                        " SELECT chk_bat_typ_id INTO l_chk_bat_typ_id FROM check_batch_types WHERE chk_bat_typ_code = 'EDAS_PAY' ; " &
                                                     " /* Default Chk_bat_status_id to NEW */ " &
                                                        " SELECT chk_bat_status_id INTO l_chk_bat_status_id FROM check_batch_status WHERE chk_bat_status = 'NEW' ; " &
                                                     " /* Default Chk_status_id to NEW  */ " &
                                                        " SELECT chk_status_id INTO l_chk_status_id FROM check_status WHERE chk_status = 'NEW' ; " &
                                                     " /* Create Check Batch  */ " &
                                                     " INSERT INTO " &
                                                        " check_batches ( " &
                                                            " chk_bat_id " &
                                                            " , chk_bat_status_id " &
                                                            " , batch_name " &
                                                            " , batch_date " &
                                                            " , process_through_date " &
                                                            " , recipient_type " &
                                                            " , chk_bat_typ_id " &
                                                            " ) " &
                                                    " VALUES ( " &
                                                            " l_chk_bat_id " &
                                                            " , l_chk_bat_status_id " &
                                                            " , '" & rtbDesc.Text & "' " &
                                                            " , TRUNC(SYSDATE) " &
                                                            " , TRUNC(SYSDATE) " &
                                                            " , 'EDAS' " &
                                                            " , l_chk_bat_typ_id " &
                                                            " ); " &
                                                     "  FOR rec IN " &
                                                           " ( " &
                                                            " SELECT " &
                                                                " gast.grp_aso_txn_id " &
                                                                " , gast.service_amount " &
                                                                " , gast.pty_id " &
                                                                " , gap.bnk_acc_id " &
                                                            " FROM " &
                                                                " group_aso_service_txns  gast " &
                                                                " JOIN group_aso_services gas	ON (gas.grp_aso_id=gast.grp_aso_id) " &
                                                                " JOIN group_aso_payrolls	gap	ON (gap.grp_aso_pay_id=gas.grp_aso_pay_id) " &
                                                            " WHERE " &
                                                                " gast.grp_aso_txn_id In (" & hfAsoId.Value & " ) ) " &
                                                    " LOOP " &
                                                           " /* Change the status into 'PAID' for the Reconciliation Header */ " &
                                                           " UPDATE group_aso_service_txns " &
                                                           " SET aso_srv_sta_id = (SELECT aso_srv_sta_id FROM aso_service_status WHERE aso_status_code = 'PAID') " &
                                                           " WHERE grp_aso_txn_id = rec.grp_aso_txn_id ; " &
                                                    " /* Get the Check Register ID  */ " &
                                                        " SELECT cla_chk_reg_seq.nextval INTO l_chk_reg_id FROM DUAL ; " &
                                                    " /* Create Check Register  */ " &
                                                        " INSERT INTO " &
                                                        " check_register ( " &
                                                            " chk_reg_id " &
                                                            " , chk_reg_type " &
                                                            " , amount_chk " &
                                                            " , chk_date " &
                                                            " , bnk_acc_id " &
                                                            " , pty_id " &
                                                            " , chk_bat_id " &
                                                            " , chk_status_id " &
                                                            " ) " &
                                                         " VALUES ( " &
                                                            " l_chk_reg_id " &
                                                            " , 'PAYMENT' " &
                                                            " , rec.service_amount " &
                                                            " , TRUNC(SYSDATE) " &
                                                            " , rec.bnk_acc_id " &
                                                            " , rec.pty_id " &
                                                            " , l_chk_bat_id " &
                                                            " , l_chk_status_id " &
                                                            " ) ; " &
                                                    " /* Cerate ASO Check Register Record  */ " &
                                                        " INSERT INTO " &
                                                             " aso_check_register ( " &
                                                                " grp_aso_txn_id " &
                                                                " , chk_reg_id " &
                                                                " ) " &
                                                            " VALUES ( " &
                                                                " rec.grp_aso_txn_id " &
                                                                " , l_chk_reg_id " &
                                                                " ) ; " &
                                                    " END LOOP ; " &
                                                    " :P_MESSAGE := 'SUCCESS' ; " &
                                                    " :P_CHK_BAT_ID := l_chk_bat_id ; " &
                                            " EXCEPTION " &
                                                " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE :='Contact Administrator : ' || SQLERRM ; " &
                                                    " :P_CHK_BAT_ID := 0 ;" &
                                                    " ROLLBACK ; " &
                                                    " END ; "


                con.ConnectionString = l_constr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(ChechQuery, con)
                cmd.CommandType = Data.CommandType.Text
                Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                Errmsg.Direction = Data.ParameterDirection.Output

                cmd.Parameters.Add(Errmsg)
                l_check_batch_id = New OracleParameter("P_CHK_BAT_ID", OracleType.Number, 10)
                l_check_batch_id.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(l_check_batch_id)
                cmd.ExecuteNonQuery()
                Errmsg.Value = Errmsg.Value.ToString().Trim()
                If Errmsg.Value <> "SUCCESS" Then
                    ramEdasBatch.Alert(Errmsg.Value.ToString.Replace("""", "'"))
                ElseIf Errmsg.Value = "SUCCESS" Then
                    ramEdasBatch.Alert("EDAS Check Batch " & l_check_batch_id.Value & "  is Created Successfully.")
                End If

            Catch ex As Exception
                ramEdasBatch.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                con.Close()
                con.Dispose()
            End Try
            rtbDesc.Text = ""
            rgEdasPayments.Rebind()
        Else
            ramEdasBatch.Alert("There are no EDAS Payments. You cannot create Batch Here.")
        End If

    End Sub

    Protected Sub rbGetPayments_Click(sender As Object, e As System.EventArgs) Handles rbGetPayments.Click
        rgEdasPayments.DataSource = Nothing
        rgEdasPayments.DataSourceID = sdsEdasPayments.ID
        rgEdasPayments.Rebind()
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
