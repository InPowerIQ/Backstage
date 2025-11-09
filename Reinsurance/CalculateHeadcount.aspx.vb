'' Purpose : To  Reinsurance/Calculate HeadCount

''      Who                   When                What  
''   ----------            -----------          -------
''   Bala                  22-Oct-2015           Initial
''
''   Vijaya Vaishnavi.J.M  24-Nov-2016           Revisit
''
''   Vijaya Vaishnavi.J.M  13-Apr-2017           Changing SqlDataSource into ClientSide
''
''   Madan                 26-Mar-2020           Data type changed from varchar to char(CalcHeadcount) - Cloud Migration
'=======================================================================================================

Imports System.Data
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Reinsurance_CalculateHeadcount
    Inherits System.Web.UI.Page
    Dim l_constr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rdpCalHeadCountDate.Focus()
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCalculaterHeadCount(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As String, ByVal CalcHeadcountDate As String) As System.Collections.Generic.IList(Of CalculateHeadcount)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daCalcHead As New OracleDataAdapter
        Dim dsCalcHead As New DataSet
        Dim l_sortExpression As String
        Dim Query As String
        Dim CalcHeadList As New System.Collections.Generic.List(Of CalculateHeadcount)
        Dim l_CalcHead As New CalculateHeadcount
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CalcHead = New CalculateHeadcount
            l_CalcHead.ErrMsg = "Session Expired"
            CalcHeadList.Add(l_CalcHead)
            Return CalcHeadList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & " ,rag_id "
        Else
            l_sortExpression = " ORDER BY grp_num,paid_effective_date,rag_id " & ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            Query = " SELECT * FROM ( " & _
                                    " SELECT " & _
                                                    " q.* " & _
                                                    " , Count(*) OVER() CalcHeadCount" & _
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                    " FROM ( " & _
                                            " SELECT " & _
                                                    " g.name                                    name" & _
                                                    " , g.grp_num                               grp_num" & _
                                                    " , g.grp_id                                grp_id" & _
                                                    " , t.description                           description" & _
                                                    " , t.try_id                                try_id" & _
                                                    " , t.effective_date                        eff_date" & _
                                                    " , t.termination_date                      termination_date" & _
                                                    " , rag.rag_id                              rag_id" & _
                                                    " , rag.incurred_effective_date             incurred_effective_date" & _
                                                    " , rag.incurred_term_date                  incurred_term_date" & _
                                                    " , rag.paid_effective_date                 paid_effective_date" & _
                                                    " , rag.paid_term_date                      paid_term_date" & _
                                                    " , p.pty_num                               pty_num" & _
                                                    " , CASE WHEN COUNT(rrp.rrp_id) OVER (PARTITION BY rrp.rag_id) > 1 THEN " & _
                                                            " 'MULTIPLE' " & _
                                                        " ELSE " & _
                                                            " TO_CHAR(rrp.rrp_id) " & _
                                                        " END rrp_id " & _
                                                    " , CASE WHEN COUNT(rrp.rrp_id) OVER (PARTITION BY rrp.rag_id) > 1 THEN NULL " & _
                                                            " ELSE (SELECT COUNT(*) FROM reins_headcounts WHERE rrp_id = rrp.rrp_id) " & _
                                                        " END reins_headcount" & _
                                            " FROM " & _
                                                    " reins_agreements  rag " & _
                                                    " JOIN treaties     t ON (t.try_id = rag.try_id) " & _
                                                    " JOIN parties      p ON (p.pty_id = t.pty_id) " & _
                                                    " JOIN groups       g ON (g.grp_id = rag.grp_id) " & _
                                                    " JOIN reins_agreement_rep_periods rrp ON (rrp.rag_id = rag.rag_id) " & _
                                            " WHERE " & _
                                                    " EXISTS  " & _
                                                    " ( " & _
                                                                " SELECT " & _
                                                                            " 1 " & _
                                                                " FROM " & _
                                                                            " reins_attachment_points rap " & _
                                                                "  WHERE " & _
                                                                            " rap.rag_id = rag.rag_id " & _
                                                    " ) " & _
                                                    " AND rag.rag_type = 'AGG' " & _
                                                    " AND '" & CalcHeadcountDate & "' BETWEEN rrp.start_date AND rrp.end_date " & _
                                            " ORDER BY " & _
                                                    " g.grp_num " & _
                                                    " , rag.paid_effective_date " & _
                                        " ) q WHERE  1 = 1 " & filterExpList.ToUpper & _
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(Query, con)
            daCalcHead.SelectCommand = cmd
            daCalcHead.Fill(dsCalcHead)

            For Each drCalcHead As DataRow In dsCalcHead.Tables(0).Rows
                l_CalcHead = New CalculateHeadcount
                l_CalcHead.name = drCalcHead("name").ToString
                l_CalcHead.grp_num = drCalcHead("grp_num").ToString
                l_CalcHead.grp_id = drCalcHead("grp_id").ToString
                l_CalcHead.description = drCalcHead("description").ToString
                l_CalcHead.try_id = drCalcHead("try_id").ToString
                If drCalcHead("eff_date").ToString <> "" Then
                    l_CalcHead.eff_date = Format(drCalcHead("eff_date"), "MM-dd-yyyy").ToString
                End If
                If drCalcHead("termination_date").ToString <> "" Then
                    l_CalcHead.termination_date = Format(drCalcHead("termination_date"), "MM-dd-yyyy").ToString
                End If
                l_CalcHead.rag_id = drCalcHead("rag_id").ToString
                If drCalcHead("incurred_effective_date").ToString <> "" Then
                    l_CalcHead.incurred_effective_date = Format(drCalcHead("incurred_effective_date"), "MM-dd-yyyy").ToString
                End If
                If drCalcHead("incurred_term_date").ToString <> "" Then
                    l_CalcHead.incurred_term_date = Format(drCalcHead("incurred_term_date"), "MM-dd-yyyy").ToString
                End If
                If drCalcHead("paid_effective_date").ToString <> "" Then
                    l_CalcHead.paid_effective_date = Format(drCalcHead("paid_effective_date"), "MM-dd-yyyy").ToString
                End If
                If drCalcHead("paid_term_date").ToString <> "" Then
                    l_CalcHead.paid_term_date = Format(drCalcHead("paid_term_date"), "MM-dd-yyyy").ToString
                End If
                l_CalcHead.pty_num = drCalcHead("pty_num").ToString
                l_CalcHead.rrp_id = drCalcHead("rrp_id").ToString
                l_CalcHead.reins_headcount = drCalcHead("reins_headcount").ToString
                l_CalcHead.RowCount = drCalcHead("CalcHeadCount").ToString
                l_CalcHead.ErrMsg = "SUCCESS"
                CalcHeadList.Add(l_CalcHead)
            Next
        Catch ex As Exception
            l_CalcHead = New CalculateHeadcount
            l_CalcHead.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CalcHeadList.Add(l_CalcHead)
        Finally
            dsCalcHead.Clear()
            daCalcHead.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CalcHeadList
    End Function

    Public Class CalculateHeadcount
        Private _name As String
        Private _grp_num As String
        Private _grp_id As String
        Private _description As String
        Private _try_id As String
        Private _effdate As String
        Private _termination_date As String
        Private _rag_id As String
        Private _incurred_effective_date As String
        Private _incurred_term_date As String
        Private _paid_effective_date As String
        Private _paid_term_date As String
        Private _pty_num As String
        Private _rrp_id As String
        Private _reins_headcount As String
        Private _ErrMsg As String
        Private _RowCount As String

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

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property try_id() As String
            Get
                Return Me._try_id
            End Get
            Set(ByVal value As String)
                If Me._try_id <> value Then
                    Me._try_id = value
                End If
            End Set
        End Property

        Public Property eff_date() As String
            Get
                Return Me._effdate
            End Get
            Set(ByVal value As String)
                If Me._effdate <> value Then
                    Me._effdate = value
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

        Public Property rag_id() As String
            Get
                Return Me._rag_id
            End Get
            Set(ByVal value As String)
                If Me._rag_id <> value Then
                    Me._rag_id = value
                End If
            End Set
        End Property

        Public Property incurred_effective_date() As String
            Get
                Return Me._incurred_effective_date
            End Get
            Set(ByVal value As String)
                If Me._incurred_effective_date <> value Then
                    Me._incurred_effective_date = value
                End If
            End Set
        End Property

        Public Property incurred_term_date() As String
            Get
                Return Me._incurred_term_date
            End Get
            Set(ByVal value As String)
                If Me._incurred_term_date <> value Then
                    Me._incurred_term_date = value
                End If
            End Set
        End Property

        Public Property paid_effective_date() As String
            Get
                Return Me._paid_effective_date
            End Get
            Set(ByVal value As String)
                If Me._paid_effective_date <> value Then
                    Me._paid_effective_date = value
                End If
            End Set
        End Property

        Public Property paid_term_date() As String
            Get
                Return Me._paid_term_date
            End Get
            Set(ByVal value As String)
                If Me._paid_term_date <> value Then
                    Me._paid_term_date = value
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

        Public Property rrp_id() As String
            Get
                Return Me._rrp_id
            End Get
            Set(ByVal value As String)
                If Me._rrp_id <> value Then
                    Me._rrp_id = value
                End If
            End Set
        End Property

        Public Property reins_headcount() As String
            Get
                Return Me._reins_headcount
            End Get
            Set(ByVal value As String)
                If Me._reins_headcount <> value Then
                    Me._reins_headcount = value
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

    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function CalcHeadcount(ByVal CalcHeadcountDate As String, ByVal rag_id As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        con = New OracleConnection(l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim result As String
        Dim l_msg As New OracleParameter

        Try
            Dim CalculateQuery As String = " DECLARE " & _
                                                        " l_cursor		SYS_REFCURSOR ; " & _
                                                        " l_rrp_id	    NUMBER ;  " & _
                                             " BEGIN " & _
                                                    " FOR rec IN ( " & _
                                                    " SELECT " & _
                                                            " (SELECT " & _
                                                                 " rrp.rrp_id " & _
                                                            " FROM " & _
                                                                 " reins_Agreement_rep_periods  rrp " & _
                                                            " WHERE " & _
                                                                 " rrp.rag_id = rag.rag_id " & _
                                                                 " AND '" & CalcHeadcountDate & "' BETWEEN rrp.start_date AND rrp.end_date " & _
                                                            " ) rrp_id " & _
                                                    " FROM " & _
                                                        " reins_agreements rag " & _
                                                    " WHERE " & _
                                                        " rag.rag_id IN (" & rag_id & ") ) " & _
                                                         " LOOP " & _
                                                                " IF rec.rrp_id  IS  NULL THEN  " & _
                                                                        " :P_MESSAGE := 'Reinsurance Agreements Reporting Period not identified.  ' || 'Please contact the help desk.' ; " & _
                                                                " ELSE " & _
                                                                  " reins_pkg.reins_calc_headcount ( rec.rrp_id , '" & CalcHeadcountDate & "' ) ; " & _
                                                                " END IF ; " & _
                                                          " END LOOP ; " & _
                                                 " COMMIT ; " & _
                                                 " :P_MESSAGE := 'SUCCESS' ; " & _
                                                 " EXCEPTION " & _
                                                    " WHEN OTHERS THEN  " & _
                                                        " :P_MESSAGE := 'ERR in Process ====== ' || SQLERRM ;  " & _
                                                 " ROLLBACK ;  " & _
                                           " END ; "
            con.Open()
            cmd = New OracleCommand(CalculateQuery, con)
            cmd.CommandType = Data.CommandType.Text
            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            l_msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_msg)
            cmd.ExecuteNonQuery()
            result = l_msg.Value.ToString().Trim()
        Catch ex As Exception
            result = l_msg.Value
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
