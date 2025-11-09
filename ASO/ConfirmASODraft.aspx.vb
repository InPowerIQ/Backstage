'================================================================================================================================
' Purpose : To Confirm ASO Draft
' -------------------------------------------------------------------------------------------------------------------------------
'  Who               When            What
''--------          -------         -------
'' Revathi.G        29-Oct-15       Intial
'' Vigneshwari
'' 
'' Prem             07.Oct.2016     Revisit change link connection in asp.side 
''
'' Ramsekar.K       04-Apr-2017     Client Side Conversion.
''
'' Vijaya Vaishnavi 17-Oct-2017     Modified if condition (parseFloat) in rbConfirm_OnClientClicking function
''
'' Saranya R        25-Mar-2020     Changed DataType from Varchar to Char for output parameter - ODAC Cloud Migration 12.2
'' ==============================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports System.Collections.Generic

Partial Class ASO_ConfirmASODraft
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbConfirm.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAsoServiceHdrs(ByVal filterExpressionAsSQL As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AsoServiceHdrs)
        Dim conHdrs As New OracleConnection
        Dim l_connstr As New ConnString
        conHdrs.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdHdrs As New OracleCommand
        Dim daHdrs As New OracleDataAdapter
        Dim dsHdrs As New DataSet
        Dim AsoHdrs As New AsoServiceHdrs
        Dim queryHdrs As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim AsoHdrsList As New System.Collections.Generic.List(Of AsoServiceHdrs)

        If HttpContext.Current.Session("username") Is Nothing Then
            AsoHdrs = New AsoServiceHdrs
            AsoHdrs.ErrMsg = "Session Expired"
            AsoHdrsList.Add(AsoHdrs)
            Return AsoHdrsList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "payroll_date" Or expression.FieldName = "edas_draft_date" Or expression.FieldName = "pay_prov_draft_date" Then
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
            l_sortExpressions = " ORDER BY edas_draft_date, payroll_date "
        End If

        Try
            conHdrs.Open()

            queryHdrs = " SELECT     " & _
                        " 		q.*     " & _
                        " 		, Count(*) OVER()                                   HeaderCnt   " & _
                        " 		, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum        " & _
                        " 		, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count  " & _
                        " FROM  	 " & _
                        " 			(   " & _
                                        " SELECT	" & _
                                        " 	gash.grp_aso_hdr_id	        " & _
                                        " 	, gash.payroll_date	        " & _
                                        " 	, gash.remarks	            " & _
                                        " 	, gash.edas_draft_date	    " & _
                                        " 	, gash.pay_prov_draft_date	" & _
                                        " 	, gash.description	        " & _
                                        " 	, gash.status	            " & _
                                        " 	, g.name	    grp_name	" & _
                                        " 	, g.grp_num	                " & _
                                        " FROM	    " & _
                                        " 	group_aso_service_hdrs	gash   	    " & _
                                        " 	JOIN groups 		g   	ON (g.grp_id = gash.grp_id )	" & _
                                        " WHERE	    " & _
                                        " 	gash.grp_aso_hdr_id 	    " & _
                                        " 	IN(                         " & _
                                        " 		SELECT 	" & _
                                        " 			t.grp_aso_hdr_id 	" & _
                                        " 		FROM 	" & _
                                        " 			group_aso_service_txns t,   " & _
                                        " 			group_aso_services s, 	    " & _
                                        " 			aso_service_status st  	    " & _
                                        " 		WHERE	" & _
                                        " 			s.grp_aso_id = t.grp_aso_id 	" & _
                                        " 			AND s.draft_by_edas = 'Y'	    " & _
                                        " 			AND t.aso_srv_sta_id = st.aso_srv_sta_id 	        " & _
                                        " 			AND st.aso_status_code = 'APPROVED'	    " & _
                                        " 	) 	" & _
                                        " 	AND gash.status = 'IN-PROCESS'	    " & _
                                        " ORDER BY	    " & _
                                        " 	edas_draft_date, payroll_date	" & _
                        "           ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            cmdHdrs = New OracleCommand(queryHdrs, conHdrs)
            daHdrs.SelectCommand = cmdHdrs
            daHdrs.Fill(dsHdrs)

            For Each drHdrs As DataRow In dsHdrs.Tables(0).Rows
                AsoHdrs = New AsoServiceHdrs
                AsoHdrs.grp_aso_hdr_id = drHdrs("grp_aso_hdr_id").ToString

                If drHdrs("payroll_date").ToString <> "" Then
                    AsoHdrs.payroll_date = Format(drHdrs("payroll_date"), "MM-dd-yyyy")
                End If

                If drHdrs("edas_draft_date").ToString <> "" Then
                    AsoHdrs.edas_draft_date = Format(drHdrs("edas_draft_date"), "MM-dd-yyyy")
                End If

                If drHdrs("pay_prov_draft_date").ToString <> "" Then
                    AsoHdrs.pay_prov_draft_date = Format(drHdrs("pay_prov_draft_date"), "MM-dd-yyyy")
                End If

                AsoHdrs.remarks = drHdrs("remarks").ToString
                AsoHdrs.description = drHdrs("description").ToString
                AsoHdrs.status = drHdrs("status").ToString
                AsoHdrs.grp_name = drHdrs("grp_name").ToString
                AsoHdrs.grp_num = drHdrs("grp_num").ToString
                AsoHdrs.RowCount = drHdrs("HeaderCnt").ToString
                AsoHdrs.ErrMsg = "SUCCESS"
                AsoHdrsList.Add(AsoHdrs)
            Next

        Catch ex As Exception
            AsoHdrs = New AsoServiceHdrs
            AsoHdrs.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AsoHdrsList.Add(AsoHdrs)
        Finally
            dsHdrs.Clear()
            daHdrs.Dispose()
            cmdHdrs.Dispose()
            conHdrs.Close()
        End Try

        Return AsoHdrsList
    End Function

    Public Class AsoServiceHdrs
        Private _grp_aso_hdr_id As String
        Private _payroll_date As String
        Private _remarks As String
        Private _edas_draft_date As String
        Private _pay_prov_draft_date As String
        Private _description As String
        Private _status As String
        Private _grp_num As String
        Private _grp_name As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property grp_aso_hdr_id() As String
            Get
                Return Me._grp_aso_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._grp_aso_hdr_id <> value Then
                    Me._grp_aso_hdr_id = value
                End If
            End Set
        End Property

        Public Property payroll_date() As String
            Get
                Return Me._payroll_date
            End Get
            Set(ByVal value As String)
                If Me._payroll_date <> value Then
                    Me._payroll_date = value
                End If
            End Set
        End Property

        Public Property remarks() As String
            Get
                Return Me._remarks
            End Get
            Set(ByVal value As String)
                If Me._remarks <> value Then
                    Me._remarks = value
                End If
            End Set
        End Property

        Public Property edas_draft_date() As String
            Get
                Return Me._edas_draft_date
            End Get
            Set(ByVal value As String)
                If Me._edas_draft_date <> value Then
                    Me._edas_draft_date = value
                End If
            End Set
        End Property

        Public Property pay_prov_draft_date() As String
            Get
                Return Me._pay_prov_draft_date
            End Get
            Set(ByVal value As String)
                If Me._pay_prov_draft_date <> value Then
                    Me._pay_prov_draft_date = value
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
    Public Shared Function GetAsoServiceTxns(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal grp_aso_hdr_id As String, ByVal filterExpressions As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AsoServiceTxns)
        Dim conTxns As New OracleConnection
        Dim l_connstr As New ConnString
        conTxns.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdTxns As New OracleCommand
        Dim daTxns As New OracleDataAdapter
        Dim dsTxns As New DataSet
        Dim AsoTxns As New AsoServiceTxns
        Dim query As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim AsoTxnsList As New System.Collections.Generic.List(Of AsoServiceTxns)
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            AsoTxns = New AsoServiceTxns
            AsoTxns.ErrMsg = "Session Expired"
            AsoTxnsList.Add(AsoTxns)
            Return AsoTxnsList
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
            l_sortExpressions = " ORDER BY grp_aso_txn_id "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            conTxns.Open()
            query = " SELECT    " & _
                            " * " & _
                    " FROM      " & _
                            " ( " & _
                                " SELECT	" & _
                                    " 	q.*	    " & _
                                    " 	, Count(*) OVER()                                   HeaderCnt	    " & _
                                    " 	, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum      	    " & _
                                    " 	, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count	    " & _
                                    " 	, SUM(service_amount) OVER ()                       TotalAmount  	" & _
                                    " FROM  	" & _
                                    " 	(	    " & _
                                    " 	SELECT	" & _
                                    " 		gast.service_amount			                    	" & _
                                    " 		, gast.remarks				                   	    " & _
                                    " 		, gast.grp_aso_txn_id				              	" & _
                                    " 		, gas.draft_by_edas			                   	    " & _
                                    " 		, gas.draft_by_payroll_provider		   	            " & _
                                    " 		, gas.paid_out				                   	    " & _
                                    " 		, ast.aso_code				                        " & _
                                    " 		, ass.aso_status_code			                	" & _
                                    " 	FROM	" & _
                                    " 		group_aso_service_txns	  gast	    " & _
                                    " 		JOIN group_aso_services   gas    ON ( gas.grp_aso_id = gast.grp_aso_id )	    " & _
                                    " 		JOIN aso_service_types    ast    ON ( ast.ast_id = gas.ast_id )	                " & _
                                    " 		JOIN aso_service_status   ass    ON ( ass.aso_srv_sta_id = gast.aso_srv_sta_id)	" & _
                                    " 	WHERE	" & _
                                    " 		gast.grp_aso_hdr_id = " & grp_aso_hdr_id &
                                    " 		AND gast.grp_aso_id 	            " & _
                                    " 		IN(	" & _
                                    " 			SELECT 	                        " & _
                                    " 				grp_aso_id 	                " & _
                                    " 			FROM 	" & _
                                    " 				group_aso_services 	        " & _
                                    " 			WHERE 	" & _
                                    " 				grp_aso_id = gast.grp_aso_id 	" & _
                                    " 				AND gas.draft_by_edas ='Y' )	" & _
                                    " 	) q WHERE 1 = 1 " & l_filterExpression.ToUpper & _
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdTxns = New OracleCommand(query, conTxns)
            daTxns.SelectCommand = cmdTxns
            daTxns.Fill(dsTxns)

            For Each drTxns As DataRow In dsTxns.Tables(0).Rows
                AsoTxns = New AsoServiceTxns
                AsoTxns.grp_aso_txn_id = drTxns("grp_aso_txn_id").ToString
                AsoTxns.aso_code = drTxns("aso_code").ToString
                AsoTxns.service_amount = String.Format("{0:n2}", drTxns("service_amount"))
                AsoTxns.remarks = drTxns("remarks").ToString
                AsoTxns.draft_by_edas = drTxns("draft_by_edas").ToString
                AsoTxns.draft_by_payroll_provider = drTxns("draft_by_payroll_provider").ToString
                AsoTxns.paid_out = drTxns("paid_out").ToString
                AsoTxns.aso_status_code = drTxns("aso_status_code").ToString
                AsoTxns.TotalAmount = String.Format("{0:n2}", drTxns("TotalAmount"))
                AsoTxns.RowCount = drTxns("HeaderCnt").ToString
                AsoTxns.ErrMsg = "SUCCESS"
                AsoTxnsList.Add(AsoTxns)
            Next

        Catch ex As Exception
            AsoTxns = New AsoServiceTxns
            AsoTxns.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AsoTxnsList.Add(AsoTxns)
        Finally
            dsTxns.Clear()
            daTxns.Dispose()
            cmdTxns.Dispose()
            conTxns.Close()
        End Try
        Return AsoTxnsList
    End Function

    Public Class AsoServiceTxns
        Private _grp_aso_txn_id As String
        Private _service_amount As String
        Private _remarks As String
        Private _draft_by_edas As String
        Private _draft_by_payroll_provider As String
        Private _paid_out As String
        Private _aso_code As String
        Private _aso_status_code As String
        Private _TotalAmount As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property grp_aso_txn_id() As String
            Get
                Return Me._grp_aso_txn_id
            End Get
            Set(ByVal value As String)
                If Me._grp_aso_txn_id <> value Then
                    Me._grp_aso_txn_id = value
                End If
            End Set
        End Property

        Public Property service_amount() As String
            Get
                Return Me._service_amount
            End Get
            Set(ByVal value As String)
                If Me._service_amount <> value Then
                    Me._service_amount = value
                End If
            End Set
        End Property

        Public Property remarks() As String
            Get
                Return Me._remarks
            End Get
            Set(ByVal value As String)
                If Me._remarks <> value Then
                    Me._remarks = value
                End If
            End Set
        End Property

        Public Property draft_by_edas() As String
            Get
                Return Me._draft_by_edas
            End Get
            Set(ByVal value As String)
                If Me._draft_by_edas <> value Then
                    Me._draft_by_edas = value
                End If
            End Set
        End Property

        Public Property draft_by_payroll_provider() As String
            Get
                Return Me._draft_by_payroll_provider
            End Get
            Set(ByVal value As String)
                If Me._draft_by_payroll_provider <> value Then
                    Me._draft_by_payroll_provider = value
                End If
            End Set
        End Property

        Public Property paid_out() As String
            Get
                Return Me._paid_out
            End Get
            Set(ByVal value As String)
                If Me._paid_out <> value Then
                    Me._paid_out = value
                End If
            End Set
        End Property

        Public Property aso_code() As String
            Get
                Return Me._aso_code
            End Get
            Set(ByVal value As String)
                If Me._aso_code <> value Then
                    Me._aso_code = value
                End If
            End Set
        End Property

        Public Property aso_status_code() As String
            Get
                Return Me._aso_status_code
            End Get
            Set(ByVal value As String)
                If Me._aso_status_code <> value Then
                    Me._aso_status_code = value
                End If
            End Set
        End Property

        Public Property TotalAmount() As String
            Get
                Return Me._TotalAmount
            End Get
            Set(ByVal value As String)
                If Me._TotalAmount <> value Then
                    Me._TotalAmount = value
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
    Public Shared Function UpdateRemarks(ByVal grp_aso_hdr_id As String, ByVal rtbRemarks As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim UpdateQuery As String = " BEGIN         " & _
                                        " 	UPDATE      " & _
                                        " 		group_Aso_service_hdrs      " & _
                                        " 	SET         " & _
                                        " 		remarks = :P_REMARKS        " & _
                                        " 	WHERE       " & _
                                        " 		grp_aso_hdr_id  = :P_GRP_ASO_HDR_ID ;           " & _
                                        " 		:P_MESSAGE := 'SUCCESS' ;   " & _
                                        " EXCEPTION     " & _
                                        " 	WHEN OTHERS THEN                " & _
                                        " 	:P_MESSAGE := 'ERROR IN UPDATING -  ' || SQLERRM;   " & _
                                        " 	ROLLBACK;   " & _
                                        " END ; "

            cmd = New OracleCommand(UpdateQuery, con)
            cmd.Parameters.Add("P_REMARKS", OracleType.VarChar, 255).Value = rtbRemarks
            cmd.Parameters.Add("P_GRP_ASO_HDR_ID", OracleType.Number, 10).Value = grp_aso_hdr_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ConfirmASODraft(ByVal grp_aso_hdr_id As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim ConfirmAsoQuery As String = " DECLARE   " & _
                                                  " l_aso_draft_sta_id  VARCHAR2(10) ;       " & _
                                                  " l_aso_Pay_sta_id    VARCHAR2(10) ;       " & _
                                                  " l_err_point         NUMBER := 0  ;       " & _
                                            " BEGIN     " & _
                                                  " l_err_point := 1 ;          " & _
                                                  " SELECT  " & _
                                                        " aso_srv_sta_id        " & _
                                                  " INTO    " & _
                                                        " l_aso_draft_sta_id    " & _
                                                  " FROM    " & _
                                                        " aso_service_status    " & _
                                                  " WHERE   " & _
                                                        " aso_status_code = 'ASODRAFT' ;    " & _
                                            " /* Update the records */          " & _
                                                  " l_err_point := 2 ;          " & _
                                                  " UPDATE  " & _
                                                        " group_aso_service_txns gast       " & _
                                                  " SET     " & _
                                                        " aso_srv_sta_id = l_aso_draft_sta_id " & _
                                                  " WHERE   " & _
                                                        " grp_aso_hdr_id = " & grp_aso_hdr_id & _
                                                        " AND grp_aso_id IN ( " & _
                                                                              " SELECT  " & _
                                                                                    " grp_aso_id            " & _
                                                                              " FROM    " & _
                                                                                    " group_aso_services    " & _
                                                                              " WHERE   " & _
                                                                                    " grp_aso_id = gast.grp_aso_id  " & _
                                                                                    " AND draft_by_edas='Y' );      " & _
                                            " /* added for updating PAY status */       " & _
                                            " /* For some reason the trigger is not working */ " & _
                                                  " l_err_point := 3 ;          " & _
                                                  " SELECT  " & _
                                                        " aso_srv_sta_id        " & _
                                                  " INTO    " & _
                                                        " l_aso_pay_sta_id      " & _
                                                  " FROM    " & _
                                                        " aso_service_status    " & _
                                                  " WHERE   " & _
                                                        " aso_status_code = 'PAY' ;     " & _
                                            " /* Update the records */          " & _
                                                  " l_err_point := 4 ;          " & _
                                                  " UPDATE  " & _
                                                        " group_aso_service_txns gast   " & _
                                                  " SET     " & _
                                                        " aso_srv_sta_id = l_aso_pay_sta_id     " & _
                                                  " WHERE " & _
                                                        " grp_aso_hdr_id = " & grp_aso_hdr_id & _
                                                        " AND grp_aso_id IN ( " & _
                                                                              " SELECT  " & _
                                                                                    " grp_aso_id    " & _
                                                                              " FROM    " & _
                                                                                    " group_aso_services " & _
                                                                              " WHERE   " & _
                                                                                    " grp_aso_id = gast.grp_aso_id  " & _
                                                                                    " AND paid_out ='Y' );  " & _
                                            " COMMIT ;      " & _
                                            "   :P_MESSAGE := 'SUCCESS' ;   " & _
                                            " EXCEPTION     " & _
                                            "   WHEN OTHERS THEN            " & _
                                            "   :P_MESSAGE := 'Error ' || l_err_point || ' in ConfirmASODraft - ' || SQLERRM ; " & _
                                            "   ROLLBACK ;  " & _
                                            " END ; "

            cmd = New OracleCommand(ConfirmAsoQuery, con)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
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
