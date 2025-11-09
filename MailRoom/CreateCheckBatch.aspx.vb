'' Purpose:       To create a check batch
''
''
'' Modification History:
'' 
''  Who             When             What
'' --------         ---------       -------------- 
'' Siddharth        12-Oct-2015     Intial.
'' Uma              28-Dec-2015     Changed Details Radwindow in client script
'' Uma              10-Mar-2016     Revisit
'' Freeda           16-sep-2016     To add StyleSheet
'' Karthik          23-Dec-2016     Changes done to maintain transaction as in ECS.
'' Saranya.A        05-Sep-2019     Added clear all option     
'' Vijaya Vaishnavi J M 31-Mar-2020 Change the datatype of oracleparameter from 'varchar' into 'char'
''                                  To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                  Function Name - GetChkBatTypID, rbSave_Click, rbCreateBatch_Click, rbReleasePymnts_Click
''===============================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services

Partial Class MailRoom_CreateCheckBatch
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_ConnStr As New ConnString
    Dim msg As New OracleParameter

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsMailRoom.asmx"))
        sdsCheckBatch.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If rtbChkBatID.Text = "" Then
            rbSave.Visible = False
            rbCancel.Visible = False
        Else
            rdpChkBatDate.Enabled = False
            rbSave.Visible = True
            rbCancel.Visible = True
        End If

        If Not Page.IsPostBack Then
            If Request("Formvalue") IsNot Nothing And Request("Formvalue") <> "" Then
                rcbPaymentBatch.Text = Request("Formvalue").Split("|")(0)
                rcbPaymentBatch.SelectedValue = Request("Formvalue").Split("|")(0)
                rtbPayBatchName.Text = Request("Formvalue").Split("|")(1)
                rtbChkBatName.Focus()
            End If
            rdpChkBatDate.SelectedDate = Date.Today
            rdpProcDate.SelectedDate = Date.Today
        End If

        Dim rwPaymentBatches As RadWindow = TryCast(ucPaymentBatches.FindControl("rwPaymentBatches"), RadWindow)
        TryCast(rwPaymentBatches.Controls(0).FindControl("rdpProcessDate"), RadDatePicker).Enabled = False

        rbCreateBatch.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        imgbtnFind.Focus()

        If Session("ConnCreatePaymentBatch") Is Nothing Then
            Session("ConnCreatePaymentBatch") = con
        End If
    End Sub

    ' Created by siddharth 21-Oct-2015 for getting a check batch id and chk bat typ id '
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetChkBatTypID(ByVal p_pay_bat_id As String, ByVal p_checkbat_name As String, ByVal p_batch_date As String, ByVal p_process_date As String, ByVal rtbChkBatTypID As String, ByVal ChkBatId As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim ChkBatTypID As String = ""
        Dim l_ConnStr As New ConnString
        Dim chk_bat_typ_id, msg, chk_bat_id As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            'con.Open()
            query = " DECLARE " &
                              " l_chk_bat_status_id    NUMBER ; " &
                      " BEGIN " &
                                " /* Insert check Batch */ " &
                                " IF :P_CHK_BATCH_ID IS NULL THEN " &
                                    " IF :P_CHK_BAT_TYP_ID IS NULL THEN " &
                                              " SELECT " &
                                                       "  chk_bat_typ_id " &
                                                " INTO " &
                                                       " :P_CHK_BAT_TYP_ID " &
                                                " FROM " &
                                                       " check_batch_types  " &
                                               " WHERE " &
                                                       " chk_bat_typ_code = 'ALL'; " &
                                    " END IF ; " &
                                    " SELECT " &
                                            " chk_pkg.get_chk_bat_stat_id('NEW') " &
                                    " INTO  " &
                                            " l_chk_bat_status_id " &
                                    " FROM " &
                                            " dual ; " &
                                    " INSERT INTO " &
                                                " check_batches " &
                                                " ( batch_name " &
                                                " , batch_date " &
                                                " , process_through_date " &
                                                " , chk_bat_typ_id " &
                                                " , chk_bat_status_id " &
                                                " , recipient_type) " &
                                        " VALUES " &
                                                " ( :P_BATCH_NAME " &
                                                    " , :P_BATCH_DATE " &
                                                    " , :P_PROCESS_THROUGH_DATE " &
                                                    " , :P_CHK_BAT_TYP_ID " &
                                                    " , l_chk_bat_status_id " &
                                                    " , 'ALL' ) " &
                                        " RETURNING " &
                                                " chk_bat_id " &
                                        " INTO " &
                                                " :P_CHK_BATCH_ID ; " &
                                " ELSE " &
                                    " /* Update Check Batch */ " &
                                    " UPDATE " &
                                        " check_batches " &
                                    " SET " &
                                        " batch_name = :P_BATCH_NAME " &
                                        " , process_through_date = :P_PROCESS_THROUGH_DATE " &
                                    " WHERE " &
                                        " chk_bat_id = :P_CHK_BATCH_ID ; " &
                                " END IF ; " &
                                            " chk_pkg.create_chk_register( p_pay_bat_id => :P_PAY_BAT_ID  " &
                                            " ,  p_chk_bat_id => :P_CHK_BATCH_ID  " &
                                            " ,  p_bnk_acc_id => null  " &
                                            " ,  p_grp_id     => null ); " &
                                    " :P_MESSAGE := 'SUCCESS' ; " &
                                    " EXCEPTION  WHEN OTHERS THEN  " &
                                        " :P_MESSAGE :='Problem in Routine - ' || SQLERRM ;  " &
                                        " ROLLBACK; " &
                           " END; "

            If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Closed Then
                    HttpContext.Current.Session("ConnCreatePaymentBatch").Open()
                    HttpContext.Current.Session("TransCreatePaymentBatch") = HttpContext.Current.Session("ConnCreatePaymentBatch").BeginTransaction()
                End If
            End If

            cmd = New OracleCommand(query, HttpContext.Current.Session("ConnCreatePaymentBatch"))
            cmd.Transaction = HttpContext.Current.Session("TransCreatePaymentBatch")

            chk_bat_typ_id = New OracleParameter("P_CHK_BAT_TYP_ID", OracleType.Number, 10)
            chk_bat_typ_id.Direction = ParameterDirection.InputOutput
            chk_bat_typ_id.Value = IIf(rtbChkBatTypID = "", DBNull.Value, rtbChkBatTypID)
            cmd.Parameters.Add(chk_bat_typ_id)

            cmd.Parameters.Add("P_BATCH_DATE", OracleType.DateTime).Value = p_batch_date
            cmd.Parameters.Add("P_PROCESS_THROUGH_DATE", OracleType.DateTime).Value = p_process_date
            cmd.Parameters.Add("P_PAY_BAT_ID", OracleType.Number, 10).Value = p_pay_bat_id
            cmd.Parameters.Add("P_BATCH_NAME", OracleType.VarChar, 40).Value = p_checkbat_name

            chk_bat_id = New OracleParameter("P_CHK_BATCH_ID", OracleType.Number, 10)
            chk_bat_id.Direction = ParameterDirection.InputOutput
            chk_bat_id.Value = IIf(ChkBatId = "", DBNull.Value, ChkBatId)
            cmd.Parameters.Add(chk_bat_id)

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)

            cmd.ExecuteNonQuery()

            ChkBatTypID = String.Format("{0}|{1}|{2}", msg.Value.ToString().Trim(), chk_bat_typ_id.Value, chk_bat_id.Value).ToString
        Catch ex As Exception
            ChkBatTypID = ex.Message.ToString.Replace("""", "'")
            If Not HttpContext.Current.Session("TransCreatePaymentBatch").Connection Is Nothing Then
                HttpContext.Current.Session("TransCreatePaymentBatch").RollBack()
            End If
            HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
        Finally
            cmd.Dispose()
        End Try
        Return ChkBatTypID
    End Function

    Protected Sub rbSave_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSave.Click

        Try
            Dim UpdQuery As String = " BEGIN    " &
                                                " UPDATE " &
                                                        " check_batches " &
                                                " SET   " &
                                                        " batch_name = :P_BATCH_NAME " &
                                                        " , process_through_date = :P_PROCESS_THROUGH_DATE " &
                                                " WHERE " &
                                                        " chk_bat_id = :P_CHK_BAT_ID ; " &
                                                " :P_MESSAGE := 'SUCCESS' ; " &
                                                " EXCEPTION  WHEN OTHERS THEN  " &
                                                        " :P_MESSAGE :='Problem in Routine - ' || SQLERRM ;  " &
                                                " ROLLBACK; " &
                                     " END; "

            con.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    cmd = Session("ConnCreatePaymentBatch").CreateCommand
                    cmd.Transaction = Session("TransCreatePaymentBatch")
                Else
                    con.Open()
                    cmd = con.CreateCommand
                End If
            Else
                con.Open()
                cmd = con.CreateCommand
            End If

            cmd.CommandText = UpdQuery

            cmd.Parameters.Add("P_PROCESS_THROUGH_DATE", OracleType.DateTime).Value = rdpProcDate.DbSelectedDate
            cmd.Parameters.Add("P_BATCH_NAME", OracleType.VarChar, 40).Value = rtbChkBatName.Text
            cmd.Parameters.Add("P_CHK_BAT_ID", OracleType.Int32, 10).Value = hfChkBatID.Value

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)

            cmd.ExecuteNonQuery()
            msg.Value = msg.Value.ToString().Trim()
            If msg.Value.ToString <> "SUCCESS" Then
                ramCheckBatch.Alert(msg.Value.ToString.Replace("""", "'"))
            Else
                If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    HttpContext.Current.Session("TransCreatePaymentBatch").Commit()
                    HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
                End If
            End If
        Catch ex As Exception
            ramCheckBatch.Alert(ex.Message.Replace("""", "'"))
            If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                Session("TransCreatePaymentBatch").RollBack()
                Session("ConnCreatePaymentBatch").Close()
            End If
        Finally
            cmd.Dispose()
            If con.State = ConnectionState.Open Then
                con.Close()
            End If
        End Try
    End Sub

    Protected Sub rbCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCancel.Click
        Dim dtMemo As New DataTable()
        Try
            Dim cancelTxt As String = "SELECT   " &
                                                " 	cb.batch_name " &
                                                "  	,cb.process_through_date" &
                                     " FROM     " &
                                                "    check_batches				cb" &
                                     " WHERE    " &
                                                "    cb.chk_bat_id = " & hfChkBatID.Value

            If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    cmd = Session("ConnCreatePaymentBatch").CreateCommand
                    cmd.Transaction = Session("TransCreatePaymentBatch")
                Else
                    con.Open()
                    cmd = con.CreateCommand
                End If
            Else
                con.Open()
                cmd = con.CreateCommand
            End If
            cmd.CommandText = cancelTxt
            dtMemo.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
            cmd.ExecuteReader()
            If dtMemo.Rows.Count > 0 Then
                rtbChkBatName.Text = dtMemo.Rows(0)("batch_name").ToString
                rdpProcDate.DbSelectedDate = dtMemo.Rows(0)("process_through_date")
            End If
        Catch ex As Exception
            ramCheckBatch.Alert(ex.Message.ToString.Replace("""", "'"))
            If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                Session("TransCreatePaymentBatch").RollBack()
                Session("ConnCreatePaymentBatch").Close()
            End If
        Finally
            cmd.Dispose()
            If con.State = ConnectionState.Open Then
                con.Close()
            End If
        End Try
    End Sub

    Protected Sub rgCheckBatch_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCheckBatch.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            If e.Item.ItemIndex >= 0 Then
                Dim rbDetails As RadButton = TryCast(dataItem.FindControl("rbDetails"), RadButton)
                rbDetails.Attributes.Add("chk_reg_id", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("chk_reg_id").ToString())
                rbDetails.Attributes.Add("ROWINDEX", e.Item.ItemIndex)
            End If
        End If
    End Sub

    Protected Sub rbCreateBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCreateBatch.Click

        If rgCheckBatch.MasterTableView.Items.Count > 0 Then
            Try
                Dim sQuery As String = " BEGIN  " &
                                                " UPDATE " &
                                                            " check_batches " &
                                                " SET " &
                                                            " chk_bat_status_id = chk_pkg.get_chk_bat_stat_id('PROCESSED') " &
                                                            " , batch_name = :P_BAT_NAME " &
                                                            " , process_through_date = :P_PROCESS_THROUGH_DATE " &
                                                " WHERE " &
                                                            " chk_bat_id = :P_CHK_BAT_ID ; " &
                                                  "	:P_MESSAGE := 'SUCCESS' ; " &
                                        " EXCEPTION " &
                                                " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := 'Create Checks : Error when Updating batch status'  ; " &
                                                " ROLLBACK ; " &
                                        " END ; "

                If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Closed Then
                        HttpContext.Current.Session("ConnCreatePaymentBatch").Open()
                        HttpContext.Current.Session("TransCreatePaymentBatch") = HttpContext.Current.Session("ConnCreatePaymentBatch").BeginTransaction()
                    End If
                End If

                cmd = New OracleCommand(sQuery, Session("ConnCreatePaymentBatch"))
                cmd.Transaction = Session("TransCreatePaymentBatch")
                cmd.CommandType = Data.CommandType.Text

                cmd.Parameters.Add("P_CHK_BAT_ID", OracleType.Int32, 10).Value = hfChkBatID.Value
                cmd.Parameters.Add("P_BAT_NAME", OracleType.VarChar, 40).Value = rtbChkBatName.Text
                cmd.Parameters.Add("P_PROCESS_THROUGH_DATE", OracleType.DateTime).Value = rdpProcDate.DbSelectedDate
                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                msg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(msg)
                cmd.ExecuteNonQuery()
                msg.Value = msg.Value.ToString().Trim()
                If msg.Value.ToString <> "SUCCESS" Then
                    ramCheckBatch.Alert(msg.Value.ToString)
                Else
                    rgCheckBatch.Rebind()
                End If
            Catch ex As Exception
                ramCheckBatch.Alert(ex.Message.Replace("""", "'"))
                If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                    Session("TransCreatePaymentBatch").RollBack()
                End If
                Session("ConnCreatePaymentBatch").Close()
            Finally
                cmd.Dispose()
            End Try

        End If
        ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "displayalertmessage", "OpenWindow();", True)

    End Sub

    Protected Sub rbReleasePymnts_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbReleasePymnts.Click
        If rgCheckBatch.MasterTableView.Items.Count > 0 Then
            Try
                Dim sQuery As String = " DECLARE " &
                                                  " l_chk_reg_id 	NUMBER ; " &
                                          " BEGIN " &
                                                  " FOR rec IN ( " &
                                                        " SELECT " &
                                                            " chk_reg_id " &
                                                        " FROM " &
                                                            " check_register " &
                                                        " WHERE " &
                                                            " chk_reg_id IN ( " & hfChkRegID.Value & " ) " &
                                                  " ) " &
                                                  " LOOP " &
                                                        " FOR pym IN  " &
                                                        " ( " &
                                                        " 	SELECT  " &
                                                                    " DISTINCT pym_id " &
                                                            " FROM  " &
                                                                    " claim_detail_payments      		cdp " &
                                                                    " JOIN check_reg_payment_details  	crpd ON (crpd.cdp_id     = cdp.cdp_id) " &
                                                            " WHERE " &
                                                                    " crpd.chk_reg_id = rec.chk_reg_id " &
                                                                    " ) " &
                                                        " LOOP " &
                                                        " BEGIN " &
                                                                " pym_pkg.void_payment " &
                                                                " ( " &
                                                                    " p_pym_id => pym.pym_id " &
                                                                    " ) ; " &
                                                        " EXCEPTION " &
                                                            " WHEN OTHERS THEN " &
                                                            " :P_MESSAGE := 'Payment Voiding Failed - ' || SQLERRM ; " &
                                                            " ROLLBACK ; " &
                                                            " RETURN ; " &
                                                        " END ; " &
                                                        " END LOOP ; " &
                                                        " 		/* Remove record from check register payment details.*/ " &
                                                        " 		DELETE FROM check_reg_payment_details WHERE chk_reg_id = rec.chk_reg_id ; " &
                                                        " 		/*Remove entry from check_register table*/ " &
                                                        " 		DELETE FROM check_register WHERE chk_reg_id = rec.chk_reg_id ; " &
                                                  "	END LOOP ; " &
                                                    "	:P_MESSAGE := 'SUCCESS' ; " &
                                                    " EXCEPTION " &
                                                    " 	WHEN OTHERS THEN " &
                                                    " 		:P_MESSAGE := 'ERROR - ' || SQLERRM ; " &
                                                    " ROLLBACK ; " &
                                            " END ; "

                If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Closed Then
                        HttpContext.Current.Session("ConnCreatePaymentBatch").Open()
                        HttpContext.Current.Session("TransCreatePaymentBatch") = HttpContext.Current.Session("ConnCreatePaymentBatch").BeginTransaction()
                    End If
                End If
                cmd = New OracleCommand(sQuery, Session("ConnCreatePaymentBatch"))
                cmd.Transaction = Session("TransCreatePaymentBatch")
                cmd.CommandType = Data.CommandType.Text

                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                msg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(msg)

                cmd.ExecuteNonQuery()
                msg.Value = msg.Value.ToString().Trim()
                If msg.Value.ToString <> "SUCCESS" Then
                    ramCheckBatch.Alert(msg.Value.ToString.Replace("""", "'"))
                Else
                    rgCheckBatch.Rebind()
                End If
            Catch ex As Exception
                ramCheckBatch.Alert(ex.Message.Replace("""", "'"))
                If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                    Session("TransCreatePaymentBatch").RollBack()
                End If
                Session("ConnCreatePaymentBatch").Close()
            Finally
                cmd.Dispose()
            End Try
        End If

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub sdsCheckBatch_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.SqlDataSourceSelectingEventArgs) Handles sdsCheckBatch.Selecting
        If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
            If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                e.Command.Connection = Session("ConnCreatePaymentBatch")
                e.Command.Transaction = Session("TransCreatePaymentBatch")
            Else
                e.Command.Connection = con
            End If
        End If
    End Sub

    Protected Sub btnRebind_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRebind.Click
        rcbPaymentBatch.Text = hfPayBatIDBatName.Value.Split("|")(0)
        rcbPaymentBatch.SelectedValue = hfPayBatIDBatName.Value.Split("|")(0)
        rtbPayBatchName.Text = hfPayBatIDBatName.Value.Split("|")(1)
        rtbChkBatName.Focus()
        rdpChkBatDate.SelectedDate = Date.Today
        rdpProcDate.SelectedDate = Date.Today
        rgCheckBatch.Rebind()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCheckDetails(ByVal chkregid As String, ByVal sortExpression As String) As System.Collections.Generic.IList(Of CheckDetails)
        Dim l_ConnStr As New ConnString
        Dim conclmDetails As New OracleConnection
        conclmDetails.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdCheckDetails As New OracleCommand
        Dim daCheckDetails As New OracleDataAdapter
        Dim dsCheckDetails As New DataSet()
        Dim CheckDetailsList As New System.Collections.Generic.List(Of CheckDetails)
        Dim l_CheckDetails As New CheckDetails
        Dim query As String = String.Empty

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CheckDetails = New CheckDetails
            l_CheckDetails.ErrMsg = "Session Expired"
            CheckDetailsList.Add(l_CheckDetails)
            Return CheckDetailsList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "claim_date Desc", sortExpression)

        If chkregid <> "" Then

            Try
                query = String.Format(" SELECT * FROM ( " &
                                                    " SELECT " &
                                                            " q.* " &
                                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                    " FROM ( " &
                                                            " SELECT " &
                                                                "     ch.claim_ref                                  claim_ref " &
                                                                "     , p.add_id                                    add_id " &
                                                                "     , crpd.amount_paid                            amount_paid " &
                                                                "     , ch.claim_date                               claim_date " &
                                                                "     , ch.patient_ac_num                           patient_ac_num " &
                                                                "     , pro_pty.fid_ssn                             fid_ssn " &
                                                                "     , trim(pro_pty.name)                          provider_name " &
                                                                "     , ins_pty.fid_ssn                             insured_ssn " &
                                                                "     , trim(ins_pty.name)                          insured_name " &
                                                                "      , clm_pkg.get_address(p.add_id)              address " &
                                                                "   ,SUM(nvl(crpd.amount_paid, 0) )	OVER()	        Total " &
                                                            "  FROM " &
                                                                "     check_reg_payment_details               crpd " &
                                                                "     JOIN claim_detail_payments              cdp     ON (cdp.cdp_id = crpd.cdp_id) " &
                                                                "     JOIN payments                   p       ON (p.pym_id = cdp.pym_id) " &
                                                                "     JOIN claim_details              cd      ON (cd.clm_det_id = crpd.clm_det_id) " &
                                                                "     JOIN claim_hdrs                 ch      ON (ch.clm_hdr_id = cd.clm_hdr_id) " &
                                                                "     JOIN parties                    pro_pty ON (pro_pty.pty_id = ch.provider_pty_id) " &
                                                                "     JOIN parties                    ins_pty ON (ins_pty.pty_id = ch.insured_pty_id) " &
                                                            " WHERE " &
                                                                    "  crpd.chk_reg_id = " & chkregid & ") q WHERE  1 = 1  " &
                                                        " ) ")

                If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                        cmdCheckDetails = New OracleCommand(query, HttpContext.Current.Session("ConnCreatePaymentBatch"))
                        cmdCheckDetails.Transaction = HttpContext.Current.Session("TransCreatePaymentBatch")
                    Else
                        conclmDetails.Open()
                        cmdCheckDetails = New OracleCommand(query, conclmDetails)
                    End If
                Else
                    conclmDetails.Open()
                    cmdCheckDetails = New OracleCommand(query, conclmDetails)
                End If

                daCheckDetails.SelectCommand = cmdCheckDetails
                daCheckDetails.Fill(dsCheckDetails)

                For Each drClmDetails As DataRow In dsCheckDetails.Tables(0).Rows
                    l_CheckDetails = New CheckDetails
                    l_CheckDetails.claim_ref = drClmDetails("claim_ref").ToString
                    l_CheckDetails.amount_paid = String.Format("{0:n}", drClmDetails("amount_paid"))
                    l_CheckDetails.Total = drClmDetails("Total")
                    l_CheckDetails.RowCount = drClmDetails("rows_count").ToString
                    l_CheckDetails.claim_date = Format(drClmDetails("claim_date"), "MM-dd-yyyy")
                    l_CheckDetails.patient_ac_num = drClmDetails("patient_ac_num").ToString
                    l_CheckDetails.fid_ssn = drClmDetails("fid_ssn").ToString
                    l_CheckDetails.provider_name = drClmDetails("provider_name").ToString
                    l_CheckDetails.insured_ssn = drClmDetails("insured_ssn").ToString
                    l_CheckDetails.insured_name = drClmDetails("insured_name").ToString
                    l_CheckDetails.address = drClmDetails("address").ToString
                    l_CheckDetails.ErrMsg = "SUCCESS"
                    CheckDetailsList.Add(l_CheckDetails)
                Next
            Catch ex As Exception
                l_CheckDetails = New CheckDetails
                l_CheckDetails.ErrMsg = ex.Message.ToString.Replace("""", "'")
                CheckDetailsList.Add(l_CheckDetails)
                If Not HttpContext.Current.Session("TransCreatePaymentBatch").Connection Is Nothing Then
                    HttpContext.Current.Session("TransCreatePaymentBatch").RollBack()
                End If
                HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
            Finally
                dsCheckDetails.Clear()
                daCheckDetails.Dispose()
                cmdCheckDetails.Dispose()
                If conclmDetails.State = ConnectionState.Open Then
                    conclmDetails.Close()
                End If
            End Try
        End If
        Return CheckDetailsList
    End Function

    Public Class CheckDetails
        Private _amount_paid As String
        Private _Total As String
        Private _claim_ref As String
        Private _claim_date As String
        Private _patient_ac_num As String
        Private _provider_name As String
        Private _fid_ssn As String
        Private _RowCount As Integer
        Private _errMsg As String
        Private _insured_ssn As String
        Private _insured_name As String
        Private _address As String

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

        Public Property address() As String
            Get
                Return Me._address
            End Get
            Set(ByVal value As String)
                If Me._address <> value Then
                    Me._address = value
                End If
            End Set
        End Property

        Public Property insured_name() As String
            Get
                Return Me._insured_name
            End Get
            Set(ByVal value As String)
                If Me._insured_name <> value Then
                    Me._insured_name = value
                End If
            End Set
        End Property

        Public Property amount_paid() As String
            Get
                Return Me._amount_paid
            End Get
            Set(ByVal value As String)
                If Me._amount_paid <> value Then
                    Me._amount_paid = value
                End If
            End Set
        End Property

        Public Property claim_ref() As String
            Get
                Return Me._claim_ref
            End Get
            Set(ByVal value As String)
                If Me._claim_ref <> value Then
                    Me._claim_ref = value
                End If
            End Set
        End Property

        Public Property claim_date() As String
            Get
                Return Me._claim_date
            End Get
            Set(ByVal value As String)
                If Me._claim_date <> value Then
                    Me._claim_date = value
                End If
            End Set
        End Property

        Public Property fid_ssn() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        Public Property provider_name() As String
            Get
                Return Me._provider_name
            End Get
            Set(ByVal value As String)
                If Me._provider_name <> value Then
                    Me._provider_name = value
                End If
            End Set
        End Property

        Public Property insured_ssn() As String
            Get
                Return Me._insured_ssn
            End Get
            Set(ByVal value As String)
                If Me._insured_ssn <> value Then
                    Me._insured_ssn = value
                End If
            End Set
        End Property

        Public Property patient_ac_num() As String
            Get
                Return Me._patient_ac_num
            End Get
            Set(ByVal value As String)
                If Me._patient_ac_num <> value Then
                    Me._patient_ac_num = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPayment(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_conn_str As New ConnString

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrMsg") = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            query = " SELECT " &
                                             " p.pay_bat_id     PayBatID " &
                                             " , p.batch_name   BatchName " &
                                             " , p.batch_date   BatchDate " &
                                        " FROM " &
                                             " payment_batches p " &
                                        " WHERE " &
                                                "  p.pay_bat_id LIKE '" & matchStr & "'" &
                                                "  OR p.batch_name LIKE '" & matchStr & "'"

            Dim con As New OracleConnection
            con.ConnectionString = l_conn_str.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As OracleCommand
            Dim daStud As New OracleDataAdapter
            Dim dtStud As New DataTable()

            If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    cmd = New OracleCommand(query, HttpContext.Current.Session("ConnCreatePaymentBatch"))
                    cmd.Transaction = HttpContext.Current.Session("TransCreatePaymentBatch")
                Else
                    con.Open()
                    cmd = New OracleCommand(query, con)
                End If
            Else
                con.Open()
                cmd = New OracleCommand(query, con)
            End If

            Try
                daStud.SelectCommand = cmd
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("PayBatID").ToString()
                    itemData.Value = dtRow("PayBatID").ToString()
                    itemData.Attributes("BatchName") = dtRow("BatchName").ToString()
                    itemData.Attributes("BatchDate") = Format(dtRow("BatchDate"), "MM-dd-yyyy")
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
                If Not HttpContext.Current.Session("TransCreatePaymentBatch").Connection Is Nothing Then
                    HttpContext.Current.Session("TransCreatePaymentBatch").RollBack()
                End If
                HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                If con.State = ConnectionState.Open Then
                    con.Close()
                End If
                cmd.Dispose()
            End Try
        End If
        Return comboData

    End Function

    ''Added by Saranya. A on 05-Sep-2019 for clear all option
    Private Sub rbClear_Click(sender As Object, e As EventArgs) Handles rbClear.Click

        If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
            If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                    Session("TransCreatePaymentBatch").RollBack()
                End If
                Session("ConnCreatePaymentBatch").Close()
            End If
        End If

        rcbPaymentBatch.ClearSelection()
        rcbPaymentBatch.Text = ""
        rtbPayBatchName.Text = ""
        rtbChkBatName.Text = ""
        rdpProcDate.SelectedDate = Date.Today
        rtbChkBatID.Text = ""
        rtbChkBatTypID.Text = ""
        rdpChkBatDate.SelectedDate = Date.Today
        hfChkBatID.Value = ""
        rgCheckBatch.Rebind()
        rbSave.Visible = False
        rbCancel.Visible = False
    End Sub
End Class
