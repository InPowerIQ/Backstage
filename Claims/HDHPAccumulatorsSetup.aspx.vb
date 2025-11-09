'=====================================================================================
'' Purpose : Setup the HDHP Accumulators .

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   10-Jun-2016           Initial(Revisit)
''
'' Freeda.S.N             18-April-2017         ClientSide Conversion
''
'' Sahimeenal K           26-Mar-2020           To change the datatype of oracleParameter VarChar to Char  
''
'' Mahalakshmi S          03-Sep-2021           Changed vendor label to ComboBox
''
'' Nandini R              27-Oct-2021           Changes made for View page(View HDHP Accumulator) in pageLoad and prerender events.
''
'' Nandini R              29-Oct-2021           Changes made in rgHDHPAccumulators_PreRender event.      
'===========================================================================================================

Imports System.IO
Imports Telerik.Web.UI
Imports System.Web
Imports System.Web.Services
Imports System.Collections.Generic
Imports System.Globalization
Imports System.Data.OracleClient
Imports System.Data

Partial Class Claims_HDHPAccumulatorsSetup
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If Request("Context") = "View" Then
            rgHDHPAccumulators.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            rgHDHPAccumulators.MasterTableView.Columns.FindByUniqueName("DeleteCommand").Visible = False
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetHDHPAccumulators(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of HDHPAccumulators)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daHDHPAcc As New OracleDataAdapter
        Dim dsHDHPAcc As New DataSet()
        Dim l_sortExpression As String, l_filterExp As String = ""
        Dim Query As String, filterExpVal As String
        Dim HDHPAccSet As New System.Collections.Generic.List(Of HDHPAccumulators)
        Dim l_HDHPAccumulators As HDHPAccumulators
        Dim fromRecNo, toRecNo As Integer
        Dim wsBackStage As New wsBackStage

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_HDHPAccumulators = New HDHPAccumulators
            l_HDHPAccumulators.ErrMsg = "Session Expired"
            HDHPAccSet.Add(l_HDHPAccumulators)
            Return HDHPAccSet
        End If

        For Each expression As GridFilterExpression In filterExpression
            filterExpVal = wsBackStage.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal.ToUpper
                Else
                    l_filterExp = " AND " + filterExpVal
                    l_filterExp = Replace(l_filterExp, "plan_num", "UPPER(plan_num)")
                End If
            End If
        Next

        If sortExpression <> "" Then
            l_sortExpression = " ORDER By " & sortExpression & " , hdhp_acc_id "
        Else
            l_sortExpression = "ORDER BY hdhp_acc_id " & ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            Query = " SELECT * FROM ( " & _
                                    " SELECT " & _
                                                    " q.* " & _
                                                    " , Count(*) OVER() HDHPAccumulatorsCnt" & _
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                    " FROM ( " & _
                                            " SELECT " & _
                                                       "  ha.hdhp_acc_id " & _
                                                       " , ha.grp_id " & _
                                                       " , gp.grp_num                             grp_num " & _
                                                       " , ha.pln_num                             plan_num" & _
                                                       " , ha.acc_id_ded " & _
                                                       " , acc_ded.acc_code	                      Deductable " & _
                                                       " , ha.apply_ded_fam_flag                  Ded_flag " & _
                                                       " , ha.acc_id_oop " & _
                                                       " , acc_oop.acc_code	                      OOP " & _
                                                       " , ha.apply_oop_fam_flag                  OOP_flag" & _
                                                       " , ha.acc_id_psl " & _
                                                       " , acc_psl.acc_code	                      psl " & _
                                                       " , ha.apply_psl_fam_flag                  psl_flag" & _
                                                       " , ha.acc_id_lmax " & _
                                                       " , acc_lmax.acc_code	                  life_max " & _
                                                       " , ha.vendor                              vendor " & _
                                                       " , ha.notes                               notes " & _
                                                       " , gp.name                                grpname " & _
                                            " FROM " & _
                                                      "  hdhp_accumulators ha " & _
                                                      " JOIN groups		gp		                  ON ( ha.grp_id = gp.grp_id ) " & _
                                                      " JOIN accumulators	acc_ded		          ON ( ha.acc_id_ded = acc_ded.acc_id ) " & _
                                                      " JOIN accumulators	acc_oop		          ON ( ha.acc_id_oop = acc_oop.acc_id ) " & _
                                                      " JOIN accumulators	acc_lmax	          ON ( ha.acc_id_lmax = acc_lmax.acc_id ) " & _
                                                      " LEFT JOIN accumulators	acc_psl		      ON ( ha.acc_id_psl = acc_psl.acc_id ) " & _
                                          " ) q WHERE  1 = 1 " & l_filterExp.ToUpper & _
                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(Query, con)
            daHDHPAcc.SelectCommand = cmd
            daHDHPAcc.Fill(dsHDHPAcc)

            For Each drHDHPAcc As DataRow In dsHDHPAcc.Tables(0).Rows
                l_HDHPAccumulators = New HDHPAccumulators
                l_HDHPAccumulators.hdhp_acc_id = drHDHPAcc("hdhp_acc_id").ToString
                l_HDHPAccumulators.grp_id = drHDHPAcc("grp_id").ToString
                l_HDHPAccumulators.grp_num = drHDHPAcc("grp_num").ToString
                l_HDHPAccumulators.plan_num = drHDHPAcc("plan_num").ToString
                l_HDHPAccumulators.acc_id_ded = drHDHPAcc("acc_id_ded").ToString
                l_HDHPAccumulators.Deductable = drHDHPAcc("Deductable").ToString
                l_HDHPAccumulators.Ded_flag = drHDHPAcc("Ded_flag").ToString
                l_HDHPAccumulators.acc_id_oop = drHDHPAcc("acc_id_oop").ToString
                l_HDHPAccumulators.OOP = drHDHPAcc("OOP").ToString
                l_HDHPAccumulators.OOP_flag = drHDHPAcc("OOP_flag").ToString
                l_HDHPAccumulators.acc_id_psl = drHDHPAcc("acc_id_psl").ToString
                If drHDHPAcc("psl").ToString <> "" Then
                    l_HDHPAccumulators.psl = drHDHPAcc("psl")
                Else
                    l_HDHPAccumulators.psl = " "
                End If
                l_HDHPAccumulators.psl_flag = drHDHPAcc("psl_flag").ToString
                l_HDHPAccumulators.acc_id_lmax = drHDHPAcc("acc_id_lmax").ToString
                l_HDHPAccumulators.life_max = drHDHPAcc("life_max").ToString
                l_HDHPAccumulators.vendor = drHDHPAcc("vendor").ToString
                If drHDHPAcc("notes").ToString <> "" Then
                    l_HDHPAccumulators.notes = drHDHPAcc("notes")
                Else
                    l_HDHPAccumulators.notes = " "
                End If
                l_HDHPAccumulators.grpname = drHDHPAcc("grpname").ToString
                l_HDHPAccumulators.RowCount = drHDHPAcc("HDHPAccumulatorsCnt").ToString
                l_HDHPAccumulators.ErrMsg = "SUCCESS"
                HDHPAccSet.Add(l_HDHPAccumulators)
            Next

        Catch ex As Exception
            l_HDHPAccumulators = New HDHPAccumulators
            l_HDHPAccumulators.ErrMsg = ex.Message.ToString.Replace("""", "'")
            HDHPAccSet.Add(l_HDHPAccumulators)
        Finally
            dsHDHPAcc.Clear()
            daHDHPAcc.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return HDHPAccSet
    End Function

    Public Class HDHPAccumulators
        Private _hdhp_acc_id As String
        Private _grp_id As String
        Private _grp_num As String
        Private _pln_num As String
        Private _acc_id_ded As String
        Private _Deductable As String
        Private _Ded_flag As String
        Private _acc_id_oop As String
        Private _OOP As String
        Private _OOP_flag As String
        Private _acc_id_psl As String
        Private _psl As String
        Private _psl_flag As String
        Private _acc_id_lmax As String
        Private _life_max As String
        Private _vendor As String
        Private _notes As String
        Private _grpname As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property hdhp_acc_id() As String
            Get
                Return Me._hdhp_acc_id
            End Get
            Set(value As String)
                If Me._hdhp_acc_id <> value Then
                    Me._hdhp_acc_id = value
                End If
            End Set
        End Property

        Public Property grp_id() As String
            Get
                Return Me._grp_id
            End Get
            Set(value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property grp_num() As String
            Get
                Return Me._grp_num
            End Get
            Set(value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property plan_num() As String
            Get
                Return Me._pln_num
            End Get
            Set(value As String)
                If Me._pln_num <> value Then
                    Me._pln_num = value
                End If
            End Set
        End Property

        Public Property acc_id_ded() As String
            Get
                Return Me._acc_id_ded
            End Get
            Set(value As String)
                If Me._acc_id_ded <> value Then
                    Me._acc_id_ded = value
                End If
            End Set
        End Property

        Public Property Deductable() As String
            Get
                Return Me._Deductable
            End Get
            Set(value As String)
                If Me._Deductable <> value Then
                    Me._Deductable = value
                End If
            End Set
        End Property

        Public Property Ded_flag() As String
            Get
                Return Me._Ded_flag
            End Get
            Set(value As String)
                If Me._Ded_flag <> value Then
                    Me._Ded_flag = value
                End If
            End Set
        End Property

        Public Property acc_id_oop() As String
            Get
                Return Me._acc_id_oop
            End Get
            Set(value As String)
                If Me._acc_id_oop <> value Then
                    Me._acc_id_oop = value
                End If
            End Set
        End Property

        Public Property OOP() As String
            Get
                Return Me._OOP
            End Get
            Set(value As String)
                If Me._OOP <> value Then
                    Me._OOP = value
                End If
            End Set
        End Property

        Public Property OOP_flag() As String
            Get
                Return Me._OOP_flag
            End Get
            Set(value As String)
                If Me._OOP_flag <> value Then
                    Me._OOP_flag = value
                End If
            End Set
        End Property

        Public Property acc_id_psl() As String
            Get
                Return Me._acc_id_psl
            End Get
            Set(value As String)
                If Me._acc_id_psl <> value Then
                    Me._acc_id_psl = value
                End If
            End Set
        End Property

        Public Property psl() As String
            Get
                Return Me._psl
            End Get
            Set(value As String)
                If Me._psl <> value Then
                    Me._psl = value
                End If
            End Set
        End Property

        Public Property psl_flag() As String
            Get
                Return Me._psl_flag
            End Get
            Set(value As String)
                If Me._psl_flag <> value Then
                    Me._psl_flag = value
                End If
            End Set
        End Property

        Public Property acc_id_lmax() As String
            Get
                Return Me._acc_id_lmax
            End Get
            Set(value As String)
                If Me._acc_id_lmax <> value Then
                    Me._acc_id_lmax = value
                End If
            End Set
        End Property

        Public Property life_max() As String
            Get
                Return Me._life_max
            End Get
            Set(value As String)
                If Me._life_max <> value Then
                    Me._life_max = value
                End If
            End Set
        End Property

        Public Property vendor() As String
            Get
                Return Me._vendor
            End Get
            Set(value As String)
                If Me._vendor <> value Then
                    Me._vendor = value
                End If
            End Set
        End Property

        Public Property notes() As String
            Get
                Return Me._notes
            End Get
            Set(value As String)
                If Me._notes <> value Then
                    Me._notes = value
                End If
            End Set
        End Property

        Public Property grpname() As String
            Get
                Return Me._grpname
            End Get
            Set(value As String)
                If Me._grpname <> value Then
                    Me._grpname = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-26-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUpdHDHPAccumulators(ByVal HDHPAccumulatorsXML As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection(l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim InsUpdQuery As String = " DECLARE " & _
                                                "   l_clob		  CLOB  ; " &
                                                " 	l_count  number ; " & _
                                              " BEGIN " & _
                                              " DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ;	" & _
                                              " l_clob := :P_HDHP_ACCUMULATORS_XML ; " & _
                                              " FOR rec IN " & _
                                              " ( " & _
                                                " SELECT " & _
                                                   " TRIM(EXTRACTVALUE(VALUE(X),'/hdhp_rec/mode'))				                                  rec_mode " & _
                                                   " , TRIM(EXTRACTVALUE(VALUE(X),'/hdhp_rec/hdhp_acc_id'))		                                  hdhp_acc_id " & _
                                                   " , TRIM(EXTRACTVALUE(VALUE(X),'/hdhp_rec/grp_id'))			                                  grp_id " & _
                                                   " , TRIM(EXTRACTVALUE(VALUE(X),'/hdhp_rec/pln_num'))			                                  pln_num " & _
                                                   " , TRIM(EXTRACTVALUE(VALUE(X),'/hdhp_rec/acc_id_ded'))		                                  acc_id_ded " & _
                                                   " , TRIM(EXTRACTVALUE(VALUE(X),'/hdhp_rec/apply_ded_fam_flag'))		                          apply_ded_fam_flag " & _
                                                   " , TRIM(EXTRACTVALUE(VALUE(X),'/hdhp_rec/acc_id_oop'))			                              acc_id_oop " & _
                                                   " , TRIM(EXTRACTVALUE(VALUE(X),'/hdhp_rec/apply_oop_fam_flag'))		                          apply_oop_fam_flag " & _
                                                   " , TRIM(EXTRACTVALUE(VALUE(X),'/hdhp_rec/acc_id_psl'))			                              acc_id_psl " & _
                                                   " , TRIM(EXTRACTVALUE(VALUE(X),'/hdhp_rec/apply_psl_fam_flag'))		                          apply_psl_fam_flag " & _
                                                   " , TRIM(EXTRACTVALUE(VALUE(X),'/hdhp_rec/acc_id_lmax'))			                              acc_id_lmax " & _
                                                   " , TRIM(EXTRACTVALUE(VALUE(X),'/hdhp_rec/vendor'))			                                  vendor " & _
                                                   " , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X),'/hdhp_rec/notes')))			  notes " & _
                                               " FROM " & _
                                                  " TABLE(XMLSEQUENCE(XMLTYPE(l_clob).extract('/hdhp_recs/hdhp_rec'))) X " & _
                                             " ) " & _
                                        " LOOP " & _
                                        " IF rec.rec_mode = 'INSERT' THEN " & _
                                             " INSERT INTO " & _
                                                  " hdhp_accumulators " & _
                                                    " ( " & _
                                                        " grp_id " & _
                                                        " , pln_num " & _
                                                        " , acc_id_ded " & _
                                                        " , apply_ded_fam_flag " & _
                                                        " , acc_id_oop " & _
                                                        " , apply_oop_fam_flag " & _
                                                        " , acc_id_psl " & _
                                                        " , apply_psl_fam_flag " & _
                                                        " , acc_id_lmax " & _
                                                        " , vendor " & _
                                                        " , notes " & _
                                                    " ) " & _
                                              " VALUES( " & _
                                                        " rec.grp_id " & _
                                                        " , rec.pln_num " & _
                                                        " , rec.acc_id_ded " & _
                                                        " , rec.apply_ded_fam_flag " & _
                                                        " , rec.acc_id_oop " & _
                                                        " , rec.apply_oop_fam_flag " & _
                                                        " , rec.acc_id_psl " & _
                                                        " , rec.apply_psl_fam_flag " & _
                                                        " , rec.acc_id_lmax " & _
                                                        " , rec.vendor " & _
                                                        " , rec.notes " & _
                                                        " ) ; " & _
                                 " ELSIF rec.rec_mode = 'UPDATE' THEN " & _
                                         " UPDATE " & _
                                                 " hdhp_accumulators " & _
                                         " SET " & _
                                                 " pln_num = rec.pln_num " & _
                                                 " , acc_id_ded = rec.acc_id_ded " & _
                                                 " , apply_ded_fam_flag = rec.apply_ded_fam_flag " & _
                                                 " , acc_id_oop = rec.acc_id_oop " & _
                                                 " , apply_oop_fam_flag = rec.apply_oop_fam_flag " & _
                                                 " , acc_id_psl = rec.acc_id_psl " & _
                                                 " , apply_psl_fam_flag = rec.apply_psl_fam_flag " & _
                                                 " , acc_id_lmax = rec.acc_id_lmax " & _
                                                 " , vendor = rec.vendor " & _
                                                 " , notes = rec.notes " & _
                                         " WHERE " & _
                                     " hdhp_acc_id = rec.hdhp_acc_id ; " & _
                      " ELSIF rec.rec_mode = 'DELETE' THEN " & _
                        " DELETE FROM hdhp_accumulators WHERE hdhp_acc_id = rec.hdhp_acc_id ; " & _
                      " END IF; " & _
                      " END LOOP; " & _
              " :P_MESSAGE := 'SUCCESS' ; " & _
         " Exception " & _
           " WHEN OTHERS THEN " & _
           " :P_MESSAGE := 'ERROR IN HDHP_ACCUMULATORS - ' || SQLERRM ; " & _
         " ROLLBACK ; " & _
         " END; "

            cmd = New OracleCommand(InsUpdQuery, con)
            cmd.Parameters.Add("P_HDHP_ACCUMULATORS_XML", OracleType.Clob).Value = HDHPAccumulatorsXML
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    '' Changes made for View page(View HDHP Accumulator) in pageLoad and prerender events On 10-27-2021 By Nandini R
    Protected Sub rgHDHPAccumulators_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgHDHPAccumulators.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgHDHPAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "HDHP Accumulator"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
            DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
            TryCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = False
            TryCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
