'================================================================================================================================
''   Who                        When                 What  
'' ----------                   -----------          ----------------------------
''  M.H.Kavitha,
''  C.S.Priyanka,K.Jusmitha     09-Jul-2018        Initial
''
''  J.Bilal                     12-Nov-2018        Changed Report path calling from New Server

''  J.Bilal                     01-Jan-2019        Changed the report calling page methods. 

''  J.Bilal                     12-Feb-2019        Changed Destination Format As xlsx Instead Of xls.
''
''  Sruthi V                    25-Apr-2019        Removed repr_recp_bch_id, repr_recp_id while updating the receipt.
''
''  Naveen Kumar K              02-May-2019        Fixed validation issue for Group, Applied and Writeoff Amount. 
'' 
''  Yohapriyadharshni S         27-Sep-2019        Changes made For View Repricing Invoice - Hide the Cancel invoice buttton and check box column in grid.
''
''  Pavithra D,                 18-Sep-2019        Added Attachment in Receipt Batches Tab.
''   Sathish Kumar S                               Added Writeoff Memo,Memo Columns in Apply receipt tab.
''                                                 Added attachments and writeoff memo in Query Receipt Tab
''                                                 Added Writeoff memo, Cancel Reason,Last Updated By, attachment Column in Query Invoice Tab.
''                                                 Added Cancel Invoice tab.
''
'' Pavithra D                   08-Oct-2019        Changed caption Writeoff Memo to Memo in Query Receipt, Query Invoice and Cancel Invoice tabs.
''                                                 Removed Receipt memo column in Apply Receipt Tab.
''
'' Sathish Kumar S              16-Oct-2019        Added PrintButton in Receipt Batches Tab. 
''
'' KKSri                        25-Mar-2020        Change datatype from 'varchar' to char for oracleparameters with OUTPUT
''
'================================================================================================================================

Imports Telerik.Web.UI
Imports System.IO
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Collections.Generic
Imports ReportsWS

