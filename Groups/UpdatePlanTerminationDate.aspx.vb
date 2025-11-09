'=====================================================================================================
'' Purpose : To Update the Plan Termination Date
''
''   Who                   When                What  
'' ----------           -----------           -------
'' Santhi               25-Jul-2016            Initial
''
'' Santhi               26-Sep-2016            To Changed Eff Date column as Editable.
''
'' R.MANOHARAN          10-Apr-2020            Change the datatype of oracle parameter from 'varchar' into 'char'  – Oracle Migration
''
''====================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Groups_UpdatePlanTerminationDate
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rcbGroup.Focus()
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    '' Query to get Groups
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroups(ByVal GrpID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()

            query = " SELECT " & _
                                "  grp_id " & _
                                ", grp_num " & _
                                ", name	    " & _
                                ", school_flag " & _
                                ", k_12_flag " & _
                                ", corporate_flag " & _
                        " FROM " & _
                                " groups	g " & _
                        " WHERE " & _
                                " g.grp_id = " & GrpID

            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("grp_id").ToString + "|" + dr("grp_num").ToString + "|" + dr("name").ToString + "|" + dr("school_flag").ToString + "|" + dr("k_12_flag").ToString + "|" + dr("corporate_flag").ToString
                dr.Close()
            End If
            dr.Dispose()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    '' Query to get Plans based on the group id
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlans(ByVal PlnID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()

            query = " SELECT " & _
                            "   p.pln_id" & _
                            " , pt.pln_typ_code " & _
                            " , p.pln_num                pln_num" & _
                            " , p.description " & _
                            " , pft.pln_fnd_typ_code     pln_fnd_typ_code" & _
                            " , p.rate_schedule_type     rate_schedule_type" & _
                            " , p.effective_date         effective_date" & _
                            " , p.termination_date       termination_date " & _
                    " FROM " & _
                            " plans p " & _
                            " JOIN plan_types             pt   ON ( pt.pln_typ_id = p.pln_typ_id ) " & _
                            " JOIN plan_funding_types     pft  ON ( pft.pln_fnd_id = p.pln_fnd_id ) " & _
                    " WHERE " & _
                            " p.pln_id = " & PlnID


            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("pln_id").ToString + "|" + dr("pln_typ_code").ToString + "|" + dr("pln_num").ToString + "|" + dr("description").ToString + "|" + dr("pln_fnd_typ_code").ToString + "|" + dr("rate_schedule_type").ToString + "|" + Format(dr("effective_date"), "MM-dd-yyyy").ToString + "|" + Format(dr("termination_date"), "MM-dd-yyyy").ToString
                dr.Close()
            End If
            dr.Dispose()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function UpdatePlan(ByVal pln_id As String, ByVal TermDate As String, ByVal EffDate As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String
        Dim retval As String = "SUCCESS"
        Dim message As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            retval = "Session Expired"
            Return retval
        End If

        Try
            con.Open()
            query = " BEGIN " & _
                            " UPDATE " & _
                                    " plans " & _
                            " SET " & _
                                    " termination_date = :P_TERMINATION_DATE " & _
                                    " , effective_date = :P_EFFECTIVE_DATE " & _
                            " WHERE " & _
                                    " pln_id = :P_PLN_ID; " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION " & _
                         " WHEN OTHERS THEN " & _
                          " :P_MESSAGE := 'Problem in Updating Dates -' ||sqlerrm; " & _
                          " ROLLBACK; " & _
                    " END; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_ID", OracleType.VarChar, 20).Value = pln_id
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = TermDate
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = EffDate
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            If message.Value <> "SUCCESS" Then
                retval = message.Value
            End If
        Catch ex As Exception
            retval = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retval
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function UpdatePlanPrt(ByVal pln_id As String, ByVal TermDate As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String
        Dim retval As String = "SUCCESS"
        Dim message As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            retval = "Session Expired"
            Return retval
        End If

        Try
            con.Open()
            query = " BEGIN " & _
                            " copy_pkg.terminate_plan ( " & _
                                       " p_source_pln_id		=>  :P_PLN_ID " & _
                                       " , p_source_pln_term_date	=>  :P_TERMINATION_DATE " & _
                                          " ); " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION " & _
                         " WHEN OTHERS THEN " & _
                          " :P_MESSAGE := 'Problem in Updating Dates -' ||sqlerrm; " & _
                    " END; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_ID", OracleType.VarChar, 20).Value = pln_id
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = TermDate
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            If message.Value <> "SUCCESS" Then
                retval = message.Value
            End If
        Catch ex As Exception
            retval = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retval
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

    '' Query to get Participants based on the Plan Id
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanParticipant(ByVal pln_id As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanParticipant)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daPlanPrt As New OracleDataAdapter
        Dim dsPlanPrtList As New DataSet
        Dim PlanPrtItem As New PlanParticipant
        Dim PlanPrtList As New System.Collections.Generic.List(Of PlanParticipant)
        Dim PlanPrtQry, FilterExprVal As String
        Dim l_FilterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer


        If HttpContext.Current.Session("username") Is Nothing Then
            PlanPrtItem = New PlanParticipant
            PlanPrtItem.ErrMsg = "Session Expired"
            PlanPrtList.Add(PlanPrtItem)
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, "  effective_date DESC, termination_date DESC ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            If expression.ColumnUniqueName = "termination_date" Or expression.ColumnUniqueName = "effective_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            FilterExprVal = GetFilterExpression(expression)
            If FilterExprVal <> "" Then
                l_FilterExpression = l_FilterExpression + " AND " + FilterExprVal.ToUpper
            End If
        Next

        If l_FilterExpression <> "" Then
            l_FilterExpression = " WHERE 1=1 " & l_FilterExpression
        Else
            l_FilterExpression = ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            con.Open()

            PlanPrtQry = " SELECT * FROM ( " & _
                                        " SELECT " & _
                                            " q.* " & _
                                            " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " & _
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                        " FROM ( " & _
                                                " SELECT " & _
                                                       " pp.pln_prt_id " & _
                                                         " , pp.pln_id " & _
                                                         " , p.fid_ssn " & _
                                                         " , pp.effective_date " & _
                                                         " , pp.termination_date " & _
                                                         " , p.name " & _
                                                         " , p.first_name " & _
                                                " FROM " & _
                                                        " plan_participants	pp " & _
                                                        " JOIN parties p	ON (p.pty_id = pp.pty_id) " & _
                                                        " JOIN plans   pln  ON (pln.pln_id = pp.pln_id) " & _
                                                " WHERE " & _
                                                        " pp.pln_id = " & pln_id & _
                                                        " AND NVL (pp.termination_date, pln.termination_date) >= pln.termination_date " & _
                                             " ORDER BY " & _
                                                        " pp.effective_date DESC, pp.termination_date DESC " & _
                                             " ) q " & l_FilterExpression & _
                                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(PlanPrtQry, con)
            daPlanPrt.SelectCommand = cmd
            daPlanPrt.Fill(dsPlanPrtList)

            For Each dr As DataRow In dsPlanPrtList.Tables(0).Rows
                PlanPrtItem = New PlanParticipant
                PlanPrtItem.pln_prt_id = dr("pln_prt_id").ToString
                PlanPrtItem.pln_id = dr("pln_id").ToString
                PlanPrtItem.fid_ssn = dr("fid_ssn").ToString
                If dr("effective_date") Is DBNull.Value Then
                    PlanPrtItem.effective_date = ""
                Else
                    PlanPrtItem.effective_date = Format(Convert.ToDateTime(dr("effective_date")), "MM-dd-yyyy")
                End If
                If dr("termination_date") Is DBNull.Value Then
                    PlanPrtItem.termination_date = ""
                Else
                    PlanPrtItem.termination_date = Format(Convert.ToDateTime(dr("termination_date")), "MM-dd-yyyy")
                End If
                PlanPrtItem.Name = dr("name").ToString
                PlanPrtItem.first_name = dr("first_name").ToString
                PlanPrtItem.rows_count = dr("rows_count").ToString
                PlanPrtItem.ErrMsg = "SUCCESS"
                PlanPrtList.Add(PlanPrtItem)
            Next


        Catch ex As Exception
            PlanPrtItem = New PlanParticipant
            PlanPrtItem.ErrMsg = ex.Message.Replace("""", "'")
            PlanPrtList.Add(PlanPrtItem)
        Finally
            dsPlanPrtList.Clear()
            daPlanPrt.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PlanPrtList
    End Function

    Public Class PlanParticipant
        Private _pln_prt_id As Int32
        Private _pln_id As Int32
        Private _fid_ssn As String
        Private _effective_date As String
        Private _termination_date As String
        Private _Name As String
        Private _first_name As String
        Private _rows_count As String
        Private _ErrMsg As String

        Public Property pln_prt_id() As Int32
            Get
                Return Me._pln_prt_id
            End Get
            Set(ByVal value As Int32)
                If Me._pln_prt_id <> value Then
                    Me._pln_prt_id = value
                End If
            End Set
        End Property

        Public Property pln_id() As Int32
            Get
                Return Me._pln_id
            End Get
            Set(ByVal value As Int32)
                If Me._pln_id <> value Then
                    Me._pln_id = value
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

        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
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

        Public Property Name() As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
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

        Public Property rows_count() As String
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As String)
                If Me._rows_count <> value Then
                    Me._rows_count = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function CalculatePeriod(ByVal TermDate As String, ByVal EffDate As String) As Array
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdCalculate As New OracleCommand
        Dim result(2) As String

        Try

            Dim Query As String = " SELECT " & _
                                           " ROUND(months_between ( to_date('" & TermDate & "') + 1, to_date( '" & EffDate & "' )), 2)  " & _
                                " FROM " & _
                                          " dual"

            Con.Open()
            cmdCalculate = New OracleCommand(Query, Con)
            result(1) = cmdCalculate.ExecuteScalar()
            result(0) = "SUCCESS"
        Catch ex As Exception
            result(0) = ex.Message.Replace("""", "'")
        Finally
            cmdCalculate.Dispose()
            Con.Close()
        End Try
        Return result

    End Function

End Class
