'========================================================================
''Purpose : To add User Object List 

''Who             When           What
''--------        -------        ----------------------
''Krishnan J      09-Aug-23      Initial   
''
''Mahalakshmi C   21-Sep-23      To remove RequiredFieldValidator in termdate and comments column. 
''========================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Collections.Generic
Partial Class Admin_UsersObjectLst
    Inherits System.Web.UI.Page

    Dim l_connStr As New ConnString
    Dim Updkey As String = ""

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Not Page.IsPostBack Then

        End If

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub




    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each RoutingCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf RoutingCol Is GridTemplateColumn Then
                Dim RoutingTemp As GridTemplateColumn = TryCast(RoutingCol, GridTemplateColumn)
                RoutingTemp.CurrentFilterValue = String.Empty
            End If
            If TypeOf RoutingCol Is GridBoundColumn Then
                Dim RoutingTemp As GridBoundColumn = TryCast(RoutingCol, GridBoundColumn)
                RoutingTemp.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub



    <WebMethod(EnableSession:=True)>
    Public Shared Function GetUserList(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of UsrList)
        Dim con As New OracleConnection
        Dim l_constr As New ConnString
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim containerList As New System.Collections.Generic.List(Of UsrList)
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim itemdata As New UsrList
        Dim ds As New DataSet()
        Dim fromRecNo, toRecNo As Integer
        Dim teamDate As String

        If HttpContext.Current.Session("username") Is Nothing Then
            itemdata = New UsrList
            itemdata.ErrMsg = "Session Expired"
            containerList.Add(itemdata)
            Return containerList
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "effective_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If

            If expression.FieldName = "termination_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "MM-dd-yyyy")
                End If
            End If

            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " obj_name,obj_type ", sortExpression)

        Try
            con.Open()
            query = " SELECT                                                                        " &
                    "   *                                                                           " &
                    " FROM (                                                                        " &
                    "       SELECT                                                                  " &
                    "           q.*                                                                 " &
                    "           , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum                 " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                    " &
                    "       FROM (                                                                  " &
                    "               SELECT                                                          " &
                    "                   ecs_obj_list_id                                             " &
                    "                   , obj_type                                                  " &
                    "                   , obj_name                                                  " &
                    "                   , effective_date                                            " &
                    "                   , TO_CHAR(termination_date,'MM-dd-yyyy' )  termination_date " &
                    "                   , comments                                                  " &
                    "               FROM                                                            " &
                    "                   ecs_object_list                                             " &
                    "             ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            If ds.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In ds.Tables(0).Rows
                    itemdata = New UsrList
                    itemdata.ecs_obj_list_id = dr("ecs_obj_list_id").ToString
                    itemdata.obj_type = dr("obj_type").ToString
                    itemdata.obj_name = dr("obj_name").ToString
                    itemdata.effective_date = dr("effective_date").ToString
                    If dr("termination_date").ToString <> "" Then
                        teamDate = Format(Convert.ToDateTime(dr("termination_date").ToString), "MM-dd-yyyy")
                    Else
                        teamDate = " "
                    End If
                    itemdata.termination_date = teamDate
                    itemdata.comments = dr("comments").ToString
                    itemdata.RowCount = dr("rows_count").ToString
                    itemdata.ErrMsg = "SUCCESS"
                    containerList.Add(itemdata)
                Next
            End If
        Catch ex As Exception
            itemdata = New UsrList
            itemdata.ErrMsg = ex.Message.Replace("""", "'")
            containerList.Add(itemdata)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return containerList
    End Function

    Public Class UsrList
        Private _ecs_obj_list_id As Int64
        Private _obj_type As String
        Private _obj_name As String
        Private _effective_date As Date
        Private _termination_date As String
        Private _comments As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property ecs_obj_list_id() As Int64
            Get
                Return Me._ecs_obj_list_id
            End Get
            Set(ByVal value As Int64)
                If Me._ecs_obj_list_id <> value Then
                    Me._ecs_obj_list_id = value
                End If
            End Set
        End Property
        Public Property obj_type() As String
            Get
                Return Me._obj_type
            End Get
            Set(ByVal value As String)
                If Me._obj_type <> value Then
                    Me._obj_type = value
                End If
            End Set
        End Property
        Public Property obj_name() As String
            Get
                Return Me._obj_name
            End Get
            Set(ByVal value As String)
                If Me._obj_name <> value Then
                    Me._obj_name = value
                End If
            End Set
        End Property
        Public Property effective_date() As Date
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As Date)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property
        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property
        Public Property comments() As String
            Get
                Return Me._comments
            End Get
            Set(ByVal value As String)
                If Me._comments <> value Then
                    Me._comments = value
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
    Public Shared Function UserInsertDel(ByVal Mode As String, ByVal ObjId As Int64, ByVal objType As String, ByVal objName As String, ByVal effDate As String, ByVal termDate As String, ByVal comments As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim ErrMsg, UsrobjId As OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            cmd = New OracleCommand("ADMIN_SCR_PKG.MNG_OBJECT_LIST", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = Mode.ToUpper
            cmd.Parameters.Add("P_OBJ_TYPE", OracleType.VarChar, 20).Value = objType.ToUpper
            cmd.Parameters.Add("P_OBJ_NAME", OracleType.VarChar, 60).Value = objName.ToUpper
            'cmd.Parameters.Add("P_ECS_OBJ_LIST_ID", OracleType.Int32).Value = ObjId
            If effDate = "" Then
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(effDate), "dd-MMM-yyyy")
            End If

            If termDate = "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(termDate), "dd-MMM-yyyy")
            End If
            cmd.Parameters.Add("P_COMMENTS", OracleType.VarChar, 4000).Value = comments.ToUpper
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            UsrobjId = New OracleParameter("P_ECS_OBJ_LIST_ID", OracleType.Number)
            UsrobjId.Direction = Data.ParameterDirection.InputOutput
            UsrobjId.Value = Convert.ToDouble(ObjId)
            cmd.Parameters.Add(UsrobjId)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                result = result + "|" + UsrobjId.Value.ToString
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
