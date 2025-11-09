'=====================================================================================
' Purpose : Repricing Contract Provisions

'   Who                    When                What 
' ----------            -----------           -------
' Sushmitha.S.R.       25-Jun-2018              Initial
' 
'' Swathy N            19-Feb-2019              To add alert message for Error Recipient Email 
''
'' Swathy N            21-Feb-2019              To add alert message for Error Recipient Email 
''
'' Pavithra D          03-Apr-2020              Changed Varchar to Char for database cloud migration
'====================================================================================
Imports System.Data.OracleClient
Imports System.IO
Imports System.Data
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class PM_RepricingContractSetup
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''if session expired redirect to welcome screen
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsRepricingInv.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRepricingContract(ByVal grp_id As String, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of RepricingContract)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daRepricingCont As New OracleDataAdapter
        Dim dsRepricingCont As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim RepricingContractlist As New System.Collections.Generic.List(Of RepricingContract)
        Dim l_RepricingContract As New RepricingContract
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_RepricingContract = New RepricingContract
            l_RepricingContract.ErrMsg = "Session Expired"
            RepricingContractlist.Add(l_RepricingContract)
            Return RepricingContractlist
        End If

        If sortExpression <> "" Then
            l_sortExpression = "ORDER BY " & sortExpression & ",grp_rep_con_id "
        Else
            l_sortExpression = "ORDER BY q.contract_from_date DESC, q.contract_to_date DESC, grp_rep_con_id " & ""
        End If

        For Each expression As GridFilterExpression In filterExpList

            If expression.FieldName = "contract_from_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            If expression.FieldName = "contract_to_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If expression.ColumnUniqueName = "payee_name" Then
                If expression.FieldValue <> "" Then
                    filterExpressionVal = Replace(filterExpressionVal, "payee_name", "UPPER(payee_name)")
                End If
            End If

            If expression.ColumnUniqueName = "payee_address" Then
                If expression.FieldValue <> "" Then
                    filterExpressionVal = Replace(filterExpressionVal, "payee_address", "UPPER(payee_address)")
                End If
            End If

            If expression.ColumnUniqueName = "memo" Then
                If expression.FieldValue <> "" Then
                    filterExpressionVal = Replace(filterExpressionVal, "memo", "UPPER(memo)")
                End If
            End If

            If expression.ColumnUniqueName = "error_recipient_email" Then
                If expression.FieldValue <> "" Then
                    filterExpressionVal = Replace(filterExpressionVal, "error_recipient_email", "UPPER(error_recipient_email)")
                End If
            End If

            If expression.ColumnUniqueName = "invoice_recipient_email" Then
                If expression.FieldValue <> "" Then
                    filterExpressionVal = Replace(filterExpressionVal, "invoice_recipient_email", "UPPER(invoice_recipient_email)")
                End If
            End If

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

            query = " SELECT " &
                                    " q.* " &
                    " FROM ( " &
                                 " SELECT " &
                                     " grp_rep_con_id " &
                                     " , contract_from_date " &
                                     " , contract_to_date " &
                                     " , fee_percentage " &
                                     " , memo " &
                                     " , payee_name " &
                                     " , payee_address " &
                                     " , error_recipient_email " &
                                     " , invoice_recipient_email " &
                                  " FROM " &
                                     "  group_repricing_contracts " &
                                  " WHERE " &
                                     "  grp_id =  " & grp_id &
                " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper &
              l_sortExpression

            cmd = New OracleCommand(query, con)
            daRepricingCont.SelectCommand = cmd
            daRepricingCont.Fill(dsRepricingCont)

            For Each drRepricingCont As DataRow In dsRepricingCont.Tables(0).Rows
                l_RepricingContract = New RepricingContract
                l_RepricingContract.contract_from_date = Format(drRepricingCont("contract_from_date"), "MM-dd-yyyy")
                l_RepricingContract.contract_to_date = Format(drRepricingCont("contract_to_date"), "MM-dd-yyyy")
                l_RepricingContract.grp_rep_con_id = drRepricingCont("grp_rep_con_id").ToString
                l_RepricingContract.fee_percentage = String.Format("{0:n}", drRepricingCont("fee_percentage")).ToString
                l_RepricingContract.memo = drRepricingCont("memo").ToString
                l_RepricingContract.payee_name = drRepricingCont("payee_name").ToString
                l_RepricingContract.payee_address = drRepricingCont("payee_address").ToString
                l_RepricingContract.error_recipient_email = drRepricingCont("error_recipient_email").ToString
                l_RepricingContract.invoice_recipient_email = drRepricingCont("invoice_recipient_email").ToString

                l_RepricingContract.ErrMsg = "SUCCESS"
                RepricingContractlist.Add(l_RepricingContract)
            Next
        Catch ex As Exception
            l_RepricingContract = New RepricingContract
            l_RepricingContract.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RepricingContractlist.Add(l_RepricingContract)
        Finally
            dsRepricingCont.Clear()
            daRepricingCont.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return RepricingContractlist
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function InsRepricingContract(ByVal GrpID As String, ByVal grp_rep_con_id As String, ByVal Contractfromdate As String, ByVal contracttodate As String, ByVal feeperge As String, ByVal payeename As String, ByVal payeeaddress As String, ByVal memo As String, ByVal errorrecipientemail As String, ByVal invoicerecipientemail As String, ByVal mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_RepricingContractID As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        Dim Query As String = ""
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If

        Try
            Query = " DECLARE" &
                    "   l_err_point	  NUMBER := 0 ; " &
                    "   l_con_count	  NUMBER ; " &
                    " BEGIN " &
                    "   IF :P_MODE = 'INSERT' OR :P_MODE = 'UPDATE' THEN " &
                    "          SELECT " &
                    "              COUNT(*) " &
                    "          INTO " &
                    "              l_con_count " &
                    "          FROM " &
                    "              group_repricing_contracts " &
                    "          WHERE " &
                    "                grp_id = " & GrpID &
                    "                AND (:P_MODE = 'INSERT' OR (:P_MODE = 'UPDATE' AND grp_rep_con_id <> :P_GRP_REP_CON_ID))       " & _
                    "                AND " &
                    "                       ( " &
                    "                            (TRUNC (:P_CONTRACT_FROM_DATE ) BETWEEN TRUNC(contract_from_date) AND TRUNC(contract_to_date)) " &
                    "                            OR " &
                    "                           (TRUNC (:P_CONTRACT_TO_DATE ) BETWEEN TRUNC(contract_from_date) AND TRUNC(contract_to_date)) " &
                    "                       ) ; " &
                    "          If l_con_count > 0 THEN " &
                    "                   :P_MESSAGE := 'ACTIVE CONTRACTS EXISTS FOR THE GROUP' ; " &
                    "                    RETURN ; " &
                    "          END IF; " &
                    "   IF :P_MODE ='INSERT' THEN " &
                    "     l_err_point := 1 ; " &
                    "    /* --insert group_repricing_contracts records*/ " &
                    "        INSERT INTO " &
                    "           group_repricing_contracts( " &
                    "              grp_id " &
                    "	           , contract_from_date " &
                    "              , contract_to_date " &
                    "	           , fee_percentage " &
                    "              , payee_name " &
                    "	           , payee_address " &
                    "	           , memo " &
                    "              , error_recipient_email " &
                    "              , invoice_recipient_email " &
                    "      ) " &
                    "      VALUES( " &
                    "	       :P_GRP_ID " &
                    "	       , :P_CONTRACT_FROM_DATE " &
                    "   	   , :P_CONTRACT_TO_DATE " &
                    "	       , :P_FEE_PERCENTAGE " &
                    "	       , :P_PAYEE_NAME " &
                    "	       , :P_PAYEE_ADDRESS " &
                    "	       , :P_MEMO " &
                    "          , :P_ERROR_RECIPIENT_EMAIL " &
                    "          , :P_INVOICE_RECIPIENT_EMAIL" &
                    "     	) " &
                    "        RETURNING " &
                    "           grp_rep_con_id " &
                    "        INTO " &
                    "          :P_GRP_REP_CON_ID ; " &
                    "  ELSE	" &
                    "        l_err_point := 2 ; " &
                    "       /*--update group_repricing_contracts records*/ " &
                    "        UPDATE " &
                    "          group_repricing_contracts " &
                    "        SET " &
                    "          contract_from_date           =:P_CONTRACT_FROM_DATE " &
                    "          , contract_to_date           =:P_CONTRACT_TO_DATE " &
                    "          , fee_percentage	            =:P_FEE_PERCENTAGE " &
                    "          , payee_name		            =:P_PAYEE_NAME " &
                    "          , payee_address	            =:P_PAYEE_ADDRESS " &
                    "          , memo			            =:P_MEMO " &
                    "          , error_recipient_email      =:P_ERROR_RECIPIENT_EMAIL " &
                    "          , invoice_recipient_email    =:P_INVOICE_RECIPIENT_EMAIL " &
                    "        WHERE " &
                    "          grp_rep_con_id =:P_GRP_REP_CON_ID ; " &
                    "    END IF ; " &
                    " ELSIF :P_MODE = 'DELETE' THEN " &
                    "          l_err_point := 3 ; " &
                    "          /*--delete group_repricing_contracts records*/ " &
                    "                  DELETE FROM group_repricing_contracts WHERE grp_rep_con_id = :P_GRP_REP_CON_ID ; " &
                    " END IF ; " &
                    " :P_MESSAGE:='SUCCESS'; " &
                    " EXCEPTION " &
                    "       WHEN OTHERS THEN " &
                    "             :P_MESSAGE :='ERROR '|| l_err_point ||' IN MANAGE GROUP_REPRICING_CONTRACTS - '|| SQLERRM ; " &
                    "              ROLLBACK ; " &
                    " END ; "

            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            l_RepricingContractID = New OracleParameter("P_GRP_REP_CON_ID", OracleType.Number, 10)
            l_RepricingContractID.Direction = ParameterDirection.InputOutput
            If grp_rep_con_id = "" Then
                l_RepricingContractID.Value = DBNull.Value
            Else
                l_RepricingContractID.Value = grp_rep_con_id
            End If
            cmd.Parameters.Add(l_RepricingContractID)

            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = GrpID
            cmd.Parameters.Add("P_CONTRACT_FROM_DATE", OracleType.DateTime).Value = IIf(Contractfromdate <> "", Contractfromdate, DBNull.Value)
            cmd.Parameters.Add("P_CONTRACT_TO_DATE", OracleType.DateTime).Value = IIf(contracttodate <> "", contracttodate, DBNull.Value)
            cmd.Parameters.Add("P_FEE_PERCENTAGE", OracleType.Number).Value = IIf(feeperge <> "", feeperge, DBNull.Value)
            cmd.Parameters.Add("P_PAYEE_NAME", OracleType.VarChar, 255).Value = payeename
            cmd.Parameters.Add("P_PAYEE_ADDRESS", OracleType.VarChar, 4000).Value = payeeaddress
            cmd.Parameters.Add("P_MEMO", OracleType.VarChar, 4000).Value = memo
            cmd.Parameters.Add("P_ERROR_RECIPIENT_EMAIL", OracleType.Clob).Value = IIf(errorrecipientemail <> "", errorrecipientemail, DBNull.Value)
            cmd.Parameters.Add("P_INVOICE_RECIPIENT_EMAIL", OracleType.Clob).Value = IIf(invoicerecipientemail <> "", invoicerecipientemail, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "Error|" + ErrMsg.Value.ToString
            Else
                If mode <> "DELETE" Then
                    result = result + "|" + l_RepricingContractID.Value.ToString
                End If
            End If

        Catch ex As Exception
            result = "Error|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result
    End Function

    Public Class RepricingContract
        Private _contract_from_date As String
        Private _contract_to_date As String
        Private _grp_rep_con_id As String
        Private _fee_percentage As String
        Private _memo As String
        Private _payee_name As String
        Private _payee_address As String
        Private _error_recipient_email As String
        Private _invoice_recipient_email As String
        Private _errMsg As String
        Public Property contract_from_date() As String
            Get
                Return Me._contract_from_date
            End Get
            Set(ByVal value As String)
                If Me._contract_from_date <> value Then
                    Me._contract_from_date = value
                End If
            End Set
        End Property
        Public Property contract_to_date() As String
            Get
                Return Me._contract_to_date
            End Get
            Set(ByVal value As String)
                If Me._contract_to_date <> value Then
                    Me._contract_to_date = value
                End If
            End Set
        End Property
        Public Property grp_rep_con_id() As String
            Get
                Return Me._grp_rep_con_id
            End Get
            Set(ByVal value As String)
                If Me._grp_rep_con_id <> value Then
                    Me._grp_rep_con_id = value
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
        Public Property payee_name() As String
            Get
                Return Me._payee_name
            End Get
            Set(ByVal value As String)
                If Me._payee_name <> value Then
                    Me._payee_name = value
                End If
            End Set
        End Property
        Public Property payee_address() As String
            Get
                Return Me._payee_address
            End Get
            Set(ByVal value As String)
                If Me._payee_address <> value Then
                    Me._payee_address = value
                End If
            End Set
        End Property
        Public Property error_recipient_email() As String
            Get
                Return Me._error_recipient_email
            End Get
            Set(ByVal value As String)
                If Me._error_recipient_email <> value Then
                    Me._error_recipient_email = value
                End If
            End Set
        End Property
        Public Property invoice_recipient_email() As String
            Get
                Return Me._invoice_recipient_email
            End Get
            Set(ByVal value As String)
                If Me._invoice_recipient_email <> value Then
                    Me._invoice_recipient_email = value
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

    'Added by Sushmitha on 25-Jun-2018-End
End Class



