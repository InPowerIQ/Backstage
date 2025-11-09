''==========================================================================================
'' Purpose :  Maintaining the Logs for Dotnetcore. 

'' Who                              When            What
'' --------                         ---------       ----------------------------------------------------------------
''
'' Mahalakshmi C,                   05-Sep-2023     Initial
'' Gayathiri,Dinesh,Arun
''
'' Mahalakshmi C, Santhosh          06-Jun-2024     Added Condition in GetActivityLogs Query for SelfRegistration.
''
'' Padmanaban R                     10-Sep-2024     Added decrypt column to decrypt the ID values.
''
'' Mahalakshmi C                    31-Dec-2024     Made change in query in the GetActivityLogs.
''==============================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports System.Collections.Generic
Imports System.Text.RegularExpressions
Partial Class Admin_ActivityLogs
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetDecryptedID(ByVal applName As String, ByVal portSessionID As String, ByVal inputString As String)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        Dim query As String

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            con.Open()

            query = "SELECT enc_dec_pkg.get_decrypt_id(:P_INPUT_STRING, :P_PORT_SESSION_ID, :P_APP_NAME ) FROM DUAL"
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_APP_NAME", OracleType.VarChar, 60).Value = IIf(applName = "", DBNull.Value, applName)
            cmd.Parameters.Add("P_INPUT_STRING", OracleType.VarChar, 100).Value = IIf(inputString = "", DBNull.Value, inputString)
            cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.Number, 10).Value = IIf(portSessionID = "", DBNull.Value, portSessionID)
            result = cmd.ExecuteScalar.ToString()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetActivityLogs(ByVal errorLogId As String, ByVal appName As String, ByVal PortSessionID As String, ByVal rdtpDateFrom As String, ByVal rdtpDateTo As String, ByVal showAllFlag As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ActivityLogs)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim activityLogList As New System.Collections.Generic.List(Of ActivityLogs)
        Dim query, filterExpressionVal As String
        Dim ErrMsg As New OracleParameter
        Dim l_filterExpression As String = ""
        Dim itemdata As New ActivityLogs
        Dim ds As New DataSet()
        Dim dt As New DataTable()
        Dim fromRecNo, toRecNo As Integer
        Dim sortex As String
        Dim FromDaTime As DateTime
        Dim ToDaTime As DateTime
        Dim FrDaStr As String = ""
        Dim ToDaStr As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemdata = New ActivityLogs
            itemdata.ErrMsg = "Session Expired"
            activityLogList.Add(itemdata)
            Return activityLogList
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If errorLogId = "" Then
            errorLogId = 0
        End If
        If PortSessionID = "" Then
            PortSessionID = 0
        End If

        If rdtpDateFrom <> "" Then


            FromDaTime = DateTime.ParseExact(rdtpDateFrom, "MM-dd-yyyy HH:mm:ss", System.Globalization.CultureInfo.InvariantCulture)

            ToDaTime = DateTime.ParseExact(rdtpDateTo, "MM-dd-yyyy HH:mm:ss", System.Globalization.CultureInfo.InvariantCulture)

            FrDaStr = FromDaTime.ToString("dd-MMM-yyyy hh.mm.ss.ffffff tt")
            ToDaStr = ToDaTime.ToString("dd-MMM-yyyy hh.mm.ss.ffffff tt")

        End If

        For Each expression As GridFilterExpression In filterExpList
            'If expression.FieldName = "access_time" Then
            '    If expression.FieldValue <> "" Then
            '        expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy hh.mm.ss.ffffff tt")
            '    End If
            'End If

            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                If expression.FieldName <> "UPPER(error_message)" Or expression.FieldName <> "UPPER(access_time)" Then
                    expression.FieldValue = expression.FieldValue.ToUpper
                End If

            End If
            If expression.FieldName <> "UPPER(access_time)" Then
                filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            Else
                filterExpressionVal = GetDateFilterExpression(expression)
            End If
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression & " AND " & filterExpressionVal
            End If
            If expression.FieldName = "UPPER(error_message)" AndAlso filterExpressionVal <> "" Then
                l_filterExpression = "AND INSTR(UPPER(error_message), '" & expression.FieldValue & "') > 0"
            End If
            'If expression.FieldName = "UPPER(access_time)" Then
            '    Dim accessFromTime As String = expression.FieldValue.Split(" ")(0)
            '    Dim accFromTime As DateTime = Regex.Replace(accessFromTime, "[,]", " ")
            '    Dim accessToTime As String = expression.FieldValue.Split(" ")(1)
            '    Dim accToTime As DateTime = Regex.Replace(accessToTime, "[,]", " ")
            '    expression.FieldValue = Format(Convert.ToDateTime(accFromTime), "dd-MMM-yy hh.mm.ss.ffffff tt")
            'End If
            'If expression.FieldName = "UPPER(access_time)" AndAlso filterExpressionVal <> "" Then
            '    Dim accessFromTime As String = expression.FieldValue.Split(" ")(0)
            '    Dim accFromTime As DateTime = Regex.Replace(accessFromTime, "[,]", " ")
            '    Dim accessToTime As String = expression.FieldValue.Split(" ")(1)
            '    Dim accToTime As DateTime = Regex.Replace(accessToTime, "[,]", " ")
            '    filterExpressionVal = " ' " & Format(Convert.ToDateTime(accFromTime), "dd-MMM-yy hh.mm.ss.ffffff tt") & " ' " & "And" & " ' " & Format(Convert.ToDateTime(accToTime), "dd-MMM-yy hh.mm.ss.ffffff tt") & " ' "
            '    l_filterExpression = l_filterExpression & " AND " & filterExpressionVal
            '    'Dim accessFromDTime As DateTime = Format(Convert.ToDateTime(accFromTime), "dd-MMM-yy hh.mm.ss.ffffff tt")
            '    'Dim accessToDTime As DateTime = Format(Convert.ToDateTime(accToTime), "dd-MMM-yy hh.mm.ss.ffffff tt")

            '    'l_filterExpression = "AND access_time  BETWEEN" & " ' " & Format(Convert.ToDateTime(accFromTime), "dd-MMM-yy hh.mm.ss.ffffff tt") & " ' " & "And" & " ' " & Format(Convert.ToDateTime(accToTime), "dd-MMM-yy hh.mm.ss.ffffff tt") & " ' "
            'End If
            If expression.FieldName = "UPPER(request)" AndAlso filterExpressionVal <> "" Then
                l_filterExpression = "And INSTR(UPPER(request), '" & expression.FieldValue & "') > 0"
            End If
        Next

        Dim applicationname As String = appName.ToString


        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        sortex = ""
        sortex = " ORDER BY " & If(sortExpression = String.Empty, "act_log_id", sortExpression)

        If sortExpression.Contains("error_message ASC") Then
            sortex = sortex.Replace("error_message ASC", " dbms_lob.substr(error_message, dbms_lob.getlength(error_message), 1) asc")
        End If

        If sortExpression.Contains("error_message DESC") Then
            sortex = sortex.Replace("error_message DESC", " dbms_lob.substr(error_message, dbms_lob.getlength(error_message), 1) DESC")
        End If

        If sortExpression.Contains("request ASC") Then
            sortex = sortex.Replace("request ASC", " dbms_lob.substr(request, dbms_lob.getlength(request), 1) asc")
        End If

        If sortExpression.Contains("request DESC") Then
            sortex = sortex.Replace("request DESC", " dbms_lob.substr(request, dbms_lob.getlength(request), 1) DESC")
        End If

        Try
            con.Open()
            If appName <> "SELFREG" Then
                query = " SELECT                                                                                " &
                        "   *                                                                                   " &
                        " FROM (                                                                                " &
                        "       SELECT                                                                          " &
                        "           q.*                                                                         " &
                        "           , ROW_NUMBER() OVER ( " & sortex & " ) rnum                                 " &
                        "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                            " &
                        "       FROM (                                                                          " &
                        "               SELECT                                                                  " &
                        "                    alc.act_log_corp_id		         act_log_id	                            " &
                        "                    , alc.port_session_id                                              " &
                        "                    , alc.grp_id	                                                    " &
                        "                    , alc.pty_id	                                                    " &
                        "                    , alc.grp_ins_id                                                   " &
                        "                    , NULL						         stu_id                                  " &
                        "                    , alc.status_code                                                  " &
                        "                    , alc.access_time                                                  " &
                        "                    , alc.url_path                                                     " &
                        "                    , alc.request                                                      " &
                        "                    , alc.error_message                                                " &
                        "                    , g.grp_num                                                        " &
                        "                    , g.name                                                           " &
                        "                    , p.first_name || ' ' || p.name     pty_name                       " &
                        "                    , NULL						         stu_name                                " &
                        "                    , pu.username                                                      " &
                        "                    , NULL                              user_pty_name                               " &
                        "               FROM                                                                    " &
                        "                    activity_logs_corp		    alc                                     " &
                        "                    JOIN portal_sessions		ps	ON ( alc.port_session_id = ps.port_session_id )         " &
                        "                    JOIN portal_users      	pu  ON ( ps.port_user_id = pu.port_user_id )                " &
                        "                    LEFT JOIN groups 		    g	ON ( alc.grp_id = g.grp_id )                            " &
                        "                    LEFT JOIN group_insured    gi  ON ( alc.grp_ins_id = gi.grp_ins_id )                   " &
                        "                    LEFT JOIN parties          p   ON ( alc.pty_id = p.pty_id )                            " &
                        "               WHERE		                                                            " &
                        "                   (		                                                            " &
                        "                       (		                                                        " &
                        "                           'BOCORP' = '" & applicationname & "'                            " &
                        "                           AND act_log_corp_id = " & errorLogId &
                        "                       )                                                               " &
                        "                      OR                                                               " &
                        "                       (                                                               " &
                        "                           'BOCORP' = '" & applicationname & "'                                                              " &
                        "                           AND access_time BETWEEN '" & FrDaStr & "' AND '" & ToDaStr & "'                 " &
                        "                       )	                                                                        " &
                        "                       OR                                                                          " &
                        "                       (                                                                           " &
                        "                           'BOCORP' = '" & applicationname & "'                                                              " &
                        "                           AND alc.port_session_id =    " & PortSessionID &
                        "                       )	                                                                        " &
                        "                   )	                                                                            " &
                        "                   AND                                                                             " &
                        "                       (                                                                               " &
                        "                           '" & showAllFlag & "'= 'Y'                                                  " &
                        "                       OR                                                                          " &
                        "                       (                                                                           " &
                        "                           '" & showAllFlag & "' = 'N'                                                  " &
                        "                           AND  status_code <> 200                                                     " &
                        "                       )                                                                           " &
                        "                       )                                                                               " &
                        "               UNION ALL                                                               " &
                        "               SELECT                                                                  " &
                        "                     ale.act_log_emp_id				   act_log_id	                    " &
                        "                     , ale.port_session_id	                                            " &
                        "                     , ale.grp_id                                                      " &
                        "                     , ale.pty_id                                                      " &
                        "                     , ale.grp_ins_id                                                  " &
                        "                     , NULL						       stu_id                              " &
                        "                     , ale.status_code                                                 " &
                        "                     , ale.access_time                                                 " &
                        "                     , ale.url_path                                                    " &
                        "                     , ale.request                                                     " &
                        "                     , ale.error_message                                               " &
                        "                     , g.grp_num                                                       " &
                        "                     , g.name                                                          " &
                        "                     , p.first_name || ' ' || p.name      pty_name                     " &
                        "                     , NULL						       stu_name                            " &
                        "                     , pu.username                                                     " &
                        "                     , p.first_name || ' ' || p.name      user_pty_name                " &
                        "               FROM                                                                    " &
                        "                    activity_logs_emp		    ale                                     " &
                        "                    JOIN portal_sessions		ps	ON ( ale.port_session_id = ps.port_session_id )         " &
                        "                    JOIN portal_users      	pu  ON ( ps.port_user_id = pu.port_user_id )                " &
                        "                    LEFT JOIN groups 		    g	ON ( ale.grp_id = g.grp_id )                            " &
                        "                    LEFT JOIN group_insured    gi  ON ( ale.grp_ins_id = gi.grp_ins_id )                   " &
                        "                    LEFT JOIN parties          p   ON ( ale.pty_id = p.pty_id )                            " &
                        "               WHERE		                                                                    " &
                        "                   (		                                                                        " &
                        "                       (		                                                                    " &
                        "                           'BOEMPLOYEE' = '" & applicationname & "'                                   " &
                        "                           AND act_log_emp_id = " & errorLogId &
                        "                       )                                                                          " &
                        "                       OR                                                                          " &
                        "                       (                                                                          " &
                        "                           'BOEMPLOYEE' = '" & applicationname & "'                                   " &
                        "                           AND access_time BETWEEN '" & FrDaStr & "' AND '" & ToDaStr & "'                " &
                        "                       )	                                                                        " &
                        "                       OR                                                                          " &
                        "                       (                                                                           " &
                        "                           'BOEMPLOYEE' = '" & applicationname & "'                                                              " &
                        "                           AND ale.port_session_id =    " & PortSessionID &
                        "                       )	                                                                        " &
                        "                   )	                                                                            " &
                        "                   AND                                                                            " &
                        "                   (                                                                             " &
                        "                       '" & showAllFlag & "'= 'Y'                                              " &
                        "                       OR                                                                      " &
                        "                       (                                                                       " &
                        "                           '" & showAllFlag & "' = 'N'                                             " &
                        "                           AND  status_code <> 200                                                 " &
                        "                       )                                                                       " &
                        "                   )                                                                              " &
                        "               UNION ALL                                                               " &
                        "               SELECT                                                                  " &
                        "                    ala.act_log_ads_id				     act_log_id		                    " &
                        "                    , ala.port_session_id	                                               " &
                        "                    , ala.grp_id                                                       " &
                        "                    , ala.pty_id                                                       " &
                        "                    , ala.grp_ins_id                                                   " &
                        "                    , ala.stu_id                                                       " &
                        "                    , ala.status_code                                                  " &
                        "                    , ala.access_time                                                  " &
                        "                    , ala.url_path                                                     " &
                        "                    , ala.request                                                      " &
                        "                    , ala.error_message                                                " &
                        "                    , g.grp_num                                                        " &
                        "                    , g.name                                                           " &
                        "                    , p.first_name || ' ' || p.name     pty_name                       " &
                        "                    , NULL						         stu_name                                " &
                        "                    , pu.username                                                      " &
                        "                    ,NULL                               user_pty_name                                " &
                        "               FROM                                                                    " &
                        "                    activity_logs_ads		ala                                         " &
                        "                    JOIN portal_sessions	ps	ON ( ala.port_session_id = ps.port_session_id )         " &
                        "                    JOIN portal_users      pu  ON ( ps.port_user_id = pu.port_user_id )                " &
                        "                    LEFT JOIN groups 		g	ON ( ala.grp_id = g.grp_id )                            " &
                        "                    LEFT JOIN students		s	ON ( ala.stu_id = s.stu_id )                            " &
                        "                    LEFT JOIN parties      p   ON ( s.pty_id = p.pty_id )                               " &
                        "               WHERE		                                                                            " &
                        "               (		                                                                                " &
                        "                   (		                                                                            " &
                        "                       'BOADS' = '" & applicationname & "'                                                " &
                        "                       AND act_log_ads_id = " & errorLogId &
                        "                   )                                                                                   " &
                        "                   OR                                                                                  " &
                        "                   (                                                                                   " &
                        "                       'BOADS' = '" & applicationname & "'                                                " &
                        "                       AND access_time BETWEEN '" & FrDaStr & "' AND '" & ToDaStr & "'                         " &
                        "                   )	                                                                                " &
                        "                   OR                                                                                  " &
                        "                   (                                                                                   " &
                        "                       'BOADS' = '" & applicationname & "'                                                " &
                        "                       AND ala.port_session_id =    " & PortSessionID &
                        "                   )	                                                                    " &
                        "               )	                                                                        " &
                        "               AND                                                                         " &
                        "               (                                                                           " &
                        "                   '" & showAllFlag & "'= 'Y'                                              " &
                        "                   OR                                                                      " &
                        "                   (                                                                       " &
                        "                       '" & showAllFlag & "' = 'N'                                             " &
                        "                       AND  status_code <> 200                                                 " &
                        "                   )                                                                       " &
                        "               )                                                                           " &
                        "               UNION ALL                                                                  " &
                        "               SELECT                                                                  " &
                        "                    als.act_log_stu_id				    act_log_id		                    " &
                        "                    , als.port_session_id	                                            " &
                        "                    , als.grp_id                                                       " &
                        "                    , als.pty_id                                                       " &
                        "                    , NULL		grp_ins_id                                              " &
                        "                    , als.stu_id                                                       " &
                        "                    , als.status_code                                                  " &
                        "                    , als.access_time                                                  " &
                        "                    , als.url_path                                                     " &
                        "                    , als.request                                                      " &
                        "                    , als.error_message                                                " &
                        "                    , g.grp_num                                                        " &
                        "                    , g.name                                                           " &
                        "                    , p.first_name || ' ' || p.name    pty_name                       " &
                        "                    , p.first_name || ' ' || p.name	stu_name    " &
                        "                    , pu.username                                                      " &
                        "                    , p.first_name || ' ' || p.name    user_pty_name                    " &
                        "               FROM                                                                    " &
                        "                    activity_logs_stu		als                                         " &
                        "                    JOIN portal_sessions	ps	ON ( als .port_session_id = ps.port_session_id )        " &
                        "                    JOIN portal_users      pu  ON ( ps.port_user_id = pu.port_user_id )                " &
                        "                    LEFT JOIN groups 		g	ON ( als .grp_id = g.grp_id )                           " &
                        "                    LEFT JOIN students		s	ON ( als.stu_id = s.stu_id )                            " &
                        "                    LEFT JOIN parties      p   ON ( s.pty_id = p.pty_id )                               " &
                        "               WHERE		                                                                            " &
                        "               (		                                                                                " &
                        "                   (		                                                                            " &
                        "                       'BOSTUDENT' = '" & applicationname & "'                                             " &
                        "                       AND act_log_stu_id = " & errorLogId &
                        "                   )                                                                                   " &
                        "                   OR                                                                                  " &
                        "                   (                                                                                   " &
                        "                       'BOSTUDENT' = '" & applicationname & "'                                             " &
                        "                       AND access_time BETWEEN '" & FrDaStr & "' AND '" & ToDaStr & "'                         " &
                        "                   )	                                                                                " &
                        "                   OR                                                                                  " &
                        "                   (                                                                                   " &
                        "                       'BOSTUDENT' = '" & applicationname & "'                                             " &
                        "                       AND als .port_session_id =    " & PortSessionID &
                        "                   )	                                                                                " &
                        "               )	                                                                                    " &
                        "               AND                                                                                     " &
                        "               (                                                                                       " &
                        "                   '" & showAllFlag & "'= 'Y'                                                          " &
                        "                   OR                                                                                  " &
                        "                   (                                                                                   " &
                        "                   '" & showAllFlag & "' = 'N'                                                         " &
                        "                   AND  status_code <> 200                                                             " &
                        "                   )                                                                                   " &
                        "               )                                                                                       " &
                        "      ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            Else
                If errorLogId <> "" OrElse FrDaStr <> "" AndAlso ToDaStr <> "" AndAlso PortSessionID <> "" Then
                    Dim delquery As String = " BEGIN " &
                                                " DELETE FROM ecs_gtt_log_data ;" &
                                                " INSERT INTO " &
                                                    " ecs_gtt_log_data" &
                                                        " SELECT " &
                                                            " self_reg_act_log_id " &
                                                            " , request" &
                                                            " , Error_Message " &
                                                        " FROM  " &
                                                            " self_reg_activity_logs@selfreg   " &
                                                        " WHERE    " &
                                                            " ( self_reg_act_log_id = " & errorLogId &
                                                            " OR  access_time BETWEEN '" & FrDaStr & "' AND '" & ToDaStr & "'  " &
                                                          "  OR self_reg_port_session_id =    " & PortSessionID & "    ); " &
                                                " :P_MESSAGE := 'SUCCESS' ; " &
                                             " END ; "
                    cmd = New OracleCommand(delquery, con)
                    cmd.CommandType = Data.CommandType.Text
                    ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                    ErrMsg.Direction = Data.ParameterDirection.Output
                    cmd.Parameters.Add(ErrMsg)
                    cmd.ExecuteNonQuery()
                    ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                End If
                query = " SELECT                                                                                " &
                       "   *                                                                                   " &
                       " FROM (                                                                                " &
                       "       SELECT                                                                          " &
                       "           q.*                                                                         " &
                       "           , ROW_NUMBER() OVER ( " & sortex & " ) rnum                                 " &
                       "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                            " &
                       "       FROM (                                                                          " &
                       "               SELECT                                                                  " &
                       "                   sral.self_reg_act_log_id		                  act_log_id	                            " &
                       "                    , sral.self_reg_port_session_id               port_session_id                                             " &
                       "                    , sral.grp_id	                                                    " &
                       "                    , sral.self_reg_inv_hdr_id	                                                    " &
                       "                    , NULL                                        grp_ins_id                                                   " &
                       "                    , NULL						                  stu_id                                  " &
                       "                    , sral.status_code                                                  " &
                       "                    , sral.access_time                                                  " &
                       "                    , sral.url_path                                                     " &
                       "                    , gcld.request                                                      " &
                       "                    , gcld.error_message                                                " &
                       "                    , g.grp_num                                                        " &
                       "                    , g.name                                                           " &
                       "                    , srih.first_name || ' ' || srih.last_name    pty_name                              " &
                       "                    , NULL						stu_name                                " &
                       "                    ,  srih.first_name || ' ' || srih.last_name   username                                                      " &
                       "                    , NULL                 user_pty_name                                " &
                       "               FROM                                                                    " &
                       "                    self_reg_activity_logs@selfreg           sral                                     " &
                       "                    JOIN self_reg_portal_sessions@selfreg    srps   ON ( sral.self_reg_port_session_id = srps.self_reg_port_session_id)         " &
                       "                    JOIN self_reg_invite_hdrs@selfreg      	 srih   ON ( srps.self_reg_inv_hdr_id = srih.self_reg_inv_hdr_id )               " &
                       "                    LEFT JOIN groups 		                 g      ON ( sral.grp_id = g.grp_id )                        " &
                       "                    LEFT JOIN ecs_gtt_log_data              gcld   ON ( sral.self_reg_act_log_id = gcld.self_reg_act_log_id )                     " &
                       "               WHERE		                                                            " &
                       "                   (		                                                            " &
                       "                       (		                                                        " &
                       "                            'SELFREG' = '" & applicationname & "'                           " &
                       "                            AND sral.self_reg_act_log_id  = " & errorLogId &
                       "                       )                                                               " &
                       "                      OR                                                               " &
                       "                       (                                                               " &
                       "                            'SELFREG' = '" & applicationname & "'                           " &
                       "                            AND access_time BETWEEN '" & FrDaStr & "' AND '" & ToDaStr & "'              " &
                       "                       )	                                                                    " &
                       "                       OR                                                                       " &
                       "                       (                                                                        " &
                       "                            'SELFREG' = '" & applicationname & "'                           " &
                       "                            AND sral.self_reg_port_session_id =    " & PortSessionID &
                       "                       )	                                                                " &
                       "                   )	                                                                    " &
                       "                   AND                                                                      " &
                       "                   (                                                                        " &
                       "                       '" & showAllFlag & "'= 'Y'                                           " &
                       "                       OR                                                                   " &
                       "                       (                                                                    " &
                       "                            '" & showAllFlag & "' = 'N'                                           " &
                       "                            AND  status_code <> 200                                              " &
                       "                       )                                                                    " &
                       "                   )                                                                        " &
                       "       ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                       " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            End If
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(dt)

            For Each dr In dt.Rows
                itemdata = New ActivityLogs
                itemdata.act_log_id = dr("act_log_id").ToString
                itemdata.port_session_id = dr("port_session_id").ToString
                If dr("grp_id").ToString <> "" Then
                    itemdata.grp_id = dr("grp_id").ToString
                Else
                    itemdata.grp_id = DBNull.Value.ToString
                End If
                If appName <> "SELFREG" Then
                    itemdata.pty_id = dr("pty_id").ToString
                Else
                    itemdata.self_reg_inv_hdr_id = dr("self_reg_inv_hdr_id").ToString
                End If
                If dr("grp_ins_id").ToString <> "" Then
                    itemdata.grp_ins_id = dr("grp_ins_id").ToString
                Else
                    itemdata.grp_ins_id = DBNull.Value.ToString
                End If
                itemdata.stu_id = dr("stu_id").ToString
                itemdata.status_code = dr("status_code").ToString
                If dr("access_time") Is DBNull.Value Then
                    itemdata.access_time = dr("access_time").ToString
                Else
                    itemdata.access_time = Format(dr("access_time"), "MM-dd-yyyy HH:mm:ss").ToString
                End If
                itemdata.url_path = dr("url_path").ToString
                itemdata.request = dr("request").ToString
                If dr("error_message").ToString <> "" Then
                    itemdata.error_message = dr("error_message").ToString
                Else
                    itemdata.error_message = ""
                End If
                itemdata.grp_num = dr("grp_num").ToString
                itemdata.name = dr("name").ToString
                itemdata.pty_name = dr("pty_name").ToString
                itemdata.stu_name = dr("stu_name").ToString
                itemdata.username = dr("username").ToString
                itemdata.user_pty_name = dr("user_pty_name").ToString
                itemdata.RowCount = dr("rows_count").ToString
                itemdata.ErrMsg = "SUCCESS"
                activityLogList.Add(itemdata)
            Next
        Catch ex As Exception
            itemdata = New ActivityLogs
            itemdata.ErrMsg = ex.Message.Replace("""", "'")
            activityLogList.Add(itemdata)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return activityLogList
    End Function
    Public Class ActivityLogs
        Private _act_log_id As String
        Private _port_session_id As String
        Private _grp_id As String
        Private _grp_num As String
        Private _name As String
        Private _pty_id As String
        Private _self_reg_inv_hdr_id As String
        Private _user_name As String
        Private _user_id As String
        Private _grp_ins_id As String
        Private _stu_id As String
        Private _status_code As String
        Private _access_time As String
        Private _url_path As String
        Private _request As String
        Private _error_message As String
        Private _pty_name As String
        Private _stu_name As String
        Private _username As String
        Private _user_pty_name As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property act_log_id() As String
            Get
                Return Me._act_log_id
            End Get
            Set(ByVal value As String)
                If Me._act_log_id <> value Then
                    Me._act_log_id = value
                End If
            End Set
        End Property
        Public Property port_session_id() As String
            Get
                Return Me._port_session_id
            End Get
            Set(ByVal value As String)
                If Me._port_session_id <> value Then
                    Me._port_session_id = value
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
        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property
        Public Property user_name() As String
            Get
                Return Me._user_name
            End Get
            Set(ByVal value As String)
                If Me._user_name <> value Then
                    Me._user_name = value
                End If
            End Set
        End Property
        Public Property user_id() As String
            Get
                Return Me._user_id
            End Get
            Set(ByVal value As String)
                If Me._user_id <> value Then
                    Me._user_id = value
                End If
            End Set
        End Property
        Public Property grp_ins_id() As String
            Get
                Return Me._grp_ins_id
            End Get
            Set(ByVal value As String)
                If Me._grp_ins_id <> value Then
                    Me._grp_ins_id = value
                End If
            End Set
        End Property
        Public Property stu_id() As String
            Get
                Return Me._stu_id
            End Get
            Set(ByVal value As String)
                If Me._stu_id <> value Then
                    Me._stu_id = value
                End If
            End Set
        End Property
        Public Property status_code() As String
            Get
                Return Me._status_code
            End Get
            Set(ByVal value As String)
                If Me._status_code <> value Then
                    Me._status_code = value
                End If
            End Set
        End Property
        Public Property access_time() As String
            Get
                Return Me._access_time
            End Get
            Set(ByVal value As String)
                If Me._access_time <> value Then
                    Me._access_time = value
                End If
            End Set
        End Property
        Public Property url_path() As String
            Get
                Return Me._url_path
            End Get
            Set(ByVal value As String)
                If Me._url_path <> value Then
                    Me._url_path = value
                End If
            End Set
        End Property
        Public Property request() As String
            Get
                Return Me._request
            End Get
            Set(ByVal value As String)
                If Me._request <> value Then
                    Me._request = value
                End If
            End Set
        End Property
        Public Property error_message() As String
            Get
                Return Me._error_message
            End Get
            Set(ByVal value As String)
                If Me._error_message <> value Then
                    Me._error_message = value
                End If
            End Set
        End Property
        Public Property pty_name() As String
            Get
                Return Me._pty_name
            End Get
            Set(ByVal value As String)
                If Me._pty_name <> value Then
                    Me._pty_name = value
                End If
            End Set
        End Property

        Public Property stu_name() As String
            Get
                Return Me._stu_name
            End Get
            Set(ByVal value As String)
                If Me._stu_name <> value Then
                    Me._stu_name = value
                End If
            End Set
        End Property
        Public Property username() As String
            Get
                Return Me._username
            End Get
            Set(ByVal value As String)
                If Me._username <> value Then
                    Me._username = value
                End If
            End Set
        End Property
        Public Property user_pty_name() As String
            Get
                Return Me._user_pty_name
            End Get
            Set(ByVal value As String)
                If Me._user_pty_name <> value Then
                    Me._user_pty_name = value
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
        Public Property self_reg_inv_hdr_id() As String
            Get
                Return Me._self_reg_inv_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._self_reg_inv_hdr_id <> value Then
                    Me._self_reg_inv_hdr_id = value
                End If
            End Set
        End Property
    End Class
    Public Shared Function GetDateFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim DateVal As String = ""
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Dim accfrmtime As DateTime
        Dim acctotime As DateTime
        Dim accessFromTime As String
        Dim accessToTime As String
        Select Case filterFunction
            Case GridKnownFunction.Between
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    accfrmtime = Regex.Replace(strExpression(0), "[,]", " ")
                    acctotime = Regex.Replace(strExpression(1), "[,]", " ")
                    accessFromTime = Format(Convert.ToDateTime(accfrmtime), "dd-MMM-yy hh.mm.ss.ffffff tt")
                    accessToTime = Format(Convert.ToDateTime(acctotime), "dd-MMM-yy hh.mm.ss.ffffff tt")
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <='{2}') ", fieldName, accessFromTime, accessToTime)
                    Exit Select
                End If
            Case GridKnownFunction.NotBetween
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    accfrmtime = Regex.Replace(strExpression(0), "[,]", " ")
                    acctotime = Regex.Replace(strExpression(1), "[,]", " ")
                    accessFromTime = Format(Convert.ToDateTime(accfrmtime), "dd-MMM-yy hh.mm.ss.ffffff tt")
                    accessToTime = Format(Convert.ToDateTime(acctotime), "dd-MMM-yy hh.mm.ss.ffffff tt")
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, accessFromTime, accessToTime)
                    Exit Select
                End If
            Case GridKnownFunction.IsNull
                filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                Exit Select
            Case GridKnownFunction.NotIsNull
                filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                Exit Select
        End Select

        Return New String(filterExpressionVal)
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rgActivityLogs_ItemCreated(sender As Object, e As GridItemEventArgs)
        If TypeOf e.Item Is GridFilteringItem Then
            Dim filteringItem As GridFilteringItem = e.Item
            If filteringItem IsNot Nothing Then
                Dim dpFrom As RadDatePicker = filteringItem("access_time").Controls(1)
                dpFrom.Width = Unit.Pixel(150)
                Dim dpTo As RadDatePicker = filteringItem("access_time").Controls(4)
                dpTo.Width = Unit.Pixel(150)
            End If
        End If

    End Sub

    'Protected Sub lnkActivityClearFilter_Click(sender As Object, e As EventArgs)
    '    For Each item As GridFilteringItem In rgActivityLogs.MasterTableView.GetItems(GridItemType.FilteringItem)
    '        If item IsNot Nothing Then
    '            Dim dpFrom As RadDatePicker = item("access_time").Controls(1)
    '            dpFrom.Clear()
    '            Dim dpTo As RadDatePicker = item("access_time").Controls(4)
    '            dpTo.Clear()
    '        End If
    '    Next
    'End Sub
End Class
