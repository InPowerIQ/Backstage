'' Purpose : For Exposing Commission Eben Parties.

''   Who                    When                What  
'' ----------            -----------           -------
'' Madhumitha M           02-13-2020          Initial

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic
Partial Class Admin_CommissionEbenParties
    Inherits System.Web.UI.Page
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCommEbenPartiesRecord(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CommissionEbenParties)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim filterExpressionVal As String
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim Commission_Eben_Parties As New System.Collections.Generic.List(Of CommissionEbenParties)
        Dim l_comm_eben_parties As New CommissionEbenParties
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_comm_eben_parties = New CommissionEbenParties
            l_comm_eben_parties.ErrMsg = "Session Expired"
            Commission_Eben_Parties.Add(l_comm_eben_parties)
            Return Commission_Eben_Parties
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpList

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        sortExpressions = "ORDER BY " & If(sortExpressions = String.Empty, "pty_num, name", sortExpressions)

        Try
            con.Open()
            query = " SELECT * FROM ( " &
                                        " SELECT " &
                                                " q.* " &
                                                " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count     " &
                                       " FROM ( " &
                                                " SELECT " &
                                                    "  p.pty_id     " &
                                                    " , p.pty_num   " &
                                                    " , p.name	    " &
                                                " FROM " &
                                                        " parties                   p                               " &
                                                        " JOIN   comm_eben_parties  cep  ON (cep.pty_id = p.pty_id) " &
                                                  " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                      " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_comm_eben_parties = New CommissionEbenParties
                l_comm_eben_parties.pty_id = dr("pty_id").ToString
                l_comm_eben_parties.pty_num = dr("pty_num").ToString
                l_comm_eben_parties.name = dr("name").ToString
                l_comm_eben_parties.RowCount = dr("rows_count")
                l_comm_eben_parties.ErrMsg = "SUCCESS"
                Commission_Eben_Parties.Add(l_comm_eben_parties)
            Next
        Catch ex As Exception
            l_comm_eben_parties = New CommissionEbenParties
            l_comm_eben_parties.ErrMsg = ex.Message.ToString.Replace("""", "'")
            Commission_Eben_Parties.Add(l_comm_eben_parties)
        Finally
            da.Dispose()
            ds.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return Commission_Eben_Parties
    End Function
    Public Class CommissionEbenParties
        Private _pty_id As String
        Private _pty_num As String
        Private _name As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property
        Public Property pty_num() As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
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
End Class
