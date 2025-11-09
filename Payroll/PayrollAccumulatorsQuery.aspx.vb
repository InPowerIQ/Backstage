

'========================================================================
' Purpose : To Payroll Model in the Payroll AccumulatorsQuery
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar        19-Augest-2015    Initial 
'' K.K. premkumar        16.Nov-15         Change row additional 
'' k.k.prem kumar        16.Nov-15         change usercontrol 
'' k.k.Prem Kumar        16-March-16       Change Ajax Setting
'' K.Ramsekar            05-Apr-16         Implemented welcome screen rebind. While Hide filter, remove filtering value.
''                                         Remove unwanted codes. 
''M.Ushanandhini         13-Sep-2016       To add Stylesheet
''
'' Karthik               24-Jan-2017       Exposed suffix, middle_initial in rgEmployees.
''
'' Poorna K              21-Feb-2017       Client Conversion
''=======================================================================
''Grid Used
'' 1. rgEmployees       - SQL Data Source    - sdsEmployees
'' 2. rgAccumulators    - SQL Data Source    - sdsAccumulators
'' 3. rgBuckets         - Entity Data Source - edsBuckets
'' 4. rgTransactions    - Entity Data Source - edstransactions
''=======================================================================

Imports System.Data
Imports System.Web.UI
Imports Telerik.Web.UI
Imports System.IO
Imports System.Web
Imports System.Web.Services
Imports System.Collections.Generic
Imports System.Data.OracleClient

