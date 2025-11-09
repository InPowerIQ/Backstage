'' Purpose : To  Reinsurance/Adjust the Reinsurance

''     Who                        When                 What  
''  ----------                 -----------          ----------
''  Palani                      07-Dec-2015           Initial
''
''  Vijaya Vaishnavi.J.M        30-Jan-2017           Revisit
''
''  Vijaya Vaishnavi.J.M        18-Apr-2017           Client Conversion
''  
''  Saranya R                    21-Jul-2017           To fix the issue in rdpBilStartDate_OnValueChanged and rdpBilEndDate_OnValueChanged
''
''  Madan                        27-Mar-2020           Data type changed from varchar to char - Cloud Migration

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.Collections.Generic

Partial Class Reinsurance_ReinsAdjustments

    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbGroup As RadComboBox = TryCast(GroupForGrid.FindControl("rcbGroup"), RadComboBox)
        If Not Page.IsPostBack Then
            rcbGroup.Focus()
        End If
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroupClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_ClientDropDownClosed"
        rcbGroup.OnClientDropDownOpening = "rcbGroup_ClientDropDownOpening"
        TryCast(GroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "N"

    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetReinsAgg(ByVal GroupId As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal filterExpressionSQL As String, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ReinsAggrement)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daReinsAgg As New OracleDataAdapter
        Dim dsReinsAgg As New DataSet()
        Dim l_sortExpression As String
        Dim Query, filterExpression As String
        Dim ReinsAggList As New System.Collections.Generic.List(Of ReinsAggrement)
        Dim l_ReinsAgg As New ReinsAggrement
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ReinsAgg = New ReinsAggrement
            l_ReinsAgg.ErrMsg = "Session Expired"
            ReinsAggList.Add(l_ReinsAgg)
            Return l_ReinsAgg
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ", rag_id "
        Else
            l_sortExpression = " ORDER BY incurred_term_date desc nulls first, incurred_effective_date, rag_id "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "incurred_effective_date" Or expression.FieldName = "incurred_term_date" Or expression.FieldName = "paid_effective_date" Or expression.FieldName = "paid_term_date" Or expression.FieldName = "eff_date" Or expression.FieldName = "termi_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpression = wsBackStage.GetFilterExpression(expression)
            If filterExpression <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpression.ToUpper
            End If
        Next

        Try
            Query = " SELECT * FROM ( " & _
                                    " SELECT " & _
                                                    " q.* " & _
                                                    " , Count(*) OVER() ReinsAggCnt" & _
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                    " FROM ( " & _
                                                " SELECT " & _
                                                         " rg.rag_id " & _
                                                         " , rg.try_id " & _
                                                         " , rg.policy_num " & _
                                                         " , rg.incurred_effective_date " & _
                                                         " , rg.incurred_term_date " & _
                                                         " , rg.paid_effective_date " & _
                                                         " , rg.paid_term_date	 " & _
                                                         " , t.description " & _
                                                         " , (SELECT pty.name FROM parties pty WHERE pty.pty_id = t.pty_id) carriername" & _
                                                         " , t.effective_date   eff_date" & _
                                                         " , t.termination_date  termi_date" & _
                                                    " FROM " & _
                                                         " reins_agreements rg	 " & _
                                                         " LEFT JOIN Treaties t ON ( t.try_id = rg.try_id ) " & _
                                                    " WHERE " & _
                                                         " rg.grp_id = " & GroupId & _
                                                    " AND 	rg.rag_type = 'AGG' " & _
                                                    " ORDER BY " & _
                                                        " rg.incurred_term_date desc nulls first " & _
                                                        " , rg.incurred_effective_date " & _
                                         " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(Query, con)
            daReinsAgg.SelectCommand = cmd
            daReinsAgg.Fill(dsReinsAgg)

            For Each drReinsAgg As DataRow In dsReinsAgg.Tables(0).Rows
                l_ReinsAgg = New ReinsAggrement
                l_ReinsAgg.rag_id = drReinsAgg("rag_id").ToString
                l_ReinsAgg.try_id = drReinsAgg("try_id").ToString
                l_ReinsAgg.policy_num = drReinsAgg("policy_num").ToString
                If drReinsAgg("incurred_effective_date").ToString <> "" Then
                    l_ReinsAgg.incurred_effective_date = Format(drReinsAgg("incurred_effective_date"), "MM-dd-yyyy")
                End If

                If drReinsAgg("incurred_term_date").ToString <> "" Then
                    l_ReinsAgg.incurred_term_date = Format(drReinsAgg("incurred_term_date"), "MM-dd-yyyy")
                End If

                If drReinsAgg("paid_effective_date").ToString <> "" Then
                    l_ReinsAgg.paid_effective_date = Format(drReinsAgg("paid_effective_date"), "MM-dd-yyyy")
                End If

                If drReinsAgg("paid_term_date").ToString <> "" Then
                    l_ReinsAgg.paid_term_date = Format(drReinsAgg("paid_term_date"), "MM-dd-yyyy")
                End If

                l_ReinsAgg.description = drReinsAgg("description").ToString
                l_ReinsAgg.carriername = drReinsAgg("carriername").ToString

                If drReinsAgg("eff_date").ToString <> "" Then
                    l_ReinsAgg.eff_date = Format(drReinsAgg("eff_date"), "MM-dd-yyyy")
                End If

                If drReinsAgg("termi_date").ToString <> "" Then
                    l_ReinsAgg.termi_date = Format(drReinsAgg("termi_date"), "MM-dd-yyyy")
                End If
                l_ReinsAgg.RowCount = drReinsAgg("ReinsAggCnt").ToString
                l_ReinsAgg.ErrMsg = "SUCCESS"
                ReinsAggList.Add(l_ReinsAgg)
            Next
        Catch ex As Exception
            l_ReinsAgg = New ReinsAggrement
            l_ReinsAgg.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ReinsAggList.Add(l_ReinsAgg)
        Finally
            dsReinsAgg.Clear()
            daReinsAgg.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ReinsAggList
    End Function

    Public Class ReinsAggrement
        Private _rag_id As String
        Private _try_id As String
        Private _policy_num As String
        Private _incurred_effective_date As String
        Private _incurred_term_date As String
        Private _paid_effective_date As String
        Private _paid_term_date As String
        Private _description As String
        Private _carriername As String
        Private _eff_date As String
        Private _termi_date As String
        Private _RowCount As String
        Private _ErrMsg As String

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

        Public Property policy_num() As String
            Get
                Return Me._policy_num
            End Get
            Set(ByVal value As String)
                If Me._policy_num <> value Then
                    Me._policy_num = value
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

        Public Property carriername() As String
            Get
                Return Me._carriername
            End Get
            Set(ByVal value As String)
                If Me._carriername <> value Then
                    Me._carriername = value
                End If
            End Set
        End Property

        Public Property eff_date() As String
            Get
                Return Me._eff_date
            End Get
            Set(ByVal value As String)
                If Me._eff_date <> value Then
                    Me._eff_date = value
                End If
            End Set
        End Property

        Public Property termi_date() As String
            Get
                Return Me._termi_date
            End Get
            Set(ByVal value As String)
                If Me._termi_date <> value Then
                    Me._termi_date = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAttachPoint(ByVal Rag_Id As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal filterExpressionSQL As String, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ReinsAttachPoint)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daAttachPoint As New OracleDataAdapter
        Dim dsAttachPoint As New DataSet()
        Dim l_sortExpression As String
        Dim Query, filterExpression As String
        Dim AttachPointList As New System.Collections.Generic.List(Of ReinsAttachPoint)
        Dim l_AttachPoint As New ReinsAttachPoint
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_AttachPoint = New ReinsAttachPoint
            l_AttachPoint.ErrMsg = "Session Expired"
            AttachPointList.Add(l_AttachPoint)
            Return l_AttachPoint
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ", rapa_id "
        Else
            l_sortExpression = " ORDER BY rep_loc_code, bil_period_start_date, rapa_id "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1


        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "bil_period_start_date" Or expression.FieldName = "bil_period_end_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpression = wsBackStage.GetFilterExpression(expression)
            If filterExpression <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpression.ToUpper
            End If
        Next

        Try
            Query = " SELECT * FROM ( " & _
                                    " SELECT " & _
                                                    " q.* " & _
                                                    " , Count(*) OVER() ReinsAttachPointCnt" & _
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                    " FROM ( " & _
                                                " SELECT " & _
                                                             " rapa.rapa_id " & _
                                                             " , rl.rep_loc_code        rep_loc_code" & _
                                                             " , rl.description " & _
                                                             " , rapa.bil_period_start_date " & _
                                                             " , rapa.bil_period_end_date " & _
                                                             " , rapa.amount " & _
                                                             " , rapa.memo " & _
                                                             " , rapa.rep_loc_id " & _
                                                             " , rag_id " & _
                                                    " FROM " & _
                                                             " REINS_AGREEMENT_PREV_ATTACH rapa " & _
                                                             " JOIN REPORTING_LOCATIONS  rl ON ( rl.REP_LOC_ID = rapa.REP_LOC_ID ) " & _
                                                    " WHERE " & _
                                                             " rapa.rag_id = " & Rag_Id & _
                                                    " ORDER BY " & _
                                                             " rl.rep_loc_code, rapa.bil_period_start_date " & _
                                        " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(Query, con)
            daAttachPoint.SelectCommand = cmd
            daAttachPoint.Fill(dsAttachPoint)

            For Each drAttachPoint As DataRow In dsAttachPoint.Tables(0).Rows
                l_AttachPoint = New ReinsAttachPoint
                l_AttachPoint.rapa_id = drAttachPoint("rapa_id").ToString
                l_AttachPoint.rep_loc_code = drAttachPoint("rep_loc_code").ToString
                l_AttachPoint.description = drAttachPoint("description").ToString

                If drAttachPoint("bil_period_start_date").ToString <> "" Then
                    l_AttachPoint.bil_period_start_date = Format(drAttachPoint("bil_period_start_date"), "MM-dd-yyyy")
                End If

                If drAttachPoint("bil_period_end_date").ToString <> "" Then
                    l_AttachPoint.bil_period_end_date = Format(drAttachPoint("bil_period_end_date"), "MM-dd-yyyy")
                End If
                l_AttachPoint.amount = String.Format("{0:n2}", drAttachPoint("amount"))
                l_AttachPoint.memo = drAttachPoint("memo").ToString
                l_AttachPoint.rep_loc_id = drAttachPoint("rep_loc_id").ToString
                l_AttachPoint.rag_id = drAttachPoint("rag_id").ToString
                l_AttachPoint.RowCount = drAttachPoint("ReinsAttachPointCnt").ToString
                l_AttachPoint.ErrMsg = "SUCCESS"
                AttachPointList.Add(l_AttachPoint)
            Next
        Catch ex As Exception
            l_AttachPoint = New ReinsAttachPoint
            l_AttachPoint.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AttachPointList.Add(l_AttachPoint)
        Finally
            dsAttachPoint.Clear()
            daAttachPoint.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AttachPointList
    End Function

    Public Class ReinsAttachPoint
        Private _rapa_id As String
        Private _rep_loc_code As String
        Private _description As String
        Private _bil_period_start_date As String
        Private _bil_period_end_date As String
        Private _amount As String
        Private _memo As String
        Private _rep_loc_id As String
        Private _rag_id As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property rapa_id() As String
            Get
                Return Me._rapa_id
            End Get
            Set(ByVal value As String)
                If Me._rapa_id <> value Then
                    Me._rapa_id = value
                End If
            End Set
        End Property

        Public Property rep_loc_code() As String
            Get
                Return Me._rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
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

        Public Property bil_period_start_date() As String
            Get
                Return Me._bil_period_start_date
            End Get
            Set(ByVal value As String)
                If Me._bil_period_start_date <> value Then
                    Me._bil_period_start_date = value
                End If
            End Set
        End Property

        Public Property bil_period_end_date() As String
            Get
                Return Me._bil_period_end_date
            End Get
            Set(ByVal value As String)
                If Me._bil_period_end_date <> value Then
                    Me._bil_period_end_date = value
                End If
            End Set
        End Property

        Public Property amount() As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property

        Public Property memo() As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
                End If
            End Set
        End Property

        Public Property rep_loc_id() As String
            Get
                Return Me._rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUpdDelAttachPoint(ByVal AttachPointXML As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection(l_constr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim InsUpdQuery As String = " DECLARE " & _
                                                " l_clob		CLOB  ; " & _
                                        " BEGIN " & _
                                        " 	DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ;	" & _
                                         "   l_clob := :P_REINS_ADJ_XML ; " & _
                                            " FOR reins_rec IN " & _
                                                            " ( " & _
                                                                    " SELECT " & _
                                                                            " TRIM(EXTRACTVALUE(VALUE(X),'/reins_agr/rein_mode'))                                       rein_mode " & _
                                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'/reins_agr/rapa_id'))                                       rapa_id " & _
                                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'/reins_agr/bill_period_start_date'))                        bill_per_start_dt " & _
                                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'/reins_agr/bill_period_end_date'))                          bill_per_end_dt " & _
                                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'/reins_agr/amount'))                                        amount " & _
                                                                            " , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X),'/reins_agr/memo')))          memo " & _
                                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'/reins_agr/rep_loc_id'))                                    rep_loc_id " & _
                                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'/reins_agr/rag_id'))                                        rag_id " & _
                                                                    " FROM " & _
                                                                            " TABLE(XMLSequence(XMLTYPE(l_clob).extract('/reins_adj/reins_agr'))) X " & _
                                                            " ) " & _
                                            " LOOP " & _
                                                    " IF reins_rec.rein_mode = 'INSERT' THEN " & _
                                                                    " INSERT INTO  " & _
                                                                        " reins_agreement_prev_attach( " & _
                                                                                    " bil_period_start_date " & _
                                                                                    " , bil_period_end_date " & _
                                                                                    " , amount " & _
                                                                                    " , memo " & _
                                                                                    " , rep_loc_id " & _
                                                                                    " , rag_id " & _
                                                                                    " ) " & _
                                                                    " VALUES " & _
                                                                                    " ( " & _
                                                                                    " reins_rec.bill_per_start_dt " & _
                                                                                    " , reins_rec.bill_per_end_dt " & _
                                                                                    " , reins_rec.amount " & _
                                                                                    " , reins_rec.memo " & _
                                                                                    " , reins_rec.rep_loc_id " & _
                                                                                    " , reins_rec.rag_id " & _
                                                                                    " ) ; " & _
                                                    " ELSIF reins_rec.rein_mode = 'UPDATE' THEN " & _
                                                                    " UPDATE " & _
                                                                                    " reins_agreement_prev_attach " & _
                                                                    " SET " & _
                                                                                    " bil_period_start_date = reins_rec.bill_per_start_dt " & _
                                                                                    " , bil_period_end_date = reins_rec.bill_per_end_dt " & _
                                                                                    " , amount = reins_rec.amount " & _
                                                                                    " , memo = reins_rec.memo " & _
                                                                                    " , rep_loc_id = reins_rec.rep_loc_id " & _
                                                                    " WHERE " & _
                                                                                    " rapa_id = reins_rec.rapa_id ;  " & _
                                                    " ELSIF reins_rec.rein_mode = 'DELETE' THEN " & _
                                                                    " DELETE FROM reins_agreement_prev_attach WHERE rapa_id = reins_rec.rapa_id ;  " & _
                                                    " END IF ; " & _
                                            " END LOOP; " & _
                                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                            " EXCEPTION " & _
                                                " WHEN OTHERS THEN " & _
                                                    " :P_MESSAGE := 'ERROR IN REINS_AGREEMENT_PREV_ATTACH - '|| SQLERRM ; " & _
                                                " ROLLBACK; " & _
                                    " END ; "

            cmd = New OracleCommand(InsUpdQuery, con)
            cmd.Parameters.Add("P_REINS_ADJ_XML", OracleType.Clob).Value = AttachPointXML
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            result = ErrMsg.Value.ToString().Trim()
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBillEndDate(ByVal Bil_EndDate As String) As String
        Dim Query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_Connstr As New ConnString
        Dim GetEndDate As New OracleParameter
        Dim ErrMsg As New OracleParameter
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = (l_Connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            Query = " BEGIN " & _
                            " IF TO_CHAR(:P_BIL_PERIOD_START_DATE, 'DD') = '01' THEN " & _
                                " :P_BILL_PERIOD_END_DATE := LAST_DAY(:P_BIL_PERIOD_START_DATE); " & _
                            " ELSE " & _
                                " :P_BILL_PERIOD_END_DATE := ADD_MONTHS(:P_BIL_PERIOD_START_DATE,1) - 1; " & _
                            " END IF; " & _
                            " :P_MESSAGE := 'SUCCESS'; " & _
                      " EXCEPTION " & _
                         " WHEN OTHERS THEN " & _
                             " :P_MESSAGE := SQLERRM; " & _
                      " END; "
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BIL_PERIOD_START_DATE", OracleType.DateTime).Value = Bil_EndDate
            GetEndDate = New OracleParameter("P_BILL_PERIOD_END_DATE", OracleType.DateTime)
            GetEndDate.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(GetEndDate)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
            Else
                result = result + "|" + GetEndDate.Value
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString().Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRepLoc(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim combodata As New RadComboBoxData()
        Dim itemdata As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String = ""
        Dim l_connstr As New ConnString
        Dim grp_id As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Session Expired"
            itemdata.Value = "0"
            result.Add(itemdata)
            combodata.Items = result.ToArray()
            Return combodata
        End If

        If context("grp_id").ToString <> "" Then
            grp_id = context("grp_id").ToString
        Else
            grp_id = "NULL"
        End If

        query = "SELECT" & _
                    " rl.rep_loc_id             rep_loc_id " & _
                    " , rl.rep_loc_code         rep_loc_code " & _
                    " , rl.description          description " & _
                    " , g.grp_num               grp_num " & _
                    " , g.name                  name " & _
                " FROM " & _
                    " groups                    g " & _
                    " JOIN reporting_locations  rl ON ( rl.grp_id = g.grp_id ) " & _
                " WHERE " & _
                    " rl.grp_id = " & grp_id &
                    "AND billable_flag = 'Y' " & _
                " ORDER BY rl.rep_loc_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim dareploc As New OracleDataAdapter(cmd)
        Dim dtreploc As New DataTable()

        Try
            con.Open()
            dareploc.Fill(dtreploc)

            For Each dtRow As DataRow In dtreploc.Rows
                itemdata = New RadComboBoxItemData()
                itemdata.Text = dtRow("rep_loc_code").ToString()
                itemdata.Value = dtRow("rep_loc_id").ToString()
                itemdata.Attributes("rep_loc_code") = dtRow("rep_loc_code").ToString()
                itemdata.Attributes("description") = dtRow("description").ToString()
                itemdata.Attributes("grp_num") = dtRow("grp_num").ToString()
                itemdata.Attributes("name") = dtRow("name").ToString()
                result.Add(itemdata)
            Next
            combodata.Items = result.ToArray()
        Catch ex As Exception
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Error"
            itemdata.Value = "0"
            itemdata.Attributes("ErrorMsg") = ex.Message.ToString.Replace("""", "'")
            result.Add(itemdata)
            combodata.Items = result.ToArray()
        Finally
            dtreploc.Dispose()
            dareploc.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
