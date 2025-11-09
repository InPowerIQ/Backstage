'=====================================================================================
'' Purpose : To create Payment Batch Templates
''
'=====================================================================================
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Anandhi              21-Aug-15            Initial
''  Anandhi              02-Nov-15            Changed Filter option in EntityDataSource Selecting event
''  Uma                  29-Mar-16            Revisit
''  Freeda               16-sep-2016      To add StyleSheet
''  Vijaya Vaishnavi.J.M 27-Mar-17            Added Default Value and Maxlength for Seq Column,
''                                            Changed rcbPayBatType combobox from Entity to SqlDataSource
'' Jone Selas N          14-Aug-17            Clientside Conversion.
'' Jone Selas N         12-Feb-2018           Added hfSelPaymtTemp in rgPaymtTemp_OnRowSelecting to handle insertion in rgPayBatchCriteria.
''                                            To fix the issue while adding the payment criteria after edit template record
''  Vijaya Vaishnavi.J.M 31-Mar-2020          Change the datatype of oracleparameter from 'varchar' into 'char'
''                                            To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                            Function Name - GetPaymntBatch, GetPayCriteriaSave
''================================================================================================  

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class MailRoom_CreatePaymtTemplate
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim l_OracleConnstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPaymtTemp(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression), ByVal cbInActive As String) As System.Collections.Generic.IList(Of PaymtTemp)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim l_filterExpression As String = ""
        Dim daPaymtTemp As New OracleDataAdapter
        Dim dsPaymtTemp As New DataSet
        Dim l_PaymtTemp As New PaymtTemp
        Dim query As String = String.Empty
        Dim filterExp As String
        Dim fromRecNo, toRecNo As Integer
        Dim PaymtTempList As New System.Collections.Generic.List(Of PaymtTemp)
        Dim where_cond As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PaymtTemp = New PaymtTemp
            l_PaymtTemp.ErrMsg = "Session Expired"
            PaymtTempList.Add(l_PaymtTemp)
            Return PaymtTempList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " auto_run_sequence ", sortExpression) & " ,pay_bat_tmp_id"

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp.ToUpper
            End If
        Next
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        If cbInActive = "N" Then
            where_cond = " (pb.auto_run_sun_flag = 'Y' OR pb.auto_run_mon_flag='Y' OR pb.auto_run_tue_flag = 'Y' OR pb.auto_run_wed_flag = 'Y' OR pb.auto_run_thu_flag = 'Y' OR pb.auto_run_fri_flag = 'Y' OR pb.auto_run_sat_flag = 'Y')  "
        Else
            where_cond = " (pb.auto_run_sun_flag = 'N' OR pb.auto_run_mon_flag='N' OR pb.auto_run_tue_flag = 'N' OR pb.auto_run_wed_flag = 'N' OR pb.auto_run_thu_flag = 'N' OR pb.auto_run_fri_flag = 'N' OR pb.auto_run_sat_flag = 'N')  "
        End If

        Try
            con.Open()

            query = " SELECT * FROM ( " & _
                                            " SELECT " & _
                                                        " q. * " & _
                                                        " , Count(*) OVER() PaymtTempCount" & _
                                                        " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                        " FROM ( " & _
                                                        " SELECT " & _
                                                             " pb.pay_bat_tmp_id " & _
                                                             " , pb.pay_bat_tmp_code      pay_bat_tmp_code " & _
                                                             " , pb.description           description " & _
                                                             " , pb.auto_run_sequence " & _
                                                             " , pb.auto_run_mon_flag " & _
                                                             " , pb.auto_run_tue_flag " & _
                                                             " , pb.auto_run_wed_flag " & _
                                                             " , pb.auto_run_thu_flag " & _
                                                             " , pb.auto_run_fri_flag " & _
                                                             " , pb.send_email_flag " & _
                                                             " , pb.recipient_type " & _
                                                             " , pb.print_method " & _
                                                             " , pbt.pay_bat_typ_code " & _
                                                             " , pbt.pay_bat_typ_id " & _
                                                        " FROM " & _
                                                             " payment_batch_templates		pb " & _
                                                             " JOIN payment_batch_types		pbt   ON (pbt.pay_bat_typ_id = pb.pay_bat_typ_id ) " & _
                                                        " WHERE " & where_cond & _
                                                        " ORDER BY " & _
                                                            " pb.auto_run_sequence " & _
                                        " ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                             " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daPaymtTemp.SelectCommand = cmd
            daPaymtTemp.Fill(dsPaymtTemp)

            For Each dr As DataRow In dsPaymtTemp.Tables(0).Rows
                l_PaymtTemp = New PaymtTemp
                l_PaymtTemp.pay_bat_tmp_id = dr("pay_bat_tmp_id").ToString
                l_PaymtTemp.pay_bat_tmp_code = dr("pay_bat_tmp_code").ToString
                l_PaymtTemp.description = dr("description").ToString
                l_PaymtTemp.auto_run_sequence = dr("auto_run_sequence").ToString
                l_PaymtTemp.auto_run_mon_flag = dr("auto_run_mon_flag").ToString
                l_PaymtTemp.auto_run_tue_flag = dr("auto_run_tue_flag").ToString
                l_PaymtTemp.auto_run_wed_flag = dr("auto_run_wed_flag").ToString
                l_PaymtTemp.auto_run_thu_flag = dr("auto_run_thu_flag").ToString
                l_PaymtTemp.auto_run_fri_flag = dr("auto_run_fri_flag").ToString
                l_PaymtTemp.send_email_flag = dr("send_email_flag").ToString
                l_PaymtTemp.recipient_type = dr("recipient_type").ToString
                l_PaymtTemp.print_method = dr("print_method").ToString
                l_PaymtTemp.pay_bat_typ_code = dr("pay_bat_typ_code").ToString
                l_PaymtTemp.pay_bat_typ_id = dr("pay_bat_typ_id").ToString
                l_PaymtTemp.PaymtTempCount = dr("PaymtTempCount").ToString
                l_PaymtTemp.ErrMsg = "SUCCESS"
                PaymtTempList.Add(l_PaymtTemp)
            Next

        Catch ex As Exception
            l_PaymtTemp = New PaymtTemp
            l_PaymtTemp.ErrMsg = ex.Message.Replace("""", "'")
            PaymtTempList.Add(l_PaymtTemp)
        Finally
            dsPaymtTemp.Clear()
            daPaymtTemp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PaymtTempList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPaymntBatch(ByVal PaymntBatchMode As String, ByVal pay_bat_tmp_id As String, ByVal template As String, ByVal description As String,
                                          ByVal seq As String, ByVal monFlag As String, ByVal tueFlag As String, ByVal wedFlag As String, ByVal thuFlag As String,
                                          ByVal friFlag As String, ByVal sendEmailFlag As String, ByVal recipientType As String, ByVal printMethod As String,
                                          ByVal batchType As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim Errmsg, l_PaymtTemp As New OracleParameter
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            query = " BEGIN " & _
                            " IF :P_MODE = 'INSERT' THEN " & _
                                    " INSERT INTO PAYMENT_BATCH_TEMPLATES " & _
                                                " ( " & _
                                                    " pay_bat_tmp_code " & _
                                                    " , description " & _
                                                    " , auto_run_sequence " & _
                                                    " , auto_run_mon_flag " & _
                                                    " , auto_run_tue_flag " & _
                                                    " , auto_run_wed_flag " & _
                                                    " , auto_run_thu_flag " & _
                                                    " , auto_run_fri_flag " & _
                                                    " , send_email_flag " & _
                                                    " , recipient_type " & _
                                                    " , print_method " & _
                                                    " , pay_bat_typ_id " & _
                                                " ) " & _
                                    " VALUES ( " & _
                                                    " :P_PAY_BAT_TMP_CODE " & _
                                                    " , :P_DESCRIPTION " & _
                                                    " , :P_AUTO_RUN_SEQUENCE " & _
                                                    " , :P_AUTO_RUN_MON_FLAG " & _
                                                    " , :P_AUTO_RUN_TUE_FLAG " & _
                                                    " , :P_AUTO_RUN_WED_FLAG " & _
                                                    " , :P_AUTO_RUN_THU_FLAG " & _
                                                    " , :P_AUTO_RUN_FRI_FLAG " & _
                                                    " , :P_SEND_EMAIL_FLAG " & _
                                                    " , :P_RECIPIENT_TYPE " & _
                                                    " , :P_PRINT_METHOD " & _
                                                    " , :P_PAY_BAT_TYP_ID " & _
                                        " ) " & _
                                            " RETURNING pay_bat_tmp_id INTO :P_PAY_BAT_TMP_ID ; " & _
                            " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                " UPDATE PAYMENT_BATCH_TEMPLATES " & _
                                  " SET " & _
                                    " pay_bat_tmp_code        = :P_PAY_BAT_TMP_CODE " & _
                                    " , description           = :P_DESCRIPTION " & _
                                    " , auto_run_sequence     = :P_AUTO_RUN_SEQUENCE " & _
                                    " , auto_run_mon_flag     = :P_AUTO_RUN_MON_FLAG " & _
                                    " , auto_run_tue_flag     = :P_AUTO_RUN_TUE_FLAG " & _
                                    " , auto_run_wed_flag     = :P_AUTO_RUN_WED_FLAG " & _
                                    " , auto_run_thu_flag     = :P_AUTO_RUN_THU_FLAG " & _
                                    " , auto_run_fri_flag     = :P_AUTO_RUN_FRI_FLAG " & _
                                    " , send_email_flag       = :P_SEND_EMAIL_FLAG " & _
                                    " , recipient_type        = :P_RECIPIENT_TYPE " & _
                                    " , print_method          = :P_PRINT_METHOD " & _
                                    " , pay_bat_typ_id        = :P_PAY_BAT_TYP_ID " & _
                                " WHERE " & _
                                    " pay_bat_tmp_id = :P_PAY_BAT_TMP_ID ; " & _
                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                            " DELETE FROM PAYMENT_BATCH_TEMPLATES WHERE pay_bat_tmp_id =:P_PAY_BAT_TMP_ID ; " & _
                         " END IF ; " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION " & _
                        " WHEN OTHERS THEN " & _
                        " :P_MESSAGE := 'PROBLEM IN PROCEDURE - ' || SQLERRM ; " & _
                    " ROLLBACK ; " & _
                    " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_PaymtTemp = New OracleParameter("P_PAY_BAT_TMP_ID", OracleType.Number, 10)
            l_PaymtTemp.Direction = ParameterDirection.InputOutput

            If pay_bat_tmp_id = "" Then
                l_PaymtTemp.Value = DBNull.Value
            Else
                l_PaymtTemp.Value = pay_bat_tmp_id
            End If

            cmd.Parameters.Add(l_PaymtTemp)
            cmd.Parameters.Add("P_PAY_BAT_TMP_CODE", OracleType.VarChar, 10).Value = IIf(template = "", DBNull.Value, template)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = IIf(description = "", DBNull.Value, description)
            cmd.Parameters.Add("P_AUTO_RUN_SEQUENCE", OracleType.Number, 3).Value = IIf(seq = "", DBNull.Value, seq)
            cmd.Parameters.Add("P_AUTO_RUN_MON_FLAG", OracleType.VarChar, 1).Value = monFlag
            cmd.Parameters.Add("P_AUTO_RUN_TUE_FLAG", OracleType.VarChar, 1).Value = tueFlag
            cmd.Parameters.Add("P_AUTO_RUN_WED_FLAG", OracleType.VarChar, 1).Value = wedFlag
            cmd.Parameters.Add("P_AUTO_RUN_THU_FLAG", OracleType.VarChar, 1).Value = thuFlag
            cmd.Parameters.Add("P_AUTO_RUN_FRI_FLAG", OracleType.VarChar, 1).Value = friFlag
            cmd.Parameters.Add("P_SEND_EMAIL_FLAG", OracleType.VarChar, 1).Value = sendEmailFlag
            cmd.Parameters.Add("P_RECIPIENT_TYPE", OracleType.VarChar, 10).Value = recipientType
            cmd.Parameters.Add("P_PRINT_METHOD", OracleType.VarChar, 10).Value = printMethod
            cmd.Parameters.Add("P_PAY_BAT_TYP_ID", OracleType.Number, 10).Value = IIf(batchType = "", DBNull.Value, batchType)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = PaymntBatchMode

            Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            Errmsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Errmsg)
            cmd.ExecuteNonQuery()
            Errmsg.Value = Errmsg.Value.ToString().Trim()
            If Errmsg.Value.ToString <> "SUCCESS" Then
                result = "ERROR|" + Errmsg.Value.ToString
            Else
                result = "SUCCESS|" + l_PaymtTemp.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBatchType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim combodata As New RadComboBoxData()
        Dim itemdata As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Session Expired"
            itemdata.Value = "0"
            result.Add(itemdata)
            combodata.Items = result.ToArray()
            Return combodata
        End If

        query = " SELECT " & _
                        " pay_bat_typ_id " & _
                        " ,pay_bat_typ_code " & _
                        " ,description " & _
                " FROM " & _
                        " payment_batch_types " & _
                " ORDER BY " & _
                        " pay_bat_typ_code "

        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daBatchTyp As New OracleDataAdapter(cmd)
        Dim dtBatchTyp As New DataTable()

        Try
            con.Open()
            daBatchTyp.Fill(dtBatchTyp)

            For Each dtRow As DataRow In dtBatchTyp.Rows
                itemdata = New RadComboBoxItemData()
                itemdata.Value = dtRow("pay_bat_typ_id").ToString()
                itemdata.Text = dtRow("pay_bat_typ_code").ToString()
                itemdata.Attributes("pay_bat_typ_code") = dtRow("pay_bat_typ_code").ToString()
                itemdata.Attributes("description") = dtRow("description").ToString()
                result.Add(itemdata)
            Next
            combodata.Items = result.ToArray()

        Catch ex As Exception
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Error"
            itemdata.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemdata.Value = "0"
            result.Add(itemdata)
            combodata.Items = result.ToArray()
        Finally
            dtBatchTyp.Dispose()
            daBatchTyp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPayBatchCriteria(ByVal pay_bat_tmp_id As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PaymtCriteria)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim l_filterExpression As String = ""
        Dim query As String = ""
        Dim filterExp As String
        Dim fromRecNo, toRecNo As Integer
        Dim PaymtCriteriaList As New System.Collections.Generic.List(Of PaymtCriteria)
        Dim daPaymtCriteria As New OracleDataAdapter
        Dim dsPaymtCriteria As New DataSet
        Dim l_PaymtCriteria As New PaymtCriteria

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PaymtCriteria = New PaymtCriteria
            l_PaymtCriteria.ErrMsg = "Session Expired"
            PaymtCriteriaList.Add(l_PaymtCriteria)
            Return PaymtCriteriaList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp.ToUpper
            End If
        Next

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " pay_bat_cri_id ", sortExpression & " ,pay_bat_cri_id")

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            query = " SELECT * FROM ( " & _
                                " SELECT " & _
                                            " q.* " & _
                                            " , Count(*) OVER() PaymtBatchCount " & _
                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " & _
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                        " FROM ( " & _
                                    " SELECT " & _
                                                     " pbc.pay_bat_cri_id           pay_bat_cri_id " & _
                                                     " , pbc.pay_bat_tmp_id         pay_bat_tmp_id " & _
                                                     " , ba.bnk_acc_id              bnk_acc_id " & _
                                                     " , ba.bnk_acc_code            bnk_acc_code " & _
                                                     " , g.grp_id                   grp_id " & _
                                                     " , g.grp_num                  grp_num " & _
                                                     " , ch.clm_hdr_id              clm_hdr_id " & _
                                                     " , ch.claim_ref               claim_ref " & _
                                                     " , pty_pro.fid_ssn            ProFidSSN " & _
                                                     " , pty_pro.pty_id             ProPtyID " & _
                                                     " , pty_emp.fid_ssn            EmpFidSSN " & _
                                                     " , pty_emp.pty_id             EmpPtyID " & _
                                                     " , rl.rep_loc_id              rep_loc_id " & _
                                                     " , rl.rep_loc_code            rep_loc_code " & _
                                                     " , cft.frm_typ_id             frm_typ_id " & _
                                                     " , cft.frm_typ_code           frm_typ_code " & _
                                    " FROM " & _
                                                " payment_batch_criteria                pbc " & _
                                                " LEFT JOIN  bank_accounts              ba       ON (ba.bnk_acc_id = pbc.bnk_acc_id) " & _
                                                " LEFT JOIN  groups                     g        ON (g.grp_id = pbc.grp_id) " & _
                                                " LEFT JOIN  claim_hdrs                 ch       ON (ch.clm_hdr_id = pbc.clm_hdr_id) " & _
                                                " LEFT JOIN  parties                    pty_pro  ON (pty_pro.pty_id = pbc.pty_id_provider) " & _
                                                " LEFT JOIN  parties                    pty_emp  ON (pty_emp.pty_id = pbc.pty_id_employee) " & _
                                                " LEFT JOIN  reporting_locations        rl       ON (rl.rep_loc_id = pbc.rep_loc_id) " & _
                                                " LEFT JOIN  claim_form_types           cft      ON (cft.frm_typ_id = pbc.frm_typ_id) " & _
                                    " WHERE " & _
                                             " pbc.pay_bat_tmp_id =" & pay_bat_tmp_id &
                            " ) q WHERE 1=1 " & l_filterExpression.ToUpper & _
                     " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            con.Open()
            cmd = New OracleCommand(query, con)
            daPaymtCriteria.SelectCommand = cmd
            daPaymtCriteria.Fill(dsPaymtCriteria)

            For Each drCriteria As DataRow In dsPaymtCriteria.Tables(0).Rows
                l_PaymtCriteria = New PaymtCriteria
                l_PaymtCriteria.pay_bat_cri_id = drCriteria("pay_bat_cri_id").ToString
                If drCriteria("pay_bat_tmp_id") Is DBNull.Value Then
                    l_PaymtCriteria.pay_bat_tmp_id = ""
                Else
                    l_PaymtCriteria.pay_bat_tmp_id = drCriteria("pay_bat_tmp_id").ToString
                End If

                If drCriteria("clm_hdr_id") Is DBNull.Value Then
                    l_PaymtCriteria.clm_hdr_id = ""
                Else
                    l_PaymtCriteria.clm_hdr_id = drCriteria("clm_hdr_id").ToString
                End If
                l_PaymtCriteria.claim_ref = drCriteria("claim_ref").ToString

                If drCriteria("grp_id") Is DBNull.Value Then
                    l_PaymtCriteria.grp_id = ""
                Else
                    l_PaymtCriteria.grp_id = drCriteria("grp_id").ToString
                End If
                l_PaymtCriteria.grp_num = drCriteria("grp_num").ToString

                If drCriteria("bnk_acc_id") Is DBNull.Value Then
                    l_PaymtCriteria.bnk_acc_id = ""
                Else
                    l_PaymtCriteria.bnk_acc_id = drCriteria("bnk_acc_id").ToString
                End If
                l_PaymtCriteria.bnk_acc_code = drCriteria("bnk_acc_code").ToString
                l_PaymtCriteria.ProFidSSN = drCriteria("ProFidSSN").ToString

                If drCriteria("ProPtyID") Is DBNull.Value Then
                    l_PaymtCriteria.ProPtyID = ""
                Else
                    l_PaymtCriteria.ProPtyID = drCriteria("ProPtyID").ToString
                End If
                l_PaymtCriteria.EmpFidSSN = drCriteria("EmpFidSSN").ToString

                If drCriteria("EmpPtyID") Is DBNull.Value Then
                    l_PaymtCriteria.EmpPtyID = ""
                Else
                    l_PaymtCriteria.EmpPtyID = drCriteria("EmpPtyID").ToString
                End If

                If drCriteria("frm_typ_id") Is DBNull.Value Then
                    l_PaymtCriteria.frm_typ_id = ""
                Else
                    l_PaymtCriteria.frm_typ_id = drCriteria("frm_typ_id").ToString
                End If
                l_PaymtCriteria.frm_typ_code = drCriteria("frm_typ_code").ToString

                If drCriteria("rep_loc_id") Is DBNull.Value Then
                    l_PaymtCriteria.rep_loc_id = ""
                Else
                    l_PaymtCriteria.rep_loc_id = drCriteria("rep_loc_id").ToString
                End If
                l_PaymtCriteria.rep_loc_code = drCriteria("rep_loc_code").ToString
                l_PaymtCriteria.PaymtBatchCount = drCriteria("PaymtBatchCount").ToString
                l_PaymtCriteria.ErrMsg = "SUCCESS"
                PaymtCriteriaList.Add(l_PaymtCriteria)
            Next

        Catch ex As Exception
            l_PaymtCriteria = New PaymtCriteria
            l_PaymtCriteria.ErrMsg = ex.Message.Replace("""", "'")
            PaymtCriteriaList.Add(l_PaymtCriteria)
        Finally
            dsPaymtCriteria.Clear()
            daPaymtCriteria.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PaymtCriteriaList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBankAccount(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim combodata As New RadComboBoxData()
        Dim itemdata As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Session Expired"
            itemdata.Value = "0"
            result.Add(itemdata)
            combodata.Items = result.ToArray()
            Return combodata
        End If

        query = " SELECT " & _
                    " bnk_acc_id " & _
                    " , bnk_acc_code " & _
                    " , description " & _
                    " , bnk_acc_num " & _
                " FROM " & _
                    " bank_accounts " & _
                " ORDER BY " & _
                    " bnk_acc_code "

        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daBankAcc As New OracleDataAdapter(cmd)
        Dim dtBankAcc As New DataTable()

        Try
            con.Open()
            daBankAcc.Fill(dtBankAcc)

            For Each dtRow As DataRow In dtBankAcc.Rows
                itemdata = New RadComboBoxItemData()
                itemdata.Value = dtRow("bnk_acc_id").ToString()
                itemdata.Text = dtRow("bnk_acc_code").ToString()
                itemdata.Attributes("bnk_acc_code") = dtRow("bnk_acc_code").ToString()
                itemdata.Attributes("description") = dtRow("description").ToString()
                itemdata.Attributes("bnk_acc_num") = dtRow("bnk_acc_num").ToString()
                result.Add(itemdata)
            Next
            combodata.Items = result.ToArray()

        Catch ex As Exception
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Error"
            itemdata.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemdata.Value = "0"
            result.Add(itemdata)
            combodata.Items = result.ToArray()
        Finally
            dtBankAcc.Dispose()
            daBankAcc.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFormType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim combodata As New RadComboBoxData()
        Dim itemdata As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Session Expired"
            itemdata.Value = "0"
            result.Add(itemdata)
            combodata.Items = result.ToArray()
            Return combodata
        End If

        query = " SELECT " & _
                    " frm_typ_id " & _
                    " , frm_typ_code " & _
                    " , description " & _
                " FROM " & _
                    " claim_form_types " & _
                " ORDER BY " & _
                    " frm_typ_code "


        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daFormTyp As New OracleDataAdapter(cmd)
        Dim dtFormTyp As New DataTable()

        Try
            con.Open()
            daFormTyp.Fill(dtFormTyp)

            For Each dtRow As DataRow In dtFormTyp.Rows
                itemdata = New RadComboBoxItemData()
                itemdata.Value = dtRow("frm_typ_id").ToString()
                itemdata.Text = dtRow("frm_typ_code").ToString()
                itemdata.Attributes("frm_typ_code") = dtRow("frm_typ_code").ToString()
                itemdata.Attributes("description") = dtRow("description").ToString()
                result.Add(itemdata)
            Next
            combodata.Items = result.ToArray()

        Catch ex As Exception
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Error"
            itemdata.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemdata.Value = "0"
            result.Add(itemdata)
            combodata.Items = result.ToArray()
        Finally
            dtFormTyp.Dispose()
            daFormTyp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetClaimDetails(ByVal claim_ref As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim ClaimQry As String
        Dim ClmHdrId As String = ""
        Dim whereCond As String
        Dim ErrMsg As String = ""
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        whereCond = String.Format(" AND ch.claim_ref = '{0}' ", claim_ref)

        Try
            con.Open()
            ClaimQry = "SELECT " & _
                               "  ch.clm_hdr_id " & _
                       "  FROM " & _
                               " claim_hdrs ch " & _
                               " JOIN claim_status cs ON (cs.clm_sta_id=ch.clm_sta_id) " & _
                      "  WHERE cs.clm_sta_code='PAY' " & _
                              " AND ch.complete_flag='N' " & _
                                 whereCond


            Dim cmd As New OracleCommand(ClaimQry, con)
            ClmHdrId = cmd.ExecuteScalar
            If ClmHdrId Is Nothing Then
                ErrMsg = "This is not a valid claim" + "|ERROR"
            Else
                ErrMsg = ClmHdrId + "|SUCCESS"
            End If

        Catch ex As Exception
            ErrMsg = ex.Message.ToString.Replace("""", "'") + "|ERROR"
        Finally
            con.Close()
        End Try

        Return ErrMsg
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetReportingLocation(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_connStr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query, whereCond, MatchStr As String
        MatchStr = context("matchStr")

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        whereCond = String.Format(" ( g.grp_num like '{0}%' OR g.name LIKE '{0}%' OR rl.rep_loc_code LIKE '{0}%' )", MatchStr.ToUpper)

        If context("rep_loc_id") <> "" Then
            whereCond = whereCond & " AND rl.rep_loc_id =" & context("rep_loc_id")
        End If

        If MatchStr <> "" Then
            query = "SELECT " & _
                                "  rl.rep_loc_code" & _
                                " , rl.rep_loc_id " & _
                                " , rl.description " & _
                                "  , g.grp_num " & _
                                "  , g.name " & _
                                "  , g.grp_id " & _
                        "  FROM " & _
                                " reporting_locations rl " & _
                                " JOIN groups g ON (g.grp_id=rl.grp_id) " & _
                       "  WHERE " & _
                               whereCond &
                        " ORDER BY " & _
                                " rl.rep_loc_code "

            Dim con As New OracleConnection
            Dim cmd As New OracleCommand(query, con)
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim daRepLoc As New OracleDataAdapter(cmd)
            Dim dtRepLoc As New DataTable()

            Try

                Dim item As New Generic.List(Of RadComboBoxItem)
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daRepLoc.Fill(dtRepLoc)

                If endOffset > dtRepLoc.Rows.Count Then
                    endOffset = dtRepLoc.Rows.Count
                End If

                If endOffset = dtRepLoc.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRepLoc.Rows(DataItem)("rep_loc_id").ToString()
                    itemData.Text = dtRepLoc.Rows(DataItem)("rep_loc_code").ToString()
                    itemData.Attributes("name") = dtRepLoc.Rows(DataItem)("name").ToString()
                    itemData.Attributes("grp_num") = dtRepLoc.Rows(DataItem)("grp_num").ToString()
                    itemData.Attributes("description") = dtRepLoc.Rows(DataItem)("description").ToString()
                    result.Add(itemData)
                Next

                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                itemData.Attributes("ErrMsg") = ex.Message.Replace("""", "'")
                comboData.Items = result.ToArray()
            Finally
                dtRepLoc.Dispose()
                daRepLoc.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEmployeeSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_connStr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query, whereCond, MatchStr As String
        MatchStr = context("matchStr")

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If MatchStr <> "" Then
            whereCond = String.Format(" AND p.fid_ssn LIKE '{0}%'", MatchStr.ToUpper)
        Else
            whereCond = ""
        End If

        If context("pty_id") <> "" Then
            If whereCond <> "" Then
                whereCond = whereCond & " AND p.pty_id =" & context("pty_id")
            Else
                whereCond = "p.pty_id =" & context("pty_id")
            End If

        End If

        If MatchStr <> "" Then
            query = "SELECT " & _
                                "  p.pty_id " & _
                                " ,p.fid_ssn " & _
                                " ,p.name " & _
                                " ,p.first_name " & _
                        "  FROM " & _
                                " parties p " & _
                      "  WHERE  " & _
                                " EXISTS ( " & _
                                           " SELECT " & _
                                                    " 1 " & _
                                           " FROM   " & _
                                                    " party_usages pu, party_types pt " & _
                                           " WHERE  " & _
                                                    " pu.pty_id = p.pty_id " & _
                                                    " AND pt.pty_typ_id=pu.pty_typ_id " & _
                                                    " AND pt.pty_typ_code='INS')" & _
                               " AND     " & _
                                         " EXISTS ( " & _
                                                    " SELECT " & _
                                                             "    1 " & _
                                                    " FROM   " & _
                                                             " group_insured gi " & _
                                                    " WHERE  " & _
                                                             "gi.pty_id = p.pty_id " & _
                                                        "  ) " & _
                                          whereCond &
                            " ORDER BY " & _
                                        " p.fid_ssn, p.name, p.first_name "

            Dim con As New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daEmpSSN As New OracleDataAdapter(cmd)
            Dim dtEmpSSN As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest

                daEmpSSN.Fill(dtEmpSSN)

                If endOffset > dtEmpSSN.Rows.Count Then
                    endOffset = dtEmpSSN.Rows.Count
                End If

                If endOffset = dtEmpSSN.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtEmpSSN.Rows(DataItem)("pty_id").ToString()
                    itemData.Text = dtEmpSSN.Rows(DataItem)("fid_ssn").ToString()
                    itemData.Attributes("Name") = dtEmpSSN.Rows(DataItem)("name").ToString()
                    itemData.Attributes("first_name") = dtEmpSSN.Rows(DataItem)("first_name").ToString()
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
                dtEmpSSN.Dispose()
                daEmpSSN.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetProviderSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim ProviderSSNQry As String
        Dim MatchStr As String
        Dim whereCond As String
        MatchStr = context("matchStr")

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        whereCond = String.Format(" AND p.fid_ssn LIKE '{0}%' ", MatchStr)
        If context("pty_id") <> "" Then
            whereCond = whereCond & " AND p.pty_id =" & context("pty_id")
        End If

        If MatchStr <> "" Then


            ProviderSSNQry = "  SELECT  " & _
                                        "  p.pty_id " & _
                                        " ,p.fid_ssn " & _
                                        " ,TO_CHAR(p.birth_date,'DD-MON-YYYY')           birth_date " & _
                                        " ,p.gender " & _
                                        " ,SUBSTR(pty_pkg.get_pty_name(p.pty_id), 1, 30)  name " & _
                                        " ,p.first_name " & _
                            "  FROM     " & _
                                        " parties p " & _
                            "  WHERE    " & _
                                        " EXISTS (  " & _
                                                    " SELECT " & _
                                                             " 1 " & _
                                                    " FROM   " & _
                                                             " party_usages pu, party_types pt " & _
                                                    " WHERE  " & _
                                                             " pu.pty_id = p.pty_id " & _
                                                             " AND pt.pty_typ_id=pu.pty_typ_id " & _
                                                             " AND pt.pty_typ_code='PRO')" & _
                                                                whereCond &
                            "  ORDER BY " & _
                                        " p.fid_ssn, p.birth_date "
            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(ProviderSSNQry, con)
            Dim daProvider As New OracleDataAdapter(cmd)
            Dim dtProvider As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()

                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daProvider.Fill(dtProvider)

                If endOffset > dtProvider.Rows.Count Then
                    endOffset = dtProvider.Rows.Count
                End If

                If endOffset = dtProvider.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtProvider.Rows(DataItem)("pty_id").ToString()
                    itemData.Text = dtProvider.Rows(DataItem)("fid_ssn").ToString()
                    itemData.Attributes("birth_date") = dtProvider.Rows(DataItem)("birth_date").ToString()
                    itemData.Attributes("gender") = dtProvider.Rows(DataItem)("gender").ToString()
                    itemData.Attributes("Name") = dtProvider.Rows(DataItem)("name").ToString()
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
                dtProvider.Dispose()
                daProvider.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPayCriteriaSave(ByVal PaymntCriteriaMode As String, ByVal pay_bat_tmp_id As String, ByVal pay_bat_cri_id As String,
                                              ByVal BankAcc As String, ByVal GrpID As String, ByVal ProvSSN As String, ByVal FormTyp As String, ByVal EmpSSN As String,
                                              ByVal RepLoc As String, ByVal ClmHdrId As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim Errmsg, l_PaymtCriteria As New OracleParameter
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            query = " BEGIN " & _
                        " IF :P_MODE = 'INSERT' THEN " & _
                            " INSERT INTO PAYMENT_BATCH_CRITERIA " & _
                                " ( " & _
                                    " pay_bat_tmp_id " & _
                                    " , bnk_acc_id " & _
                                    " , grp_id " & _
                                    " , clm_hdr_id " & _
                                    " , pty_id_provider " & _
                                    " , pty_id_employee " & _
                                    " , rep_loc_id " & _
                                    " , frm_typ_id " & _
                                 " ) " & _
                        " VALUES ( " & _
                                    " :P_PAY_BAT_TMP_ID " & _
                                    " , :P_BNK_ACC_ID " & _
                                    " , :P_GRP_ID " & _
                                    " , :P_CLM_HDR_ID " & _
                                    " , :P_PTY_ID_PROVIDER " & _
                                    " , :P_PTY_ID_EMPLOYEE" & _
                                    " , :P_REP_LOC_ID " & _
                                    " , :P_FRM_TYP_ID " & _
                               " ) " & _
                                    " RETURNING  pay_bat_cri_id INTO :P_PAY_BAT_CRI_ID ; " & _
                    " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                " UPDATE PAYMENT_BATCH_CRITERIA " & _
                                  " SET " & _
                                    " pay_bat_cri_id   = :P_PAY_BAT_CRI_ID " & _
                                    " , pay_bat_tmp_id  = :P_PAY_BAT_TMP_ID " & _
                                    " , bnk_acc_id      = :P_BNK_ACC_ID " & _
                                    " , grp_id          = :P_GRP_ID " & _
                                    " , clm_hdr_id      = :P_CLM_HDR_ID " & _
                                    " , pty_id_provider  = :P_PTY_ID_PROVIDER " & _
                                    " , pty_id_employee  = :P_PTY_ID_EMPLOYEE " & _
                                    " , rep_loc_id      = :P_REP_LOC_ID " & _
                                    " , frm_typ_id      = :P_FRM_TYP_ID " & _
                                " WHERE " & _
                                    " pay_bat_cri_id = :P_PAY_BAT_CRI_ID ; " & _
                    " ELSIF :P_MODE = 'DELETE' THEN " & _
                               " DELETE FROM PAYMENT_BATCH_CRITERIA WHERE pay_bat_cri_id = :P_PAY_BAT_CRI_ID ; " & _
                             " END IF ; " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION " & _
                        " WHEN OTHERS THEN " & _
                        " :P_MESSAGE := 'PROBLEM IN PROCEDURE - ' || SQLERRM ; " & _
                    " ROLLBACK ; " & _
                    " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_PaymtCriteria = New OracleParameter("P_PAY_BAT_CRI_ID", OracleType.Number, 10)
            l_PaymtCriteria.Direction = ParameterDirection.InputOutput

            If pay_bat_cri_id = "" Then
                l_PaymtCriteria.Value = DBNull.Value
            Else
                l_PaymtCriteria.Value = pay_bat_cri_id
            End If

            cmd.Parameters.Add(l_PaymtCriteria)
            cmd.Parameters.Add("P_PAY_BAT_TMP_ID", OracleType.Number, 10).Value = IIf(pay_bat_tmp_id <> "", pay_bat_tmp_id, DBNull.Value)
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number, 10).Value = IIf(BankAcc <> "", BankAcc, DBNull.Value)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(GrpID <> "", GrpID, DBNull.Value)
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = IIf(ClmHdrId <> "", ClmHdrId, DBNull.Value)
            cmd.Parameters.Add("P_PTY_ID_PROVIDER", OracleType.Number, 10).Value = IIf(ProvSSN <> "", ProvSSN, DBNull.Value)
            cmd.Parameters.Add("P_PTY_ID_EMPLOYEE", OracleType.Number, 10).Value = IIf(EmpSSN <> "", EmpSSN, DBNull.Value)
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = IIf(RepLoc <> "", RepLoc, DBNull.Value)
            cmd.Parameters.Add("P_FRM_TYP_ID", OracleType.Number, 10).Value = IIf(FormTyp <> "", FormTyp, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = PaymntCriteriaMode

            Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            Errmsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Errmsg)
            cmd.ExecuteNonQuery()
            Errmsg.Value = Errmsg.Value.ToString().Trim()
            If Errmsg.Value.ToString <> "SUCCESS" Then
                result = "ERROR|" + Errmsg.Value.ToString
            Else
                result = "SUCCESS|" + l_PaymtCriteria.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetSearch(ByVal Column As String, ByVal Value As String, ByVal cbInActive As String) As System.Collections.Generic.IList(Of SearchColumnValue)
        Dim daSearch As New OracleDataAdapter
        Dim dsSearch As New DataSet()
        Dim SearchColumnValue As New System.Collections.Generic.List(Of SearchColumnValue)
        Dim l_SearchColumnValue As New SearchColumnValue
        Dim l_where As String = ""
        Dim l_contxtvalue As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim SearchQry As String = ""
        Dim l_activeTemplate As String = ""
        Dim ErrMsg As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_SearchColumnValue = New SearchColumnValue
            l_SearchColumnValue.ErrMsg = "Session Expired"
            SearchColumnValue.Add(l_SearchColumnValue)
            Return SearchColumnValue
        End If

        con.Open()
        If Column = "BANK_ACCT" Then
            Try
                SearchQry = String.Format("SELECT bnk_acc_id FROM bank_accounts WHERE bnk_acc_code='" & LTrim(RTrim(Value.ToUpper)) & "'")
                cmd = New OracleCommand(SearchQry, con)

                l_contxtvalue = cmd.ExecuteScalar.ToString

                If l_contxtvalue <> "" Then
                    l_where = " pbc.bnk_acc_id = " & l_contxtvalue
                Else
                    l_SearchColumnValue.ErrMsg = "Incorrect bank account. Please retry"
                    SearchColumnValue.Add(l_SearchColumnValue)
                    Return SearchColumnValue
                    Exit Function
                End If
            Catch ex As Exception
                l_SearchColumnValue = New SearchColumnValue
                l_SearchColumnValue.ErrMsg = "Incorrect bank account. Please retry"
                SearchColumnValue.Add(l_SearchColumnValue)
                Return SearchColumnValue

            Finally
                con.Close()
                cmd.Dispose()
            End Try

        ElseIf Column = "GRP_NUM" Then
            Try
                SearchQry = "SELECT grp_id FROM groups WHERE grp_num ='" & LTrim(RTrim(Value.ToUpper)) & "'"
                cmd = New OracleCommand(SearchQry, con)

                l_contxtvalue = cmd.ExecuteScalar.ToString
                If l_contxtvalue <> "" Then
                    l_where = " pbc.grp_id = " & l_contxtvalue
                Else
                    l_SearchColumnValue.ErrMsg = "Incorrect Group number.  Please retry"
                    SearchColumnValue.Add(l_SearchColumnValue)
                    Return SearchColumnValue
                    Exit Function
                End If
            Catch ex As Exception
                l_SearchColumnValue = New SearchColumnValue
                l_SearchColumnValue.ErrMsg = "Incorrect Group number.  Please retry"
                SearchColumnValue.Add(l_SearchColumnValue)
                Return SearchColumnValue
                Exit Function
            Finally
                con.Close()
                cmd.Dispose()
            End Try

        ElseIf Column = "PROV_TIN" Then
            Try
                SearchQry = "SELECT COUNT(*) FROM parties WHERE fid_ssn ='" & LTrim(RTrim(Value)) & "'"
                cmd = New OracleCommand(SearchQry, con)

                l_contxtvalue = cmd.ExecuteScalar
                If l_contxtvalue = 0 Then
                    l_SearchColumnValue.ErrMsg = "Incorrect provider TIN. Please retry"
                    SearchColumnValue.Add(l_SearchColumnValue)
                    Return SearchColumnValue
                    Exit Function
                Else
                    l_where = " pbc.pty_id_provider IN (SELECT pty_id FROM parties WHERE fid_ssn = '" & LTrim(RTrim(Value)) & "')"
                End If

            Catch ex As Exception

                l_SearchColumnValue = New SearchColumnValue
                l_SearchColumnValue.ErrMsg = "Incorrect provider TIN. Please retry"
                SearchColumnValue.Add(l_SearchColumnValue)
                Return SearchColumnValue
                Exit Function
            Finally
                con.Close()
                cmd.Dispose()
            End Try

        ElseIf Column = "FORM_TYPE" Then
            Try
                SearchQry = "SELECT frm_typ_id FROM claim_form_types WHERE frm_typ_code = '" & LTrim(RTrim(Value.ToUpper)) & "'"
                cmd = New OracleCommand(SearchQry, con)

                l_contxtvalue = cmd.ExecuteScalar
                If l_contxtvalue <> "" Then
                    l_where = " pbc.frm_typ_id = " & l_contxtvalue
                Else
                    l_SearchColumnValue.ErrMsg = "Incorrect Form type. Please retry"
                    SearchColumnValue.Add(l_SearchColumnValue)
                    Return SearchColumnValue
                    Exit Function
                End If

            Catch ex As Exception
                l_SearchColumnValue = New SearchColumnValue
                l_SearchColumnValue.ErrMsg = "Incorrect Form type. Please retry"
                SearchColumnValue.Add(l_SearchColumnValue)
                Return SearchColumnValue
                Exit Function
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If

        If cbInActive = False Then
            l_activeTemplate = " (pbt.auto_run_sun_flag = 'Y' OR pbt.auto_run_mon_flag='Y' OR pbt.auto_run_tue_flag = 'Y' OR pbt.auto_run_wed_flag = 'Y' OR pbt.auto_run_thu_flag = 'Y' OR pbt.auto_run_fri_flag = 'Y' OR pbt.auto_run_sat_flag = 'Y')  "

        End If

        If l_activeTemplate <> "" Then
            l_where = " AND " & l_where
        End If

        Try
            con.Open()
            Dim SearchcompletQry As String = "SELECT " & _
                                                    " pbt.pay_bat_tmp_id " & _
                                                    " , pbt.pay_bat_tmp_code " & _
                                                    " , pbt.description " & _
                                             " FROM " & _
                                                    " payment_batch_templates pbt " & _
                                                    " JOIN payment_batch_criteria pbc  ON ( pbc.pay_bat_tmp_id = pbt.pay_bat_tmp_id) " & _
                                            " WHERE " & _
                                                        l_activeTemplate &
                                                        l_where

            cmd = New OracleCommand(SearchcompletQry, con)
            daSearch.SelectCommand = cmd
            daSearch.Fill(dsSearch)

            For Each drSearch As DataRow In dsSearch.Tables(0).Rows
                l_SearchColumnValue = New SearchColumnValue
                l_SearchColumnValue.pay_bat_tmp_id = drSearch("pay_bat_tmp_id").ToString
                l_SearchColumnValue.pay_bat_tmp_code = drSearch("pay_bat_tmp_code").ToString
                l_SearchColumnValue.description = drSearch("description").ToString
                l_SearchColumnValue.ErrMsg = "SUCCESS"
                SearchColumnValue.Add(l_SearchColumnValue)
            Next
        Catch ex As Exception
            l_SearchColumnValue = New SearchColumnValue
            l_SearchColumnValue.ErrMsg = ex.Message.ToString.Replace("""", "'")
            SearchColumnValue.Add(l_SearchColumnValue)

        Finally
            dsSearch.Clear()
            daSearch.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return SearchColumnValue
    End Function

    Public Class SearchColumnValue
        Private _pay_bat_tmp_id As String
        Private _pay_bat_tmp_code As String
        Private _description As String
        Private _ErrMsg As String

        Public Property pay_bat_tmp_id() As String
            Get
                Return Me._pay_bat_tmp_id
            End Get
            Set(ByVal value As String)
                If Me._pay_bat_tmp_id <> value Then
                    Me._pay_bat_tmp_id = value
                End If
            End Set
        End Property

        Public Property pay_bat_tmp_code() As String
            Get
                Return Me._pay_bat_tmp_code
            End Get
            Set(ByVal value As String)
                If Me._pay_bat_tmp_code <> value Then
                    Me._pay_bat_tmp_code = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class PaymtTemp
        Private _pay_bat_tmp_id As String
        Private _pay_bat_tmp_code As String
        Private _description As String
        Private _auto_run_sequence As String
        Private _auto_run_mon_flag As String
        Private _auto_run_tue_flag As String
        Private _auto_run_wed_flag As String
        Private _auto_run_thu_flag As String
        Private _auto_run_fri_flag As String
        Private _send_email_flag As String
        Private _recipient_type As String
        Private _print_method As String
        Private _pay_bat_typ_code As String
        Private _pay_bat_typ_id As String
        Private _PaymtTempCount As String
        Private _ErrMsg As String

        Public Property pay_bat_tmp_id() As String
            Get
                Return Me._pay_bat_tmp_id
            End Get
            Set(ByVal value As String)
                If Me._pay_bat_tmp_id <> value Then
                    Me._pay_bat_tmp_id = value
                End If
            End Set
        End Property

        Public Property pay_bat_tmp_code() As String
            Get
                Return Me._pay_bat_tmp_code
            End Get
            Set(ByVal value As String)
                If Me._pay_bat_tmp_code <> value Then
                    Me._pay_bat_tmp_code = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property auto_run_sequence() As String
            Get
                Return Me._auto_run_sequence
            End Get
            Set(ByVal value As String)
                If Me._auto_run_sequence <> value Then
                    Me._auto_run_sequence = value
                End If
            End Set
        End Property

        Public Property auto_run_mon_flag() As String
            Get
                Return Me._auto_run_mon_flag
            End Get
            Set(ByVal value As String)
                If Me._auto_run_mon_flag <> value Then
                    Me._auto_run_mon_flag = value
                End If
            End Set
        End Property

        Public Property auto_run_tue_flag() As String
            Get
                Return Me._auto_run_tue_flag
            End Get
            Set(ByVal value As String)
                If Me._auto_run_tue_flag <> value Then
                    Me._auto_run_tue_flag = value
                End If
            End Set
        End Property

        Public Property auto_run_wed_flag() As String
            Get
                Return Me._auto_run_wed_flag
            End Get
            Set(ByVal value As String)
                If Me._auto_run_wed_flag <> value Then
                    Me._auto_run_wed_flag = value
                End If
            End Set
        End Property

        Public Property auto_run_thu_flag() As String
            Get
                Return Me._auto_run_thu_flag
            End Get
            Set(ByVal value As String)
                If Me._auto_run_thu_flag <> value Then
                    Me._auto_run_thu_flag = value
                End If
            End Set
        End Property

        Public Property auto_run_fri_flag() As String
            Get
                Return Me._auto_run_fri_flag
            End Get
            Set(ByVal value As String)
                If Me._auto_run_fri_flag <> value Then
                    Me._auto_run_fri_flag = value
                End If
            End Set
        End Property

        Public Property send_email_flag() As String
            Get
                Return Me._send_email_flag
            End Get
            Set(ByVal value As String)
                If Me._send_email_flag <> value Then
                    Me._send_email_flag = value
                End If
            End Set
        End Property

        Public Property recipient_type() As String
            Get
                Return Me._recipient_type
            End Get
            Set(ByVal value As String)
                If Me._recipient_type <> value Then
                    Me._recipient_type = value
                End If
            End Set
        End Property

        Public Property print_method() As String
            Get
                Return Me._print_method
            End Get
            Set(ByVal value As String)
                If Me._print_method <> value Then
                    Me._print_method = value
                End If
            End Set
        End Property

        Public Property pay_bat_typ_code() As String
            Get
                Return Me._pay_bat_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pay_bat_typ_code <> value Then
                    Me._pay_bat_typ_code = value
                End If
            End Set
        End Property

        Public Property pay_bat_typ_id() As String
            Get
                Return Me._pay_bat_typ_id
            End Get
            Set(ByVal value As String)
                If Me._pay_bat_typ_id <> value Then
                    Me._pay_bat_typ_id = value
                End If
            End Set
        End Property

        Public Property PaymtTempCount() As String
            Get
                Return Me._PaymtTempCount
            End Get
            Set(ByVal value As String)
                If Me._PaymtTempCount <> value Then
                    Me._PaymtTempCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class PaymtCriteria
        Private _pay_bat_cri_id As String
        Private _pay_bat_tmp_id As String
        Private _clm_hdr_id As String
        Private _claim_ref As String
        Private _grp_id As String
        Private _grp_num As String
        Private _bnk_acc_id As String
        Private _bnk_acc_code As String
        Private _ProFidSSN As String
        Private _ProPtyID As String
        Private _EmpFidSSN As String
        Private _EmpPtyID As String
        Private _frm_typ_id As String
        Private _frm_typ_code As String
        Private _rep_loc_id As String
        Private _rep_loc_code As String
        Private _PaymtBatchCount As String
        Private _ErrMsg As String

        Public Property pay_bat_cri_id() As String
            Get
                Return Me._pay_bat_cri_id
            End Get
            Set(ByVal value As String)
                If Me._pay_bat_cri_id <> value Then
                    Me._pay_bat_cri_id = value
                End If
            End Set
        End Property

        Public Property pay_bat_tmp_id() As String
            Get
                Return Me._pay_bat_tmp_id
            End Get
            Set(ByVal value As String)
                If Me._pay_bat_tmp_id <> value Then
                    Me._pay_bat_tmp_id = value
                End If
            End Set
        End Property

        Public Property clm_hdr_id() As String
            Get
                Return Me._clm_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._clm_hdr_id <> value Then
                    Me._clm_hdr_id = value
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

        Public Property grp_id() As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property grp_num() As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property bnk_acc_id() As String
            Get
                Return Me._bnk_acc_id
            End Get
            Set(ByVal value As String)
                If Me._bnk_acc_id <> value Then
                    Me._bnk_acc_id = value
                End If
            End Set
        End Property

        Public Property bnk_acc_code() As String
            Get
                Return Me._bnk_acc_code
            End Get
            Set(ByVal value As String)
                If Me._bnk_acc_code <> value Then
                    Me._bnk_acc_code = value
                End If
            End Set
        End Property

        Public Property ProFidSSN() As String
            Get
                Return Me._ProFidSSN
            End Get
            Set(ByVal value As String)
                If Me._ProFidSSN <> value Then
                    Me._ProFidSSN = value
                End If
            End Set
        End Property

        Public Property ProPtyID() As String
            Get
                Return Me._ProPtyID
            End Get
            Set(ByVal value As String)
                If Me._ProPtyID <> value Then
                    Me._ProPtyID = value
                End If
            End Set
        End Property

        Public Property EmpFidSSN() As String
            Get
                Return Me._EmpFidSSN
            End Get
            Set(ByVal value As String)
                If Me._EmpFidSSN <> value Then
                    Me._EmpFidSSN = value
                End If
            End Set
        End Property

        Public Property EmpPtyID() As String
            Get
                Return Me._EmpPtyID
            End Get
            Set(ByVal value As String)
                If Me._EmpPtyID <> value Then
                    Me._EmpPtyID = value
                End If
            End Set
        End Property

        Public Property frm_typ_id() As String
            Get
                Return Me._frm_typ_id
            End Get
            Set(ByVal value As String)
                If Me._frm_typ_id <> value Then
                    Me._frm_typ_id = value
                End If
            End Set
        End Property

        Public Property frm_typ_code() As String
            Get
                Return Me._frm_typ_code
            End Get
            Set(ByVal value As String)
                If Me._frm_typ_code <> value Then
                    Me._frm_typ_code = value
                End If
            End Set
        End Property

        Public Property rep_loc_id() As String
            Get
                Return Me._rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
                End If
            End Set
        End Property

        Public Property rep_loc_code() As String
            Get
                Return Me._rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
                End If
            End Set
        End Property

        Public Property PaymtBatchCount() As String
            Get
                Return Me._PaymtBatchCount
            End Get
            Set(ByVal value As String)
                If Me._PaymtBatchCount <> value Then
                    Me._PaymtBatchCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

    End Class

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
