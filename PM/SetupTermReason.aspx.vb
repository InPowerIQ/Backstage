'================================================
''  Purpose : To Setup OnboardTermReason
''
''      Who            When            What
''  ----------      ----------      -----------
''  Karthika.K.K     23-Apr-2019     Initial
''
''  Miranda,Mohana   07-Apr-2020     Changed to Char datatype for the output oracle parameter for cloud migration
''==============================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services
Partial Class PM_SetupTermReason
    Inherits System.Web.UI.Page
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbTermReasonCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTermReason(ByVal PageIndex As Int32, ByVal PageSize As Int32, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of TermReason)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daTermReason As New OracleDataAdapter
        Dim dsTermReason As New DataSet
        Dim l_TermReason As New TermReason
        Dim TermReasonList As New System.Collections.Generic.List(Of TermReason)
        Dim l_connstr As New ConnString
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim filterExp As String
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_TermReason = New TermReason
            l_TermReason.ErrMsg = "Session Expired"
            TermReasonList.Add(l_TermReason)
            Return TermReasonList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "wf_term_reason_code, wf_term_reason_id", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp
            End If
            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, "wf_term_reason_desc", "UPPER(wf_term_reason_desc)")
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
                    "                     wf_term_reason_id                                                                     " &
                    "                   , wf_term_reason_code                                                                   " &
                    "                   , wf_term_reason_desc                                                                   " &
                    "              FROM                                                                                         " &
                    "                   wf_term_reasons wtr                                                                     " &
                    "           ) q                                                                                             " &
                    "     WHERE                                                                                                 " &
                    "           1 = 1                                                                                           " &
                                l_filterExpression.ToUpper &
                    "  ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daTermReason.SelectCommand = cmd
            daTermReason.Fill(dsTermReason)

            For Each dr As DataRow In dsTermReason.Tables(0).Rows
                l_TermReason = New TermReason
                l_TermReason.wf_term_reason_code = dr("wf_term_reason_code").ToString
                l_TermReason.wf_term_reason_desc = dr("wf_term_reason_desc").ToString
                l_TermReason.wf_term_reason_id = dr("wf_term_reason_id").ToString
                l_TermReason.RowCount = dr("OnboardRoleCnt").ToString
                l_TermReason.ErrMsg = "SUCCESS"
                TermReasonList.Add(l_TermReason)
            Next

        Catch ex As Exception
            l_TermReason = New TermReason
            l_TermReason.ErrMsg = ex.Message.ToString.Replace("""", "'")
            TermReasonList.Add(l_TermReason)
        End Try
        Return TermReasonList
    End Function

    Public Class TermReason
        Private _wf_term_reason_id As String
        Private _wf_term_reason_code As String
        Private _wf_term_reason_desc As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property wf_term_reason_code() As String
            Get
                Return Me._wf_term_reason_code
            End Get
            Set(ByVal value As String)
                If Me._wf_term_reason_code <> value Then
                    _wf_term_reason_code = value
                End If
            End Set
        End Property

        Public Property wf_term_reason_desc() As String
            Get
                Return Me._wf_term_reason_desc
            End Get
            Set(ByVal value As String)
                If Me._wf_term_reason_desc <> value Then
                    _wf_term_reason_desc = value
                End If
            End Set
        End Property

        Public Property wf_term_reason_id() As String
            Get
                Return Me._wf_term_reason_id
            End Get
            Set(ByVal value As String)
                If Me._wf_term_reason_id <> value Then
                    _wf_term_reason_id = value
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
    Public Shared Function TermReasonSave(ByVal Mode As String, ByVal Code As String, ByVal Description As String, ByVal TermReasonId As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_TermReasonId As New OracleParameter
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
                    "   l_err_code  NUMBER ;                                                                        " &
                    " BEGIN                                                                                         " &
                    "   IF :P_MODE = 'INSERT' THEN                                                                  " &
                    "       l_err_point := 1 ;                                                                      " &
                    "  	    INSERT INTO                                                                             " &
                    "           wf_term_reasons (                                                                   " &
                    "               WF_TERM_REASON_CODE                                                             " &
                    "               , WF_TERM_REASON_DESC                                                           " &
                    "           )                                                                                   " &
                    "           VALUES (                                                                            " &
                    "                   :P_WF_TERM_REASON_CODE                                                      " &
                    "                   , :P_WF_TERM_REASON_DESC                                                    " &
                    " 	                )                                                                           " &
                    "       RETURNING                                                                               " &
                    "           WF_TERM_REASON_ID                                                                   " &
                    "       INTO                                                                                    " &
                    "           :P_WF_TERM_REASON_ID ;                                                              " &
                    "   ELSIF :P_MODE = 'UPDATE' THEN                                                               " &
                    "       l_err_point := 2 ;                                                                      " &
                    "       UPDATE                                                                                  " &
                    "            wf_term_reasons                                                                    " &
                    "       SET                                                                                     " &
                    "            WF_TERM_REASON_DESC  =  :P_WF_TERM_REASON_DESC                                     " &
                    "       WHERE                                                                                   " &
                    "           WF_TERM_REASON_ID = :P_WF_TERM_REASON_ID ;                                          " &
                    "   ELSIF :P_MODE = 'DELETE' THEN                                                               " &
                    "       l_err_point := 3 ;                                                                      " &
                    "       DELETE FROM wf_term_reasons WHERE WF_TERM_REASON_ID = :P_WF_TERM_REASON_ID ;            " &
                    "   END IF ;                                                                                    " &
                    "   :P_MESSAGE:= 'SUCCESS' ;                                                                    " &
                    " EXCEPTION                                                                                     " &
                    "   WHEN OTHERS THEN                                                                            " &
                     "   l_err_code := SQLCODE ;                                                                    " &
                    "          IF l_err_code = -2292 THEN                                                           " &
                    "            :P_MESSAGE := 'CANNOT_DELETE_TERM_REASON' ;                                        " &
                    "          ELSIF l_err_code = -1 THEN                                                           " &
                    "              :P_MESSAGE := 'TERM_REASON_EXISTS' ;                                             " &
                    "          ELSE                                                                                 " &
                    "       :P_MESSAGE := 'ERROR ' || l_err_point || ' IN SAVING WF TERM REASON -  ' || SQLERRM ;   " &
                    "         END IF ;                                                                              " &
                    "       ROLLBACK ;                                                                              " &
                    " END ;   "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_TermReasonId = New OracleParameter("P_WF_TERM_REASON_ID", OracleType.Number, 10)
            l_TermReasonId.Direction = ParameterDirection.InputOutput
            If TermReasonId = "" Then
                l_TermReasonId.Value = DBNull.Value
            Else
                l_TermReasonId.Value = TermReasonId
            End If
            cmd.Parameters.Add(l_TermReasonId)
            cmd.Parameters.Add("P_WF_TERM_REASON_CODE", OracleType.VarChar, 10).Value = IIf(Code <> "", Code.ToUpper, DBNull.Value)
            cmd.Parameters.Add("P_WF_TERM_REASON_DESC", OracleType.VarChar, 60).Value = IIf(Description <> "", Description, DBNull.Value)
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
                    result = result + "|" + l_TermReasonId.Value.ToString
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
