'================================================================================================================================
' Purpose : To Generate an Invoice(s)
'
''   Who                   When                What  
'' ----------           -----------         -------------------------------
'' K.Jusmitha           26-Jun-2018          Initial
''
'' K.Jusmitha           17-Aug-2018          Changes done in rgUnbilledClaims_OnGridCreated.
''
'' K.Jusmitha           24-Sep-2018          Added parameters(user_id,password) in GenerateInvoice function
''
'' KKSri                25-Mar-2020          Change datatype from 'varchar' to char for oracleparameters with OUTPUT
''
'' K. Jusmitha          08-Apr-2020          Changed the size from '4000' to '2000' for oracleparameters with OUTPUT
'================================================================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic

Partial Class PM_RepricingGenerateInvoice
    Inherits System.Web.UI.Page
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function BindUnbilledReprClms(ByVal grp_id As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of UnbilledClaims)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim l_UnbilledClaims As UnbilledClaims
        Dim UnbilledClaimsList As New System.Collections.Generic.List(Of UnbilledClaims)
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_UnbilledClaims = New UnbilledClaims
            l_UnbilledClaims.ErrMsg = "Session Expired"
            UnbilledClaimsList.Add(l_UnbilledClaims)
            Return UnbilledClaimsList
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpression
            If expression.ColumnUniqueName = "chk_date" Or expression.ColumnUniqueName = "dos_from" Or expression.ColumnUniqueName = "dos_to" Then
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

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "chk_date,claim_ref,dos_from ,dos_to", sortExpression)

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            query = " SELECT * FROM ( " &
                        " SELECT " &
                            " q.* " &
                            " , ROW_NUMBER() OVER (" & sortExpression & ")  rnum " &
                            " , MAX(ROWNUM) OVER (PARTITION BY 1)           rows_count " &
                            " , ROUND(SUM(invoice_amount) OVER (), 2)       tot_inv_amt " &
                        " FROM " &
                            " ( SELECT " &
                                       " clm_hdr_id " &
                                        " , claim_ref " &
                                        " , dos_from " &
                                        " , dos_to " &
                                        " , charged_amount " &
                                        " , repriced_amount " &
                                        " , savings_amount " &
                                        " , chk_date " &
                                        " , fee_percentage " &
                                        " , network_code " &
                                        " , ROUND((charged_amount - repriced_amount) * fee_percentage / 100, 4)   invoice_amount " &
                                " FROM  " &
                                        " vw_repr_unbill_txns " &
                                " WHERE  " &
                                        " grp_id =  " & grp_id &
                     ") q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                ") WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each drUnbilled As DataRow In ds.Tables(0).Rows
                l_UnbilledClaims = New UnbilledClaims
                l_UnbilledClaims.clm_hdr_id = drUnbilled("clm_hdr_id").ToString
                l_UnbilledClaims.claim_ref = drUnbilled("claim_ref").ToString
                If drUnbilled("dos_from").ToString <> "" Then
                    l_UnbilledClaims.dos_from = Format(drUnbilled("dos_from"), "MM-dd-yyyy")
                End If
                If drUnbilled("dos_to").ToString <> "" Then
                    l_UnbilledClaims.dos_to = Format(drUnbilled("dos_to"), "MM-dd-yyyy")
                End If
                l_UnbilledClaims.charged_amount = String.Format("{0:n2}", drUnbilled("charged_amount"))
                l_UnbilledClaims.repriced_amount = String.Format("{0:n2}", drUnbilled("repriced_amount"))
                l_UnbilledClaims.savings_amount = String.Format("{0:n2}", drUnbilled("savings_amount"))
                If drUnbilled("chk_date").ToString <> "" Then
                    l_UnbilledClaims.chk_date = Format(drUnbilled("chk_date"), "MM-dd-yyyy")
                End If
                l_UnbilledClaims.fee_percentage = String.Format("{0:n2}", drUnbilled("fee_percentage"))
                l_UnbilledClaims.network_code = drUnbilled("network_code").ToString
                l_UnbilledClaims.invoice_amount = String.Format("{0:n4}", drUnbilled("invoice_amount"))
                l_UnbilledClaims.tot_inv_amt = String.Format("{0:n2}", drUnbilled("tot_inv_amt"))
                l_UnbilledClaims.RowCount = drUnbilled("rows_count").ToString
                l_UnbilledClaims.ErrMsg = "SUCCESS"
                UnbilledClaimsList.Add(l_UnbilledClaims)
            Next
        Catch ex As Exception
            l_UnbilledClaims = New UnbilledClaims
            l_UnbilledClaims.ErrMsg = ex.Message.ToString.Replace("""", "'")
            UnbilledClaimsList.Add(l_UnbilledClaims)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return UnbilledClaimsList
    End Function
    Public Class UnbilledClaims
        Private _claim_ref As String
        Private _clm_hdr_id As String
        Private _dos_from As String
        Private _dos_to As String
        Private _charged_amount As String
        Private _repriced_amount As String
        Private _savings_amount As String
        Private _chk_date As String
        Private _fee_percentage As String
        Private _network_code As String
        Private _invoice_amount As String
        Private _tot_inv_amt As String
        Private _RowCount As Integer
        Private _ErrMsg As String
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
        Public Property dos_from() As String
            Get
                Return Me._dos_from
            End Get
            Set(ByVal value As String)
                If Me._dos_from <> value Then
                    Me._dos_from = value
                End If
            End Set
        End Property
        Public Property dos_to() As String
            Get
                Return Me._dos_to
            End Get
            Set(ByVal value As String)
                If Me._dos_to <> value Then
                    Me._dos_to = value
                End If
            End Set
        End Property
        Public Property charged_amount() As String
            Get
                Return Me._charged_amount
            End Get
            Set(ByVal value As String)
                If Me._charged_amount <> value Then
                    Me._charged_amount = value
                End If
            End Set
        End Property
        Public Property repriced_amount() As String
            Get
                Return Me._repriced_amount
            End Get
            Set(ByVal value As String)
                If Me._repriced_amount <> value Then
                    Me._repriced_amount = value
                End If
            End Set
        End Property
        Public Property savings_amount() As String
            Get
                Return Me._savings_amount
            End Get
            Set(ByVal value As String)
                If Me._savings_amount <> value Then
                    Me._savings_amount = value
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
        Public Property fee_percentage() As String
            Get
                Return Me._fee_percentage
            End Get
            Set(ByVal value As String)
                If Me._fee_percentage <> value Then
                    Me._fee_percentage = value
                End If
            End Set
        End Property
        Public Property network_code() As String
            Get
                Return Me._network_code
            End Get
            Set(ByVal value As String)
                If Me._network_code <> value Then
                    Me._network_code = value
                End If
            End Set
        End Property
        Public Property invoice_amount() As String
            Get
                Return Me._invoice_amount
            End Get
            Set(ByVal value As String)
                If Me._invoice_amount <> value Then
                    Me._invoice_amount = value
                End If
            End Set
        End Property
        Public Property tot_inv_amt() As String
            Get
                Return Me._tot_inv_amt
            End Get
            Set(ByVal value As String)
                If Me._tot_inv_amt <> value Then
                    Me._tot_inv_amt = value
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
    Public Shared Function BindInvoice(ByVal clm_hdr_id_str As String, ByVal sortExpression As String) As System.Collections.Generic.IList(Of GetInv)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daInv As New OracleDataAdapter
        Dim dsInv As New DataSet()
        Dim InvList As New System.Collections.Generic.List(Of GetInv)
        Dim query As String
        Dim l_Inv As New GetInv

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Inv = New GetInv
            l_Inv.ErrMsg = "Session Expired"
            InvList.Add(l_Inv)
            Return InvList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " Period DESC ", sortExpression)

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            query = " SELECT " &
                             " q.* " &
                             " , Sum(InvoiceAmt)  OVER()      InvTotAmt " &
                    " FROM " &
                           " ( SELECT " &
                                    " SUM(charged_amount)                                                                          ChargedAmt " &
                                    " , SUM(repriced_amount)                                                                       RepricedAmt " &
                                    " , SUM(savings_amount)                                                                        SavingsAmt " &
                                    " , TO_CHAR(MIN(chk_date),'MM-dd-yyyy') || ' To ' || TO_CHAR(MAX(chk_date),'MM-dd-yyyy')	   Period " &
                                    " , fee_percentage " &
                                    " , ROUND((SUM(charged_amount) - SUM(repriced_amount)) * fee_percentage / 100, 2)              InvoiceAmt " &
                            " FROM " &
                                    " vw_repr_unbill_txns " &
                            " WHERE " &
                                    " clm_hdr_id IN (" & clm_hdr_id_str & ") " &
                            " GROUP BY " &
                                    " fee_percentage " &
                            " ) q WHERE 1 = 1 " & sortExpression

            cmd = New OracleCommand(query, con)
            daInv.SelectCommand = cmd
            daInv.Fill(dsInv)

            For Each dr As DataRow In dsInv.Tables(0).Rows
                l_Inv = New GetInv
                l_Inv.Period = dr("Period").ToString
                l_Inv.ChargedAmt = String.Format("{0:n2}", dr("ChargedAmt"))
                l_Inv.RepricedAmt = String.Format("{0:n2}", dr("RepricedAmt"))
                l_Inv.SavingsAmt = String.Format("{0:n2}", dr("SavingsAmt"))
                l_Inv.fee_percentage = String.Format("{0:n2}", dr("fee_percentage"))
                l_Inv.InvoiceAmt = String.Format("{0:n2}", dr("InvoiceAmt"))
                l_Inv.InvTotAmt = String.Format("{0:n2}", dr("InvTotAmt"))
                l_Inv.ErrMsg = "SUCCESS"
                InvList.Add(l_Inv)
            Next
        Catch ex As Exception
            l_Inv = New GetInv
            l_Inv.ErrMsg = ex.Message.ToString.Replace("""", " ' ")
            InvList.Add(l_Inv)
        Finally
            dsInv.Clear()
            daInv.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return InvList
    End Function
    Public Class GetInv
        Private _ChargedAmt As String
        Private _RepricedAmt As String
        Private _SavingsAmt As String
        Private _Period As String
        Private _fee_percentage As String
        Private _InvoiceAmt As String
        Private _InvTotAmt As String
        Private _ErrMsg As String
        Public Property ChargedAmt() As String
            Get
                Return Me._ChargedAmt
            End Get
            Set(ByVal value As String)
                If Me._ChargedAmt <> value Then
                    Me._ChargedAmt = value
                End If
            End Set
        End Property
        Public Property RepricedAmt() As String
            Get
                Return Me._RepricedAmt
            End Get
            Set(ByVal value As String)
                If Me._RepricedAmt <> value Then
                    Me._RepricedAmt = value
                End If
            End Set
        End Property
        Public Property SavingsAmt() As String
            Get
                Return Me._SavingsAmt
            End Get
            Set(ByVal value As String)
                If Me._SavingsAmt <> value Then
                    Me._SavingsAmt = value
                End If
            End Set
        End Property
        Public Property Period() As String
            Get
                Return Me._Period
            End Get
            Set(ByVal value As String)
                If Me._Period <> value Then
                    Me._Period = value
                End If
            End Set
        End Property
        Public Property fee_percentage() As String
            Get
                Return Me._fee_percentage
            End Get
            Set(ByVal value As String)
                If Me._fee_percentage <> value Then
                    Me._fee_percentage = value
                End If
            End Set
        End Property
        Public Property InvoiceAmt() As String
            Get
                Return Me._InvoiceAmt
            End Get
            Set(ByVal value As String)
                If Me._InvoiceAmt <> value Then
                    Me._InvoiceAmt = value
                End If
            End Set
        End Property
        Public Property InvTotAmt() As String
            Get
                Return Me._InvTotAmt
            End Get
            Set(ByVal value As String)
                If Me._InvTotAmt <> value Then
                    Me._InvTotAmt = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GenerateInvoice(ByVal grp_id As String, ByVal clm_hdr_id_str As String, ByVal user_id As String, ByVal password As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.Open()
            cmd = New OracleCommand("REPR_INV_PKG.CREATE_REPR_INVOICE", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(grp_id <> "", grp_id, DBNull.Value)
            cmd.Parameters.Add("P_CLM_HDR_ID_STR", OracleType.VarChar, 4000).Value = IIf(clm_hdr_id_str <> "", clm_hdr_id_str, DBNull.Value)
            cmd.Parameters.Add("P_DB_USER_ID", OracleType.VarChar, 128).Value = IIf(user_id <> "", user_id, DBNull.Value)
            cmd.Parameters.Add("P_DB_PASSWORD", OracleType.VarChar, 4000).Value = IIf(password <> "", password, DBNull.Value)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000) ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
