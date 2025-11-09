'================================================================================================================================
' Purpose : To Bill Reconciliation Query

''  Who             When           What
'' --------        -------        -------
'' Yogesh         17-Dec-15        Intial
''
'' Ramsekar.K     23-Sep-16        Revisit Page 
''
'' Palani R       31-Oct-16        carrier_ref_number filter value changed to contains and implemented F8 option.
''
'' Ramsekar.K     15-Dec-16        To Fix the Grid Height Issue.
''
'' Ramsekar.K     16-Dec-16        Remove View Link Button in Details Grid.
''
'' Ramsekar.K     21-Dec-16        Implement Dropdown Filter Option for Group Num and Carrier column. Show Carrier Ref Number column in Text Box.
''
'' Ramsekar.K     15-Feb-17        Change Filter Option for Date Filter column in rgBillReconHdrs.
''
'' Ramsekar.K     16-Feb-17        As per Discuss with Jambu, remove Group Num and Carrier Column combo box filter and Changed into
''                                 normal filter option. 
''
'' Ramsekar.K     20-Feb-17        Changed to Client Side. (New Page for Performance Testing Purpose - Bill Reconciliation Query)   
''
'' Madan          30-Mar-2020      Data type changed from varchar to char - Cloud Migration
''================================================================================================================================

Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports Telerik.Web.UI
Imports System.Collections.Generic

