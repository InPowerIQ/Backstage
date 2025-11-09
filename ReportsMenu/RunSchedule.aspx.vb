'================================================================================================================================
' Purpose : To Run Schedule

''  Who             When           What
'' --------        -------        -------
'' Anandhi.V       04-Oct-16       Initial
''
'' Jone Selas N    10-Mar-17       Added Primary key to sort expression.
''
'' Kamatchi M      01-Mar-18       Removed context["grp_id"] in rcbGroup_OnClientItemsRequesting.
''
'' Divya V         07-Apr-2020     Cloud Migration - Changed Varchar As Char With size 2000
''
'' Monica V K      20-Aug-2020     Added allow_pdf_flag and allow_excel_flag columns in GetEditSchedule function
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class ReportsMenu_RunSchedule
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsReportClaims.asmx"))
        rbSchCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetScheduleReports(ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ScheduleReport)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim ScheduleReport As New ScheduleReport
        Dim query As String = String.Empty
        Dim sortExpression As String
        Dim ScheduleReportList As New System.Collections.Generic.List(Of ScheduleReport)
        Dim filterExpressionVal As String = ""
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            ScheduleReport = New ScheduleReport
            ScheduleReport.ErrMsg = "Session Expired"
            ScheduleReportList.Add(ScheduleReport)
            Return ScheduleReportList
        End If

        For Each expression As GridFilterExpression In filterExplist
            If expression.DataTypeName = "System.DateTime" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        sortExpression = " ORDER BY " & If(sortExp = String.Empty, " grp_num, rep_loc_code , report_code,info,fid_ssn,pty_name,con_typ_code,inf_typ_code,rep_des_code,sch_rep_id", sortExp & ", sch_rep_id")

        Try
            con.Open()

            query = "SELECT * FROM ( " & _
                                                        "SELECT " & _
                                                                        " q.* " & _
                                                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " & _
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                                         " FROM ( " & _
                                                                        " SELECT " & _
                                                                                    " usr.sch_rep_id " & _
                                                                                    " , usr.effective_date " & _
                                                                                    " , usr.termination_date " & _
                                                                                    " , usr.sent_by             sent_by" & _
                                                                                    " , usr.send_on_date " & _
                                                                                    " , usr.report_id " & _
                                                                                    " , usr.des_id " & _
                                                                                    " , usr.fmt_id " & _
                                                                                    " , ( SELECT description FROM  report_destination_types WHERE des_id = usr.des_id )     rep_des_code " & _
                                                                                    " , sr.report_code          report_code" & _
                                                                                    " , sr.report_name " & _
                                                                                    " , (SELECT FMT_CODE FROM report_output_formats WHERE fmt_id = usr.fmt_id )     fmt_code " & _
                                                                                    " , g.grp_num               grp_num " & _
                                                                                    " , rl.rep_loc_code         rep_loc_code  " & _
                                                                                    " , p.fid_ssn               fid_ssn" & _
                                                                                    " , pty_pkg.get_pty_name(p.pty_id)     pty_name" & _
                                                                                    " , ct.con_typ_code         con_typ_code" & _
                                                                                    " , cit.inf_typ_code        inf_typ_code" & _
                                                                                    " , usr.con_con_id " & _
                                                                                    " , ci.info                 info" & _
                                                                                    " , rl.description " & _
                                                                                    " , g.name " & _
                                                                       " FROM " & _
                                                                                    " user_scheduled_reports                              usr  " & _
                                                                                    " JOIN scheduled_reports                               sr            ON ( sr.report_id = usr.report_id) " & _
                                                                                    " LEFT JOIN ( " & _
                                                                                                " contact_contact_info                     cci " & _
                                                                                                "  JOIN contacts                            c              ON ( cci.con_id     = c.con_id  ) " & _
                                                                                                " LEFT JOIN reporting_locations             rl             ON ( c.rep_loc_id   = rl.rep_loc_id  ) " & _
                                                                                                " JOIN groups                               g              ON ( rl.grp_id    = g.grp_id  ) " & _
                                                                                                " JOIN contact_info                         ci             ON ( cci.con_inf_id = ci.con_inf_id) " & _
                                                                                                " JOIN parties                                   p             ON ( p.pty_id       = ci.pty_id   ) " & _
                                                                                                " JOIN contact_info_types                           cit           ON ( cit.inf_typ_id = ci.inf_typ_id)" & _
                                                                                                 " JOIN contact_types                                     ct            ON ( c.con_typ_id = ct.con_typ_id  ) " & _
                                                                                                "  )  ON (cci.con_con_id = usr.con_con_id) " & _
                                                                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                ScheduleReport = New ScheduleReport
                ScheduleReport.sch_rep_id = dr("sch_rep_id").ToString
                If dr("effective_date").ToString <> "" Then
                    ScheduleReport.effective_date = Format(Convert.ToDateTime(dr("effective_date").ToString), "MM-dd-yyyy")
                Else
                    ScheduleReport.effective_date = dr("effective_date").ToString
                End If

                If dr("termination_date").ToString <> "" Then
                    ScheduleReport.termination_date = Format(Convert.ToDateTime(dr("termination_date").ToString), "MM-dd-yyyy")
                Else
                    ScheduleReport.termination_date = dr("termination_date").ToString
                End If

                ScheduleReport.sent_by = dr("sent_by").ToString
                ScheduleReport.send_on_date = dr("send_on_date").ToString
                ScheduleReport.rep_des_code = dr("rep_des_code").ToString
                ScheduleReport.report_code = dr("report_code").ToString
                ScheduleReport.report_name = dr("report_name").ToString
                ScheduleReport.fmt_code = dr("fmt_code").ToString
                ScheduleReport.grp_num = dr("grp_num").ToString
                ScheduleReport.rep_loc_code = dr("rep_loc_code").ToString
                ScheduleReport.fid_ssn = dr("fid_ssn").ToString
                ScheduleReport.pty_name = dr("pty_name").ToString
                ScheduleReport.con_typ_code = dr("con_typ_code").ToString
                ScheduleReport.inf_typ_code = dr("inf_typ_code").ToString
                ScheduleReport.info = dr("info").ToString
                ScheduleReport.description = dr("description").ToString
                ScheduleReport.name = dr("name").ToString
                ScheduleReport.con_con_id = dr("con_con_id").ToString
                ScheduleReport.des_id = dr("des_id").ToString
                ScheduleReport.report_id = dr("report_id").ToString
                ScheduleReport.RowCount = dr("rows_count").ToString
                ScheduleReport.ErrMsg = "SUCCESS"
                ScheduleReportList.Add(ScheduleReport)
            Next
        Catch ex As Exception
            ScheduleReport = New ScheduleReport
            ScheduleReport.ErrMsg = ex.Message.Replace("""", "'")
            ScheduleReportList.Add(ScheduleReport)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ScheduleReportList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageSetupSch(ByVal Mode As String, ByVal l_sch_rep_id As String, ByVal EffDate As String, ByVal TermDate As String, ByVal Send_by As String, ByVal Sent_on_date As String, ByVal Report_id As String, ByVal Fmt_id As String, ByVal con_con_id As String, ByVal Des_id As String, ByVal con_inf_id As String) As String
        Dim ErrMsg, Sch_Rep_id As OracleParameter
        Dim con As New OracleConnection
        Dim Cmd As New OracleCommand
        Dim Result As String = ""
        Dim Query As String = ""
        Dim l_connstr As New ConnString

        If HttpContext.Current.Session("username") Is Nothing Then
            Result = "ERROR" + "|" + "Session Expired"
            Return Result
        End If


        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            Query = " BEGIN " & _
                                   " IF :P_MODE = 'UPDATE' THEN " & _
                                                "  		/*   Update records */ " & _
                                                "  		UPDATE " & _
                                                "  			user_scheduled_reports  " & _
                                                "  		SET " & _
                                                "  			effective_date		    =   :P_EFFECTIVE_DATE " & _
                                                "  			, termination_date	    =   :P_TERMINATION_DATE " & _
                                                "  			, sent_by			    =   :P_SENT_BY " & _
                                                "  			, send_on_date		    =   :P_SEND_ON_DATE " & _
                                                "  			, report_id		        =   :P_REPORT_ID " & _
                                                "  			, fmt_id			    =   :P_FMT_ID " & _
                                                "  			, con_con_id		    =   :P_CON_CON_ID " & _
                                                "  			, des_id			    =   :P_DES_ID " & _
                                                "  			, con_inf_id		    =   :P_CON_INF_ID " & _
                                                "  		WHERE " & _
                                                "  			sch_rep_id = :P_SCH_REP_ID ; " & _
                                    " END IF ; " &
                                       "  :P_MESSAGE := 'SUCCESS' ; " & _
                    "  EXCEPTION " & _
                        "  WHEN OTHERS THEN " & _
                        "  :P_MESSAGE := 'Problem in saving User Scheduled Reports - ' || SQLERRM ; " & _
                    "  END ; "
            Cmd = New OracleCommand(Query, con)


            Cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            If EffDate <> "" Then
                Cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = CDate(EffDate)
            Else
                Cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            If TermDate <> "" Then
                Cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = CDate(TermDate)
            Else
                Cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            Cmd.Parameters.Add("P_SENT_BY", OracleType.VarChar, 60).Value = Send_by.ToUpper
            If Sent_on_date <> "" Then
                Cmd.Parameters.Add("P_SEND_ON_DATE", OracleType.Number, 5).Value = Sent_on_date
            Else
                Cmd.Parameters.Add("P_SEND_ON_DATE", OracleType.Number, 5).Value = DBNull.Value
            End If

            If Report_id <> "" Then
                Cmd.Parameters.Add("P_REPORT_ID", OracleType.Number, 10).Value = Report_id
            Else
                Cmd.Parameters.Add("P_REPORT_ID", OracleType.Number, 10).Value = DBNull.Value
            End If

            If Fmt_id <> "" Then
                Cmd.Parameters.Add("P_FMT_ID", OracleType.Number, 10).Value = Fmt_id
            Else
                Cmd.Parameters.Add("P_FMT_ID", OracleType.Number, 10).Value = DBNull.Value
            End If

            If con_con_id <> "" Then
                Cmd.Parameters.Add("P_CON_CON_ID", OracleType.Number, 10).Value = con_con_id
            Else
                Cmd.Parameters.Add("P_CON_CON_ID", OracleType.Number, 10).Value = DBNull.Value
            End If

            If Des_id <> "" Then
                Cmd.Parameters.Add("P_DES_ID", OracleType.Number, 10).Value = Des_id
            Else
                Cmd.Parameters.Add("P_DES_ID", OracleType.Number, 10).Value = DBNull.Value
            End If

            If con_inf_id <> "" Then
                Cmd.Parameters.Add("P_CON_INF_ID", OracleType.Number, 10).Value = con_inf_id
            Else
                Cmd.Parameters.Add("P_CON_INF_ID", OracleType.Number, 10).Value = DBNull.Value
            End If

            Sch_Rep_id = New OracleParameter("P_SCH_REP_ID", OracleType.Number, 10)
            Sch_Rep_id.Direction = ParameterDirection.InputOutput

            If Mode = "INSERT" Then
                Sch_Rep_id.Value = DBNull.Value
            Else
                Sch_Rep_id.Value = l_sch_rep_id
            End If

            Cmd.Parameters.Add(Sch_Rep_id)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)
            Cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                Result = "SUCCESS" + "|" + Sch_Rep_id.Value.ToString
            Else
                Result = "ERROR" + "|" + ErrMsg.Value
            End If

        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")

        Finally
            Cmd.Dispose()
            con.Close()
        End Try
        Return Result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEditSchedule(ByVal sch_rpt_id As String) As System.Collections.Generic.IList(Of ScheduleReport)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim ScheduleReport As New ScheduleReport
        Dim query As String = String.Empty

        Dim ScheduleReportList As New System.Collections.Generic.List(Of ScheduleReport)
        If HttpContext.Current.Session("username") Is Nothing Then
            ScheduleReport = New ScheduleReport
            ScheduleReport.ErrMsg = "Session Expired"
            ScheduleReportList.Add(ScheduleReport)
            Return ScheduleReportList
        End If

        Try
            con.Open()

            query = " SELECT " &
                                    " usr.sch_rep_id " &
                                    " , usr.effective_date " &
                                    " , usr.termination_date " &
                                    " , usr.sent_by " &
                                    " , usr.send_on_date " &
                                    " , usr.report_id " &
                                    " , usr.des_id " &
                                    " , usr.fmt_id " &
                                    " , ( SELECT description FROM  report_destination_types WHERE des_id = usr.des_id )     rep_des_code" &
                                    " , sr.report_code                                                                      report_code " &
                                    " , sr.report_name " &
                                    " , (SELECT FMT_CODE FROM report_output_formats WHERE fmt_id = usr.fmt_id )               fmt_code " &
                                    " , g.grp_num                                                                              grp_num " &
                                    " , rl.rep_loc_code                                                                  rep_loc_code  " &
                                    " , p.fid_ssn                                                                               fid_ssn" &
                                    " , pty_pkg.get_pty_name(p.pty_id)                                                        pty_name " &
                                    " , ct.con_typ_code                                                                   con_typ_code " &
                                    " , cit.inf_typ_code                                                                   inf_typ_code" &
                                    " , usr.con_con_id " &
                                    " , ci.info                                                                                    info" &
                                    " , rl.description " &
                                    " , g.name " &
                                    " , sr.allow_pdf_flag " &
                                    " , sr.allow_excel_flag " &
                        " FROM " &
                                    " user_scheduled_reports                              usr  " &
                                    " JOIN scheduled_reports                               sr            ON ( sr.report_id = usr.report_id) " &
                                    " LEFT JOIN ( " &
                                                " contact_contact_info                     cci " &
                                                " JOIN contacts                            c              ON ( cci.con_id     = c.con_id  ) " &
                                                " LEFT JOIN reporting_locations            rl             ON ( c.rep_loc_id   = rl.rep_loc_id  ) " &
                                                " JOIN groups                              g              ON ( rl.grp_id    = g.grp_id  ) " &
                                                " JOIN contact_info                        ci             ON ( cci.con_inf_id = ci.con_inf_id) " &
                                                " JOIN parties                             p              ON ( p.pty_id       = ci.pty_id   ) " &
                                                " JOIN contact_info_types                  cit            ON ( cit.inf_typ_id = ci.inf_typ_id)" &
                                                    " JOIN contact_types                   ct             ON ( c.con_typ_id = ct.con_typ_id  ) " &
                                                "  )  ON (cci.con_con_id = usr.con_con_id) " &
                    " WHERE " &
                                    "usr.sch_rep_id  = " & sch_rpt_id & " "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                ScheduleReport = New ScheduleReport
                ScheduleReport.sch_rep_id = dr("sch_rep_id").ToString
                ScheduleReport.effective_date = Format(Convert.ToDateTime(dr("effective_date").ToString), "MM-dd-yyyy")
                If dr("termination_date").ToString <> "" Then
                    ScheduleReport.termination_date = Format(Convert.ToDateTime(dr("termination_date").ToString), "MM-dd-yyyy")
                Else
                    ScheduleReport.termination_date = dr("termination_date").ToString
                End If
                ScheduleReport.sent_by = dr("sent_by").ToString
                ScheduleReport.send_on_date = dr("send_on_date").ToString
                ScheduleReport.rep_des_code = dr("rep_des_code").ToString
                ScheduleReport.report_code = dr("report_code").ToString
                ScheduleReport.report_name = dr("report_name").ToString
                ScheduleReport.fmt_code = dr("fmt_code").ToString
                ScheduleReport.grp_num = dr("grp_num").ToString
                ScheduleReport.rep_loc_code = dr("rep_loc_code").ToString
                ScheduleReport.fid_ssn = dr("fid_ssn").ToString
                ScheduleReport.pty_name = dr("pty_name").ToString
                ScheduleReport.con_typ_code = dr("con_typ_code").ToString
                ScheduleReport.inf_typ_code = dr("inf_typ_code").ToString
                ScheduleReport.info = dr("info").ToString
                ScheduleReport.description = dr("description").ToString
                ScheduleReport.name = dr("name").ToString
                ScheduleReport.con_con_id = dr("con_con_id").ToString
                ScheduleReport.report_id = dr("report_id").ToString
                ScheduleReport.des_id = dr("des_id").ToString
                ScheduleReport.fmt_id = dr("fmt_id").ToString
                ScheduleReport.allow_pdf_flag = dr("allow_pdf_flag").ToString
                ScheduleReport.allow_excel_flag = dr("allow_excel_flag").ToString
                ScheduleReport.RowCount = ds.Tables(0).Rows.Count
                ScheduleReport.ErrMsg = "SUCCESS"
                ScheduleReportList.Add(ScheduleReport)
            Next
        Catch ex As Exception
            ScheduleReport = New ScheduleReport
            ScheduleReport.ErrMsg = ex.Message.Replace("""", "'")
            ScheduleReportList.Add(ScheduleReport)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ScheduleReportList
    End Function

    <WebMethod(EnableSession:=True)> _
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
                    filterExpressionVal = String.Format(" UPPER({0}) LIKE '{1}%' ", fieldName, expression.FieldValue)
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

    Public Class ScheduleReport
        Private _sch_rep_id As String
        Private _effective_date As String
        Private _termination_date As String
        Private _sent_by As String
        Private _send_on_date As String
        Private _rep_des_code As String
        Private _report_code As String
        Private _report_name As String
        Private _fmt_code As String
        Private _grp_num As String
        Private _rep_loc_code As String
        Private _fid_ssn As String
        Private _pty_name As String
        Private _con_typ_code As String
        Private _info As String
        Private _description As String
        Private _RowCount As String
        Private _inf_typ_code As String
        Private _name As String
        Private _ErrMsg As String
        Private _con_con_id As String
        Private _report_id As String
        Private _des_id As String
        Private _fmt_id As String
        Private _allow_pdf_flag As String
        Private _allow_excel_flag As String


        Public Property sch_rep_id As String
            Get
                Return _sch_rep_id
            End Get
            Set(ByVal value As String)
                If Me._sch_rep_id <> value Then
                    Me._sch_rep_id = value
                End If
            End Set
        End Property

        Public Property effective_date As String
            Get
                Return _effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property termination_date As String
            Get
                Return _termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property

        Public Property sent_by As String
            Get
                Return _sent_by
            End Get
            Set(ByVal value As String)
                If Me._sent_by <> value Then
                    Me._sent_by = value
                End If
            End Set
        End Property

        Public Property send_on_date As String
            Get
                Return _send_on_date
            End Get
            Set(ByVal value As String)
                If Me._send_on_date <> value Then
                    Me._send_on_date = value
                End If
            End Set
        End Property

        Public Property rep_des_code As String
            Get
                Return _rep_des_code
            End Get
            Set(ByVal value As String)
                If Me._rep_des_code <> value Then
                    Me._rep_des_code = value
                End If
            End Set
        End Property

        Public Property report_code As String
            Get
                Return _report_code
            End Get
            Set(ByVal value As String)
                If Me._report_code <> value Then
                    Me._report_code = value
                End If
            End Set
        End Property
        Public Property report_name As String
            Get
                Return _report_name
            End Get
            Set(ByVal value As String)
                If Me._report_name <> value Then
                    Me._report_name = value
                End If
            End Set
        End Property

        Public Property fmt_code As String
            Get
                Return _fmt_code
            End Get
            Set(ByVal value As String)
                If Me._fmt_code <> value Then
                    Me._fmt_code = value
                End If
            End Set
        End Property

        Public Property grp_num As String
            Get
                Return _grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property rep_loc_code As String
            Get
                Return _rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
                End If
            End Set
        End Property

        Public Property fid_ssn As String
            Get
                Return _fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        Public Property pty_name As String
            Get
                Return _pty_name
            End Get
            Set(ByVal value As String)
                If Me._pty_name <> value Then
                    Me._pty_name = value
                End If
            End Set
        End Property

        Public Property con_typ_code As String
            Get
                Return _con_typ_code
            End Get
            Set(ByVal value As String)
                If Me._con_typ_code <> value Then
                    Me._con_typ_code = value
                End If
            End Set
        End Property

        Public Property info As String
            Get
                Return _info
            End Get
            Set(ByVal value As String)
                If Me._info <> value Then
                    Me._info = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return _description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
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

        Public Property inf_typ_code() As String
            Get
                Return Me._inf_typ_code
            End Get
            Set(ByVal value As String)
                If Me._inf_typ_code <> value Then
                    Me._inf_typ_code = value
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

        Public Property con_con_id() As String
            Get
                Return Me._con_con_id
            End Get
            Set(ByVal value As String)
                If Me._con_con_id <> value Then
                    Me._con_con_id = value
                End If
            End Set
        End Property


        Public Property report_id() As String
            Get
                Return Me._report_id
            End Get
            Set(ByVal value As String)
                If Me._report_id <> value Then
                    Me._report_id = value
                End If
            End Set
        End Property

        Public Property des_id() As String
            Get
                Return Me._des_id
            End Get
            Set(ByVal value As String)
                If Me._des_id <> value Then
                    Me._des_id = value
                End If
            End Set
        End Property

        Public Property fmt_id() As String
            Get
                Return Me._fmt_id
            End Get
            Set(ByVal value As String)
                If Me._fmt_id <> value Then
                    Me._fmt_id = value
                End If
            End Set
        End Property

        Public Property allow_pdf_flag() As String
            Get
                Return Me._allow_pdf_flag
            End Get
            Set(ByVal value As String)
                If Me._allow_pdf_flag <> value Then
                    Me._allow_pdf_flag = value
                End If
            End Set
        End Property

        Public Property allow_excel_flag() As String
            Get
                Return Me._allow_excel_flag
            End Get
            Set(ByVal value As String)
                If Me._allow_excel_flag <> value Then
                    Me._allow_excel_flag = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function RunSchedule(ByVal SchRepIds As String) As String
        Dim l_SqlConnstr As New ConnString
        Dim Con As New OracleConnection
        Dim Cmd As New OracleCommand
        Dim Result As String = ""
        Dim SchQuery As String = ""
        Dim ErrMsg As New OracleParameter
        Dim Userid As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            Result = "ERROR" + "|" + "Session Expired"
            Return Result
        End If

        Con.ConnectionString = l_SqlConnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Userid = HttpContext.Current.Session("Username") + "/" + HttpContext.Current.Session("login_pwd") + "@" + HttpContext.Current.Session("login_db")


        Try
            Con.Open()


            SchQuery = " BEGIN " & _
                        "              FOR sch_rec IN (  " & _
                        "                              SELECT sch_rep_id FROM user_scheduled_reports WHERE sch_rep_id IN (" & SchRepIds & ") " & _
                        "              ) LOOP                  " & _
                        "                       sch_rep_pkg.scheduled_report ( " & _
                        "                                       P_USERID          =>  :P_USER_ID " & _
                        "                                    ,  P_SCH_REP_ID      =>  sch_rec.sch_rep_id " & _
                        "                                                   ) ;  " & _
                        "              END LOOP  ; " & _
                        " :P_MESSAGE := 'SUCCESS'  ; " & _
                        " EXCEPTION " & _
                        "              WHEN OTHERS THEN " & _
                        "                              :P_MESSAGE := ' Contact Administrator - ' || SQLERRM  ; " & _
                        "                              ROLLBACK  ; " & _
                        " END ; "

            Cmd = New OracleCommand(SchQuery, Con)
            Cmd.Parameters.Add("P_USER_ID", OracleType.VarChar).Value = Userid
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)

            Cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                Result = "SUCCESS" + "|" + "Scheduled Ran successfully"
            Else
                Result = "ERROR" + "|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            Con.Close()
            Cmd.Dispose()

        End Try

        Return Result
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
