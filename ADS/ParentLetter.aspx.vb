'================================================================================================================================
''   Who                                        When                            What  
'' ----------                                -----------            ----------------------------
''  ArunPrasad                           30-Oct-2018                       Initial
''
'' Sruthi G                             27-MAr-2020                     cloud migration 
'================================================================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services

Partial Class ADS_ParentLetter
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRecordParentLetter(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of ParentLetter)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim ParentLetter As New System.Collections.Generic.List(Of ParentLetter)
        Dim l_parentLetter As New ParentLetter
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim query As String
        Dim wsAccount As New wsAccount
        Dim l_sortexpression As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then

            l_parentLetter.ErrMsg = "Session Expired"
            ParentLetter.Add(l_parentLetter)
            Return ParentLetter

        End If

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        If sortExpression <> "" Then
            l_sortexpression = " ORDER BY " & sortExpression & ", Group_Num "
        Else
            l_sortexpression = "ORDER BY Grp_Name, LastName, FirstName" & ""
        End If

        Try
            If filterExpression <> "" Then
                con.Open()
                query = "SELECT * FROM (                                                                                      	                                                     " &
                             " SELECT                                                                                           	                                                             " &
                                                " q.*                                                                                                                                                  " &
                                                " ,COUNT(*) OVER() ParentLetterRowCount                                                                                 " &
                                                " , ROW_NUMBER() OVER (" & l_sortexpression & ") rnum                                                          " &
                             " FROM (                                                                                 		                                                                     " &
                                                " SELECT                                                                                                                                         " &
                                                    "   pg.par_guar_id                                                                                                                          " &
                                                    "  , g.grp_num		                                                                        Group_Num                              " &
                                                    " , g.name 		                                                                            Grp_Name                                " &
                                                    " , pg.last_name		                                                                    LastName                                  " &
                                                    " , pg.first_name	                                                                        FirstName                                  " &
                                                    " , pg.print_status	                                                                        Status              	                          " &
                                                    " , TRUNC(psab.batch_date)                                                       Batch_Date                                " &
                                                " FROM                                                                                                                                             " &
                                                    " groups                                                       g                                                                                                                      " &
                                                    " JOIN parent_guardians                             pg      ON      ( g.grp_id = pg.grp_id )                                                               " &
                                                    " LEFT JOIN parent_stu_appr_batches      psab   ON      ( pg.last_par_stu_appr_bch_id = psab.par_stu_appr_bch_id )     " &
                                                " WHERE                                                                                                                                                                               " &
                                                    " pg.active_flag = 'Y' " &
                                                    " AND  EXISTS (SELECT 1 from parent_student_access psa where psa.par_guar_id = pg.par_guar_id AND psa.active_flag = 'Y' ) " &
                                        ") q WHERE 1=1 " & filterExpression.ToUpper &
                                                    ") WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

                cmd = New OracleCommand(query, con)
                da.SelectCommand = cmd
                da.Fill(ds)
                For Each dr As DataRow In ds.Tables(0).Rows
                    l_parentLetter = New ParentLetter
                    l_parentLetter.par_guar_id = dr("par_guar_id").ToString
                    l_parentLetter.Group_Num = dr("Group_Num").ToString
                    l_parentLetter.Grp_Name = dr("Grp_Name").ToString
                    l_parentLetter.LastName = dr("LastName").ToString
                    l_parentLetter.FirstName = dr("FirstName").ToString

                    If dr("Status").ToString() = "" Then
                        l_parentLetter.Status = " "
                    Else
                        l_parentLetter.Status = dr("Status").ToString
                    End If

                    If dr("Batch_Date").ToString() = "" Then
                        l_parentLetter.Batch_Date = ""
                    Else
                        l_parentLetter.Batch_Date = Format(dr("Batch_Date"), "MM-dd-yyyy")
                    End If

                    l_parentLetter.ParentLetterRowCount = dr("ParentLetterRowCount").ToString
                    l_parentLetter.ErrMsg = "SUCCESS"
                    ParentLetter.Add(l_parentLetter)
                Next
            End If

        Catch ex As Exception

            l_parentLetter = New ParentLetter
            l_parentLetter.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ParentLetter.Add(l_parentLetter)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()

        End Try

        Return ParentLetter
    End Function

    Class ParentLetter
        Private _par_guar_id As String
        Private _Group_Num As String
        Private _Grp_Name As String
        Private _LastName As String
        Private _FirstName As String
        Private _Status As String
        Private _Batch_Date As String
        Private _ParentLetterRowCount As String
        Private _ErrMsg As String

        Public Property par_guar_id As String
            Get
                Return _par_guar_id
            End Get
            Set(ByVal value As String)
                If Me._par_guar_id <> value Then
                    Me._par_guar_id = value
                End If
            End Set
        End Property

        Public Property Group_Num As String
            Get
                Return _Group_Num
            End Get
            Set(ByVal value As String)
                If Me._Group_Num <> value Then
                    Me._Group_Num = value
                End If
            End Set
        End Property

        Public Property Grp_Name As String
            Get
                Return _Grp_Name
            End Get
            Set(ByVal value As String)
                If Me._Grp_Name <> value Then
                    Me._Grp_Name = value
                End If
            End Set
        End Property

        Public Property LastName As String
            Get
                Return _LastName
            End Get
            Set(ByVal value As String)
                If Me._LastName <> value Then
                    Me._LastName = value
                End If
            End Set
        End Property

        Public Property FirstName As String
            Get
                Return _FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property

        Public Property Status As String
            Get
                Return _Status
            End Get
            Set(ByVal value As String)
                If Me._Status <> value Then
                    Me._Status = value
                End If
            End Set
        End Property

        Public Property Batch_Date As String
            Get
                Return _Batch_Date
            End Get
            Set(ByVal value As String)
                If Me._Batch_Date <> value Then
                    Me._Batch_Date = value
                End If
            End Set
        End Property

        Public Property ParentLetterRowCount As String
            Get
                Return _ParentLetterRowCount
            End Get
            Set(ByVal value As String)
                If Me._ParentLetterRowCount <> value Then
                    Me._ParentLetterRowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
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
    Public Shared Function GetRecordDependent(ByVal ParGuarId As String) As System.Collections.Generic.IList(Of Dependent)

        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim Dependent As New System.Collections.Generic.List(Of Dependent)
        Dim l_Dependent As New Dependent
        Dim ErrMsg As New OracleParameter
        Dim query As String = String.Empty
        Dim wsAccount As New wsAccount
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Dependent.ErrMsg = "Session Expired"
            Dependent.Add(l_Dependent)
            Return l_Dependent
        End If

        Try
            query = " SELECT                                                                                                                                          " &
                                        "   p.name                             lastName                                                                                 " &
                                        " , p.first_name      				firstName                                                                                 " &
                                        " , p.gender       				    Gender                                                                                    " &
                                        " , p.birth_date				        dob                                                                                          " &
                                        " , sc.description                   classType                                                                                  " &
                         " FROM                                                                                                                                              " &
                                        " parent_student_access                            psa                                                                       " &
                                        " JOIN students		                                s	    ON	    ( s.stu_id = psa.stu_id )                     " &
                                        " LEFT JOIN student_classifications         sc     ON      (sc.stu_class_id = s.stu_class_id)      " &
                                        " JOIN parties 		                                    p	    ON	    ( p.pty_id = s.pty_id )                       " &
                                        " JOIN portal_users	pu	 ON	( pu.pty_id = p.pty_id)		                                                        " &
                        " WHERE                                                                                                                                            " &
                                        " psa.par_guar_id = " & ParGuarId

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_Dependent = New Dependent
                l_Dependent.lastName = dr("lastName").ToString
                l_Dependent.firstName = dr("firstName").ToString

                If dr("Gender").ToString() = "M" Then
                    l_Dependent.Gender = "MALE"
                Else
                    l_Dependent.Gender = "FEMALE"
                End If
                If dr("dob").ToString() = "" Then
                    l_Dependent.dob = ""
                Else
                    l_Dependent.dob = Format(dr("dob"), "MM-dd-yyyy")
                End If
                l_Dependent.classType = dr("classType").ToString
                l_Dependent.ErrMsg = "SUCCESS"
                Dependent.Add(l_Dependent)
            Next

        Catch ex As Exception
            l_Dependent = New Dependent
            l_Dependent.ErrMsg = ex.Message.ToString.Replace("""", "'")
            Dependent.Add(l_Dependent)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return Dependent
    End Function

    Public Class Dependent

        Private _lastName As String
        Private _firstName As String
        Private _Gender As String
        Private _dob As String
        Private _classType As String
        Private _ErrMsg As String

        Public Property lastName As String
            Get
                Return _lastName
            End Get
            Set(ByVal value As String)
                If Me._lastName <> value Then
                    Me._lastName = value
                End If
            End Set
        End Property

        Public Property firstName As String
            Get
                Return _firstName
            End Get
            Set(ByVal value As String)
                If Me._firstName <> value Then
                    Me._firstName = value
                End If
            End Set
        End Property

        Public Property Gender As String
            Get
                Return _Gender
            End Get
            Set(ByVal value As String)
                If Me._Gender <> value Then
                    Me._Gender = value
                End If
            End Set
        End Property

        Public Property dob As String
            Get
                Return _dob
            End Get
            Set(ByVal value As String)
                If Me._dob <> value Then
                    Me._dob = value
                End If
            End Set
        End Property

        Public Property classType As String
            Get
                Return _classType
            End Get
            Set(ByVal value As String)
                If Me._classType <> value Then
                    Me._classType = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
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
    Public Shared Function GetSaveStatus(ByVal ParGuarId As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        If ParGuarId <> "" Then
            Try
                con.Open()
                Dim message As New OracleParameter
                Dim query As String = " BEGIN " &
                                                        " UPDATE " &
                                                                " parent_guardians " &
                                                         " SET " &
                                                                 " print_status = 'READY' " &
                                                         " WHERE " &
                                                                 " par_guar_id = :P_PAR_GUAR_ID ; " &
                                                                 " :P_MESSAGE := 'SUCCESS' ; " &
                                                       " EXCEPTION                                         " &
                                                            " WHEN OTHERS THEN                               " &
                                                                 " :P_MESSAGE := 'ERROR IN UPDATING : ' || SQLERRM ; " &
                                                                 " ROLLBACK ; " & _
                                                     " END ;"

                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_PAR_GUAR_ID", OracleType.Int32, 10).Value = ParGuarId
                message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                message.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(message)
                cmd.ExecuteNonQuery()
                message.Value = message.Value.ToString().Trim()
                If message.Value <> "SUCCESS" Then
                    result = "ERROR|" + message.Value.Replace("""", "'")
                End If

            Catch ex As Exception
                result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return result
    End Function

    Protected Sub rgParentLetter_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgParentLetter.ItemDataBound
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        If TypeOf e.Item Is GridDataItem Then
            If e.Item.ItemIndex >= 0 Then
                Dim lnkReprint As LinkButton = TryCast(dataItem.FindControl("lnkReprint"), LinkButton)
                lnkReprint.OnClientClick = String.Format("return lnkReprint_OnClientClick(this, {0});", e.Item.ItemIndex)
            End If
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class