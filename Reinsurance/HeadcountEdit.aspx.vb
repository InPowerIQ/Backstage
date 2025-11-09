'' Purpose : To  Reinsurance/Headcount Edit

''      Who                   When                What  
''   ----------             -----------           -------
''  Palani                  10-29-2015           Initial
''
''  Vijaya Vaishnavi.J.M    12-28-2016           Revisit
''
''  Saranya. A              04-28-2017           Client side conversion
''
''  Malathy                 09-25-2017           Alignment changes- Changed row height 
''
''  Rubina A,                01-20-2020           Changed Report Calling Path via New Web Service(Rdf to Trdx Report Conversion).
'' Yohapriya S
''======================================================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.Data.OracleClient
Imports System.IO
Imports System.Collections.Generic

Partial Class Reinsurance_HeadcountEdit
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        TryCast(ucGroupForGrid1.FindControl("hfGrpUniversity"), HiddenField).Value = "N"
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid1.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "Group_SelectedIndexChanged"
        rcbGroup.OnClientTextChange = "rcbGroup_OnClientTextChange"

        rcbGroup.Focus()
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindAggreegate(ByVal P_GRP_ID As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Aggreegate)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim AggreegateList As New System.Collections.Generic.List(Of Aggreegate)
        Dim Aggreegate As New Aggreegate
        Dim l_connstr As New ConnString
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "effective_date" Or expression.FieldName = "termination_date" Or expression.FieldName = "incurred_effective_date" Or expression.FieldName = "incurred_term_date" Or expression.FieldName = "paid_effective_date" Or expression.FieldName = "paid_term_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY rag_type, incurred_term_date desc NULLS FIRST,incurred_effective_date "
        End If

        If HttpContext.Current.Session("username") Is Nothing Then
            Aggreegate = New Aggreegate
            Aggreegate.ErrMsg = "Session Expired"
            AggreegateList.Add(Aggreegate)
            Return AggreegateList
        End If

        con.Open()

        Try
            Dim query As String = " SELECT     " & _
                                                " q.*     " & _
                                                " , Count(*) OVER() AggCnt" &
                                                " , ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                        " FROM  " & _
                                                " (   " & _
                                                        " SELECT " & _
                                                                "  rag.rag_id " & _
                                                                " , rag.rag_type                                                            rag_type " & _
                                                                " , try.description                                                         try_desc  " & _
                                                                " , (SELECT pty.name FROM parties pty WHERE pty.pty_id = try.pty_id)        carrier_name " & _
                                                                " , try.effective_date                                                      effective_date " & _
                                                                " , try.termination_date                                                    termination_date " & _
                                                                " , rag.policy_num                                                          policy_num " & _
                                                                " , rag.incurred_effective_date                                             incurred_effective_date  " & _
                                                                " , rag.incurred_term_date                                                  incurred_term_date" & _
                                                                " , rag.paid_effective_date                                                 paid_effective_date " & _
                                                                " , rag.paid_term_date                                                      paid_term_date  " & _
                                                        " FROM " & _
                                                                " reins_agreements rag " & _
                                                                " JOIN treaties try ON (try.try_id = rag.try_id) " & _
                                                        " WHERE  " & _
                                                                " rag.grp_id = " & P_GRP_ID & _
                                                                " AND rag.rag_type = 'AGG'" & _
                                                " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each drGrps As DataRow In ds.Tables(0).Rows
                Aggreegate = New Aggreegate
                Aggreegate.rag_id = drGrps("rag_id").ToString
                Aggreegate.rag_type = drGrps("rag_type").ToString
                Aggreegate.try_desc = drGrps("try_desc").ToString
                Aggreegate.carrier_name = drGrps("carrier_name").ToString
                If drGrps("effective_date").ToString <> "" Then
                    Aggreegate.effective_date = Format(drGrps("effective_date"), "MM-dd-yyyy").ToUpper
                End If
                If drGrps("termination_date").ToString <> "" Then
                    Aggreegate.termination_date = Format(drGrps("termination_date"), "MM-dd-yyyy").ToUpper
                End If
                Aggreegate.policy_num = drGrps("policy_num").ToString
                If drGrps("incurred_effective_date").ToString <> "" Then
                    Aggreegate.incurred_effective_date = Format(drGrps("incurred_effective_date"), "MM-dd-yyyy").ToUpper
                End If
                If drGrps("incurred_term_date").ToString <> "" Then
                    Aggreegate.incurred_term_date = Format(drGrps("incurred_term_date"), "MM-dd-yyyy").ToUpper
                End If
                If drGrps("paid_effective_date").ToString <> "" Then
                    Aggreegate.paid_effective_date = Format(drGrps("paid_effective_date"), "MM-dd-yyyy").ToUpper
                End If
                If drGrps("paid_term_date").ToString <> "" Then
                    Aggreegate.paid_term_date = Format(drGrps("paid_term_date"), "MM-dd-yyyy").ToUpper
                End If
                Aggreegate.RowCount = drGrps("AggCnt").ToString
                Aggreegate.ErrMsg = "SUCCESS"
                AggreegateList.Add(Aggreegate)
            Next
        Catch ex As Exception
            Aggreegate = New Aggreegate
            Aggreegate.ErrMsg = ex.Message.Replace("""", "'")
            AggreegateList.Add(Aggreegate)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return AggreegateList
    End Function

    Public Class Aggreegate
        Private _rag_id As String
        Private _rag_type As String
        Private _try_desc As String
        Private _carrier_name As String
        Private _effective_date As String
        Private _termination_date As String
        Private _policy_num As String
        Private _incurred_effective_date As String
        Private _incurred_term_date As String
        Private _paid_effective_date As String
        Private _paid_term_date As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property rag_id As String
            Get
                Return Me._rag_id
            End Get
            Set(ByVal value As String)
                If Me._rag_id <> value Then
                    Me._rag_id = value
                End If
            End Set
        End Property

        Public Property rag_type As String
            Get
                Return Me._rag_type
            End Get
            Set(ByVal value As String)
                If Me._rag_type <> value Then
                    Me._rag_type = value
                End If
            End Set
        End Property

        Public Property try_desc As String
            Get
                Return Me._try_desc
            End Get
            Set(ByVal value As String)
                If Me._try_desc <> value Then
                    Me._try_desc = value
                End If
            End Set
        End Property

        Public Property carrier_name As String
            Get
                Return Me._carrier_name
            End Get
            Set(ByVal value As String)
                If Me._carrier_name <> value Then
                    Me._carrier_name = value
                End If
            End Set
        End Property

        Public Property effective_date As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property termination_date As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property

        Public Property policy_num As String
            Get
                Return Me._policy_num
            End Get
            Set(ByVal value As String)
                If Me._policy_num <> value Then
                    Me._policy_num = value
                End If
            End Set
        End Property

        Public Property incurred_effective_date As String
            Get
                Return Me._incurred_effective_date
            End Get
            Set(ByVal value As String)
                If Me._incurred_effective_date <> value Then
                    Me._incurred_effective_date = value
                End If
            End Set
        End Property

        Public Property incurred_term_date As String
            Get
                Return Me._incurred_term_date
            End Get
            Set(ByVal value As String)
                If Me._incurred_term_date <> value Then
                    Me._incurred_term_date = value
                End If
            End Set
        End Property

        Public Property paid_effective_date As String
            Get
                Return Me._paid_effective_date
            End Get
            Set(ByVal value As String)
                If Me._paid_effective_date <> value Then
                    Me._paid_effective_date = value
                End If
            End Set
        End Property

        Public Property paid_term_date As String
            Get
                Return Me._paid_term_date
            End Get
            Set(ByVal value As String)
                If Me._paid_term_date <> value Then
                    Me._paid_term_date = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property

    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindReportPeriod(ByVal P_RAG_ID As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ReportPeriod)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim ReportPeriodList As New System.Collections.Generic.List(Of ReportPeriod)
        Dim ReportPeriod As New ReportPeriod
        Dim l_connstr As New ConnString
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "start_date" Or expression.FieldName = "end_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If

            If filterExpressionVal <> "" Then
                l_filterExpression = Replace(l_filterExpression, "description", "UPPER(description)")
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY display_order "
        End If

        If HttpContext.Current.Session("username") Is Nothing Then
            ReportPeriod = New ReportPeriod
            ReportPeriod.ErrMsg = "Session Expired"
            ReportPeriodList.Add(ReportPeriod)
            Return ReportPeriodList
        End If

        con.Open()

        Try
            Dim query As String = " SELECT     " & _
                                                " q.*     " & _
                                                " , Count(*) OVER() ReportPeriodCnt" &
                                                " , ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                        " FROM  " & _
                                                " (   " & _
                                                        " SELECT " & _
                                                                "  rarp.rrp_id " & _
                                                                ", rarp.display_order        display_order " & _
                                                                ", rarp.start_date           start_date " & _
                                                                ", rarp.end_date             end_date " & _
                                                                ", rarp.description          description" & _
                                                        " FROM " & _
                                                                " reins_agreement_rep_periods rarp " & _
                                                        " WHERE  " & _
                                                                " rarp.rag_id = " & P_RAG_ID & _
                                                " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each drGrps As DataRow In ds.Tables(0).Rows
                ReportPeriod = New ReportPeriod
                ReportPeriod.rrp_id = drGrps("rrp_id").ToString
                ReportPeriod.display_order = drGrps("display_order").ToString

                If drGrps("start_date").ToString <> "" Then
                    ReportPeriod.start_date = Format(drGrps("start_date"), "MM-dd-yyyy").ToUpper
                End If

                If drGrps("end_date").ToString <> "" Then
                    ReportPeriod.end_date = Format(drGrps("end_date"), "MM-dd-yyyy").ToUpper
                End If

                ReportPeriod.description = drGrps("description").ToString
                ReportPeriod.RowCount = drGrps("ReportPeriodCnt").ToString
                ReportPeriod.ErrMsg = "SUCCESS"
                ReportPeriodList.Add(ReportPeriod)
            Next
        Catch ex As Exception
            ReportPeriod = New ReportPeriod
            ReportPeriod.ErrMsg = ex.Message.Replace("""", "'")
            ReportPeriodList.Add(ReportPeriod)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return ReportPeriodList
    End Function

    Public Class ReportPeriod
        Private _rrp_id As String
        Private _display_order As String
        Private _end_date As String
        Private _start_date As String
        Private _description As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property rrp_id As String
            Get
                Return Me._rrp_id
            End Get
            Set(ByVal value As String)
                If Me._rrp_id <> value Then
                    Me._rrp_id = value
                End If
            End Set
        End Property

        Public Property display_order As String
            Get
                Return Me._display_order
            End Get
            Set(ByVal value As String)
                If Me._display_order <> value Then
                    Me._display_order = value
                End If
            End Set
        End Property

        Public Property end_date As String
            Get
                Return Me._end_date
            End Get
            Set(ByVal value As String)
                If Me._end_date <> value Then
                    Me._end_date = value
                End If
            End Set
        End Property

        Public Property start_date As String
            Get
                Return Me._start_date
            End Get
            Set(ByVal value As String)
                If Me._start_date <> value Then
                    Me._start_date = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

        Public Property RowCount As String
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
    Public Shared Function BindHeadCount(ByVal P_RRP_ID As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of HeadCount)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim HeadCountList As New System.Collections.Generic.List(Of HeadCount)
        Dim HeadCount As New HeadCount
        Dim query As String = String.Empty
        Dim l_connstr As New ConnString
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "effective_date" Or expression.FieldName = "termination_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY rep_loc_code, pln_typ_code, pln_num, termination_date desc NULLS FIRST, effective_date, cvg_typ_code"
        End If

        If HttpContext.Current.Session("username") Is Nothing Then
            HeadCount = New HeadCount
            HeadCount.ErrMsg = "Session Expired"
            HeadCountList.Add(HeadCount)
            Return HeadCountList
        End If

        con.Open()

        Try
            query = " SELECT     " & _
                        " q.*     " & _
                              " , ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                              " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                    " FROM  " & _
                            " (   " & _
                                    " SELECT " & _
                                                " rh.rap_id " & _
                                                " ,rh.rhc_id " & _
                                                " ,rh.rrp_id " & _
                                                " ,rh.cnt " & _
                                                " ,rap.amount " & _
                                                " ,p.pln_num " & _
                                                " ,p.description         PlanDescription " & _
                                                " ,p.effective_date " & _
                                                " ,p.termination_date " & _
                                                " ,pt.pln_typ_code " & _
                                                " ,ct.cvg_typ_code " & _
                                                " ,ct.description         covtyp_description " & _
                                                " ,rl.rep_loc_code " & _
                                                " ,rl.description          reploc_description " & _
                                    " FROM " & _
                                                " reins_headcounts	rh " & _
                                                " join reins_attachment_points rap  on (rh.rap_id = rap.rap_id) " & _
                                                " join plan_coverage_types   pct	on (rap.pln_cvg_id = pct.pln_cvg_id) " & _
                                                " join plans p				        on (pct.pln_id = p.pln_id) " & _
                                                " join plan_types	pt			    on (p.pln_typ_id = pt.pln_typ_id) " & _
                                                " join coverage_types ct			on (pct.cvg_typ_id = ct.cvg_typ_id) " & _
                                                " join reporting_locations rl		on (rl.rep_loc_id = rap.rep_loc_id) " & _
                                    " WHERE  " & _
                                               " rh.rrp_id = " & P_RRP_ID & _
                          " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each drHeadcnt As DataRow In ds.Tables(0).Rows
                HeadCount = New HeadCount
                HeadCount.rhc_id = drHeadcnt("rhc_id").ToString
                HeadCount.rep_loc_code = drHeadcnt("rep_loc_code").ToString
                HeadCount.pln_typ_code = drHeadcnt("pln_typ_code").ToString
                HeadCount.pln_num = drHeadcnt("pln_num").ToString
                HeadCount.cvg_typ_code = drHeadcnt("cvg_typ_code").ToString
                HeadCount.cnt = drHeadcnt("cnt").ToString
                HeadCount.amount = drHeadcnt("amount").ToString
                HeadCount.PlanDescription = drHeadcnt("PlanDescription").ToString

                If drHeadcnt("effective_date").ToString <> "" Then
                    HeadCount.effective_date = Format(drHeadcnt("effective_date"), "MM-dd-yyyy").ToUpper
                End If

                If drHeadcnt("termination_date").ToString <> "" Then
                    HeadCount.termination_date = Format(drHeadcnt("termination_date"), "MM-dd-yyyy").ToUpper
                End If

                HeadCount.reploc_description = drHeadcnt("reploc_description").ToString
                HeadCount.covtyp_description = drHeadcnt("covtyp_description").ToString

                HeadCount.ErrMsg = "SUCCESS"
                HeadCountList.Add(HeadCount)
            Next
        Catch ex As Exception
            HeadCount = New HeadCount
            HeadCount.ErrMsg = ex.Message.Replace("""", "'")
            HeadCountList.Add(HeadCount)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return HeadCountList
    End Function

    Public Class HeadCount
        Private _rhc_id As String
        Private _rep_loc_code As String
        Private _pln_typ_code As String
        Private _pln_num As String
        Private _cvg_typ_code As String
        Private _cnt As String
        Private _amount As String
        Private _PlanDescription As String
        Private _effective_date As String
        Private _termination_date As String
        Private _reploc_description As String
        Private _covtyp_description As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property rhc_id As String
            Get
                Return Me._rhc_id
            End Get
            Set(ByVal value As String)
                If Me._rhc_id <> value Then
                    Me._rhc_id = value
                End If
            End Set
        End Property

        Public Property rep_loc_code As String
            Get
                Return Me._rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
                End If
            End Set
        End Property

        Public Property pln_typ_code As String
            Get
                Return Me._pln_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_code <> value Then
                    Me._pln_typ_code = value
                End If
            End Set
        End Property

        Public Property pln_num As String
            Get
                Return Me._pln_num
            End Get
            Set(ByVal value As String)
                If Me._pln_num <> value Then
                    Me._pln_num = value
                End If
            End Set
        End Property

        Public Property cvg_typ_code As String
            Get
                Return Me._cvg_typ_code
            End Get
            Set(ByVal value As String)
                If Me._cvg_typ_code <> value Then
                    Me._cvg_typ_code = value
                End If
            End Set
        End Property

        Public Property cnt As String
            Get
                Return Me._cnt
            End Get
            Set(ByVal value As String)
                If Me._cnt <> value Then
                    Me._cnt = value
                End If
            End Set
        End Property

        Public Property amount As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property

        Public Property PlanDescription As String
            Get
                Return Me._PlanDescription
            End Get
            Set(ByVal value As String)
                If Me._PlanDescription <> value Then
                    Me._PlanDescription = value
                End If
            End Set
        End Property

        Public Property effective_date As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property termination_date As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property

        Public Property reploc_description As String
            Get
                Return Me._reploc_description
            End Get
            Set(ByVal value As String)
                If Me._reploc_description <> value Then
                    Me._reploc_description = value
                End If
            End Set
        End Property

        Public Property covtyp_description As String
            Get
                Return Me._covtyp_description
            End Get
            Set(ByVal value As String)
                If Me._covtyp_description <> value Then
                    Me._covtyp_description = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

        Public Property RowCount As String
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
    Public Shared Function ManageHeadCount(ByVal cnt As String, ByVal rhc_id As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            Dim query As String = " UPDATE " & _
                                        " reins_headcounts " & _
                                  " SET " & _
                                        " cnt ='" & cnt & "' " & _
                                  "  WHERE " & _
                                        " rhc_id = '" & rhc_id & "'"

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.ExecuteNonQuery()

        Catch ex As Exception
            result = ex.Message.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunHeadcountEditReport(ByVal paramlist As String) As String
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        Dim OutFileName As String = ""
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ReinsHeadcountRpt", paramlist, "PDF")
        Return OutFileName
    End Function
End Class
