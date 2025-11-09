''==================================================================
'' Purpose : To Setup Strength Tolerance.
''
''  Who                       When                What
'' --------                 -------             ---------
'' Abinaya B                 28-Feb-2019         Initial
''
'' Sruthi G                     27-Mar-2020     Cloud migration
''==================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services
Partial Class SetupStrengthTolerances
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim l_OracleConnstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con.ConnectionString = l_OracleConnstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
        rbStrTolerancesCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbTolCodesCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTolerances(ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Tolerances)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daTolerances As New OracleDataAdapter
        Dim dsTolerances As New DataSet
        Dim l_Tolerances As New Tolerances
        Dim TolerancesList As New System.Collections.Generic.List(Of Tolerances)
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim filterExp As String


        If HttpContext.Current.Session("username") Is Nothing Then
            l_Tolerances = New Tolerances
            l_Tolerances.ErrMsg = "Session Expired"
            TolerancesList.Add(l_Tolerances)
        End If


        Try
            con.Open()

            sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "  str_tol_lev_id ", sortExpression)

            For Each expression As GridFilterExpression In filterExpressionList
                filterExp = wsBackStage.GetFilterExpression(expression)
                If filterExp <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExp.ToUpper
                End If
            Next

            query = " SELECT * FROM ( " &
                        " SELECT " &
                                                " q.* " &
                                                " , Count(*) OVER() StrTolCount" &
                                                " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                         " FROM ( " &
                                                " SELECT " &
                                                        " str_tol_lev_id " &
                                                        " ,UPPER (tolerance_level) tolerance_level" &
                                                        " ,display_flag" &
                                                " FROM " &
                                                         " strength_tolerance_levels " &
                                                " ORDER BY  str_tol_lev_id ASC " &
                                                     ") q WHERE 1=1 " & l_filterExpression.ToUpper &
                                                  " ) "
            cmd = New OracleCommand(query, con)
            daTolerances.SelectCommand = cmd
            daTolerances.Fill(dsTolerances)

            For Each dr As DataRow In dsTolerances.Tables(0).Rows
                l_Tolerances = New Tolerances
                l_Tolerances.str_tol_lev_id = dr("str_tol_lev_id").ToString
                l_Tolerances.tolerance_level = dr("tolerance_level").ToString
                l_Tolerances.display_flag = dr("display_flag").ToString
                l_Tolerances.RowCount = dr("StrTolCount").ToString
                l_Tolerances.ErrMsg = "SUCCESS"
                TolerancesList.Add(l_Tolerances)
            Next
        Catch ex As Exception
            l_Tolerances = New Tolerances
            l_Tolerances.ErrMsg = ex.Message.Replace("""", "'")
            TolerancesList.Add(l_Tolerances)
        Finally
            dsTolerances.Clear()
            daTolerances.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return TolerancesList
    End Function
    Public Class Tolerances
        Private _str_tol_lev_id As String
        Private _tolerance_level As String
        Private _display_flag As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property str_tol_lev_id() As String
            Get
                Return Me._str_tol_lev_id
            End Get
            Set(ByVal value As String)
                If Me._str_tol_lev_id <> value Then
                    Me._str_tol_lev_id = value
                End If
            End Set
        End Property
        Public Property tolerance_level() As String
            Get
                Return Me._tolerance_level
            End Get
            Set(ByVal value As String)
                If Me._tolerance_level <> value Then
                    Me._tolerance_level = value
                End If
            End Set
        End Property
        Public Property display_flag() As String
            Get
                Return Me._display_flag
            End Get
            Set(ByVal value As String)
                If Me._display_flag <> value Then
                    Me._display_flag = value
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
    Public Shared Function GetTolCodes(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of TolCodes)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daTolCodes As New OracleDataAdapter
        Dim dsTolCodes As New DataSet
        Dim l_TolCodes As New TolCodes
        Dim TolCodesList As New System.Collections.Generic.List(Of TolCodes)
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim filterExp As String
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_TolCodes = New TolCodes
            l_TolCodes.ErrMsg = "Session Expired"
            TolCodesList.Add(l_TolCodes)
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            con.Open()

            sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " str_tol_cod_id ", sortExpression)

            For Each expression As GridFilterExpression In filterExpressionList
                filterExp = wsBackStage.GetFilterExpression(expression)
                If filterExp <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExp.ToUpper
                End If
            Next

            query = " SELECT * FROM ( " &
                          " SELECT " &
                                                " q.* " &
                                                " , Count(*) OVER() TolCount" &
                                                " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                          " FROM ( " &
                                                " SELECT " &
                                                        " str_tol_cod_id " &
                                                        " , UPPER(code) code" &
                                                " FROM " &
                                                         " strength_tolerance_codes " &
                                                " ORDER BY  str_tol_cod_id  " &
                                   ") q WHERE 1=1 " & l_filterExpression.ToUpper &
                                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(query, con)
            daTolCodes.SelectCommand = cmd
            daTolCodes.Fill(dsTolCodes)

            For Each dr As DataRow In dsTolCodes.Tables(0).Rows
                l_TolCodes = New TolCodes
                l_TolCodes.str_tol_cod_id = dr("str_tol_cod_id").ToString
                l_TolCodes.code = dr("code").ToString
                l_TolCodes.RowCount = dr("TolCount").ToString
                l_TolCodes.ErrMsg = "SUCCESS"
                TolCodesList.Add(l_TolCodes)
            Next
        Catch ex As Exception
            l_TolCodes = New TolCodes
            l_TolCodes.ErrMsg = ex.Message.Replace("""", "'")
            TolCodesList.Add(l_TolCodes)
        Finally
            dsTolCodes.Clear()
            daTolCodes.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return TolCodesList
    End Function
    Public Class TolCodes
        Private _str_tol_cod_id As String
        Private _code As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property str_tol_cod_id() As String
            Get
                Return Me._str_tol_cod_id
            End Get
            Set(ByVal value As String)
                If Me._str_tol_cod_id <> value Then
                    Me._str_tol_cod_id = value
                End If
            End Set
        End Property
        Public Property code() As String
            Get
                Return Me._code
            End Get
            Set(ByVal value As String)
                If Me._code <> value Then
                    Me._code = value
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
    Public Shared Function StrTolerancesSave(ByVal Mode As String, ByVal ToleranceLevels As String, ByVal DisplayFlag As String, ByVal StrTolLevId As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_StrTolerances As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If


        Try
            query = " BEGIN " &
                                    " IF :P_MODE = 'INSERT' THEN " &
                                    " INSERT INTO strength_tolerance_levels " &
                                            " ( " &
                                                 " tolerance_level " &
                                                 ", display_flag " &
                                            " ) " &
                                    " VALUES ( " &
                                                "   :P_TOLERANCE_LEVEL " &
                                                " , :P_DISPLAY_FLAG " &
                                            " ) " &
                                            " RETURNING str_tol_lev_id INTO :P_STR_TOL_LEV_ID ; " &
                                    " ELSIF :P_MODE = 'UPDATE' THEN " &
                                    " UPDATE strength_tolerance_levels " &
                                          " SET " &
                                            "  tolerance_level =:P_TOLERANCE_LEVEL " &
                                            " , display_flag   =:P_DISPLAY_FLAG" &
                                         " WHERE  " &
                                            " str_tol_lev_id =:P_STR_TOL_LEV_ID ; " &
                                    " END IF;  " &
                                            " :P_MESSAGE := 'SUCCESS' ; " &
                                   " EXCEPTION " &
                                      " WHEN OTHERS THEN " &
                                         " :P_MESSAGE := 'PROBLEM IN PROCEDURE - ' || SQLERRM ; " &
                                         " ROLLBACK ; " &
                                       " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_StrTolerances = New OracleParameter("P_STR_TOL_LEV_ID", OracleType.Number, 10)
            l_StrTolerances.Direction = ParameterDirection.InputOutput
            If StrTolLevId = "" Then
                l_StrTolerances.Value = DBNull.Value
            Else
                l_StrTolerances.Value = StrTolLevId
            End If

            cmd.Parameters.Add(l_StrTolerances)
            cmd.Parameters.Add("P_TOLERANCE_LEVEL", OracleType.VarChar, 60).Value = IIf(ToleranceLevels <> "", ToleranceLevels.ToUpper, DBNull.Value)
            cmd.Parameters.Add("P_DISPLAY_FLAG", OracleType.VarChar, 1).Value = IIf(DisplayFlag <> "", DisplayFlag, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function TolCodesSave(ByVal Mode As String, ByVal ToleranceCodes As String, ByVal StrTolCodId As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_TolCodes As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            query = " BEGIN " &
                            " IF :P_MODE = 'INSERT' THEN " &
                                    " INSERT INTO strength_tolerance_codes " &
                                            " ( " &
                                                 " code " &
                                            " ) " &
                                    " VALUES ( " &
                                                "   :P_CODE " &
                                            " ) " &
                                            " RETURNING str_tol_cod_id INTO :P_STR_TOL_COD_ID ; " &
                            " ELSIF :P_MODE = 'UPDATE' THEN " &
                                    " UPDATE strength_tolerance_codes " &
                                        " SET " &
                                            "  code =:P_CODE " &
                                    " WHERE  " &
                                        " str_tol_cod_id =:P_STR_TOL_COD_ID ; " &
                            " ELSIF :P_MODE = 'DELETE' THEN " &
                                    " DELETE FROM strength_tolerance_codes WHERE" &
                                        " str_tol_cod_id =:P_STR_TOL_COD_ID ; " &
                            " END IF;  " &
                                   " :P_MESSAGE := 'SUCCESS' ; " &
                       " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                                " :P_MESSAGE := 'PROBLEM IN PROCEDURE - ' || SQLERRM ; " &
                       " ROLLBACK ; " &
                    " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_TolCodes = New OracleParameter("P_STR_TOL_COD_ID", OracleType.Number, 10)
            l_TolCodes.Direction = ParameterDirection.InputOutput
            If StrTolCodId = "" Then
                l_TolCodes.Value = DBNull.Value
            Else
                l_TolCodes.Value = StrTolCodId
            End If

            cmd.Parameters.Add(l_TolCodes)
            cmd.Parameters.Add("P_CODE", OracleType.VarChar, 60).Value = IIf(ToleranceCodes <> "", ToleranceCodes.ToUpper, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + l_TolCodes.Value.ToString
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
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
