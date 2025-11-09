'=====================================================================================
'' Purpose : To create Payment Batch 
''
'=====================================================================================
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Kavikumar              07-sep-15        Initial
''  Uma                    06-Jan-16        Called Module CreateCheckbatch
''  Ramsekar               29-jan-16        Fixed Employee SSN Insert and Update Problem.
''  Uma                    25-Feb-16        Revisit
''  Balkis                 14-Nov-16        Implemented Post and Commit concept
''  Balkis                 17-Mar-17        Check whether the Session("ConnCreatePaymentBatch") is oracleconnection or not.
''  Balkis                 07-Apr-17        In rgPaymentDetails_OnDataBound event use selectItem() instead of set_selected(true);
''  Saranya. A             12-Apr-17        Added Clear All Button
''  Vijaya Vaishnavi.J.M   11-May-17        Before generating the report connection has been commited for preview payments button
''  Vijaya Vaishnavi.J.M   16-May-17        Added Select All Option for rgPayments grid
''  Vijaya Vaishnavi.J.M   25-May-17        As per Sri's advice added Delete Payments button to delete unwanted payments in rgPayments grid.
''  Vijaya Vaishnavi.J.M   31-Mar-20        Change the datatype of oracleparameter from 'varchar' into 'char'
''                                          To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                          Function Name - DelUnwantedRec, rcbPayBatchtemp_SelectedIndexChanged, BATCH_ID, Ins_Update_Grid, GetPayments, rbDelete_Click
'' Kasi Priyanka V         11-Sep-20        Rdf to Trdx conversion and Changed Report calling path via ReportsWS webservice.
'' Padmanaban R            17-Feb-23        Changes for EFT(Create Check/EFT).
''================================================================================================  
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports ReportsWS

