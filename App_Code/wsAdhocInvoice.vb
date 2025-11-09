'' Purpose : AdhocInvoiceReceipts 

''   Who                    When                What  
'' ----------            -----------           -------
'' Rajaganapathy P         03-26-2019          AdhocInvoiceReceipts webmethods.
''
'' Yohapriyadharshni S     08-01-2019          Added where condition in AdhocGenInvoice method.
''
'' Yohapriyadharshni S     08-28-2019          Added amount column in GetAdhocGenInvoices method.  
''
'' Madhumitha M            09-18-2019          Added Account manager Column and Cancel Reason Column in GetAdhocGenInvoices Method.
''
'' Sruthi V                10-03-2019          Added Pagesize in GetAdhocReceiptBatches and GetAdhocInvoices.
''
'' Yohapriya S             11-04-2019          Changed orderby in GetAdhocGenInvoices.
''
'' Amirtha A               06-08-2021          Added adh_inv_det_typ_code for Filter option in GetAdhocGenInvoices.
Imports System.Web
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()>
<WebService(Namespace:="http://tempuri.org/")>
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)>
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()>
Public Class wsAdhocInvoice
    Inherits System.Web.Services.WebService
    Dim l_sqlConnStr As New ConnString

    <WebMethod(EnableSession:=True)>
    Public Function AdhocActiveContractGrp(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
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
            matchStr = " AND grp_num LIKE '" + context("matchStr").ToString.ToUpper & "%'"
        Else
            matchStr = ""
        End If
        query = " SELECT " &
                          " g.grp_id " &
                          " ,g.grp_num " &
                          " ,g.name " &
                " FROM " &
                        " groups g " &
                " WHERE " &
                        " g.school_flag = 'Y' " &
                        " AND 1=1 " & matchStr &
                " ORDER BY " &
                            "g.name "

        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daCPT As New OracleDataAdapter(cmd)
        Dim dtCPT As New DataTable()

        Try
            con.Open()
            daCPT.Fill(dtCPT)

            For Each dtRow As DataRow In dtCPT.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("grp_id").ToString()
                itemData.Text = dtRow("grp_num").ToString()
                itemData.Attributes("name") = dtRow("name").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()

        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtCPT.Dispose()
            daCPT.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    Public Class GetAdhocGroups
        Private _grp_id As String
        Private _grp_num As String
        Private _grp_name As String

        Public Property grp_id As String
            Get
                Return _grp_id
            End Get
            Set(value As String)
                If Me.grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property grp_num As String
            Get
                Return _grp_id
            End Get
            Set(value As String)
                If Me.grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property grp_name As String
            Get
                Return _grp_name
            End Get
            Set(value As String)
                If Me.grp_name <> value Then
                    Me._grp_name = value
                End If
            End Set
        End Property
    End Class
    <WebMethod(EnableSession:=True)>
    Public Function AdhocCompany(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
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
            matchStr = " AND company_name LIKE '" + context("matchStr").ToString.ToUpper & "%'"
        Else
            matchStr = ""
        End If
        query = " SELECT " &
                            " aic.adh_inv_comp_id " &
                            " ,aic.company_name " &
                " FROM " &
                            " adhoc_invoice_companies aic " &
                " WHERE " &
                            " 1=1 " & matchStr &
                " ORDER BY " &
                            "aic.company_name"

        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daCPT As New OracleDataAdapter(cmd)
        Dim dtCPT As New DataTable()

        Try
            con.Open()
            daCPT.Fill(dtCPT)

            For Each dtRow As DataRow In dtCPT.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("adh_inv_comp_id").ToString()
                itemData.Text = dtRow("company_name").ToString()
                'itemData.Attributes("company_name") = dtRow("company_name").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()

        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtCPT.Dispose()
            daCPT.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function
    Public Class GetAdhocCompanies
        Private _adh_inv_comp_id As String
        Private _company_name As String

        Public Property adh_inv_comp_id As String
            Get
                Return _adh_inv_comp_id
            End Get
            Set(value As String)
                If Me.adh_inv_comp_id <> value Then
                    Me._adh_inv_comp_id = value
                End If
            End Set
        End Property

        Public Property company_name As String
            Get
                Return _company_name
            End Get
            Set(value As String)
                If Me.company_name <> value Then
                    Me._company_name = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Function AdhocActiveCompany(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboBoxData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboBoxData.Items = result.ToArray()
            Return comboBoxData
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = " AND company_name LIKE '" + context("matchStr").ToString.ToUpper & "%'"
        Else
            matchStr = ""
        End If
        query = " SELECT " &
                           "c.adh_inv_comp_id " &
                          " ,c.company_name " &
                          " ,c.payable_to " &
                          " ,c.mailing_address " &
                " FROM " &
                        " adhoc_invoice_companies c " &
                 " WHERE  1=1 " & matchStr &
                " ORDER BY " &
                            "c.company_name"

        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daCPT As New OracleDataAdapter(cmd)
        Dim dtCPT As New DataTable()

        Try
            con.Open()
            daCPT.Fill(dtCPT)

            For Each dtRow As DataRow In dtCPT.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("adh_inv_comp_id").ToString()
                itemData.Text = dtRow("company_name").ToString()
                itemData.Attributes("payable_to") = dtRow("payable_to").ToString()
                itemData.Attributes("mailing_address") = dtRow("mailing_address").ToString()
                result.Add(itemData)
            Next
            comboBoxData.Items = result.ToArray()

        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboBoxData.Items = result.ToArray()
        Finally
            dtCPT.Dispose()
            daCPT.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboBoxData
    End Function

    Public Class GetAdhocCompany
        Private _adh_inv_comp_id As String
        Private _company_name As String
        Private _payable_to As String
        Private _mailing_address As String

        Public Property adh_inv_comp_id As String
            Get
                Return _adh_inv_comp_id
            End Get
            Set(value As String)
                If Me._adh_inv_comp_id <> value Then
                    Me._adh_inv_comp_id = value
                End If
            End Set
        End Property

        Public Property company_name As String
            Get
                Return _company_name
            End Get
            Set(value As String)
                If Me._company_name <> value Then
                    Me._company_name = value
                End If
            End Set
        End Property

        Public Property payable_to As String
            Get
                Return _payable_to
            End Get
            Set(value As String)
                If Me._payable_to <> value Then
                    Me._payable_to = value
                End If
            End Set
        End Property
        Public Property mailing_address As String
            Get
                Return _mailing_address
            End Get
            Set(value As String)
                If Me._mailing_address <> value Then
                    Me._mailing_address = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Function GetAdhocReceiptBatches(ByVal sortExpression As String, ByVal filterCond As String, ByVal pageIndex As String, ByVal PageSize As Int32) As System.Collections.Generic.IList(Of ReceiptsBatch)
        Dim conStud As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmdStud As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

        Dim cmd As New OracleCommand
        Dim daRecp As New OracleDataAdapter
        Dim dtRecp As New DataTable()
        'Dim dsRecp As New DataSet()
        Dim RecpList As New System.Collections.Generic.List(Of ReceiptsBatch)
        Dim recp As New ReceiptsBatch
        Dim query As String = String.Empty
        Dim table As String = String.Empty

        Dim fromRecNo, toRecNo As Integer

        If filterCond <> "" Then
            filterCond = " AND " & filterCond
        End If

        fromRecNo = (pageIndex * PageSize) + 1
        toRecNo = fromRecNo + (PageSize - 1)
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " BatchDate DESC", sortExpression)

        Try
            query = "SELECT * FROM ( " &
                                        " SELECT " &
                                                " q.* " &
                                                    " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                            " FROM ( " &
                                                    " SELECT " &
                                                            " adh_rec_bch_id " &
                                                            " , description     Description " &
                                                            " , batch_date      BatchDate" &
                                                    " FROM " &
                                                            " adhoc_receipt_batches " &
                                            " )   q WHERE 1 = 1 " & filterCond.ToUpper &
                                                    "  ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo




            cmd = New OracleCommand(query, con)
            daRecp.SelectCommand = cmd
            con.Open()
            daRecp.Fill(dtRecp)


            For Each drRecp As DataRow In dtRecp.Rows
                recp = New ReceiptsBatch
                recp.adh_rec_bch_id = drRecp("adh_rec_bch_id").ToString

                If drRecp("BatchDate").ToString <> "" Then
                    recp.BatchDate = Format(drRecp("BatchDate"), "MM-dd-yyyy")
                End If

                recp.DESCRIPTION = drRecp("Description").ToString
                recp.RowCount = drRecp("rows_count").ToString
                recp.ErrMsg = "SUCCESS"
                RecpList.Add(recp)
            Next
        Catch ex As Exception
            recp = New ReceiptsBatch
            recp.ErrMsg = "Problem in retrieving Receipt List. Please contact Administrator"
            RecpList.Add(recp)
        Finally
            dtRecp.Clear()
            daRecp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return RecpList
    End Function

    Public Class ReceiptsBatch
        Private _adh_rec_bch_id As Int64
        Private _BatchDate As String
        Private _Status As String
        Private _Description As String
        Private _errMsg As String
        Private Row_Count As Integer

        Public Property adh_rec_bch_id As Int64
            Get
                Return _adh_rec_bch_id
            End Get
            Set(ByVal value As Int64)
                If Me._adh_rec_bch_id <> value Then
                    Me._adh_rec_bch_id = value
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

        Public Property DESCRIPTION() As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
                End If
            End Set
        End Property
        Public Property STATUS() As String
            Get
                Return Me._Status
            End Get
            Set(ByVal value As String)
                If Me._Status <> value Then
                    Me._Status = value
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

        Public Property RowCount() As String
            Get
                Return Me.Row_Count
            End Get
            Set(ByVal value As String)
                If Me.Row_Count <> value Then
                    Me.Row_Count = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Function GetAdhocInvoices(ByVal grp_id As String, ByVal showAll As String, ByVal sortExpression As String, ByVal filterExpression As String, ByVal pageIndex As String, ByVal PageSize As Int32) As System.Collections.Generic.IList(Of Invoices)
        Dim conStud As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim ErrMsg As New OracleParameter
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daRecp As New OracleDataAdapter
        Dim dtRecp As New DataTable()
        Dim whereCond As String = ""
        Dim RecpList As New System.Collections.Generic.List(Of Invoices)
        Dim recp As New Invoices
        Dim query As String = String.Empty

        Dim fromRecNo, toRecNo As Integer

        If showAll = "N" Then
            whereCond = " HAVING (ar.amount - NVL(SUM(arid.applied_amount),0)) <> 0 "
        End If

        If filterExpression <> "" Then
            filterExpression = " WHERE 1 = 1 " & filterExpression
        End If

        fromRecNo = (pageIndex * PageSize) + 1
        toRecNo = fromRecNo + (PageSize - 1)
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "document_num DESC ", sortExpression)

        Try
            query = String.Format("SELECT * FROM ( " &
                                        "SELECT " &
                                                " q.* " &
                                                    " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                            " FROM ( " &
                                                   " SELECT " &
                                                            " ar.adh_rec_id " &
                                                            " , ar.grp_id " &
                                                            " , ar.adh_inv_comp_id " &
                                                            " , aic.company_name " &
                                                            " , arb.adh_rec_bch_id " &
                                                            " , arb.batch_date " &
                                                            " , ar.payment_type " &
                                                            " , ar.document_num " &
                                                            " , ar.amount " &
                                                            " , ar.memo " &
                                                            " , (ar.amount - NVL(SUM(arid.applied_amount),0))	open_amount " &
                                                            " , NVL(SUM(arid.applied_amount),0)		            applied_amount " &
                                                            " , NVL(SUM(arid.writeoff_amount),0)		        writeoff_amount " &
                                                        " FROM " &
                                                               " adhoc_receipts   ar " &
                                                               " JOIN adhoc_receipt_batches		        arb	    ON	( arb.adh_rec_bch_id = ar.adh_rec_bch_id ) " &
                                                               " JOIN adhoc_invoice_companies		    aic	    ON	( aic.adh_inv_comp_id = ar.adh_inv_comp_id ) " &
                                                               " LEFT JOIN adhoc_receipt_inv_details    arid	ON	( ar.adh_rec_id = arid.adh_rec_id ) " &
                                                        " WHERE " &
                                                                " ar.grp_id =" & grp_id &
                                                                 whereCond &
                                                        " GROUP BY " &
                                                                   " ar.grp_id " &
                                                                   " , ar.adh_rec_id " &
                                                                   " , ar.adh_inv_comp_id " &
                                                                   " , aic.company_name " &
                                                                   " , arb.adh_rec_bch_id " &
                                                                   " , arb.batch_date " &
                                                                   " , ar.payment_type " &
                                                                   " , ar.document_num " &
                                                                   " , ar.amount " &
                                                                   " , ar.memo " &
                                                                   " , arid.adh_rec_id " &
                                                        " ORDER BY " &
                                                                   " arb.adh_rec_bch_id DESC" &
                                            " )  q  " & filterExpression.ToUpper() &
                                                    "  ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo & " ORDER BY rnum")


            cmd = New OracleCommand(query, con)
            daRecp.SelectCommand = cmd
            con.Open()
            daRecp.Fill(dtRecp)

            For Each drRecp As DataRow In dtRecp.Rows
                recp = New Invoices
                recp.grp_id = drRecp("grp_id").ToString
                recp.adh_rec_id = drRecp("adh_rec_id").ToString
                recp.document_num = drRecp("document_num").ToString
                recp.batch_date = Format(drRecp("batch_date"), "MM-dd-yyyy").ToString
                recp.payment_type = drRecp("payment_type").ToString
                recp.amount = String.Format("{0:n}", drRecp("amount")).ToString
                recp.open_amount = String.Format("{0:n}", drRecp("open_amount")).ToString
                recp.applied_amount = String.Format("{0:n}", drRecp("applied_amount")).ToString
                recp.RowCount = drRecp("rows_count").ToString
                recp.ErrMsg = "SUCCESS"
                RecpList.Add(recp)
            Next
        Catch ex As Exception
            recp = New Invoices
            recp.ErrMsg = "Problem in retrieving Receipt List. Please contact Administrator"
            RecpList.Add(recp)
        Finally
            dtRecp.Clear()
            daRecp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return RecpList
    End Function
    Public Class Invoices
        Private _grp_id As String
        Private _document_num As String
        Private _batch_date As String
        Private _payment_type As String
        Private _amount As String
        Private _open_amount As String
        Private _applied_amount As String
        Private _adh_rec_id As String
        Private _errMsg As String
        Private Row_Count As Integer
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
        Public Property batch_date As String
            Get
                Return _batch_date
            End Get
            Set(ByVal value As String)
                If Me._batch_date <> value Then
                    Me._batch_date = value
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

        Public Property open_amount As String
            Get
                Return _open_amount
            End Get
            Set(ByVal value As String)
                If Me._open_amount <> value Then
                    Me._open_amount = value
                End If
            End Set
        End Property
        Public Property adh_rec_id As String
            Get
                Return _adh_rec_id
            End Get
            Set(ByVal value As String)
                If Me._adh_rec_id <> value Then
                    Me._adh_rec_id = value
                End If
            End Set
        End Property
        Public Property applied_amount As String
            Get
                Return _applied_amount
            End Get
            Set(ByVal value As String)
                If Me._applied_amount <> value Then
                    Me._applied_amount = value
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
        Public Property RowCount() As String
            Get
                Return Me.Row_Count
            End Get
            Set(ByVal value As String)
                If Me.Row_Count <> value Then
                    Me.Row_Count = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Function GetAdhocGenInvoices(ByVal flag As String, ByVal sortExpression As String, ByVal filterExpression As String, ByVal pageIndex As Int32, ByVal pageSize As Int32) As System.Collections.Generic.IList(Of GenInvoices)
        Dim conStud As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmdStud As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim darecpInv As New OracleDataAdapter
        Dim dtrecpInv As New DataTable()
        'Dim dsrecpInv As New DataSet()
        Dim recpInvList As New System.Collections.Generic.List(Of GenInvoices)
        Dim recpInv As New GenInvoices
        Dim query As String = String.Empty
        Dim table As String = String.Empty
        Dim whereCond As String = ""
        Dim fromRecNo, toRecNo As Integer

        If flag = "N" Then
            whereCond = " WHERE aih.status <> 'CANCELLED' "
        End If

        If filterExpression <> "" Then
            filterExpression = " WHERE 1 = 1 " & filterExpression
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " invoice_date DESC, adh_inv_hdr_id ", sortExpression)

        Try
            query = String.Format("SELECT * FROM ( " &
                                        "SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & sortExpression & " )    rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 )             rows_count " &
                                        " FROM ( " &
                                            " SELECT " &
                                                " aih.adh_inv_hdr_id                        adh_inv_hdr_id " &
                                                " , ( SELECT " &
                                                        " LISTAGG(aidt.adh_inv_det_typ_code, ', ')	WITHIN GROUP(ORDER BY aidt.adh_inv_det_typ_code)	code " &
                                                    " FROM " &
                                                        " adhoc_invoice_dtls			    aid " &
                                                        " JOIN adhoc_invoice_detail_types 	aidt ON (aidt.adh_inv_det_typ_id = aid.adh_inv_det_typ_id) " &
                                                    " WHERE " &
                                                        " aid.adh_inv_hdr_id  = aih.adh_inv_hdr_id " &
                                                " ) 					                    adh_inv_det_typ_code " &
                                                " , aih.inv_date                         	invoice_date " &
                                                " , aih.status                           	status " &
                                                " , aih.attention_to                     	attention_to " &
                                                " , aic.company_name                     	company_name " &
                                                " , aih.mailing_address                  	mailing_address " &
                                                " , grp.name                             	grp_name " &
                                                " , grp.grp_id                           	grp_id" &
                                                " , grp.grp_num                          	grp_num " &
                                                " , aic.adh_inv_comp_id                  	Comp_ID" &
                                                " , SUM(aid.amount)                      	invoice_amount" &
                                                " , ( SELECT " &
                                                        " ou.username " &
                                                    " FROM " &
                                                        " group_amd_billing_info gabi " &
                                                        " JOIN organization_users ou ON (ou.org_usr_id = gabi.acc_mgr_org_usr_id ) " &
                                                    " WHERE " &
                                                        " gabi.grp_id = grp.grp_id " &
                                                    " )    					            account_manager " &
                                                " , aih.cancel_reason                	cancel_reason " &
                                            " FROM " &
                                                " adhoc_invoice_hdrs                     aih " &
                                                " JOIN adhoc_invoice_companies           aic     ON (aic.adh_inv_comp_id = aih.adh_inv_comp_id) " &
                                                " LEFT JOIN adhoc_invoice_dtls           aid     ON (aid.adh_inv_hdr_id = aih.adh_inv_hdr_id) " &
                                                " JOIN groups                            grp     ON (grp.grp_id = aih.grp_id) " &
                                                whereCond &
                                            " GROUP BY " &
                                                " aih.adh_inv_hdr_id " &
                                                " , aih.inv_date " &
                                                " , aih.status " &
                                                " , aih.attention_to " &
                                                " , aic.company_name " &
                                                " , aih.mailing_address " &
                                                " , aih.cancel_reason " &
                                                " , grp.name " &
                                                " , grp.grp_id " &
                                                " , grp.grp_num " &
                                                " , aic.adh_inv_comp_id " &
                                                    " )  q  " & filterExpression.ToUpper() &
                                                            "  ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo & " ORDER BY rnum")

            cmd = New OracleCommand(query, con)
            darecpInv.SelectCommand = cmd
            con.Open()
            darecpInv.Fill(dtrecpInv)

            For Each drrecpInv As DataRow In dtrecpInv.Rows
                recpInv = New GenInvoices
                recpInv.invoice_number = drrecpInv("adh_inv_hdr_id").ToString
                recpInv.invoice_date = Format(drrecpInv("invoice_date"), "MM-dd-yyyy").ToString
                recpInv.status = drrecpInv("status").ToString
                recpInv.grp_name = drrecpInv("grp_name").ToString
                recpInv.grp_id = drrecpInv("grp_id").ToString
                recpInv.grp_num = drrecpInv("grp_num").ToString
                recpInv.Comp_ID = drrecpInv("Comp_ID").ToString
                recpInv.company_name = drrecpInv("company_name").ToString
                recpInv.adh_inv_det_typ_code = drrecpInv("adh_inv_det_typ_code").ToString
                recpInv.attention_to = drrecpInv("attention_to").ToString
                recpInv.mailing_address = drrecpInv("mailing_address").ToString
                recpInv.account_manager = drrecpInv("account_manager").ToString
                recpInv.cancel_reason = drrecpInv("cancel_reason").ToString
                recpInv.invoice_amount = String.Format("{0:n}", drrecpInv("invoice_amount")).ToString
                recpInv.RowCount = drrecpInv("rows_count").ToString
                recpInv.ErrMsg = "SUCCESS"
                recpInvList.Add(recpInv)
            Next
        Catch ex As Exception
            recpInv = New GenInvoices
            recpInv.ErrMsg = "Problem in retrieving Invoice List. Please contact Administrator"
            recpInvList.Add(recpInv)
        Finally
            dtrecpInv.Clear()
            darecpInv.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return recpInvList
    End Function
    Public Class GenInvoices
        Private _invoice_number As String
        Private _invoice_date As String
        Private _status As String
        Private _company_name As String
        Private _adh_inv_det_typ_code As String
        Private _attention_to As String
        Private _mailing_address As String
        Private _grp_name As String
        Private _grp_id As String
        Private _grp_num As String
        Private _Comp_ID As String
        Private _account_manager As String
        Private _errMsg As String
        Private Row_Count As Integer
        Private _invoice_amount As String
        Private _cancel_reason As String
        Public Property invoice_number As String
            Get
                Return _invoice_number
            End Get
            Set(ByVal value As String)
                If Me._invoice_number <> value Then
                    Me._invoice_number = value
                End If
            End Set
        End Property
        Public Property invoice_date As String
            Get
                Return _invoice_date
            End Get
            Set(ByVal value As String)
                If Me._invoice_date <> value Then
                    Me._invoice_date = value
                End If
            End Set
        End Property
        Public Property status As String
            Get
                Return _status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property
        Public Property company_name As String
            Get
                Return _company_name
            End Get
            Set(ByVal value As String)
                If Me._company_name <> value Then
                    Me._company_name = value
                End If
            End Set
        End Property
        Public Property adh_inv_det_typ_code As String
            Get
                Return _adh_inv_det_typ_code
            End Get
            Set(ByVal value As String)
                If Me._adh_inv_det_typ_code <> value Then
                    Me._adh_inv_det_typ_code = value
                End If
            End Set
        End Property
        Public Property attention_to As String
            Get
                Return _attention_to
            End Get
            Set(ByVal value As String)
                If Me._attention_to <> value Then
                    Me._attention_to = value
                End If
            End Set
        End Property
        Public Property mailing_address As String
            Get
                Return _mailing_address
            End Get
            Set(ByVal value As String)
                If Me._mailing_address <> value Then
                    Me._mailing_address = value
                End If
            End Set
        End Property
        Public Property grp_name As String
            Get
                Return _grp_name
            End Get
            Set(ByVal value As String)
                If Me._grp_name <> value Then
                    Me._grp_name = value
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

        Public Property Comp_ID As String
            Get
                Return _Comp_ID
            End Get
            Set(value As String)
                If Me._Comp_ID <> value Then
                    Me._Comp_ID = value
                End If
            End Set
        End Property
        Public Property account_manager As String
            Get
                Return _account_manager
            End Get
            Set(value As String)
                If Me._account_manager <> value Then
                    Me._account_manager = value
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
        Public Property RowCount() As String
            Get
                Return Me.Row_Count
            End Get
            Set(ByVal value As String)
                If Me.Row_Count <> value Then
                    Me.Row_Count = value
                End If
            End Set
        End Property
        Public Property invoice_amount As String
            Get
                Return _invoice_amount
            End Get
            Set(ByVal value As String)
                If Me._invoice_amount <> value Then
                    Me._invoice_amount = value
                End If
            End Set
        End Property
        Public Property cancel_reason As String
            Get
                Return _cancel_reason
            End Get
            Set(ByVal value As String)
                If Me._cancel_reason <> value Then
                    Me._cancel_reason = value
                End If
            End Set
        End Property
    End Class
End Class