Partial Class PM_RepricingInvoiceReceipts
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If Request("Context") = "View" Then
            hfView.Value = "View"
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbBatchFind.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    '--------------------------- Find ReceiptsGrid --------------------------------------------------------------
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetFindReceiptBatches(ByVal sortExpression As String, ByVal filterExpression As String, ByVal pageIndex As Int16, ByVal pageSize As Int16) As Generic.List(Of ReceiptBatches)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim RecBatList As New System.Collections.Generic.List(Of ReceiptBatches)
        Dim daReceiptBatches As New OracleDataAdapter
        Dim dsReceiptBatches As New DataSet
        Dim l_rec_batches As New ReceiptBatches
        Dim fromRecNo, toRecNo As Int16

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_rec_batches = New ReceiptBatches
            l_rec_batches.ErrMsg = "Session Expired"
            RecBatList.Add(l_rec_batches)
            Return RecBatList
        End If

        If sortExpression = "" Then
            sortExpression = " batch_date desc "
        End If
        If filterExpression <> "" Then
            filterExpression = " AND  " & filterExpression
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            query = " SELECT * FROM ( " &
                        " SELECT " &
                            " q.* " &
                            " , ROW_NUMBER() OVER ( ORDER BY " & sortExpression & " ) rnum " &
                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                        " FROM ( " &
                            " SELECT " &
                                "  rb.repr_recp_bch_id " &
                                " ,rb.batch_date " &
                                " ,rb.description " &
                            " FROM " &
                                " repricing_receipt_batches rb " &
                        " ) q WHERE 1 = 1 " & filterExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            con.Open()
            cmd = New OracleCommand(query, con)
            daReceiptBatches.SelectCommand = cmd
            daReceiptBatches.Fill(dsReceiptBatches)
            For Each drRecBatch As DataRow In dsReceiptBatches.Tables(0).Rows
                l_rec_batches = New ReceiptBatches
                l_rec_batches.repr_recp_bch_id = drRecBatch("repr_recp_bch_id")
                l_rec_batches.description = drRecBatch("description").ToString
                l_rec_batches.batch_date = Format(drRecBatch("batch_date"), "MM-dd-yyyy").ToString
                l_rec_batches.RowCount = drRecBatch("rows_count")
                l_rec_batches.ErrMsg = "SUCCESS"
                RecBatList.Add(l_rec_batches)
            Next
        Catch ex As Exception
            l_rec_batches = New ReceiptBatches
            l_rec_batches.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RecBatList.Add(l_rec_batches)
        Finally
            daReceiptBatches.Dispose()
            dsReceiptBatches.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return RecBatList
    End Function
    Public Class ReceiptBatches
        Private _repr_recp_bch_id As String
        Private _description As String
        Private _batch_date As String
        Private _RowCount As Int32
        Private _ErrMsg As String

        Public Property repr_recp_bch_id As String
            Get
                Return Me._repr_recp_bch_id
            End Get
            Set(ByVal value As String)
                If Me._repr_recp_bch_id <> value Then
                    Me._repr_recp_bch_id = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return _description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property batch_date As String
            Get
                Return Me._batch_date
            End Get
            Set(ByVal value As String)
                If Me._batch_date <> value Then
                    Me._batch_date = value
                End If
            End Set
        End Property

        Public Property RowCount() As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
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
    '---------------------------- Receipts batch  ------------------------------------------------

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReceiptBatches(ByVal recBatId As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim dr As OracleDataReader
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "ERROR|Session Expired"
        End If


        Try
            con.Open()
            query = " SELECT " &
                                "  rrb.batch_date           recbatdate  " &
                                " ,rrb.repr_recp_bch_id     recbatid    " &
                                " ,rrb.description          description " &
                    " FROM " &
                                " repricing_receipt_batches  rrb " &
                    " WHERE " &
                                " repr_recp_bch_id = " & recBatId

            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("recbatdate").ToString + "|" + dr("description").ToString
                dr.Close()
            End If

        Catch ex As Exception
            result = "ERROR |" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function
    '------------------------- Get Receipts--------------------------------------

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReceipts(ByVal recBatId As String, ByVal sortExp As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of BatchReceipt)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim BatchReceipt As New System.Collections.Generic.List(Of BatchReceipt)
        Dim l_batRec As New BatchReceipt
        Dim query As String = String.Empty, filterExpVal As String
        Dim l_filterExp As String = ""
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim sortexpression As String


        sortexpression = "ORDER BY " & If(sortExp = String.Empty, "g.name, repr_recp_id", sortExp)

        For Each expression As GridFilterExpression In filterExpression

            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If

            filterExpVal = wsBackStage.GetFilterExpression(expression)

            If filterExpVal <> "" Then

                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal.ToUpper
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next

        Try
            query = " SELECT					    " &
                    "	rr.repr_recp_id				" &
                    "	, rr.memo				    " &
                    "	, rr.payment_type	 		" &
                    "	, rr.document_num			" &
                    "	, rr.amount				    " &
                    "	, rr.repr_recp_bch_id		" &
                    "   , g.grp_num                 " &
                    "   , g.name                    " &
                    "   , g.grp_id                  " &
                    "   , DECODE(( SELECT COUNT(*) FROM  applied_repr_invoices ari WHERE ari.repr_recp_id = rr.repr_recp_id AND ari.applied_amount <> 0 ), 0, 'N', 'Y') AppFlag " &
                    " FROM						    " &
                    "	repricing_receipts 	rr		" &
                    "	JOIN repricing_receipt_batches		rrb ON (rr.repr_recp_bch_id = rrb.repr_recp_bch_id)	" &
                    "	JOIN groups	g	ON (rr.grp_id = g.grp_id)						                        " &
                    " WHERE						                                                                " &
                    "	rrb.repr_recp_bch_id = " & recBatId & l_filterExp.ToUpper & sortexpression

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each drRec As DataRow In ds.Tables(0).Rows
                l_batRec = New BatchReceipt
                l_batRec.repr_recp_id = drRec("repr_recp_id").ToString
                l_batRec.name = drRec("name").ToString
                l_batRec.grp_num = drRec("grp_num").ToString
                l_batRec.grp_id = drRec("grp_id").ToString
                l_batRec.AppFlag = drRec("AppFlag").ToString
                l_batRec.document_num = drRec("document_num").ToString
                l_batRec.payment_type = drRec("payment_type").ToString
                l_batRec.amount = String.Format("{0:n2}", drRec("amount")).ToString
                l_batRec.memo = drRec("memo").ToString
                If drRec("memo").ToString <> "" Then
                    l_batRec.memo = drRec("memo").ToString
                Else
                    l_batRec.memo = " "
                End If
                l_batRec.repr_recp_bch_id = drRec("repr_recp_bch_id").ToString
                l_batRec.ErrMsg = "SUCCESS"
                BatchReceipt.Add(l_batRec)
            Next

        Catch ex As Exception
            l_batRec = New BatchReceipt
            l_batRec.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BatchReceipt.Add(l_batRec)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return BatchReceipt
    End Function
    '------------------------- Receipts batch Insert, Update --------------------------------------

    <WebMethod(EnableSession:=True)>
    Public Shared Function Ins_Upd_Del_ReceiptsBatch(ByVal mode As String, ByVal recBatId As String, ByVal recBatDate As String, ByVal desc As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_bch_id As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim query As String = ""
        Dim msg As New OracleParameter
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            query = "BEGIN										                    " &
                    "	IF :P_MODE = 'INSERT' THEN						            " &
                    "			INSERT INTO						                    " &
                    "				repricing_receipt_batches(				        " &
                    "					batch_date				                    " &
                    "					, description				                " &
                    "				)						                        " &
                    "			VALUES(							                    " &
                    "				:P_BATCH_DATE					                " &
                    "				, :P_DESCRIPTION					            " &
                    "				)						                        " &
                    "			RETURNING						                    " &
                    "				repr_recp_bch_id					            " &
                    "			INTO							                    " &
                    "				:P_REPR_RECP_BCH_ID ;				            " &
                    "	ELSIF :P_MODE = 'UPDATE' THEN						        " &
                    "			UPDATE							                    " &
                    "				repricing_receipt_batches				        " &
                    "			SET							                        " &
                    "				batch_date 	= :P_BATCH_DATE			            " &
                    "				, description	= :P_DESCRIPTION		        " &
                    "			WHERE							                    " &
                    "				repr_recp_bch_id = :P_REPR_RECP_BCH_ID ;		" &
                    "	ELSIF :P_MODE = 'DELETE' THEN						        " &
                    "			DELETE FROM repricing_receipt_batches WHERE repr_recp_bch_id = :P_REPR_RECP_BCH_ID ;		" &
                    "	END IF ;									                " &
                    "	:P_MESSAGE := 'SUCCESS' ;							        " &
                    " EXCEPTION									                    " &
                    "	WHEN OTHERS THEN							                " &
                    "		:P_MESSAGE := 'PROBLEM IN MANAGING  REPRICING_RECEIPT_BATCHES - ' || SQLERRM ;		" &
                    "		ROLLBACK ;							                    " &
                    " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_bch_id = New OracleParameter("P_REPR_RECP_BCH_ID", OracleType.Number, 10)
            l_bch_id.Direction = ParameterDirection.InputOutput
            If recBatId = "" Then
                l_bch_id.Value = DBNull.Value
            Else
                l_bch_id.Value = recBatId
            End If
            cmd.Parameters.Add(l_bch_id)


            If recBatDate <> "" Then
                cmd.Parameters.Add("P_BATCH_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(recBatDate), "MM-dd-yyyy")
            Else
                cmd.Parameters.Add("P_BATCH_DATE", OracleType.DateTime).Value = DBNull.Value
            End If


            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 80).Value = desc
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000) ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + l_bch_id.Value.ToString + "|" + mode
            Else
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
    Public Class BatchReceipt
        Private _repr_recp_id As String
        Private _name As String
        Private _grp_num As String
        Private _AppFlag As String
        Private _grp_id As String
        Private _document_num As String
        Private _payment_type As String
        Private _amount As String
        Private _memo As String
        Private _RowCount As Integer
        Private _ErrMsg As String
        Private _repr_recp_bch_id As String

        Public Property repr_recp_id As String
            Get
                Return _repr_recp_id
            End Get
            Set(ByVal value As String)
                If Me._repr_recp_id <> value Then
                    Me._repr_recp_id = value
                End If
            End Set
        End Property
        Public Property name As String
            Get
                Return _name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property
        Public Property grp_num As String
            Get
                Return _grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property
        Public Property AppFlag As String
            Get
                Return _AppFlag
            End Get
            Set(ByVal value As String)
                If Me._AppFlag <> value Then
                    Me._AppFlag = value
                End If
            End Set

        End Property

        Public Property grp_id As String
            Get
                Return _grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property document_num As String
            Get
                Return _document_num
            End Get
            Set(ByVal value As String)
                If Me._document_num <> value Then
                    Me._document_num = value
                End If
            End Set
        End Property

        Public Property payment_type As String
            Get
                Return _payment_type
            End Get
            Set(ByVal value As String)
                If Me._payment_type <> value Then
                    Me._payment_type = value
                End If
            End Set
        End Property

        Public Property amount As String
            Get
                Return _amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property

        Public Property memo As String
            Get
                Return _memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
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
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property


        Public Property repr_recp_bch_id As String
            Get
                Return _repr_recp_bch_id
            End Get
            Set(ByVal value As String)
                If Me._repr_recp_bch_id <> value Then
                    Me._repr_recp_bch_id = value
                End If
            End Set
        End Property

    End Class

    ''------------------------Insert,Update,Delete For Receipt -----------------------------------------------------

    <WebMethod(EnableSession:=True)>
    Public Shared Function InsertUpdateDeleteReceipt(ByVal ReceiptsBatchXML As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim query As String = ""
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = trans
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(ReceiptsBatchXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            query = " DECLARE	                                                                                                        " &
                "	l_err_point		NUMBER := 0 ;                                                                                       " &
                " BEGIN                                                                                                                 " &
                "	l_err_point := 1 ;                                                                                                  " &
                "	FOR dtls_rec IN                                                                                                     " &
                "	(	                                                                                                                " &
                "		SELECT	                                                                                                        " &
                "			 TRIM (EXTRACTVALUE (VALUE (X), '/Dtl/mode')) 		txn_mode	                                            " &
                "			, TRIM (EXTRACTVALUE (VALUE (X), '/Dtl/RecpId')) 	repr_recp_id	                                        " &
                "			, TRIM (EXTRACTVALUE (VALUE (X), '/Dtl/BchId')) 	repr_recp_bch_id	                                    " &
                "			, TRIM (EXTRACTVALUE (VALUE (X), '/Dtl/memo'))		memo			                                        " &
                "			, TRIM (EXTRACTVALUE (VALUE (X), '/Dtl/PayTyp'))	payment_type		                                    " &
                "			, TRIM (EXTRACTVALUE (VALUE (X), '/Dtl/Doc'))	    document_num	                                        " &
                "			, TRIM (EXTRACTVALUE (VALUE (X), '/Dtl/Amt'))		amount	                                                " &
                "			, TRIM (EXTRACTVALUE (VALUE (X), '/Dtl/GrpId'))		grp_id			                                        " &
                "		FROM											                                                                " &
                "          			TABLE (XMLSEQUENCE(XMLTYPE(:P_RECP_BCH_DTLS_XML).EXTRACT('/Bch/Dtl') ) ) X 		                    " &
                "	)				                                                                                                    " &
                "	LOOP	                                                                                                            " &
                "		IF dtls_rec.txn_mode = 'INSERT' THEN	                                                                        " &
                "			l_err_point := 2 ;	                                                                                        " &
                "			INSERT INTO		                                                                                            " &
                "				repricing_receipts(		                                                                                " &
                "					repr_recp_id		                                                                                " &
                "					, repr_recp_bch_id	                                                                                " &
                "					, memo		                                                                                        " &
                "					, payment_type	                                                                                    " &
                "					, document_num	                                                                                    " &
                "					, amount	                                                                                        " &
                "					, grp_id		                                                                                    " &
                "					)		                                                                                            " &
                "				VALUES(			                                                                                        " &
                "					dtls_rec.repr_recp_id		                                                                        " &
                "					, dtls_rec.repr_recp_bch_id		                                                                    " &
                "					, dtls_rec.memo			                                                                            " &
                "					, dtls_rec.payment_type		                                                                        " &
                "					, dtls_rec.document_num		                                                                        " &
                "					, dtls_rec.amount			                                                                        " &
                "					, dtls_rec.grp_id			                                                                        " &
                "					) ;		                                                                                            " &
                "		ELSIF dtls_rec.txn_mode = 'UPDATE' THEN			                                                                " &
                "			l_err_point := 3 ;				                                                                            " &
                "			UPDATE					                                                                                    " &
                "				repricing_receipts			                                                                            " &
                "			SET					                                                                                        " &
                "                 memo 		= dtls_rec.memo			                                                                    " &
                "				, payment_type 	= dtls_rec.payment_type		                                                            " &
                "				, document_num 	= dtls_rec.document_num		                                                            " &
                "				, amount 		= dtls_rec.amount			                                                            " &
                "				, grp_id		 = dtls_rec.grp_id				                                                        " &
                "			WHERE							                                                                            " &
                "				repr_recp_id  	= dtls_rec.repr_recp_id ;			                                                    " &
                "		ELSIF dtls_rec.txn_mode = 'DELETE' THEN			                                                                " &
                "			l_err_point := 4 ;				                                                                            " &
                "			DELETE FROM repricing_receipts WHERE repr_recp_id  = dtls_rec.repr_recp_id ;		                        " &
                "		END IF ;						                                                                                " &
                "	END LOOP ;     							                                                                            " &
                "	:P_MESSAGE := 'SUCCESS' ;			                                                                                " &
                " EXCEPTION						                                                                                        " &
                "	WHEN OTHERS THEN				                                                                                    " &
                "		:P_MESSAGE := 'ERROR ' || l_err_point || ' IN MNG_REPRICING_RECEIPTS_XML - ' || SQLERRM ;		                " &
                "		ROLLBACK ;			                                                                                            " &
                " END ;		"

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_RECP_BCH_DTLS_XML", OracleType.Clob).Value = templob
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000) ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            result = ErrMsg.Value.ToString
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function


    ''================Apply Tab============''
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAppReceipts(ByVal GroupID As String, ByVal sortExpression As String, ByVal filterExpression As String, ByVal pageIndex As Int32, ByVal pageSize As Int32) As System.Collections.Generic.IList(Of AppReceiptsData)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim daAppRecData As New OracleDataAdapter
        Dim dsAppRecData As New DataSet
        Dim AppReceiptsDataList As New System.Collections.Generic.List(Of AppReceiptsData)
        Dim l_app_rec_data As New AppReceiptsData
        Dim fromRecNo, toRecNo As Int16
        Dim l_sortExpression As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_app_rec_data = New AppReceiptsData
            l_app_rec_data.ErrMsg = "Session Expired"
            AppReceiptsDataList.Add(l_app_rec_data)
            Return AppReceiptsDataList
        End If

        l_sortExpression = If(sortExpression = String.Empty, "batch_date DESC", sortExpression)

        If filterExpression <> "" Then
            filterExpression = " AND  " & filterExpression
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            query = " SELECT * FROM ( " &
                        " SELECT " &
                            " q.* " &
                            " , ROW_NUMBER() OVER (ORDER BY " & l_sortExpression & ") rnum " &
                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                        " FROM ( " &
                            " SELECT " &
                                " rr.repr_recp_id " &
                                ", rr.document_num " &
                                ", rrb.repr_recp_bch_id " &
                                ", rr.payment_type " &
                                ", rr.amount " &
                                ", rrb.batch_date " &
                                ", g.grp_id " &
                                ", (rr.amount - NVL(SUM(ari.applied_amount), 0))  open_amount " &
                                ", NVL (SUM(ari.applied_amount), 0) applied_amount " &
                            " FROM " &
                                " repricing_receipts		            rr           " &
                                " JOIN groups                           g       ON  (g.grp_id = rr.grp_id)" &
                                " JOIN repricing_receipt_batches		rrb	    ON (rrb.repr_recp_bch_id = rr.repr_recp_bch_id) " &
                                " LEFT JOIN applied_repr_invoices 	    ari 	ON (ari.repr_recp_id = rr.repr_recp_id) " &
                            " WHERE " &
                                " rr.grp_id = " & GroupID &
                            " GROUP BY " &
                                " rr.document_num " &
                                ", rrb.repr_recp_bch_id " &
                                ", rr.repr_recp_id " &
                                ", rr.payment_type " &
                                ", rr.amount " &
                                ", rrb.batch_date " &
                                ", g.grp_id " &
                        " ) q WHERE 1 = 1 " & filterExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            con.Open()
            cmd = New OracleCommand(query, con)
            daAppRecData.SelectCommand = cmd
            daAppRecData.Fill(dsAppRecData)

            For Each drAppRecData As DataRow In dsAppRecData.Tables(0).Rows
                l_app_rec_data = New AppReceiptsData
                l_app_rec_data.repr_recp_id = drAppRecData("repr_recp_id").ToString
                l_app_rec_data.document_num = drAppRecData("document_num").ToString
                l_app_rec_data.repr_recp_bch_id = drAppRecData("repr_recp_bch_id").ToString
                l_app_rec_data.payment_type = drAppRecData("payment_type").ToString
                l_app_rec_data.batch_date = Format(drAppRecData("batch_date"), "MM-dd-yyyy").ToString
                l_app_rec_data.amount = String.Format("{0:n}", drAppRecData("amount")).ToString
                l_app_rec_data.grp_id = drAppRecData("grp_id").ToString
                l_app_rec_data.open_amount = String.Format("{0:n}", drAppRecData("open_amount")).ToString
                l_app_rec_data.applied_amount = String.Format("{0:n}", drAppRecData("applied_amount")).ToString
                l_app_rec_data.RowCount = drAppRecData("rows_count")
                l_app_rec_data.ErrMsg = "SUCCESS"
                AppReceiptsDataList.Add(l_app_rec_data)
            Next
        Catch ex As Exception
            l_app_rec_data = New AppReceiptsData
            l_app_rec_data.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AppReceiptsDataList.Add(l_app_rec_data)
        Finally
            dsAppRecData.Clear()
            daAppRecData.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AppReceiptsDataList
    End Function
    Public Class AppReceiptsData
        Private _repr_recp_id As String
        Private _document_num As String
        Private _repr_recp_bch_id As String
        Private _payment_type As String
        Private _amount As String
        Private _batch_date As String
        Private _grp_id As String
        Private _open_amount As String
        Private _applied_amount As String
        Private _RowCount As Int32
        Private _ErrMsg As String
        Public Property repr_recp_id As String
            Get
                Return Me._repr_recp_id
            End Get
            Set(ByVal value As String)
                If Me._repr_recp_id <> value Then
                    Me._repr_recp_id = value
                End If
            End Set
        End Property
        Public Property document_num As String
            Get
                Return Me._document_num
            End Get
            Set(ByVal value As String)
                If Me._document_num <> value Then
                    Me._document_num = value
                End If
            End Set
        End Property
        Public Property repr_recp_bch_id As String
            Get
                Return Me._repr_recp_bch_id
            End Get
            Set(ByVal value As String)
                If Me._repr_recp_bch_id <> value Then
                    Me._repr_recp_bch_id = value
                End If
            End Set
        End Property
        Public Property payment_type As String
            Get
                Return Me._payment_type
            End Get
            Set(ByVal value As String)
                If Me._payment_type <> value Then
                    Me._payment_type = value
                End If
            End Set
        End Property
        Public Property amount As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property
        Public Property batch_date As String
            Get
                Return Me._batch_date
            End Get
            Set(ByVal value As String)
                If Me._batch_date <> value Then
                    Me._batch_date = value
                End If
            End Set
        End Property
        Public Property grp_id As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property
        Public Property open_amount As String
            Get
                Return Me._open_amount
            End Get
            Set(ByVal value As String)
                If Me._open_amount <> value Then
                    Me._open_amount = value
                End If
            End Set
        End Property
        Public Property applied_amount As String
            Get
                Return Me._applied_amount
            End Get
            Set(ByVal value As String)
                If Me._applied_amount <> value Then
                    Me._applied_amount = value
                End If
            End Set
        End Property
        Public Property RowCount() As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAppInvoice(ByVal repr_recp_id As String, ByVal GroupID As String) As System.Collections.Generic.IList(Of AppInvoiceData)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim daAppInvcData As New OracleDataAdapter
        Dim dsAppInvData As New DataSet
        Dim AppInvDataList As New System.Collections.Generic.List(Of AppInvoiceData)
        Dim l_app_inv_data As New AppInvoiceData

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_app_inv_data = New AppInvoiceData
            l_app_inv_data.ErrMsg = "Session Expired"
            AppInvDataList.Add(l_app_inv_data)
            Return AppInvDataList
        End If


        Try
            query = " SELECT " &
                    "           ri.repr_inv_id " &
                    "           , ri.inv_date " &
                    "           , ri.total_amount " &
                    "           , SUM(NVL(ari.applied_amount, 0))                   applied_amount " &
                    "           , (ri.total_amount - NVL((SELECT SUM(ar.applied_amount) FROM applied_repr_invoices ar WHERE ar.repr_inv_id = ri.repr_inv_id), 0) - ri.writeoff_amount) open_amount " &
                    "           , NVL(ri.writeoff_amount,0)  						writeoff_amount " &
                    "           , ri.writeoff_memo                                  writeoff_memo " &
                    " FROM " &
                    "           repricing_invoices	ri " &
                    "           LEFT JOIN applied_repr_invoices ari ON ( ari.repr_inv_id = ri.repr_inv_id AND ari.repr_recp_id = " & repr_recp_id & ") " &
                    " WHERE " &
                    "           ri.grp_id = " & GroupID &
                    "           AND ri.status= 'APPROVED' " &
                    "           AND ( " &
                    "                   (ri.total_amount - NVL((SELECT SUM(ar.applied_amount) FROM applied_repr_invoices ar WHERE ar.repr_inv_id = ri.repr_inv_id), 0) - ri.writeoff_amount) > 0  " &
                    "               OR " &
                                        " ari.repr_recp_id = " & repr_recp_id &
                    "               ) " &
                    " GROUP BY " &
                    "           ri.repr_inv_id " &
                    "           , ri.inv_date " &
                    "           , ri.total_amount " &
                    "           , ri.writeoff_amount " &
                    "           , ari.applied_amount " &
                    "           , ari.repr_recp_id " &
                    "           , ri.writeoff_memo " &
                    " ORDER BY " &
                    "           inv_date "

            con.Open()
            cmd = New OracleCommand(query, con)
            daAppInvcData.SelectCommand = cmd
            daAppInvcData.Fill(dsAppInvData)

            For Each drAppInvData As DataRow In dsAppInvData.Tables(0).Rows
                l_app_inv_data = New AppInvoiceData
                l_app_inv_data.repr_inv_id = drAppInvData("repr_inv_id").ToString
                l_app_inv_data.inv_date = Format(drAppInvData("inv_date"), "MM-dd-yyyy").ToString
                l_app_inv_data.total_amount = String.Format("{0:n}", drAppInvData("total_amount")).ToString
                l_app_inv_data.applied_amount = String.Format("{0:n}", drAppInvData("applied_amount")).ToString
                l_app_inv_data.open_amount = String.Format("{0:n}", drAppInvData("open_amount")).ToString
                l_app_inv_data.writeoff_amount = String.Format("{0:n}", drAppInvData("writeoff_amount")).ToString
                l_app_inv_data.writeoff_memo = drAppInvData("writeoff_memo").ToString
                l_app_inv_data.ErrMsg = "SUCCESS"
                AppInvDataList.Add(l_app_inv_data)
            Next
        Catch ex As Exception
            l_app_inv_data = New AppInvoiceData
            l_app_inv_data.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AppInvDataList.Add(l_app_inv_data)

        Finally
            dsAppInvData.Clear()
            daAppInvcData.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AppInvDataList
    End Function
    Public Class AppInvoiceData
        Private _repr_inv_id As String
        Private _inv_date As String
        Private _total_amount As String
        Private _applied_amount As String
        Private _open_amount As String
        Private _writeoff_amount As String
        Private _writeoff_memo As String
        Private _ErrMsg As String
        Public Property repr_inv_id As String
            Get
                Return Me._repr_inv_id
            End Get
            Set(ByVal value As String)
                If Me._repr_inv_id <> value Then
                    Me._repr_inv_id = value
                End If
            End Set
        End Property
        Public Property inv_date As String
            Get
                Return Me._inv_date
            End Get
            Set(ByVal value As String)
                If Me._inv_date <> value Then
                    Me._inv_date = value
                End If
            End Set
        End Property
        Public Property total_amount As String
            Get
                Return Me._total_amount
            End Get
            Set(ByVal value As String)
                If Me._total_amount <> value Then
                    Me._total_amount = value
                End If
            End Set
        End Property
        Public Property applied_amount As String
            Get
                Return Me._applied_amount
            End Get
            Set(ByVal value As String)
                If Me._applied_amount <> value Then
                    Me._applied_amount = value
                End If
            End Set
        End Property
        Public Property open_amount As String
            Get
                Return Me._open_amount
            End Get
            Set(ByVal value As String)
                If Me._open_amount <> value Then
                    Me._open_amount = value
                End If
            End Set
        End Property
        Public Property writeoff_amount As String
            Get
                Return Me._writeoff_amount
            End Get
            Set(ByVal value As String)
                If Me._writeoff_amount <> value Then
                    Me._writeoff_amount = value
                End If
            End Set
        End Property
        Public Property writeoff_memo As String
            Get
                Return Me._writeoff_memo
            End Get
            Set(ByVal value As String)
                If Me._writeoff_memo <> value Then
                    Me._writeoff_memo = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReceipt(ByVal repr_recp_id As String) As Hashtable

        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim drReceipt As OracleDataReader
        Dim query As String = ""
        Dim result As New Hashtable


        If HttpContext.Current.Session("username") Is Nothing Then
            result.Add("ErrMsg", "Session Expired")
            Return result
        End If

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " SELECT " &
                                " rr.repr_recp_id " &
                                " , rr.document_num " &
                                " , rrb.repr_recp_bch_id " &
                                " , rr.payment_type " &
                                " , rr.amount " &
                                " , rrb.batch_date " &
                                " , (rr.amount - NVL(SUM(ari.applied_amount), 0))  open_amount " &
                                ", NVL (SUM(ari.applied_amount), 0) applied_amount " &
                       " FROM " &
                                " repricing_receipts			rr " &
                                " JOIN repricing_receipt_batches		rrb	ON (rrb.repr_recp_bch_id = rr.repr_recp_bch_id) " &
                                " LEFT JOIN applied_repr_invoices 	ari 	ON (ari.repr_recp_id = rr.repr_recp_id) " &
                        " WHERE " &
                                " rr.repr_recp_id = " & repr_recp_id &
                        " GROUP BY " &
                                " rr.document_num " &
                                ", rrb.repr_recp_bch_id " &
                                ", rr.repr_recp_id " &
                                " , rr.payment_type " &
                                " , rr.amount " &
                                " , rrb.batch_date "

            con.Open()
            cmd = New OracleCommand(query, con)
            drReceipt = cmd.ExecuteReader


            If drReceipt.HasRows Then
                drReceipt.Read()
                result.Add("repr_recp_id", drReceipt("repr_recp_id").ToString)
                result.Add("document_num", drReceipt("document_num").ToString)
                result.Add("repr_recp_bch_id", drReceipt("repr_recp_bch_id").ToString)
                result.Add("payment_type", drReceipt("payment_type").ToString)
                result.Add("amount", String.Format("{0:n}", drReceipt("amount")).ToString)
                result.Add("batch_date", Format(drReceipt("batch_date"), "MM-dd-yyyy").ToString)
                result.Add("open_amount", String.Format("{0:n}", drReceipt("open_amount")).ToString)
                result.Add("applied_amount", String.Format("{0:n}", drReceipt("applied_amount")).ToString)
                result.Add("ErrMsg", "SUCCESS")
            End If

            drReceipt.Close()
        Catch ex As Exception
            result.Add("ErrMsg", ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageInvoiceXML(ByVal repr_repc_id As String, ByVal ApplyInvoiceXML As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = trans
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(ApplyInvoiceXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            query = " DECLARE " &
                            " l_app_repr_inv_id	 NUMBER ;" &
                            " l_err_point		 NUMBER      := 0 ; " &
                            " l_count 			 NUMBER ; " &
                    " BEGIN " &
                    "   l_err_point := 1 ; " &
                    "   For app_dtls_rec IN ( " &
                    "       SELECT " &
                    "             Trim(EXTRACTVALUE(VALUE(X),'/app_dtl/repr_inv_id'))	    repr_inv_id " &
                    "           , Trim(EXTRACTVALUE(VALUE(X),'/app_dtl/app_amt'))	        applied_amount " &
                    "           , Trim(EXTRACTVALUE(VALUE(X),'/app_dtl/wo_amt'))	        writeoff_amount " &
                    "           , Trim(EXTRACTVALUE(VALUE(X),'/app_dtl/wo_memo'))	        writeoff_memo " &
                    "       FROM " &
                    "           TABLE(XMLSEQUENCE(XMLTYPE(:P_APP_REPR_DTLS_XML).EXTRACT('/app_repr_dtls/app_dtl'))) X " &
                    "   ) " &
                    "   LOOP " &
                    "       l_err_point := 2 ; " &
                    "       UPDATE " &
                    "           repricing_invoices " &
                    "       SET " &
                    "           writeoff_amount = app_dtls_rec.writeoff_amount " &
                    "           , writeoff_memo = app_dtls_rec.writeoff_memo " &
                    "       WHERE " &
                    "           repr_inv_id = app_dtls_rec.repr_inv_id ;" &
                    "       l_err_point := 3 ; " &
                    "   BEGIN " &
                    "       SELECT " &
                    "           app_repr_inv_id " &
                    "       INTO " &
                    "           l_app_repr_inv_id " &
                    "       FROM " &
                    "           applied_repr_invoices   ari " &
                    "       WHERE " &
                    "           ari.repr_recp_id = :P_REPR_RECP_ID" &
                    "           AND ari.repr_inv_id = app_dtls_rec.repr_inv_id ; " &
                    "   EXCEPTION " &
                    "       WHEN NO_DATA_FOUND THEN " &
                    "       l_app_repr_inv_id := NULL ; " &
                    "   END ; " &
                    "   l_err_point := 4 ; " &
                    "   IF l_app_repr_inv_id IS NULL THEN " &
                    "       INSERT INTO " &
                    "           applied_repr_invoices " &
                    "           ( " &
                    "               applied_amount " &
                    "               , repr_inv_id " &
                    "               , repr_recp_id " &
                    "           ) " &
                    "       VALUES " &
                    "           ( " &
                    "               app_dtls_rec.applied_amount " &
                    "               , app_dtls_rec.repr_inv_id " &
                    "               , :P_REPR_RECP_ID " &
                    "           ) ; " &
                    "   ELSE " &
                    "       l_err_point := 5 ; " &
                    "       UPDATE " &
                    "           applied_repr_invoices " &
                    "       SET " &
                    "           applied_amount = app_dtls_rec.applied_amount  " &
                    "       WHERE  " &
                    "           app_repr_inv_id = l_app_repr_inv_id ; " &
                    "   END IF ; " &
                    "   l_err_point := 6 ; " &
                    "   BEGIN  " &
                    "       SELECT " &
                    "           COUNT(*) " &
                    "               INTO " &
                    "                   l_count " &
                    "       FROM " &
                    "               applied_repr_invoices   ari " &
                    "               JOIN repricing_invoices ri  ON (ri.repr_inv_id = ari.repr_inv_id) " &
                    "       WHERE " &
                    "               ari.repr_inv_id = app_dtls_rec.repr_inv_id " &
                    "       GROUP BY " &
                    "           ri.total_amount " &
                    "           , ri.writeoff_amount " &
                    "           , ari.applied_amount " &
                    "       HAVING " &
                    "       (ri.total_amount - ri.writeoff_amount - SUM(ari.applied_amount)) < 0 ; " &
                    "   EXCEPTION " &
                        "   WHEN NO_DATA_FOUND THEN " &
                            "   l_count := 0 ; " &
                    "   END ; " &
                    "   IF l_count > 0 Then " &
                    "       :P_MESSAGE := 'Invoice applied amount should not exceed the invoice open amount : ' || app_dtls_rec.repr_inv_id ;" &
                    "       ROLLBACK ; " &
                    "       RETURN ; " &
                    "   END IF; " &
                    "   l_err_point := 7 ; " &
                    "   BEGIN " &
                        "   SELECT " &
                        "       COUNT(*) " &
                        "   INTO " &
                        "       l_count " &
                        "   FROM " &
                        "       applied_repr_invoices   ari " &
                        "       JOIN repricing_receipts rr  ON ( rr.repr_recp_id = ari.repr_recp_id ) " &
                        "   WHERE " &
                        "       rr.repr_recp_id = :P_REPR_RECP_ID " &
                        "   GROUP BY " &
                        "       rr.repr_recp_id " &
                        "       , rr.amount " &
                        "   HAVING " &
                        "       (rr.amount - SUM(ari.applied_amount)) < 0 ; " &
                    "   EXCEPTION " &
                        "   WHEN NO_DATA_FOUND THEN " &
                            "   l_count := 0 ; " &
                    "   END ; " &
                    "   IF l_count > 0 Then " &
                    "       :P_MESSAGE := 'Receipt applied amount should not exceed the receipts open amount' ; " &
                    "       ROLLBACK ; " &
                    "       RETURN ; " &
                    "   END IF;" &
                    " END LOOP ; " &
                    " :P_MESSAGE := 'SUCCESS' ; " &
                    " EXCEPTION " &
                    "   WHEN OTHERS THEN " &
                    "       :P_MESSAGE := 'ERROR ' || l_err_point || ' IN APPLY INVOICE RECEIPTS -  ' || SQLERRM ; " &
                    "       ROLLBACK ; " &
                    " END ;"

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_APP_REPR_DTLS_XML", OracleType.Clob).Value = templob
            cmd.Parameters.Add("P_REPR_RECP_ID", OracleType.Number, 10).Value = repr_repc_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000) ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetQueryreceipts(ByVal grpid As String, ByVal pageIndex As Int32, ByVal PageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of QueryReceipts)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daQueryRec As New OracleDataAdapter
        Dim dsQueryRec As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim QueryRecList As New System.Collections.Generic.List(Of QueryReceipts)
        Dim l_QueryRec As New QueryReceipts
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Int16

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_QueryRec = New QueryReceipts
            l_QueryRec.errMsg = "Session Expired"
            QueryRecList.Add(l_QueryRec)
            Return QueryRecList
        End If


        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "batch_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            expression.FieldValue = expression.FieldValue.ToUpper

            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, "document_num", "UPPER(document_num)")
            End If
        Next

        fromRecNo = (pageIndex * PageSize) + 1
        toRecNo = fromRecNo + (PageSize - 1)


        l_sortExpression = If(sortExpression = String.Empty, "batch_date DESC, rr_repr_recp_id", sortExpression)

        Try
            query = " SELECT * FROM ( " &
                                " SELECT " &
                                        " q.* " &
                                        " , ROW_NUMBER() OVER ( ORDER BY " & l_sortExpression & " ) rnum " &
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                " FROM ( " &
                                        " SELECT " &
                                                " rr.document_num " &
                                                ", rr.amount " &
                                                " , rrb.repr_recp_bch_id " &
                                                ", rrb.batch_date " &
                                                " , rr.payment_type " &
                                                " , ari.repr_recp_id " &
                                                " , (rr.amount - SUM(NVL(ari.applied_amount, 0))) open_amount " &
                                                " , NVL(SUM(ari.applied_amount), 0) applied_amount " &
                                                " ,rr.repr_recp_id     rr_repr_recp_id" &
                                        " FROM " &
                                                " repricing_receipts 			    rr " &
                                                " JOIN repricing_receipt_batches 	rrb 	ON (rrb.repr_recp_bch_id = rr.repr_recp_bch_id) " &
                                                " JOIN groups 			g 	ON(g.grp_id = rr.grp_id) " &
                                                " LEFT JOIN applied_repr_invoices 	ari 	ON (rr.repr_recp_id = ari.repr_recp_id) " &
                                        " WHERE " &
                                                "   rr.grp_id = " & grpid &
                                        "  GROUP BY " &
                                                " rr.document_num " &
                                                " , rr.amount " &
                                                " , rrb.repr_recp_bch_id " &
                                                " , rrb.batch_date " &
                                                " , rr.payment_type " &
                                                " , ari.repr_recp_id " &
                                                " , rr.repr_recp_id " &
                                " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            con.Open()
            cmd = New OracleCommand(query, con)
            daQueryRec.SelectCommand = cmd
            daQueryRec.Fill(dsQueryRec)

            For Each drQueryRec As DataRow In dsQueryRec.Tables(0).Rows
                l_QueryRec = New QueryReceipts
                l_QueryRec.document_num = drQueryRec("document_num").ToString
                l_QueryRec.amount = String.Format("{0:n}", drQueryRec("amount")).ToString
                l_QueryRec.repr_recp_bch_id = drQueryRec("repr_recp_bch_id").ToString
                l_QueryRec.batch_date = Format(drQueryRec("batch_date"), "MM-dd-yyyy").ToString
                l_QueryRec.payment_type = drQueryRec("payment_type").ToString
                l_QueryRec.repr_recp_id = drQueryRec("repr_recp_id").ToString
                l_QueryRec.rr_repr_recp_id = drQueryRec("rr_repr_recp_id").ToString
                l_QueryRec.open_amount = String.Format("{0:n}", drQueryRec("open_amount")).ToString
                l_QueryRec.applied_amount = String.Format("{0:n}", drQueryRec("applied_amount")).ToString
                l_QueryRec.rows_count = drQueryRec("rows_count").ToString
                l_QueryRec.errMsg = "SUCCESS"
                QueryRecList.Add(l_QueryRec)
            Next
        Catch ex As Exception
            l_QueryRec = New QueryReceipts
            l_QueryRec.errMsg = ex.Message.ToString.Replace("""", "'")
            QueryRecList.Add(l_QueryRec)

        Finally
            dsQueryRec.Clear()
            daQueryRec.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return QueryRecList
    End Function

    Public Class QueryReceipts
        Private _document_num As String
        Private _amount As String
        Private _repr_recp_bch_id As String
        Private _batch_date As String
        Private _payment_type As String
        Private _repr_recp_id As String
        Private _rr_repr_recp_id As String
        Private _open_amount As String
        Private _applied_amount As String
        Private _rows_count As String
        Private _errMsg As String

        Public Property document_num As String
            Get
                Return Me._document_num
            End Get
            Set(ByVal value As String)
                If Me._document_num <> value Then
                    Me._document_num = value
                End If
            End Set
        End Property
        Public Property rows_count As String
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As String)
                If Me._rows_count <> value Then
                    Me._rows_count = value
                End If
            End Set
        End Property
        Public Property amount As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property
        Public Property repr_recp_bch_id As String
            Get
                Return Me._repr_recp_bch_id
            End Get
            Set(ByVal value As String)
                If Me._repr_recp_bch_id <> value Then
                    Me._repr_recp_bch_id = value
                End If
            End Set
        End Property

        Public Property batch_date As String
            Get
                Return Me._batch_date
            End Get
            Set(ByVal value As String)
                If Me._batch_date <> value Then
                    Me._batch_date = value
                End If
            End Set
        End Property
        Public Property payment_type As String
            Get
                Return Me._payment_type
            End Get
            Set(ByVal value As String)
                If Me._payment_type <> value Then
                    Me._payment_type = value
                End If
            End Set
        End Property

        Public Property repr_recp_id As String
            Get
                Return Me._repr_recp_id
            End Get
            Set(ByVal value As String)
                If Me._repr_recp_id <> value Then
                    Me._repr_recp_id = value
                End If
            End Set
        End Property
        Public Property open_amount As String
            Get
                Return Me._open_amount
            End Get
            Set(ByVal value As String)
                If Me._open_amount <> value Then
                    Me._open_amount = value
                End If
            End Set
        End Property
        Public Property applied_amount As String
            Get
                Return Me._applied_amount
            End Get
            Set(ByVal value As String)
                If Me._applied_amount <> value Then
                    Me._applied_amount = value
                End If
            End Set
        End Property

        Public Property rr_repr_recp_id As String
            Get
                Return Me._rr_repr_recp_id
            End Get
            Set(ByVal value As String)
                If Me._rr_repr_recp_id <> value Then
                    Me._rr_repr_recp_id = value
                End If
            End Set
        End Property

        Public Property errMsg As String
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetQueryApplied(ByVal repr_recp_id As String, ByVal pageIndex As Int32, ByVal PageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of QueryRecApplied)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daQueryApp As New OracleDataAdapter
        Dim dsQueryApp As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim QueryAppList As New System.Collections.Generic.List(Of QueryRecApplied)
        Dim l_QueryApp As New QueryRecApplied
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Int16

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_QueryApp = New QueryRecApplied
            l_QueryApp.errMsg = "Session Expired"
            QueryAppList.Add(l_QueryApp)
            Return QueryAppList
        End If

        l_sortExpression = If(sortExpression = String.Empty, "q.repr_inv_id", sortExpression)

        fromRecNo = (pageIndex * PageSize) + 1
        toRecNo = fromRecNo + (PageSize - 1)

        For Each expression As GridFilterExpression In filterExpList

            If expression.FieldName = "writeoff_memo" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(writeoff_memo)"
                End If
            End If

            If expression.FieldName = "last_update_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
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

        If repr_recp_id <> "" Then
            Try
                query = " SELECT * FROM ( " &
                                    " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( ORDER BY " & l_sortExpression & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                            " SELECT " &
                                                    " ari.repr_inv_id " &
                                                    " , ari.last_update_date " &
                                                    " , ri.total_amount " &
                                                    " , SUM(ari.applied_amount)	applied_amount " &
                                                    ",  (ri.total_amount - SUM(ari.applied_amount) - ri.writeoff_amount) open_amount " &
                                                    " , ri.writeoff_amount	writeoff_amount " &
                                                    " , ri.writeoff_memo " &
                                            " FROM " &
                                                    " applied_repr_invoices ari " &
                                                    " JOIN repricing_invoices ri ON (ri.repr_inv_id = ari.repr_inv_id) " &
                                                    " JOIN repricing_receipts rr ON (rr.repr_recp_id = ari.repr_recp_id) " &
                                            " WHERE " &
                                                    " rr.repr_recp_id = " & repr_recp_id &
                                                    " AND ari.applied_amount <> 0 " &
                                            " GROUP BY " &
                                                    " ari.repr_inv_id " &
                                                    " , ari.last_update_date " &
                                                    " , ari.applied_amount " &
                                                    " , ri.writeoff_amount " &
                                                    " , ri.total_amount " &
                                                    " , ri.writeoff_memo " &
                                         " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

                con.Open()
                cmd = New OracleCommand(query, con)
                daQueryApp.SelectCommand = cmd
                daQueryApp.Fill(dsQueryApp)

                For Each drQueryApp As DataRow In dsQueryApp.Tables(0).Rows
                    l_QueryApp = New QueryRecApplied
                    l_QueryApp.repr_inv_id = drQueryApp("repr_inv_id").ToString
                    l_QueryApp.last_update_date = Format(drQueryApp("last_update_date"), "MM-dd-yyyy").ToString
                    l_QueryApp.total_amount = String.Format("{0:n}", drQueryApp("total_amount")).ToString
                    l_QueryApp.open_amount = String.Format("{0:n}", drQueryApp("open_amount")).ToString
                    l_QueryApp.applied_amount = String.Format("{0:n}", drQueryApp("applied_amount")).ToString
                    l_QueryApp.writeoff_amount = String.Format("{0:n}", drQueryApp("writeoff_amount")).ToString
                    l_QueryApp.writeoff_memo = drQueryApp("writeoff_memo").ToString
                    l_QueryApp.rows_count = drQueryApp("rows_count").ToString
                    l_QueryApp.errMsg = "SUCCESS"
                    QueryAppList.Add(l_QueryApp)
                Next
            Catch ex As Exception
                l_QueryApp = New QueryRecApplied
                l_QueryApp.errMsg = ex.Message.ToString.Replace("""", "'")
                QueryAppList.Add(l_QueryApp)

            Finally
                dsQueryApp.Clear()
                daQueryApp.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return QueryAppList
    End Function

    Public Class QueryRecApplied
        Private _repr_inv_id As String
        Private _last_update_date As String
        Private _open_amount As String
        Private _applied_amount As String
        Private _writeoff_amount As String
        Private _total_amount As String
        Private _writeoff_memo As String
        Private _rows_count As String
        Private _errMsg As String

        Public Property repr_inv_id As String
            Get
                Return Me._repr_inv_id
            End Get
            Set(ByVal value As String)
                If Me._repr_inv_id <> value Then
                    Me._repr_inv_id = value
                End If
            End Set
        End Property
        Public Property last_update_date As String
            Get
                Return Me._last_update_date
            End Get
            Set(ByVal value As String)
                If Me._last_update_date <> value Then
                    Me._last_update_date = value
                End If
            End Set
        End Property
        Public Property total_amount As String
            Get
                Return Me._total_amount
            End Get
            Set(ByVal value As String)
                If Me._total_amount <> value Then
                    Me._total_amount = value
                End If
            End Set
        End Property
        Public Property open_amount As String
            Get
                Return Me._open_amount
            End Get
            Set(ByVal value As String)
                If Me._open_amount <> value Then
                    Me._open_amount = value
                End If
            End Set
        End Property
        Public Property rows_count As String
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As String)
                If Me._rows_count <> value Then
                    Me._rows_count = value
                End If
            End Set
        End Property
        Public Property applied_amount As String
            Get
                Return Me._applied_amount
            End Get
            Set(ByVal value As String)
                If Me._applied_amount <> value Then
                    Me._applied_amount = value
                End If
            End Set
        End Property
        Public Property writeoff_amount As String
            Get
                Return Me._writeoff_amount
            End Get
            Set(ByVal value As String)
                If Me._writeoff_amount <> value Then
                    Me._writeoff_amount = value
                End If
            End Set
        End Property
        Public Property writeoff_memo As String
            Get
                Return Me._writeoff_memo
            End Get
            Set(ByVal value As String)
                If Me._writeoff_memo <> value Then
                    Me._writeoff_memo = value
                End If
            End Set
        End Property
        Public Property errMsg As String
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

    ''================Query Applied Invoice - Begin ============''
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetQueryInvoiceApplied(ByVal grpid As String, ByVal flag As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of QueryInvoiceData)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim l_query_inv_data As New QueryInvoiceData
        Dim QueryInvoiceDataList As New System.Collections.Generic.List(Of QueryInvoiceData)
        Dim l_filterExpression As String = ""
        Dim Query, filterExpressionVal As String
        Dim fromRecNo, toRecNo As Integer
        Dim cmd As New OracleCommand
        Dim daQueryInvoiceData As New OracleDataAdapter
        Dim whereCond As String = ""
        Dim dsQueryInvoiceData As New DataSet()
        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_query_inv_data = New QueryInvoiceData
            l_query_inv_data.ErrMsg = "Session Expired"
            QueryInvoiceDataList.Add(l_query_inv_data)
            Return QueryInvoiceDataList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "status,repr_inv_id", sortExpression)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1


        For Each expression As GridFilterExpression In filterExpression

            If expression.FieldName = "cancel_reason" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(cancel_reason)"
                End If
            End If

            If expression.FieldName = "inv_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        If flag = "N" Then
            whereCond = " AND ri.status <> 'CANCELLED'"
        Else
            whereCond = ""
        End If

        Try
            Query = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                " FROM ( " &
                                        " SELECT " &
                                             " ri.repr_inv_id                            repr_inv_id " &
                                             " , ROUND(ri.total_amount, 2)                total_amount " &
                                             " , NVL(ri.writeoff_amount , 0 )            writeoff_amount " &
                                             " , ROUND(SUM(NVL(ari.applied_amount, 0)) ,2)	applied_amount " &
                                             " , ROUND((ri.total_amount - SUM(NVL(ari.applied_amount, 0)) - ri.writeoff_amount),2)  open_amount " &
                                             " , ri.status " &
                                             " , TRUNC(ri.inv_date) inv_date" &
                                             " , ri.writeoff_memo" &
                                             " , ri.cancel_reason " &
                                             " , ri.last_updated_by" &
                                       " FROM " &
                                            " repricing_invoices              ri " &
                                            " LEFT JOIN applied_repr_invoices ari  ON ( ari.repr_inv_id = ri.repr_inv_id  ) " &
                                            " JOIN groups                     grp  ON ( grp.grp_id = ri.grp_id ) " &
                                      " WHERE " &
                                           " ri.grp_id = " & grpid &
                                           " AND ri.total_amount > 0 " &
                                            whereCond &
                                      " GROUP BY " &
                                           " ri.repr_inv_id " &
                                           " , ri.total_amount " &
                                           " , ri.writeoff_amount " &
                                           " , ri.status " &
                                           " , ri.inv_date " &
                                           " , ri.writeoff_memo" &
                                           " , ri.cancel_reason " &
                                           " , ri.last_updated_by" &
                            " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                     " ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            con.Open()
            cmd = New OracleCommand(Query, con)
            daQueryInvoiceData.SelectCommand = cmd
            daQueryInvoiceData.Fill(dsQueryInvoiceData)

            For Each drQueryInvoiceData As DataRow In dsQueryInvoiceData.Tables(0).Rows
                l_query_inv_data = New QueryInvoiceData
                l_query_inv_data.repr_inv_id = drQueryInvoiceData("repr_inv_id").ToString
                l_query_inv_data.total_amount = String.Format("{0:n2}", drQueryInvoiceData("total_amount"))
                l_query_inv_data.writeoff_amount = String.Format("{0:n2}", drQueryInvoiceData("writeoff_amount"))
                l_query_inv_data.applied_amount = String.Format("{0:n2}", drQueryInvoiceData("applied_amount"))
                l_query_inv_data.open_amount = String.Format("{0:n2}", drQueryInvoiceData("open_amount"))
                l_query_inv_data.status = String.Format("{0:n2}", drQueryInvoiceData("status"))
                l_query_inv_data.inv_date = Format(drQueryInvoiceData("inv_date"), "MM-dd-yyyy").ToString
                l_query_inv_data.writeoff_memo = drQueryInvoiceData("writeoff_memo").ToString
                l_query_inv_data.cancel_reason = drQueryInvoiceData("cancel_reason").ToString
                l_query_inv_data.last_updated_by = drQueryInvoiceData("last_updated_by").ToString
                l_query_inv_data.RowCount = drQueryInvoiceData("rows_count")
                l_query_inv_data.ErrMsg = "SUCCESS"
                QueryInvoiceDataList.Add(l_query_inv_data)
            Next
        Catch ex As Exception
            l_query_inv_data = New QueryInvoiceData
            l_query_inv_data.ErrMsg = ex.Message.ToString.Replace("""", "'")
            QueryInvoiceDataList.Add(l_query_inv_data)
        Finally
            dsQueryInvoiceData.Clear()
            daQueryInvoiceData.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return QueryInvoiceDataList
    End Function

    Public Class QueryInvoiceData
        Private _repr_inv_id As String
        Private _total_amount As String
        Private _writeoff_amount As String
        Private _applied_amount As String
        Private _open_amount As String
        Private _RowCount As String
        Private _status As String
        Private _inv_date As String
        Private _writeoff_memo As String
        Private _cancel_reason As String
        Private _last_updated_by As String
        Private _ErrMsg As String


        Public Property repr_inv_id As String
            Get
                Return Me._repr_inv_id
            End Get
            Set(ByVal value As String)
                If Me._repr_inv_id <> value Then
                    Me._repr_inv_id = value
                End If
            End Set
        End Property
        Public Property inv_date As String
            Get
                Return Me._inv_date
            End Get
            Set(ByVal value As String)
                If Me._inv_date <> value Then
                    Me._inv_date = value
                End If
            End Set
        End Property

        Public Property total_amount As String
            Get
                Return Me._total_amount
            End Get
            Set(ByVal value As String)
                If Me._total_amount <> value Then
                    Me._total_amount = value
                End If
            End Set
        End Property

        Public Property writeoff_amount As String
            Get
                Return Me._writeoff_amount
            End Get
            Set(ByVal value As String)
                If Me._writeoff_amount <> value Then
                    Me._writeoff_amount = value
                End If
            End Set
        End Property

        Public Property applied_amount As String
            Get
                Return Me._applied_amount
            End Get
            Set(ByVal value As String)
                If Me._applied_amount <> value Then
                    Me._applied_amount = value
                End If
            End Set
        End Property

        Public Property open_amount As String
            Get
                Return Me._open_amount
            End Get
            Set(ByVal value As String)
                If Me._open_amount <> value Then
                    Me._open_amount = value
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
        Public Property status As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property
        Public Property writeoff_memo As String
            Get
                Return Me._writeoff_memo
            End Get
            Set(ByVal value As String)
                If Me._writeoff_memo <> value Then
                    Me._writeoff_memo = value
                End If
            End Set
        End Property

        Public Property cancel_reason As String
            Get
                Return Me._cancel_reason
            End Get
            Set(ByVal value As String)
                If Me._cancel_reason <> value Then
                    Me._cancel_reason = value
                End If
            End Set
        End Property
        Public Property last_updated_by As String
            Get
                Return Me._last_updated_by
            End Get
            Set(ByVal value As String)
                If Me._last_updated_by <> value Then
                    Me._last_updated_by = value
                End If

            End Set
        End Property

        Public Property ErrMsg As String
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
    ''================Query  Applied Invoice - End============''

    ''================Query  Invoice Receipts - Begins============''
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetQueryInvoiceReceipts(ByVal repr_inv_id As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of QueryInvoiceReceiptsData)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim l_query_inv_rec_data As New QueryInvoiceReceiptsData
        Dim QueryInvoiceReceiptsDataList As New System.Collections.Generic.List(Of QueryInvoiceReceiptsData)
        Dim l_filterExpression As String = ""
        Dim Query, filterExpressionVal As String
        Dim fromRecNo, toRecNo As Integer
        Dim cmd As New OracleCommand
        Dim daQueryInvoiceReceiptsData As New OracleDataAdapter
        Dim dsQueryInvoiceReceiptsData As New DataSet()
        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_query_inv_rec_data = New QueryInvoiceReceiptsData
            l_query_inv_rec_data.ErrMsg = "Session Expired"
            QueryInvoiceReceiptsDataList.Add(l_query_inv_rec_data)
            Return QueryInvoiceReceiptsDataList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " batch_date ", sortExpression)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpression
            If expression.ColumnUniqueName = "batch_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        Try
            Query = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                " FROM ( " &
                                    " SELECT " &
                                           " rr.repr_recp_bch_id " &
                                           " , g.grp_num " &
                                           " , g.name " &
                                           " , rr.document_num " &
                                           " , rrb.batch_date " &
                                           " , rr.payment_type " &
                                           " , ROUND(SUM(ari.applied_amount),2)   applied_amount " &
                                           " , ari.repr_inv_id " &
                                           " , rr.repr_recp_id " &
                                   " FROM " &
                                           " applied_repr_invoices              ari " &
                                           " JOIN repricing_receipts            rr     ON ( rr.repr_recp_id = ari.repr_recp_id ) " &
                                           " JOIN groups                        g      ON ( g.grp_id = rr.grp_id ) " &
                                           " JOIN repricing_receipt_batches     rrb    ON ( rrb.repr_recp_bch_id = rr.repr_recp_bch_id ) " &
                                  " WHERE " &
                                           " ari.repr_inv_id = " & repr_inv_id & " " &
                                           " AND ari.applied_amount <> 0 " &
                                   " GROUP BY " &
                                            " rr.repr_recp_bch_id " &
                                            " , g.grp_num " &
                                            " , g.name " &
                                            " , rr.document_num " &
                                            " , rrb.batch_date " &
                                            " , rr.payment_type " &
                                            " , ari.applied_amount " &
                                            " , ari.repr_inv_id " &
                                            " , rr.repr_recp_id " &
                               " ORDER BY " &
                                           " rrb.batch_date " &
                                    " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                     " ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo



            con.Open()
            cmd = New OracleCommand(Query, con)
            daQueryInvoiceReceiptsData.SelectCommand = cmd
            daQueryInvoiceReceiptsData.Fill(dsQueryInvoiceReceiptsData)

            For Each drQueryInvoiceReceiptsData As DataRow In dsQueryInvoiceReceiptsData.Tables(0).Rows
                l_query_inv_rec_data = New QueryInvoiceReceiptsData
                l_query_inv_rec_data.grp_num = drQueryInvoiceReceiptsData("grp_num").ToString
                l_query_inv_rec_data.name = drQueryInvoiceReceiptsData("name").ToString
                l_query_inv_rec_data.document_num = drQueryInvoiceReceiptsData("document_num").ToString
                l_query_inv_rec_data.batch_date = Format(drQueryInvoiceReceiptsData("batch_date"), "MM-dd-yyyy").ToString
                l_query_inv_rec_data.payment_type = drQueryInvoiceReceiptsData("payment_type").ToString
                l_query_inv_rec_data.applied_amount = String.Format("{0:n2}", drQueryInvoiceReceiptsData("applied_amount"))
                l_query_inv_rec_data.repr_recp_id = drQueryInvoiceReceiptsData("repr_recp_id").ToString
                l_query_inv_rec_data.RowCount = drQueryInvoiceReceiptsData("rows_count")
                l_query_inv_rec_data.ErrMsg = "SUCCESS"
                QueryInvoiceReceiptsDataList.Add(l_query_inv_rec_data)
            Next
        Catch ex As Exception
            l_query_inv_rec_data = New QueryInvoiceReceiptsData
            l_query_inv_rec_data.ErrMsg = ex.Message.ToString.Replace("""", "'")
            QueryInvoiceReceiptsDataList.Add(l_query_inv_rec_data)
        Finally
            dsQueryInvoiceReceiptsData.Clear()
            dsQueryInvoiceReceiptsData.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return QueryInvoiceReceiptsDataList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function CancelInvoices(ByVal selected_flag As String, ByVal repr_inv_id_str As String, ByVal status As String, ByVal cancel_reason As String) As String
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim query As String
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If repr_inv_id_str = "" Then
            repr_inv_id_str = 0
        End If
        con.Open()

        Try
            query = " BEGIN " &
                        " IF :P_STATUS = 'CANCELLED' THEN " &
                            " UPDATE " &
                                " repricing_invoices " &
                            " SET  " &
                                " status = :P_STATUS " &
                                " , cancel_reason = :P_CANCEL_REASON " &
                            " WHERE " &
                                " (:P_SELECTED_FLAG = 'N' AND repr_inv_id IN ( " & repr_inv_id_str & " ) " &
                                " OR (:P_SELECTED_FLAG <> 'N' AND repr_inv_id IN (SELECT repr_inv_id FROM repricing_invoices WHERE status <> 'CANCELLED'))) ; " &
                        " END IF ; " &
                        " :P_MESSAGE := 'SUCCESS' ;  " &
                    " EXCEPTION  " &
                            " WHEN OTHERS THEN  " &
                              " :P_MESSAGE := 'ERROR IN CANCEL INVOICE - ' || SQLERRM ;  " &
                               " ROLLBACK ;  " &
                    " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_SELECTED_FLAG", OracleType.VarChar, 10).Value = selected_flag
            cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = status
            cmd.Parameters.Add("P_CANCEL_REASON", OracleType.VarChar, 4000).Value = cancel_reason
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000) ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value <> "SUCCESS" Then
                result = "Error|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "Error" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function
    Public Class QueryInvoiceReceiptsData
        Private _grp_num As String
        Private _name As String
        Private _document_num As String
        Private _batch_date As String
        Private _payment_type As String
        Private _applied_amount As String
        Private _repr_recp_id As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property grp_num As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property
        Public Property name As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property
        Public Property document_num As String
            Get
                Return Me._document_num
            End Get
            Set(ByVal value As String)
                If Me._document_num <> value Then
                    Me._document_num = value
                End If
            End Set
        End Property
        Public Property batch_date As String
            Get
                Return Me._batch_date
            End Get
            Set(ByVal value As String)
                If Me._batch_date <> value Then
                    Me._batch_date = value
                End If
            End Set
        End Property
        Public Property payment_type As String
            Get
                Return Me._payment_type
            End Get
            Set(ByVal value As String)
                If Me._payment_type <> value Then
                    Me._payment_type = value
                End If
            End Set
        End Property
        Public Property applied_amount As String
            Get
                Return Me._applied_amount
            End Get
            Set(ByVal value As String)
                If Me._applied_amount <> value Then
                    Me._applied_amount = value
                End If
            End Set
        End Property

        Public Property repr_recp_id As String
            Get
                Return Me._repr_recp_id
            End Get
            Set(ByVal value As String)
                If Me._repr_recp_id <> value Then
                    Me._repr_recp_id = value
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
        Public Property ErrMsg As String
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

    ''================Query Invoice Receipts - End============''
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunRepricingReport(ByVal Param As String, ByVal destFileFormat As String, ByVal destFileName As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", destFileName, Param, destFileFormat)
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
