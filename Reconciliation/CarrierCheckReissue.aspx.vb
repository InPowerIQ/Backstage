'========================================================================
' Purpose : Carrier Check Re-Issue.
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
'' Ramsekar.K       23-Dec-15       Initial 
''
'' Ramsekar.K       13-Sep-16       Revisit Page.
''
'' Ramsekar.K       02-Mar-17       SQL to Client Side Changes.
''
'' Madan            30-Mar-2020     Data type changed from varchar to char - Cloud Migration
''======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Reconciliation_CarrierCheckReissue
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbProcess.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindCheckBatch(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""
        Dim l_connStr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" AND ( chk_bat_id LIKE '{0}' OR batch_name LIKE '{0}' ) ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                            " 	chk_bat_id " & _
                            "	, batch_name " & _
                            "	, batch_date " & _
                            "	, process_through_date " & _
                            "	, recipient_type " & _
                            " FROM " & _
                            "	check_batches " & _
                            " WHERE " & _
                            "	recipient_type = 'CARRIER' " & _
                                EnterKeyCond & _
                            " ORDER BY " & _
                            "	chk_bat_id desc "

            Dim conBatch As New OracleConnection
            conBatch.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmdBatch As New OracleCommand(query, conBatch)
            Dim daBatch As New OracleDataAdapter(cmdBatch)
            Dim dtBatch As New DataTable()

            Try
                conBatch.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daBatch.Fill(dtBatch)

                If endOffset > dtBatch.Rows.Count Then
                    endOffset = dtBatch.Rows.Count
                End If

                If endOffset = dtBatch.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtBatch.Rows(DataItem)("chk_bat_id").ToString
                    itemData.Value = dtBatch.Rows(DataItem)("chk_bat_id").ToString
                    itemData.Attributes("chk_bat_id") = dtBatch.Rows(DataItem)("chk_bat_id").ToString
                    itemData.Attributes("batch_name") = dtBatch.Rows(DataItem)("batch_name").ToString
                    itemData.Attributes("batch_date") = Format(Convert.ToDateTime(dtBatch.Rows(DataItem)("batch_date")), "MM-dd-yyyy")
                    itemData.Attributes("process_through_date") = Format(Convert.ToDateTime(dtBatch.Rows(DataItem)("process_through_date")), "MM-dd-yyyy")
                    itemData.Attributes("recipient_type") = dtBatch.Rows(DataItem)("recipient_type").ToString
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtBatch.Clear()
                daBatch.Dispose()
                cmdBatch.Dispose()
                conBatch.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetDetails(ByVal ChkStatusID As String, ByVal ChkRegID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = ""
        Dim newRecord As String = ""
        Dim reissueRecord As String = ""
        Dim ErrMsg As OracleParameter
        Dim l_NewRecord As OracleParameter
        Dim l_ReissueRecord As OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim detailsQuery As String = " BEGIN	" & _
                                         "  :P_NEW_RECORD := chk_pkg.get_chk_stat_id('NEW');	" & _
                                         " 	:P_REISSUE_RECORD := chk_pkg.get_chk_stat_id('RE-ISSUE');	" & _
                                         " 	:P_MESSAGE := 'SUCCESS';	" & _
                                         " EXCEPTION	" & _
                                         " 	WHEN OTHERS THEN	" & _
                                         " 	:P_MESSAGE := 'Problem in Getting Details - ' || SQLERRM;	" & _
                                         " 	ROLLBACK;	" & _
                                         " END ; "

            cmd = con.CreateCommand
            cmd = New OracleCommand(detailsQuery, con)

            l_NewRecord = New OracleParameter("P_NEW_RECORD", OracleType.Number, 10)
            l_NewRecord.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_NewRecord)

            l_ReissueRecord = New OracleParameter("P_REISSUE_RECORD", OracleType.Number, 10)
            l_ReissueRecord.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_ReissueRecord)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                newRecord = l_NewRecord.Value.ToString
                reissueRecord = l_ReissueRecord.Value.ToString
            End If

            result = ErrMsg.Value + "|" + newRecord + "|" + reissueRecord + "|" + ChkStatusID + "|" + ChkRegID

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function CheckProcess(ByVal chk_reg_id As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try

            Dim ProcessQuery As String = "  BEGIN           " & _
                                         "  FOR rec IN ( SELECT chk_reg_id  FROM check_register WHERE chk_reg_id IN (" & chk_reg_id & ") ) LOOP " & _
                                         " 		chk_pkg.void_reissue_reconc (  p_chk_reg_id => rec.chk_reg_id); " & _
                                         " 	    END LOOP;   " & _
                                         " 		COMMIT;     " & _
                                         "  EXCEPTION       " & _
                                         "      WHEN OTHERS THEN   " & _
                                         " 	    :P_MESSAGE := 'Problem in Process Checks. Please contact Administrator-' || SQLERRM;            " & _
                                         " 	    ROLLBACK ;  " & _
                                         " END ; "

            con.Open()
            cmd = New OracleCommand(ProcessQuery, con)
            cmd.CommandType = Data.CommandType.Text
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            result = ErrMsg.Value.ToString().Trim()

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindCarrierCheck(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal whereCond As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CarrierCheck)
        Dim conCarChk As New OracleConnection
        Dim l_connstr As New ConnString
        conCarChk.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdCarChk As New OracleCommand
        Dim daCarChk As New OracleDataAdapter
        Dim dsCarChk As New DataSet
        Dim CarrCheck As New CarrierCheck
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim CarrCheckList As New System.Collections.Generic.List(Of CarrierCheck)

        If HttpContext.Current.Session("username") Is Nothing Then
            CarrCheck = New CarrierCheck
            CarrCheck.ErrMsg = "Session Expired"
            CarrCheckList.Add(CarrCheck)
            Return CarrCheckList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "chk_void_date" Or expression.FieldName = "chk_date" Then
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
            l_sortExpressions = " ORDER BY chk_date DESC, chk_reg_id "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            conCarChk.Open()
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
                                        " 	cr.chk_reg_id	" & _
                                        " 	, cr.chk_number	" & _
                                        " 	, cr.amount_chk	" & _
                                        " 	, cr.chk_void_date	" & _
                                        " 	, cr.chk_date	" & _
                                        " 	, cr.chk_bat_id	" & _
                                        " 	, cr.amount_dep	" & _
                                        " 	, cr.amount_void	" & _
                                        " 	, cr.chk_reg_type	" & _
                                        " 	, pa.fid_ssn	fid_ssn " & _
                                        " 	, cs.chk_status	" & _
                                        " 	, cs.chk_status_id	" & _
                                        " 	, cr.memo	" & _
                                        " 	, TRIM(pa.name) || DECODE(pa.suffix, NULL, NULL, ' ' || TRIM(pa.suffix) ) || DECODE(pa.first_name, NULL, '', ', ' || TRIM(pa.first_name ))  || DECODE(pa.middle_initial, NULL, NULL, ' ' || TRIM(pa.middle_initial))  recipientName " & _
                                        " FROM  " & _
                                        " 	check_register cr	  " & _
                                        " 	JOIN check_status cs ON ( cs.chk_status_id = cr.chk_status_id )  " & _
                                        " 	JOIN check_batches cb ON ( cb.chk_bat_id = cr.chk_bat_id )  " & _
                                        " 	JOIN check_batch_types cbt ON ( cbt.chk_bat_typ_id = cb.chk_bat_typ_id )  " & _
                                        "   LEFT JOIN parties pa ON ( pa.pty_id = cr.pty_id ) " & _
                                        " WHERE  " & _
                                        " 	1 = 1  " & _
                                            whereCond.ToUpper &
                                        " 	AND cr.reconciliation_date IS NULL  " & _
                                        " 	AND cs.CHK_STATUS = 'PRINTED'  " & _
                                        " 	AND cbt.chk_bat_typ_code = 'CARR_PAY'  " & _
                                        " 	AND cb.recipient_type = 'CARRIER' " & _
                                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmdCarChk = New OracleCommand(query, conCarChk)
            daCarChk.SelectCommand = cmdCarChk
            daCarChk.Fill(dsCarChk)

            For Each drCarrCheck As DataRow In dsCarChk.Tables(0).Rows
                CarrCheck = New CarrierCheck
                CarrCheck.chk_reg_id = drCarrCheck("chk_reg_id").ToString

                If drCarrCheck("chk_void_date").ToString <> "" Then
                    CarrCheck.chk_void_date = Format(drCarrCheck("chk_void_date"), "MM-dd-yyyy")
                End If

                If drCarrCheck("chk_date").ToString <> "" Then
                    CarrCheck.chk_date = Format(drCarrCheck("chk_date"), "MM-dd-yyyy")
                End If

                CarrCheck.chk_number = drCarrCheck("chk_number").ToString
                CarrCheck.amount_chk = String.Format("{0:n2}", drCarrCheck("amount_chk"))
                CarrCheck.chk_bat_id = drCarrCheck("chk_bat_id").ToString
                CarrCheck.amount_dep = String.Format("{0:n2}", drCarrCheck("amount_dep"))
                CarrCheck.amount_void = String.Format("{0:n2}", drCarrCheck("amount_void"))
                CarrCheck.chk_reg_type = drCarrCheck("chk_reg_type").ToString
                CarrCheck.fid_ssn = drCarrCheck("fid_ssn").ToString
                CarrCheck.chk_status = drCarrCheck("chk_status").ToString
                CarrCheck.chk_status_id = drCarrCheck("chk_status_id").ToString
                CarrCheck.memo = drCarrCheck("memo").ToString
                CarrCheck.recipientName = drCarrCheck("recipientName").ToString
                CarrCheck.RowCount = drCarrCheck("HeaderCnt").ToString
                CarrCheck.ErrMsg = "SUCCESS"
                CarrCheckList.Add(CarrCheck)
            Next

        Catch ex As Exception
            CarrCheck = New CarrierCheck
            CarrCheck.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CarrCheckList.Add(CarrCheck)
        Finally
            dsCarChk.Clear()
            daCarChk.Dispose()
            cmdCarChk.Dispose()
            conCarChk.Close()
        End Try
        Return CarrCheckList
    End Function

    Public Class CarrierCheck
        Private _chk_reg_id As String
        Private _chk_number As String
        Private _amount_chk As String
        Private _chk_void_date As String
        Private _chk_date As String
        Private _chk_bat_id As String
        Private _amount_dep As String
        Private _amount_void As String
        Private _chk_reg_type As String
        Private _fid_ssn As String
        Private _chk_status As String
        Private _chk_status_id As String
        Private _memo As String
        Private _recipientName As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property chk_reg_id() As String
            Get
                Return Me._chk_reg_id
            End Get
            Set(ByVal value As String)
                If Me._chk_reg_id <> value Then
                    Me._chk_reg_id = value
                End If
            End Set
        End Property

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

        Public Property amount_dep() As String
            Get
                Return Me._amount_dep
            End Get
            Set(ByVal value As String)
                If Me._amount_dep <> value Then
                    Me._amount_dep = value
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

        Public Property chk_reg_type() As String
            Get
                Return Me._chk_reg_type
            End Get
            Set(ByVal value As String)
                If Me._chk_reg_type <> value Then
                    Me._chk_reg_type = value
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

        Public Property chk_status_id() As String
            Get
                Return Me._chk_status_id
            End Get
            Set(ByVal value As String)
                If Me._chk_status_id <> value Then
                    Me._chk_status_id = value
                End If
            End Set
        End Property

        Public Property memo() As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
                End If
            End Set
        End Property

        Public Property recipientName() As String
            Get
                Return Me._recipientName
            End Get
            Set(ByVal value As String)
                If Me._recipientName <> value Then
                    Me._recipientName = value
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
    Public Shared Function CarrierCheckUpdate(ByVal CarrierCheckXML As String) As String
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
            Dim UpdateQuery As String = " DECLARE	        " & _
                                        " 	l_clob  CLOB ;	" & _
                                        " BEGIN	            " & _
                                        " 	DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ;	" & _
                                        " 	l_clob := :P_CARR_CHK_DTLS ;	            " & _
                                        " FOR check_rec IN 	    " & _
                                        " 	(	                " & _
                                        " 		SELECT	        " & _
                                        " 			backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X),'/CHK_DTLS/MEMO')))	memo	    " & _
                                        " 			, TRIM(EXTRACTVALUE(VALUE(X),'/CHK_DTLS/CHK_REG_ID'))                           chk_reg_id	" & _
                                        " 		FROM	" & _
                                        " 			TABLE(XMLSEQUENCE(XMLTYPE(l_clob).extract('/CARR_CHK_DTLS/CHK_DTLS')))         	X		    " & _
                                        " 	)	        " & _
                                        " LOOP	        " & _
                                        " 	UPDATE	    " & _
                                        " 		check_register	" & _
                                        " 	SET 	    " & _
                                        " 		memo = check_rec.memo	" & _
                                        " 	WHERE	    " & _
                                        " 		chk_reg_id = check_rec.chk_reg_id ;	    " & _
                                        " 	END LOOP;	" & _
                                        " 	:P_MESSAGE := 'SUCCESS' ;	" & _
                                        " EXCEPTION	    " & _
                                        " 	WHEN OTHERS THEN	" & _
                                        " 	:P_MESSAGE := 'ERROR IN UPDATING -  ' || SQLERRM;	" & _
                                        " 	ROLLBACK ;	" & _
                                        " END; "

            cmd = New OracleCommand(UpdateQuery, con)
            cmd.Parameters.Add("P_CARR_CHK_DTLS", OracleType.Clob).Value = CarrierCheckXML
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            result = ErrMsg.Value.ToString().Trim()

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindDetailsPart(ByVal ChkRegID As String) As System.Collections.Generic.IList(Of ShowDetailsInfo)
        Dim l_sqlconnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim daDetails As New OracleDataAdapter
        Dim dsDetails As New DataSet
        Dim ShowDetailsInfoList As New System.Collections.Generic.List(Of ShowDetailsInfo)
        Dim l_ShowDetailsInfo As New ShowDetailsInfo
        Dim con As New OracleConnection
        con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ShowDetailsInfo = New ShowDetailsInfo
            l_ShowDetailsInfo.ErrMsg = "Session Expired"
            ShowDetailsInfoList.Add(l_ShowDetailsInfo)
        End If

        Try
            con.Open()

            Dim DetailsQuery As String = " SELECT			    " & _
                                         " 	cr.chk_reg_id		" & _
                                         " 	, cr.chk_number		" & _
                                         " 	, cr.amount_chk		" & _
                                         " 	, cr.chk_void_date	" & _
                                         " 	, cr.chk_date		" & _
                                         " 	, cr.chk_bat_id		" & _
                                         " 	, ba.bnk_acc_code	" & _
                                         " 	, ba.description	" & _
                                         " 	, pa.fid_ssn		" & _
                                         " 	, cs.chk_status		" & _
                                         " 	, cr.memo			" & _
                                         " 	, g.grp_num			" & _
                                         " 	, g.name			" & _
                                         " 	, brh.carrier_bill_date			" & _
                                         " 	, brh.carrier_policy_num		" & _
                                         " 	, brh.carrier_bill_num			" & _
                                         " 	, TRIM(pa.name) || DECODE(pa.suffix, NULL, NULL, ' ' || TRIM(pa.suffix) ) || DECODE(pa.first_name, NULL, '', ', ' || TRIM(pa.first_name ))  || DECODE(pa.middle_initial, NULL, NULL, ' ' || TRIM(pa.middle_initial))	 carrierName	" & _
                                         " FROM			        " & _
                                         " 	check_register cr	" & _
                                         " 	JOIN check_status cs ON ( cs.chk_status_id = cr.chk_status_id )			" & _
                                         " 	JOIN bill_recon_check_register brcr ON ( brcr.chk_reg_id = cr.chk_reg_id)			" & _
                                         " 	JOIN bill_reconciliation_hdrs brh ON ( brh.bil_rec_hdr_id = brcr.bil_rec_hdr_id )	" & _
                                         " 	JOIN groups g ON ( g.grp_id = brh.grp_id )			" & _
                                         " 	LEFT JOIN bank_accounts ba ON ( ba.bnk_acc_id = cr.bnk_acc_id )			" & _
                                         " 	LEFT JOIN parties pa ON ( pa.pty_id = cr.pty_id )			            " & _
                                         " WHERE			" & _
                                         " 	cr.chk_reg_id = :P_CHK_REG_ID "


            cmd = New OracleCommand(DetailsQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_CHK_REG_ID", OracleType.Number).Value = ChkRegID

            daDetails.SelectCommand = cmd
            daDetails.Fill(dsDetails)

            For Each drDetails As DataRow In dsDetails.Tables(0).Rows
                l_ShowDetailsInfo = New ShowDetailsInfo
                l_ShowDetailsInfo.chk_reg_id = drDetails("chk_reg_id")
                l_ShowDetailsInfo.chk_number = drDetails("chk_number").ToString
                l_ShowDetailsInfo.amount_chk = String.Format("{0:n2}", drDetails("amount_chk"))

                If drDetails("chk_void_date").ToString <> "" Then
                    l_ShowDetailsInfo.chk_void_date = Format(drDetails("chk_void_date"), "MM-dd-yyyy")
                End If

                If drDetails("chk_date").ToString <> "" Then
                    l_ShowDetailsInfo.chk_date = Format(drDetails("chk_date"), "MM-dd-yyyy")
                End If

                l_ShowDetailsInfo.chk_bat_id = drDetails("chk_bat_id").ToString
                l_ShowDetailsInfo.bnk_acc_code = drDetails("bnk_acc_code").ToString

                l_ShowDetailsInfo.description = drDetails("description").ToString
                l_ShowDetailsInfo.fid_ssn = drDetails("fid_ssn").ToString
                l_ShowDetailsInfo.chk_status = drDetails("chk_status").ToString
                l_ShowDetailsInfo.memo = drDetails("memo").ToString
                l_ShowDetailsInfo.grp_num = drDetails("grp_num").ToString
                l_ShowDetailsInfo.name = drDetails("name").ToString

                If drDetails("carrier_bill_date").ToString <> "" Then
                    l_ShowDetailsInfo.carrier_bill_date = Format(drDetails("carrier_bill_date"), "MM-dd-yyyy")
                End If

                l_ShowDetailsInfo.carrier_policy_num = drDetails("carrier_policy_num").ToString
                l_ShowDetailsInfo.carrier_bill_num = drDetails("carrier_bill_num").ToString
                l_ShowDetailsInfo.carrierName = drDetails("carrierName").ToString

                l_ShowDetailsInfo.ErrMsg = "SUCCESS"
                ShowDetailsInfoList.Add(l_ShowDetailsInfo)
            Next

        Catch ex As Exception
            l_ShowDetailsInfo = New ShowDetailsInfo
            l_ShowDetailsInfo.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ShowDetailsInfoList.Add(l_ShowDetailsInfo)
        Finally
            dsDetails.Clear()
            daDetails.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ShowDetailsInfoList
    End Function

    Public Class ShowDetailsInfo
        Private _chk_reg_id As String
        Private _chk_number As String
        Private _amount_chk As String
        Private _chk_void_date As String
        Private _chk_date As String
        Private _chk_bat_id As String
        Private _bnk_acc_code As String
        Private _description As String
        Private _fid_ssn As String
        Private _chk_status As String
        Private _memo As String
        Private _grp_num As String
        Private _name As String
        Private _carrier_bill_date As String
        Private _carrier_policy_num As String
        Private _carrier_bill_num As String
        Private _carrierName As String
        Private _errMsg As String

        Public Property chk_reg_id() As String
            Get
                Return Me._chk_reg_id
            End Get
            Set(ByVal value As String)
                If Me._chk_reg_id <> value Then
                    Me._chk_reg_id = value
                End If
            End Set
        End Property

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

        Public Property memo() As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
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

        Public Property carrier_policy_num() As String
            Get
                Return Me._carrier_policy_num
            End Get
            Set(ByVal value As String)
                If Me._carrier_policy_num <> value Then
                    Me._carrier_policy_num = value
                End If
            End Set
        End Property

        Public Property carrier_bill_num() As String
            Get
                Return Me._carrier_bill_num
            End Get
            Set(ByVal value As String)
                If Me._carrier_bill_num <> value Then
                    Me._carrier_bill_num = value
                End If
            End Set
        End Property

        Public Property carrierName() As String
            Get
                Return Me._carrierName
            End Get
            Set(ByVal value As String)
                If Me._carrierName <> value Then
                    Me._carrierName = value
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

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
