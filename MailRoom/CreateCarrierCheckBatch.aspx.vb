'============================================================================
''Purpose : To Create Batch for Carriers

''Who             When           What
''--------        -------        ----------------------
''Sethupathi     04-Sep-15      Initial
''Shahithya      21-Oct-15      For Create Batch called the Named Routine
''  Uma          02-Feb-16      Modified named routines, Date Validation, Modified query to get Amount
''  Uma          10-Mar-16      Revisit
''  Freeda       16-sep-2016      To add StyleSheet
''
'' Vignesh Babu.S.S 21-Nov-2016 To assign datasource for "rgCreateCarrier" grid in rgCreateCarrier_ItemCommand (For Filter)
''                              Updated Process Through Date value
''
'' Ramsekar.K    31-Mar-2017    Fixed sdsCreatCarrerChkBat query - missing lessthanequal in where condition TRUNC(time_stamp).
''                              Show Previous date in process through date picker after create batch.    
''
'' Vijaya Vaishnavi J M 31-Mar-2020 Change the datatype of oracleparameter from 'varchar' into 'char'
''                                  To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                  Function Name - rbCreateBatch_Click
''==========================================================================
' Grid Used
' 1. rgCreateCarrier  - SqlDataSource - sdsCreatCarrerChkBat
''=========================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class MailRoom_CreateCarrierCheckBatch
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim con As New OracleConnection

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsCreatCarrerChkBat.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        rtbDescription.Focus()

        If Not Page.IsPostBack Then
            '' Modified by Vignesh Babu.S.S on 11-21-2016 To Get Current date
            rdpProcessThrough.SelectedDate = Date.Today.AddDays(-1)
            If hfBilRecHdrId.Value = "0" Then
                rgCreateCarrier.DataSourceID = ""
                rgCreateCarrier.DataSource = String.Empty
            End If
        End If

        rbCreateBatch.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub rbGetPayments_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetPayments.Click
        rgCreateCarrier.DataSourceID = sdsCreatCarrerChkBat.ID
        rgCreateCarrier.Rebind()
    End Sub

    Protected Sub rbCreateBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCreateBatch.Click
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_chk_bat_id As OracleParameter
        Dim l_errmsg As String

        Try
            Dim ChechQuery As String = " DECLARE " & _
                                                 " l_chk_bat_id		        NUMBER ; " & _
                                                 " l_chk_bat_typ_id   	    NUMBER ; " & _
                                                 " l_chk_bat_status_id 	    NUMBER ; " & _
                                                 " l_chk_reg_id		        NUMBER ; " & _
                                                 " l_chk_status_id		    NUMBER ; " & _
                                                 " l_check_amt		        NUMBER ; " & _
                                        " BEGIN " & _
                                                 " /* Get the Refund Request Batch Id to assign for the Selected Requests */ " & _
                                                    " SELECT cla_chk_bat_seq.nextval INTO l_chk_bat_id FROM DUAL ; " & _
                                                 " /* Default Chk_Bat_Typ_ID to ALL */ " & _
                                                    " SELECT chk_bat_typ_id INTO l_chk_bat_typ_id FROM check_batch_types WHERE chk_bat_typ_code = 'CARR_PAY' ; " & _
                                                 " /* Default Chk_bat_status_id to NEW */ " & _
                                                    " SELECT chk_bat_status_id INTO l_chk_bat_status_id FROM check_batch_status WHERE chk_bat_status = 'NEW' ; " & _
                                                 " /* Default Chk_status_id to NEW  */ " & _
                                                    " SELECT chk_status_id INTO l_chk_status_id FROM check_status WHERE chk_status = 'NEW' ; " & _
                                                 " /* Create Check Batch  */ " & _
                                                 " INSERT INTO " & _
                                                    " check_batches ( " & _
                                                        " chk_bat_id " & _
                                                        " , chk_bat_status_id " & _
                                                        " , batch_name " & _
                                                        " , batch_date " & _
                                                        " , process_through_date " & _
                                                        " , recipient_type " & _
                                                        " , chk_bat_typ_id " & _
                                                        " ) " & _
                                                " VALUES ( " & _
                                                        " l_chk_bat_id " & _
                                                        " , l_chk_bat_status_id " & _
                                                        " , :P_BATCH_NAME " & _
                                                        " , TRUNC(SYSDATE) " & _
                                                        " , TRUNC(SYSDATE) " & _
                                                        " , 'CARRIER' " & _
                                                        " , l_chk_bat_typ_id " & _
                                                        " ); " & _
                                                " FOR rec IN ( " & _
                                                        " SELECT " & _
                                                            " cpp.bnk_acc_id " & _
                                                            " , brh.carrier_pty_id " & _
                                                            " , brh.bil_rec_hdr_id " & _
                                                        " FROM " & _
                                                            " bill_reconciliation_hdrs brh " & _
                                                            " JOIN carrier_premium_payments cpp ON (cpp.car_pay_id = brh.car_pay_id ) " & _
                                                        " WHERE " & _
                                                            " brh.bil_rec_hdr_id IN (" & hfBilRecHdrId.Value & " ) " & _
                                                " ) " & _
                                                " LOOP " & _
                                                        " SELECT " & _
                                                            " SUM(carrier_payable_amt) " & _
                                                        " INTO " & _
                                                            " l_check_amt " & _
                                                        " FROM " & _
                                                            " bill_reconciliation_details " & _
                                                        " WHERE " & _
                                                            " bil_rec_hdr_id = rec.bil_rec_hdr_id ; " & _
                                                        " /* Get the Check Register ID  */ " & _
                                                        "UPDATE" & _
                                                                " bill_reconciliation_hdrs " & _
                                                        " SET " & _
                                                                " STATUS = 'PAID'" & _
                                                        "WHERE" & _
                                                            " BIL_REC_HDR_ID = rec.bil_rec_hdr_id ; " & _
                                                        " " & _
                                                        " SELECT cla_chk_reg_seq.nextval INTO l_chk_reg_id FROM DUAL ; " & _
                                                        " /* Create Check Register  */ " & _
                                                            " INSERT INTO " & _
                                                            " check_register ( " & _
                                                                " chk_reg_id " & _
                                                                " , chk_reg_type " & _
                                                                " , amount_chk " & _
                                                                " , chk_date " & _
                                                                " , bnk_acc_id " & _
                                                                " , pty_id " & _
                                                                " , chk_bat_id " & _
                                                                " , chk_status_id " & _
                                                                " ) " & _
                                                             " VALUES ( " & _
                                                                " l_chk_reg_id " & _
                                                                " , 'PAYMENT' " & _
                                                                " , l_check_amt " & _
                                                                " , TRUNC(SYSDATE) " & _
                                                                " , rec.bnk_acc_id " & _
                                                                " , rec.carrier_pty_id " & _
                                                                " , l_chk_bat_id " & _
                                                                " , l_chk_status_id " & _
                                                                " ) ; " & _
                                                        " /* Cerate Bill Recon Check Register Record  */ " & _
                                                        " INSERT INTO " & _
                                                             " bill_recon_check_register ( " & _
                                                                " bil_rec_hdr_id " & _
                                                                " , chk_reg_id " & _
                                                                " ) " & _
                                                            " VALUES ( " & _
                                                                " rec.bil_rec_hdr_id " & _
                                                                " , l_chk_reg_id " & _
                                                                " ) ; " & _
                                                " END LOOP ; " & _
                                                " COMMIT ; " & _
                                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                                " :P_CHK_BAT_ID := l_chk_bat_id ; " & _
                                        " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE :='Error:' || SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                                        " END; "
            con.Open()
            cmd = New OracleCommand(ChechQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BATCH_NAME", OracleType.VarChar, 40).Value = rtbDescription.Text
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            l_chk_bat_id = New OracleParameter("P_CHK_BAT_ID", OracleType.Number, 10)
            l_chk_bat_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_chk_bat_id)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString.Trim()
            l_errmsg = ErrMsg.Value
            If ErrMsg.Value = "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("Carrier Payments - Check Batch " & l_chk_bat_id.Value & " is created successfully")
                rtbDescription.Text = ""
                rdpProcessThrough.SelectedDate = Date.Today.AddDays(-1)
                rgCreateCarrier.DataSourceID = ""
                rgCreateCarrier.DataSource = String.Empty
                rgCreateCarrier.Rebind()
            End If

        Catch ex As Exception
            ramCratCarrChkBat.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    '' Added By Vignesh Babu.S.S on 11-21-2016 To Assign Datasource as empty

    Protected Sub rgCreateCarrier_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCreateCarrier.ItemCommand
        If e.CommandName <> "RowClick" Then
            If rgCreateCarrier.Items.Count = 0 Then
                If rgCreateCarrier.DataSourceID = "" Then
                    rgCreateCarrier.DataSource = String.Empty
                    rgCreateCarrier.DataBind()
                End If
            End If
        End If
    End Sub

End Class
