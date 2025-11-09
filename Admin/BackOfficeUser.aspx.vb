'========================================================================
''Purpose : To add Back Office User 

''Who             When           What
''--------        -------        ----------------------
''Krishnan J      09-Aug-23      Initial   
''========================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.Collections.Generic

Partial Class Admin_BackOfficeUser
    Inherits System.Web.UI.Page
    Dim CTkey As String

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        'If Not Page.IsPostBack Then
        '    BindrgBackOfficeUsr()
        'End If
    End Sub


    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBackOfficeUsr(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of BackofficeUsrList)
        Dim con As New OracleConnection
        Dim l_constr As New ConnString
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim containerList As New System.Collections.Generic.List(Of BackofficeUsrList)
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim itemdata As New BackofficeUsrList
        Dim ds As New DataSet()
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            itemdata = New BackofficeUsrList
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
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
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
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " username ", sortExpression)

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
                    "                   vw.username                                                 " &
                    "                   , vw.effective_date                                         " &
                    "                   , vw.termination_date                                       " &
                    "                   , vw.comments                                               " &
                    "               FROM                                                            " &
                    "                   backoffice_users_vw     vw                                  " &
                    "             ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            If ds.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In ds.Tables(0).Rows
                    itemdata = New BackofficeUsrList
                    itemdata.username = dr("username").ToString
                    itemdata.effective_date = dr("effective_date").ToString
                    itemdata.termination_date = dr("termination_date").ToString
                    itemdata.comments = dr("comments").ToString
                    itemdata.RowCount = dr("rows_count").ToString
                    itemdata.ErrMsg = "SUCCESS"
                    containerList.Add(itemdata)
                Next
            End If
        Catch ex As Exception
            itemdata = New BackofficeUsrList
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
    Public Class BackofficeUsrList
        Private _user_name As String
        Private _effective_date As Date
        Private _termination_date As String
        Private _comments As String
        Private _RowCount As String
        Private _ErrMsg As String


        Public Property username() As String
            Get
                Return Me._user_name
            End Get
            Set(ByVal value As String)
                If Me._user_name <> value Then
                    Me._user_name = value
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
    'Protected Sub imgRefresh_Click(sender As Object, e As ImageClickEventArgs)
    '    BindrgBackOfficeUsr()
    'End Sub

    'Protected Sub lbImgClearFilter_Click(sender As Object, e As EventArgs)
    '    BindrgBackOfficeUsr()
    'End Sub
End Class
