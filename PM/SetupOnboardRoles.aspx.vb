'================================================
''  purpose : To Setup OnboardRoles
''
''      Who            When            What
''  ----------      ----------      -----------
''  Kavitha N       16-Jul-2018       Initial
''  Kavitha N       18-sep-2018       Removed return false in Unwanted functions,Added RestrictEnterKey for RadTextBox.
''
'' Sridevi K R      07-Apr-2020       Changed Oracle Output Parameter datatype Varchar to Char - cloud migration
''==============================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class PM_SetupOnboardRoles
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbRolesCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRoles(ByVal PageIndex As Int32, ByVal PageSize As Int32, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Roles)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daRoles As New OracleDataAdapter
        Dim dsRoles As New DataSet
        Dim l_Roles As New Roles
        Dim RolesList As New System.Collections.Generic.List(Of Roles)
        Dim l_connstr As New ConnString
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim filterExp As String
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Roles = New Roles
            l_Roles.ErrMsg = "Session Expired"
            RolesList.Add(l_Roles)
            Return RolesList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "role_name, wf_role_id", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp
            End If
            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, "role_description", "UPPER(role_description)")
            End If
        Next
        fromRecNo = (PageIndex * PageSize) + 1
        toRecNo = fromRecNo + PageSize - 1

        Try
            con.Open()
            query = " SELECT  * FROM " &
                    "   (                                                                                                       " &
                    "     SELECT                                                                                                " &
                    "               q.*                                                                                         " &
                    "               , Count(*) OVER() OnboardRoleCnt                                                            " &
                    "               , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum                                         " &
                    "               , MAX(ROWNUM) OVER(PARTITION BY 1) rows_count                                               " &
                    "     FROM (                                                                                                " &
                    "              SELECT                                                                                       " &
                    "                     wf_role_id                                                                            " &
                    "                   , role_name                                                                             " &
                    "                   , role_description                                                                      " &
                    "              FROM                                                                                         " &
                    "                   wf_roles wr                                                                             " &
                    "           ) q                                                                                             " &
                    "     WHERE                                                                                                 " &
                    "           1 = 1                                                                                           " &
                                l_filterExpression.ToUpper &
                    "  ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            daRoles.SelectCommand = cmd
            daRoles.Fill(dsRoles)

            For Each dr As DataRow In dsRoles.Tables(0).Rows
                l_Roles = New Roles
                l_Roles.wf_role_id = dr("wf_role_id").ToString
                l_Roles.role_name = dr("role_name").ToString
                l_Roles.role_description = dr("role_description").ToString
                l_Roles.RowCount = dr("OnboardRoleCnt").ToString
                l_Roles.ErrMsg = "SUCCESS"
                RolesList.Add(l_Roles)
            Next
        Catch ex As Exception
            l_Roles = New Roles
            l_Roles.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RolesList.Add(l_Roles)
        Finally
            dsRoles.Clear()
            daRoles.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return RolesList
    End Function

    Public Class Roles
        Private _wf_role_id As String
        Private _role_name As String
        Private _role_description As String
        Private _RowCount As String
        Private _ErrMsg As String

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

        Public Property role_description() As String
            Get
                Return Me._role_description
            End Get
            Set(ByVal value As String)
                If Me._role_description <> value Then
                    Me._role_description = value
                End If
            End Set
        End Property

        Public Property wf_role_id() As String
            Get
                Return Me._wf_role_id
            End Get
            Set(ByVal value As String)
                If Me._wf_role_id <> value Then
                    Me._wf_role_id = value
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
    Public Shared Function RolesSave(ByVal Mode As String, ByVal RoleName As String, ByVal Description As String, ByVal WfRoleId As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_WfRoleId As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " DECLARE                                                                                       " &
                    "   l_err_point	NUMBER := 0 ;                                                                   " &
                    "   l_err_code  NUMBER ;                                                                           " &
                    " BEGIN                                                                                         " &
                    "   IF :P_MODE = 'INSERT' THEN                                                                  " &
                    "       l_err_point := 1 ;                                                                      " &
                    "       IF :P_ROLE_NAME = 'ACCOUNT_MANAGER' THEN                                           " &
                    "           :P_MESSAGE := 'CANNOT_INSERT_ROLE' ;                                      " &
                    "           RETURN ;                                                                  " &
                    "       END IF ;                                                                           " &
                    "  	    INSERT INTO                                                                             " &
                    "           wf_roles (                                                                          " &
                    "               role_name                                                                       " &
                    "               , role_description                                                              " &
                    "           )                                                                                   " &
                    "           VALUES (                                                                            " &
                    "                   :P_ROLE_NAME                                                                " &
                    "                   , :P_ROLE_DESCRIPTION                                                       " &
                    " 	                )                                                                           " &
                    "       RETURNING                                                                               " &
                    "           wf_role_id                                                                          " &
                    "       INTO                                                                                    " &
                    "           :P_WF_ROLE_ID ;                                                                     " &
                    "   ELSIF :P_MODE = 'UPDATE' THEN                                                               " &
                    "       l_err_point := 2 ;                                                                      " &
                    "       UPDATE                                                                                  " &
                    "           wf_roles                                                                            " &
                    "       SET                                                                                     " &
                    "           role_description  =  :P_ROLE_DESCRIPTION                                            " &
                    "       WHERE                                                                                   " &
                    "           wf_role_id = :P_WF_ROLE_ID ;                                                        " &
                    "   ELSIF :P_MODE = 'DELETE' THEN                                                               " &
                    "       l_err_point := 3 ;                                                                      " &
                    "       DELETE FROM wf_roles WHERE wf_role_id = :P_WF_ROLE_ID ;                                 " &
                    "   END IF ;                                                                                    " &
                    "   :P_MESSAGE:= 'SUCCESS' ;                                                                    " &
                    " EXCEPTION                                                                                     " &
                    "   WHEN OTHERS THEN                                                                            " &
                    "   l_err_code := SQLCODE ;                                                                     " &
                    "          IF l_err_code = -2292 THEN                                                           " &
                    "            :P_MESSAGE := 'CANNOT_DELETE_ROLE' ;                                            " &
                    "          ELSIF l_err_code = -1 THEN                                                             " &
                    "              :P_MESSAGE := 'ROLE_EXISTS' ;                                                 " &
                    "          ELSE                                                                                     " &
                    "           :P_MESSAGE := 'ERROR ' || l_err_point || ' IN SAVING WF ROLES -  ' || SQLERRM ;         " &
                    "         END IF ;                                                                              " &
                    "       ROLLBACK ;                                                                              " &
                    " END ;   "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_WfRoleId = New OracleParameter("P_WF_ROLE_ID", OracleType.Number, 10)
            l_WfRoleId.Direction = ParameterDirection.InputOutput
            If WfRoleId = "" Then
                l_WfRoleId.Value = DBNull.Value
            Else
                l_WfRoleId.Value = WfRoleId
            End If
            cmd.Parameters.Add(l_WfRoleId)
            cmd.Parameters.Add("P_ROLE_NAME", OracleType.VarChar, 20).Value = IIf(RoleName <> "", RoleName.ToUpper, DBNull.Value)
            cmd.Parameters.Add("P_ROLE_DESCRIPTION", OracleType.VarChar, 60).Value = IIf(Description <> "", Description, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + l_WfRoleId.Value.ToString
                End If
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()

        End Try
        Return result
    End Function

    Protected Sub Page_Unload(Sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class