Partial Class MailRoom_CreatePaymentBatch
    Inherits System.Web.UI.Page
    Dim l_ConnString As New ConnString
    Dim con, conCreatePayment As New OracleConnection
    Dim cmd As New OracleCommand
    Dim PayBatCriterKey As String
    Dim Report As New wsBackStage
    Dim ErrMsg As OracleParameter

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsMailRoom.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        con.ConnectionString = l_ConnString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        conCreatePayment.ConnectionString = l_ConnString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsClmFormType.ConnectionString = l_ConnString.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsBankAccount.ConnectionString = l_ConnString.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        sdsBatchCriteriaView.ConnectionString = l_ConnString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsBatchTemplates.ConnectionString = l_ConnString.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsBatchTypes.ConnectionString = l_ConnString.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPayments.ConnectionString = l_ConnString.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")

        If Session("ConnCreatePaymentBatch") Is Nothing Then
            Session("ConnCreatePaymentBatch") = conCreatePayment
        End If

        If Not Page.IsPostBack Then
            hfAdd.Value = "INSERT"
            rdpProcessdate.SelectedDate = Date.Today
            rdpbatchDate.SelectedDate = Date.Today
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function DelUnwantedRec(ByVal Paymentvalue As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result As String = "SUCCESS|"
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try

            Dim cmdtxt As String = " BEGIN " & _
                                        " DELETE FROM claim_detail_payments cdp     " & _
                                            " WHERE cdp.pym_id IN ( " & Paymentvalue & " ) ;    " & _
                                        " DELETE FROM payments pay                  " & _
                                            " WHERE pay.pym_id IN ( " & Paymentvalue & " ) ;    " & _
                                        " :P_MESSAGE := 'SUCCESS';                  " & _
                                        " EXCEPTION                                 " & _
                                        " WHEN OTHERS THEN                          " & _
                                        " 		:P_MESSAGE := SQLERRM ;             " & _
                                        " 		ROLLBACK;                           " & _
                                    " END; "

            If HttpContext.Current.Session("ConnCreatePaymentBatch").state = ConnectionState.Open Then
                cmd = New OracleCommand(cmdtxt, HttpContext.Current.Session("ConnCreatePaymentBatch"))
                cmd.Transaction = HttpContext.Current.Session("TransCreatePaymentBatch")
            Else
                con.Open()
                cmd = con.CreateCommand
                cmd.CommandText = cmdtxt
            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                If Not HttpContext.Current.Session("TransCreatePaymentBatch").Connection Is Nothing Then
                    HttpContext.Current.Session("TransCreatePaymentBatch").RollBack()
                End If
                HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
                result = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
            Else
                result = "SUCCESS"
            End If
        Catch ex As Exception
            If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    If Not HttpContext.Current.Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        HttpContext.Current.Session("TransCreatePaymentBatch").RollBack()
                    End If
                    HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
                End If
            End If

            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    Public Sub LoadPaymentBatch()
        Dim da As New OracleDataAdapter
        Dim ds As New System.Data.DataSet
        Dim dt As New DataTable()

        Try
            ' con.ConnectionString = l_ConnString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            Dim query As String = " SELECT " &
                                                         " pb.pay_bat_id " &
                                                         " , pb.batch_name " &
                                                         " , pb.batch_date " &
                                                         " , pb.process_through_date " &
                                                         " , pb.print_method " &
                                                         " , pb.recipient_type " &
                                                         " , pb.pay_bat_typ_id " &
                                                         " , pb.pay_bat_tmp_id " &
                                                         " , pbt.pay_bat_tmp_code " &
                                                         " , pbt.description             TempDesc" &
                                                         " , pbts.pay_bat_typ_code " &
                                                         " , pbts.description " &
                                                " FROM " &
                                                         " payment_batches  pb " &
                                                         " JOIN payment_batch_types       pbts ON (pbts.pay_bat_typ_id = pb.pay_bat_typ_id) " &
                                                         " LEFT JOIN payment_batch_templates   pbt  ON (pbt.pay_bat_tmp_id = pb.pay_bat_tmp_id) " &
                                                " WHERE " &
                                                         " pb.pay_bat_id = " & hfPayBatchId.Value


            cmd = con.CreateCommand
            cmd.CommandText = query
            dt.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
            cmd.ExecuteReader()
            If dt.Rows.Count > 0 Then
                lblEditBatchId.Text = dt.Rows(0)("pay_bat_id").ToString
                rtbBatchName.Text = dt.Rows(0)("batch_name").ToString
                If dt.Rows(0)("pay_bat_tmp_id").ToString = "" Then
                    rcbPayBatchtemp.ClearSelection()
                    rcbPayBatchtemp.Text = ""
                Else
                    rcbPayBatchtemp.SelectedValue = dt.Rows(0)("pay_bat_tmp_id").ToString
                End If

                rtbDesc.Text = dt.Rows(0)("TempDesc").ToString
                rcbPrintMethod.SelectedValue = dt.Rows(0)("print_method").ToString
                rcbRecipientType.SelectedValue = dt.Rows(0)("recipient_type").ToString
                rcbBatchType.SelectedValue = dt.Rows(0)("pay_bat_typ_id").ToString
                If hfAdd.Value = "INSERT" Then
                    rdpProcessdate.SelectedDate = Date.Today
                    rdpbatchDate.SelectedDate = Date.Today
                Else
                    rdpProcessdate.DbSelectedDate = dt.Rows(0)("process_through_date")
                    rdpbatchDate.DbSelectedDate = dt.Rows(0)("batch_date")
                End If
            End If
        Catch ex As Exception
            ramPaymentBatch.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            ds.Dispose()
            da.Dispose()
            cmd.Dispose()
        End Try

    End Sub

    Private Sub ClearBatch()
        If hfAdd.Value = "INSERT" Or hfAdd.Value = "DELETE" Then
            If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        Session("TransCreatePaymentBatch").RollBack()
                    End If
                    Session("ConnCreatePaymentBatch").Close()
                End If
            End If

            lblEditBatchId.Text = ""
            rtbBatchName.Text = ""
            rcbPayBatchtemp.ClearSelection()
            rcbPayBatchtemp.Text = ""
            rcbPrintMethod.FindItemByValue("PITNEY").Selected = True
            rtbDesc.Text = ""
            rcbRecipientType.FindItemByValue("ALL").Selected = True
            rcbBatchType.FindItemByText("ALL").Selected = True
            rdpProcessdate.SelectedDate = Date.Today
            rdpbatchDate.SelectedDate = Date.Today
            hfPayBatchId.Value = ""
            rgBatchCriteria.Rebind()
            rgPayments.Rebind()
            rbCreatePayments.Enabled = True
            rbGetPayments.Enabled = True
            rbDelPayments.Enabled = True
            imgAddPayBatch.Style.Add("display", "none")
            rbDelete.Style.Add("display", "none")

        Else
            If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        Session("TransCreatePaymentBatch").RollBack()
                    End If
                    Session("ConnCreatePaymentBatch").Close()
                End If
            End If

            btnRebind_Click(btnRebind, New System.EventArgs)
        End If
    End Sub

    Protected Sub rcbPayBatchtemp_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbPayBatchtemp.SelectedIndexChanged
        If lblEditBatchId.Text = "" Then
            If rcbPayBatchtemp.SelectedValue <> "" Then

                Dim Errmsg As OracleParameter
                Dim OutPayBatId As OracleParameter
                rdpProcessdate.SelectedDate = Date.Today
                rdpbatchDate.SelectedDate = Date.Today

                If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Closed Then
                        Session("ConnCreatePaymentBatch").Open()
                        Session("TransCreatePaymentBatch") = Session("ConnCreatePaymentBatch").BeginTransaction()
                    End If
                End If

                Try
                    Dim Query As String = " DECLARE " & _
                                                        " l_pay_bat_id	NUMBER ; " & _
                                          " BEGIN " & _
                                                        " INSERT INTO " & _
                                                                        " Payment_Batches ( " & _
                                                                                                "  Batch_Name " & _
                                                                                                " , Process_Through_date " & _
                                                                                                " , Batch_date " & _
                                                                                                " , recipient_type " & _
                                                                                                " , Pay_bat_typ_id " & _
                                                                                                " , Pay_bat_tmp_id " & _
                                                                                                " , Print_method " & _
                                                                                            " ) " & _
                                                                                    " Values  (" & _
                                                                                                "  :P_BATCH_NAME " & _
                                                                                                " , :P_PROCESS_THROUGH_DATE " & _
                                                                                                " , :P_BATCH_DATE " & _
                                                                                                " , :P_RECIPIENT_TYPE " & _
                                                                                                " , :P_PAY_BAT_TYP_ID " & _
                                                                                                " , :P_PAY_BAT_TMP_ID " & _
                                                                                                " , :P_PRINT_METHOD " & _
                                                                                            " ) " & _
                                                                                " RETURNING pay_bat_id INTO l_pay_bat_id ; " & _
                                            " INSERT INTO " & _
                                                            "  payment_batch_criteria pbc ( " & _
                                                                                                "   pay_bat_cri_id " & _
                                                                                                " , pay_bat_id " & _
                                                                                                " , pty_id_provider " & _
                                                                                                " , pty_id_employee " & _
                                                                                                " , pty_id_network " & _
                                                                                                " , clm_hdr_id " & _
                                                                                                " , grp_id " & _
                                                                                                " , bnk_acc_id " & _
                                                                                                " , frm_typ_id " & _
                                                                                                " , rep_loc_id " & _
                                                                                        "  ) " & _
                                                                    " SELECT " & _
                                                                                    "   CLA_PAY_BAT_CRI_SEQ.nextval " & _
                                                                                    " , l_pay_bat_id " & _
                                                                                    " , pty_id_provider " & _
                                                                                    " , pty_id_employee " & _
                                                                                    " , pty_id_network " & _
                                                                                    " , clm_hdr_id " & _
                                                                                    " , grp_id " & _
                                                                                    " , bnk_acc_id " & _
                                                                                    " , frm_typ_id " & _
                                                                                    " , rep_loc_id " & _
                                                                    " FROM " & _
                                                                                    " payment_batch_criteria pbct " & _
                                                                    " WHERE " & _
                                                                                    " pbct.pay_bat_tmp_id = " & rcbPayBatchtemp.SelectedValue & " " & _
                                                                    " AND NOT EXISTS " & _
                                                                                 " ( " & _
                                                                                         " SELECT " & _
                                                                                                        " pay_bat_id " & _
                                                                                         " FROM " & _
                                                                                                        " payment_batch_criteria " & _
                                                                                         " WHERE " & _
                                                                                                        " NVL(pty_id_provider, 0) = NVL(pbct.pty_id_provider, 0) " & _
                                                                                                        " AND    NVL(pty_id_employee, 0) = NVL(pbct.pty_id_employee, 0) " & _
                                                                                                        " AND    NVL(pty_id_network, 0)  = NVL(pbct.pty_id_network, 0) " & _
                                                                                                        " AND    NVL(clm_hdr_id, 0)      = NVL(pbct.clm_hdr_id, 0) " & _
                                                                                                        " AND    NVL(grp_id, 0)          = NVL(pbct.grp_id, 0) " & _
                                                                                                        " AND    NVL(bnk_acc_id, 0)      = NVL(pbct.bnk_acc_id, 0) " & _
                                                                                                        " AND    NVL(frm_typ_id, 0)      = NVL(pbct.frm_typ_id, 0) " & _
                                                                                                        " AND    NVL(rep_loc_id, 0)      = NVL(pbct.rep_loc_id, 0)  " & _
                                                                                                        " AND    pay_bat_id              = l_pay_bat_id " & _
                                                                                 " ) ;  " & _
                                                        " :P_PAY_BAT_ID := l_pay_bat_id ; " & _
                                                        " :P_MESSAGE :='SUCCESS'; " & _
                                          " EXCEPTION " & _
                                                     " WHEN OTHERS THEN " & _
                                                     " :P_MESSAGE := SQLERRM ; " & _
                                                     " ROLLBACK ; " & _
                                          " END ;"
                    cmd = New OracleCommand(Query, Session("ConnCreatePaymentBatch"))
                    cmd.Transaction = Session("TransCreatePaymentBatch")
                    cmd.Parameters.Add("P_BATCH_NAME", OracleType.VarChar, 40).Value = rtbBatchName.Text.ToUpper.Trim()
                    cmd.Parameters.Add("P_PROCESS_THROUGH_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(rdpProcessdate.SelectedDate), "dd-MMM-yy")
                    cmd.Parameters.Add("P_BATCH_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(rdpbatchDate.SelectedDate), "dd-MMM-yy")
                    cmd.Parameters.Add("P_RECIPIENT_TYPE", OracleType.VarChar, 10).Value = rcbRecipientType.SelectedValue
                    cmd.Parameters.Add("P_PAY_BAT_TYP_ID", OracleType.Number, 10).Value = rcbBatchType.SelectedValue
                    cmd.Parameters.Add("P_PAY_BAT_TMP_ID", OracleType.Number, 10).Value = IIf(rcbPayBatchtemp.SelectedValue = "", DBNull.Value, rcbPayBatchtemp.SelectedValue)
                    cmd.Parameters.Add("P_PRINT_METHOD", OracleType.VarChar, 10).Value = rcbPrintMethod.SelectedValue

                    OutPayBatId = New OracleParameter("P_PAY_BAT_ID", OracleType.Number)
                    OutPayBatId.Direction = ParameterDirection.Output
                    cmd.Parameters.Add(OutPayBatId)

                    Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                    Errmsg.Direction = ParameterDirection.Output
                    cmd.Parameters.Add(Errmsg)
                    cmd.ExecuteNonQuery()
                    Errmsg.Value = Errmsg.Value.ToString().Trim()
                    If Errmsg.Value = "SUCCESS" Then
                        hfPayBatchId.Value = OutPayBatId.Value
                        lblEditBatchId.Text = hfPayBatchId.Value

                        'Bind Payment Batch Criteria grid based on the batch id in transaction
                        rgBatchCriteria.Rebind()

                    Else
                        If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                            Session("TransCreatePaymentBatch").RollBack()
                        End If
                        Session("ConnCreatePaymentBatch").Close()
                        ramPaymentBatch.Alert(Errmsg.Value)
                    End If
                Catch ex As Exception
                    cmd.Dispose()
                    If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        Session("TransCreatePaymentBatch").RollBack()
                    End If
                    Session("ConnCreatePaymentBatch").Close()
                    ramPaymentBatch.Alert(ex.Message.ToString.Replace("""", "'"))
                Finally
                    cmd.Dispose()
                End Try
            End If
        ElseIf lblEditBatchId.Text <> "" Then
            Dim Errmsg As OracleParameter

            If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Closed Then
                    Session("ConnCreatePaymentBatch").Open()
                    Session("TransCreatePaymentBatch") = Session("ConnCreatePaymentBatch").BeginTransaction()
                End If
            End If
            Try
                Dim Query As String = " DECLARE " & _
                                             " BEGIN " & _
                                                 " UPDATE payment_batches SET  " & _
                                                        "  Batch_Name = :P_BATCH_NAME " & _
                                                        " , Process_Through_date = :P_PROCESS_THROUGH_DATE " & _
                                                        " , Batch_date = :P_BATCH_DATE " & _
                                                        " , recipient_type = :P_RECIPIENT_TYPE " & _
                                                        " , Pay_bat_typ_id = :P_PAY_BAT_TYP_ID" & _
                                                        " , Pay_bat_tmp_id = :P_PAY_BAT_TMP_ID" & _
                                                        " , Print_method = :P_PRINT_METHOD " & _
                                                " WHERE " & _
                                                        " pay_bat_id = :P_PAY_BAT_ID ; " & _
                                                "  INSERT INTO " & _
                                                        "  payment_batch_criteria pbc ( " & _
                                                                "   pay_bat_cri_id " & _
                                                                " , pay_bat_id " & _
                                                                " , pty_id_provider " & _
                                                                " , pty_id_employee " & _
                                                                " , pty_id_network " & _
                                                                " , clm_hdr_id " & _
                                                                " , grp_id " & _
                                                                " , bnk_acc_id " & _
                                                                " , frm_typ_id " & _
                                                                " , rep_loc_id " & _
                                                        "  ) " & _
                                                        " SELECT " & _
                                                                "   CLA_PAY_BAT_CRI_SEQ.nextval " & _
                                                                " , :P_PAY_BAT_ID " & _
                                                                " , pty_id_provider " & _
                                                                " , pty_id_employee " & _
                                                                " , pty_id_network " & _
                                                                " , clm_hdr_id " & _
                                                                " , grp_id " & _
                                                                " , bnk_acc_id " & _
                                                                " , frm_typ_id " & _
                                                                " , rep_loc_id " & _
                                                        " FROM " & _
                                                                " payment_batch_criteria pbct " & _
                                                        " WHERE " & _
                                                                " pbct.pay_bat_tmp_id = :P_PAY_BAT_TMP_ID " & _
                                                        " AND NOT EXISTS " & _
                                                            " ( " & _
                                                            " SELECT " & _
                                                                    " pay_bat_id " & _
                                                            " FROM " & _
                                                                    " payment_batch_criteria " & _
                                                            " WHERE " & _
                                                                    " pay_bat_id                     = :P_PAY_BAT_ID  " & _
                                                                    " AND NVL(pty_id_provider, 0)    = NVL(pbct.pty_id_provider, 0) " & _
                                                                    " AND    NVL(pty_id_employee, 0) = NVL(pbct.pty_id_employee, 0) " & _
                                                                    " AND    NVL(pty_id_network, 0)  = NVL(pbct.pty_id_network, 0) " & _
                                                                    " AND    NVL(clm_hdr_id, 0)      = NVL(pbct.clm_hdr_id, 0) " & _
                                                                    " AND    NVL(grp_id, 0)          = NVL(pbct.grp_id, 0) " & _
                                                                    " AND    NVL(bnk_acc_id, 0)      = NVL(pbct.bnk_acc_id, 0) " & _
                                                                    " AND    NVL(frm_typ_id, 0)      = NVL(pbct.frm_typ_id, 0) " & _
                                                                    " AND    NVL(rep_loc_id, 0)      = NVL(pbct.rep_loc_id, 0)  " & _
                                                            " ) ; " & _
                                                     " :P_MESSAGE :='SUCCESS'; " & _
                                                    " EXCEPTION " & _
                                                         " WHEN OTHERS THEN " & _
                                                         " :P_MESSAGE := SQLERRM ; " & _
                                                         " ROLLBACK ; " & _
                                             " END ;"
                cmd = New OracleCommand(Query, Session("ConnCreatePaymentBatch"))
                cmd.Transaction = Session("TransCreatePaymentBatch")
                cmd.Parameters.Add("P_BATCH_NAME", OracleType.VarChar, 40).Value = rtbBatchName.Text.ToUpper.Trim()
                cmd.Parameters.Add("P_PAY_BAT_ID", OracleType.Number).Value = lblEditBatchId.Text
                cmd.Parameters.Add("P_PROCESS_THROUGH_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(rdpProcessdate.SelectedDate), "dd-MMM-yy")
                cmd.Parameters.Add("P_BATCH_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(rdpbatchDate.SelectedDate), "dd-MMM-yy")
                cmd.Parameters.Add("P_RECIPIENT_TYPE", OracleType.VarChar, 10).Value = rcbRecipientType.SelectedValue
                cmd.Parameters.Add("P_PAY_BAT_TYP_ID", OracleType.Number, 10).Value = rcbBatchType.SelectedValue
                cmd.Parameters.Add("P_PAY_BAT_TMP_ID", OracleType.Number, 10).Value = IIf(rcbPayBatchtemp.SelectedValue = "", DBNull.Value, rcbPayBatchtemp.SelectedValue)
                cmd.Parameters.Add("P_PRINT_METHOD", OracleType.VarChar, 10).Value = rcbPrintMethod.SelectedValue
                Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                Errmsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(Errmsg)
                cmd.ExecuteNonQuery()
                Errmsg.Value = Errmsg.Value.ToString().Trim()
                If Errmsg.Value = "SUCCESS" Then
                    hfPayBatchId.Value = lblEditBatchId.Text
                    'Bind Payment Batch Criteria grid based on the batch id in transaction
                    rgBatchCriteria.Rebind()

                Else
                    If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        Session("TransCreatePaymentBatch").RollBack()
                    End If
                    Session("ConnCreatePaymentBatch").Close()
                    ramPaymentBatch.Alert(Errmsg.Value)
                End If
            Catch ex As Exception
                If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                    Session("TransCreatePaymentBatch").RollBack()
                End If
                Session("ConnCreatePaymentBatch").Close()
                ramPaymentBatch.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                'cmd.Dispose()
            End Try

        End If

        imgAddPayBatch.Style.Add("display", "")
        rbDelete.Style.Add("display", "")
        ' rgBatchCriteria.Rebind()
    End Sub

    Protected Sub btnRebind_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRebind.Click
        Dim Result As Int32
        hfAdd.Value = "UPDATE"
        imgAddPayBatch.Style.Add("display", "")
        rbDelete.Style.Add("display", "")
        If hfPayBatchId.Value <> "" Then
            lblEditBatchId.Text = hfPayBatchId.Value.ToString()
            rtbBatchName.Text = hfPayBatName.Value.ToString()
            rdpProcessdate.SelectedDate = Convert.ToDateTime(hfProcessDate.Value.ToString())
            rdpbatchDate.SelectedDate = Convert.ToDateTime(hfBatchDate.Value.ToString())
        End If

        Try
            con.Open()
            Dim Query As String = String.Format("SELECT COUNT(*) FROM PAYMENTS WHERE pay_bat_id = {0} ", hfPayBatchId.Value)
            cmd = New OracleCommand(Query, con)
            Result = cmd.ExecuteScalar().ToString

        Catch ex As Exception
            ramPaymentBatch.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        If hfPayBatchId.Value = "" Or Result = 0 Then
            LoadPaymentBatch()
            rgBatchCriteria.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.Top
            rgBatchCriteria.MasterTableView.Columns.FindByUniqueName("PaymtBtchCritEditCmdClmn").Visible = True
            rgBatchCriteria.MasterTableView.Columns.FindByUniqueName("PaymtBtchcritDelCmdClmn").Visible = True
            rbCreatePayments.Enabled = True
            rbGetPayments.Enabled = True
            rbDelPayments.Enabled = True

            rgBatchCriteria.Rebind()
            rgPayments.Rebind()

        Else
            LoadPaymentBatch()
            lblPaymtDtlHdr.Visible = True
            rgBatchCriteria.MasterTableView.Columns.FindByUniqueName("PaymtBtchCritEditCmdClmn").Visible = False
            rgBatchCriteria.MasterTableView.Columns.FindByUniqueName("PaymtBtchcritDelCmdClmn").Visible = False
            rbCreatePayments.Enabled = False
            rbGetPayments.Enabled = False
            rbDelPayments.Enabled = False

            rgBatchCriteria.Rebind()
            rgPayments.Rebind()
        End If
    End Sub

    Protected Sub rbSave_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSave.Click
        If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
            If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                Session("TransCreatePaymentBatch").Commit()
                Session("ConnCreatePaymentBatch").Close()
            End If
        End If

        BATCH_ID()
    End Sub

    Public Sub BATCH_ID()

        Dim lblBatchId As Label = TryCast(rcbPayBatchtemp.NamingContainer.FindControl("lblEditBatchId"), Label)
        Dim rtbBatchName As RadTextBox = TryCast(rcbPayBatchtemp.NamingContainer.FindControl("rtbBatchName"), RadTextBox)
        Dim rcbPrintMethod As RadComboBox = TryCast(rcbPayBatchtemp.NamingContainer.FindControl("rcbPrintMethod"), RadComboBox)
        Dim rcbRecipientType As RadComboBox = TryCast(rcbPayBatchtemp.NamingContainer.FindControl("rcbRecipientType"), RadComboBox)
        Dim rcbBatchType As RadComboBox = TryCast(rcbPayBatchtemp.NamingContainer.FindControl("rcbBatchType"), RadComboBox)
        Dim rdpProcessdate As RadDatePicker = TryCast(rcbPayBatchtemp.NamingContainer.FindControl("rdpProcessdate"), RadDatePicker)
        Dim rdpbatchDate As RadDatePicker = TryCast(rcbPayBatchtemp.NamingContainer.FindControl("rdpbatchDate"), RadDatePicker)

        Dim batch_id As String = ""
        Dim BatchName As String = ""
        If rtbBatchName.Text <> "" Then
            BatchName = rtbBatchName.Text
        End If

        If lblBatchId.Text = "" Then
            Dim Errmsg As OracleParameter
            Dim OutPayBatId As OracleParameter

            Try
                con.Open()
                Dim Query As String = " DECLARE " & _
                                                    " l_pay_bat_id	NUMBER ; " & _
                                      " BEGIN " & _
                                                    " INSERT INTO " & _
                                                                    " Payment_Batches ( " & _
                                                                                            "  Batch_Name " & _
                                                                                            " , Process_Through_date " & _
                                                                                            " , Batch_date " & _
                                                                                            " , recipient_type " & _
                                                                                            " , Pay_bat_typ_id " & _
                                                                                            " , Pay_bat_tmp_id " & _
                                                                                            " , Print_method " & _
                                                                                        " ) " & _
                                                                                " Values  (" & _
                                                                                            " :P_BATCH_NAME " & _
                                                                                            " , :P_PROCESS_THROUGH_DATE " & _
                                                                                            " , :P_BATCH_DATE " & _
                                                                                            " , :P_RECIPIENT_TYPE " & _
                                                                                            " , :P_PAY_BAT_TYP_ID " & _
                                                                                            " , :P_PAY_BAT_TMP_ID " & _
                                                                                            " , :P_PRINT_METHOD " & _
                                                                                        " ) " & _
                                                                            " RETURNING pay_bat_id INTO l_pay_bat_id ; " & _
                                        " IF :P_PAY_BAT_TMP_ID IS NOT NULL THEN " & _
                                        "  INSERT INTO " & _
                                                        "  payment_batch_criteria pbc ( " & _
                                                                                            "   pay_bat_cri_id " & _
                                                                                            " , pay_bat_id " & _
                                                                                            " , pty_id_provider " & _
                                                                                            " , pty_id_employee " & _
                                                                                            " , pty_id_network " & _
                                                                                            " , clm_hdr_id " & _
                                                                                            " , grp_id " & _
                                                                                            " , bnk_acc_id " & _
                                                                                            " , frm_typ_id " & _
                                                                                            " , rep_loc_id " & _
                                                                                    "  ) " & _
                                                                " SELECT " & _
                                                                                "   CLA_PAY_BAT_CRI_SEQ.nextval " & _
                                                                                " , l_pay_bat_id " & _
                                                                                " , pty_id_provider " & _
                                                                                " , pty_id_employee " & _
                                                                                " , pty_id_network " & _
                                                                                " , clm_hdr_id " & _
                                                                                " , grp_id " & _
                                                                                " , bnk_acc_id " & _
                                                                                " , frm_typ_id " & _
                                                                                " , rep_loc_id " & _
                                                                " FROM " & _
                                                                                " payment_batch_criteria pbct " & _
                                                                " WHERE " & _
                                                                                " pbct.pay_bat_tmp_id = :P_PAY_BAT_TMP_ID " & _
                                                                " AND NOT EXISTS " & _
                                                                             " ( " & _
                                                                                     " SELECT " & _
                                                                                                    " pay_bat_id " & _
                                                                                     " FROM " & _
                                                                                                    " payment_batch_criteria " & _
                                                                                     " WHERE " & _
                                                                                                    " NVL(pty_id_provider, 0) = NVL(pbct.pty_id_provider, 0) " & _
                                                                                                    " AND    NVL(pty_id_employee, 0) = NVL(pbct.pty_id_employee, 0) " & _
                                                                                                    " AND    NVL(pty_id_network, 0)  = NVL(pbct.pty_id_network, 0) " & _
                                                                                                    " AND    NVL(clm_hdr_id, 0)      = NVL(pbct.clm_hdr_id, 0) " & _
                                                                                                    " AND    NVL(grp_id, 0)          = NVL(pbct.grp_id, 0) " & _
                                                                                                    " AND    NVL(bnk_acc_id, 0)      = NVL(pbct.bnk_acc_id, 0) " & _
                                                                                                    " AND    NVL(frm_typ_id, 0)      = NVL(pbct.frm_typ_id, 0) " & _
                                                                                                    " AND    NVL(rep_loc_id, 0)      = NVL(pbct.rep_loc_id, 0)  " & _
                                                                                                    " AND    pay_bat_id              = l_pay_bat_id " & _
                                                                             " ) ; " & _
                                                    " END IF; " & _
                                                    " :P_PAY_BAT_ID := l_pay_bat_id ; " & _
                                                    " :P_MESSAGE :='SUCCESS'; " & _
                                      " EXCEPTION " & _
                                                 " WHEN OTHERS THEN " & _
                                                 " :P_MESSAGE := SQLERRM ; " & _
                                                 " ROLLBACK ; " & _
                                      " END ;"

                cmd = New OracleCommand(Query, con)
                cmd.Parameters.Add("P_BATCH_NAME", OracleType.VarChar, 40).Value = rtbBatchName.Text.Trim.ToUpper
                cmd.Parameters.Add("P_PROCESS_THROUGH_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(rdpProcessdate.SelectedDate), "dd-MMM-yy")
                cmd.Parameters.Add("P_BATCH_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(rdpbatchDate.SelectedDate), "dd-MMM-yy")
                cmd.Parameters.Add("P_RECIPIENT_TYPE", OracleType.VarChar, 10).Value = rcbRecipientType.SelectedValue
                cmd.Parameters.Add("P_PAY_BAT_TYP_ID", OracleType.Number, 10).Value = rcbBatchType.SelectedValue
                cmd.Parameters.Add("P_PAY_BAT_TMP_ID", OracleType.Number, 10).Value = IIf(rcbPayBatchtemp.SelectedValue = "", DBNull.Value, rcbPayBatchtemp.SelectedValue)
                cmd.Parameters.Add("P_PRINT_METHOD", OracleType.VarChar, 10).Value = rcbPrintMethod.SelectedValue
                OutPayBatId = New OracleParameter("P_PAY_BAT_ID", OracleType.Number)
                OutPayBatId.Direction = ParameterDirection.Output
                cmd.Parameters.Add(OutPayBatId)
                Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                Errmsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(Errmsg)
                cmd.ExecuteNonQuery()
                Errmsg.Value = Errmsg.Value.ToString().Trim()
                If Errmsg.Value = "SUCCESS" Then
                    hfPayBatchId.Value = OutPayBatId.Value
                    lblEditBatchId.Text = hfPayBatchId.Value
                    rgBatchCriteria.Rebind()
                    rbDelete.Style.Add("display", "")
                Else
                    ramPaymentBatch.Alert(Errmsg.Value)
                End If
            Catch ex As Exception
                ramPaymentBatch.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try


        ElseIf lblBatchId.Text <> "" Then
            Dim Errmsg As OracleParameter

            Try
                con.Open()
                Dim Query As String = " DECLARE " & _
                                             " BEGIN " & _
                                                 " UPDATE payment_batches SET  " & _
                                                        "  Batch_Name = :P_BATCH_NAME " & _
                                                        " , Process_Through_date = :P_PROCESS_THROUGH_DATE " & _
                                                        " , Batch_date = :P_BATCH_DATE " & _
                                                        " , recipient_type = :P_RECIPIENT_TYPE " & _
                                                        " , Pay_bat_typ_id = :P_PAY_BAT_TYP_ID" & _
                                                        " , Pay_bat_tmp_id = :P_PAY_BAT_TMP_ID" & _
                                                        " , Print_method = :P_PRINT_METHOD " & _
                                                " WHERE " & _
                                                        " pay_bat_id = :P_PAY_BAT_ID ; " & _
                                                " INSERT INTO " & _
                                                        "  payment_batch_criteria pbc ( " & _
                                                                "   pay_bat_cri_id " & _
                                                                " , pay_bat_id " & _
                                                                " , pty_id_provider " & _
                                                                " , pty_id_employee " & _
                                                                " , pty_id_network " & _
                                                                " , clm_hdr_id " & _
                                                                " , grp_id " & _
                                                                " , bnk_acc_id " & _
                                                                " , frm_typ_id " & _
                                                                " , rep_loc_id " & _
                                                        "  ) " & _
                                                        " SELECT " & _
                                                                "   CLA_PAY_BAT_CRI_SEQ.nextval " & _
                                                                " , :P_PAY_BAT_ID " & _
                                                                " , pty_id_provider " & _
                                                                " , pty_id_employee " & _
                                                                " , pty_id_network " & _
                                                                " , clm_hdr_id " & _
                                                                " , grp_id " & _
                                                                " , bnk_acc_id " & _
                                                                " , frm_typ_id " & _
                                                                " , rep_loc_id " & _
                                                        " FROM " & _
                                                                " payment_batch_criteria pbct " & _
                                                        " WHERE " & _
                                                                " pbct.pay_bat_tmp_id = :P_PAY_BAT_TMP_ID " & _
                                                        " AND NOT EXISTS " & _
                                                            " ( " & _
                                                            " SELECT " & _
                                                                    " pay_bat_id " & _
                                                            " FROM " & _
                                                                    " payment_batch_criteria " & _
                                                            " WHERE " & _
                                                                    " pay_bat_id                     = :P_PAY_BAT_ID  " & _
                                                                    " AND NVL(pty_id_provider, 0)    = NVL(pbct.pty_id_provider, 0) " & _
                                                                    " AND    NVL(pty_id_employee, 0) = NVL(pbct.pty_id_employee, 0) " & _
                                                                    " AND    NVL(pty_id_network, 0)  = NVL(pbct.pty_id_network, 0) " & _
                                                                    " AND    NVL(clm_hdr_id, 0)      = NVL(pbct.clm_hdr_id, 0) " & _
                                                                    " AND    NVL(grp_id, 0)          = NVL(pbct.grp_id, 0) " & _
                                                                    " AND    NVL(bnk_acc_id, 0)      = NVL(pbct.bnk_acc_id, 0) " & _
                                                                    " AND    NVL(frm_typ_id, 0)      = NVL(pbct.frm_typ_id, 0) " & _
                                                                    " AND    NVL(rep_loc_id, 0)      = NVL(pbct.rep_loc_id, 0)  " & _
                                                            " ) ;  " & _
                                                     " :P_MESSAGE :='SUCCESS'; " & _
                                                    " EXCEPTION " & _
                                                         " WHEN OTHERS THEN " & _
                                                         " :P_MESSAGE := SQLERRM ; " & _
                                                         " ROLLBACK ; " & _
                                             " END ;"

                cmd = New OracleCommand(Query, con)
                cmd.Parameters.Add("P_BATCH_NAME", OracleType.VarChar, 40).Value = rtbBatchName.Text.Trim.ToUpper
                cmd.Parameters.Add("P_PAY_BAT_ID", OracleType.Number).Value = lblBatchId.Text
                cmd.Parameters.Add("P_PROCESS_THROUGH_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(rdpProcessdate.SelectedDate), "dd-MMM-yy")
                cmd.Parameters.Add("P_BATCH_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(rdpbatchDate.SelectedDate), "dd-MMM-yy")
                cmd.Parameters.Add("P_RECIPIENT_TYPE", OracleType.VarChar, 10).Value = rcbRecipientType.SelectedValue
                cmd.Parameters.Add("P_PAY_BAT_TYP_ID", OracleType.Number, 10).Value = rcbBatchType.SelectedValue
                cmd.Parameters.Add("P_PAY_BAT_TMP_ID", OracleType.Number, 10).Value = IIf(rcbPayBatchtemp.SelectedValue = "", DBNull.Value, rcbPayBatchtemp.SelectedValue)
                cmd.Parameters.Add("P_PRINT_METHOD", OracleType.VarChar, 10).Value = rcbPrintMethod.SelectedValue
                Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                Errmsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(Errmsg)
                cmd.ExecuteNonQuery()
                Errmsg.Value = Errmsg.Value.ToString().Trim()
                If Errmsg.Value = "SUCCESS" Then
                    hfPayBatchId.Value = lblBatchId.Text
                    rgBatchCriteria.Rebind()

                Else
                    ramPaymentBatch.Alert(Errmsg.Value)
                End If
            Catch ex As Exception
                ramPaymentBatch.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub imgAddPayBatch_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs) Handles imgAddPayBatch.Click
        hfAdd.Value = "INSERT"
        ClearBatch()
    End Sub

    Protected Sub rbCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCancel.Click
        ClearBatch()
    End Sub

    Protected Sub PaymtTempClearFilter(ByVal filtergrid As RadGrid)
        For Each PaymtTempCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf PaymtTempCol Is GridTemplateColumn Then
                Dim PaymtTempClumn As GridTemplateColumn = TryCast(PaymtTempCol, GridTemplateColumn)
                PaymtTempClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    Public Shared Function getClaimDetails(ByVal claim_ref As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim ClmDetQry As String
        Dim ClmHdrId As String = ""
        Dim whereCond As String
        Dim ErrMsg As String = ""
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand

        If HttpContext.Current.Session("username") Is Nothing Then
            ErrMsg = "Session Expired|ERROR"
            Return ErrMsg
        End If

        whereCond = String.Format(" AND ch.claim_ref = '{0}' ", claim_ref)
        Try
            con.Open()
            ClmDetQry = " SELECT " & _
                                "  ch.clm_hdr_id " & _
                        " FROM " & _
                                " claim_hdrs ch " & _
                                " JOIN claim_status cs ON (cs.clm_sta_id=ch.clm_sta_id) " & _
                        " WHERE " & _
                                " cs.clm_sta_code='PAY' " & _
                                " AND ch.complete_flag='N' " & _
                                whereCond


            cmd = New OracleCommand(ClmDetQry, con)
            ClmHdrId = cmd.ExecuteScalar
            If ClmHdrId Is Nothing Then
                ErrMsg = " |FAIL"
            Else
                ErrMsg = ClmHdrId + "|SUCCESS"
            End If

        Catch ex As Exception
            ErrMsg = ex.Message.ToString.Replace("""", "'") + "|ERROR"
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return ErrMsg
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetEmployees(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim whereCond As String = ""
        Dim MatchStr As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        MatchStr = context("matchStr")

        If MatchStr <> "" Then
            whereCond = String.Format(" AND p.fid_ssn LIKE '{0}%'", MatchStr.ToUpper)
        End If

        If context("ID") <> "" Then
            If whereCond <> "" Then
                whereCond = whereCond & " AND p.pty_id =" & context("ID")
            Else
                whereCond = "p.pty_id =" & context("ID")
            End If
        End If

        If MatchStr <> "" Then
            query = " SELECT " &
                                        " p.pty_id          " &
                                        " , p.fid_ssn       " &
                                        " , p.first_name    " &
                                        " , DECODE(p.gender,'M','Male','F','Female') gender   " &
                                        " ,p.birth_date     " &
                                        " , p.name          " &
                                " FROM  " &
                                        " parties       p   " &
                                " WHERE " &
                                        " pty_pkg.pty_is_employee(p.pty_id) = ecs_pkg.const_true        " &
                                            whereCond &
                                " ORDER BY  " &
                                        " p.fid_ssn, p.name, p.first_name"

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daParty As New OracleDataAdapter(cmd)
            Dim dtParty As New DataTable()

            Try
                con.Open()
                daParty.Fill(dtParty)

                For Each dtRow As DataRow In dtParty.Rows
                    itemData = New RadComboBoxItemData()

                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes.Add("fid_ssn", dtRow("fid_ssn").ToString())
                    itemData.Attributes.Add("name", dtRow("name").ToString())
                    itemData.Attributes.Add("first_name", dtRow("first_name").ToString())
                    itemData.Attributes.Add("gender", dtRow("gender").ToString())
                    itemData.Attributes.Add("birth_date", dtRow("birth_date").ToString())
                    result.Add(itemData)
                Next

                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtParty.Dispose()
                daParty.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetProviders(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim MatchStr As String
        Dim l_sqlconnstr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Dim whereCond As String
        MatchStr = context("matchStr")

        If MatchStr <> "" Then
            whereCond = String.Format(" AND p.fid_ssn LIKE '{0}%' ", MatchStr)
        Else
            whereCond = "%"
        End If


        If context("ID") <> "" Then
            If whereCond <> "" Then
                whereCond = whereCond & " AND p.pty_id =" & context("ID")
            Else
                whereCond = "p.pty_id =" & context("ID")
            End If
        End If

        If MatchStr <> "" Then
            query = " SELECT " &
                                        " p.fid_ssn " &
                                        " , DECODE(p.gender,'M','Male','F','Female') gender     " &
                                        " , TO_CHAR(p.birth_date,'MM-dd-yyyy')  birth_date      " &
                                        " , p.pty_id   " &
                                        " ,(trim(p.name)  || DECODE(p.suffix, NULL, NULL, ' ' || trim(p.suffix) ) || decode(p.first_name, null, '', ', ') || trim(p.first_name )|| DECODE(p.middle_initial, NULL, NULL, ' ' || trim(p.middle_initial)))   FullName	 " &
                                " FROM  " &
                                        " parties                  p  " &
                                        " JOIN party_usages pu ON ( p.pty_id = pu.pty_id ) " &
                                        " JOIN party_types pt ON ( pt.pty_typ_id = pu.pty_typ_id ) " &
                                " WHERE " &
                                           " pt.pty_typ_code = 'PRO'    " &
                                           whereCond &
                                " ORDER BY  " &
                                        " p.fid_ssn, p.birth_date"


            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daParty As New OracleDataAdapter(cmd)
            Dim dtParty As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daParty.Fill(dtParty)

                If endOffset > dtParty.Rows.Count Then
                    endOffset = dtParty.Rows.Count
                End If

                If endOffset = dtParty.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()

                    itemData.Text = dtParty.Rows(DataItem)("fid_ssn").ToString()
                    itemData.Value = dtParty.Rows(DataItem)("pty_id").ToString()
                    itemData.Attributes.Add("fid_ssn", dtParty.Rows(DataItem)("fid_ssn").ToString())
                    itemData.Attributes.Add("gender", dtParty.Rows(DataItem)("gender").ToString())
                    itemData.Attributes.Add("birth_date", dtParty.Rows(DataItem)("birth_date").ToString())
                    itemData.Attributes.Add("FullName", dtParty.Rows(DataItem)("FullName").ToString())
                    result.Add(itemData)
                Next

                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtParty.Dispose()
                daParty.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    Protected Sub rgBatchCriteria_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBatchCriteria.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgBatchCriteria.AllowFilteringByColumn = True
            TryCast(rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayBtchCriteShwFltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayBtchCriteShwFltr"), LinkButton).CommandName = "RemoveFilter"
            rgBatchCriteria.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBatchCriteria.AllowFilteringByColumn = False
            PaymtTempClearFilter(rgBatchCriteria)
            TryCast(rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayBtchCriteShwFltr"), LinkButton).Text = "Show Filter"
            TryCast(rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayBtchCriteShwFltr"), LinkButton).CommandName = "ShowFilter"
            rgBatchCriteria.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            rgBatchCriteria.Rebind()
            rgBatchCriteria.AllowFilteringByColumn = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then                  ' While add and cancel datakeyvalue not find. To avoid it.
                If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                        'Bind Payment Batch Criteria grid based on the batch id in transaction
                        rgBatchCriteria.Rebind()
                    End If
                End If

                PayBatCriterKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pay_bat_cri_id").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PayBatCriterKey = ""
        End If

        If e.CommandName = "InitInsert" Then
            If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    'Bind Payment Batch Criteria grid based on the batch id in transaction
                    rgBatchCriteria.Rebind()
                End If
            End If

            rgBatchCriteria.AllowFilteringByColumn = False
            PaymtTempClearFilter(rgBatchCriteria)
            rgBatchCriteria.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "PerformInsert" Then
            Dim P_BNK_ACC_ID As String = TryCast(e.Item.FindControl("rcbBnkAcc"), RadComboBox).SelectedValue
            Dim P_GRP_ID As String = TryCast(e.Item.FindControl("rcbGroup"), RadComboBox).SelectedValue
            Dim P_PTY_ID_PROV As String = TryCast(e.Item.FindControl("rcbProviderSSN"), RadComboBox).SelectedValue
            Dim P_PTY_ID_EMP As String = TryCast(e.Item.FindControl("rcbEmployeeSSN"), RadComboBox).SelectedValue
            Dim P_REP_LOC_ID As String = TryCast(e.Item.FindControl("rcbRepLoc"), RadComboBox).SelectedValue
            Dim P_FRM_TYP_ID As String = TryCast(e.Item.FindControl("rcbClmFrmTyp"), RadComboBox).SelectedValue
            Dim P_CLAIM_REF As String = ""
            If Not String.IsNullOrEmpty(TryCast(e.Item.FindControl("rntbClaimNum"), RadNumericTextBox).Value.ToString) Then
                P_CLAIM_REF = TryCast(e.Item.FindControl("rntbClaimNum"), RadNumericTextBox).Value
            End If

            Ins_Update_Grid("INSERT", P_BNK_ACC_ID, P_GRP_ID, P_PTY_ID_PROV, P_PTY_ID_EMP, P_REP_LOC_ID, "", P_FRM_TYP_ID, P_CLAIM_REF)
        End If

        If e.CommandName = "Update" Then
            Dim P_BNK_ACC_ID As String = TryCast(e.Item.FindControl("rcbBnkAcc"), RadComboBox).SelectedValue
            Dim P_GRP_ID As String = TryCast(e.Item.FindControl("rcbGroup"), RadComboBox).SelectedValue
            Dim P_PTY_ID_PROV As String = TryCast(e.Item.FindControl("rcbProviderSSN"), RadComboBox).SelectedValue
            Dim P_PTY_ID_EMP As String = TryCast(e.Item.FindControl("rcbEmployeeSSN"), RadComboBox).SelectedValue
            Dim P_REP_LOC_ID As String = TryCast(e.Item.FindControl("rcbRepLoc"), RadComboBox).SelectedValue
            Dim P_FRM_TYP_ID As String = TryCast(e.Item.FindControl("rcbClmFrmTyp"), RadComboBox).SelectedValue
            Dim P_CLAIM_REF As String = ""
            If Not String.IsNullOrEmpty(TryCast(e.Item.FindControl("rntbClaimNum"), RadNumericTextBox).Value.ToString) Then
                P_CLAIM_REF = TryCast(e.Item.FindControl("rntbClaimNum"), RadNumericTextBox).Value
            End If

            Ins_Update_Grid("UPDATE", P_BNK_ACC_ID, P_GRP_ID, P_PTY_ID_PROV, P_PTY_ID_EMP, P_REP_LOC_ID, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pay_bat_cri_id").ToString, P_FRM_TYP_ID, P_CLAIM_REF)
        End If

        If e.CommandName = "Delete" Then
            Ins_Update_Grid("DELETE", "", "", "", "", "", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pay_bat_cri_id").ToString, "", "")
        End If

        If e.CommandName = "RebindGrid" Then
            'If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
            '    If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
            '        'Bind Payment Batch Criteria grid based on the batch id in transaction
            '        'BindPayBatchCriteria()
            '    Else
            '        rgBatchCriteria.DataSourceID = sdsBatchCriteriaView.ID
            '    End If
            'End If
            'rgBatchCriteria.Rebind()
        End If
    End Sub

    Protected Sub Ins_Update_Grid(ByVal P_MODE As String, ByVal P_BNK_ACC_ID As String, ByVal P_GRP_ID As String, ByVal P_PTY_ID_PROV As String, ByVal P_PTY_ID_EMP As String, ByVal P_REP_LOC_ID As String, ByVal P_BAY_BAT_CRI_ID As String, ByVal P_FRM_TYP_ID As String, ByVal P_CLAIM_REF As String)
        Dim PayBatCriId As New OracleParameter
        Dim ClaimValid As String = "SUCCESS"
        Dim ClaimDetails As String = ""
        If P_CLAIM_REF.ToString() <> "" Then
            ClaimDetails = getClaimDetails(P_CLAIM_REF).ToString()
            hfClmHdrId.Value = ClaimDetails.Split("|")(0)
            ClaimValid = ClaimDetails.Split("|")(1)
        End If
        Try
            If ClaimValid = "SUCCESS" Then
                Dim cmdtxt As String = " BEGIN " &
                                    " IF :P_MODE = 'INSERT' THEN " &
                                    " 		INSERT INTO payment_batch_criteria (  " &
                                    " 						 bnk_acc_id " &
                                    " 						, clm_hdr_id " &
                                    " 						, grp_id " &
                                    " 						, pty_id_provider" &
                                    " 						, pty_id_employee     " &
                                    " 						, rep_loc_id    " &
                                    "                       , frm_typ_id    " &
                                    "                       , pay_bat_id " &
                                    " 					) " &
                                    " 			VALUES " &
                                    " 					( " &
                                    " 						:P_BNK_ACC_ID " &
                                    " 						, :P_CLM_HDR_ID " &
                                    " 						, :P_GRP_ID " &
                                    " 						, :P_PTY_ID_PROV " &
                                    " 						, :P_PTY_ID_EMP " &
                                    " 						, :P_REP_LOC_ID " &
                                    " 						, :P_FRM_TYP_ID " &
                                    "                       , :P_PAY_BAT_ID " &
                                    " 					)  " &
                                    "                   RETURNING " &
                                    "                       pay_bat_cri_id " &
                                    "                   INTO " &
                                    "                       :P_PAY_BAT_CRI_ID " &
                                    "                      ;" &
                                    " ELSIF :P_MODE = 'UPDATE' THEN " &
                                    "          UPDATE " &
                                    "                   payment_batch_criteria " &
                                    "          SET " &
                                    "                   bnk_acc_id	       =  :P_BNK_ACC_ID  " &
                                    "                   ,  clm_hdr_id	   =  :P_CLM_HDR_ID  " &
                                    "                   ,  grp_id		   =  :P_GRP_ID " &
                                    "                   ,  pty_id_provider =  :P_PTY_ID_PROV " &
                                    "                   ,  pty_id_employee =  :P_PTY_ID_EMP " &
                                    "                   ,  rep_loc_id	   =  :P_REP_LOC_ID " &
                                    "                   ,  frm_typ_id	   =  :P_FRM_TYP_ID " &
                                    "          WHERE " &
                                    "                   pay_bat_cri_id        =  :P_PAY_BAT_CRI_ID ; " &
                                    " ELSIF :P_MODE = 'DELETE' THEN " &
                                    "           DELETE FROM payment_batch_criteria WHERE pay_bat_cri_id =  :P_PAY_BAT_CRI_ID ; " &
                                    " END IF; " &
                                    " 	:P_MESSAGE := 'SUCCESS' ;  " &
                                    " EXCEPTION " &
                                    " WHEN OTHERS THEN " &
                                    " 		:P_MESSAGE := 'Error in saving PAY_BAT_CRITERIA - ' || SQLERRM ;  " &
                                    " 		ROLLBACK;   " &
                                    " END; "

                If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    cmd = Session("ConnCreatePaymentBatch").CreateCommand
                    cmd.Transaction = Session("TransCreatePaymentBatch")
                Else
                    con.Open()
                    cmd = con.CreateCommand
                End If

                cmd.CommandText = cmdtxt
                PayBatCriId = New OracleParameter("P_PAY_BAT_CRI_ID", OracleType.Number, 10)
                PayBatCriId.Direction = ParameterDirection.InputOutput

                If P_BAY_BAT_CRI_ID = "" Then
                    PayBatCriId.Value = DBNull.Value
                Else
                    PayBatCriId.Value = P_BAY_BAT_CRI_ID
                End If
                cmd.Parameters.Add(PayBatCriId)

                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 15).Value = P_MODE
                cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number, 10).Value = IIf(P_BNK_ACC_ID = "", DBNull.Value, P_BNK_ACC_ID)
                cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = IIf(hfClmHdrId.Value = "", DBNull.Value, hfClmHdrId.Value)
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(P_GRP_ID = "", DBNull.Value, P_GRP_ID)
                cmd.Parameters.Add("P_PTY_ID_PROV", OracleType.Number, 10).Value = IIf(P_PTY_ID_PROV = "", DBNull.Value, P_PTY_ID_PROV)
                cmd.Parameters.Add("P_PTY_ID_EMP", OracleType.Number, 10).Value = IIf(P_PTY_ID_EMP = "", DBNull.Value, P_PTY_ID_EMP)
                cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = IIf(P_REP_LOC_ID = "", DBNull.Value, P_REP_LOC_ID)
                cmd.Parameters.Add("P_FRM_TYP_ID", OracleType.Number, 10).Value = IIf(P_FRM_TYP_ID = "", DBNull.Value, P_FRM_TYP_ID)
                cmd.Parameters.Add("P_PAY_BAT_ID", OracleType.Number, 10).Value = hfPayBatchId.Value

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                If ErrMsg.Value <> "SUCCESS" Then
                    ramPaymentBatch.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
                    If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                        cmd.Dispose()
                        If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                            Session("TransCreatePaymentBatch").RollBack()
                        End If
                        Session("ConnCreatePaymentBatch").Close()
                    End If
                Else
                    If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                        cmd.Dispose()
                        If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                            Session("TransCreatePaymentBatch").Commit()
                        End If
                        Session("ConnCreatePaymentBatch").Close()
                    End If
                    If P_MODE = "DELETE" Then
                        PayBatCriterKey = ""
                    Else
                        PayBatCriterKey = PayBatCriId.Value
                    End If
                End If
            ElseIf ClaimValid = "FAIL" Then
                ramPaymentBatch.Alert("Please enter valid claim.")
                rgBatchCriteria.MasterTableView.ClearEditItems()
            ElseIf ClaimValid = "ERROR" Then
                ramPaymentBatch.Alert("Problem in getting claim details. Please contact administrator.")
                rgBatchCriteria.MasterTableView.ClearEditItems()
            End If
        Catch ex As Exception
            ramPaymentBatch.Alert(ex.Message.ToString.Replace("""", "'"))
            If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                cmd.Dispose()
                If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                    Session("TransCreatePaymentBatch").RollBack()
                End If
                Session("ConnCreatePaymentBatch").Close()
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        rgBatchCriteria.Rebind()
    End Sub

    Protected Sub rgBatchCriteria_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBatchCriteria.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then

                Dim cmdItem As GridCommandItem = DirectCast(rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                'hide edit and delete imagebutton while editing
                If rgBatchCriteria.EditIndexes.Count > 0 Or rgBatchCriteria.MasterTableView.IsItemInserted Then
                    If Not e.Item.IsInEditMode Then
                        TryCast(dataItem("PaymtBtchCritEditCmdClmn").Controls(0), ImageButton).Visible = False
                        TryCast(dataItem("PaymtBtchcritDelCmdClmn").Controls(0), ImageButton).Visible = False
                    End If
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                End If

                ' hide add new record button and show edit imagebutton.
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Payment Batch Criteria "
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkPayBtchCriteShwFltr"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkPayBtchCriteClrFltr"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                End If

                ' hide add new record button and show add Alt Keys imagebutton.
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                    DirectCast(cmdItem.FindControl("lnkPayBtchCriteShwFltr"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkPayBtchCriteClrFltr"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")

                End If
            End If
            TryCast(dataItem("PaymtBtchcritDelCmdClmn").Controls(0), ImageButton).OnClientClick = String.Format("return PaymtBtchcritDelCmdClmn_OnClientClick(this,'{0}');", e.Item.ItemIndex)

            If Not (rgBatchCriteria.MasterTableView.IsItemInserted = True) Then
                TryCast(dataItem("PaymtBtchcritDelCmdClmn").Controls(0), ImageButton).Attributes.Add("bnk_acc_code", dataItem.GetDataKeyValue("bnk_acc_code").ToString())
                TryCast(dataItem("PaymtBtchcritDelCmdClmn").Controls(0), ImageButton).Attributes.Add("grp_num", dataItem.GetDataKeyValue("grp_num").ToString())
                TryCast(dataItem("PaymtBtchcritDelCmdClmn").Controls(0), ImageButton).Attributes.Add("claim_ref", dataItem.GetDataKeyValue("claim_ref").ToString())
                TryCast(dataItem("PaymtBtchcritDelCmdClmn").Controls(0), ImageButton).Attributes.Add("ProFidSSN", dataItem.GetDataKeyValue("ProFidSSN").ToString())
                TryCast(dataItem("PaymtBtchcritDelCmdClmn").Controls(0), ImageButton).Attributes.Add("EmpFidSSN", dataItem.GetDataKeyValue("EmpFidSSN").ToString())
                TryCast(dataItem("PaymtBtchcritDelCmdClmn").Controls(0), ImageButton).Attributes.Add("rep_loc_code", dataItem.GetDataKeyValue("rep_loc_code").ToString())
                TryCast(dataItem("PaymtBtchcritDelCmdClmn").Controls(0), ImageButton).Attributes.Add("frm_typ_code", dataItem.GetDataKeyValue("frm_typ_code").ToString())
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBatchCriteria.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbBnkAcc"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 18
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 19
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBatchCriteria.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)

                If Not DataBinder.Eval(e.Item.DataItem, "bnk_acc_code") Is Nothing Then
                    Dim rcbBnkAcc As RadComboBox = TryCast(item.FindControl("rcbBnkAcc"), RadComboBox)
                    rcbBnkAcc.Focus()
                    If e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("bnk_acc_id").ToString <> "" Then
                        rcbBnkAcc.FindItemByValue(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("bnk_acc_id")).Selected = True
                    End If
                End If

                If Not DataBinder.Eval(e.Item.DataItem, "grp_num") Is Nothing Then
                    Dim rcbGroup As RadComboBox = TryCast(item.FindControl("rcbGroup"), RadComboBox)
                    Dim GroupItem As New RadComboBoxItem
                    GroupItem.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("grp_id").ToString
                    GroupItem.Text = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("grp_num").ToString
                    GroupItem.Selected = True
                    rcbGroup.Items.Add(GroupItem)
                End If

                If Not DataBinder.Eval(e.Item.DataItem, "ProFidSSN") Is Nothing Then
                    Dim rcbProviderSSN As RadComboBox = TryCast(item.FindControl("rcbProviderSSN"), RadComboBox)
                    Dim rcbProvItem As New RadComboBoxItem
                    rcbProvItem.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ProPtyID").ToString
                    rcbProvItem.Text = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ProFidSSN").ToString
                    rcbProvItem.Selected = True
                    rcbProviderSSN.Items.Add(rcbProvItem)
                End If

                If Not DataBinder.Eval(e.Item.DataItem, "claim_ref") Is Nothing Then
                    Dim rntbClaimNum As RadNumericTextBox = TryCast(item.FindControl("rntbClaimNum"), RadNumericTextBox)
                    hfClmHdrId.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_hdr_id").ToString
                    rntbClaimNum.Text = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("claim_ref").ToString
                End If


                If Not DataBinder.Eval(e.Item.DataItem, "EmpFidSSN") Is Nothing Then
                    Dim rcbEmployeeSSN As RadComboBox = TryCast(item.FindControl("rcbEmployeeSSN"), RadComboBox)
                    Dim rcbEmployeeItem As New RadComboBoxItem
                    rcbEmployeeItem.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EmpPtyID").ToString
                    rcbEmployeeItem.Text = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EmpFidSSN").ToString
                    rcbEmployeeItem.Selected = True
                    rcbEmployeeSSN.Items.Add(rcbEmployeeItem)
                End If

                If Not DataBinder.Eval(e.Item.DataItem, "rep_loc_code") Is Nothing Then
                    Dim rcbRepLoc As RadComboBox = TryCast(item.FindControl("rcbRepLoc"), RadComboBox)
                    Dim RepLocItem As New RadComboBoxItem
                    RepLocItem.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("rep_loc_id").ToString
                    RepLocItem.Text = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("rep_loc_code").ToString
                    RepLocItem.Selected = True
                    rcbRepLoc.Items.Add(RepLocItem)
                End If

                If Not DataBinder.Eval(e.Item.DataItem, "rep_loc_code") Is Nothing Then
                    Dim rcbRepLoc As RadComboBox = TryCast(item.FindControl("rcbRepLoc"), RadComboBox)
                    Dim RepLocItem As New RadComboBoxItem
                    RepLocItem.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("rep_loc_id").ToString
                    RepLocItem.Text = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("rep_loc_code").ToString
                    RepLocItem.Selected = True
                    rcbRepLoc.Items.Add(RepLocItem)
                End If

                If Not DataBinder.Eval(e.Item.DataItem, "frm_typ_code") Is Nothing Then
                    Dim rcbClmFrmTyp As RadComboBox = TryCast(item.FindControl("rcbClmFrmTyp"), RadComboBox)
                    If e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("frm_typ_id").ToString <> "" Then
                        rcbClmFrmTyp.FindItemByValue(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("frm_typ_id")).Selected = True
                    End If
                End If

                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 18
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 19
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgBatchCriteria_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBatchCriteria.PreRender
        If rgBatchCriteria.MasterTableView.Items.Count > 0 And lblEditBatchId.Text.ToString() <> "" Then
            rbDelete.Enabled = True
        End If
        If PayBatCriterKey = "" Then
            If rgBatchCriteria.MasterTableView.Items.Count <> 0 And rgBatchCriteria.SelectedIndexes.Count = 0 And rgBatchCriteria.EditIndexes.Count = 0 And Not rgBatchCriteria.MasterTableView.IsItemInserted Then
                rgBatchCriteria.SelectedIndexes.Add(0)
                rgBatchCriteria.MasterTableView.Items(0).Selected = True
                rgBatchCriteria.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgBatchCriteria.MasterTableView.FindItemByKeyValue("pay_bat_cri_id", Convert.ToDecimal(PayBatCriterKey)) IsNot Nothing Then
                rgBatchCriteria.MasterTableView.FindItemByKeyValue("pay_bat_cri_id", Convert.ToDecimal(PayBatCriterKey)).Selected = True
            End If
        End If

        If rgBatchCriteria.EditIndexes.Count = 1 Or rgBatchCriteria.MasterTableView.IsItemInserted Then
            rgBatchCriteria.ClientSettings.Selecting.AllowRowSelect = False
            rgBatchCriteria.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgBatchCriteria.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgBatchCriteria.EditItems.Count <> 0 Then
            rgBatchCriteria.SelectedIndexes.Add(rgBatchCriteria.EditItems.Item(0).ItemIndex)
            rgBatchCriteria.MasterTableView.Items(rgBatchCriteria.EditItems.Item(0).ItemIndex).Selected = True
        End If

        If rgBatchCriteria.AllowFilteringByColumn Then
            If rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                TryCast(rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayBtchCriteShwFltr"), LinkButton).Text = "Hide Filter"
                TryCast(rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayBtchCriteShwFltr"), LinkButton).CommandName = "RemoveFilter"
            End If
        ElseIf Not rgBatchCriteria.AllowFilteringByColumn Then
            If rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                TryCast(rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayBtchCriteShwFltr"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayBtchCriteShwFltr"), LinkButton).Text = "Show Filter"
                TryCast(rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayBtchCriteClrFltr"), LinkButton).Visible = False
            End If
        End If
        If Not rgBatchCriteria.MasterTableView.IsItemInserted And Not rgBatchCriteria.EditIndexes.Count > 0 Then
            If rgBatchCriteria.MasterTableView.Columns(0).Visible = True Then
                If rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                    TryCast(rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton"), ImageButton).Visible = True
                    TryCast(rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).Visible = True
                End If

            Else
                If rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                    If hfAdd.Value = "INSERT" Then
                        TryCast(rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton"), ImageButton).Visible = True
                        TryCast(rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).Visible = True
                    Else
                        TryCast(rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton"), ImageButton).Visible = False
                        TryCast(rgBatchCriteria.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAddBtn"), LinkButton).Visible = False
                    End If
                End If
            End If
        End If
    End Sub

    Protected Sub rgPayments_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPayments.ItemCommand

        If e.CommandName = "Delete" Then
            'Dim pym_id As String
            'pym_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pym_id").ToString
            'del_payments(pym_id)

        ElseIf e.CommandName = "RebindGrid" Then
            'LoadPayments()
        End If
    End Sub
    Private Sub rgPayments_PreRender(sender As Object, e As EventArgs) Handles rgPayments.PreRender
        If rgPayments.MasterTableView.Items.Count > 0 Then
            rbDelete.Enabled = False
            rbSave.Enabled = False
            rbCancel.Enabled = False
        Else
            If lblEditBatchId.Text.ToString() = "" Then
                rbDelete.Enabled = False
                rbSave.Enabled = True
                rbCancel.Enabled = True
            Else
                rbSave.Enabled = True
                rbCancel.Enabled = True
                rbDelete.Enabled = True
            End If
        End If
    End Sub
    Protected Sub rgPayments_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPayments.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rbdetailsButton As RadButton = TryCast(item.FindControl("rbdetailsButton"), RadButton)

            rbdetailsButton.Attributes.Add("rowindex", item.ItemIndex.ToString())
            rbdetailsButton.Attributes.Add("pym_id", item.GetDataKeyValue("pym_id").ToString())
            rbdetailsButton.Attributes.Add("fid_ssn", item.GetDataKeyValue("fid_ssn").ToString())
            If (item.GetDataKeyValue("chk_bat_id").ToString() = "") Then
                rbCreatePayments.Enabled = True
                rbGetPayments.Enabled = True
                rbDelPayments.Enabled = True
            End If
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPayments(ByVal BatchId As String, ByVal batchName As String, ByVal processThruDate As String, ByVal batchDate As String, ByVal recipientType As String, ByVal payBatTypID As String, ByVal payBatTmpID As String, ByVal printMethod As String) As String
        Dim result As String = "SUCCESS|"
        Dim ErrMsg, count, payBatID As OracleParameter
        Dim cmd As New OracleCommand

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try

            If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Closed Then
                    HttpContext.Current.Session("ConnCreatePaymentBatch").Open()
                    HttpContext.Current.Session("TransCreatePaymentBatch") = HttpContext.Current.Session("ConnCreatePaymentBatch").BeginTransaction()
                End If
            End If

            'In Repository, insert into payment_batches table is not there. But in ECS, It allow to create batch if we directly clik get payments button after type batch name and change batch type into reject claim.
            'To implement this functionality, insert into payment_batches routine was written.
            Dim PayMentsQuery As String = " DECLARE     " & _
                                                        " l_count   NUMBER ; " & _
                                                        " l_pay_bat_id NUMBER := :P_PAY_BAT_ID ; " & _
                                          " BEGIN       " & _
                                                        " :P_PAYMENT_CNT := 0 ;    " & _
                                                        " :P_MESSAGE := NULL ;  " & _
                                                        " IF :P_PAY_BAT_ID IS NULL THEN " & _
                                                        " INSERT INTO " & _
                                                        "    Payment_Batches ( " & _
                                                        "            Batch_Name " & _
                                                        "            , Process_Through_date " & _
                                                        "            , Batch_date " & _
                                                        "            , recipient_type " & _
                                                        "            , Pay_bat_typ_id " & _
                                                        "            , Pay_bat_tmp_id " & _
                                                        "            , Print_method " & _
                                                        "   ) " & _
                                                        " Values  (" & _
                                                        "           :P_BATCH_NAME " & _
                                                        "           , :P_PROCESS_THROUGH_DATE " & _
                                                        "           , :P_BATCH_DATE " & _
                                                        "           , :P_RECIPIENT_TYPE " & _
                                                        "           , :P_PAY_BAT_TYP_ID " & _
                                                        "           , :P_PAY_BAT_TMP_ID " & _
                                                        "           , :P_PRINT_METHOD " & _
                                                        " ) " & _
                                                        " RETURNING pay_bat_id INTO l_pay_bat_id ; " & _
                                                        " END IF; " & _
                                                        " SELECT    " & _
                                                                    " COUNT(*) " & _
                                                        " INTO      " & _
                                                                    " l_count  " & _
                                                        " FROM      " & _
                                                                    " PAYMENTS " & _
                                                        " WHERE     " & _
                                                                    " pay_bat_id = l_pay_bat_id ; " & _
                                                        " IF l_count > 0 THEN           " & _
                                                            " BEGIN " & _
                                                                    " pym_pkg.remove_pym_batch(p_pay_bat_id => l_pay_bat_id );   " & _
                                                            " EXCEPTION " & _
                                                                    " WHEN OTHERS THEN  " & _
                                                                        " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " & _
                                                                        "  ROLLBACK ;   " & _
                                                                        " RETURN ;      " & _
                                                            " END;      " & _
                                                        " END IF;       " & _
                                                        " pym_pkg.create_payments(p_pay_bat_id => l_pay_bat_id);  " & _
                                                        " SELECT    " & _
                                                                        " COUNT(*) " & _
                                                        " INTO      " & _
                                                                    " l_count  " & _
                                                        " FROM      " & _
                                                                    " payments " & _
                                                        " WHERE     " & _
                                                                    " pay_bat_id = l_pay_bat_id ; " & _
                                                        " :P_PAYMENT_CNT := l_count;    " & _
                                                        " :P_MESSAGE := 'SUCCESS';  " & _
                                                        " :P_PAY_BAT_ID := l_pay_bat_id; " & _
                                          " EXCEPTION   " & _
                                                        " WHEN OTHERS THEN          " & _
                                                        " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " & _
                                                        "  ROLLBACK ; " & _
                                          " END;        "

            cmd = New OracleCommand(PayMentsQuery, HttpContext.Current.Session("ConnCreatePaymentBatch"))
            cmd.Transaction = HttpContext.Current.Session("TransCreatePaymentBatch")
            payBatID = New OracleParameter("P_PAY_BAT_ID", OracleType.Number, 10)
            payBatID.Direction = ParameterDirection.InputOutput
            If BatchId = "" Then
                payBatID.Value = DBNull.Value
            Else
                payBatID.Value = BatchId
            End If
            cmd.Parameters.Add(payBatID)
            cmd.Parameters.Add("P_BATCH_NAME", OracleType.VarChar, 40).Value = batchName.ToUpper().Trim()
            cmd.Parameters.Add("P_PROCESS_THROUGH_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(processThruDate), "dd-MMM-yy")
            cmd.Parameters.Add("P_BATCH_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(batchDate), "dd-MMM-yy")
            cmd.Parameters.Add("P_RECIPIENT_TYPE", OracleType.VarChar, 10).Value = recipientType
            cmd.Parameters.Add("P_PAY_BAT_TYP_ID", OracleType.Number, 10).Value = payBatTypID
            cmd.Parameters.Add("P_PAY_BAT_TMP_ID", OracleType.Number, 10).Value = IIf(payBatTmpID = "", DBNull.Value, payBatTmpID)
            cmd.Parameters.Add("P_PRINT_METHOD", OracleType.VarChar, 10).Value = printMethod

            count = New OracleParameter("P_PAYMENT_CNT", OracleType.Number)
            count.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(count)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                If Not HttpContext.Current.Session("TransCreatePaymentBatch").Connection Is Nothing Then
                    HttpContext.Current.Session("TransCreatePaymentBatch").RollBack()
                End If
                HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
                result = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
            Else
                result = result + count.Value.ToString + "|" + payBatID.Value.ToString
            End If
        Catch ex As Exception
            If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    If Not HttpContext.Current.Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        HttpContext.Current.Session("TransCreatePaymentBatch").RollBack()
                    End If
                    HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
                End If
            End If

            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")

        Finally
            cmd.Dispose()
        End Try

        Return result
    End Function

    Protected Sub rbCreatePayments_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCreatePayments.Click
        If rgPayments.MasterTableView.Items.Count > 0 Then
            If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    Session("TransCreatePaymentBatch").Commit()
                    Session("ConnCreatePaymentBatch").Close()
                    CreateCheckBatch()
                End If
            End If
        End If
    End Sub
    Protected Sub CreateCheckBatch()
        Dim outMsg, ErrMsg As New OracleParameter
        Try
            If lblEditBatchId.Text <> "" Then
                con.Open()
                cmd = New OracleCommand("CHK_PKG.CHK_EFT_BAT_REG", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_PAY_BAT_ID", OracleType.Number, 10).Value = lblEditBatchId.Text
                cmd.Parameters.Add("P_BATCH_NAME", OracleType.VarChar, 60).Value = rtbBatchName.Text

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)

                outMsg = New OracleParameter("P_DISP_MESSAGE", OracleType.Char, 2000)
                outMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(outMsg)

                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                If ErrMsg.Value.ToString <> "SUCCESS" Then
                    ramPaymentBatch.Alert(ErrMsg.Value.ToString)
                Else
                    ramPaymentBatch.Alert(outMsg.Value.ToString().Trim())
                    rbClearAll_Click(rbClearAll, New System.EventArgs)
                End If
            Else
                ramPaymentBatch.Alert("Problem in create Check/EFT. Please contact administrator.")
            End If
        Catch ex As Exception
            ramPaymentBatch.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Dispose()
        End Try
    End Sub
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        If Session("ConnCreatePaymentBatch") IsNot Nothing Then
            If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    Session("TransCreatePaymentBatch").Commit()
                    Session("ConnCreatePaymentBatch").Close()
                End If
            End If
        End If

        Report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgBatchCriteria.MasterTableView.GetColumn("bnk_acc_code").CurrentFilterValue = "" Then
            rgBatchCriteria.MasterTableView.GetColumn("bnk_acc_code").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgBatchCriteria.MasterTableView.GetColumn("grp_num").CurrentFilterValue = "" Then
            rgBatchCriteria.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgBatchCriteria.MasterTableView.GetColumn("claim_ref").CurrentFilterValue = "" Then
            rgBatchCriteria.MasterTableView.GetColumn("claim_ref").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgBatchCriteria.MasterTableView.GetColumn("ProFidSSN").CurrentFilterValue = "" Then
            rgBatchCriteria.MasterTableView.GetColumn("ProFidSSN").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgBatchCriteria.MasterTableView.GetColumn("EmpFidSSN").CurrentFilterValue = "" Then
            rgBatchCriteria.MasterTableView.GetColumn("EmpFidSSN").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgBatchCriteria.MasterTableView.GetColumn("rep_loc_code").CurrentFilterValue = "" Then
            rgBatchCriteria.MasterTableView.GetColumn("rep_loc_code").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgBatchCriteria.MasterTableView.GetColumn("frm_typ_code").CurrentFilterValue = "" Then
            rgBatchCriteria.MasterTableView.GetColumn("frm_typ_code").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub sdsBatchCriteriaView_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.SqlDataSourceSelectingEventArgs) Handles sdsBatchCriteriaView.Selecting
        If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
            If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                e.Command.Connection = Session("ConnCreatePaymentBatch")
                e.Command.Transaction = Session("TransCreatePaymentBatch")
            Else
                e.Command.Connection = con
            End If
        End If
    End Sub

    Protected Sub sdsPayments_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.SqlDataSourceSelectingEventArgs) Handles sdsPayments.Selecting
        If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
            If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                e.Command.Connection = Session("ConnCreatePaymentBatch")
                e.Command.Transaction = Session("TransCreatePaymentBatch")
            Else
                e.Command.Connection = con
            End If
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetClmHdrDetails(ByVal pymId As String, ByVal sortExperssion As String) As System.Collections.Generic.IList(Of ClaimHdrDetails)
        Dim conclmDetails As New OracleConnection
        Dim l_sqlConstr As New ConnString
        conclmDetails.ConnectionString = l_sqlConstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdClmDetails As New OracleCommand
        Dim daClmDetails As New OracleDataAdapter
        Dim dsClmDetails As New DataSet()
        Dim ClmDetailsList As New System.Collections.Generic.List(Of ClaimHdrDetails)
        Dim l_ClmDetails As New ClaimHdrDetails
        Dim query As String = String.Empty

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ClmDetails = New ClaimHdrDetails
            l_ClmDetails.ErrMsg = "Session Expired"
            ClmDetailsList.Add(l_ClmDetails)
            Return ClmDetailsList
        End If

        sortExperssion = " ORDER BY " & If(sortExperssion = String.Empty, "ClaimRefNum", sortExperssion)

        If pymId <> "" Then

            Try
                query = String.Format(" SELECT * FROM ( " &
                                                        " SELECT " &
                                                                 " q.* " &
                                                                 " , ROW_NUMBER() OVER (  " & sortExperssion & " ) rnum " &
                                                                 " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                        " FROM ( " &
                                                                 " SELECT " &
                                                                          " ch.clm_hdr_id                                        clm_hdr_id " &
                                                                          " , g.grp_num                                          grp_num " &
                                                                          " , clm_pkg.clm_display_clm_ref (ch.clm_hdr_id)	     ClaimRefNum " &
                                                                          " , TO_CHAR(ch.Claim_date, 'MM-DD-RRRR')               Claim_date " &
                                                                          " , nvl(pym_pkg.get_pym_clm_amt(ch.clm_hdr_id), 0)	 ClaimPaid " &
                                                                          " , cft.frm_typ_code                                   frm_typ_code " &
                                                                          " , cs.Clm_sta_code                                    Clm_sta_code " &
                                                                          " , ProvPty.Fid_ssn	                                 ProviderSSN " &
                                                                          " , ProvPty.Name		                                 ProviderName " &
                                                                          " , ProvPty.First_name	                             ProvFirstname " &
                                                                          " , PatPty.Fid_SSn		                             PatientSSN " &
                                                                          " , PatPty.Name		                                 PatientName " &
                                                                          " , PatPty.First_Name	                                 PatientFirstname " &
                                                                          " , SUM(nvl(pym_pkg.get_pym_clm_amt(ch.clm_hdr_id), 0) )	OVER()	Total " &
                                                                   " FROM " &
                                                                          " claim_hdrs	            ch " &
                                                                          " JOIN groups	            g         ON (g.grp_id = ch.grp_id) " &
                                                                          " JOIN claim_form_types	cft       ON (cft.frm_typ_id = ch.frm_typ_id) " &
                                                                          " JOIN claim_status	    cs        ON (cs.clm_sta_id = ch.clm_sta_id) " &
                                                                          " JOIN Parties	        ProvPty	  ON (ProvPty.pty_id = ch.Provider_pty_id) " &
                                                                          " JOIN Parties	        PatPty	  ON (PatPty.Pty_id  = ch.Patient_pty_id) " &
                                                                  " WHERE " &
                                                                          " ch.clm_hdr_id in " &
                                                                                             " (SELECT " &
                                                                                                       " cd.clm_hdr_id " &
                                                                                                " FROM " &
                                                                                                       " claim_detail_payments cdp " &
                                                                                                       " , claim_details cd " &
                                                                                               " WHERE " &
                                                                                                       " cdp.clm_det_id = cd.clm_det_id " &
                                                                                                       " and     cdp.pym_id = " & pymId & ") " &
                                                            " ) q " &
                                                    " ) ")

                If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    cmdClmDetails = New OracleCommand(query, HttpContext.Current.Session("ConnCreatePaymentBatch"))
                    cmdClmDetails.Transaction = HttpContext.Current.Session("TransCreatePaymentBatch")

                Else
                    conclmDetails.Open()
                    cmdClmDetails = New OracleCommand(query, conclmDetails)
                End If

                daClmDetails.SelectCommand = cmdClmDetails
                daClmDetails.Fill(dsClmDetails)

                For Each drClmDetails As DataRow In dsClmDetails.Tables(0).Rows
                    l_ClmDetails = New ClaimHdrDetails
                    l_ClmDetails.ClmHdrId = drClmDetails("clm_hdr_id").ToString
                    l_ClmDetails.GrpNum = drClmDetails("grp_num").ToString
                    l_ClmDetails.ClmRefNum = drClmDetails("ClaimRefNum").ToString
                    l_ClmDetails.ClaimDate = drClmDetails("Claim_date").ToString
                    l_ClmDetails.ClaimPaid = String.Format("{0:n}", drClmDetails("ClaimPaid"))
                    l_ClmDetails.FormTypCode = drClmDetails("frm_typ_code").ToString
                    l_ClmDetails.ClmStaCode = drClmDetails("Clm_sta_code").ToString
                    l_ClmDetails.ProviderSSN = drClmDetails("ProviderSSN").ToString
                    l_ClmDetails.ProviderName = drClmDetails("ProviderName").ToString
                    l_ClmDetails.ProvFirstName = drClmDetails("ProvFirstname").ToString
                    l_ClmDetails.PatientSSN = drClmDetails("PatientSSN").ToString
                    l_ClmDetails.PatientName = drClmDetails("PatientName").ToString
                    l_ClmDetails.PatientFirstName = drClmDetails("PatientFirstname").ToString
                    l_ClmDetails.Total = String.Format("{0:n}", drClmDetails("Total"))
                    l_ClmDetails.RowCount = drClmDetails("rows_count").ToString
                    l_ClmDetails.ErrMsg = "SUCCESS"
                    ClmDetailsList.Add(l_ClmDetails)
                Next
            Catch ex As Exception
                l_ClmDetails = New ClaimHdrDetails
                l_ClmDetails.ErrMsg = ex.Message.ToString.Replace("""", "'")
                ClmDetailsList.Add(l_ClmDetails)
            Finally
                dsClmDetails.Clear()
                daClmDetails.Dispose()
                cmdClmDetails.Dispose()
                conclmDetails.Close()
            End Try
        End If
        Return ClmDetailsList
    End Function

    Public Class ClaimHdrDetails
        Private _ClmHdrId As String
        Private _GrpNum As String
        Private _ClmRefNum As String
        Private _ClaimDate As String
        Private _ClaimPaid As Decimal
        Private _FormTypCode As String
        Private _ClmStaCode As String
        Private _ProviderSSN As String
        Private _ProviderName As String
        Private _ProvFirstName As String
        Private _PatientSSN As String
        Private _PatientName As String
        Private _PatientFirstName As String
        Private _Total As Decimal
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property ClmHdrId() As String
            Get
                Return Me._ClmHdrId
            End Get
            Set(ByVal value As String)
                If Me._ClmHdrId <> value Then
                    Me._ClmHdrId = value
                End If
            End Set
        End Property

        Public Property GrpNum() As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property
        Public Property ClmRefNum() As String
            Get
                Return Me._ClmRefNum
            End Get
            Set(ByVal value As String)
                If Me._ClmRefNum <> value Then
                    Me._ClmRefNum = value
                End If
            End Set
        End Property
        Public Property ClaimDate() As String
            Get
                Return Me._ClaimDate
            End Get
            Set(ByVal value As String)
                If Me._ClaimDate <> value Then
                    Me._ClaimDate = value
                End If
            End Set
        End Property

        Public Property ClaimPaid() As Decimal
            Get
                Return Me._ClaimPaid
            End Get
            Set(ByVal value As Decimal)
                If Me._ClaimPaid <> value Then
                    Me._ClaimPaid = value
                End If
            End Set
        End Property

        Public Property FormTypCode() As String
            Get
                Return Me._FormTypCode
            End Get
            Set(ByVal value As String)
                If Me._FormTypCode <> value Then
                    Me._FormTypCode = value
                End If
            End Set
        End Property

        Public Property ClmStaCode() As String
            Get
                Return Me._ClmStaCode
            End Get
            Set(ByVal value As String)
                If Me._ClmStaCode <> value Then
                    Me._ClmStaCode = value
                End If
            End Set
        End Property

        Public Property ProviderSSN() As String
            Get
                Return Me._ProviderSSN
            End Get
            Set(ByVal value As String)
                If Me._ProviderSSN <> value Then
                    Me._ProviderSSN = value
                End If
            End Set
        End Property

        Public Property ProviderName() As String
            Get
                Return Me._ProviderName
            End Get
            Set(ByVal value As String)
                If Me._ProviderName <> value Then
                    Me._ProviderName = value
                End If
            End Set
        End Property

        Public Property ProvFirstName() As String
            Get
                Return Me._ProvFirstName
            End Get
            Set(ByVal value As String)
                If Me._ProvFirstName <> value Then
                    Me._ProvFirstName = value
                End If
            End Set
        End Property

        Public Property PatientSSN() As String
            Get
                Return Me._PatientSSN
            End Get
            Set(ByVal value As String)
                If Me._PatientSSN <> value Then
                    Me._PatientSSN = value
                End If
            End Set
        End Property

        Public Property PatientName() As String
            Get
                Return Me._PatientName
            End Get
            Set(ByVal value As String)
                If Me._PatientName <> value Then
                    Me._PatientName = value
                End If
            End Set
        End Property

        Public Property PatientFirstName() As String
            Get
                Return Me._PatientFirstName
            End Get
            Set(ByVal value As String)
                If Me._PatientFirstName <> value Then
                    Me._PatientFirstName = value
                End If
            End Set
        End Property
        Public Property Total() As Decimal
            Get
                Return Me._Total
            End Get
            Set(ByVal value As Decimal)
                If Me._Total <> value Then
                    Me._Total = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetDetails(ByVal ClmHdrId As String, ByVal sortExpression As String) As System.Collections.Generic.IList(Of ClmDetails)
        Dim conDetails As New OracleConnection
        Dim l_sqlConstr As New ConnString
        conDetails.ConnectionString = l_sqlConstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdDetails As New OracleCommand
        Dim daDetails As New OracleDataAdapter
        Dim dsDetails As New DataSet()
        Dim DetailsList As New System.Collections.Generic.List(Of ClmDetails)
        Dim l_Details As New ClmDetails
        Dim query As String = String.Empty

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Details = New ClmDetails
            l_Details.ErrMsg = "Session Expired"
            DetailsList.Add(l_Details)
            Return DetailsList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "Dos_from DESC", sortExpression)

        If ClmHdrId <> "" Then

            Try
                query = String.Format(" SELECT * FROM ( " & _
                                                        " SELECT " & _
                                                                 " q.* " & _
                                                                 " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " & _
                                                                 " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                                        " FROM ( " & _
                                                                 " SELECT " & _
                                                                          " cd.clm_det_id                                                   clm_det_id " & _
                                                                          " , TO_CHAR(cd.Dos_from, 'MM-DD-RRRR')                            Dos_from " & _
                                                                          " , TO_CHAR(cd.dos_to, 'MM-DD-RRRR')                              dos_to " & _
                                                                          " , cd.entered_prc_code                                            entered_prc_code" & _
                                                                          " , TRIM(TO_CHAR(NVL(cd.amount_paid, 0), '99,999.99'))            amount_paid " & _
                                                                          " , TRIM(TO_CHAR(NVL(cd.amount_charged, 0), '99,999.99'))         amount_charged" & _
                                                                          " , TRIM(TO_CHAR(NVL(cd.repriced_amount, 0), '99,999.99'))        repriced_amount" & _
                                                                          " , TRIM(TO_CHAR(NVL(cd.contract_discount, 0), '99,999.99'))      contract_discount" & _
                                                                          " , TRIM(TO_CHAR(NVL(cd.ineligible_amount, 0), '99,999.99'))      ineligible_amount" & _
                                                                          " , TRIM(TO_CHAR(NVL(cd.deductible_amount, 0), '99,999.99'))      deductible_amount" & _
                                                                          " , TRIM(TO_CHAR(NVL(cd.copay_amount, 0), '99,999.99'))           copay_amount" & _
                                                                          " , TRIM(TO_CHAR(NVL(cd.co_insurance_amount, 0), '99,999.99'))    co_insurance_amount" & _
                                                                          " ,SUM(cd.amount_paid)  OVER()  TotalAmount " & _
                                                                  " FROM  " & _
                                                                          " claim_details	cd " & _
                                                                  " WHERE " & _
                                                                          " clm_hdr_id = " & ClmHdrId & "  " & _
                                                                " ) q " & _
                                                        " ) ")
                If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Closed Then
                        HttpContext.Current.Session("ConnCreatePaymentBatch").Open()
                        HttpContext.Current.Session("TransCreatePaymentBatch") = HttpContext.Current.Session("ConnCreatePaymentBatch").BeginTransaction()
                    End If
                    cmdDetails = New OracleCommand(query, HttpContext.Current.Session("ConnCreatePaymentBatch"))
                    cmdDetails.Transaction = HttpContext.Current.Session("TransCreatePaymentBatch")
                Else
                    conDetails.Open()
                    cmdDetails = New OracleCommand(query, conDetails)
                End If

                daDetails.SelectCommand = cmdDetails
                daDetails.Fill(dsDetails)

                For Each drDetails As DataRow In dsDetails.Tables(0).Rows
                    l_Details = New ClmDetails
                    l_Details.ClmDetId = drDetails("clm_det_id").ToString
                    l_Details.DOSFrom = drDetails("Dos_from").ToString
                    l_Details.DOSTo = drDetails("dos_to").ToString
                    l_Details.EntertedPrcCode = drDetails("entered_prc_code").ToString
                    l_Details.AmountPaid = drDetails("amount_paid").ToString
                    l_Details.AmountCharged = drDetails("amount_charged").ToString
                    l_Details.RepricedAmount = drDetails("repriced_amount").ToString
                    l_Details.ContarctAmount = drDetails("contract_discount").ToString
                    l_Details.IneligibleAmount = drDetails("ineligible_amount").ToString
                    l_Details.DeductableAmount = drDetails("deductible_amount").ToString
                    l_Details.CoPayAmount = drDetails("copay_amount").ToString
                    l_Details.CoinsuranceAmount = drDetails("co_insurance_amount").ToString
                    l_Details.Total = drDetails("TotalAmount").ToString
                    l_Details.RowCount = drDetails("rows_count").ToString
                    l_Details.ErrMsg = "SUCCESS"
                    DetailsList.Add(l_Details)
                Next
            Catch ex As Exception
                l_Details = New ClmDetails
                l_Details.ErrMsg = ex.Message.ToString.Replace("""", "'")
                DetailsList.Add(l_Details)
            Finally
                dsDetails.Clear()
                daDetails.Dispose()
                cmdDetails.Dispose()
                conDetails.Close()
            End Try
        End If
        Return DetailsList
    End Function

    Public Class ClmDetails
        Private _ClmDetId As String
        Private _DOSFrom As String
        Private _DOSTo As String
        Private _EntertedPrcCode As String
        Private _AmountPaid As String
        Private _AmountCharged As String
        Private _RepricedAmount As String
        Private _ContarctAmount As String
        Private _IneligibleAmount As String
        Private _DeductableAmount As String
        Private _CoPayAmount As String
        Private _CoinsuranceAmount As String
        Private _Total As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property ClmDetId() As String
            Get
                Return Me._ClmDetId
            End Get
            Set(ByVal value As String)
                If Me._ClmDetId <> value Then
                    Me._ClmDetId = value
                End If
            End Set
        End Property

        Public Property DOSFrom() As String
            Get
                Return Me._DOSFrom
            End Get
            Set(ByVal value As String)
                If Me._DOSFrom <> value Then
                    Me._DOSFrom = value
                End If
            End Set
        End Property
        Public Property DOSTo() As String
            Get
                Return Me._DOSTo
            End Get
            Set(ByVal value As String)
                If Me._DOSTo <> value Then
                    Me._DOSTo = value
                End If
            End Set
        End Property

        Public Property EntertedPrcCode() As String
            Get
                Return Me._EntertedPrcCode
            End Get
            Set(ByVal value As String)
                If Me._EntertedPrcCode <> value Then
                    Me._EntertedPrcCode = value
                End If
            End Set
        End Property

        Public Property AmountPaid() As String
            Get
                Return Me._AmountPaid
            End Get
            Set(ByVal value As String)
                If Me._AmountPaid <> value Then
                    Me._AmountPaid = value
                End If
            End Set
        End Property

        Public Property AmountCharged() As String
            Get
                Return Me._AmountCharged
            End Get
            Set(ByVal value As String)
                If Me._AmountCharged <> value Then
                    Me._AmountCharged = value
                End If
            End Set
        End Property

        Public Property RepricedAmount() As String
            Get
                Return Me._RepricedAmount
            End Get
            Set(ByVal value As String)
                If Me._RepricedAmount <> value Then
                    Me._RepricedAmount = value
                End If
            End Set
        End Property

        Public Property ContarctAmount() As String
            Get
                Return Me._ContarctAmount
            End Get
            Set(ByVal value As String)
                If Me._ContarctAmount <> value Then
                    Me._ContarctAmount = value
                End If
            End Set
        End Property

        Public Property IneligibleAmount() As String
            Get
                Return Me._IneligibleAmount
            End Get
            Set(ByVal value As String)
                If Me._IneligibleAmount <> value Then
                    Me._IneligibleAmount = value
                End If
            End Set
        End Property

        Public Property DeductableAmount() As String
            Get
                Return Me._DeductableAmount
            End Get
            Set(ByVal value As String)
                If Me._DeductableAmount <> value Then
                    Me._DeductableAmount = value
                End If
            End Set
        End Property

        Public Property CoPayAmount() As String
            Get
                Return Me._CoPayAmount
            End Get
            Set(ByVal value As String)
                If Me._CoPayAmount <> value Then
                    Me._CoPayAmount = value
                End If
            End Set
        End Property

        Public Property CoinsuranceAmount() As String
            Get
                Return Me._CoinsuranceAmount
            End Get
            Set(ByVal value As String)
                If Me._CoinsuranceAmount <> value Then
                    Me._CoinsuranceAmount = value
                End If
            End Set
        End Property
        Public Property Total() As String
            Get
                Return Me._Total
            End Get
            Set(ByVal value As String)
                If Me._Total <> value Then
                    Me._Total = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Protected Sub rbDelete_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbDelete.Click
        Dim errMsg As New OracleParameter

        If lblEditBatchId.Text <> "" Then
            Try
                con.Open()
                cmd = New OracleCommand("CHK_PKG.MNG_DEL_PYMT_BATCH", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_PAY_BAT_ID", OracleType.Number, 10).Value = lblEditBatchId.Text
                errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                errMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(errMsg)
                cmd.ExecuteNonQuery()
                errMsg.Value = errMsg.Value.ToString().Trim()
                If errMsg.Value.ToString <> "SUCCESS" Then
                    ramPaymentBatch.Alert(errMsg.Value.ToString)
                Else
                    hfAdd.Value = "DELETE"
                    ClearBatch()
                End If
            Catch ex As Exception
                ramPaymentBatch.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Dispose()
            End Try
        End If
    End Sub

    Protected Sub rbClearAll_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbClearAll.Click
        hfAdd.Value = "INSERT"
        ClearBatch()
    End Sub

    Protected Sub btnCommPrevPay_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnCommPrevPay.Click
        If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
            If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                Session("TransCreatePaymentBatch").Commit()
                Session("ConnCreatePaymentBatch").Close()
            End If
        End If
    End Sub

    Protected Sub btnGridRebind_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnGridRebind.Click
        rgPayments.Rebind()
    End Sub

    ''Added by Kasi Priyanka V on 11-sep-20 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCreatePaymentBatchReport(ByVal ParmList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "RptAntPym", ParmList, "pdf")
        Return OutFileName
    End Function
End Class
