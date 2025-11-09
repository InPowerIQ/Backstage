'=========================================================================================================================================
'' Purpose : PM Invoice Receipts

''   Who                    When                What  
'' ----------            -----------           -------
'' Naveen kumar k,
'' Sruthi.V             26-Mar-2019          Initial
''
'' Pavithra D           03-Apr-2019          Added Tab - Query Receipt and Query Invoice
''
'' Sruthi V             08-May-2019         Changed validation for Group and company while inserting and updating.
''
'' Yohapriyadharshni S  02-Aug-2019         Changed CANCELED caption to CANCELLED.
''
'' Rajeshwaran P        23-Sep-2019         Changes made for View Adhoc Invoice.
''
'' Yohapriyadharshni S  27-Sep-2019         Bind Empty grid when initally page load.
''
'' Uma Maheswari K,      18-Sep-2019        Added attachment in Receipt Batches tab and to add a new column 'Writeoff  Memo' in Apply Receipt tab.            
'' Sruthi V
''
'' Sruthi V              08-Oct-2019        Changed the caption as Invoice Memo in Apply Receipt and Query Invoice Tabs
''
'' Sruthi V              25-Oct-2019        Added alert while clicking search button and cancel button when there is changes in receipts grid in Receipt Batches Tab.

'' Uma Maheswari K       18-Oct-2019        Added PrintButton in Receipt Batches Tab.
''
'' Madhumitha M          01-Nov-2019        To Show All Groups in GroupCombobox.
''
'' Sangeetha M           07-Apr-2020         Change the datatype of oracleparameter from 'varchar' into 'char'. Double the Char size
''                                           , to fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''===================================================================================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services
Imports ReportsWS
Partial Class AdHocInvoiceReceipts
    Inherits System.Web.UI.Page
    Dim wsBackstage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If Request("Context") = "View" Then
            hfView.Value = "View"
        End If

        'Apply Receipts
        Dim rcbAdhocAppGrp As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbAdhocAppGrp.OnClientSelectedIndexChanged = "rcbAdhocAppGrp_OnClientSelectedIndexChanged"
        rcbAdhocAppGrp.OnClientDropDownClosed = "rcbAdhocAppGrp_OnClientDropDownClosed"
        rcbAdhocAppGrp.OnClientDropDownOpening = "rcbAdhocAppGroup_OnClientDropDownOpening"

        'Query Receipt
        Dim rcbQuryRecGroup As RadComboBox = TryCast(ucQuryRecGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbQuryRecGroup.OnClientSelectedIndexChanged = "rcbQuryRecGroup_SelectedIndexChanged"
        rcbQuryRecGroup.OnClientDropDownClosed = "rcbQuryRecGroup_OnDropDownClosed"
        rcbQuryRecGroup.TabIndex = 1

        'Query Invoice
        Dim rcbGroup As RadComboBox = TryCast(ucAdhGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbAdhGroup_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbAdhGroup_OnDropDownClosed"
        rcbGroup.TabIndex = 1

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub
    Protected Sub rgAdhocInvoiceReceipts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAdhocInvoiceReceipts.PreRender
        Dim rcbAdhocGrp As RadComboBox = TryCast(rgAdhocInvoiceReceipts.MasterTableView.GetBatchEditorContainer("grp_num").FindControl("ucAdhocGrpforGrid").FindControl("rcbGroup"), RadComboBox)
        rcbAdhocGrp.OnClientKeyPressing = "OnClientKeyPressing"
        rcbAdhocGrp.OnClientDropDownClosed = "rcbAdhocGrp_OnClientDropDownClosed"
        rcbAdhocGrp.TabIndex = 19
        rcbAdhocGrp.Attributes.Add("onKeyDown", String.Format("javascript: return rcbAdhocGrp_onkeyDown(this,event);"))
        rcbAdhocGrp.Width = System.Web.UI.WebControls.Unit.Pixel(140)
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAdhocReceiptBatches(ByVal recBatId As String) As String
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
                                "  arb.batch_date           recbatdate  " &
                                " ,arb.adh_rec_bch_id       recbatid    " &
                                " ,arb.description          description " &
                    " FROM " &
                                " adhoc_receipt_batches  arb " &
                    " WHERE " &
                                " adh_rec_bch_id = " & recBatId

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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBatchReceipts(ByVal adh_rec_bch_id As String, ByVal sortExpr As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ReceiptBatches)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmdStud As New OracleCommand
        Dim ErrMsg As New OracleParameter
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim darecpBatch As New OracleDataAdapter
        Dim dtrecpBatch As New DataTable()
        Dim recpBatchList As New System.Collections.Generic.List(Of ReceiptBatches)
        Dim recpBat As New ReceiptBatches
        Dim query As String = String.Empty, filterExprVal As String
        Dim table As String = String.Empty
        Dim l_filterExpr As String = ""
        Dim sortexpression As String

        sortexpression = "ORDER BY " & If(sortExpr = String.Empty, "aic.company_name, g.name, ar.adh_rec_id", sortExpr)

        For Each expression As GridFilterExpression In filterExpression
            If expression.FieldName = "grp_name" Then
                expression.FieldName = "name"
            End If
            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If

            filterExprVal = wsBackStage.GetFilterExpression(expression)

            If filterExprVal <> "" Then
                If l_filterExpr <> "" Then
                    l_filterExpr = l_filterExpr + " AND " + filterExprVal.ToUpper
                Else
                    l_filterExpr = " AND " + filterExprVal
                End If
            End If
        Next

        Try
            query = " SELECT " &
                              " g.grp_num " &
                             " , g.name " &
                             " , g.grp_id " &
                             " , aic.adh_inv_comp_id " &
                             " , aic.company_name " &
                             " , ar.adh_rec_bch_id " &
                             " , ar.adh_rec_id " &
                             " , ar.amount " &
                             " , ar.payment_type " &
                             " , ar.document_num " &
                             " , ar.memo " &
                              "   , DECODE(( SELECT COUNT(*) FROM  adhoc_receipt_inv_details arid WHERE arid.adh_rec_id = ar.adh_rec_id AND arid.applied_amount <> 0 ), 0, 'N', 'Y') posted_recp_flag " &
                        " FROM " &
                            " adhoc_receipts                    ar 	  " &
                            " JOIN adhoc_receipt_batches		arb	ON	(arb.adh_rec_bch_id= ar.adh_rec_bch_id) " &
                           " JOIN adhoc_invoice_companies	    aic	ON	(ar.adh_inv_comp_id = aic.adh_inv_comp_id) " &
                           " JOIN groups 			            g	ON	(g.grp_id=ar.grp_id) " &
                        " WHERE " &
                                " arb .adh_rec_bch_id= " & adh_rec_bch_id & l_filterExpr.ToUpper & sortexpression



            cmd = New OracleCommand(query, con)
            darecpBatch.SelectCommand = cmd
            con.Open()
            darecpBatch.Fill(dtrecpBatch)

            For Each drrecpBat As DataRow In dtrecpBatch.Rows
                recpBat = New ReceiptBatches
                recpBat.grp_num = drrecpBat("grp_num").ToString
                recpBat.grp_name = drrecpBat("name").ToString
                recpBat.grp_id = drrecpBat("grp_id")
                recpBat.adh_inv_comp_id = drrecpBat("adh_inv_comp_id")
                recpBat.company_name = drrecpBat("company_name")
                recpBat.posted_recp_flag = drrecpBat("posted_recp_flag").ToString
                recpBat.adh_rec_bch_id = drrecpBat("adh_rec_bch_id")
                recpBat.adh_rec_id = drrecpBat("adh_rec_id").ToString
                recpBat.amount = String.Format("{0:n}", drrecpBat("amount")).ToString
                recpBat.payment_type = drrecpBat("payment_type").ToString
                recpBat.document_num = drrecpBat("document_num").ToString
                If drrecpBat("memo") Is DBNull.Value Then
                    recpBat.memo = " "
                Else
                    recpBat.memo = drrecpBat("memo").ToString
                End If
                recpBat.ErrMsg = "SUCCESS"
                recpBatchList.Add(recpBat)
            Next
        Catch ex As Exception
            recpBat = New ReceiptBatches
            recpBat.ErrMsg = "Problem in retrieving Receipt List. Please contact Administrator"
            recpBatchList.Add(recpBat)
        Finally
            dtrecpBatch.Clear()
            darecpBatch.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return recpBatchList
    End Function
    Public Class ReceiptBatches
        Private _grp_num As String
        Private _grp_name As String
        Private _grp_id As Int32
        Private _adh_inv_comp_id As String
        Private _company_name As String
        Private _posted_recp_flag As String
        Private _adh_rec_bch_id As Int32
        Private _adh_rec_id As Int32
        Private _amount As String
        Private _payment_type As String
        Private _document_num As String
        Private _memo As String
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
        Public Property adh_inv_comp_id As String
            Get
                Return Me._adh_inv_comp_id
            End Get
            Set(ByVal value As String)
                If Me._adh_inv_comp_id <> value Then
                    Me._adh_inv_comp_id = value
                End If
            End Set
        End Property
        Public Property company_name As String
            Get
                Return Me._company_name
            End Get
            Set(ByVal value As String)
                If Me._company_name <> value Then
                    Me._company_name = value
                End If
            End Set
        End Property
        Public Property posted_recp_flag As String
            Get
                Return Me._posted_recp_flag
            End Get
            Set(ByVal value As String)
                If Me._posted_recp_flag <> value Then
                    Me._posted_recp_flag = value
                End If
            End Set
        End Property
        Public Property adh_rec_bch_id As String
            Get
                Return Me._adh_rec_bch_id
            End Get
            Set(ByVal value As String)
                If Me._adh_rec_bch_id <> value Then
                    Me._adh_rec_bch_id = value
                End If
            End Set
        End Property
        Public Property adh_rec_id As String
            Get
                Return Me._adh_rec_id
            End Get
            Set(ByVal value As String)
                If Me._adh_rec_id <> value Then
                    Me._adh_rec_id = value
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
        Public Property memo As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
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
    Public Shared Function ManageAdhocReceiptsBatches(ByVal mode As String, ByVal adh_rec_bch_id As String, ByVal batch_date As String, ByVal description As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"
        Dim adhRecBatId, ErrMsg As New OracleParameter
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("ADHOC_INV_PKG.MNG_ADH_REC_BATCHES", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            If batch_date <> "" Then
                cmd.Parameters.Add("P_BATCH_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(batch_date), "MM-dd-yyyy")
            Else
                cmd.Parameters.Add("P_BATCH_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = description
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 100).Value = mode
            adhRecBatId = New OracleParameter("P_ADH_REC_BCH_ID", OracleType.Number, 10)
            adhRecBatId.Direction = ParameterDirection.InputOutput
            adhRecBatId.Value = IIf(adh_rec_bch_id <> "", adh_rec_bch_id, DBNull.Value)
            cmd.Parameters.Add(adhRecBatId)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + adhRecBatId.Value.ToString + "|" + mode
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageXMLReceiptsBatch(ByVal ReceiptsBatchXML As String) As String
        If HttpContext.Current.Session("userName") Is Nothing Then
            Return "Session Expired"
        End If

        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result As String = "SUCCESS|"

        Try

            con.Open()
            Dim Batch As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = Batch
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
            Batch.Commit()
            cmd.Dispose()

            cmd = New OracleCommand("ADHOC_INV_PKG.MNG_ADH_RECEIPTS", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_ADH_RECEIPT_XML", OracleType.Clob).Value = IIf(templob Is Nothing, DBNull.Value, templob)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = String.Format("{0}", ErrMsg.Value)
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReceipt(ByVal adh_rec_id As String) As Hashtable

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
            query = " SELECT  " &
                                " ar.adh_rec_id " &
                                " , arb.adh_rec_bch_id " &
                                " , ar.payment_type " &
                                " , ar.document_num " &
                                " , arb.batch_date " &
                                " , ar.amount " &
                                " , (ar.amount - NVL((SELECT SUM(applied_amount) FROM adhoc_receipt_inv_details WHERE adh_rec_id =" & adh_rec_id & "),0))	open_amount " &
                                " , (SELECT SUM(applied_amount) FROM adhoc_receipt_inv_details WHERE adh_rec_id =" & adh_rec_id & " )	applied_amount  " &
                  "FROM " &
                                " adhoc_receipts              ar " &
                                "JOIN adhoc_receipt_batches		arb	ON	( arb.adh_rec_bch_id = ar.adh_rec_bch_id ) " &
                " WHERE " &
                                " ar.adh_rec_id = " & adh_rec_id

            con.Open()
            cmd = New OracleCommand(query, con)
            drReceipt = cmd.ExecuteReader

            If drReceipt.HasRows Then
                drReceipt.Read()
                result.Add("adh_rec_id", drReceipt("adh_rec_id").ToString)
                result.Add("adh_rec_bch_id", drReceipt("adh_rec_bch_id").ToString)
                result.Add("payment_type", drReceipt("payment_type").ToString)
                result.Add("document_num", drReceipt("document_num").ToString)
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
    Public Shared Function GetAdhocAppReceipts(ByVal adh_rec_id As String, ByVal grp_id As String) As System.Collections.Generic.IList(Of AdhocAppReceipts)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim daAdhocAppInvcData As New OracleDataAdapter
        Dim dsAdhocAppInvData As New DataSet
        Dim AdhocAppInvDataList As New System.Collections.Generic.List(Of AdhocAppReceipts)
        Dim l_adhocc_app_inv_data As New AdhocAppReceipts

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_adhocc_app_inv_data = New AdhocAppReceipts
            l_adhocc_app_inv_data.ErrMsg = "Session Expired"
            AdhocAppInvDataList.Add(l_adhocc_app_inv_data)
            Return AdhocAppInvDataList
        End If

        Try
            query = " SELECT " &
                                " aih.adh_inv_hdr_id " &
                                " , aid.adh_inv_det_id " &
                                " , aih.inv_date " &
                                "  ,	((aid.amount - NVL((SELECT SUM(ari.applied_amount) FROM adhoc_receipt_inv_details ari WHERE ari.adh_inv_det_id = aid.adh_inv_det_id), 0) - NVL((SELECT SUM(ari.writeoff_amount) FROM adhoc_receipt_inv_details ari WHERE ari.adh_inv_det_id = aid.adh_inv_det_id), 0)) +  NVL(SUM(arid.applied_amount) , 0) +   NVL(SUM(arid.writeoff_amount) , 0) ) open_amount  " &
                                " , NVL(SUM(arid.applied_amount) , 0)     applied_amount " &
                                " , NVL(SUM(arid.writeoff_amount) , 0)    writeoff_amount " &
                                " ,( aid.amount - NVL((SELECT SUM(ari.applied_amount) FROM adhoc_receipt_inv_details ari WHERE ari.adh_inv_det_id = aid.adh_inv_det_id), 0) - NVL((SELECT SUM(ari.writeoff_amount) FROM adhoc_receipt_inv_details ari WHERE ari.adh_inv_det_id = aid.adh_inv_det_id), 0) ) 	balance_amount  " &
                                " , aid.amount   amount " &
                                " , aid.memo  " &
                                " , aih.adh_inv_comp_id " &
                                " , aic.company_name " &
                                "  , (SELECT aidt.description FROM adhoc_invoice_detail_types aidt WHERE aidt.adh_inv_det_typ_id = aid.adh_inv_det_typ_id ) description " &
                                " , arid.writeoff_memo " &
                " FROM " &
                                "   adhoc_invoice_hdrs                      aih  " &
                                " JOIN adhoc_invoice_dtls                 aid     ON      ( aid.adh_inv_hdr_id = aih.adh_inv_hdr_id ) " &
                                " JOIN adhoc_invoice_companies		   aic     ON	   ( aih.adh_inv_comp_id = aic.adh_inv_comp_id ) " &
                                " LEFT JOIN adhoc_receipt_inv_details     arid    ON      ( arid.adh_inv_det_id = aid.adh_inv_det_id and arid.adh_rec_id =  " & adh_rec_id & " ) " &
               " WHERE " &
                                " aih.grp_id = " & grp_id &
                                "  AND aih.status = 'APPROVED' " &
               " AND " &
                                " ( " &
                                "  (( aid.amount " &
                                "  - NVL((SELECT SUM(ari.applied_amount) FROM adhoc_receipt_inv_details ari WHERE ari.adh_inv_det_id = aid.adh_inv_det_id), 0) " &
                                " - NVL((SELECT SUM(ari.writeoff_amount) FROM adhoc_receipt_inv_details ari WHERE ari.adh_inv_det_id = aid.adh_inv_det_id), 0) ) > 0 ) " &
               " OR " &
                                "   (arid.adh_rec_id =  " & adh_rec_id & ") " &
                                " ) " &
               " GROUP BY " &
                                "  aih.adh_inv_hdr_id  " &
                                "  , aid.adh_inv_det_id " &
                                " , aih.inv_date " &
                                 " , aid.adh_inv_det_typ_id " &
                                " , aid.amount " &
                                " , aid.memo " &
                                " , aih.adh_inv_comp_id " &
                                " , aic.company_name " &
                               " , arid.writeoff_memo " &
             " ORDER BY " &
                                "  aih.inv_date "



            con.Open()
            cmd = New OracleCommand(query, con)
            daAdhocAppInvcData.SelectCommand = cmd
            daAdhocAppInvcData.Fill(dsAdhocAppInvData)

            For Each drAppRecData As DataRow In dsAdhocAppInvData.Tables(0).Rows
                l_adhocc_app_inv_data = New AdhocAppReceipts
                l_adhocc_app_inv_data.adh_inv_hdr_id = drAppRecData("adh_inv_hdr_id").ToString
                l_adhocc_app_inv_data.adh_inv_det_id = drAppRecData("adh_inv_det_id").ToString
                l_adhocc_app_inv_data.inv_date = Format(drAppRecData("inv_date"), "MM-dd-yyyy").ToString
                l_adhocc_app_inv_data.description = drAppRecData("description").ToString
                l_adhocc_app_inv_data.amount = String.Format("{0:n}", drAppRecData("amount")).ToString
                l_adhocc_app_inv_data.open_amount = String.Format("{0:n}", drAppRecData("open_amount")).ToString
                l_adhocc_app_inv_data.applied_amount = String.Format("{0:n}", drAppRecData("applied_amount")).ToString
                l_adhocc_app_inv_data.writeoff_amount = String.Format("{0:n}", drAppRecData("writeoff_amount")).ToString
                l_adhocc_app_inv_data.balance_amount = String.Format("{0:n}", drAppRecData("balance_amount")).ToString
                l_adhocc_app_inv_data.memo = drAppRecData("memo").ToString
                l_adhocc_app_inv_data.company_name = drAppRecData("company_name").ToString
                l_adhocc_app_inv_data.writeoff_memo = drAppRecData("writeoff_memo").ToString
                l_adhocc_app_inv_data.ErrMsg = "SUCCESS"
                AdhocAppInvDataList.Add(l_adhocc_app_inv_data)

            Next

        Catch ex As Exception
            l_adhocc_app_inv_data = New AdhocAppReceipts
            l_adhocc_app_inv_data.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AdhocAppInvDataList.Add(l_adhocc_app_inv_data)

        Finally
            dsAdhocAppInvData.Clear()
            daAdhocAppInvcData.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AdhocAppInvDataList
    End Function

    Public Class AdhocAppReceipts
        Private _adh_inv_hdr_id As String
        Private _adh_inv_det_id As String
        Private _inv_date As String
        Private _description As String
        Private _amount As String
        Private _applied_amount As String
        Private _open_amount As String
        Private _writeoff_amount As String
        Private _balance_amount As String
        Private _memo As String
        Private _adh_inv_comp_id As String
        Private _company_name As String
        Private _writeoff_memo As String
        Private _ErrMsg As String
        Public Property adh_inv_hdr_id As String
            Get
                Return Me._adh_inv_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._adh_inv_hdr_id <> value Then
                    Me._adh_inv_hdr_id = value
                End If
            End Set
        End Property

        Public Property adh_inv_det_id As String
            Get
                Return Me._adh_inv_det_id
            End Get
            Set(ByVal value As String)
                If Me._adh_inv_det_id <> value Then
                    Me._adh_inv_det_id = value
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
        Public Property description As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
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

        Public Property balance_amount As String
            Get
                Return Me._balance_amount
            End Get
            Set(ByVal value As String)
                If Me._balance_amount <> value Then
                    Me._balance_amount = value
                End If
            End Set
        End Property

        Public Property memo As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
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


        Public Property company_name As String
            Get
                Return Me._company_name
            End Get
            Set(ByVal value As String)
                If Me._company_name <> value Then
                    Me._company_name = value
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
    Public Shared Function ManageInvoiceXML(ByVal adh_repc_id As String, ByVal ApplyAdhocInvoiceXML As String) As String
        If HttpContext.Current.Session("userName") Is Nothing Then
            Return "Session Expired"
        End If
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, AdhRecId As OracleParameter
        Dim result As String = "SUCCESS|"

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
            Dim tempbuf As Byte() = encoding.GetBytes(ApplyAdhocInvoiceXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            cmd = New OracleCommand("adhoc_inv_pkg.mng_adh_app_receipts", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            AdhRecId = New OracleParameter("P_ADH_REC_ID", OracleType.Number, 10)
            AdhRecId.Direction = Data.ParameterDirection.InputOutput
            AdhRecId.Value = IIf(adh_repc_id <> "", adh_repc_id, DBNull.Value)
            cmd.Parameters.Add(AdhRecId)

            cmd.Parameters.Add("P_ADH_APP_DTLS_XML", OracleType.Clob).Value = IIf(templob Is Nothing, DBNull.Value, templob)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = String.Format("{0}", ErrMsg.Value)
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetQueryreceipts(ByVal grpid As String, ByVal BatDate As String, ByVal pageIndex As Int32, ByVal PageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of QueryReceipts)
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
        Dim grpRecCond As String = ""
        Dim DateRecCond As String = ""
        Dim fromRecNo, toRecNo As Int16

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_QueryRec = New QueryReceipts
            l_QueryRec.errMsg = "Session Expired"
            QueryRecList.Add(l_QueryRec)
            Return QueryRecList
        End If

        If grpid <> "" Then
            grpRecCond = " AND ar.grp_id = " & grpid
        End If

        If BatDate <> "" Then
            DateRecCond = " AND arb.batch_date = '" & BatDate & "'"
        End If

        For Each expression As GridFilterExpression In filterExpression
            If expression.FieldName = "batch_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            expression.FieldValue = expression.FieldValue.ToUpper
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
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

        l_sortExpression = If(sortExpression = String.Empty, "name, batch_date ASC, arid_adh_rec_id", sortExpression)

        Try
            query = " SELECT * FROM ( " &
                                " SELECT " &
                                        " q.* " &
                                        " , ROW_NUMBER() OVER ( ORDER BY " & l_sortExpression & " ) rnum " &
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                " FROM ( " &
                                        " SELECT " &
                                                " ar.document_num " &
                                                " , g.grp_num     " &
                                                " , g.name     " &
                                                " , ar.amount " &
                                                " , ar.adh_rec_bch_id " &
                                                " , arb.batch_date " &
                                                " , ar.payment_type " &
                                                " , ar.adh_rec_id " &
                                                " , (ar.amount - SUM(NVL(arid.applied_amount, 0)))  open_amount " &
                                                " , NVL(SUM(arid.applied_amount), 0)                applied_amount " &
                                                " , aic.company_name  company_name" &
                                                " , arid.adh_rec_id     arid_adh_rec_id" &
                                        " FROM " &
                                                " adhoc_receipts 			ar " &
                                                " JOIN adhoc_receipt_batches 	arb 	ON (arb.adh_rec_bch_id = ar.adh_rec_bch_id) " &
                                                " LEFT JOIN adhoc_receipt_inv_details	arid 	ON (arid.adh_rec_id = ar.adh_rec_id) " &
                                                " JOIN adhoc_invoice_companies 	aic 	ON (aic.adh_inv_comp_id = ar.adh_inv_comp_id) " &
                                                " JOIN groups			        g	ON	( g.grp_id = ar.grp_id ) " &
                                        " WHERE " &
                                                " 1 = 1 " &
                                                  grpRecCond &
                                                 DateRecCond &
                                        "  GROUP BY " &
                                                " ar.document_num " &
                                                " , g.grp_num     " &
                                                " , g.name     " &
                                                " , ar.amount " &
                                                " , ar.adh_rec_bch_id " &
                                                " , arb.batch_date " &
                                                " , ar.payment_type " &
                                                " , ar.adh_rec_id " &
                                                " , aic.company_name " &
                                                " , arid.adh_rec_id " &
                                                ", ar.adh_inv_comp_id " &
                                " ) q WHERE 1 = 1 " & l_filterExpression &
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            con.Open()
            cmd = New OracleCommand(query, con)
            daQueryRec.SelectCommand = cmd
            daQueryRec.Fill(dsQueryRec)

            For Each drQueryRec As DataRow In dsQueryRec.Tables(0).Rows
                l_QueryRec = New QueryReceipts
                l_QueryRec.grp_num = drQueryRec("grp_num").ToString
                l_QueryRec.name = drQueryRec("name").ToString
                l_QueryRec.document_num = drQueryRec("document_num").ToString
                l_QueryRec.batch_date = Format(drQueryRec("batch_date"), "MM-dd-yyyy").ToString
                l_QueryRec.amount = String.Format("{0:n}", drQueryRec("amount")).ToString
                l_QueryRec.adh_rec_bch_id = drQueryRec("adh_rec_bch_id").ToString
                l_QueryRec.payment_type = drQueryRec("payment_type").ToString
                l_QueryRec.adh_rec_id = drQueryRec("adh_rec_id").ToString
                l_QueryRec.open_amount = String.Format("{0:n}", drQueryRec("open_amount")).ToString
                l_QueryRec.applied_amount = String.Format("{0:n}", drQueryRec("applied_amount")).ToString
                l_QueryRec.company_name = drQueryRec("company_name").ToString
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
        Private _grp_num As String
        Private _name As String
        Private _amount As String
        Private _adh_rec_bch_id As String
        Private _batch_date As String
        Private _payment_type As String
        Private _adh_rec_id As String
        Private _open_amount As String
        Private _applied_amount As String
        Private _company_name As String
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
        Public Property adh_rec_bch_id As String
            Get
                Return Me._adh_rec_bch_id
            End Get
            Set(ByVal value As String)
                If Me._adh_rec_bch_id <> value Then
                    Me._adh_rec_bch_id = value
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
        Public Property adh_rec_id As String
            Get
                Return Me._adh_rec_id
            End Get
            Set(ByVal value As String)
                If Me._adh_rec_id <> value Then
                    Me._adh_rec_id = value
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
        Public Property company_name As String
            Get
                Return Me._company_name
            End Get
            Set(ByVal value As String)
                If Me._company_name <> value Then
                    Me._company_name = value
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
    Public Shared Function GetQueryApplied(ByVal adh_rec_id As String, ByVal pageIndex As Int32, ByVal PageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of QueryRecApplied)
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

        l_sortExpression = If(sortExpression = String.Empty, "q.adh_inv_det_id", sortExpression)

        fromRecNo = (pageIndex * PageSize) + 1
        toRecNo = fromRecNo + (PageSize - 1)

        For Each expression As GridFilterExpression In filterExpression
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
        If adh_rec_id <> "" Then
            Try
                query = " SELECT * FROM ( " &
                                    " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( ORDER BY " & l_sortExpression & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                            " SELECT " &
                                                    " aih.adh_inv_hdr_id " &
                                                    " , arid.adh_inv_det_id " &
                                                     " , aidt.description" &
                                                    " , arid.last_update_date " &
                                                    " , aid.amount " &
                                                    " , SUM(arid.applied_amount)	applied_amount " &
                                                    " , (aid.amount - SUM(arid.applied_amount) - arid.writeoff_amount) open_amount " &
                                                    " , arid.writeoff_amount		writeoff_amount " &
                                                    " , aic.company_name    company_name " &
                                                    " , arid.writeoff_memo " &
                                            " FROM " &
                                                    " adhoc_receipt_inv_details	arid " &
                                                    " JOIN adhoc_invoice_dtls aid ON (aid.adh_inv_det_id = arid.adh_inv_det_id) " &
                                                    " JOIN adhoc_invoice_hdrs aih ON (aih.adh_inv_hdr_id = aid.adh_inv_hdr_id) " &
                                                    " JOIN adhoc_invoice_detail_types aidt	ON	( aidt.adh_inv_det_typ_id = aid.adh_inv_det_typ_id ) " &
                                                    " JOIN adhoc_receipts ar ON (ar.adh_rec_id = arid.adh_rec_id) " &
                                                    " Join adhoc_invoice_companies 	aic ON (aic.adh_inv_comp_id = ar.adh_inv_comp_id) " &
                                            " WHERE " &
                                                    " ar.adh_rec_id = " & adh_rec_id &
                                                    " AND arid.applied_amount <> 0" &
                                            " GROUP BY " &
                                                    " aih.adh_inv_hdr_id " &
                                                    " , arid.adh_inv_det_id " &
                                                    " , aidt.description" &
                                                    " , arid.last_update_date " &
                                                    " , arid.applied_amount " &
                                                    " , arid.writeoff_amount " &
                                                    " , aid.amount " &
                                                    " , aic.company_name " &
                                                    " , ar.adh_inv_comp_id " &
                                                    " , arid.writeoff_memo " &
                                         " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

                con.Open()
                cmd = New OracleCommand(query, con)
                daQueryApp.SelectCommand = cmd
                daQueryApp.Fill(dsQueryApp)

                For Each drQueryApp As DataRow In dsQueryApp.Tables(0).Rows
                    l_QueryApp = New QueryRecApplied
                    l_QueryApp.adh_inv_hdr_id = drQueryApp("adh_inv_hdr_id").ToString
                    l_QueryApp.adh_inv_det_id = drQueryApp("adh_inv_det_id").ToString
                    l_QueryApp.description = drQueryApp("description").ToString
                    l_QueryApp.last_update_date = Format(drQueryApp("last_update_date"), "MM-dd-yyyy").ToString
                    l_QueryApp.amount = String.Format("{0:n}", drQueryApp("amount")).ToString
                    l_QueryApp.open_amount = String.Format("{0:n}", drQueryApp("open_amount")).ToString
                    l_QueryApp.applied_amount = String.Format("{0:n}", drQueryApp("applied_amount")).ToString
                    l_QueryApp.writeoff_amount = String.Format("{0:n}", drQueryApp("writeoff_amount")).ToString
                    l_QueryApp.writeoff_memo = drQueryApp("writeoff_memo").ToString
                    l_QueryApp.company_name = drQueryApp("company_name").ToString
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
        Private _adh_inv_hdr_id As String
        Private _adh_inv_det_id As String
        Private _description As String
        Private _last_update_date As String
        Private _amount As String
        Private _open_amount As String
        Private _applied_amount As String
        Private _writeoff_amount As String
        Private _writeoff_memo As String
        Private _company_name As String
        Private _rows_count As String
        Private _errMsg As String

        Public Property adh_inv_hdr_id As String
            Get
                Return Me._adh_inv_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._adh_inv_hdr_id <> value Then
                    Me._adh_inv_hdr_id = value
                End If
            End Set
        End Property

        Public Property adh_inv_det_id As String
            Get
                Return Me._adh_inv_det_id
            End Get
            Set(ByVal value As String)
                If Me._adh_inv_det_id <> value Then
                    Me._adh_inv_det_id = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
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
        Public Property company_name As String
            Get
                Return Me._company_name
            End Get
            Set(ByVal value As String)
                If Me._company_name <> value Then
                    Me._company_name = value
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
    Public Shared Function GetAdhQueryInvoiceAppliedHdr(ByVal grpid As String, ByVal InvDate As String, ByVal flag As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of QueryInvoiceDataHdr)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim l_query_inv_data_hdr As New QueryInvoiceDataHdr
        Dim QueryInvDataList As New System.Collections.Generic.List(Of QueryInvoiceDataHdr)
        Dim l_filterExpression As String = ""
        Dim Query, filterExpressionVal As String
        Dim fromRecNo, toRecNo As Integer
        Dim cmd As New OracleCommand
        Dim daQueryInvDataHdr As New OracleDataAdapter
        Dim whereCond As String = ""
        Dim grpCond As String = ""
        Dim DateCond As String = ""
        Dim dsQueryInvDataHdr As New DataSet()

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_query_inv_data_hdr = New QueryInvoiceDataHdr
            l_query_inv_data_hdr.ErrMsg = "Session Expired"
            QueryInvDataList.Add(l_query_inv_data_hdr)
            Return QueryInvDataList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "name, status, inv_date DESC", sortExpression)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpression
            If expression.FieldName = "inv_date" Then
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

        If grpid <> "" Then
            grpCond = " AND aih.grp_id = " & grpid
        End If

        If InvDate <> "" Then
            DateCond = " AND aih.inv_date = '" & InvDate & "'"
        End If

        If flag = "N" Then
            whereCond = " AND aih.status <> 'CANCELLED'"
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
                                        " SELECT DISTINCT" &
                                             " z.adh_inv_hdr_id       " &
                                             " , z.adh_inv_comp_id     " &
                                             " , z.grp_num     " &
                                             " , z.name     " &
                                             " , z.company_name     " &
                                             " , z.inv_date        " &
                                             " , z.status " &
                                             " , SUM(z.dtl_amt) OVER(PARTITION BY z.adh_inv_hdr_id) tot_amt " &
                                             " , ( SUM(z.dtl_amt) OVER(PARTITION BY z.adh_inv_hdr_id) - SUM(z.applied_amt) OVER(PARTITION BY z.adh_inv_hdr_id) - SUM(z.writeoff_amt) OVER(PARTITION BY z.adh_inv_hdr_id) ) open_amount " &
                                             " , z.attention_to " &
                                             " , z.cancel_reason " &
                                             " , z.last_updated_by " &
                                        " FROM ( " &
                                                " SELECT " &
                                                        " aih.adh_inv_hdr_id        " &
                                                        " , aih.adh_inv_comp_id     " &
                                                        " , g.grp_num     " &
                                                        " , g.name     " &
                                                        " , aic.company_name     " &
                                                        " , aih.inv_date        " &
                                                        " , aih.status " &
                                                        " , aih.attention_to " &
                                                        " , aid.amount	dtl_amt " &
                                                        " , NVL((SELECT SUM(ari.applied_amount) FROM adhoc_receipt_inv_details ari WHERE ari.adh_inv_det_id = aid.adh_inv_det_id), 0)	applied_amt " &
                                                        " , NVL((SELECT SUM(ari.writeoff_amount) FROM adhoc_receipt_inv_details ari WHERE ari.adh_inv_det_id = aid.adh_inv_det_id), 0)	writeoff_amt " &
                                                        " , aih.cancel_reason " &
                                                        " , aih.last_updated_by " &
                                                " FROM " &
                                                    " adhoc_invoice_hdrs	aih " &
                                                    " JOIN adhoc_invoice_companies	aic	ON	( aih.adh_inv_comp_id = aic.adh_inv_comp_id ) " &
                                                    " JOIN adhoc_invoice_dtls		aid	ON	( aid.adh_inv_hdr_id = aih.adh_inv_hdr_id ) " &
                                                    " JOIN groups			        g	ON	( g.grp_id = aih.grp_id ) " &
                                                " WHERE " &
                                                    " 1 = 1 " &
                                                    " AND aid.amount > 0 " &
                                                     grpCond &
                                                    DateCond &
                                                    whereCond &
                                                " GROUP BY " &
                                                    " aih.adh_inv_hdr_id " &
                                                    " , aid.adh_inv_det_id " &
                                                    " , g.grp_num" &
                                                    " , g.name  " &
                                                    " , aih.adh_inv_comp_id " &
                                                    " , aic.company_name " &
                                                    " , aih.inv_date " &
                                                    " , aih.status " &
                                                    " , aih.attention_to " &
                                                    " , aid.amount " &
                                                    " , aih.cancel_reason " &
                                                    " , aih.last_updated_by " &
                                                " ORDER BY " &
                                                        " aih.inv_date	DESC " &
                                              " ) z  " &
                            " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                     " ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            con.Open()
            cmd = New OracleCommand(Query, con)
            daQueryInvDataHdr.SelectCommand = cmd
            daQueryInvDataHdr.Fill(dsQueryInvDataHdr)

            For Each drQueryInvoiceDataHdr As DataRow In dsQueryInvDataHdr.Tables(0).Rows
                l_query_inv_data_hdr = New QueryInvoiceDataHdr
                l_query_inv_data_hdr.adh_inv_hdr_id = drQueryInvoiceDataHdr("adh_inv_hdr_id").ToString
                l_query_inv_data_hdr.adh_inv_comp_id = drQueryInvoiceDataHdr("adh_inv_comp_id").ToString
                l_query_inv_data_hdr.grp_num = drQueryInvoiceDataHdr("grp_num").ToString
                l_query_inv_data_hdr.name = drQueryInvoiceDataHdr("name").ToString
                l_query_inv_data_hdr.tot_amt = String.Format("{0:n2}", drQueryInvoiceDataHdr("tot_amt"))
                l_query_inv_data_hdr.open_amount = String.Format("{0:n2}", drQueryInvoiceDataHdr("open_amount"))
                l_query_inv_data_hdr.inv_date = Format(drQueryInvoiceDataHdr("inv_date"), "MM-dd-yyyy").ToString
                l_query_inv_data_hdr.attention_to = drQueryInvoiceDataHdr("attention_to").ToString
                l_query_inv_data_hdr.status = drQueryInvoiceDataHdr("status").ToString
                l_query_inv_data_hdr.company_name = drQueryInvoiceDataHdr("company_name").ToString
                l_query_inv_data_hdr.cancel_reason = drQueryInvoiceDataHdr("cancel_reason").ToString
                l_query_inv_data_hdr.last_updated_by = drQueryInvoiceDataHdr("last_updated_by").ToString
                l_query_inv_data_hdr.RowCount = drQueryInvoiceDataHdr("rows_count")
                l_query_inv_data_hdr.ErrMsg = "SUCCESS"
                QueryInvDataList.Add(l_query_inv_data_hdr)
            Next
        Catch ex As Exception
            l_query_inv_data_hdr = New QueryInvoiceDataHdr
            l_query_inv_data_hdr.ErrMsg = ex.Message.ToString.Replace("""", "'")
            QueryInvDataList.Add(l_query_inv_data_hdr)
        Finally
            dsQueryInvDataHdr.Clear()
            daQueryInvDataHdr.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return QueryInvDataList
    End Function

    Public Class QueryInvoiceDataHdr
        Private _adh_inv_hdr_id As String
        Private _adh_inv_comp_id As String
        Private _grp_num As String
        Private _name As String
        Private _inv_date As String
        Private _tot_amt As String
        Private _open_amount As String
        Private _applied_amount As String
        Private _writeoff_amount As String
        Private _attention_to As String
        Private _status As String
        Private _company_name As String
        Private _cancel_reason As String
        Private _last_updated_by As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property adh_inv_hdr_id As String
            Get
                Return Me._adh_inv_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._adh_inv_hdr_id <> value Then
                    Me._adh_inv_hdr_id = value
                End If
            End Set
        End Property

        Public Property adh_inv_comp_id As String
            Get
                Return Me._adh_inv_comp_id
            End Get
            Set(ByVal value As String)
                If Me._adh_inv_comp_id <> value Then
                    Me._adh_inv_comp_id = value
                End If
            End Set

        End Property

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

        Public Property tot_amt As String
            Get
                Return Me._tot_amt
            End Get
            Set(ByVal value As String)
                If Me._tot_amt <> value Then
                    Me._tot_amt = value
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

        Public Property attention_to As String
            Get
                Return Me._attention_to
            End Get
            Set(ByVal value As String)
                If Me._attention_to <> value Then
                    Me._attention_to = value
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

        Public Property company_name As String
            Get
                Return Me._company_name
            End Get
            Set(ByVal value As String)
                If Me._company_name <> value Then
                    Me._company_name = value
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


    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAdhQueryInvoiceApplied(ByVal adh_inv_hdr_id As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of QueryInvoiceData)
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

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "adh_inv_det_id", sortExpression)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpression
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
            Query = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                " FROM ( " &
                                        " SELECT " &
                                             " aid.adh_inv_det_id  " &
                                             " , aid.adh_inv_det_typ_id" &
                                             " , aidt.description" &
                                             " , aid.amount " &
                                             " , NVL(SUM(arid.applied_amount) , 0)     applied_amount " &
                                             " , NVL(SUM(arid.writeoff_amount) , 0)    writeoff_amount " &
                                             " , NVL(( aid.amount - NVL((SELECT SUM(ari.applied_amount) FROM adhoc_receipt_inv_details ari WHERE ari.adh_inv_det_id = aid.adh_inv_det_id), 0) - NVL((SELECT SUM(ari.writeoff_amount) FROM adhoc_receipt_inv_details ari WHERE ari.adh_inv_det_id = aid.adh_inv_det_id), 0) ),0) 	open_amount " &
                                             " , aid.memo " &
                                             " , arid.writeoff_memo " &
                                       " FROM " &
                                            " adhoc_invoice_dtls			        aid " &
                                            " JOIN adhoc_invoice_detail_types		aidt	ON	( aidt.adh_inv_det_typ_id = aid.adh_inv_det_typ_id ) " &
                                            " LEFT JOIN adhoc_receipt_inv_details   arid    ON  ( arid.adh_inv_det_id = aid.adh_inv_det_id ) " &
                                      " WHERE " &
                                           " aid.adh_inv_hdr_id = " & adh_inv_hdr_id &
                                           " AND aid.amount > 0 " &
                                      " GROUP BY " &
                                           " aid.adh_inv_det_id " &
                                           " , aid.adh_inv_det_typ_id " &
                                           " , aidt.description" &
                                           " , aid.amount " &
                                           " , aid.memo " &
                                           " , arid.writeoff_memo " &
                            " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                     " ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            con.Open()
            cmd = New OracleCommand(Query, con)
            daQueryInvoiceData.SelectCommand = cmd
            daQueryInvoiceData.Fill(dsQueryInvoiceData)

            For Each drQueryInvoiceData As DataRow In dsQueryInvoiceData.Tables(0).Rows
                l_query_inv_data = New QueryInvoiceData
                l_query_inv_data.adh_inv_det_id = drQueryInvoiceData("adh_inv_det_id").ToString
                l_query_inv_data.adh_inv_det_typ_id = drQueryInvoiceData("adh_inv_det_typ_id").ToString
                l_query_inv_data.description = drQueryInvoiceData("description").ToString
                l_query_inv_data.writeoff_amount = String.Format("{0:n2}", drQueryInvoiceData("writeoff_amount"))
                l_query_inv_data.applied_amount = String.Format("{0:n2}", drQueryInvoiceData("applied_amount"))
                l_query_inv_data.open_amount = String.Format("{0:n2}", drQueryInvoiceData("open_amount"))
                l_query_inv_data.amount = String.Format("{0:n2}", drQueryInvoiceData("amount"))
                l_query_inv_data.writeoff_memo = drQueryInvoiceData("writeoff_memo").ToString
                l_query_inv_data.memo = drQueryInvoiceData("memo").ToString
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
        Private _adh_inv_det_id As String
        Private _adh_inv_det_typ_id As String
        Private _description As String
        Private _writeoff_amount As String
        Private _applied_amount As String
        Private _open_amount As String
        Private _amount As String
        Private _memo As String
        Private _writeoff_memo As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property adh_inv_det_id As String
            Get
                Return Me._adh_inv_det_id
            End Get
            Set(ByVal value As String)
                If Me._adh_inv_det_id <> value Then
                    Me._adh_inv_det_id = value
                End If
            End Set
        End Property

        Public Property adh_inv_det_typ_id As String
            Get
                Return Me._adh_inv_det_typ_id
            End Get
            Set(ByVal value As String)
                If Me._adh_inv_det_typ_id <> value Then
                    Me._adh_inv_det_typ_id = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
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

        Public Property memo As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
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
    Public Shared Function GetAdhQueryInvoiceReceipts(ByVal adh_inv_det_id As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of QueryInvoiceReceiptsData)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim l_query_inv_rec_data As New QueryInvoiceReceiptsData
        Dim AdhQueryInvoiceReceiptsDataList As New System.Collections.Generic.List(Of QueryInvoiceReceiptsData)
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
            AdhQueryInvoiceReceiptsDataList.Add(l_query_inv_rec_data)
            Return AdhQueryInvoiceReceiptsDataList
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
            expression.FieldValue = expression.FieldValue.ToUpper
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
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
        Try
            Query = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                " FROM ( " &
                                    " SELECT " &
                                           " ar.adh_rec_bch_id " &
                                           " , grp.grp_num " &
                                           " , grp.name " &
                                           " , ar.document_num " &
                                           " , arb.batch_date " &
                                           " , ar.payment_type " &
                                           " , ROUND(SUM(arid.applied_amount),2)   applied_amount " &
                                           " , aic.company_name    company_name " &
                                           " , aih.adh_inv_hdr_id " &
                                           " , ar.adh_rec_id " &
                                   " FROM " &
                                           " adhoc_invoice_hdrs              aih " &
                                           " JOIN adhoc_invoice_dtls         aid     ON ( aid.adh_inv_hdr_id = aih.adh_inv_hdr_id ) " &
                                           " JOIN adhoc_receipt_inv_details  arid    ON ( arid.adh_inv_det_id = aid.adh_inv_det_id ) " &
                                           " JOIN adhoc_receipts             ar      ON (ar.adh_rec_id = arid.adh_rec_id) " &
                                           " Join adhoc_receipt_batches      arb     ON ( arb.adh_rec_bch_id = ar.adh_rec_bch_id ) " &
                                           " Join groups                     grp     ON ( grp.grp_id = ar.grp_id ) " &
                                           " Join adhoc_invoice_companies 	 aic     ON (aic.adh_inv_comp_id = aih.adh_inv_comp_id) " &
                                  " WHERE " &
                                           " aid.adh_inv_det_id = " & adh_inv_det_id & " " &
                                           " AND arid.applied_amount <> 0 " &
                                   " GROUP BY " &
                                            " ar.adh_rec_bch_id " &
                                            " , grp.grp_num " &
                                            " , grp.name " &
                                            " , ar.document_num " &
                                            " , arb.batch_date " &
                                            " , ar.payment_type " &
                                            " , arid.applied_amount " &
                                            " , aih.adh_inv_hdr_id " &
                                            " , aic.company_name " &
                                            " , aih.adh_inv_comp_id " &
                                            " , ar.adh_rec_id " &
                               " ORDER BY " &
                                           " arb.batch_date " &
                                    " ) q WHERE 1 = 1 " & l_filterExpression &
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
                l_query_inv_rec_data.company_name = drQueryInvoiceReceiptsData("company_name").ToString
                l_query_inv_rec_data.adh_rec_id = drQueryInvoiceReceiptsData("adh_rec_id").ToString
                l_query_inv_rec_data.RowCount = drQueryInvoiceReceiptsData("rows_count")
                l_query_inv_rec_data.ErrMsg = "SUCCESS"
                AdhQueryInvoiceReceiptsDataList.Add(l_query_inv_rec_data)
            Next


        Catch ex As Exception
            l_query_inv_rec_data = New QueryInvoiceReceiptsData
            l_query_inv_rec_data.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AdhQueryInvoiceReceiptsDataList.Add(l_query_inv_rec_data)
        Finally
            dsQueryInvoiceReceiptsData.Clear()
            dsQueryInvoiceReceiptsData.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return AdhQueryInvoiceReceiptsDataList
    End Function

    Public Class QueryInvoiceReceiptsData
        Private _grp_num As String
        Private _name As String
        Private _document_num As String
        Private _batch_date As String
        Private _payment_type As String
        Private _applied_amount As String
        Private _company_name As String
        Private _RowCount As String
        Private _ErrMsg As String
        Private _adh_rec_bch_id As String
        Private _adh_rec_id As String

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

        Public Property company_name As String
            Get
                Return Me._company_name
            End Get
            Set(ByVal value As String)
                If Me._company_name <> value Then
                    Me._company_name = value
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

        Public Property adh_rec_bch_id As String
            Get
                Return Me._adh_rec_bch_id
            End Get
            Set(ByVal value As String)
                If Me._adh_rec_bch_id <> value Then
                    Me._adh_rec_bch_id = value
                End If
            End Set
        End Property
        Public Property adh_rec_id As String
            Get
                Return Me._adh_rec_id
            End Get
            Set(ByVal value As String)
                If Me._adh_rec_id <> value Then
                    Me._adh_rec_id = value
                End If
            End Set
        End Property

    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunAdhocReport(ByVal Paramlist As String, ByVal destFileFormat As String, ByVal destFileName As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", destFileName, Paramlist, destFileFormat)
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackstage.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class







