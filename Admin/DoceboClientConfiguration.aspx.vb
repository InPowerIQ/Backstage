' Purpose : Docebo Client Configuration
''===================================================================
'    Who              When           What
''  ------           -------        ----------------------
''  Pavithra K       16-Sep-2021      Initial 
'', premalatha
''-------------------------------------------------------------------
Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI

Partial Class DoceboClientConfiguration
    Inherits System.Web.UI.Page
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        If Not Page.IsPostBack Then
            Dim doceboClientConfig = GetDoceboClientConfig()
            If doceboClientConfig <> "" Then
                hfClientID.Value = doceboClientConfig.Split("|")(0)
                rtbClientId.Text = doceboClientConfig.Split("|")(1)
                rtbUserName.Text = doceboClientConfig.Split("|")(2)
                hfAdminPassword.Value = doceboClientConfig.Split("|")(3)
                rtbDomainName.Text = doceboClientConfig.Split("|")(4)
                rtbPowUserProfileCode.Text = doceboClientConfig.Split("|")(5)
                rtbEmpUserProfileCode.Text = doceboClientConfig.Split("|")(6)
            End If
        End If
    End Sub
    Private Shared Function GetDoceboClientConfig() As String
        Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim Query As String = ""
        Dim result As String = ""
        Dim dr As OracleDataReader
        Try
            Query = " SELECT " &
                        " doc_cli_con_id " &
                        " , doc_client_id " &
                        " , doc_admin_username " &
                        " , portal_pkg.decrypt_pwd(doc_admin_password) doc_admin_password " &
                        " , domain_name " &
                        " , power_user_profile_code " &
                        " , emp_user_profile_code " &
                    " FROM docebo_client_config  "

            con.Open()
            cmd = New OracleCommand(Query, con)
            dr = cmd.ExecuteReader()
            If dr.HasRows Then
                dr.Read()
                result = dr("doc_cli_con_id").ToString + "|" + dr("doc_client_id").ToString + "|" + dr("doc_admin_username").ToString + "|" + dr("doc_admin_password") + "|" + dr("domain_name") + "|" + dr("power_user_profile_code") + "|" + dr("emp_user_profile_code").ToString
                dr.Close()
            End If
            dr.Dispose()
        Catch ex As Exception
            result = "ERROR|" & ex.Message.Replace("""", "'")
                Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAPIUrl(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of DoceboAPIUrl)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query, filterExpressionVal As String
        Dim l_DoceboAPIUrl As DoceboAPIUrl
        Dim DoceboAPIUrlList As New System.Collections.Generic.List(Of DoceboAPIUrl)
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim whereCondition As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_DoceboAPIUrl = New DoceboAPIUrl
            l_DoceboAPIUrl.ErrMsg = "Session Expired"
            DoceboAPIUrlList.Add(l_DoceboAPIUrl)
            Return DoceboAPIUrlList
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpList
            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = " WHERE 1=1 " & l_filterExpression
        Else
            l_filterExpression = ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, " api_url_type ", sortExpressions)
        Try
            query = "SELECT * FROM ( " &
                            " SELECT " &
                                " q.* " &
                                " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                            "FROM ( " &
                                " SELECT " &
                                    " doc_api_url_id " &
                                    " ,api_url " &
                                    " ,api_url_type " &
                                    " ,api_url_req_method " &
                                    " ,api_url_has_params " &
                                " FROM " &
                                    " docebo_api_urls " &
                        " ) q " & l_filterExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_DoceboAPIUrl = New DoceboAPIUrl
                l_DoceboAPIUrl.api_url_type = dr("api_url_type").ToString
                l_DoceboAPIUrl.api_url = dr("api_url").ToString
                l_DoceboAPIUrl.api_url_req_method = dr("api_url_req_method").ToString
                l_DoceboAPIUrl.doc_api_url_id = dr("doc_api_url_id").ToString
                l_DoceboAPIUrl.api_url_has_params = (dr("api_url_has_params").ToString = "Y")
                l_DoceboAPIUrl.RowCount = dr("rows_count").ToString
                l_DoceboAPIUrl.ErrMsg = "SUCCESS"
                DoceboAPIUrlList.Add(l_DoceboAPIUrl)
            Next

        Catch ex As Exception
            l_DoceboAPIUrl = New DoceboAPIUrl
            l_DoceboAPIUrl.ErrMsg = ex.Message.ToString.Replace("""", "'")
            DoceboAPIUrlList.Add(l_DoceboAPIUrl)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return DoceboAPIUrlList

    End Function
    Public Class DoceboAPIUrl
        Private _api_url_type As String
        Private _api_url As String
        Private _api_url_req_method As String
        Private _doc_api_url_id As String
        Private _api_url_has_params As Boolean
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property api_url_type() As String
            Get
                Return Me._api_url_type
            End Get
            Set(ByVal value As String)
                If Me._api_url_type <> value Then
                    Me._api_url_type = value
                End If
            End Set
        End Property
        Public Property api_url_req_method() As String
            Get
                Return Me._api_url_req_method
            End Get
            Set(ByVal value As String)
                If Me._api_url_req_method <> value Then
                    Me._api_url_req_method = value
                End If
            End Set
        End Property

        Public Property api_url() As String
            Get
                Return Me._api_url
            End Get
            Set(ByVal value As String)
                If Me._api_url <> value Then
                    Me._api_url = value
                End If
            End Set
        End Property
        Public Property api_url_has_params() As Boolean
            Get
                Return Me._api_url_has_params
            End Get
            Set(ByVal value As Boolean)
                If Me._api_url_has_params <> value Then
                    Me._api_url_has_params = value
                End If
            End Set
        End Property
        Public Property doc_api_url_id() As String
            Get
                Return Me._doc_api_url_id
            End Get
            Set(ByVal value As String)
                If Me._doc_api_url_id <> value Then
                    Me._doc_api_url_id = value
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
    Public Shared Function ManageClientConfig(ByVal rtbClientId As String, ByVal rtbUserName As String, ByVal rtbPassword As String, ByVal rtbDomainName As String, ByVal rtbPowUserProfileCode As String, ByVal rtbEmpUserProfileCode As String, ByVal mode As String, ByVal docClientConID As String) As String
        Dim errMsg, clientId, doc_cli_con_id As New OracleParameter
        Dim query As String = ""
        Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim retVal As String = "SUCCESS"
        Try
            con.Open()
            cmd = New OracleCommand("docebo_pkg.docebo_config_client", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CLIENT_ID", OracleType.VarChar, 255).Value = rtbClientId
            cmd.Parameters.Add("P_DOC_ADMIN_USERNAME", OracleType.VarChar, 40).Value = rtbUserName
            cmd.Parameters.Add("P_DOC_ADMIN_PASSWORD", OracleType.VarChar, 40).Value = rtbPassword
            cmd.Parameters.Add("P_DOMAIN_NAME", OracleType.VarChar, 60).Value = rtbDomainName
            cmd.Parameters.Add("P_POWER_USER_PROFILE_CODE", OracleType.VarChar, 20).Value = rtbPowUserProfileCode
            cmd.Parameters.Add("P_EMP_USER_PROFILE_CODE", OracleType.VarChar, 20).Value = rtbEmpUserProfileCode
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            doc_cli_con_id = New OracleParameter("P_DOC_CLI_CON_ID", OracleType.Number, 10)
            doc_cli_con_id.Direction = ParameterDirection.InputOutput
            doc_cli_con_id.Value = IIf(docClientConID <> "", docClientConID, DBNull.Value)
            cmd.Parameters.Add(doc_cli_con_id)

            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()

            If errMsg.Value.ToString.Trim = "SUCCESS" Then
                retVal = "SUCCESS|" + doc_cli_con_id.Value.ToString
            Else
                retVal = "ERROR|" + errMsg.Value.ToString
            End If
        Catch ex As Exception
            retVal = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageDoceboAPIUrl(ByVal mode As String, ByVal docebodoceboAPIUrl As String, ByVal doceboAPIType As String, ByVal docAPIUrlReqMethod As String, ByVal hasParamsFlg As String, ByVal docAPIUrlId As String) As String

        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"
        Dim doc_api_url_id, ErrMsg As New OracleParameter
        Dim query As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()
        Try
            cmd = New OracleCommand("docebo_pkg.docebo_add_api_url", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_API_URL", OracleType.VarChar, 4000).Value = docebodoceboAPIUrl
            cmd.Parameters.Add("P_API_URL_TYPE", OracleType.VarChar, 40).Value = doceboAPIType
            cmd.Parameters.Add("P_API_URL_REQ_METHOD", OracleType.VarChar, 40).Value = docAPIUrlReqMethod
            cmd.Parameters.Add("P_API_URL_HAS_PARAMS", OracleType.VarChar, 1).Value = hasParamsFlg
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode


            doc_api_url_id = New OracleParameter("P_DOC_API_URL_ID", OracleType.Number, 10)
            doc_api_url_id.Direction = ParameterDirection.InputOutput
            doc_api_url_id.Value = IIf(docAPIUrlId <> "", docAPIUrlId, DBNull.Value)
            cmd.Parameters.Add(doc_api_url_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS|" + doc_api_url_id.Value.ToString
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
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