Partial Class Payroll_PayrollAccumulatorsQuery
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEmployee(ByVal ClientPayInfoID As String, ByVal pageIndex As Int16, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GetEmp)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daEmp As New OracleDataAdapter
        Dim dsEmp As New DataSet()
        Dim l_sortExpression As String
        Dim l_filterExpression As String = ""
        Dim query, filterExpressionVal As String
        Dim fromRecNo, toRecNo As Integer
        Dim EmpList As New System.Collections.Generic.List(Of GetEmp)
        Dim l_Emp As New GetEmp

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Emp = New GetEmp
            l_Emp.ErrMsg = "Session Expired"
            EmpList.Add(l_Emp)
            Return EmpList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & " ,grpinsId "
        Else
            l_sortExpression = " ORDER BY EmpName,grpinsId "
        End If

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        Try

            query = " SELECT * FROM ( " & _
                                    " SELECT " & _
                                                    " q.* " & _
                                                    " , Count(*) OVER() EmpCount" & _
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                    " FROM ( " & _
                                                " SELECT " & _
                                                          " epi.emp_pay_info_id " & _
                                                          " ,epi.grp_ins_id                        grpinsId " & _
                                                          " , pty.fid_ssn		                    ssn " & _
                                                          " , pty.name || DECODE(pty.suffix,NULL,'',' ') || pty.suffix || ', ' || pty.first_name || DECODE(pty.middle_initial,NULL,'',' ') || pty.middle_initial   EmpName " & _
                                                          " , epi.EMPLOYEE_STATUS 		            employee_status " & _
                                                          " , epi.FILING_STATUS_TYPE 	            filing_status_type " & _
                                                          " , epi.FEDERAL_CALC_METHOD 	            federal_calc_method " & _
                                                          " , epi.STATE_CALC_METHOD 	            state_calc_method " & _
                                                          " , epi.SUTA_STATE  	                    suta_state " & _
                                                          " , epi.COUNTY_NAME                      county_name " & _
                                                          " , epi.MUNICIPALITY_NAME                municipality_name " & _
                                                          " , epi.SCHOOL_DISTRICT_NAME             school_District_name " & _
                                                " FROM " & _
                                                          " emp_payroll_info epi " & _
                                                          " JOIN group_insured gi ON ( epi.grp_ins_id = gi.grp_ins_id ) " & _
                                                          " JOIN parties    pty   ON ( pty.pty_id = gi.pty_id ) " & _
                                                " WHERE " & _
                                                          " epi.client_pay_info_id = " & ClientPayInfoID & _
                                    " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daEmp.SelectCommand = cmd
            daEmp.Fill(dsEmp)

            For Each drEmp As DataRow In dsEmp.Tables(0).Rows
                l_Emp = New GetEmp
                l_Emp.emp_pay_info_id = drEmp("emp_pay_info_id").ToString()
                l_Emp.grpinsId = drEmp("grpinsId").ToString()
                l_Emp.ssn = drEmp("ssn").ToString()
                l_Emp.EmpName = drEmp("EmpName").ToString()
                l_Emp.employee_status = drEmp("employee_status").ToString()
                l_Emp.filing_status_type = drEmp("filing_status_type").ToString()
                l_Emp.federal_calc_method = drEmp("federal_calc_method").ToString()
                l_Emp.state_calc_method = drEmp("state_calc_method").ToString()
                l_Emp.suta_state = drEmp("suta_state").ToString()
                l_Emp.county_name = drEmp("county_name").ToString()
                l_Emp.municipality_name = drEmp("municipality_name").ToString()
                l_Emp.school_District_name = drEmp("school_District_name").ToString()
                l_Emp.RowCount = drEmp("EmpCount").ToString
                l_Emp.ErrMsg = "SUCCESS"
                EmpList.Add(l_Emp)
            Next

        Catch ex As Exception
            l_Emp = New GetEmp
            l_Emp.ErrMsg = ex.Message.ToString.Replace("""", "'")
            EmpList.Add(l_Emp)
        Finally
            dsEmp.Clear()
            daEmp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return EmpList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAccumulator(ByVal EmpPayInfoID As String, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GetAcc)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daAcc As New OracleDataAdapter
        Dim dsAcc As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim AccList As New System.Collections.Generic.List(Of GetAcc)
        Dim l_Acc As New GetAcc
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Acc = New GetAcc
            l_Acc.ErrMsg = "Session Expired"
            AccList.Add(l_Acc)
            Return AccList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY tax_id,client_deduction_id,cli_pay_time_id,client_earning_id,cli_wrk_comp_id,cli_mch_hdr_id" & ""
        End If

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        Try

            query = " SELECT " & _
                                    " q.* " & _
                    " FROM ( " & _
                                    " SELECT " & _
                                                " PAY_ACC_ID " & _
                                                " , EMP_PAY_INFO_ID " & _
                                                " , ACCUM_FOR " & _
                                                " , pa.tax_id " & _
                                                " , pa.client_deduction_id " & _
                                                " , pa.cli_pay_time_id " & _
                                                " , pa.client_earning_id " & _
                                                " , pa.cli_wrk_comp_id " & _
                                                " , pa.cli_mch_hdr_id " & _
                                                " , CASE " & _
                                                    " WHEN pa.client_deduction_id IS NOT NULL THEN (  " & _
                                                                        " SELECT " & _
                                                                                " client_deduction_desc " & _
                                                                        " FROM " & _
                                                                                " client_deductions_view " & _
                                                                        " WHERE client_deduction_id = pa.client_deduction_id " & _
                                                                    " ) " & _
                                                    " WHEN pa.client_earning_id IS NOT NULL THEN ( " & _
                                                                        " SELECT " & _
                                                                                " client_earning_desc " & _
                                                                        " FROM " & _
                                                                                " client_earnings_view " & _
                                                                        " WHERE client_earning_id = pa.client_earning_id " & _
                                                                    " ) " & _
                                                    " WHEN pa.cli_pay_time_id IS NOT NULL THEN ( " & _
                                                                        " SELECT " & _
                                                                                " client_pay_time_desc " & _
                                                                        " FROM " & _
                                                                                " client_pay_time_codes_view " & _
                                                                        " WHERE cli_pay_time_id = pa.cli_pay_time_id AND cli_shift_id = 0 " & _
                                                                    " ) " & _
                                                    " WHEN pa.cli_mch_hdr_id IS NOT NULL THEN ( " & _
                                                                        " SELECT " & _
                                                                                " description " & _
                                                                        " FROM " & _
                                                                                " client_match_view " & _
                                                                        " WHERE cli_mch_hdr_id = pa.cli_mch_hdr_id " & _
                                                                    " ) " & _
                                                    " WHEN pa.cli_wrk_comp_id IS NOT NULL THEN ( " & _
                                                                        " SELECT " & _
                                                                                " description " & _
                                                                        " FROM " & _
                                                                                " CLIENT_WORK_COMP_CLASS_VIEW " & _
                                                                        " WHERE cli_wrk_comp_id = pa.cli_wrk_comp_id " & _
                                                                    " ) " & _
                                                    " WHEN pa.tax_id IS NOT NULL THEN	( " & _
                                                                        " SELECT " & _
                                                                            " payroll_pkg.get_accum_tax_name(pa.tax_id) " & _
                                                                        " FROM DUAL " & _
                                                                    " ) " & _
                                                    " END  L_CODE " & _
                                                " , CASE " & _
                                                    " WHEN pa.client_deduction_id IS NOT NULL THEN 'DEDUCTION' " & _
                                                    " WHEN pa.client_earning_id IS NOT NULL THEN 'EARNING' " & _
                                                    " WHEN pa.cli_pay_time_id IS NOT NULL THEN 'HOURS' " & _
                                                    " WHEN pa.cli_mch_hdr_id IS NOT NULL THEN 'MATCH' " & _
                                                    " WHEN pa.cli_wrk_comp_id IS NOT NULL THEN 'WORKCOMP' " & _
                                                    " WHEN pa.tax_id IS NOT NULL THEN 'TAX' " & _
                                                " END  L_CONTEXT " & _
                                    " FROM " & _
                                                    " payroll_accums pa " & _
                                    " WHERE " & _
                                                    " pa.emp_pay_info_id = " & EmpPayInfoID & _
                                                    l_sortExpression & _
                            " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            daAcc.SelectCommand = cmd
            daAcc.Fill(dsAcc)

            For Each drAcc As DataRow In dsAcc.Tables(0).Rows
                l_Acc = New GetAcc
                l_Acc.EMP_PAY_INFO_ID = drAcc("EMP_PAY_INFO_ID").ToString()
                l_Acc.PAY_ACC_ID = drAcc("PAY_ACC_ID").ToString()
                l_Acc.ACCUM_FOR = drAcc("ACCUM_FOR").ToString()
                l_Acc.tax_id = drAcc("tax_id").ToString()
                l_Acc.L_CODE = drAcc("L_CODE").ToString()
                l_Acc.L_CONTEXT = drAcc("L_CONTEXT").ToString()
                l_Acc.ErrMsg = "SUCCESS"
                AccList.Add(l_Acc)
            Next

        Catch ex As Exception
            l_Acc = New GetAcc
            l_Acc.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AccList.Add(l_Acc)
        Finally
            dsAcc.Clear()
            daAcc.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return AccList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBuckets(ByVal PayAccID As String, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GetBuck)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daBuck As New OracleDataAdapter
        Dim dsBuck As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim BuckList As New System.Collections.Generic.List(Of GetBuck)
        Dim l_buck As New GetBuck
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_buck = New GetBuck
            l_buck.ErrMsg = "Session Expired"
            BuckList.Add(l_buck)
            Return BuckList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY bucket_year DESC, bucket_type, bucket_number" & ""
        End If

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        Try

            query = " SELECT " & _
                                " q.* " & _
                    " FROM ( " & _
                                " SELECT " & _
                                                " pay_acc_buc_id " & _
                                                " , bucket_year " & _
                                                " , bucket_type " & _
                                                " , amount " & _
                                                " , subject_wages " & _
                                                " , units " & _
                                                " , gross_wages " & _
                                                " , bucket_number " & _
                                    " FROM " & _
                                            " payroll_accum_buckets " & _
                                    " WHERE " & _
                                            " pay_acc_id = " & PayAccID & _
                                            l_sortExpression & _
                    " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            daBuck.SelectCommand = cmd
            daBuck.Fill(dsBuck)

            For Each drBuck As DataRow In dsBuck.Tables(0).Rows
                l_buck = New GetBuck
                l_buck.pay_acc_buc_id = drBuck("pay_acc_buc_id").ToString()
                l_buck.bucket_year = drBuck("bucket_year").ToString()
                l_buck.bucket_type = drBuck("bucket_type").ToString()
                l_buck.amount = String.Format("{0:n2}", drBuck("amount"))
                l_buck.subject_wages = String.Format("{0:n2}", drBuck("subject_wages"))
                l_buck.units = String.Format("{0:n2}", drBuck("units"))
                l_buck.gross_wages = String.Format("{0:n2}", drBuck("gross_wages"))
                l_buck.bucket_number = drBuck("bucket_number").ToString()
                l_buck.ErrMsg = "SUCCESS"
                BuckList.Add(l_buck)
            Next

        Catch ex As Exception
            l_buck = New GetBuck
            l_buck.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BuckList.Add(l_buck)
        Finally
            dsBuck.Clear()
            daBuck.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return BuckList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetTrans(ByVal PayAccID As String, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GetTransac)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daTrans As New OracleDataAdapter
        Dim dsTrans As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim TransList As New System.Collections.Generic.List(Of GetTransac)
        Dim l_trans As New GetTransac
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_trans = New GetTransac
            l_trans.ErrMsg = "Session Expired"
            TransList.Add(l_trans)
            Return TransList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY check_date DESC" & ""
        End If

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "check_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        Try

            query = " SELECT " & _
                                " q.* " & _
                    " FROM ( " & _
                                " SELECT " & _
                                            " pay_acc_txn_id " & _
                                            " , txn_type " & _
                                            " , check_date " & _
                                            " , amount " & _
                                            " , units " & _
                                            " , subject_wages " & _
                                            " , gross_wages " & _
                                            " , active_flag " & _
                                            " , comments " & _
                                " FROM " & _
                                            " payroll_accum_txns " & _
                                " WHERE " & _
                                            " pay_acc_id = " & PayAccID & _
                                            l_sortExpression & _
                    " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            daTrans.SelectCommand = cmd
            daTrans.Fill(dsTrans)

            For Each drTrans As DataRow In dsTrans.Tables(0).Rows
                l_trans = New GetTransac
                l_trans.pay_acc_txn_id = drTrans("pay_acc_txn_id").ToString()
                l_trans.txn_type = drTrans("txn_type").ToString()
                If drTrans("check_date").ToString() <> "" Then
                    l_trans.check_date = Format(drTrans("check_date"), "MM-dd-yyyy")
                End If
                l_trans.amount = String.Format("{0:n2}", drTrans("amount"))
                l_trans.units = String.Format("{0:n2}", drTrans("units"))
                l_trans.subject_wages = String.Format("{0:n2}", drTrans("subject_wages"))
                l_trans.gross_wages = String.Format("{0:n2}", drTrans("gross_wages"))
                l_trans.active_flag = drTrans("active_flag").ToString()
                l_trans.comments = drTrans("comments").ToString()
                l_trans.ErrMsg = "SUCCESS"
                TransList.Add(l_trans)
            Next

        Catch ex As Exception
            l_trans = New GetTransac
            l_trans.ErrMsg = ex.Message.ToString.Replace("""", "'")
            TransList.Add(l_trans)
        Finally
            dsTrans.Clear()
            daTrans.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return TransList
    End Function

    Public Class GetEmp
        Private _emp_pay_info_id As String
        Private _grpinsId As String
        Private _ssn As String
        Private _EmpName As String
        Private _employee_status As String
        Private _filing_status_type As String
        Private _federal_calc_method As String
        Private _state_calc_method As String
        Private _suta_state As String
        Private _county_name As String
        Private _municipality_name As String
        Private _school_District_name As String
        Private _RowCount As String
        Private _errMsg As String

        Public Property emp_pay_info_id() As String
            Get
                Return Me._emp_pay_info_id
            End Get
            Set(ByVal value As String)
                If Me._emp_pay_info_id <> value Then
                    Me._emp_pay_info_id = value
                End If
            End Set
        End Property

        Public Property grpinsId() As String
            Get
                Return Me._grpinsId
            End Get
            Set(ByVal value As String)
                If Me._grpinsId <> value Then
                    Me._grpinsId = value
                End If
            End Set
        End Property

        Public Property ssn() As String
            Get
                Return Me._ssn
            End Get
            Set(ByVal value As String)
                If Me._ssn <> value Then
                    Me._ssn = value
                End If
            End Set
        End Property

        Public Property EmpName() As String
            Get
                Return Me._EmpName
            End Get
            Set(ByVal value As String)
                If Me._EmpName <> value Then
                    Me._EmpName = value
                End If
            End Set
        End Property

        Public Property employee_status() As String
            Get
                Return Me._employee_status
            End Get
            Set(ByVal value As String)
                If Me._employee_status <> value Then
                    Me._employee_status = value
                End If
            End Set
        End Property

        Public Property filing_status_type() As String
            Get
                Return Me._filing_status_type
            End Get
            Set(ByVal value As String)
                If Me._filing_status_type <> value Then
                    Me._filing_status_type = value
                End If
            End Set
        End Property

        Public Property federal_calc_method() As String
            Get
                Return Me._federal_calc_method
            End Get
            Set(ByVal value As String)
                If Me._federal_calc_method <> value Then
                    Me._federal_calc_method = value
                End If
            End Set
        End Property

        Public Property state_calc_method() As String
            Get
                Return Me._state_calc_method
            End Get
            Set(ByVal value As String)
                If Me._state_calc_method <> value Then
                    Me._state_calc_method = value
                End If
            End Set
        End Property

        Public Property suta_state() As String
            Get
                Return Me._suta_state
            End Get
            Set(ByVal value As String)
                If Me._suta_state <> value Then
                    Me._suta_state = value
                End If
            End Set
        End Property

        Public Property county_name() As String
            Get
                Return Me._county_name
            End Get
            Set(ByVal value As String)
                If Me._county_name <> value Then
                    Me._county_name = value
                End If
            End Set
        End Property

        Public Property municipality_name() As String
            Get
                Return Me._municipality_name
            End Get
            Set(ByVal value As String)
                If Me._municipality_name <> value Then
                    Me._municipality_name = value
                End If
            End Set
        End Property

        Public Property school_District_name() As String
            Get
                Return Me._school_District_name
            End Get
            Set(ByVal value As String)
                If Me._school_District_name <> value Then
                    Me._school_District_name = value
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

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class GetAcc
        Private _PAY_ACC_ID As String
        Private _EMP_PAY_INFO_ID As String
        Private _ACCUM_FOR As String
        Private _client_deduction_id As String
        Private _client_earning_id As String
        Private _cli_pay_time_id As String
        Private _cli_mch_hdr_id As String
        Private _cli_wrk_comp_id As String
        Private _tax_id As String
        Private _L_CODE As String
        Private _L_CONTEXT As String
        Private _errMsg As String

        Public Property PAY_ACC_ID() As String
            Get
                Return Me._PAY_ACC_ID
            End Get
            Set(ByVal value As String)
                If Me._PAY_ACC_ID <> value Then
                    Me._PAY_ACC_ID = value
                End If
            End Set
        End Property

        Public Property EMP_PAY_INFO_ID() As String
            Get
                Return Me._EMP_PAY_INFO_ID
            End Get
            Set(ByVal value As String)
                If Me._EMP_PAY_INFO_ID <> value Then
                    Me._EMP_PAY_INFO_ID = value
                End If
            End Set
        End Property

        Public Property ACCUM_FOR() As String
            Get
                Return Me._ACCUM_FOR
            End Get
            Set(ByVal value As String)
                If Me._ACCUM_FOR <> value Then
                    Me._ACCUM_FOR = value
                End If
            End Set
        End Property

        Public Property client_deduction_id() As String
            Get
                Return Me._client_deduction_id
            End Get
            Set(ByVal value As String)
                If Me._client_deduction_id <> value Then
                    Me._client_deduction_id = value
                End If
            End Set
        End Property

        Public Property client_earning_id() As String
            Get
                Return Me._client_earning_id
            End Get
            Set(ByVal value As String)
                If Me._client_earning_id <> value Then
                    Me._client_earning_id = value
                End If
            End Set
        End Property

        Public Property cli_pay_time_id() As String
            Get
                Return Me._cli_pay_time_id
            End Get
            Set(ByVal value As String)
                If Me._cli_pay_time_id <> value Then
                    Me._cli_pay_time_id = value
                End If
            End Set
        End Property

        Public Property cli_mch_hdr_id() As String
            Get
                Return Me._cli_mch_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._cli_mch_hdr_id <> value Then
                    Me._cli_mch_hdr_id = value
                End If
            End Set
        End Property

        Public Property cli_wrk_comp_id() As String
            Get
                Return Me._cli_wrk_comp_id
            End Get
            Set(ByVal value As String)
                If Me._cli_wrk_comp_id <> value Then
                    Me._cli_wrk_comp_id = value
                End If
            End Set
        End Property

        Public Property tax_id() As String
            Get
                Return Me._tax_id
            End Get
            Set(ByVal value As String)
                If Me._tax_id <> value Then
                    Me._tax_id = value
                End If
            End Set
        End Property

        Public Property L_CODE() As String
            Get
                Return Me._L_CODE
            End Get
            Set(ByVal value As String)
                If Me._L_CODE <> value Then
                    Me._L_CODE = value
                End If
            End Set
        End Property

        Public Property L_CONTEXT() As String
            Get
                Return Me._L_CONTEXT
            End Get
            Set(ByVal value As String)
                If Me._L_CONTEXT <> value Then
                    Me._L_CONTEXT = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

    End Class

    Public Class GetBuck
        Private _pay_acc_buc_id As String
        Private _bucket_year As String
        Private _bucket_type As String
        Private _amount As String
        Private _subject_wages As String
        Private _units As String
        Private _gross_wages As String
        Private _bucket_number As String
        Private _errMsg As String

        Public Property pay_acc_buc_id() As String
            Get
                Return Me._pay_acc_buc_id
            End Get
            Set(ByVal value As String)
                If Me._pay_acc_buc_id <> value Then
                    Me._pay_acc_buc_id = value
                End If
            End Set
        End Property

        Public Property bucket_year() As String
            Get
                Return Me._bucket_year
            End Get
            Set(ByVal value As String)
                If Me._bucket_year <> value Then
                    Me._bucket_year = value
                End If
            End Set
        End Property

        Public Property bucket_type() As String
            Get
                Return Me._bucket_type
            End Get
            Set(ByVal value As String)
                If Me._bucket_type <> value Then
                    Me._bucket_type = value
                End If
            End Set
        End Property

        Public Property amount() As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property

        Public Property subject_wages() As String
            Get
                Return Me._subject_wages
            End Get
            Set(ByVal value As String)
                If Me._subject_wages <> value Then
                    Me._subject_wages = value
                End If
            End Set
        End Property

        Public Property units() As String
            Get
                Return Me._units
            End Get
            Set(ByVal value As String)
                If Me._units <> value Then
                    Me._units = value
                End If
            End Set
        End Property

        Public Property gross_wages() As String
            Get
                Return Me._gross_wages
            End Get
            Set(ByVal value As String)
                If Me._gross_wages <> value Then
                    Me._gross_wages = value
                End If
            End Set
        End Property

        Public Property bucket_number() As String
            Get
                Return Me._bucket_number
            End Get
            Set(ByVal value As String)
                If Me._bucket_number <> value Then
                    Me._bucket_number = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class GetTransac
        Private _pay_acc_txn_id As String
        Private _txn_type As String
        Private _check_date As String
        Private _amount As String
        Private _units As String
        Private _subject_wages As String
        Private _gross_wages As String
        Private _active_flag As String
        Private _comments As String
        Private _errMsg As String

        Public Property pay_acc_txn_id() As String
            Get
                Return Me._pay_acc_txn_id
            End Get
            Set(ByVal value As String)
                If Me._pay_acc_txn_id <> value Then
                    Me._pay_acc_txn_id = value
                End If
            End Set
        End Property

        Public Property txn_type() As String
            Get
                Return Me._txn_type
            End Get
            Set(ByVal value As String)
                If Me._txn_type <> value Then
                    Me._txn_type = value
                End If
            End Set
        End Property

        Public Property check_date() As String
            Get
                Return Me._check_date
            End Get
            Set(ByVal value As String)
                If Me._check_date <> value Then
                    Me._check_date = value
                End If
            End Set
        End Property

        Public Property amount() As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property

        Public Property units() As String
            Get
                Return Me._units
            End Get
            Set(ByVal value As String)
                If Me._units <> value Then
                    Me._units = value
                End If
            End Set
        End Property

        Public Property subject_wages() As String
            Get
                Return Me._subject_wages
            End Get
            Set(ByVal value As String)
                If Me._subject_wages <> value Then
                    Me._subject_wages = value
                End If
            End Set
        End Property

        Public Property gross_wages() As String
            Get
                Return Me._gross_wages
            End Get
            Set(ByVal value As String)
                If Me._gross_wages <> value Then
                    Me._gross_wages = value
                End If
            End Set
        End Property

        Public Property active_flag() As String
            Get
                Return Me._active_flag
            End Get
            Set(ByVal value As String)
                If Me._active_flag <> value Then
                    Me._active_flag = value
                End If
            End Set
        End Property

        Public Property comments() As String
            Get
                Return Me._comments
            End Get
            Set(ByVal value As String)
                If Me._comments <> value Then
                    Me._comments = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
