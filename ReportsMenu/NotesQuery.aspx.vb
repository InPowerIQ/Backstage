'================================================================================================================================
' Purpose : To View the notes 

'     Who              When          What
'' --------        -----------      -------
''  Saranya. A      07-06-2016      Intial
''  Rubina A        05-27-2020      Added Print button to print comments for Note Type CM.
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class ReportsMenu_NotesQuery
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsType.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsGetNotes.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        If Not Page.IsPostBack Then
            rcbType.Text = "CM"
            rgNotes.DataSource = ""
            rgNotes.Rebind()
        End If
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod()> _
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim DateVal As String = ""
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetNotesDetails(ByVal type As String, ByVal fromdate As String, ByVal todate As String, ByVal pageIndex As String, ByVal pageSize As Int16, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GetNotes)

        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim GetNotes As New GetNotes
        Dim query As String = String.Empty
        Dim filterExpressionVal As String
        Dim fromRecNo, toRecNo As Integer
        Dim l_filterExpression As String = ""
        Dim DetailsList As New System.Collections.Generic.List(Of GetNotes)

        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "eff_date desc,term_date desc", sortExpressions)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.ColumnUniqueName = "effective_date" Or expression.ColumnUniqueName = "termination_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = " WHERE 1=1 " & l_filterExpression
        Else
            l_filterExpression = ""
        End If
        Try
            con.Open()

            query = "SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                        " FROM ( " &
                                                     " SELECT " &
                                                                " n_typ.not_type_code " &
                                                                " , p.fid_ssn " &
                                                                " , p.name " &
                                                                " , p.first_name " &
                                                                " , p.birth_date " &
                                                                " , nt.effective_date " &
                                                                " , nt.termination_date " &
                                                                " , nt.effective_date        eff_date" &
                                                                " , nt.termination_date      term_date" &
                                                                " , g.grp_num " &
                                                                " , g.name                  grp_name " &
                                                                " , ch.claim_ref " &
                                                                " , n_typ.not_action_type " &
                                                                " , nt.created_by " &
                                                                " , nt.not_type_id " &
                                                                " , nt.comments " &
                                                                " , nt.not_id " &
                                                     " FROM " &
                                                                " notes                     nt " &
                                                                " JOIN notes_types             n_typ ON (n_typ.not_type_id = nt.not_type_id) " &
                                                                " LEFT JOIN groups           g        ON (g.grp_id = nt.grp_id) " &
                                                                " LEFT JOIN parties           p        ON (p.pty_id = nt.pty_id) " &
                                                                " LEFT JOIN claim_hdrs     ch      ON (ch.clm_hdr_id = nt.clm_hdr_id) " &
                                                    " WHERE " &
                                                                " ( " &
                                                                        " ( " &
                                                                                "  '" & type & "' IS NOT NULL " &
                                                                        " AND " &
                                                                                " n_typ.not_type_id =  '" & type & "'  " &
                                                                        " ) " &
                                                                        " OR " &
                                                                                "  '" & type & "' IS NULL " &
                                                                " ) " &
                                                                        " AND " &
                                                                " ( " &
                                                                        " ( " &
                                                                                    " '" & todate & "' IS NOT NULL " &
                                                                        " AND " &
                                                                                    " nt.effective_date <= TO_DATE ('" & todate & "', 'MM-DD-RRRR') " &
                                                                        " ) " &
                                                                        " OR " &
                                                                                    " '" & todate & "' IS NULL " &
                                                                " ) " &
                                                                        " AND " &
                                                                " ( " &
                                                                        " ( " &
                                                                                    " '" & fromdate & "' IS NOT NULL " &
                                                                        " AND " &
                                                                                    " nt.effective_date >= TO_DATE ('" & fromdate & "', 'MM-DD-RRRR') " &
                                                                        " ) " &
                                                                        " OR " &
                                                                                    " '" & fromdate & "' IS NULL " &
                                                                " ) " &
                                            " ) q " & l_filterExpression.ToUpper &
                                " )  WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each drDetails As DataRow In ds.Tables(0).Rows
                GetNotes = New GetNotes
                GetNotes.not_type_code = drDetails("not_type_code").ToString
                GetNotes.fid_ssn = drDetails("fid_ssn").ToString
                GetNotes.name = drDetails("name").ToString
                GetNotes.first_name = drDetails("first_name").ToString

                If drDetails("birth_date").ToString <> "" Then
                    GetNotes.birth_date = Format(drDetails("birth_date"), "MM-dd-yyyy")
                End If

                If drDetails("effective_date").ToString <> "" Then
                    GetNotes.effective_date = Format(drDetails("effective_date"), "MM-dd-yyyy")
                End If

                If drDetails("termination_date").ToString <> "" Then
                    GetNotes.termination_date = Format(drDetails("termination_date"), "MM-dd-yyyy")
                End If

                GetNotes.grp_num = drDetails("grp_num").ToString
                GetNotes.grp_name = drDetails("grp_name").ToString
                GetNotes.claim_ref = drDetails("claim_ref").ToString
                GetNotes.not_action_type = drDetails("not_action_type").ToString
                GetNotes.claim_ref = drDetails("claim_ref").ToString
                GetNotes.not_type_id = drDetails("not_type_id").ToString
                GetNotes.comments = drDetails("comments").ToString
                GetNotes.not_id = drDetails("not_id").ToString
                GetNotes.created_by = drDetails("created_by").ToString
                GetNotes.RowCount = drDetails("rows_count").ToString
                GetNotes.ErrMsg = "SUCCESS"
                DetailsList.Add(GetNotes)
            Next
        Catch ex As Exception
            GetNotes = New GetNotes
            GetNotes.ErrMsg = ex.Message.ToString
            DetailsList.Add(GetNotes)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return DetailsList
    End Function

    Public Class GetNotes
        Private _not_type_code As String
        Private _fid_ssn As String
        Private _name As String
        Private _first_name As String
        Private _birth_date As String
        Private _effective_date As String
        Private _termination_date As String
        Private _grp_num As String
        Private _grp_name As String
        Private _claim_ref As String
        Private _not_action_type As String
        Private _created_by As String
        Private _not_type_id As Int32
        Private _comments As String
        Private _not_id As Int32
        Private _RowCount As String
        Private _errMsg As String
        Public Property not_type_code() As String
            Get
                Return Me._not_type_code
            End Get
            Set(ByVal value As String)
                If Me._not_type_code <> value Then
                    Me._not_type_code = value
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
        Public Property birth_date() As String
            Get
                Return Me._birth_date
            End Get
            Set(ByVal value As String)
                If Me._birth_date <> value Then
                    Me._birth_date = value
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
        Public Property grp_name() As String
            Get
                Return Me._grp_name
            End Get
            Set(ByVal value As String)
                If Me._grp_name <> value Then
                    Me._grp_name = value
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
        Public Property claim_ref() As String
            Get
                Return Me._claim_ref
            End Get
            Set(ByVal value As String)
                If Me._claim_ref <> value Then
                    Me._claim_ref = value
                End If
            End Set
        End Property
        Public Property not_action_type() As String
            Get
                Return Me._not_action_type
            End Get
            Set(ByVal value As String)
                If Me._not_action_type <> value Then
                    Me._not_action_type = value
                End If
            End Set
        End Property

        Public Property created_by() As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If Me._created_by <> value Then
                    Me._created_by = value
                End If
            End Set
        End Property
        Public Property not_type_id() As Int32
            Get
                Return Me._not_type_id
            End Get
            Set(ByVal value As Int32)
                If Me._not_type_id <> value Then
                    Me._not_type_id = value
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
        Public Property not_id() As Int32
            Get
                Return Me._not_id
            End Get
            Set(ByVal value As Int32)
                If Me._not_id <> value Then
                    Me._not_id = value
                End If
            End Set
        End Property
        Public Property RowCount() As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunNotesQueryReport(ByVal trdxParam As String) As String
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        Dim OutFileName As String = ""
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "NotesQuery", trdxParam, "PDF")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