Partial Class Reconciliation_BillReconciliationQueryNew
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    ' ----- rgBillReconHdrs Part Begin -----
    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindReconciliationHdrs(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal filterExpressionsAsSQL As String, ByVal sortExpressions As String) As System.Collections.Generic.IList(Of ReconciliationHdrs)
        Dim conReconHdr As New OracleConnection
        Dim l_connstr As New ConnString
        conReconHdr.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdReconHdr As New OracleCommand
        Dim daReconHdr As New OracleDataAdapter
        Dim dsReconHdr As New DataSet
        Dim ReconHdrs As New ReconciliationHdrs
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = ""
        Dim l_sortExpressions As String
        Dim ReconHdrsList As New System.Collections.Generic.List(Of ReconciliationHdrs)

        If HttpContext.Current.Session("username") Is Nothing Then
            ReconHdrs = New ReconciliationHdrs
            ReconHdrs.ErrMsg = "Session Expired"
            ReconHdrsList.Add(ReconHdrs)
            Return ReconHdrsList
        End If
        If filterExpressionsAsSQL <> "" Then
            filterExpressionsAsSQL = Replace(filterExpressionsAsSQL, "carrier_ref_number", "UPPER(carrier_ref_number)")
        End If
        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY ecs_bill_date desc "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            conReconHdr.Open()
            query = "SELECT " & _
                             " * " & _
                    " FROM " & _
                            " ( " & _
                                " SELECT " & _
                                        " q.* " & _
                                        " , Count(*) OVER()                                 HeaderCnt" & _
                                        " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " & _
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 )             rows_count " & _
                                " FROM " & _
                                        " ( " & _
                                            " SELECT " & _
                                                    " brh.bil_rec_hdr_id " & _
                                                    " , brh.carrier_bill_date " & _
                                                    " , brh.ecs_bill_date " & _
                                                    " , brh.status " & _
                                                    " , brh.ecs_paid_date " & _
                                                    " , brh.carrier_ref_number " & _
                                                    " , brh.carrier_billed_amt " & _
                                                    " , brh.audit_flag " & _
                                                    " , g.grp_num " & _
                                                    " , g.name " & _
                                                    " , p.pty_num " & _
                                             " FROM " & _
                                                    " bill_reconciliation_hdrs brh " & _
                                                    " JOIN groups g ON (g.grp_id=brh.grp_id) " & _
                                                    " JOIN parties p ON (p.pty_id=brh.carrier_pty_id) " & _
                                             " ORDER BY " & _
                                                    " brh.ecs_bill_date desc " & _
                                        " ) q  WHERE  1 = 1 " & filterExpressionsAsSQL.ToUpper & _
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmdReconHdr = New OracleCommand(query, conReconHdr)
            daReconHdr.SelectCommand = cmdReconHdr
            daReconHdr.Fill(dsReconHdr)

            For Each drReconHdr As DataRow In dsReconHdr.Tables(0).Rows
                ReconHdrs = New ReconciliationHdrs
                ReconHdrs.bil_rec_hdr_id = drReconHdr("bil_rec_hdr_id").ToString

                If drReconHdr("carrier_bill_date").ToString <> "" Then
                    ReconHdrs.carrier_bill_date = Format(drReconHdr("carrier_bill_date"), "MM-dd-yyyy")
                End If

                If drReconHdr("ecs_bill_date").ToString <> "" Then
                    ReconHdrs.ecs_bill_date = Format(drReconHdr("ecs_bill_date"), "MM-dd-yyyy")
                End If

                If drReconHdr("ecs_paid_date").ToString <> "" Then
                    ReconHdrs.ecs_paid_date = Format(drReconHdr("ecs_paid_date"), "MM-dd-yyyy")
                End If
                ReconHdrs.status = drReconHdr("status").ToString
                ReconHdrs.carrier_ref_number = drReconHdr("carrier_ref_number").ToString
                ReconHdrs.carrier_billed_amt = String.Format("{0:n2}", drReconHdr("carrier_billed_amt"))
                ReconHdrs.audit_flag = drReconHdr("audit_flag").ToString
                ReconHdrs.grp_num = drReconHdr("grp_num").ToString
                ReconHdrs.name = drReconHdr("name").ToString
                ReconHdrs.pty_num = drReconHdr("pty_num").ToString
                ReconHdrs.RowCount = drReconHdr("HeaderCnt").ToString
                ReconHdrs.ErrMsg = "SUCCESS"
                ReconHdrsList.Add(ReconHdrs)
            Next

        Catch ex As Exception
            ReconHdrs = New ReconciliationHdrs
            ReconHdrs.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ReconHdrsList.Add(ReconHdrs)
        Finally
            dsReconHdr.Clear()
            daReconHdr.Dispose()
            cmdReconHdr.Dispose()
            conReconHdr.Close()
        End Try
        Return ReconHdrsList
    End Function

    Public Class ReconciliationHdrs
        Private _bil_rec_hdr_id As String
        Private _carrier_bill_date As String
        Private _ecs_bill_date As String
        Private _status As String
        Private _ecs_paid_date As String
        Private _carrier_ref_number As String
        Private _carrier_billed_amt As String
        Private _audit_flag As String
        Private _grp_num As String
        Private _name As String
        Private _pty_num As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property bil_rec_hdr_id() As String
            Get
                Return Me._bil_rec_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_hdr_id <> value Then
                    Me._bil_rec_hdr_id = value
                End If
            End Set
        End Property

        Public Property carrier_bill_date() As String
            Get
                Return Me._carrier_bill_date
            End Get
            Set(ByVal value As String)
                If Me._carrier_bill_date <> value Then
                    Me._carrier_bill_date = value
                End If
            End Set
        End Property

        Public Property ecs_bill_date() As String
            Get
                Return Me._ecs_bill_date
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_date <> value Then
                    Me._ecs_bill_date = value
                End If
            End Set
        End Property

        Public Property status() As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property

        Public Property ecs_paid_date() As String
            Get
                Return Me._ecs_paid_date
            End Get
            Set(ByVal value As String)
                If Me._ecs_paid_date <> value Then
                    Me._ecs_paid_date = value
                End If
            End Set
        End Property

        Public Property carrier_ref_number() As String
            Get
                Return Me._carrier_ref_number
            End Get
            Set(ByVal value As String)
                If Me._carrier_ref_number <> value Then
                    Me._carrier_ref_number = value
                End If
            End Set
        End Property

        Public Property carrier_billed_amt() As String
            Get
                Return Me._carrier_billed_amt
            End Get
            Set(ByVal value As String)
                If Me._carrier_billed_amt <> value Then
                    Me._carrier_billed_amt = value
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

        Public Property name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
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
    ' POST QUERY - UpdateReceivedAmtDetails - Headers Part
    <WebMethod(EnableSession:=True)> _
    Public Shared Function UpdRecAmtDetails(ByVal BilRecHdrID As String) As String
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrorMsg As New OracleParameter

        Try
            Dim updateAmtDet As String = " BEGIN " & _
                                                " FOR rec IN " & _
                                                " ( " & _
                                                "       SELECT bil_rec_hdr_id FROM bill_reconciliation_hdrs WHERE bil_rec_hdr_id IN (" & BilRecHdrID & ") " & _
                                                " ) " & _
                                                " LOOP " & _
                                                    " bil_rec_pkg.upd_recd_amt_details(rec.bil_rec_hdr_id); " & _
                                                " END LOOP ; " & _
                                                " :P_MESSAGE :='SUCCESS'; " & _
                                        " EXCEPTION " & _
                                                " WHEN OTHERS THEN " & _
                                                    " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " & _
                                                    " ROLLBACK ; " & _
                                        " END ; "

            con.Open()
            cmd = New OracleCommand(updateAmtDet, con)
            cmd.CommandType = Data.CommandType.Text

            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)
            cmd.ExecuteNonQuery()

            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
            If ErrorMsg.Value <> "SUCCESS" Then
                Result = "ERROR" + "|" + ErrorMsg.Value
            Else
                Result = "SUCCESS" + "|"
            End If

        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return Result
    End Function
    ' ----- rgBillReconHdrs Part End -----

    ' ----- rgDetails - Details Tab Part Begin -----
    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindReconciliationDetails(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal bil_rec_hdr_id As String, ByVal filterExpressionsAsSQL As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ReconciliationDetails)
        Dim conReconDtls As New OracleConnection
        Dim l_connstr As New ConnString
        conReconDtls.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdReconDtls As New OracleCommand
        Dim daReconDtls As New OracleDataAdapter
        Dim dsReconDtls As New DataSet
        Dim ReconDetails As New ReconciliationDetails
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim ReconDetailsList As New System.Collections.Generic.List(Of ReconciliationDetails)

        If HttpContext.Current.Session("username") Is Nothing Then
            ReconDetails = New ReconciliationDetails
            ReconDetails.ErrMsg = "Session Expired"
            ReconDetailsList.Add(ReconDetails)
            Return ReconDetailsList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "ecs_bill_period_from" Or expression.FieldName = "ecs_bill_period_upto" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY last_name, first_name, ecs_plan_type "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            conReconDtls.Open()
            query = " SELECT " & _
                    " 	r.* " & _
                    " 	, SUM(ecs_bill_amt) OVER ()                     tot_ecs_bill_amt " & _
                    " 	, SUM(ecs_received_amt) OVER ()                 tot_ecs_received_amt " & _
                    " 	, SUM(carrier_payable_amt) OVER ()              tot_carrier_payable_amt " & _
                    " FROM     " & _
                    " 	(   " & _
                        " SELECT     " & _
                        " 			q.*     " & _
                        " 			, Count(*) OVER()                                   HeaderCnt     " & _
                        " 			, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                        " 			, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count " & _
                        " FROM  	 " & _
                        " 			(   " & _
                                    " SELECT " & _
                                            " 	brd.bil_rec_dtl_id " & _
                                            " 	, brd.ecs_plan_type " & _
                                            " 	, brd.ssn " & _
                                            " 	, brd.last_name " & _
                                            " 	, brd.first_name " & _
                                            " 	, brd.ecs_coverage " & _
                                            " 	, brd.ecs_bill_amt " & _
                                            " 	, brd.ecs_received_amt " & _
                                            " 	, brd.carrier_payable_amt " & _
                                            "	, brd.system_gen_flag " & _
                                            " 	, brd.user_record_action " & _
                                            " 	, brd.user_action_status " & _
                                            " 	, brd.recon_comment " & _
                                            " 	, brd.ecs_bill_type " & _
                                            " 	, brd.ecs_bill_period_from " & _
                                            " 	, brd.ecs_bill_period_upto " & _
                                            " 	, brd.ecs_cobra_flag " & _
                                            " 	, brd.action_resolver_comment " & _
                                            " 	, brcc.bil_rec_chg_code " & _
                                            " FROM " & _
                                            " 	bill_reconciliation_details brd " & _
                                            " 	LEFT JOIN BILL_RECON_CHANGE_CODES brcc ON (brcc.bil_rec_chg_id = brd.bil_rec_chg_id) " & _
                                            " WHERE " & _
                                            " 	brd.bil_rec_hdr_id = " & bil_rec_hdr_id &
                                            " ORDER BY  " & _
                                            " 	brd.last_name, brd.first_name, brd.ecs_plan_type " & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                    " )r WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmdReconDtls = New OracleCommand(query, conReconDtls)
            daReconDtls.SelectCommand = cmdReconDtls
            daReconDtls.Fill(dsReconDtls)

            For Each drReconDtls As DataRow In dsReconDtls.Tables(0).Rows
                ReconDetails = New ReconciliationDetails
                ReconDetails.bil_rec_dtl_id = drReconDtls("bil_rec_dtl_id").ToString
                ReconDetails.last_name = drReconDtls("last_name").ToString
                ReconDetails.first_name = drReconDtls("first_name").ToString
                ReconDetails.ecs_bill_amt = String.Format("{0:n2}", drReconDtls("ecs_bill_amt"))
                ReconDetails.ecs_received_amt = String.Format("{0:n2}", drReconDtls("ecs_received_amt"))
                ReconDetails.carrier_payable_amt = String.Format("{0:n2}", drReconDtls("carrier_payable_amt"))
                ReconDetails.ecs_coverage = drReconDtls("ecs_coverage").ToString
                ReconDetails.ecs_plan_type = drReconDtls("ecs_plan_type").ToString
                ReconDetails.ssn = drReconDtls("ssn").ToString
                ReconDetails.ecs_cobra_flag = drReconDtls("ecs_cobra_flag").ToString
                ReconDetails.bil_rec_chg_code = drReconDtls("bil_rec_chg_code").ToString
                ReconDetails.recon_comment = drReconDtls("recon_comment").ToString
                ReconDetails.action_resolver_comment = drReconDtls("action_resolver_comment").ToString
                ReconDetails.ecs_bill_type = drReconDtls("ecs_bill_type").ToString

                If drReconDtls("ecs_bill_period_from").ToString <> "" Then
                    ReconDetails.ecs_bill_period_from = Format(drReconDtls("ecs_bill_period_from"), "MM-dd-yyyy")
                End If

                If drReconDtls("ecs_bill_period_upto").ToString <> "" Then
                    ReconDetails.ecs_bill_period_upto = Format(drReconDtls("ecs_bill_period_upto"), "MM-dd-yyyy")
                End If

                ReconDetails.user_action_status = drReconDtls("user_action_status").ToString
                ReconDetails.user_record_action = drReconDtls("user_record_action").ToString
                ReconDetails.tot_ecs_bill_amt = String.Format("{0:n2}", drReconDtls("tot_ecs_bill_amt"))
                ReconDetails.tot_ecs_received_amt = String.Format("{0:n2}", drReconDtls("tot_ecs_received_amt"))
                ReconDetails.tot_carrier_payable_amt = String.Format("{0:n2}", drReconDtls("tot_carrier_payable_amt"))
                ReconDetails.RowCount = drReconDtls("HeaderCnt").ToString
                ReconDetails.ErrMsg = "SUCCESS"
                ReconDetailsList.Add(ReconDetails)
            Next

        Catch ex As Exception
            ReconDetails = New ReconciliationDetails
            ReconDetails.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ReconDetailsList.Add(ReconDetails)
        Finally
            dsReconDtls.Clear()
            daReconDtls.Dispose()
            cmdReconDtls.Dispose()
            conReconDtls.Close()
        End Try
        Return ReconDetailsList
    End Function

    Public Class ReconciliationDetails
        Private _bil_rec_dtl_id As String
        Private _last_name As String
        Private _first_name As String
        Private _ecs_bill_amt As String
        Private _ecs_received_amt As String
        Private _carrier_payable_amt As String
        Private _ecs_coverage As String
        Private _ecs_plan_type As String
        Private _ssn As String
        Private _ecs_cobra_flag As String
        Private _bil_rec_chg_code As String
        Private _recon_comment As String
        Private _action_resolver_comment As String
        Private _ecs_bill_type As String
        Private _ecs_bill_period_from As String
        Private _ecs_bill_period_upto As String
        Private _user_action_status As String
        Private _user_record_action As String
        Private _tot_ecs_bill_amt As String
        Private _tot_ecs_received_amt As String
        Private _tot_carrier_payable_amt As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property bil_rec_dtl_id() As String
            Get
                Return Me._bil_rec_dtl_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_dtl_id <> value Then
                    Me._bil_rec_dtl_id = value
                End If
            End Set
        End Property

        Public Property last_name() As String
            Get
                Return Me._last_name
            End Get
            Set(ByVal value As String)
                If Me._last_name <> value Then
                    Me._last_name = value
                End If
            End Set
        End Property

        Public Property first_name() As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property ecs_bill_amt() As String
            Get
                Return Me._ecs_bill_amt
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_amt <> value Then
                    Me._ecs_bill_amt = value
                End If
            End Set
        End Property

        Public Property ecs_received_amt() As String
            Get
                Return Me._ecs_received_amt
            End Get
            Set(ByVal value As String)
                If Me._ecs_received_amt <> value Then
                    Me._ecs_received_amt = value
                End If
            End Set
        End Property

        Public Property carrier_payable_amt() As String
            Get
                Return Me._carrier_payable_amt
            End Get
            Set(ByVal value As String)
                If Me._carrier_payable_amt <> value Then
                    Me._carrier_payable_amt = value
                End If
            End Set
        End Property

        Public Property ecs_coverage() As String
            Get
                Return Me._ecs_coverage
            End Get
            Set(ByVal value As String)
                If Me._ecs_coverage <> value Then
                    Me._ecs_coverage = value
                End If
            End Set
        End Property

        Public Property ecs_plan_type() As String
            Get
                Return Me._ecs_plan_type
            End Get
            Set(ByVal value As String)
                If Me._ecs_plan_type <> value Then
                    Me._ecs_plan_type = value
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

        Public Property ecs_cobra_flag() As String
            Get
                Return Me._ecs_cobra_flag
            End Get
            Set(ByVal value As String)
                If Me._ecs_cobra_flag <> value Then
                    Me._ecs_cobra_flag = value
                End If
            End Set
        End Property

        Public Property bil_rec_chg_code() As String
            Get
                Return Me._bil_rec_chg_code
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_chg_code <> value Then
                    Me._bil_rec_chg_code = value
                End If
            End Set
        End Property

        Public Property recon_comment() As String
            Get
                Return Me._recon_comment
            End Get
            Set(ByVal value As String)
                If Me._recon_comment <> value Then
                    Me._recon_comment = value
                End If
            End Set
        End Property

        Public Property action_resolver_comment() As String
            Get
                Return Me._action_resolver_comment
            End Get
            Set(ByVal value As String)
                If Me._action_resolver_comment <> value Then
                    Me._action_resolver_comment = value
                End If
            End Set
        End Property

        Public Property ecs_bill_type() As String
            Get
                Return Me._ecs_bill_type
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_type <> value Then
                    Me._ecs_bill_type = value
                End If
            End Set
        End Property

        Public Property ecs_bill_period_from() As String
            Get
                Return Me._ecs_bill_period_from
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_period_from <> value Then
                    Me._ecs_bill_period_from = value
                End If
            End Set
        End Property

        Public Property ecs_bill_period_upto() As String
            Get
                Return Me._ecs_bill_period_upto
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_period_upto <> value Then
                    Me._ecs_bill_period_upto = value
                End If
            End Set
        End Property

        Public Property user_action_status() As String
            Get
                Return Me._user_action_status
            End Get
            Set(ByVal value As String)
                If Me._user_action_status <> value Then
                    Me._user_action_status = value
                End If
            End Set
        End Property

        Public Property user_record_action() As String
            Get
                Return Me._user_record_action
            End Get
            Set(ByVal value As String)
                If Me._user_record_action <> value Then
                    Me._user_record_action = value
                End If
            End Set
        End Property

        Public Property tot_ecs_bill_amt() As String
            Get
                Return Me._tot_ecs_bill_amt
            End Get
            Set(ByVal value As String)
                If Me._tot_ecs_bill_amt <> value Then
                    Me._tot_ecs_bill_amt = value
                End If
            End Set
        End Property

        Public Property tot_ecs_received_amt() As String
            Get
                Return Me._tot_ecs_received_amt
            End Get
            Set(ByVal value As String)
                If Me._tot_ecs_received_amt <> value Then
                    Me._tot_ecs_received_amt = value
                End If
            End Set
        End Property

        Public Property tot_carrier_payable_amt() As String
            Get
                Return Me._tot_carrier_payable_amt
            End Get
            Set(ByVal value As String)
                If Me._tot_carrier_payable_amt <> value Then
                    Me._tot_carrier_payable_amt = value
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
    ' ---- View Bill Details Button Part ----
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetViewBillDetails(ByVal BilRecDtlID As String) As System.Collections.Generic.IList(Of ViewBillDetails)
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim daViewDtls As New OracleDataAdapter
        Dim dsViewDtls As New DataSet
        Dim ViewBillDetailsList As New System.Collections.Generic.List(Of ViewBillDetails)
        Dim l_ViewBillDetailsInfo As New ViewBillDetails
        Dim con As New OracleConnection
        con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ViewBillDetailsInfo = New ViewBillDetails
            l_ViewBillDetailsInfo.ErrMsg = "Session Expired"
            ViewBillDetailsList.Add(l_ViewBillDetailsInfo)
        End If

        Try

            con.Open()

            Dim SumDetailsQuery As String = " SELECT " & _
                                                   " rbsv.bil_rec_dtl_id " & _
                                                   " , rbsv.bil_hdr_id " & _
                                                   " , rbsv.bil_typ_code " & _
                                                   " , rbsv.period_start_date " & _
                                                   " , rbsv.period_end_date " & _
                                                   " , rbsv.fee_code " & _
                                                   " , rbsv.bil_amt " & _
                                           " FROM " & _
                                                   " rec_bill_source_view rbsv " & _
                                           " WHERE " & _
                                                   " rbsv.bil_rec_dtl_id = :P_BIL_REC_DTL_ID "


            cmd = New OracleCommand(SumDetailsQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_BIL_REC_DTL_ID", OracleType.Number).Value = BilRecDtlID

            daViewDtls.SelectCommand = cmd
            daViewDtls.Fill(dsViewDtls)

            For Each drViewDtls As DataRow In dsViewDtls.Tables(0).Rows
                l_ViewBillDetailsInfo = New ViewBillDetails
                l_ViewBillDetailsInfo.bil_rec_dtl_id = drViewDtls("bil_rec_dtl_id").ToString
                l_ViewBillDetailsInfo.bil_hdr_id = drViewDtls("bil_hdr_id").ToString
                l_ViewBillDetailsInfo.bil_typ_code = drViewDtls("bil_typ_code").ToString

                If drViewDtls("period_start_date").ToString <> "" Then
                    l_ViewBillDetailsInfo.period_start_date = Format(drViewDtls("period_start_date"), "MM-dd-yyyy")
                End If

                If drViewDtls("period_end_date").ToString <> "" Then
                    l_ViewBillDetailsInfo.period_end_date = Format(drViewDtls("period_end_date"), "MM-dd-yyyy")
                End If

                l_ViewBillDetailsInfo.fee_code = drViewDtls("fee_code").ToString
                l_ViewBillDetailsInfo.bil_amt = String.Format("{0:n2}", drViewDtls("bil_amt"))
                l_ViewBillDetailsInfo.ErrMsg = "SUCCESS"
                ViewBillDetailsList.Add(l_ViewBillDetailsInfo)
            Next

        Catch ex As Exception
            l_ViewBillDetailsInfo = New ViewBillDetails
            l_ViewBillDetailsInfo.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ViewBillDetailsList.Add(l_ViewBillDetailsInfo)
        Finally
            dsViewDtls.Clear()
            daViewDtls.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ViewBillDetailsList
    End Function

    Public Class ViewBillDetails
        Private _bil_rec_dtl_id As String
        Private _bil_hdr_id As String
        Private _bil_typ_code As String
        Private _period_start_date As String
        Private _period_end_date As String
        Private _fee_code As String
        Private _bil_amt As String
        Private _ErrMsg As String

        Public Property bil_rec_dtl_id() As String
            Get
                Return Me._bil_rec_dtl_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_dtl_id <> value Then
                    Me._bil_rec_dtl_id = value
                End If
            End Set
        End Property

        Public Property bil_hdr_id() As String
            Get
                Return Me._bil_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._bil_hdr_id <> value Then
                    Me._bil_hdr_id = value
                End If
            End Set
        End Property

        Public Property bil_typ_code() As String
            Get
                Return Me._bil_typ_code
            End Get
            Set(ByVal value As String)
                If Me._bil_typ_code <> value Then
                    Me._bil_typ_code = value
                End If
            End Set
        End Property

        Public Property period_start_date() As String
            Get
                Return Me._period_start_date
            End Get
            Set(ByVal value As String)
                If Me._period_start_date <> value Then
                    Me._period_start_date = value
                End If
            End Set
        End Property

        Public Property period_end_date() As String
            Get
                Return Me._period_end_date
            End Get
            Set(ByVal value As String)
                If Me._period_end_date <> value Then
                    Me._period_end_date = value
                End If
            End Set
        End Property

        Public Property fee_code() As String
            Get
                Return Me._fee_code
            End Get
            Set(ByVal value As String)
                If Me._fee_code <> value Then
                    Me._fee_code = value
                End If
            End Set
        End Property

        Public Property bil_amt() As String
            Get
                Return Me._bil_amt
            End Get
            Set(ByVal value As String)
                If Me._bil_amt <> value Then
                    Me._bil_amt = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    ' ----- rgDetails -  Details Tab Part End -----

    ' ----- rgPayment - Payment Tab Part Begin -----

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindPaymentsTab(ByVal bil_rec_hdr_id As String, ByVal filterExpressions As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Payments)
        Dim conPayment As New OracleConnection
        Dim l_connstr As New ConnString
        conPayment.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdPayment As New OracleCommand
        Dim daPayment As New OracleDataAdapter
        Dim dsPayment As New DataSet
        Dim ReconPayment As New Payments
        Dim query As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim ReconPaymentList As New System.Collections.Generic.List(Of Payments)

        If HttpContext.Current.Session("username") Is Nothing Then
            ReconPayment = New Payments
            ReconPayment.ErrMsg = "Session Expired"
            ReconPaymentList.Add(ReconPayment)
            Return ReconPaymentList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "chk_date" Or expression.FieldName = "chk_void_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY chk_reg_id"
        End If

        Try
            conPayment.Open()
            query = " SELECT     " & _
                        " 			q.*     " & _
                        " 			, Count(*) OVER()                                   HeaderCnt     " & _
                        " 			, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                        " 			, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count " & _
                        " FROM  	 " & _
                        " 			(   " & _
                                    " SELECT  " & _
                                            " 	cr.chk_number  " & _
                                            "   , brcr.chk_reg_id " & _
                                            " 	, cr.chk_date  " & _
                                            " 	, cr.amount_chk  " & _
                                            " 	, cr.chk_void_date  " & _
                                            " 	, cr.amount_void  " & _
                                            " 	, cr.chk_bat_id  " & _
                                            " 	, ba.bnk_acc_code  " & _
                                            " 	, cs.chk_status  " & _
                                            " FROM  " & _
                                            " 	bill_recon_check_register brcr  " & _
                                            " 	JOIN check_register cr ON (cr.chk_reg_id=brcr.chk_reg_id)   " & _
                                            " 	LEFT JOIN bank_accounts ba ON (ba.bnk_acc_id=cr.bnk_acc_id)  " & _
                                            " 	JOIN check_status cs ON (cs.chk_status_id=cr.chk_status_id)  " & _
                                            " WHERE  " & _
                                            " 	brcr.bil_rec_hdr_id = " & bil_rec_hdr_id &
                                            " ORDER BY   " & _
                                            " 	brcr.chk_reg_id " & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            cmdPayment = New OracleCommand(query, conPayment)
            daPayment.SelectCommand = cmdPayment
            daPayment.Fill(dsPayment)

            For Each drPayment As DataRow In dsPayment.Tables(0).Rows
                ReconPayment = New Payments
                ReconPayment.chk_number = drPayment("chk_number").ToString

                If drPayment("chk_date").ToString <> "" Then
                    ReconPayment.chk_date = Format(drPayment("chk_date"), "MM-dd-yyyy")
                End If

                ReconPayment.amount_chk = String.Format("{0:n2}", drPayment("amount_chk"))

                If drPayment("chk_void_date").ToString <> "" Then
                    ReconPayment.chk_void_date = Format(drPayment("chk_void_date"), "MM-dd-yyyy")
                End If

                ReconPayment.amount_void = String.Format("{0:n2}", drPayment("amount_void"))
                ReconPayment.chk_bat_id = drPayment("chk_bat_id").ToString
                ReconPayment.chk_status = drPayment("chk_status").ToString
                ReconPayment.bnk_acc_code = drPayment("bnk_acc_code").ToString
                ReconPayment.RowCount = drPayment("HeaderCnt").ToString
                ReconPayment.ErrMsg = "SUCCESS"
                ReconPaymentList.Add(ReconPayment)
            Next

        Catch ex As Exception
            ReconPayment = New Payments
            ReconPayment.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ReconPaymentList.Add(ReconPayment)
        Finally
            dsPayment.Clear()
            daPayment.Dispose()
            cmdPayment.Dispose()
            conPayment.Close()
        End Try
        Return ReconPaymentList
    End Function

    Public Class Payments
        Private _chk_number As String
        Private _chk_date As String
        Private _amount_chk As String
        Private _chk_void_date As String
        Private _amount_void As String
        Private _chk_bat_id As String
        Private _bnk_acc_code As String
        Private _chk_status As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property chk_number() As String
            Get
                Return Me._chk_number
            End Get
            Set(ByVal value As String)
                If Me._chk_number <> value Then
                    Me._chk_number = value
                End If
            End Set
        End Property

        Public Property chk_date() As String
            Get
                Return Me._chk_date
            End Get
            Set(ByVal value As String)
                If Me._chk_date <> value Then
                    Me._chk_date = value
                End If
            End Set
        End Property

        Public Property amount_chk() As String
            Get
                Return Me._amount_chk
            End Get
            Set(ByVal value As String)
                If Me._amount_chk <> value Then
                    Me._amount_chk = value
                End If
            End Set
        End Property

        Public Property chk_void_date() As String
            Get
                Return Me._chk_void_date
            End Get
            Set(ByVal value As String)
                If Me._chk_void_date <> value Then
                    Me._chk_void_date = value
                End If
            End Set
        End Property

        Public Property amount_void() As String
            Get
                Return Me._amount_void
            End Get
            Set(ByVal value As String)
                If Me._amount_void <> value Then
                    Me._amount_void = value
                End If
            End Set
        End Property

        Public Property chk_bat_id() As String
            Get
                Return Me._chk_bat_id
            End Get
            Set(ByVal value As String)
                If Me._chk_bat_id <> value Then
                    Me._chk_bat_id = value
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

        Public Property chk_status() As String
            Get
                Return Me._chk_status
            End Get
            Set(ByVal value As String)
                If Me._chk_status <> value Then
                    Me._chk_status = value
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
    ' ----- rgPayment - Payment Tab Part End -----

    ' ----- rgActions - Actions Tab Part Begin -----

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindActions(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal bil_rec_hdr_id As String, ByVal filterExpressionsAsSQL As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ActionsTab)
        Dim conAction As New OracleConnection
        Dim l_connstr As New ConnString
        conAction.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdAction As New OracleCommand
        Dim daAction As New OracleDataAdapter
        Dim dsAction As New DataSet
        Dim ActionRecords As New ActionsTab
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim ActionRecordList As New System.Collections.Generic.List(Of ActionsTab)

        If HttpContext.Current.Session("username") Is Nothing Then
            ActionRecords = New ActionsTab
            ActionRecords.ErrMsg = "Session Expired"
            ActionRecordList.Add(ActionRecords)
            Return ActionRecordList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY last_name, first_name, ecs_plan_type "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            conAction.Open()
            query = " SELECT " & _
                        " * " & _
                    " FROM     " & _
                    " 	(   " & _
                        " SELECT     " & _
                        " 			q.*     " & _
                        " 			, Count(*) OVER()                                   HeaderCnt     " & _
                        " 			, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                        " 			, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count " & _
                        " FROM  	 " & _
                        " 			(   " & _
                                    " SELECT " & _
                                            " 	brd.bil_rec_dtl_id " & _
                                            " 	, brd.ecs_plan_type " & _
                                            " 	, brd.ssn " & _
                                            " 	, brd.last_name " & _
                                            " 	, brd.first_name " & _
                                            " 	, brd.ecs_coverage	 " & _
                                            " 	, brd.user_record_action " & _
                                            " 	, brd.user_action_status " & _
                                            " 	, brd.recon_comment " & _
                                            " 	, brd.ecs_cobra_flag " & _
                                            " 	, brd.action_resolver_comment " & _
                                            " 	, brcc.bil_rec_chg_code " & _
                                    " FROM " & _
                                            " 	bill_reconciliation_details brd " & _
                                            " 	LEFT JOIN bill_recon_change_codes brcc ON (brcc.bil_rec_chg_id = brd.bil_rec_chg_id) " & _
                                    " WHERE " & _
                                            " 	brd.bil_rec_hdr_id = " & bil_rec_hdr_id &
                                            " 	AND brd.user_record_action <> 'SYSTEM' " & _
                                    " ORDER BY  " & _
                                            " 	brd.last_name, brd.first_name, brd.ecs_plan_type " & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdAction = New OracleCommand(query, conAction)
            daAction.SelectCommand = cmdAction
            daAction.Fill(dsAction)

            For Each drAction As DataRow In dsAction.Tables(0).Rows
                ActionRecords = New ActionsTab
                ActionRecords.bil_rec_dtl_id = drAction("bil_rec_dtl_id").ToString
                ActionRecords.ecs_plan_type = drAction("ecs_plan_type").ToString
                ActionRecords.ssn = drAction("ssn").ToString
                ActionRecords.last_name = drAction("last_name").ToString
                ActionRecords.first_name = drAction("first_name").ToString
                ActionRecords.ecs_coverage = drAction("ecs_coverage").ToString
                ActionRecords.user_action_status = drAction("user_action_status").ToString
                ActionRecords.user_record_action = drAction("user_record_action").ToString
                ActionRecords.ecs_cobra_flag = drAction("ecs_cobra_flag").ToString
                ActionRecords.bil_rec_chg_code = drAction("bil_rec_chg_code").ToString
                ActionRecords.recon_comment = drAction("recon_comment").ToString
                ActionRecords.action_resolver_comment = drAction("action_resolver_comment").ToString
                ActionRecords.RowCount = drAction("HeaderCnt").ToString
                ActionRecords.ErrMsg = "SUCCESS"
                ActionRecordList.Add(ActionRecords)
            Next

        Catch ex As Exception
            ActionRecords = New ActionsTab
            ActionRecords.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ActionRecordList.Add(ActionRecords)
        Finally
            dsAction.Clear()
            daAction.Dispose()
            cmdAction.Dispose()
            conAction.Close()
        End Try
        Return ActionRecordList
    End Function

    Public Class ActionsTab
        Private _bil_rec_dtl_id As String
        Private _ecs_plan_type As String
        Private _ssn As String
        Private _last_name As String
        Private _first_name As String
        Private _ecs_coverage As String
        Private _user_record_action As String
        Private _user_action_status As String
        Private _recon_comment As String
        Private _ecs_cobra_flag As String
        Private _action_resolver_comment As String
        Private _bil_rec_chg_code As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property bil_rec_dtl_id() As String
            Get
                Return Me._bil_rec_dtl_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_dtl_id <> value Then
                    Me._bil_rec_dtl_id = value
                End If
            End Set
        End Property

        Public Property ecs_plan_type() As String
            Get
                Return Me._ecs_plan_type
            End Get
            Set(ByVal value As String)
                If Me._ecs_plan_type <> value Then
                    Me._ecs_plan_type = value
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

        Public Property last_name() As String
            Get
                Return Me._last_name
            End Get
            Set(ByVal value As String)
                If Me._last_name <> value Then
                    Me._last_name = value
                End If
            End Set
        End Property

        Public Property first_name() As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property ecs_coverage() As String
            Get
                Return Me._ecs_coverage
            End Get
            Set(ByVal value As String)
                If Me._ecs_coverage <> value Then
                    Me._ecs_coverage = value
                End If
            End Set
        End Property

        Public Property user_record_action() As String
            Get
                Return Me._user_record_action
            End Get
            Set(ByVal value As String)
                If Me._user_record_action <> value Then
                    Me._user_record_action = value
                End If
            End Set
        End Property

        Public Property user_action_status() As String
            Get
                Return Me._user_action_status
            End Get
            Set(ByVal value As String)
                If Me._user_action_status <> value Then
                    Me._user_action_status = value
                End If
            End Set
        End Property

        Public Property recon_comment() As String
            Get
                Return Me._recon_comment
            End Get
            Set(ByVal value As String)
                If Me._recon_comment <> value Then
                    Me._recon_comment = value
                End If
            End Set
        End Property

        Public Property ecs_cobra_flag() As String
            Get
                Return Me._ecs_cobra_flag
            End Get
            Set(ByVal value As String)
                If Me._ecs_cobra_flag <> value Then
                    Me._ecs_cobra_flag = value
                End If
            End Set
        End Property

        Public Property action_resolver_comment() As String
            Get
                Return Me._action_resolver_comment
            End Get
            Set(ByVal value As String)
                If Me._action_resolver_comment <> value Then
                    Me._action_resolver_comment = value
                End If
            End Set
        End Property

        Public Property bil_rec_chg_code() As String
            Get
                Return Me._bil_rec_chg_code
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_chg_code <> value Then
                    Me._bil_rec_chg_code = value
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

    ' ----- rgActions - Actions Tab Part End -----

    ' ----- rgHistory - History Tab Part Begin -----

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindHistoryTab(ByVal bil_rec_hdr_id As String, ByVal filterExpressions As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of History)
        Dim conHistory As New OracleConnection
        Dim l_connstr As New ConnString
        conHistory.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdHistory As New OracleCommand
        Dim daHistory As New OracleDataAdapter
        Dim dsHistory As New DataSet
        Dim ReconHistory As New History
        Dim query As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim ReconHistoryList As New System.Collections.Generic.List(Of History)

        If HttpContext.Current.Session("username") Is Nothing Then
            ReconHistory = New History
            ReconHistory.ErrMsg = "Session Expired"
            ReconHistoryList.Add(ReconHistory)
            Return ReconHistoryList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "time_stamp" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = l_filterExpression.Replace("TIME_STAMP", "TRUNC(TIME_STAMP)")
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY time_stamp, bil_rec_his_id "
        End If

        Try
            conHistory.Open()
            query = " SELECT     " & _
                        " 			q.*     " & _
                        " 			, Count(*) OVER()                                   HeaderCnt     " & _
                        " 			, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                        " 			, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count " & _
                        " FROM  	 " & _
                        " 			(   " & _
                                    " SELECT " & _
                                        " 	brhh.bil_rec_his_id    " & _
                                        " 	, brhh.time_stamp " & _
                                        " 	, brhh.status " & _
                                        " 	, brhh.created_by " & _
                                    " FROM " & _
                                        " 	bill_recon_hdr_histories brhh " & _
                                    " WHERE " & _
                                        " 	brhh.bil_rec_hdr_id = " & bil_rec_hdr_id &
                                    " ORDER BY  " & _
                                        " 	brhh.time_stamp, brhh.bil_rec_his_id " & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            cmdHistory = New OracleCommand(query, conHistory)
            daHistory.SelectCommand = cmdHistory
            daHistory.Fill(dsHistory)

            For Each drHistory As DataRow In dsHistory.Tables(0).Rows
                ReconHistory = New History
                ReconHistory.bil_rec_his_id = drHistory("bil_rec_his_id").ToString

                If drHistory("time_stamp").ToString <> "" Then
                    ReconHistory.time_stamp = Format(drHistory("time_stamp"), "MM-dd-yyyy hh:mm:ss tt")
                End If

                ReconHistory.status = drHistory("status").ToString
                ReconHistory.created_by = drHistory("created_by").ToString

                ReconHistory.RowCount = drHistory("HeaderCnt").ToString
                ReconHistory.ErrMsg = "SUCCESS"
                ReconHistoryList.Add(ReconHistory)
            Next

        Catch ex As Exception
            ReconHistory = New History
            ReconHistory.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ReconHistoryList.Add(ReconHistory)
        Finally
            dsHistory.Clear()
            daHistory.Dispose()
            cmdHistory.Dispose()
            conHistory.Close()
        End Try
        Return ReconHistoryList
    End Function

    Public Class History
        Private _bil_rec_his_id As String
        Private _time_stamp As String
        Private _status As String
        Private _created_by As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property bil_rec_his_id() As String
            Get
                Return Me._bil_rec_his_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_his_id <> value Then
                    Me._bil_rec_his_id = value
                End If
            End Set
        End Property

        Public Property time_stamp() As String
            Get
                Return Me._time_stamp
            End Get
            Set(ByVal value As String)
                If Me._time_stamp <> value Then
                    Me._time_stamp = value
                End If
            End Set
        End Property

        Public Property created_by() As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If Me._created_by <> value Then
                    Me._created_by = value
                End If
            End Set
        End Property

        Public Property status() As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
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

    ' ----- rgHistory - History Tab Part End -----

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
