'========================================================================
' Purpose : Customer Service Priorities
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
'' Malathy          9-APR-15        Initial 
''   
'' Malathy          21-Jul-16       Client Conversion
''
'' Dhamu,           05-Aug-2016     Added rownum < 2 in subQuery to avoid Singe-row subquery retruns more than one row issue
'' Malathy

'' M.Ushanandhini   07-Feb-2016     Implemented BatchEdit 
''
'' M.Ushanandhini   07-April-2017   Add ECS_CLAIM_SUPERVISOR Role in Query(GetCustServPriority)
''
'' V.Kasi Priyanka  31-Dec-2019     Made Changes for Member ID
''
'' Sahimeenal K     26-Mar-2020     To change the datatype of oracleParameter VarChar to Char
''
'' Meena B          29-Sep-2020     To set the cs Rep comment while saving and refresh the grid
''=======================================================================
Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Claims_CustomerServicePriorities
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim l_CstCallID As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
        If Not Page.IsPostBack Then
            Dim rwCustHist As RadWindow = TryCast(ucHistory.FindControl("rwCustHistroy"), RadWindow)
            rwCustHist.Title = "Customer Service Call History"
            Dim rgCustHistroy As RadGrid = TryCast(rwCustHist.Controls(0).FindControl("rgCustHistroy"), RadGrid)
            rgCustHistroy.MasterTableView.GetColumn("CSRep").Visible = False
            rgCustHistroy.MasterTableView.GetColumn("Time").HeaderText = "Timestamp"
            rgCustHistroy.MasterTableView.GetColumn("CstStatus").HeaderText = "Status"
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCustServPriority(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal SortBy As String, ByVal sortExpressions As String, ByVal pShowAllFlag As String, ByVal pShowResolvedFlag As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CustServ)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daCustServ As New OracleDataAdapter
        Dim dsCustServ As New DataSet()
        Dim l_sortExpressions As String
        Dim CustServList As New System.Collections.Generic.List(Of CustServ)
        Dim fromRecNo, toRecNo As Integer
        Dim l_CustServ As New CustServ
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CustServ = New CustServ
            l_CustServ.ErrMsg = "Session Expired"
            CustServList.Add(l_CustServ)
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & " ,cst_call_id "
        Else
            l_sortExpressions = " ORDER BY " & SortBy & ",cst_call_id"
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExplist
            If expression.FieldName = "resolved_date" Or expression.FieldName = "call_time" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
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
        If l_filterExpression <> "" Then
            l_filterExpression = l_filterExpression.Replace("call_time", "TRUNC(call_time)")
        End If

        Try
            con.Open()
            query = " SELECT * FROM ( " &
                                                        " SELECT " &
                                                                        " q.* " &
                                                                        " , Count(*) OVER() CustServCnt" &
                                                                         " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                         " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                        " FROM ( " &
                                                                " SELECT " &
                                                                          " grp.grp_num " &
                                                                          " , csc.cst_call_id " &
                                                                          " , csc.last_update_date " &
                                                                          " , csc.resolv_org_usr_id " &
                                                                          " , csct.cst_call_typ_code " &
                                                                          " , csc.cs_rep_comment " &
                                                                          " , rv_ou.username        Resolver " &
                                                                          " , csc.resolver_comment " &
                                                                          " , csc.cst_status " &
                                                                          " , TRUNC(csc.resolved_date)  resolved_date " &
                                                                          " , csc.call_time " &
                                                                          " , cs_ou.username " &
                                                                          " , ch.claim_ref " &
                                                                          " , pat_pty.fid_ssn " &
                                                                          " , pat_pty.name " &
                                                                          " , pat_pty.first_name " &
                                                                          " , (SELECT " &
                                                                                   " pft.pln_fnd_typ_code " &
                                                                          " FROM " &
                                                                                   " plans                     pln " &
                                                                                   " JOIN plan_funding_types pft      ON (pln.pln_fnd_id = pft.pln_fnd_id) " &
                                                                          " WHERE " &
                                                                                   " pln.grp_id = ch.grp_id " &
                                                                                   " AND pln.pln_typ_id = ch.pln_typ_id " &
                                                                                   " AND ch.dos_from BETWEEN pln.effective_date AND pln.termination_date " &
                                                                                   " AND rownum < 2 " &
                                                                          " )        pln_fnd_typ_code " &
                                                                          " , pat_pty.member_id " &
                                                                " FROM " &
                                                                          " customer_service_calls              csc " &
                                                                          " JOIN cust_service_call_types              csct    ON (csct.cst_call_typ_id = csc.cst_call_typ_id) " &
                                                                          " JOIN organization_users           cs_ou ON (cs_ou.org_usr_id = csc.cs_org_usr_id) " &
                                                                          " LEFT JOIN organization_users   rv_ou ON (rv_ou.org_usr_id = csc.resolv_org_usr_id) " &
                                                                          " LEFT JOIN claim_hdrs              ch      ON (ch.clm_hdr_id = csc.clm_hdr_id) " &
                                                                          " LEFT JOIN groups                     grp     ON (grp.grp_id = ch.grp_id) " &
                                                                          " LEFT JOIN parties                    emp_pty       ON (emp_pty.pty_id = csc.emp_pty_id) " &
                                                                          " LEFT JOIN parties                    pat_pty        ON (pat_pty.pty_id = csc.patient_pty_id) " &
                                                                " WHERE " &
                                                                            " csc.needs_resolution_flag = 'Y' " &
                                                                             " AND csc.cs_type = 'MEMBER' " &
                                                                             " AND " &
                                                                             " ( " &
                                                                                       " ( " &
                                                                                                 " :P_SHOW_ALL_FLAG   = 'Y' " &
                                                                                       " AND " &
                                                                                            " ( " &
                                                                                                 " (SELECT count (*) FROM user_role_privs WHERE username = USER AND granted_role IN ('ECS_SUPER_USER', 'ECS_CLAIM_ADMIN','ECS_CLAIM_SUPERVISOR')) > 0 " &
                                                                                             " OR " &
                                                                                                " ( " &
                                                                                                    " (SELECT count (*) FROM user_role_privs WHERE username = USER AND granted_role IN ('ECS_SUPER_USER', 'ECS_CLAIM_ADMIN','ECS_CLAIM_SUPERVISOR')) = 0 " &
                                                                                            " AND " &
                                                                                                    " csc.resolv_org_usr_id = :P_ORG_USR_ID " &
                                                                                                  " ) " &
                                                                                            " ) " &
                                                                                       " ) " &
                                                                              " OR " &
                                                                                       " ( " &
                                                                                                 " :P_SHOW_ALL_FLAG   = 'N' " &
                                                                                      " AND " &
                                                                                                " csc.resolv_org_usr_id = :P_ORG_USR_ID " &
                                                                                      " ) " &
                                                                             " ) " &
                                                                             " AND " &
                                                                             " ( " &
                                                                                      " ( " &
                                                                                                " :P_SHOW_RESOLVED_FLAG = 'N' " &
                                                                                      " AND " &
                                                                                                " csc.cst_status = 'INITIATED' " &
                                                                                      " ) " &
                                                                              " OR " &
                                                                                      " :P_SHOW_RESOLVED_FLAG = 'Y' " &
                                                                             " ) " &
                                                            " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_SHOW_ALL_FLAG", OracleType.VarChar).Value = pShowAllFlag
            cmd.Parameters.Add("P_SHOW_RESOLVED_FLAG", OracleType.VarChar).Value = pShowResolvedFlag
            cmd.Parameters.Add("P_ORG_USR_ID", OracleType.VarChar, 20).Value = HttpContext.Current.Session("org_usr_id")
            daCustServ.SelectCommand = cmd
            daCustServ.Fill(dsCustServ)

            For Each drFlxcon As DataRow In dsCustServ.Tables(0).Rows
                l_CustServ = New CustServ
                If drFlxcon("grp_num") Is DBNull.Value Then
                    l_CustServ.grp_num = " "
                Else
                    l_CustServ.grp_num = drFlxcon("grp_num").ToString
                End If
                l_CustServ.cst_call_id = drFlxcon("cst_call_id").ToString
                l_CustServ.resolv_org_usr_id = drFlxcon("resolv_org_usr_id").ToString
                l_CustServ.cst_call_typ_code = drFlxcon("cst_call_typ_code").ToString
                l_CustServ.cs_rep_comment = drFlxcon("cs_rep_comment").ToString
                If drFlxcon("Resolver") Is DBNull.Value Then
                    l_CustServ.Resolver = " "
                Else
                    l_CustServ.Resolver = drFlxcon("Resolver").ToString
                End If
                l_CustServ.cst_status = drFlxcon("cst_status").ToString
                If drFlxcon("resolved_date").ToString <> "" Then
                    l_CustServ.resolved_date = Format(drFlxcon("resolved_date"), "MM-dd-yyyy")
                Else
                    l_CustServ.resolved_date = ""
                End If
                If drFlxcon("call_time").ToString <> "" Then
                    l_CustServ.call_time = Format(drFlxcon("call_time"), "MM-dd-yyyy hh:mm:ss tt")
                End If
                l_CustServ.username = drFlxcon("username").ToString
                If drFlxcon("resolver_comment") Is DBNull.Value Then
                    l_CustServ.resolver_comment = ""
                Else
                    l_CustServ.resolver_comment = drFlxcon("resolver_comment").ToString
                End If
                If drFlxcon("claim_ref") Is DBNull.Value Then
                    l_CustServ.claim_ref = " "
                Else
                    l_CustServ.claim_ref = drFlxcon("claim_ref").ToString
                End If
                l_CustServ.fid_ssn = drFlxcon("fid_ssn").ToString
                l_CustServ.name = drFlxcon("name").ToString
                l_CustServ.first_name = drFlxcon("first_name").ToString
                l_CustServ.RowCount = drFlxcon("CustServCnt").ToString
                If drFlxcon("pln_fnd_typ_code") Is DBNull.Value Then
                    l_CustServ.pln_fnd_typ_code = " "
                Else
                    l_CustServ.pln_fnd_typ_code = drFlxcon("pln_fnd_typ_code").ToString
                End If
                If drFlxcon("member_id") Is DBNull.Value Then
                    l_CustServ.member_id = " "
                Else
                    l_CustServ.member_id = drFlxcon("member_id").ToString
                End If
                l_CustServ.ErrMsg = "SUCCESS"
                CustServList.Add(l_CustServ)
            Next
        Catch ex As Exception
            l_CustServ = New CustServ
            l_CustServ.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CustServList.Add(l_CustServ)
        Finally
            dsCustServ.Clear()
            daCustServ.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CustServList
    End Function

    Public Class CustServ
        Private _grp_num As String
        Private _cst_call_id As String
        Private _resolv_org_usr_id As String
        Private _cst_call_typ_code As String
        Private _cs_rep_comment As String
        Private _Resolver As String
        Private _resolver_comment As String
        Private _cst_status As String
        Private _resolved_date As String
        Private _call_time As String
        Private _username As String
        Private _claim_ref As String
        Private _fid_ssn As String
        Private _name As String
        Private _first_name As String
        Private _pln_fnd_typ_code As String
        Private _member_id As String
        Private _RowCount As Integer
        Private _errMsg As String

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

        Public Property cst_call_id() As String
            Get
                Return Me._cst_call_id
            End Get
            Set(ByVal value As String)
                If Me._cst_call_id <> value Then
                    Me._cst_call_id = value
                End If
            End Set
        End Property

        Public Property resolv_org_usr_id() As String
            Get
                Return Me._resolv_org_usr_id
            End Get
            Set(ByVal value As String)
                If Me._resolv_org_usr_id <> value Then
                    Me._resolv_org_usr_id = value
                End If
            End Set
        End Property

        Public Property cst_call_typ_code() As String
            Get
                Return Me._cst_call_typ_code
            End Get
            Set(ByVal value As String)
                If Me._cst_call_typ_code <> value Then
                    Me._cst_call_typ_code = value
                End If
            End Set
        End Property

        Public Property cs_rep_comment() As String
            Get
                Return Me._cs_rep_comment
            End Get
            Set(ByVal value As String)
                If Me._cs_rep_comment <> value Then
                    Me._cs_rep_comment = value
                End If
            End Set
        End Property

        Public Property Resolver() As String
            Get
                Return Me._Resolver
            End Get
            Set(ByVal value As String)
                If Me._Resolver <> value Then
                    Me._Resolver = value
                End If
            End Set
        End Property

        Public Property resolver_comment() As String
            Get
                Return Me._resolver_comment
            End Get
            Set(ByVal value As String)
                If Me._resolver_comment <> value Then
                    Me._resolver_comment = value
                End If
            End Set
        End Property

        Public Property cst_status() As String
            Get
                Return Me._cst_status
            End Get
            Set(ByVal value As String)
                If Me._cst_status <> value Then
                    Me._cst_status = value
                End If
            End Set
        End Property

        Public Property resolved_date() As String
            Get
                Return Me._resolved_date
            End Get
            Set(ByVal value As String)
                If Me._resolved_date <> value Then
                    Me._resolved_date = value
                End If
            End Set
        End Property

        Public Property call_time() As String
            Get
                Return Me._call_time
            End Get
            Set(ByVal value As String)
                If Me._call_time <> value Then
                    Me._call_time = value
                End If
            End Set
        End Property

        Public Property username() As String
            Get
                Return Me._username
            End Get
            Set(ByVal value As String)
                If Me._username <> value Then
                    Me._username = value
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

        Public Property pln_fnd_typ_code() As String
            Get
                Return Me._pln_fnd_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pln_fnd_typ_code <> value Then
                    Me._pln_fnd_typ_code = value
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
    Public Shared Function GetResolver(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"

            query = " SELECT  " & _
                         " ou.org_usr_id " & _
                         " , ou.username " & _
                         " , ou.last_name " & _
                         " , ou.first_name " & _
                    " FROM " & _
                          " organization_users ou   " & _
                    "  WHERE " & _
                         " NVL(termination_date, TRUNC(sysdate)) >= TRUNC(sysdate) " & _
                         " AND ou.USERNAME LIKE '" & matchStr & "'" & _
                    " ORDER BY  " & _
                         " ou.username "

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daTyp As New OracleDataAdapter(cmd)
            Dim dtTyp As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daTyp.Fill(dtTyp)
                For Each dtRow As DataRow In dtTyp.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("org_usr_id").ToString()
                    itemData.Text = dtRow("username").ToString()
                    itemData.Attributes("last_name") = dtRow("last_name").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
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
                dtTyp.Dispose()
                daTyp.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData

    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-26-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageCustServ(ByVal Cus_serv_pri_XML As String) As String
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
            Dim query As String = " DECLARE" & _
                                            " l_clob               CLOB ; " & _
                                    " BEGIN " & _
                                            "   DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ; " & _
                                            "   l_clob := :P_CUST_SERV_CALLS_XML ; " & _
                                    " FOR csc_rec IN " & _
                                                     " ( " & _
                                             " SELECT " & _
                                                      " TRIM(EXTRACTVALUE(VALUE(X), '/csc_rec/cst_call_id'))      	                                    cst_call_id " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X), '/csc_rec/cst_status'))                                     	    cst_status " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X), '/csc_rec/resolv_org_usr_id'))                                	resolv_org_usr_id " & _
                                                      " , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X), '/csc_rec/resolver_comment')))		resolver_comment " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X), '/csc_rec/p_mode'))                               	        	op_mode " & _
                                             " FROM " & _
                                                    " TABLE ( XMLSEQUENCE ( XMLTYPE (l_clob). extract ('/cust_serv_calls/csc_rec')))  X " & _
                                                     " ) " & _
                                     " LOOP " & _
                                      " IF csc_rec.op_mode = 'UPDATE' THEN " & _
                                         " UPDATE " & _
                                                 " customer_service_calls " & _
                                            " SET " & _
                                                        " resolver_comment = csc_rec.resolver_comment " & _
                                                        " , cst_status = csc_rec.cst_status " & _
                                                        " , resolv_org_usr_id = csc_rec.resolv_org_usr_id " & _
                                                         "  , RESOLVED_DATE = CASE " & _
                                                                            " WHEN csc_rec.cst_status='RESOLVED' AND csc_rec.resolver_comment IS NOT NULL AND RESOLVED_DATE IS NULL THEN " & _
                                                                                    " SYSDATE " & _
                                                                            " ELSE " & _
                                                                                    " NULL " & _
                                                                        " END " & _
                                          " WHERE " & _
                                                     " cst_call_id = csc_rec.cst_call_id ; " & _
                                        " END IF ; " & _
                                      " END LOOP ; " & _
                                     " :P_MESSAGE := 'SUCCESS' ; " & _
                                " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                        " :P_MESSAGE := 'ERROR IN UPDATING CUSTOMER_SERVICE_CALLS -'|| SQLERRM ; " & _
                                        " ROLLBACK ; " & _
                                " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CUST_SERV_CALLS_XML", OracleType.Clob).Value = Cus_serv_pri_XML
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value
            End If

        Catch ex As Exception
            Return ex.InnerException.Message.ToString.Replace("""", "'")

        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod()> _
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.DoesNotContain
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.StartsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EndsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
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
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.IsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                    Exit Select
                End If
        End Select
        Return New String(filterExpressionVal)
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
