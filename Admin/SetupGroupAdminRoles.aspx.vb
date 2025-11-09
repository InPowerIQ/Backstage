''   Who                    When                What  
'' ----------            -----------           -------
''
'' Manoj Britto A,      02-April-2024            Initial
'' Nivetha P
''
'' Nivetha P            04-April-2024           Made changes for window title
''=======================================================================

Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports System.Linq
Imports System.Web.Services
Imports Telerik.Web.UI
Partial Class Admin_SetupGroupAdminRoles
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim drGrpAdmRole As OracleDataReader
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If Session("username") Is Nothing Then

            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGrpAdminRoles(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExp As String, ByVal filterExpList As List(Of GridFilterExpression), ByVal GrpId As String) As System.Collections.Generic.IList(Of GroupAdminRoles)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdGrpAdmRole As New OracleCommand
        Dim daGrpAdmRole As New OracleDataAdapter
        Dim dsGrpAdmRole As New DataSet()
        Dim GrpGrpAdmRole As New System.Collections.Generic.List(Of GroupAdminRoles)
        Dim query As String = String.Empty
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            Dim l_GrpAdmRole As New GroupAdminRoles
            l_GrpAdmRole.ErrMsg = "Session Expired"
            GrpGrpAdmRole.Add(l_GrpAdmRole)
            Return GrpGrpAdmRole
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, "role_code", sortExp)

        For Each expression As GridFilterExpression In filterExpList
            FilterExprVal = wsBackStage.GetFilterExpression(expression)
            If FilterExprVal <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + FilterExprVal.ToUpper
            End If
        Next

        If l_FilterExpresn <> "" Then
            l_FilterExpresn = " WHERE 1=1 " & l_FilterExpresn
        Else
            l_FilterExpresn = ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        If GrpId <> "" Then
            query = " SELECT * FROM (                                                                                   " &
                                    " SELECT                                                                            " &
                                        " q.*                                                                           " &
                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum                                  " &
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                              " &
                                    " FROM (                                                                            " &
                                                    " SELECT															" &
                                                    " 	gar.grp_adm_role_id 		        grp_adm_role_id  			" &
                                                    "	, gar.grp_id		                grp_id						" &
                                                    "	, gar.role_code	                    role_code                   " &
                                                    "	, gar.role_name    	                role_name					" &
                                                    "	, gar.port_role_id	                port_role_id    			" &
                                                     "	, gar.active_flag 	                active_flag    	            " &
                                                    " FROM																" &
                                                    " 	group_admin_roles 		    gar 								" &
                                                    " WHERE																" &
                                                    " 	gar.grp_id = :P_GRP_ID											" &
                                                    " ORDER BY															" &
                                                    "	role_name 												        " &
                                                                    " ) q " & l_FilterExpresn.ToUpper &
                  " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo



            Try
                cmdGrpAdmRole = New OracleCommand(query, con)
                cmdGrpAdmRole.Parameters.Add("P_GRP_ID", OracleType.Number).Value = GrpId
                daGrpAdmRole.SelectCommand = cmdGrpAdmRole
                daGrpAdmRole.Fill(dsGrpAdmRole)
                If dsGrpAdmRole.Tables(0).Rows.Count > 0 Then
                    For Each drGrpAdmRole As DataRow In dsGrpAdmRole.Tables(0).Rows
                        Dim l_GrpAdmRole As New GroupAdminRoles
                        l_GrpAdmRole = New GroupAdminRoles
                        l_GrpAdmRole.grp_adm_role_id = drGrpAdmRole("grp_adm_role_id")
                        l_GrpAdmRole.grp_id = drGrpAdmRole("grp_id")
                        l_GrpAdmRole.role_code = drGrpAdmRole("role_code").ToString
                        l_GrpAdmRole.role_name = drGrpAdmRole("role_name").ToString
                        l_GrpAdmRole.port_role_id = drGrpAdmRole("port_role_id").ToString
                        l_GrpAdmRole.active_flag = drGrpAdmRole("active_flag").ToString
                        l_GrpAdmRole.ErrMsg = "SUCCESS"
                        l_GrpAdmRole.RowsCount = drGrpAdmRole("rows_count").ToString
                        GrpGrpAdmRole.Add(l_GrpAdmRole)
                    Next
                Else
                    Dim l_GrpAdmRole As New GroupAdminRoles
                    l_GrpAdmRole.ErrMsg = "NORECORD"
                    GrpGrpAdmRole.Add(l_GrpAdmRole)
                End If

            Catch ex As Exception
                Dim l_GrpAdmRole As New GroupAdminRoles
                l_GrpAdmRole.ErrMsg = ex.Message.ToString
                GrpGrpAdmRole.Add(l_GrpAdmRole)
            Finally
                dsGrpAdmRole.Clear()
                daGrpAdmRole.Dispose()
                cmdGrpAdmRole.Dispose()
                con.Close()
            End Try
        End If

        Return GrpGrpAdmRole
    End Function
    Public Class GroupAdminRoles
        Private _grp_adm_role_id As Int32
        Private _grp_id As String
        Private _role_code As String
        Private _role_name As String
        Private _port_role_id As String
        Private _active_flag As String
        Private _rows_count As String
        Private _errrmsg As String

        Public Property RowsCount() As Int32
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As Int32)
                If Me._rows_count <> value Then
                    Me._rows_count = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errrmsg
            End Get
            Set(ByVal value As String)
                If Me._errrmsg <> value Then
                    Me._errrmsg = value
                End If
            End Set
        End Property

        Public Property grp_adm_role_id() As Int32
            Get
                Return Me._grp_adm_role_id
            End Get
            Set(ByVal value As Int32)
                If Me._grp_adm_role_id <> value Then
                    Me._grp_adm_role_id = value
                End If
            End Set
        End Property

        Public Property grp_id() As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property role_code() As String
            Get
                Return Me._role_code
            End Get
            Set(ByVal value As String)
                If Me._role_code <> value Then
                    Me._role_code = value
                End If
            End Set
        End Property

        Public Property role_name() As String
            Get
                Return Me._role_name
            End Get
            Set(ByVal value As String)
                If Me._role_name <> value Then
                    Me._role_name = value
                End If
            End Set
        End Property
        Public Property port_role_id() As String
            Get
                Return Me._port_role_id
            End Get
            Set(ByVal value As String)
                If Me._port_role_id <> value Then
                    Me._port_role_id = value
                End If
            End Set
        End Property
        Public Property active_flag() As String
            Get
                Return Me._active_flag
            End Get
            Set(ByVal value As String)
                If Me._active_flag <> value Then
                    Me._active_flag = value
                End If
            End Set
        End Property
    End Class


    <WebMethod(EnableSession:=True)>
    Public Shared Function MngGrpAdminRoles(ByVal mode As String, ByVal rtbRoleCode As String, ByVal rtbRoleName As String, ByVal cbActiveFlag As String, ByVal grpid As String, ByVal grpadminroleid As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = ""
        Dim grp_adm_role_id, ErrMsg As New OracleParameter
        Dim query As String
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If
        query = " BEGIN " &
                    " IF :P_MODE = 'INSERT' THEN " &
                        " INSERT INTO " &
                            " group_admin_roles ( " &
                                " grp_id " &
                                " , role_code " &
                                " , role_name " &
                                " , port_role_id " &
                                " , active_flag " &
                            " ) " &
                        " VALUES ( " &
                                " :P_GRP_ID " &
                                " , :P_ROLE_CODE " &
                                " , :P_ROLE_NAME " &
                                " , :P_PORT_ROLE_ID " &
                                " , :P_ACTIVE_FLAG " &
                            " )  " &
                        " RETURNING " &
                            "grp_adm_role_id " &
                            "INTO " &
                            ":P_GRP_ADM_ROLE_ID ; " &
                    " ELSIF :P_MODE = 'UPDATE' THEN " &
                        " UPDATE " &
                            " group_admin_roles " &
                        " SET " &
                            " role_code = :P_ROLE_CODE " &
                            " , role_name = :P_ROLE_NAME " &
                            " , port_role_id = :P_PORT_ROLE_ID " &
                            " , active_flag = :P_ACTIVE_FLAG " &
                        " WHERE " &
                            " grp_adm_role_id = :P_GRP_ADM_ROLE_ID ; " &
                    " ELSIF :P_MODE = 'DELETE' THEN " &
                        " DELETE FROM group_admin_roles WHERE grp_adm_role_id = :P_GRP_ADM_ROLE_ID ; " &
                    " END IF ; " &
                        " :P_MESSAGE := 'SUCCESS' ; " &
                " EXCEPTION " &
                    " 	WHEN OTHERS THEN " &
                        " :P_MESSAGE := 'ERROR IN MNG_GROUP_ADMIN_ROLES' || SQLERRM ; " &
                    " ROLLBACK ; " &
                " END ; "
        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            cmd.Parameters.Add("P_ROLE_CODE", OracleType.VarChar, 10).Value = IIf(rtbRoleCode <> "", rtbRoleCode, DBNull.Value)
            cmd.Parameters.Add("P_ROLE_NAME", OracleType.VarChar, 60).Value = IIf(rtbRoleName <> "", rtbRoleName, DBNull.Value)
            cmd.Parameters.Add("P_PORT_ROLE_ID", OracleType.Number, 10).Value = DBNull.Value
            cmd.Parameters.Add("P_ACTIVE_FLAG", OracleType.VarChar, 1).Value = IIf(cbActiveFlag <> "", cbActiveFlag, DBNull.Value)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(grpid <> "", grpid, DBNull.Value)
            cmd.Parameters.Add("P_GRP_ADM_ROLE_ID", OracleType.Number, 10).Value = IIf(grpadminroleid <> "", grpadminroleid, DBNull.Value)
            grp_adm_role_id = New OracleParameter("P_GRP_ADM_ROLE_ID", OracleType.Number, 10)
            grp_adm_role_id.Direction = Data.ParameterDirection.InputOutput
            If grpadminroleid = "" Then
                grp_adm_role_id.Value = DBNull.Value
            Else
                grp_adm_role_id.Value = grpadminroleid
            End If
            cmd.Parameters.Add(grp_adm_role_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = ErrMsg.Value.ToString + "|" + grp_adm_role_id.Value.ToString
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
End Class
