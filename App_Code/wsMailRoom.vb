'=====================================================================================
'' Purpose : Common function for menu under "MailRoom"

''   Who                    When                What  
'' ----------            -----------           -------
'' Karthik,               01-Feb-2017           Remove GetCheckDetails, GetClaimDetails and GetPayment webmethods.
''                                              Modify GetPaymentBatches to implement transaction.
'' Balkis                                       Modified GetLocation function.
''
'' Ramsekar.K             20-Mar-2017           Implemented Paging and additionally added two colums chk_bat_status_id and chk_bat_typ_id in GetPrintEDAS 
''
'' Saranya. A             20-Mar-2017           Added chk_bat_status_id column in GetCheckList funtion
''
'' Ramsekar.K             21-Mar-2017           Implemented Paging and Change filter expression in GetCheckreg() and 
''                                              Check claim_date filter value in GetClaimPaid().
''
'' Vijaya Vaishnavi.J.M   28-Mar-2017           Added TRUNC(cb.creation_date) in GetCheckList funtion
''
'' Saranya. A             03-Apr-2017           Added SortExpression for GetRefundBatchList()
''
'' Saranya. A             18-Dec-2019           Added member_id coloumn in GetRefundReceipts(), GetCheckreg() and GetClaimPaid()
''
'' Nandini. R             20-Dec-2022           Made query changes in GetCheckBatchList() for EFT
'' 
'=============================================================================================================================================================
Imports Microsoft.VisualBasic
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Collections.Generic
Imports System.Linq
Imports System.IO

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()>
<WebService(Namespace:="http://tempuri.org/")>
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)>
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()>
Public Class wsMailRoom
    Inherits System.Web.Services.WebService
    Dim l_sqlConstr As New ConnString

    '' Added by Sethupathi on 28-Aug-2015
    <WebMethod(EnableSession:=True)>
    Public Function GetBatchList(ByVal sortExperssion As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of RMILetters)
        Dim Batchcon As New OracleConnection
        Batchcon.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim Batchcmd As New OracleCommand
        Dim daBatch As New OracleDataAdapter
        Dim dsBatch As New DataSet()
        Dim BatchList As New System.Collections.Generic.List(Of RMILetters)
        Dim RMILetters As New RMILetters
        Dim RMIQury As String = String.Empty

        Try
            Batchcon.Open()
            RMIQury = "SELECT  " &
                               " rib.rmi_bat_id                                rmi_bat_id " &
                               ", rib.Description                              Description " &
                               ",TO_CHAR(rib.batch_date,'DD-MON-YY')           batch_date" &
                       "  FROM " &
                               " request_more_info_batches rib  " &
                               " WHERE " &
                                       " 1=1 " & filterExpression.ToUpper

            Batchcmd = New OracleCommand(RMIQury, Batchcon)
            daBatch.SelectCommand = Batchcmd
            daBatch.Fill(dsBatch)

            For Each drBatch As DataRow In dsBatch.Tables(0).Rows

                RMILetters = New RMILetters
                RMILetters.Description = drBatch("Description").ToString
                RMILetters.batch_date = drBatch("batch_date").ToString
                RMILetters.rmi_bat_id = drBatch("rmi_bat_id").ToString
                RMILetters.RowCount = dsBatch.Tables(0).Rows.Count
                RMILetters.ErrMsg = "SUCCESS"
                BatchList.Add(RMILetters)
            Next
        Catch ex As Exception
            RMILetters = New RMILetters
            RMILetters.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BatchList.Add(RMILetters)

        Finally
            dsBatch.Clear()
            daBatch.Dispose()
            Batchcmd.Dispose()
            Batchcon.Close()
        End Try
        Return BatchList
    End Function

    '' Added by Shahithya on 01-Sep-2015
    '' Added SortExpression by Saranya. A on 03-Apr-2017
    <WebMethod(EnableSession:=True)>
    Public Function GetRefundBatchList(ByVal sortExperssion As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of RefundRequests)
        Dim RefunddBatCon As New OracleConnection
        RefunddBatCon.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim RefunddBatCmd As New OracleCommand
        Dim daRefBat As New OracleDataAdapter
        Dim dsRefBat As New DataSet()
        Dim RefundList As New System.Collections.Generic.List(Of RefundRequests)
        Dim l_RefundReq As New RefundRequests
        Dim RefReqQuery As String = String.Empty
        Dim l_sortExpressions As String

        l_sortExpressions = " ORDER BY " & If(sortExperssion = String.Empty, "ref_bat_id desc", sortExperssion)

        Try
            RefunddBatCon.Open()
            RefReqQuery = " SELECT * FROM ( " &
                                            " SELECT " &
                                                        " q.* " &
                                                        " , ROW_NUMBER() OVER (  " & l_sortExpressions & " ) rnum " &
                                                        " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                            " FROM (    " &
                                                        "  SELECT  " &
                                                                   " rrb.ref_bat_id            ref_bat_id  " &
                                                                   ", rrb.batch_date            batch_date  " &
                                                                   ", rrb.batch_status         batch_status " &
                                                                   ", rrb.Description          Description " &
                                                        " FROM    " &
                                                                   " refund_request_batches rrb            " &
                                                    " ) q WHERE 1 = 1 " & filterExpression.ToUpper & " " &
                                            " ) "

            RefunddBatCmd = New OracleCommand(RefReqQuery, RefunddBatCon)
            daRefBat.SelectCommand = RefunddBatCmd
            daRefBat.Fill(dsRefBat)

            For Each drRefBatch As DataRow In dsRefBat.Tables(0).Rows

                l_RefundReq = New RefundRequests
                l_RefundReq.ref_bat_id = drRefBatch("ref_bat_id").ToString
                l_RefundReq.batch_date = Format(drRefBatch("batch_date"), "MM-dd-yyyy")
                l_RefundReq.batch_status = drRefBatch("batch_status").ToString
                l_RefundReq.Description = drRefBatch("Description").ToString
                l_RefundReq.RowCount = dsRefBat.Tables(0).Rows.Count
                l_RefundReq.ErrMsg = "SUCCESS"
                RefundList.Add(l_RefundReq)
            Next
        Catch ex As Exception
            l_RefundReq = New RefundRequests
            l_RefundReq.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RefundList.Add(l_RefundReq)

        Finally
            dsRefBat.Clear()
            daRefBat.Dispose()
            RefunddBatCmd.Dispose()
            RefunddBatCon.Close()
        End Try
        Return RefundList
    End Function

    '' Added by Shahithya on 14-Sep-2015
    '' Date format changes (chk_date) - Ramsekar.K (22-Nov-2016)
    '' Changed by Saranya. A on 18-Dec-2019 for Member ID changes
    <WebMethod(EnableSession:=True)>
    Public Function GetRefundReceipts(ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of RefundReceipts)
        Dim RefundRecepCon As New OracleConnection
        RefundRecepCon.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim RefundRecepCmd As New OracleCommand
        Dim daRefRece As New OracleDataAdapter
        Dim dsRefRece As New DataSet()
        Dim RefundRecepList As New System.Collections.Generic.List(Of RefundReceipts)
        Dim l_RefundRecep As New RefundReceipts
        Dim RefRecepQuery As String = String.Empty
        Dim l_filterExpression As String = ""

        Dim l_sortExpressions, filterExpressionVal As String


        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "chk_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        Try
            'RefundRecepCon.Open()
            RefRecepQuery = " SELECT    " &
                                        " cr.chk_reg_id		                      ChkRegId " &
                                        ", cr.pty_id                              pty_id " &
                                        ", cr.bnk_acc_id                          bnk_acc_id " &
                                        ", pts.fid_ssn		                      fid_ssn " &
                                        ", pts.member_id		                  member_id " &
                                        ", pts.name			                      name " &
                                        ", cr.amount_dep                          amount_dep " &
                                        ", TRUNC(cr.chk_date)           		  chk_date " &
                                        ", cr.chk_reg_type					      chk_reg_type " &
                                        ", cr.memo						          Memo " &
                                        ", cr.chk_number					      chk_number " &
                            " FROM      " &
                                        " check_register cr  " &
                                        " LEFT JOIN parties pts      ON (pts.pty_id = cr.pty_id ) " &
                            " WHERE     " &
                                        " cr.chk_reg_type = 'DEPOSIT' " & l_filterExpression.ToUpper


            RefundRecepCmd = New OracleCommand(RefRecepQuery, Session("ConnRefundReceipt"))
            RefundRecepCmd.Transaction = Session("TransRefundReceipt")
            daRefRece.SelectCommand = RefundRecepCmd
            daRefRece.Fill(dsRefRece)

            For Each drRefRecep As DataRow In dsRefRece.Tables(0).Rows

                l_RefundRecep = New RefundReceipts
                l_RefundRecep.fid_ssn = drRefRecep("fid_ssn").ToString
                l_RefundRecep.member_id = drRefRecep("member_id").ToString
                l_RefundRecep.name = drRefRecep("name").ToString
                l_RefundRecep.amount_dep = drRefRecep("amount_dep").ToString
                If drRefRecep("chk_date").ToString <> "" Then
                    l_RefundRecep.chk_date = Format(drRefRecep("chk_date"), "MM-dd-yyyy")
                End If
                l_RefundRecep.chk_reg_type = drRefRecep("chk_reg_type").ToString
                l_RefundRecep.Memo = drRefRecep("Memo").ToString
                l_RefundRecep.chk_number = drRefRecep("chk_number").ToString
                l_RefundRecep.ChkRegId = drRefRecep("ChkRegId").ToString
                l_RefundRecep.pty_id = drRefRecep("pty_id").ToString
                l_RefundRecep.bnk_acc_id = drRefRecep("bnk_acc_id").ToString
                l_RefundRecep.RowCount = dsRefRece.Tables(0).Rows.Count
                l_RefundRecep.ErrMsg = "SUCCESS"
                RefundRecepList.Add(l_RefundRecep)
            Next

        Catch ex As Exception
            l_RefundRecep = New RefundReceipts
            l_RefundRecep.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RefundRecepList.Add(l_RefundRecep)
        Finally
            dsRefRece.Clear()
            daRefRece.Dispose()
            RefundRecepCmd.Dispose()
            'RefundRecepCon.Close()
        End Try
        Return RefundRecepList
    End Function
    '' Added by Shahithya on 16-Sep-2015
    <WebMethod(EnableSession:=True)>
    Public Function GetRefundPayments(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            query = " SELECT    " &
                                " rpv.fid_ssn	                                FidSsn " &
                                " , rpv.pty_id                                  ptyid " &
                                " , rpv.provider	                            Provider " &
                                " , TO_CHAR(rpv.requested_amt, '9,999,999.99')	RequestedAmt " &
                                " , TO_CHAR(rpv.open_amt, '9,999,999.99')	    OpenAmt " &
                                " , TO_CHAR(rpv.creation_date,'DD-MON-YY')	    CreationDate " &
                                " , rpv.bnk_acc_name	                        BankName " &
                                " , rpv.bnk_acc_code	                        Bankcode " &
                    " FROM      " &
                                " refund_payments_view rpv " &
                    " WHERE     " &
                                "  rpv.fid_ssn LIKE '" & matchStr & "'" &
                                "  OR rpv.provider LIKE '" & matchStr & "'" &
                    " ORDER BY  " &
                                " rpv.provider " &
                                " , rpv.creation_date desc "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPaymt As New OracleDataAdapter(cmd)
            Dim dtPaymt As New DataTable()

            Try
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest

                daPaymt.Fill(dtPaymt)

                If endOffset > dtPaymt.Rows.Count Then
                    endOffset = dtPaymt.Rows.Count
                End If

                If endOffset = dtPaymt.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtPaymt.Rows(DataItem)("FidSsn").ToString()
                    itemData.Value = dtPaymt.Rows(DataItem)("ptyid").ToString()
                    itemData.Attributes("FidSsn") = dtPaymt.Rows(DataItem)("FidSsn").ToString()
                    itemData.Attributes("ptyid") = dtPaymt.Rows(DataItem)("ptyid").ToString()
                    itemData.Attributes("Provider") = dtPaymt.Rows(DataItem)("Provider").ToString()
                    itemData.Attributes("RequestedAmt") = dtPaymt.Rows(DataItem)("RequestedAmt").ToString()
                    itemData.Attributes("OpenAmt") = dtPaymt.Rows(DataItem)("OpenAmt").ToString()
                    itemData.Attributes("CreationDate") = dtPaymt.Rows(DataItem)("CreationDate").ToString()
                    itemData.Attributes("BankName") = dtPaymt.Rows(DataItem)("BankName").ToString()
                    itemData.Attributes("Bankcode") = dtPaymt.Rows(DataItem)("Bankcode").ToString()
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
                dtPaymt.Dispose()
                daPaymt.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetBalance(ByVal amountdep As String, ByVal tot_app_amt As String, ByVal chk_reg_id As String, ByVal app_amt As String) As String
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim l_bal As String = ""

        Dim query As String = String.Empty
        Try
            Dim sQuery As String = " SELECT " &
                                            " (NVL(:P_AMOUNT_DEP,0) - (NVL(:P_TOTAL_APPLIED_AMOUNT,pym_pkg.get_chk_reg_applied(:P_CHK_REG_ID)) + NVL(:P_APPLY_AMOUNT,0))) balance " &
                                   " FROM   " &
                                            " check_register cr " &
                                   " WHERE  " &
                                            " cr.chk_reg_type ='DEPOSIT' "
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_AMOUNT_DEP", OracleType.VarChar).Value = amountdep
            cmd.Parameters.Add("P_TOTAL_APPLIED_AMOUNT", OracleType.VarChar).Value = tot_app_amt
            cmd.Parameters.Add("P_APPLY_AMOUNT", OracleType.VarChar).Value = app_amt
            cmd.Parameters.Add("P_CHK_REG_ID", OracleType.VarChar).Value = chk_reg_id
            l_bal = cmd.ExecuteScalar
            con.Close()
        Catch ex As Exception
            l_bal = ex.Message
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_bal
    End Function


    '' Added by Sethupathi on 28-Aug-2015
    Public Class RMILetters
        Private _Description As String
        Private _BatchDate As String
        Private _rmi_bat_id As String
        Private _RowCount As String
        Private _errMsg As String

        Public Property Description() As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
                End If
            End Set
        End Property

        Public Property batch_date() As String
            Get
                Return Me._BatchDate
            End Get
            Set(ByVal value As String)
                If Me._BatchDate <> value Then
                    Me._BatchDate = value
                End If
            End Set
        End Property

        Public Property rmi_bat_id() As String
            Get
                Return Me._rmi_bat_id
            End Get
            Set(ByVal value As String)
                If Me._rmi_bat_id <> value Then
                    Me._rmi_bat_id = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg = value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    '' Added by Shahithya on 01-Sep-2015
    Public Class RefundRequests
        Private _ref_bat_id As String
        Private _BatchDate As String
        Private _BatchStatus As String
        Private _Description As String
        Private _RowCount As String
        Private _errMsg As String

        Public Property ref_bat_id() As String
            Get
                Return Me._ref_bat_id
            End Get
            Set(ByVal value As String)
                If Me._ref_bat_id <> value Then
                    Me._ref_bat_id = value
                End If
            End Set
        End Property

        Public Property batch_date() As String
            Get
                Return Me._BatchDate
            End Get
            Set(ByVal value As String)
                If Me._BatchDate <> value Then
                    Me._BatchDate = value
                End If
            End Set
        End Property

        Public Property batch_status() As String
            Get
                Return Me._BatchStatus
            End Get
            Set(ByVal value As String)
                If Me._BatchStatus <> value Then
                    Me._BatchStatus = value
                End If
            End Set
        End Property

        Public Property Description() As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg = value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    '' Added by Shahithya on 14-Sep-2015
    Public Class RefundReceipts
        Private _fid_ssn As String
        Private _member_id As String
        Private _name As String
        Private _amount_dep As String
        Private _chk_date As String
        Private _chk_reg_type As String
        Private _Memo As String
        Private _chk_number As String
        Private _ChkRegId As String
        Private _pty_id As String
        Private _bnk_acc_id As String
        Private _RowCount As String
        Private _errMsg As String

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

        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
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

        Public Property Memo() As String
            Get
                Return Me._Memo
            End Get
            Set(ByVal value As String)
                If Me._Memo <> value Then
                    Me._Memo = value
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

        Public Property ChkRegId() As String
            Get
                Return Me._ChkRegId
            End Get
            Set(ByVal value As String)
                If Me._ChkRegId <> value Then
                    Me._ChkRegId = value
                End If
            End Set
        End Property

        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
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

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg = value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    '' Added by Kavikumar for CreatePaymentBatch on 04-oct-2015
    <WebMethod(EnableSession:=True)>
    Public Function GetPaymentBatches(ByVal pageIndex As String, ByVal pageSize As Int16, ByVal sortExperssion As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of PaymentBatch)
        Dim conPayment As New OracleConnection
        conPayment.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdPayment As New OracleCommand
        Dim daPayment As New OracleDataAdapter
        Dim dsPayment As New DataSet()
        Dim PaymentBatchList As New System.Collections.Generic.List(Of PaymentBatch)
        Dim l_PaymentBatch As New PaymentBatch
        Dim query As String = String.Empty
        Dim whereCond As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim GrpCondition As String

        sortExperssion = " ORDER BY " & If(sortExperssion = String.Empty, "PayBatchId DESC", sortExperssion)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        If (filterExpression <> "" Or GrpCondition <> "") Then

            Try
                query = String.Format(" SELECT * FROM ( " &
                                                        " SELECT    " &
                                                                    " q.* " &
                                                                    " , ROW_NUMBER() OVER (  " & sortExperssion & " ) rnum " &
                                                                    " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                        " FROM (    " &
                                                                    "SELECT " &
                                                                            " pb.pay_bat_id              PayBatchId" &
                                                                            " , pb.batch_date            BatchDate " &
                                                                            " , pb.batch_name            BatchName " &
                                                                            " , pb.process_through_date  ProcessDate " &
                                                                            " , pb.recipient_type        RecipientType" &
                                                                    " FROM  " &
                                                                            " Payment_Batches pb " &
                                                                " ) q   WHERE  1 = 1 " & filterExpression.ToUpper &
                                                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo)

                If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                        cmdPayment = New OracleCommand(query, HttpContext.Current.Session("ConnCreatePaymentBatch"))
                        cmdPayment.Transaction = HttpContext.Current.Session("TransCreatePaymentBatch")
                    Else
                        conPayment.Open()
                        cmdPayment = New OracleCommand(query, conPayment)
                    End If
                Else
                    conPayment.Open()
                    cmdPayment = New OracleCommand(query, conPayment)
                End If

                daPayment.SelectCommand = cmdPayment
                daPayment.Fill(dsPayment)

                For Each drPayment As DataRow In dsPayment.Tables(0).Rows
                    l_PaymentBatch = New PaymentBatch
                    l_PaymentBatch.BatchId = drPayment("PayBatchId").ToString
                    l_PaymentBatch.BatchName = drPayment("BatchName").ToString
                    l_PaymentBatch.BatchDate = Format(drPayment("BatchDate"), "MM-dd-yyyy")
                    l_PaymentBatch.RecipientType = drPayment("RecipientType").ToString
                    l_PaymentBatch.ProcessDate = Format(drPayment("ProcessDate"), "MM-dd-yyyy")
                    l_PaymentBatch.RowCount = drPayment("rows_count").ToString
                    l_PaymentBatch.ErrMsg = "SUCCESS"
                    PaymentBatchList.Add(l_PaymentBatch)
                Next
            Catch ex As Exception
                l_PaymentBatch = New PaymentBatch
                l_PaymentBatch.ErrMsg = ex.Message.Replace("""", "'")
                PaymentBatchList.Add(l_PaymentBatch)
            Finally
                dsPayment.Clear()
                daPayment.Dispose()
                cmdPayment.Dispose()
                conPayment.Close()
            End Try
        End If

        Return PaymentBatchList
    End Function

    '' Added by Kavikumar for CreatePaymentBatch on 04-oct-2015
    Public Class PaymentBatch
        Private _BatchId As String
        Private _BatchName As String
        Private _BatchDate As String
        Private _RecipientType As String
        Private _ProcessDate As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property BatchId() As String
            Get
                Return Me._BatchId
            End Get
            Set(ByVal value As String)
                If Me._BatchId <> value Then
                    Me._BatchId = value
                End If
            End Set
        End Property

        Public Property BatchName() As String
            Get
                Return Me._BatchName
            End Get
            Set(ByVal value As String)
                If Me._BatchName <> value Then
                    Me._BatchName = value
                End If
            End Set
        End Property

        Public Property BatchDate() As String
            Get
                Return Me._BatchDate
            End Get
            Set(ByVal value As String)
                If Me._BatchDate <> value Then
                    Me._BatchDate = value
                End If
            End Set
        End Property

        Public Property RecipientType() As String
            Get
                Return Me._RecipientType
            End Get
            Set(ByVal value As String)
                If Me._RecipientType <> value Then
                    Me._RecipientType = value
                End If
            End Set
        End Property

        Public Property ProcessDate() As String
            Get
                Return Me._ProcessDate
            End Get
            Set(ByVal value As String)
                If Me._ProcessDate <> value Then
                    Me._ProcessDate = value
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

    '' Added by Kavikumar for CreatePaymentBatch on 04-oct-2015
    <WebMethod(EnableSession:=True)>
    Public Function GetLocation(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim whereCond As String = ""
        Dim l_SortExperssion As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        If context("matchStr") <> "" Then
            l_SortExperssion = context("matchStr").ToString.ToUpper & "%"

            whereCond = " WHERE " &
                                " ( " &
                                    " rl.rep_loc_code like '" & l_SortExperssion & "'" &
                                    " OR g.grp_num like '" & l_SortExperssion & "'" &
                                    " OR g.name like '" & l_SortExperssion & "'" &
                                    " OR rl.description like '" & l_SortExperssion & "'" &
                                " ) "

        Else
            l_SortExperssion = "%"
            whereCond = ""
        End If

        If context("ID") <> "" Then
            whereCond = whereCond & " AND rl.rep_loc_id =" & context("ID")
        End If

        If context("matchStr") <> "" Then
            query = " SELECT    " &
                                " rl.rep_loc_id     " &
                                " , rl.rep_loc_code " &
                                " , rl.description  " &
                                " , g.grp_id        " &
                                " , g.grp_num       " &
                                " , g.name          " &
                     " FROM     " &
                                " reporting_locations 	rl " &
                                " JOIN groups	        g	ON ( g.grp_id = rl.grp_id ) " &
                                whereCond &
                 " ORDER BY     " &
                                " rl.rep_loc_code "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daBillGen As New OracleDataAdapter(cmd)
            Dim dtBillGen As New DataTable()

            Try
                con.Open()
                daBillGen.Fill(dtBillGen)

                For Each dtRow As DataRow In dtBillGen.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("rep_loc_code").ToString()
                    itemData.Value = dtRow("rep_loc_id").ToString()
                    itemData.Attributes.Add("grp_num", dtRow("grp_num").ToString())
                    itemData.Attributes.Add("name", dtRow("name").ToString())
                    itemData.Attributes.Add("rep_loc_code", dtRow("rep_loc_code").ToString())
                    itemData.Attributes.Add("description", dtRow("description").ToString())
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
            Finally
                dtBillGen.Dispose()
                daBillGen.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    '' Added by Kavikumar for CreatePaymentBatch on 10-oct-2015
    <WebMethod(EnableSession:=True)>
    Public Function GetDetails(ByVal ClmHdrId As String, ByVal sortExpression As String) As System.Collections.Generic.IList(Of ClmDetails)
        Dim conDetails As New OracleConnection
        conDetails.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdDetails As New OracleCommand
        Dim daDetails As New OracleDataAdapter
        Dim dsDetails As New DataSet()
        Dim DetailsList As New System.Collections.Generic.List(Of ClmDetails)
        Dim l_Details As New ClmDetails
        Dim query As String = String.Empty

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "Dos_from DESC", sortExpression)

        If ClmHdrId <> "" Then

            Try
                query = String.Format(" SELECT * FROM ( " &
                                                        " SELECT " &
                                                                 " q.* " &
                                                                 " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                                 " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                        " FROM ( " &
                                                                 " SELECT " &
                                                                          " cd.clm_det_id                                                   clm_det_id " &
                                                                          " , TO_CHAR(cd.Dos_from, 'MM-DD-RRRR')                            Dos_from " &
                                                                          " , TO_CHAR(cd.dos_to, 'MM-DD-RRRR')                              dos_to " &
                                                                          " , cd.entered_prc_code                                            entered_prc_code" &
                                                                          " , TRIM(TO_CHAR(NVL(cd.amount_paid, 0), '99,999.99'))            amount_paid " &
                                                                          " , TRIM(TO_CHAR(NVL(cd.amount_charged, 0), '99,999.99'))         amount_charged" &
                                                                          " , TRIM(TO_CHAR(NVL(cd.repriced_amount, 0), '99,999.99'))        repriced_amount" &
                                                                          " , TRIM(TO_CHAR(NVL(cd.contract_discount, 0), '99,999.99'))      contract_discount" &
                                                                          " , TRIM(TO_CHAR(NVL(cd.ineligible_amount, 0), '99,999.99'))      ineligible_amount" &
                                                                          " , TRIM(TO_CHAR(NVL(cd.deductible_amount, 0), '99,999.99'))      deductible_amount" &
                                                                          " , TRIM(TO_CHAR(NVL(cd.copay_amount, 0), '99,999.99'))           copay_amount" &
                                                                          " , TRIM(TO_CHAR(NVL(cd.co_insurance_amount, 0), '99,999.99'))    co_insurance_amount" &
                                                                          " ,SUM(cd.amount_paid)  OVER()  TotalAmount " &
                                                                  " FROM  " &
                                                                          " claim_details	cd " &
                                                                  " WHERE " &
                                                                          " clm_hdr_id = " & ClmHdrId & "  " &
                                                                " ) q " &
                                                        " ) ")

                cmdDetails = New OracleCommand(query, conDetails)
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

    '' Added by Kavikumar for CreatePaymentBatch on 10-oct-2015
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

    '' Added by Kavikumar for CreatePaymentBatch on 10-oct-2015
    '' Changed by Saranya A on 12-Feb-2020 for Member ID Changes
    <WebMethod(EnableSession:=True)>
    Public Function GetClmHdrDetails(ByVal pymId As String, ByVal sortExperssion As String) As System.Collections.Generic.IList(Of ClaimHdrDetails)
        Dim conclmDetails As New OracleConnection
        conclmDetails.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdClmDetails As New OracleCommand
        Dim daClmDetails As New OracleDataAdapter
        Dim dsClmDetails As New DataSet()
        Dim ClmDetailsList As New System.Collections.Generic.List(Of ClaimHdrDetails)
        Dim l_ClmDetails As New ClaimHdrDetails
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer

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
                                                                          " , clm_pkg.clm_display_clm_ref (ch.clm_hdr_id)	     ClaimRefNum " &
                                                                          " , TO_CHAR(ch.Claim_date, 'MM-DD-RRRR')               Claim_date " &
                                                                          " , nvl(pym_pkg.get_pym_clm_amt(ch.clm_hdr_id), 0)	 ClaimPaid " &
                                                                          " , cft.frm_typ_code                                   frm_typ_code " &
                                                                          " , cs.Clm_sta_code                                    Clm_sta_code " &
                                                                          " , ProvPty.Fid_ssn	                                 ProviderSSN " &
                                                                          " , ProvPty.Name		                                 ProviderName " &
                                                                          " , ProvPty.First_name	                             ProvFirstname " &
                                                                          " , PatPty.Fid_SSn		                             PatientSSN " &
                                                                          " , PatPty.member_id		                             PatientMemberID " &
                                                                          " , PatPty.Name		                                 PatientName " &
                                                                          " , PatPty.First_Name	                                 PatientFirstname " &
                                                                          " , SUM(nvl(pym_pkg.get_pym_clm_amt(ch.clm_hdr_id), 0) )	OVER()	Total " &
                                                                   " FROM " &
                                                                          " claim_hdrs	            ch " &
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

                cmdClmDetails = New OracleCommand(query, conclmDetails)
                daClmDetails.SelectCommand = cmdClmDetails
                daClmDetails.Fill(dsClmDetails)

                For Each drClmDetails As DataRow In dsClmDetails.Tables(0).Rows
                    l_ClmDetails = New ClaimHdrDetails
                    l_ClmDetails.ClmHdrId = drClmDetails("clm_hdr_id").ToString
                    l_ClmDetails.ClmRefNum = drClmDetails("ClaimRefNum").ToString
                    l_ClmDetails.ClaimDate = drClmDetails("Claim_date").ToString
                    l_ClmDetails.ClaimPaid = String.Format("{0:n}", drClmDetails("ClaimPaid"))
                    l_ClmDetails.FormTypCode = drClmDetails("frm_typ_code").ToString
                    l_ClmDetails.ClmStaCode = drClmDetails("Clm_sta_code").ToString
                    l_ClmDetails.ProviderSSN = drClmDetails("ProviderSSN").ToString
                    l_ClmDetails.ProviderName = drClmDetails("ProviderName").ToString
                    l_ClmDetails.ProvFirstName = drClmDetails("ProvFirstname").ToString
                    l_ClmDetails.PatientSSN = drClmDetails("PatientSSN").ToString
                    l_ClmDetails.PatientMemberID = drClmDetails("PatientMemberID").ToString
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

    '' Added by Kavikumar for CreatePaymentBatch on 10-oct-2015
    Public Class ClaimHdrDetails
        Private _ClmHdrId As String
        Private _ClmRefNum As String
        Private _ClaimDate As String
        Private _ClaimPaid As Decimal
        Private _FormTypCode As String
        Private _ClmStaCode As String
        Private _ProviderSSN As String
        Private _ProviderName As String
        Private _ProvFirstName As String
        Private _PatientSSN As String
        Private _PatientMemberID As String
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

        Public Property PatientMemberID() As String
            Get
                Return Me._PatientMemberID
            End Get
            Set(ByVal value As String)
                If Me._PatientMemberID <> value Then
                    Me._PatientMemberID = value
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

    '' Added by Kavikumar for CheckQuery on 15-oct-2015
    '' Implemented paging and change filter condition - Ramsekar.K on 03-21-2017
    '' Changed by Saranya. A on 30-Dec-2019 for Member ID changes
    <WebMethod(EnableSession:=True)>
    Public Function GetCheckreg(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal sortExpressionsAsSQL As String, ByVal filterExpressionsAsSQL As String) As System.Collections.Generic.IList(Of CheckReg)
        Dim conCheckReg As New OracleConnection
        conCheckReg.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdCheckReg As New OracleCommand
        Dim daCheckReg As New OracleDataAdapter
        Dim dsCheckReg As New DataSet()
        Dim CheckRegList As New System.Collections.Generic.List(Of CheckReg)
        Dim l_CheckReg As New CheckReg
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer
        Dim l_sortExpressions As String

        l_sortExpressions = " ORDER BY " & If(sortExpressionsAsSQL = String.Empty, "amount_chk DESC", sortExpressionsAsSQL)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        If filterExpressionsAsSQL <> "" Then

            Try
                query = String.Format(" SELECT * FROM (     " &
                                                            " SELECT    " &
                                                                        " q.* " &
                                                                        " , ROW_NUMBER() OVER (  " & l_sortExpressions & " ) rnum " &
                                                                        " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                            " FROM (    " &
                                                                        " SELECT    " &
                                                                                    " cr.chk_reg_id                                             ChkRegID " &
                                                                                    " , cr.chk_number                                           Chk_Number " &
                                                                                    " , cr.chk_date                                             CheckDate " &
                                                                                    " , cr.amount_chk                                           amount_chk " &
                                                                                    " , cr.amount_dep                                           amount_dep " &
                                                                                    " , cr.chk_void_date                                        chk_void_date " &
                                                                                    " , cr.chk_bat_id                                           chk_bat_id " &
                                                                                    " , cr.memo                                                 memo " &
                                                                                    " , cr.chk_reg_type                                         chk_reg_type " &
                                                                                    " , p.fid_ssn                                               fid_ssn " &
                                                                                    " , p.member_id                                             member_id " &
                                                                                    " , ba.bnk_acc_code                                         BankCode " &
                                                                                    " , ba.bnk_acc_num                                          AccNum " &
                                                                                    " , ba.Description                                          Description " &
                                                                                    " , cs.chk_status                                           chk_status " &
                                                                                    " , SUBSTR(pty_pkg.get_pty_name(cr.pty_id),1, 255)          RecipientName " &
                                                                                    " , chk_pkg.get_chk_recon_status(cr.chk_reg_id )            ReconStatus" &
                                                                    " FROM          " &
                                                                                    " check_register cr " &
                                                                                    " JOIN bank_accounts  ba  ON  ( ba.bnk_acc_id = cr.bnk_acc_id ) " &
                                                                                    " JOIN parties        p   ON  ( p.pty_id = cr.pty_id ) " &
                                                                                    " JOIN check_status   cs  ON  ( cs.chk_status_id = cr.chk_status_id ) " &
                                                                " ) q  WHERE  1 = 1 " & filterExpressionsAsSQL.ToUpper &
                                                        " )r WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo)

                cmdCheckReg = New OracleCommand(query, conCheckReg)
                daCheckReg.SelectCommand = cmdCheckReg
                daCheckReg.Fill(dsCheckReg)

                For Each drCheckReg As DataRow In dsCheckReg.Tables(0).Rows
                    l_CheckReg = New CheckReg
                    l_CheckReg.ChkRegID = drCheckReg("ChkRegID").ToString
                    l_CheckReg.BankCode = drCheckReg("BankCode").ToString
                    l_CheckReg.Chk_Number = drCheckReg("Chk_Number").ToString
                    l_CheckReg.CheckDate = Format(drCheckReg("CheckDate"), "MM-dd-yyyy")

                    If drCheckReg("amount_chk").ToString <> "" Then
                        l_CheckReg.amount_chk = String.Format("{0:n2}", drCheckReg("amount_chk"))
                    End If

                    If drCheckReg("amount_dep").ToString <> "" Then
                        l_CheckReg.amount_dep = String.Format("{0:n2}", drCheckReg("amount_dep"))
                    End If

                    l_CheckReg.chk_status = drCheckReg("chk_status").ToString
                    If drCheckReg("chk_void_date") IsNot DBNull.Value Then
                        l_CheckReg.chk_void_date = Format(drCheckReg("chk_void_date"), "MM-dd-yyyy")
                    Else
                        l_CheckReg.chk_void_date = ""
                    End If
                    l_CheckReg.ReconStatus = drCheckReg("ReconStatus").ToString
                    l_CheckReg.chk_bat_id = drCheckReg("chk_bat_id").ToString
                    l_CheckReg.AccNum = drCheckReg("AccNum").ToString
                    l_CheckReg.Description = drCheckReg("Description").ToString
                    l_CheckReg.fid_ssn = drCheckReg("fid_ssn").ToString
                    l_CheckReg.member_id = drCheckReg("member_id").ToString
                    l_CheckReg.RecipientName = drCheckReg("RecipientName").ToString
                    l_CheckReg.chk_reg_type = drCheckReg("chk_reg_type").ToString
                    l_CheckReg.memo = drCheckReg("memo").ToString
                    l_CheckReg.RowCount = drCheckReg("rows_count").ToString
                    l_CheckReg.ErrMsg = "SUCCESS"
                    l_CheckReg.FilterValue = filterExpressionsAsSQL.ToUpper
                    CheckRegList.Add(l_CheckReg)
                Next
            Catch ex As Exception
                l_CheckReg = New CheckReg
                l_CheckReg.ErrMsg = ex.Message.ToString.Replace("""", "'")
                CheckRegList.Add(l_CheckReg)
            Finally
                dsCheckReg.Clear()
                daCheckReg.Dispose()
                cmdCheckReg.Dispose()
                conCheckReg.Close()
            End Try
        End If
        Return CheckRegList
    End Function

    '' Added by Kavikumar for CheckQuery on 15-oct-2015
    Public Class CheckReg
        Private _ChkRegID As String
        Private _BankCode As String
        Private _Chk_Number As String
        Private _chk_date As String
        Private _amount_chk As Decimal
        Private _amount_dep As Decimal
        Private _chk_status As String
        Private _chk_void_date As String
        Private _ReconStatus As String
        Private _chk_bat_id As String
        Private _AccNum As String
        Private _Description As String
        Private _fid_ssn As String
        Private _member_id As String
        Private _RecipientName As String
        Private _chk_reg_type As String
        Private _memo As String
        Private _FilterValue As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property ChkRegID() As String
            Get
                Return Me._ChkRegID
            End Get
            Set(ByVal value As String)
                If Me._ChkRegID <> value Then
                    Me._ChkRegID = value
                End If
            End Set
        End Property

        Public Property BankCode() As String
            Get
                Return Me._BankCode
            End Get
            Set(ByVal value As String)
                If Me._BankCode <> value Then
                    Me._BankCode = value
                End If
            End Set
        End Property

        Public Property Chk_Number() As String
            Get
                Return Me._Chk_Number
            End Get
            Set(ByVal value As String)
                If Me._Chk_Number <> value Then
                    Me._Chk_Number = value
                End If
            End Set
        End Property

        Public Property CheckDate() As String
            Get
                Return Me._chk_date
            End Get
            Set(ByVal value As String)
                If Me._chk_date <> value Then
                    Me._chk_date = value
                End If
            End Set
        End Property

        Public Property amount_chk() As Decimal
            Get
                Return Me._amount_chk
            End Get
            Set(ByVal value As Decimal)
                If Me._amount_chk <> value Then
                    Me._amount_chk = value
                End If
            End Set
        End Property

        Public Property amount_dep() As Decimal
            Get
                Return Me._amount_dep
            End Get
            Set(ByVal value As Decimal)
                If Me._amount_dep <> value Then
                    Me._amount_dep = value
                End If
            End Set
        End Property

        Public Property chk_status() As String
            Get
                Return Me._chk_status
            End Get
            Set(ByVal value As String)
                If (Me._chk_status <> value) Then
                    Me._chk_status = value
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

        Public Property ReconStatus() As String
            Get
                Return Me._ReconStatus
            End Get
            Set(ByVal value As String)
                If Me._ReconStatus <> value Then
                    Me._ReconStatus = value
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

        Public Property AccNum() As String
            Get
                Return Me._AccNum
            End Get
            Set(ByVal value As String)
                If Me._AccNum <> value Then
                    Me._AccNum = value
                End If
            End Set
        End Property

        Public Property Description() As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If (Me._Description <> value) Then
                    Me._Description = value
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

        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property
        Public Property RecipientName() As String
            Get
                Return Me._RecipientName
            End Get
            Set(ByVal value As String)
                If Me._RecipientName <> value Then
                    Me._RecipientName = value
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

        Public Property FilterValue() As String
            Get
                Return Me._FilterValue
            End Get
            Set(ByVal value As String)
                If Me._FilterValue <> value Then
                    Me._FilterValue = value
                End If
            End Set
        End Property

        Public Property RowCount As Integer
            Get
                Return _RowCount
            End Get
            Set(ByVal value As Integer)
                If Me._RowCount <> value Then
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

    '' Added by Kavikumar for CheckQuery on 15-oct-2015
    '' Check claim_date filter expression value - Ramsekar.K on 03-21-2017
    '' Changed by Saranya. A on 30-Dec-2019 for Member ID changes
    <WebMethod(EnableSession:=True)>
    Public Function GetClaimPaid(ByVal ChkRegId As String, ByVal sortExpressionsAsSQL As String, ByVal filterExpressionsAsSQL As String, ByVal filterExpressionsList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ClaimsPaid)
        Dim conClaimsPaid As New OracleConnection
        conClaimsPaid.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdClaimsPaid As New OracleCommand
        Dim daClaimsPaid As New OracleDataAdapter
        Dim dsClaimsPaid As New DataSet()
        Dim ClaimsPaidList As New System.Collections.Generic.List(Of ClaimsPaid)
        Dim l_ClaimsPaid As New ClaimsPaid
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        For Each expression As GridFilterExpression In filterExpressionsList
            If expression.FieldName = "claim_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next


        l_sortExpressions = " ORDER BY " & If(sortExpressionsAsSQL = String.Empty, " paidamount DESC", sortExpressionsAsSQL)

        If ChkRegId <> "" Then

            Try
                query = String.Format(" SELECT * FROM ( " &
                                                                        " SELECT " &
                                                                                " q.* " &
                                                                                " , ROW_NUMBER() OVER (  " & l_sortExpressions & " )    rnum " &
                                                                                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 )               rows_count " &
                                                                                " , SUM(pym_pkg.get_pym_clm_amt(q.clm_hdr_id))  OVER()    TotalAmount " &
                                                                        " FROM ( " &
                                                                                 " SELECT " &
                                                                                               " chr.clm_hdr_id " &
                                                                                               " , chr.claim_date                                       claim_date" &
                                                                                               " , chr.claim_ref                                        claim_ref " &
                                                                                               " , ft.frm_typ_code                                      frm_typ_code" &
                                                                                               " , cs.clm_sta_code                                      clm_sta_code" &
                                                                                               " , PtPty.Fid_ssn                                        PatientSSN " &
                                                                                               " , PtPty.Member_id                                      PatientMemberID " &
                                                                                               " , PtPty.Name                                           PatientName " &
                                                                                               " , PtPty.First_Name                                     PatientFirstName " &
                                                                                               " , ProPty.Fid_ssn                                       ProviderSSN  " &
                                                                                               " , ProPty.Name                                          ProviderName  " &
                                                                                               " , ProPty.First_Name                                    ProvierFirstName " &
                                                                                               " , pym_pkg.get_pym_clm_amt(chr.clm_hdr_id)              paidamount " &
                                                                                " FROM " &
                                                                                               "  claim_hdrs   chr " &
                                                                                               "  JOIN  claim_form_types  ft    ON   (ft.frm_typ_id = chr.frm_typ_id) " &
                                                                                               "  JOIN  Claim_status      cs    ON   (cs.clm_sta_id = chr.clm_sta_id) " &
                                                                                               "  JOIN  Parties        PtPty    ON   (PtPty.pty_id = chr.Patient_pty_id) " &
                                                                                               "  JOIN  Parties        ProPty   ON   (ProPty.pty_id = chr.Provider_pty_id) " &
                                                                             " WHERE " &
                                                                                                " chr.clm_hdr_id IN " &
                                                                                                        " (SELECT " &
                                                                                                               "  ch.clm_hdr_id  " &
                                                                                                         " FROM " &
                                                                                                                " check_reg_payment_details crpd " &
                                                                                                                " , claim_detail_payments cdp " &
                                                                                                               "  , claim_details cd " &
                                                                                                               "  , claim_hdrs ch " &
                                                                                                        "  WHERE " &
                                                                                                               "  crpd.chk_reg_id = " & ChkRegId & " " &
                                                                                                               "  AND      crpd.cdp_id     = cdp.cdp_id " &
                                                                                                               "  AND      cdp.clm_det_id  = cd.clm_det_id " &
                                                                                                               "  AND      cd.clm_hdr_id    = ch.clm_hdr_id) " &
                                                                           " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & " " &
                                                                    " ) ")

                cmdClaimsPaid = New OracleCommand(query, conClaimsPaid)
                daClaimsPaid.SelectCommand = cmdClaimsPaid
                daClaimsPaid.Fill(dsClaimsPaid)

                For Each drClaimsPaid As DataRow In dsClaimsPaid.Tables(0).Rows
                    l_ClaimsPaid = New ClaimsPaid
                    l_ClaimsPaid.clm_hdr_id = drClaimsPaid("clm_hdr_id").ToString
                    l_ClaimsPaid.claim_date = Format(drClaimsPaid("claim_date"), "MM-dd-yyyy")
                    l_ClaimsPaid.claim_ref = drClaimsPaid("claim_ref").ToString
                    l_ClaimsPaid.frm_typ_code = drClaimsPaid("frm_typ_code").ToString
                    l_ClaimsPaid.clm_sta_code = drClaimsPaid("clm_sta_code").ToString
                    l_ClaimsPaid.PatientSSN = drClaimsPaid("PatientSSN").ToString
                    l_ClaimsPaid.PatientMemberID = drClaimsPaid("PatientMemberID").ToString
                    l_ClaimsPaid.PatientName = drClaimsPaid("PatientName").ToString
                    l_ClaimsPaid.PatientFirstName = drClaimsPaid("PatientFirstName").ToString
                    l_ClaimsPaid.ProviderSSN = drClaimsPaid("ProviderSSN").ToString
                    l_ClaimsPaid.ProviderName = drClaimsPaid("ProviderName").ToString
                    l_ClaimsPaid.ProvierFirstName = drClaimsPaid("ProvierFirstName").ToString
                    If drClaimsPaid("paidamount") IsNot DBNull.Value Then
                        l_ClaimsPaid.paidamount = drClaimsPaid("paidamount")
                    End If
                    l_ClaimsPaid.TolalAmount = drClaimsPaid("TotalAmount")
                    l_ClaimsPaid.RowCount = drClaimsPaid("rows_count").ToString
                    l_ClaimsPaid.ErrMsg = "SUCCESS"
                    ClaimsPaidList.Add(l_ClaimsPaid)
                Next
            Catch ex As Exception
                l_ClaimsPaid = New ClaimsPaid
                l_ClaimsPaid.ErrMsg = ex.Message.ToString
                ClaimsPaidList.Add(l_ClaimsPaid)
            Finally
                dsClaimsPaid.Clear()
                daClaimsPaid.Dispose()
                cmdClaimsPaid.Dispose()
                conClaimsPaid.Close()
            End Try
        End If
        Return ClaimsPaidList
    End Function

    '' Added by Kavikumar for CheckQuery on 15-oct-2015
    Public Class ClaimsPaid
        Private _clm_hdr_id As String
        Private _claim_ref As String
        Private _paidamount As Decimal
        Private _claim_date As String
        Private _PatientSSN As String
        Private _PatientMemberID As String
        Private _PatientName As String
        Private _PatientFirstName As String
        Private _ProviderSSN As String
        Private _ProviderName As String
        Private _ProvierFirstName As String
        Private _frm_typ_code As String
        Private _clm_sta_code As String
        Private _TotalAmount As Decimal
        Private _RowCount As Integer
        Private _errMsg As String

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

        Public Property paidamount() As Decimal
            Get
                Return Me._paidamount
            End Get
            Set(ByVal value As Decimal)
                If Me._paidamount <> value Then
                    Me._paidamount = value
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

        Public Property PatientMemberID() As String
            Get
                Return Me._PatientMemberID
            End Get
            Set(ByVal value As String)
                If Me._PatientMemberID <> value Then
                    Me._PatientMemberID = value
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
                If (Me._PatientFirstName <> value) Then
                    Me._PatientFirstName = value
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

        Public Property ProvierFirstName() As String
            Get
                Return Me._ProvierFirstName
            End Get
            Set(ByVal value As String)
                If Me._ProvierFirstName <> value Then
                    Me._ProvierFirstName = value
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

        Public Property clm_sta_code() As String
            Get
                Return Me._clm_sta_code
            End Get
            Set(ByVal value As String)
                If (Me._clm_sta_code <> value) Then
                    Me._clm_sta_code = value
                End If
            End Set
        End Property

        Public Property TolalAmount() As Decimal
            Get
                Return Me._TotalAmount
            End Get
            Set(ByVal value As Decimal)
                If Me._TotalAmount <> value Then
                    Me._TotalAmount = value
                End If
            End Set
        End Property

        Public Property RowCount As Integer
            Get
                Return _RowCount
            End Get
            Set(ByVal value As Integer)
                If Me._RowCount <> value Then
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

    '' Changed by Saranya. A on 18-Dec-2019 for Member ID changes
    <WebMethod()>
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim DateVal As String = ""
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.DoesNotContain
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.StartsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.EndsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                Else
                    filterExpressionVal = ""
                End If
                Exit Select
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.Between
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.NotBetween
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.IsEmpty
                filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.NotIsEmpty
                filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.IsNull
                filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                Exit Select
            Case GridKnownFunction.NotIsNull
                filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                Exit Select
        End Select

        Return New String(filterExpressionVal)

    End Function


    ' Created by siddharth - 04-09-2015
    <WebMethod(EnableSession:=True)>
    Public Function GetCheckBatches(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( chk_bat.chk_bat_id like '{0}' OR chk_bat.batch_name LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                             " chk_bat.chk_bat_id " &
                             " , chk_bat.chk_bat_typ_id " &
                             " , chk_bat.batch_name " &
                             " , TO_CHAR(chk_bat.batch_date, 'MM-DD-RRRR')   batch_date " &
                             " , TO_CHAR(chk_bat.process_through_date, 'MM-DD-RRRR')  process_through_date" &
                             " , chk_bat.recipient_type " &
                      " FROM " &
                             " check_batches  chk_bat " &
                     " WHERE " &
                                EnterKeyCond &
                             " AND NOT EXISTS " &
                                          " (SELECT " &
                                                    " 1 " &
                                             " FROM " &
                                                    " check_batch_types " &
                                            " WHERE " &
                                                    " chk_bat_typ_id = chk_bat.chk_bat_typ_id " &
                                                    " AND chk_bat_typ_code IN ('CARR_PAY' , 'CC_PAY', 'UNIV_PAY')) " &
                 " ORDER BY " &
                            " chk_bat.chk_bat_id DESC "

            Dim con As New OracleConnection
            Dim l_connstr As New ConnString

            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()


            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)

                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("chk_bat_id").ToString()
                    itemData.Value = dtRow("chk_bat_id").ToString()
                    itemData.Attributes("chk_bat_typ_id") = dtRow("chk_bat_typ_id").ToString()
                    itemData.Attributes("batch_name") = dtRow("batch_name").ToString()
                    itemData.Attributes("batch_date") = dtRow("batch_date").ToString()
                    itemData.Attributes("process_through_date") = dtRow("process_through_date").ToString()
                    itemData.Attributes("recipient_type") = dtRow("recipient_type").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Public Class ComboBoxItem
        Private _text As String
        Private _value As String

        Public Property Text() As String
            Get
                Return _text
            End Get
            Set(ByVal value As String)
                _text = value
            End Set
        End Property

        Public Property Value() As String
            Get
                Return _value
            End Get
            Set(ByVal value As String)
                _value = value
            End Set
        End Property

    End Class

    '' Added by Anandhi on 01-Oct-2015
    '' Date format changes (CreationDate) - Vijaya Vaishnavi.J.M (23-Nov-2016)
    <WebMethod(EnableSession:=True)>
    Public Function GetCheckBatchList(ByVal pageIndex As String, ByVal pageSize As Int16, ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CheckBatchList)
        Dim ChkBatchcon As New OracleConnection
        ChkBatchcon.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim ChkBatchcmd As New OracleCommand
        Dim daChkBatch As New OracleDataAdapter
        Dim dsChkBatch As New DataSet()
        Dim ChkBatchList As New System.Collections.Generic.List(Of CheckBatchList)
        Dim ChkBatLst As New CheckBatchList
        Dim ChkBatchQury As String = String.Empty
        Dim l_filterExpression As String = ""

        Dim l_sortExpressions, filterExpressionVal As String
        Dim fromRecNo, toRecNo As Integer
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        l_sortExpressions = " ORDER BY chk_bat_id desc "
        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "CreationDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next
        l_filterExpression = l_filterExpression.Replace("CreationDate", "TRUNC(CreationDate)")

        Try
            ChkBatchcon.Open()

            ChkBatchQury = "SELECT * FROM ( " &
                                            "SELECT " &
                                                            " q.* " &
                                                                " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                " FROM ( " &
                                                        " SELECT " &
                                                                        " cb.chk_bat_id " &
                                                                        " , cb.batch_name " &
                                                                        " , cb.batch_date " &
                                                                        " , cb.process_through_date " &
                                                                        " , cb.recipient_type " &
                                                                        " , cbs.chk_bat_status    ChkBatStatus" &
                                                                        " , TRUNC(cb.creation_date)       CreationDate" &
                                                                        " , cb.created_by " &
                                                                        " , cb.mailed_flag " &
                                                                " FROM " &
                                                                        " check_batches cb " &
                                                                        " JOIN check_batch_status cbs ON (cbs.chk_bat_status_id=cb.chk_bat_status_id ) " &
                                                                " WHERE " &
                                                                        " NOT EXISTS " &
                                                                                    " ( SELECT  " &
                                                                                    "         1 " &
                                                                                    "     FROM  " &
                                                                                    "         check_batch_types  " &
                                                                                    "     WHERE " &
                                                                                    "            chk_bat_typ_id =cb.chk_bat_typ_id " &
                                                                                    "            AND chk_bat_typ_code  IN ('CARR_PAY','EDAS_PAY','MBI','UNIV_PAY') " &
                                                                                    " ) " &
                                                                        " AND cb.instrument_type = 'CHECK' " &
                                                                                    "  ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                                            ")WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            ChkBatchcmd = New OracleCommand(ChkBatchQury, ChkBatchcon)
            daChkBatch.SelectCommand = ChkBatchcmd
            daChkBatch.Fill(dsChkBatch)

            For Each drChkBatch As DataRow In dsChkBatch.Tables(0).Rows
                ChkBatLst = New CheckBatchList
                ChkBatLst.batch_name = drChkBatch("batch_name").ToString
                ChkBatLst.batch_date = drChkBatch("batch_date")
                ChkBatLst.chk_bat_id = drChkBatch("chk_bat_id").ToString
                ChkBatLst.process_through_date = drChkBatch("process_through_date").ToString
                ChkBatLst.recipient_type = drChkBatch("recipient_type").ToString
                ChkBatLst.ChkBatStatus = drChkBatch("ChkBatStatus").ToString

                If drChkBatch("CreationDate").ToString <> "" Then
                    ChkBatLst.CreationDate = Format(drChkBatch("CreationDate"), "MM-dd-yyyy")
                End If

                ChkBatLst.created_by = drChkBatch("created_by").ToString
                ChkBatLst.mailed_flag = drChkBatch("mailed_flag").ToString
                ChkBatLst.RowCount = drChkBatch("rows_count")
                ChkBatLst.ErrMsg = "SUCCESS"
                ChkBatchList.Add(ChkBatLst)
            Next
        Catch ex As Exception
            ChkBatLst = New CheckBatchList
            ChkBatLst.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ChkBatchList.Add(ChkBatLst)

        Finally
            dsChkBatch.Clear()
            daChkBatch.Dispose()
            ChkBatchcmd.Dispose()
            ChkBatchcon.Close()
        End Try
        Return ChkBatchList
    End Function

    '' Added by Anandhi on 01-Oct-2015
    Public Class CheckBatchList

        Private _chk_bat_id As String
        Private _batch_name As String
        Private _batch_date As String
        Private _process_through_date As String
        Private _recipient_type As String
        Private _chk_bat_status As String
        Private _creation_date As String
        Private _created_by As String
        Private _MailedFlag As String
        Private _RowCount As String
        Private _errMsg As String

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

        Public Property batch_name() As String
            Get
                Return Me._batch_name
            End Get
            Set(ByVal value As String)
                If Me._batch_name <> value Then
                    Me._batch_name = value
                End If

            End Set
        End Property

        Public Property batch_date() As String
            Get
                Return Me._batch_date
            End Get
            Set(ByVal value As String)
                If Me._batch_date <> value Then
                    Me._batch_date = value
                End If

            End Set
        End Property

        Public Property process_through_date() As String
            Get
                Return Me._process_through_date
            End Get
            Set(ByVal value As String)
                If Me._process_through_date <> value Then
                    Me._process_through_date = value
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

        Public Property ChkBatStatus() As String
            Get
                Return Me._chk_bat_status
            End Get
            Set(ByVal value As String)
                If Me._chk_bat_status <> value Then
                    Me._chk_bat_status = value
                End If

            End Set
        End Property

        Public Property CreationDate() As String
            Get
                Return Me._creation_date
            End Get
            Set(ByVal value As String)
                If Me._creation_date <> value Then
                    Me._creation_date = value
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

        Public Property mailed_flag() As String
            Get
                Return Me._MailedFlag
            End Get
            Set(ByVal value As String)
                If Me._MailedFlag <> value Then
                    Me._MailedFlag = value
                End If

            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If

            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg = value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

    End Class

    '' Added chk_bat_status_id in query by Saranya. A on 03/20/2017
    '' Added TRUNC(cb.creation_date) in query by Vijaya Vaishnavi.J.M on 03-28-2017
    <WebMethod(EnableSession:=True)>
    Public Function GetCheckList(ByVal pageIndex As String, ByVal pageSize As Int16, ByVal sortExperssion As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of CheckList)
        Dim conCheckList As New OracleConnection
        conCheckList.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdCheckList As New OracleCommand
        Dim daCheckList As New OracleDataAdapter
        Dim dsCheckList As New DataSet()
        Dim CheckListList As New System.Collections.Generic.List(Of CheckList)
        Dim l_CheckList As New CheckList
        Dim query As String = String.Empty
        Dim GrpCondition As String
        Dim fromRecNo, toRecNo As Integer

        sortExperssion = " ORDER BY " & If(sortExperssion = String.Empty, "BatchId Desc", sortExperssion)
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        If (filterExpression <> "" Or GrpCondition <> "") Then

            Try
                query = String.Format(" SELECT * FROM ( " &
                                                            " SELECT " &
                                                                    " q.* " &
                                                                    " , ROW_NUMBER() OVER (  " & sortExperssion & " ) rnum " &
                                                                    " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                            " FROM ( " &
                                                                    "SELECT " &
                                                                        " cb.chk_bat_id     BatchId" &
                                                                        " , cb.batch_name       BatchName" &
                                                                        " , cbs.chk_bat_status      BatchStatus" &
                                                                        " ,TRUNC(cb.creation_date)         CreationDate" &
                                                                        " ,cb.created_by        CreatedBy" &
                                                                        " , cbs.chk_bat_status_id      BatchStatusID" &
                                                                    " FROM " &
                                                                            " Check_batches cb " &
                                                                            " JOIN check_batch_status  cbs  ON(cbs.chk_bat_status_id = cb.chk_bat_status_id) " &
                                                                            " JOIN check_batch_types	 cbt  ON(cbt.chk_bat_typ_id = cb.chk_bat_typ_id) " &
                                                                    " WHERE " &
                                                                                " cb.Recipient_type = 'CARRIER' AND cbt.chk_bat_typ_code = 'CARR_PAY'  " &
                                                                " ) q   WHERE  1 = 1 " & filterExpression.ToUpper &
                                                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo)

                cmdCheckList = New OracleCommand(query, conCheckList)
                daCheckList.SelectCommand = cmdCheckList
                daCheckList.Fill(dsCheckList)

                For Each drCheckList As DataRow In dsCheckList.Tables(0).Rows
                    l_CheckList = New CheckList
                    l_CheckList.BatchId = drCheckList("BatchId").ToString
                    l_CheckList.BatchName = drCheckList("BatchName").ToString
                    l_CheckList.BatchStatus = drCheckList("BatchStatus").ToString
                    l_CheckList.CreatedDate = Format(drCheckList("CreationDate"), "MM-dd-yyyy")
                    l_CheckList.CreatedBy = drCheckList("CreatedBy").ToString
                    l_CheckList.BatchStatusID = drCheckList("BatchStatusID").ToString
                    l_CheckList.RowCount = drCheckList("rows_count").ToString
                    l_CheckList.ErrMsg = "SUCCESS"
                    CheckListList.Add(l_CheckList)
                Next
            Catch ex As Exception
                l_CheckList = New CheckList
                l_CheckList.ErrMsg = ex.Message.ToString.Replace("""", "'")
                CheckListList.Add(l_CheckList)
            Finally
                dsCheckList.Clear()
                daCheckList.Dispose()
                cmdCheckList.Dispose()
                conCheckList.Close()
            End Try
        End If

        Return CheckListList
    End Function

    '' Added by Kavikumar for CreateCheckList on 04-oct-2015
    Public Class CheckList
        Private _BatchId As String
        Private _BatchName As String
        Private _BatchStatus As String
        Private _CreatedDate As String
        Private _CreatedBy As String
        Private _BatchStatusID As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property BatchId() As String
            Get
                Return Me._BatchId
            End Get
            Set(ByVal value As String)
                If Me._BatchId <> value Then
                    Me._BatchId = value
                End If
            End Set
        End Property

        Public Property BatchName() As String
            Get
                Return Me._BatchName
            End Get
            Set(ByVal value As String)
                If Me._BatchName <> value Then
                    Me._BatchName = value
                End If
            End Set
        End Property


        Public Property BatchStatus() As String
            Get
                Return Me._BatchStatus
            End Get
            Set(ByVal value As String)
                If Me._BatchStatus <> value Then
                    Me._BatchStatus = value
                End If
            End Set
        End Property

        Public Property CreatedDate() As String
            Get
                Return Me._CreatedDate
            End Get
            Set(ByVal value As String)
                If Me._CreatedDate <> value Then
                    Me._CreatedDate = value
                End If
            End Set
        End Property

        Public Property CreatedBy() As String
            Get
                Return Me._CreatedBy
            End Get
            Set(ByVal value As String)
                If Me._CreatedBy <> value Then
                    Me._CreatedBy = value
                End If
            End Set
        End Property

        Public Property BatchStatusID() As String
            Get
                Return Me._BatchStatusID
            End Get
            Set(ByVal value As String)
                If Me._BatchStatusID <> value Then
                    Me._BatchStatusID = value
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

    '' Implemented Paging and additionally added two colums chk_bat_status_id and chk_bat_typ_id - Done (20-mar-2017) Ramsekar.K
    <WebMethod(EnableSession:=True)>
    Public Function GetPrintEDAS(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of PrintCheckList)
        Dim conPrintCheckList As New OracleConnection
        conPrintCheckList.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdPrintCheckList As New OracleCommand
        Dim daPrintCheckList As New OracleDataAdapter
        Dim dsPrintCheckList As New DataSet()
        Dim PrintCheckListList As New System.Collections.Generic.List(Of PrintCheckList)
        Dim l_PrintCheckList As New PrintCheckList
        Dim query As String = String.Empty
        Dim GrpCondition As String
        Dim fromRecNo, toRecNo As Integer

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "chk_bat_id DESC", sortExpression)
        If (filterExpression <> "" Or GrpCondition <> "") Then

            fromRecNo = (pageIndex * pageSize) + 1
            toRecNo = fromRecNo + pageSize - 1

            Try
                query = String.Format(" SELECT * FROM ( " &
                                                        " SELECT " &
                                                                 " q.* " &
                                                                 " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                                 " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                        " FROM ( " &
                                                                 " SELECT " &
                                                                          " cb.chk_bat_id     chk_bat_id" &
                                                                          " , cb.batch_name       BatchName" &
                                                                          " , cbs.chk_bat_status      BatchStatus" &
                                                                          " , cb.creation_date         CreationDate" &
                                                                          " , cb.created_by        CreatedBy" &
                                                                          " , cbs.chk_bat_status_id     chk_bat_status_id " &
                                                                          " , cbt.chk_bat_typ_id    chk_bat_typ_id " &
                                                                   " FROM " &
                                                                          " Check_batches cb " &
                                                                          " JOIN check_batch_status  cbs  ON(cbs.chk_bat_status_id = cb.chk_bat_status_id) " &
                                                                          " JOIN check_batch_types	 cbt  ON(cbt.chk_bat_typ_id = cb.chk_bat_typ_id) " &
                                                                  " WHERE " &
                                                                          " cb.Recipient_type = 'EDAS' " &
                                                                          " ) q   WHERE  1 = 1 " & filterExpression.ToUpper &
                                                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo)

                cmdPrintCheckList = New OracleCommand(query, conPrintCheckList)
                daPrintCheckList.SelectCommand = cmdPrintCheckList
                daPrintCheckList.Fill(dsPrintCheckList)

                For Each drPrintCheckList As DataRow In dsPrintCheckList.Tables(0).Rows
                    l_PrintCheckList = New PrintCheckList
                    l_PrintCheckList.chk_bat_id = drPrintCheckList("chk_bat_id").ToString
                    l_PrintCheckList.BatchName = drPrintCheckList("BatchName").ToString
                    l_PrintCheckList.BatchStatus = drPrintCheckList("BatchStatus").ToString
                    l_PrintCheckList.CreatedDate = Format(drPrintCheckList("CreationDate"), "MM-dd-yyyy")
                    l_PrintCheckList.CreatedBy = drPrintCheckList("CreatedBy").ToString
                    l_PrintCheckList.RowCount = drPrintCheckList("rows_count").ToString
                    l_PrintCheckList.ErrMsg = "SUCCESS"
                    PrintCheckListList.Add(l_PrintCheckList)
                Next
            Catch ex As Exception
                l_PrintCheckList = New PrintCheckList
                l_PrintCheckList.ErrMsg = ex.Message.ToString.Replace("""", "'")
                PrintCheckListList.Add(l_PrintCheckList)
            Finally
                dsPrintCheckList.Clear()
                daPrintCheckList.Dispose()
                cmdPrintCheckList.Dispose()
                conPrintCheckList.Close()
            End Try
        End If

        Return PrintCheckListList
    End Function

    ' Added by Sethu for CreateCheckList on 30-Dec-2015
    Public Class PrintCheckList
        Private _chk_bat_id As String
        Private _BatchName As String
        Private _BatchStatus As String
        Private _CreatedDate As String
        Private _CreatedBy As String
        Private _RowCount As Integer
        Private _errMsg As String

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

        Public Property BatchName() As String
            Get
                Return Me._BatchName
            End Get
            Set(ByVal value As String)
                If Me._BatchName <> value Then
                    Me._BatchName = value
                End If
            End Set
        End Property


        Public Property BatchStatus() As String
            Get
                Return Me._BatchStatus
            End Get
            Set(ByVal value As String)
                If Me._BatchStatus <> value Then
                    Me._BatchStatus = value
                End If
            End Set
        End Property

        Public Property CreatedDate() As String
            Get
                Return Me._CreatedDate
            End Get
            Set(ByVal value As String)
                If Me._CreatedDate <> value Then
                    Me._CreatedDate = value
                End If
            End Set
        End Property

        Public Property CreatedBy() As String
            Get
                Return Me._CreatedBy
            End Get
            Set(ByVal value As String)
                If Me._CreatedBy <> value Then
                    Me._CreatedBy = value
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
    ''Added for Refund Receipts - Search Refunds (TIN/SSN) - K.Ramsekar 22-07-2016
    ''Added orig_claim_ref and adj_claim_ref column in query - K.Ramsekar 01-08-2016
    ''Remove adj_claim_ref column in Query - K.Ramsekar 22-08-2016
    '' Date format changes (creation_date) - Ramsekar.K (22-Nov-2016)
    '' Changed by Saranya. A on 14-Feb-2020 for Member ID changes
    <WebMethod(EnableSession:=True)>
    Public Function GetRefundReceiptDropDown(ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of RefundRecList)
        Dim RefundRecListCon As New OracleConnection
        RefundRecListCon.ConnectionString = l_sqlConstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim RefundRecListCmd As New OracleCommand
        Dim daRefRec As New OracleDataAdapter
        Dim dsRefRec As New DataSet()
        Dim RefundRecList As New System.Collections.Generic.List(Of RefundRecList)
        Dim l_RefundRec As New RefundRecList
        Dim RefRecQuery As String = String.Empty
        Dim l_filterExpression As String = ""

        Dim l_sortExpressions, filterExpressionVal As String


        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "creation_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next
        l_filterExpression = l_filterExpression.Replace("CREATION_DATE", "TRUNC(CREATION_DATE)")

        Try
            RefundRecListCon.Open()
            RefRecQuery = " SELECT    " &
                                " rpv.fid_ssn	                                fid_ssn " &
                                " , rpv.member_id	                            member_id " &
                                " , rpv.pty_id                                  pty_id " &
                                " , rpv.provider	                            provider " &
                                " , rpv.orig_claim_ref                          orig_claim_ref " &
                                " , rpv.requested_amt	                        requested_amt " &
                                " , rpv.open_amt                        	    open_amt " &
                                " , TRUNC(rpv.creation_date)	                creation_date " &
                                " , rpv.bnk_acc_name	                        bnk_acc_name " &
                                " , rpv.bnk_acc_code	                        bnk_acc_code " &
                    " FROM      " &
                                " refund_payments_view rpv " &
                    " WHERE     " &
                                " 1 = 1 " &
                                l_filterExpression &
                    " ORDER BY  " &
                                " rpv.provider " &
                                " , rpv.creation_date desc "


            RefundRecListCmd = New OracleCommand(RefRecQuery, RefundRecListCon)
            daRefRec.SelectCommand = RefundRecListCmd
            daRefRec.Fill(dsRefRec)

            For Each drRefRecep As DataRow In dsRefRec.Tables(0).Rows

                l_RefundRec = New RefundRecList
                l_RefundRec.fid_ssn = drRefRecep("fid_ssn").ToString
                l_RefundRec.member_id = drRefRecep("member_id").ToString
                l_RefundRec.provider = drRefRecep("provider").ToString
                l_RefundRec.orig_claim_ref = drRefRecep("orig_claim_ref").ToString
                l_RefundRec.requested_amt = String.Format("{0:n}", drRefRecep("requested_amt"))
                l_RefundRec.open_amt = String.Format("{0:n}", drRefRecep("open_amt"))

                If drRefRecep("creation_date").ToString <> "" Then
                    l_RefundRec.creation_date = Format(drRefRecep("creation_date"), "MM-dd-yyyy")
                End If

                l_RefundRec.bnk_acc_name = drRefRecep("bnk_acc_name").ToString
                l_RefundRec.bnk_acc_code = drRefRecep("bnk_acc_code").ToString
                l_RefundRec.pty_id = drRefRecep("pty_id").ToString
                l_RefundRec.RowCount = dsRefRec.Tables(0).Rows.Count
                l_RefundRec.ErrMsg = "SUCCESS"
                RefundRecList.Add(l_RefundRec)
            Next
        Catch ex As Exception
            l_RefundRec = New RefundRecList
            l_RefundRec.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RefundRecList.Add(l_RefundRec)

        Finally
            dsRefRec.Clear()
            daRefRec.Dispose()
            RefundRecListCmd.Dispose()
            RefundRecListCon.Close()
        End Try
        Return RefundRecList
    End Function

    Public Class RefundRecList
        Private _fid_ssn As String
        Private _member_id As String
        Private _provider As String
        Private _orig_claim_ref As String
        Private _requested_amt As String
        Private _open_amt As String
        Private _creation_date As String
        Private _bnk_acc_name As String
        Private _bnk_acc_code As String
        Private _pty_id As String
        Private _RowCount As String
        Private _errMsg As String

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

        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property

        Public Property provider() As String
            Get
                Return Me._provider
            End Get
            Set(ByVal value As String)
                If Me._provider <> value Then
                    Me._provider = value
                End If
            End Set
        End Property

        Public Property orig_claim_ref() As String
            Get
                Return Me._orig_claim_ref
            End Get
            Set(ByVal value As String)
                If Me._orig_claim_ref <> value Then
                    Me._orig_claim_ref = value
                End If
            End Set
        End Property

        Public Property requested_amt() As String
            Get
                Return Me._requested_amt
            End Get
            Set(ByVal value As String)
                If Me._requested_amt <> value Then
                    Me._requested_amt = value
                End If
            End Set
        End Property

        Public Property open_amt() As String
            Get
                Return Me._open_amt
            End Get
            Set(ByVal value As String)
                If Me._open_amt <> value Then
                    Me._open_amt = value
                End If
            End Set
        End Property

        Public Property creation_date() As String
            Get
                Return Me._creation_date
            End Get
            Set(ByVal value As String)
                If Me._creation_date <> value Then
                    Me._creation_date = value
                End If
            End Set
        End Property

        Public Property bnk_acc_name() As String
            Get
                Return Me._bnk_acc_name
            End Get
            Set(ByVal value As String)
                If Me._bnk_acc_name <> value Then
                    Me._bnk_acc_name = value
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

        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg = value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
End Class
