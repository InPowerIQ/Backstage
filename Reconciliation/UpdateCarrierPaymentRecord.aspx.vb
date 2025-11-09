'========================================================================
' Purpose : To Update Carrier Payment Record.
''=======================================================================
''=======================================================================
'    Who                      When           What
''--------                  -------        ----------------------
''  Ramsekar.K              21-Dec-15      Initial
''
''  Ramsekar.K              12-Sep-16      Revisit Page.
''
''  Vijaya Vaishnavi J M    13-Mar-17      Changing EntityDataSource into Client Function and implemented BatchEdit
''
''  Vijaya Vaishnavi J M    31-Mar-17      Removed Hidden Column
''
''  Madan                   30-Mar-2020    Data type changed from varchar to char - Cloud Migration
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.IO
Imports System.Web
Imports System.Collections.Generic
Imports System.Data


Partial Class Reconciliation_UpdateCarrierPaymentRecord
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPaymentRec(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal filterExpressionSQL As String, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of UpdPaymentRecord)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daUpCarrPayRec As New OracleDataAdapter
        Dim dsUpCarrPayRec As New DataSet
        Dim l_sortExpression As String
        Dim Query, filterExpression As String
        Dim UpCarrPayRecList As New System.Collections.Generic.List(Of UpdPaymentRecord)
        Dim l_updPaymentRecord As New UpdPaymentRecord
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_updPaymentRecord = New UpdPaymentRecord
            l_updPaymentRecord.ErrMsg = "Session Expired"
            UpCarrPayRecList.Add(l_updPaymentRecord)
            Return UpCarrPayRecList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & " ,car_pay_id "
        Else
            l_sortExpression = " ORDER BY grp_num,car_pay_id "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "eff_date" Or expression.FieldName = "term_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpression = wsBackStage.GetFilterExpression(expression)
            If filterExpression <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpression.ToUpper
                Else
                    l_filterExpression = " AND " + filterExpression
                End If
            End If

            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, " chk_drawn_from ", "UPPER(chk_drawn_from) ")
            End If
        Next


        Try
            Query = " SELECT * FROM ( " & _
                                    " SELECT " & _
                                                    " q.* " & _
                                                    " , Count(*) OVER() UpdCarrPayRecCnt" & _
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                    " FROM ( " & _
                                                " SELECT " & _
                                                     " g.grp_num				        grp_num " & _
                                                     " , g.name				            grp_name " & _
                                                     " , p.pty_num			            pty_num " & _
                                                     " , interAcc.gl_account			gl_account " & _
                                                     " , bankAcc.bnk_acc_code		    bnk_acc_code " & _
                                                     " , cpr.car_pay_id                 car_pay_id" & _
                                                     " , cpr.EFFECTIVE_DATE		        eff_date " & _
                                                     " , cpr.TERMINATION_DATE		    term_date " & _
                                                     " , cpr.PAYABLE_AMT_TYPE		    pay_amt_type " & _
                                                     " , cpr.PAYMENT_PROCESS_TYPE	    pay_process_type " & _
                                                     " , cpr.PAYMENT_SCHEDULE_DAY	    pay_sch_day " & _
                                                     " , cpr.CHECK_DRAWN_FROM		    chk_drawn_from " & _
                                                     " , cpr.AUDIT_COMPLETED_FLAG	    audit_flag " & _
                                                " FROM " & _
                                                     " CARRIER_PREMIUM_PAYMENTS	    cpr " & _
                                                     " JOIN groups			        g 	        ON (g.grp_id = cpr.grp_id) " & _
                                                     " JOIN parties 			    p 	        ON (p.pty_id = cpr.carrier_pty_id) " & _
                                                     " JOIN INTERFACE_ACCOUNTS 		interAcc	ON(interAcc.int_acc_id = cpr.int_acc_id) " & _
                                                     " JOIN BANK_ACCOUNTS 		    bankAcc	    ON (bankAcc.bnk_acc_id = cpr.bnk_acc_id) " & _
                                                " ORDER BY " & _
                                                     " g.grp_num " & _
                                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper & _
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(Query, con)
            daUpCarrPayRec.SelectCommand = cmd
            daUpCarrPayRec.Fill(dsUpCarrPayRec)

            For Each drUpCarrPayRec As DataRow In dsUpCarrPayRec.Tables(0).Rows
                l_updPaymentRecord = New UpdPaymentRecord
                l_updPaymentRecord.grp_num = drUpCarrPayRec("grp_num").ToString
                l_updPaymentRecord.grp_name = drUpCarrPayRec("grp_name").ToString
                l_updPaymentRecord.pty_num = drUpCarrPayRec("pty_num").ToString
                l_updPaymentRecord.gl_account = drUpCarrPayRec("gl_account").ToString
                l_updPaymentRecord.bnk_acc_code = drUpCarrPayRec("bnk_acc_code").ToString
                l_updPaymentRecord.car_pay_id = drUpCarrPayRec("car_pay_id").ToString
                If drUpCarrPayRec("eff_date").ToString <> "" Then
                    l_updPaymentRecord.eff_date = Format(drUpCarrPayRec("eff_date"), "MM-dd-yyyy").ToString
                End If

                If drUpCarrPayRec("term_date").ToString <> "" Then
                    l_updPaymentRecord.term_date = Format(drUpCarrPayRec("term_date"), "MM-dd-yyyy").ToString
                End If
                
                l_updPaymentRecord.pay_amt_type = drUpCarrPayRec("pay_amt_type").ToString
                l_updPaymentRecord.pay_process_type = drUpCarrPayRec("pay_process_type").ToString
                l_updPaymentRecord.pay_sch_day = drUpCarrPayRec("pay_sch_day").ToString
                l_updPaymentRecord.chk_drawn_from = drUpCarrPayRec("chk_drawn_from").ToString
                l_updPaymentRecord.audit_flag = drUpCarrPayRec("audit_flag").ToString
                l_updPaymentRecord.ErrMsg = "SUCCESS"
                l_updPaymentRecord.RowCount = drUpCarrPayRec("UpdCarrPayRecCnt").ToString
                UpCarrPayRecList.Add(l_updPaymentRecord)
            Next
        Catch ex As Exception
            l_updPaymentRecord = New UpdPaymentRecord
            l_updPaymentRecord.ErrMsg = ex.Message.ToString.Replace("""", "'")
            UpCarrPayRecList.Add(l_updPaymentRecord)
        Finally
            dsUpCarrPayRec.Clear()
            daUpCarrPayRec.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return UpCarrPayRecList
    End Function

    Public Class UpdPaymentRecord
        Private _grp_num As String
        Private _grp_name As String
        Private _pty_num As String
        Private _gl_account As String
        Private _bnk_acc_code As String
        Private _car_pay_id As String
        Private _eff_date As String
        Private _term_date As String
        Private _pay_amt_type As String
        Private _pay_process_type As String
        Private _pay_sch_day As String
        Private _chk_drawn_from As String
        Private _audit_flag As String
        Private _ErrMsg As String
        Private _RowCount As String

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

        Public Property grp_name() As String
            Get
                Return Me._grp_name
            End Get
            Set(ByVal value As String)
                If Me._grp_name <> value Then
                    Me._grp_name = value
                End If
            End Set
        End Property

        Public Property pty_num() As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
                End If
            End Set
        End Property

        Public Property gl_account() As String
            Get
                Return Me._gl_account
            End Get
            Set(ByVal value As String)
                If Me._gl_account <> value Then
                    Me._gl_account = value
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

        Public Property car_pay_id() As String
            Get
                Return Me._car_pay_id
            End Get
            Set(ByVal value As String)
                If Me._car_pay_id <> value Then
                    Me._car_pay_id = value
                End If
            End Set
        End Property

        Public Property eff_date() As String
            Get
                Return Me._eff_date
            End Get
            Set(ByVal value As String)
                If Me._eff_date <> value Then
                    Me._eff_date = value
                End If
            End Set
        End Property

        Public Property term_date() As String
            Get
                Return Me._term_date
            End Get
            Set(ByVal value As String)
                If Me._term_date <> value Then
                    Me._term_date = value
                End If
            End Set
        End Property

        Public Property pay_amt_type() As String
            Get
                Return Me._pay_amt_type
            End Get
            Set(ByVal value As String)
                If Me._pay_amt_type <> value Then
                    Me._pay_amt_type = value
                End If
            End Set
        End Property

        Public Property pay_process_type() As String
            Get
                Return Me._pay_process_type
            End Get
            Set(ByVal value As String)
                If Me._pay_process_type <> value Then
                    Me._pay_process_type = value
                End If
            End Set
        End Property

        Public Property pay_sch_day() As String
            Get
                Return Me._pay_sch_day
            End Get
            Set(ByVal value As String)
                If Me._pay_sch_day <> value Then
                    Me._pay_sch_day = value
                End If
            End Set
        End Property

        Public Property chk_drawn_from() As String
            Get
                Return Me._chk_drawn_from
            End Get
            Set(ByVal value As String)
                If Me._chk_drawn_from <> value Then
                    Me._chk_drawn_from = value
                End If
            End Set
        End Property

        Public Property audit_flag() As String
            Get
                Return Me._audit_flag
            End Get
            Set(ByVal value As String)
                If Me._audit_flag <> value Then
                    Me._audit_flag = value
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

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function UpdCarrPayRec(ByVal CarrPayXML As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection(l_constr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If

        Try
            con.Open()
            Dim Query As String = " DECLARE " & _
                                        " l_clob	CLOB ; " & _
                                        " BEGIN " & _
                                            " DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ;	" & _
                                            " l_clob := :P_CARR_PAY_REC_XML ; " & _
                                            " FOR carr_pay_rec IN " & _
                                                " ( " & _
                                                      " SELECT " & _
                                                            " TRIM(EXTRACTVALUE(VALUE(X), '/UPD_CARR_PAY_REC/CAR_PAY_ID'))	            car_pay_id " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/UPD_CARR_PAY_REC/AUDIT_COMPLETED_FLAG'))  audit_completed_flag " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),   '/UPD_CARR_PAY_REC/TERMINATION_DATE' ))	termination_date " & _
                                                      " FROM " & _
                                                            " TABLE(XMLSEQUENCE(XMLTYPE(l_clob).extract('/CARR_PAY_REC/UPD_CARR_PAY_REC'))) X " & _
                                                " ) " & _
                                            " LOOP " & _
                                                    " UPDATE " & _
                                                        " carrier_premium_payments " & _
                                                    " SET " & _
                                                        " audit_completed_flag  = carr_pay_rec.audit_completed_flag " & _
                                                        " , termination_date    = carr_pay_rec.termination_date " & _
                                                    " WHERE " & _
                                                        " car_pay_id = carr_pay_rec.car_pay_id ; " & _
                                            " END LOOP ; " & _
                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                                            " EXCEPTION " & _
                                                    " WHEN OTHERS THEN " & _
                                                    " :P_MESSAGE := 'ERR IN CARR_PAY_REC ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                    " END ; "
            cmd = New OracleCommand(Query, con)
            cmd.Parameters.Add("P_CARR_PAY_REC_XML", OracleType.Clob).Value = CarrPayXML
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.InputOutput
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
