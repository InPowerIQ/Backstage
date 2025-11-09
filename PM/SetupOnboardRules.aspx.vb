'=========================================================
'' Purpose : To Setup OnBoardProcess.
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Anuranjana A ,        16-Jul-2018           Initial
''  Nandhini R
''
'' Anuranjana A           17-Sep-2018           Added a Dashboard Column in rgTask Grid
''
'' Nandhini R             25-Sep-2018           Added a new allowable value NETWORK_STATUS in Dashboard Combobox.
''
'' Anuranjana A           27-Sep-2018           Fixed issue in rcbDashboard and made query changes for rcbNextProcess and rcbNextTask.
''
'' Anuranjana A,
'' Nandhini R             28-Sep-2018           Made Query Changes in conditon Task rcbCondTask Combobox and enabled the Task value in rcbDecType.
''
'' Anuranjana A           01-Oct-2018           Made Query Changes in rcbCondProcess, rcbCondTask, rcbCondState.
''
'' Anuranjana A           08-Oct-2018           Added attachment column in Response grid.  
''
'' Anuranjana A           23-Oct-2018           To show the latest inserted record in the Grid.
''
'' Anuranjana A           15-Nov-2018           Added display_seq column.
''
'' Anuranjana A           16-Nov-2018           Changed Report calling path via New web service. 
''
'' Anuranjana A           10-Jan-2019           Added Administrative services in Task Dependencies.
''
'' Anuranjana A           17-Jan-2019           Fixed issue in service combobox (rcbCondService_OnClientDropDownClosed).
'' 
'' Sridevi K R            07-Apr-2020           Changed Oracle Output Parameter datatype Varchar to Char - cloud migration
''
' ========================================================

Imports System.Web.Services
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports ReportsWS

Partial Class PM_SetupOnboardRules
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Dim rwAttachment As RadWindow = TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow)
        rwAttachment.OnClientClose = "rwAttachmentOnClientClose"
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetProcess(ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Process)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_process As New Process
        Dim ProcessList As New System.Collections.Generic.List(Of Process)
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty
        Dim l_filterExpression As String = ""
        Dim filterExp As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_process = New Process
            l_process.ErrMsg = "Session Expired"
            ProcessList.Add(l_process)
            Return ProcessList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "active_flag desc, display_seq, entity_type, process_code ", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp
            End If
            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, "process_desc", "UPPER(process_desc)")
            End If
        Next

        Try
            con.Open()

            query = " SELECT                                                " & _
                    "       q.*                                             " & _
                    "       , ROW_NUMBER() OVER ( " & sortExpression & " )  " & _
                    " FROM (                                                " & _
                    "       SELECT " & _
                    "           wfp.wf_process_id " &
                    "           , wfp.process_code " &
                    "           , wfp.process_desc " &
                    "           , wfp.entity_type " &
                    "           , wfp.active_flag " &
                    "           , wfp.display_seq " &
                    "           , DECODE((SELECT COUNT(*) FROM wf_process_txns wfpt WHERE wfpt.wf_process_id = wfp.wf_process_id), 0, 'Y', 'N') editable_flag " & _
                    "       FROM " &
                    "           wf_processes wfp " &
                    "   ) q  " &
                    "  WHERE " &
                    "   1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_process = New Process
                l_process.wf_process_id = dr("wf_process_id").ToString
                l_process.process_code = dr("process_code").ToString
                l_process.process_desc = dr("process_desc").ToString
                l_process.entity_type = dr("entity_type").ToString
                l_process.active_flag = dr("active_flag").ToString
                l_process.editable_flag = dr("editable_flag").ToString
                l_process.display_seq = dr("display_seq").ToString
                l_process.ErrMsg = "SUCCESS"
                ProcessList.Add(l_process)
            Next
        Catch ex As Exception
            l_process = New Process
            l_process.ErrMsg = ex.Message.Replace("""", "'")
            ProcessList.Add(l_process)
        Finally
            da.Dispose()
            ds.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return ProcessList
    End Function

    Public Class Process
        Private _wf_process_id As String
        Private _entity_type As String
        Private _process_code As String
        Private __process_desc As String
        Private _active_flag As String
        Private _notes As String
        Private _editable_flag As String
        Private _display_seq As String
        Private _ErrMsg As String

        Public Property wf_process_id() As String
            Get
                Return Me._wf_process_id
            End Get
            Set(ByVal value As String)
                If Me._wf_process_id <> value Then
                    Me._wf_process_id = value
                End If
            End Set
        End Property

        Public Property entity_type() As String
            Get
                Return Me._entity_type
            End Get
            Set(ByVal value As String)
                If Me._entity_type <> value Then
                    Me._entity_type = value
                End If
            End Set
        End Property

        Public Property process_code() As String
            Get
                Return Me._process_code
            End Get
            Set(ByVal value As String)
                If Me._process_code <> value Then
                    Me._process_code = value
                End If
            End Set
        End Property

        Public Property process_desc() As String
            Get
                Return Me.__process_desc
            End Get
            Set(ByVal value As String)
                If Me.__process_desc <> value Then
                    Me.__process_desc = value
                End If
            End Set
        End Property

        Public Property active_flag() As String
            Get
                Return Me._active_flag
            End Get
            Set(ByVal value As String)
                If Me._active_flag <> value Then
                    Me._active_flag = value
                End If
            End Set
        End Property

        Public Property display_seq() As String
            Get
                Return Me._display_seq
            End Get
            Set(ByVal value As String)
                If Me._display_seq <> value Then
                    Me._display_seq = value
                End If
            End Set
        End Property

        Public Property editable_flag() As String
            Get
                Return Me._editable_flag
            End Get
            Set(ByVal value As String)
                If Me._editable_flag <> value Then
                    Me._editable_flag = value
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
    Public Shared Function GetProcessDependencies(ByVal ProcessId As String, ByVal TaskId As String) As System.Collections.Generic.IList(Of ProcessDependencyList)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_Processdependencies As New ProcessDependencyList
        Dim ProcessDependenciesList As New System.Collections.Generic.List(Of ProcessDependencyList)
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Processdependencies = New ProcessDependencyList
            l_Processdependencies.ErrMsg = "Session Expired"
            ProcessDependenciesList.Add(l_Processdependencies)
            Return ProcessDependenciesList
        End If

        Try
            con.Open()

            query = " SELECT " & _
                            "              'Process'                             Type " & _
                            "              , wc.wf_process_id " & _
                            "              , wfp.process_code         code " & _
                            "              , wfp.process_desc code_desc " & _
                            "              , 'Child'                 dep_Type " & _
                            "              , 1                           sort_order " & _
                            " FROM " & _
                            "              wf_processes wp " & _
                            "              JOIN wf_conditions       wc          ON ( wp.wf_process_id = wc.wf_process_id ) " & _
                            "              JOIN wf_processes         wfp        ON ( wc.cond_wf_process_id = wfp.wf_process_id ) " & _
                            " WHERE " & _
                            "              wp.wf_process_id = " & ProcessId & _
                            " UNION ALL " & _
                            " SELECT " & _
                            "              'Process'                             Type " & _
                            "              , wc.wf_process_id " & _
                            "               , wfp.process_code        code " & _
                            "              , wfp.process_desc code_desc " & _
                            "              , 'Parent'                             dep_Type " & _
                            "              , 0                           sort_order " & _
                            " FROM " & _
                            "              wf_processes wp " & _
                            "              JOIN wf_conditions       wc          ON ( wp.wf_process_id = wc.cond_wf_process_id ) " & _
                            "              JOIN wf_processes         wfp        ON ( wc.wf_process_id = wfp.wf_process_id ) " & _
                            " WHERE " & _
                            "              wp.wf_process_id =  " & ProcessId & _
                            " UNION ALL " & _
                            " SELECT " & _
                            "              'Response'                          Type " & _
                            "              , wfp.wf_process_id " & _
                            "              , wfp.process_code         code " & _
                            "              , wfp.process_desc code_desc " & _
                            "              , null                      dep_Type " & _
                            "              , 2                           sort_order " & _
                            " FROM " & _
                            "              wf_processes    wp " & _
                            "              JOIN wf_responses         wr          ON ( wp.wf_process_id = wr.followup_wf_process_id ) " & _
                            "              JOIN wf_processes         wfp        ON ( wr.followup_wf_process_id = wfp.wf_process_id ) " & _
                            " WHERE " & _
                            "              wp.wf_process_id = " & ProcessId & _
                            " UNION ALL " & _
                            " SELECT " & _
                            "              'Task'                   Type " & _
                            "              , wc.cond_wf_task_id " & _
                            "              , wft.task_code code " & _
                            "              , wft.task_desc  code_desc " & _
                            "              , 'Child'                 dep_Type " & _
                            "              , 1                           sort_order " & _
                            " FROM " & _
                            "              wf_processes    wp " & _
                            "              JOIN wf_conditions       wc          ON ( wp.wf_process_id = wc.wf_process_id ) " & _
                            "              JOIN wf_tasks   wft         ON ( wc.cond_wf_task_id = wft.wf_task_id ) " & _
                            " WHERE " & _
                            "              wp.wf_process_id = " & ProcessId & _
                            " UNION ALL " & _
                            " SELECT " & _
                            "              'Task'                   Type " & _
                            "              , wc.wf_task_id " & _
                            "              , wft.task_code code " & _
                            "              , wft.task_desc code_desc" & _
                            "              , 'Parent'                             dep_Type " & _
                            "              , 1                           sort_order " & _
                            " FROM " & _
                            "              wf_processes    wp " & _
                            "              JOIN wf_conditions       wc          ON ( wp.wf_process_id = wc.cond_wf_process_id ) " & _
                            "              JOIN wf_tasks   wft         ON ( wc.wf_task_id = wft.wf_task_id ) " & _
                            " WHERE " & _
                            "              wp.wf_process_id =  " & ProcessId & _
                            " ORDER BY " & _
                            "              sort_order " & _
                            "              , dep_type " & _
                            "              , code "



            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_Processdependencies = New ProcessDependencyList
                l_Processdependencies.code = dr("code").ToString
                l_Processdependencies.code_desc = dr("code_desc").ToString
                l_Processdependencies.Type = dr("Type").ToString
                l_Processdependencies.dep_Type = dr("dep_Type").ToString
                l_Processdependencies.ErrMsg = "SUCCESS"
                ProcessDependenciesList.Add(l_Processdependencies)
            Next
        Catch ex As Exception
            l_Processdependencies = New ProcessDependencyList
            l_Processdependencies.ErrMsg = ex.Message.Replace("""", "'")
            ProcessDependenciesList.Add(l_Processdependencies)
        Finally
            da.Dispose()
            ds.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return ProcessDependenciesList
    End Function

    Public Class ProcessDependencyList
        Private _ErrMsg As String
        Private _code As String
        Private _code_desc As String
        Private _Type As String
        Private _dep_Type As String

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

        Public Property dep_Type() As String
            Get
                Return Me._dep_Type
            End Get
            Set(ByVal value As String)
                If Me._dep_Type <> value Then
                    Me._dep_Type = value
                End If
            End Set
        End Property

        Public Property code_desc() As String
            Get
                Return Me._code_desc
            End Get
            Set(ByVal value As String)
                If Me._code_desc <> value Then
                    Me._code_desc = value
                End If
            End Set
        End Property

        Public Property Type() As String
            Get
                Return Me._Type
            End Get
            Set(ByVal value As String)
                If Me._Type <> value Then
                    Me._Type = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ProcessSave(ByVal mode As String, ByVal Code As String, ByVal Description As String, ByVal Enity As String, ByVal Active_Flag As String, ByVal rntbDisplaySeq As String, ByVal ProcessId As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_Process As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            con.Open()
            query = "   DECLARE " & _
                    "       l_err_point	NUMBER := 0 ; " & _
                    "       l_err_code  NUMBER ;    " & _
                    "   BEGIN " & _
                    "       IF :P_MODE = 'INSERT' THEN " & _
                    "           l_err_point := 1 ; " & _
                    "           INSERT INTO " & _
                    "               wf_processes   ( " & _
                    "                   entity_type " & _
                    " 	                , process_code " & _
                    " 	                , process_desc " & _
                    "                   , display_seq " & _
                    " 	                , active_flag " & _
                    "                              ) " & _
                    "               VALUES  ( " & _
                    " 	                    :P_ENTITY_TYPE " & _
                    " 	                    , :P_PROCESS_CODE " & _
                    " 	                    , :P_PROCESS_DESC " & _
                    "                       , :P_DISPLAY_SEQ  " & _
                    " 	                    , :P_ACTIVE_FLAG " & _
                    "                       ) " & _
                    "           RETURNING " & _
                    " 	            wf_process_id " & _
                    "           INTO " & _
                    "               :P_WF_PROCESS_ID ; " & _
                    "       ELSIF :P_MODE = 'UPDATE' THEN " & _
                    "           l_err_point := 2 ; " & _
                    "           UPDATE  " & _
                    "               wf_processes  " & _
                    "           SET  " & _
                    " 	            entity_type	    = :P_ENTITY_TYPE  " & _
                    "               , process_code	= :P_PROCESS_CODE  " & _
                    "               , process_desc	= :P_PROCESS_DESC  " & _
                    "               , display_seq   = :P_DISPLAY_SEQ    " & _
                    "               , active_flag	= :P_ACTIVE_FLAG " & _
                    "           WHERE " & _
                    "               wf_process_id = :P_WF_PROCESS_ID ; " & _
                    "       ELSIF :P_MODE = 'DELETE' THEN " & _
                    "           l_err_point := 3 ; " & _
                    "           DELETE FROM wf_processes WHERE wf_process_id = :P_WF_PROCESS_ID ; " & _
                    "       END IF ; " & _
                    "       :P_MESSAGE := 'SUCCESS' ; " & _
                    "   EXCEPTION " & _
                    "       WHEN OTHERS THEN " & _
                    "           l_err_code := SQLCODE ; " & _
                    "           IF l_err_code = -2292 THEN " & _
                    "               :P_MESSAGE := 'REF_EXISTS';  " & _
                    "           ELSIF l_err_code = -1 THEN      " & _
                    "               :P_MESSAGE := 'DUPLICATE_PROCESS';  " & _
                    "           ELSE " & _
                    " 	        :P_MESSAGE := 'ERROR' || l_err_point || ' IN MANAGE WF_PROCESSES - ' || SQLERRM ; " & _
                    "           END IF ; " & _
                    " 	        ROLLBACK ; " & _
                    "   END; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_Process = New OracleParameter("P_WF_PROCESS_ID", OracleType.Number, 10)
            l_Process.Direction = ParameterDirection.InputOutput
            If ProcessId = "" Then
                l_Process.Value = DBNull.Value
            Else
                l_Process.Value = ProcessId
            End If
            cmd.Parameters.Add(l_Process)
            cmd.Parameters.Add("P_ENTITY_TYPE", OracleType.VarChar, 20).Value = IIf(Enity <> "", Enity, DBNull.Value)
            cmd.Parameters.Add("P_PROCESS_CODE", OracleType.VarChar, 20).Value = IIf(Code <> "", Code, DBNull.Value)
            cmd.Parameters.Add("P_PROCESS_DESC", OracleType.VarChar, 225).Value = IIf(Description <> "", Description, DBNull.Value)
            cmd.Parameters.Add("P_ACTIVE_FLAG", OracleType.VarChar, 1).Value = IIf(Active_Flag <> "", Active_Flag, DBNull.Value)
            cmd.Parameters.Add("P_DISPLAY_SEQ", OracleType.Number, 5).Value = IIf(rntbDisplaySeq <> "", rntbDisplaySeq, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If mode <> "DELETE" Then
                    result = result + "|" + l_Process.Value.ToString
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetTask(ByVal SortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression), ByVal ProcessId As String) As System.Collections.Generic.IList(Of Task)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_task As New Task
        Dim l_filterExpression As String = ""
        Dim TaskList As New System.Collections.Generic.List(Of Task)
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty
        Dim filterExp As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_task = New Task
            l_task.ErrMsg = "Session Expired"
            TaskList.Add(l_task)
            Return TaskList
        End If
        SortExpression = " ORDER BY " & If(SortExpression = String.Empty, " active_flag desc , display_seq, task_code ", SortExpression)

        For Each expression As GridFilterExpression In filterExpressionList
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp
            End If
            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, "task_desc", "UPPER(task_desc)")
            End If
            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, "db_column", "UPPER(db_column)")
            End If
        Next

        Try
            con.Open()

            query =
                    " SELECT                                                " &
                    "       q.*                                             " &
                    "       , ROW_NUMBER() OVER ( " & SortExpression & " )  " &
                    " FROM (                                                " &
                    "   SELECT              " &
                    "       wft.wf_task_id  " &
                    "       , wft.task_code " &
                    "       , wft.task_desc " &
                    "       , wft.role_name " &
                    "       , DECODE(wft.dashboard_column, 'REPORT_DESC', 'Report Description', 'RESOLVED_DATE', 'Resolved Date', 'NETWORK_STATUS', 'Network Status')  db_column " &
                    "       , dashboard_column " &
                    "       , v.role_description " &
                    "       , wft.active_flag " &
                    "       , wfc.wf_carr_id  " &
                    "       , wfc.wf_carr_name " &
                    "       , wfc.wf_carr_code " &
                    "       , wft.display_seq  " &
                    "       , DECODE((SELECT COUNT(*) FROM wf_task_txns wftt WHERE wftt.wf_task_id = wft.wf_task_id), 0, 'Y', 'N') editable_flag " &
                    "   FROM  " &
                    "       wf_processes            wfp " &
                    "       JOIN wf_tasks		    wft	ON ( wft.wf_process_id = wfp.wf_process_id ) " &
                    "       JOIN vw_wf_roles        v   ON (v.role_name = wft.role_name) " &
                    "       LEFT JOIN wf_carriers	wfc	ON ( wfc.wf_carr_id = wft.wf_carr_id ) " &
                    "   WHERE  " &
                    "       wft.wf_process_id = " & ProcessId &
                    "      ) q  " &
                    " WHERE " &
                    "   1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_task = New Task
                l_task.wf_task_id = dr("wf_task_id").ToString
                l_task.task_code = dr("task_code").ToString
                l_task.task_desc = dr("task_desc").ToString
                l_task.role_name = dr("role_name").ToString
                l_task.role_description = dr("role_description").ToString
                l_task.active_flag = dr("active_flag").ToString
                l_task.dashboard_column = dr("dashboard_column").ToString
                l_task.db_column = dr("db_column").ToString
                l_task.editable_flag = dr("editable_flag").ToString
                l_task.ErrMsg = "SUCCESS"
                l_task.wf_carr_name = dr("wf_carr_name").ToString
                l_task.wf_carr_code = dr("wf_carr_code").ToString
                l_task.wf_carr_id = dr("wf_carr_id").ToString
                l_task.display_seq = dr("display_seq").ToString
                TaskList.Add(l_task)
            Next
        Catch ex As Exception
            l_task = New Task
            l_task.ErrMsg = ex.Message.Replace("""", "'")
            TaskList.Add(l_task)
        Finally
            da.Dispose()
            ds.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return TaskList
    End Function

    Public Class Task
        Private _wf_task_id As String
        Private _task_code As String
        Private _task_desc As String
        Private _active_flag As String
        Private _wf_carr_code As String
        Private _wf_carr_name As String
        Private _wf_carr_id As String
        Private _role_name As String
        Private _role_description As String
        Private _ErrMsg As String
        Private _editable_flag As String
        Private _dashboard_column As String
        Private _db_column As String
        Private _display_seq As String


        Public Property wf_task_id() As String
            Get
                Return Me._wf_task_id
            End Get
            Set(ByVal value As String)
                If Me._wf_task_id <> value Then
                    Me._wf_task_id = value
                End If
            End Set
        End Property

        Public Property db_column() As String
            Get
                Return Me._db_column
            End Get
            Set(ByVal value As String)
                If Me._db_column <> value Then
                    Me._db_column = value
                End If
            End Set
        End Property

        Public Property wf_carr_id() As String
            Get
                Return Me._wf_carr_id
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_id <> value Then
                    Me._wf_carr_id = value
                End If
            End Set
        End Property

        Public Property task_code() As String
            Get
                Return Me._task_code
            End Get
            Set(ByVal value As String)
                If Me._task_code <> value Then
                    Me._task_code = value
                End If
            End Set
        End Property


        Public Property display_seq() As String
            Get
                Return Me._display_seq
            End Get
            Set(ByVal value As String)
                If Me._display_seq <> value Then
                    Me._display_seq = value
                End If
            End Set
        End Property

        Public Property task_desc() As String
            Get
                Return Me._task_desc
            End Get
            Set(ByVal value As String)
                If Me._task_desc <> value Then
                    Me._task_desc = value
                End If
            End Set
        End Property

        Public Property role_name() As String
            Get
                Return Me._role_name
            End Get
            Set(ByVal value As String)
                If Me._role_name <> value Then
                    Me._role_name = value
                End If
            End Set
        End Property

        Public Property role_description() As String
            Get
                Return Me._role_description
            End Get
            Set(ByVal value As String)
                If Me._role_description <> value Then
                    Me._role_description = value
                End If
            End Set
        End Property

        Public Property dashboard_column() As String
            Get
                Return Me._dashboard_column
            End Get
            Set(ByVal value As String)
                If Me._dashboard_column <> value Then
                    Me._dashboard_column = value
                End If
            End Set
        End Property

        Public Property editable_flag() As String
            Get
                Return Me._editable_flag
            End Get
            Set(ByVal value As String)
                If Me._editable_flag <> value Then
                    Me._editable_flag = value
                End If
            End Set
        End Property

        Public Property active_flag() As String
            Get
                Return Me._active_flag
            End Get
            Set(ByVal value As String)
                If Me._active_flag <> value Then
                    Me._active_flag = value
                End If
            End Set
        End Property

        Public Property wf_carr_code() As String
            Get
                Return Me._wf_carr_code
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_code <> value Then
                    Me._wf_carr_code = value
                End If
            End Set
        End Property

        Public Property wf_carr_name() As String
            Get
                Return Me._wf_carr_name
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_name <> value Then
                    Me._wf_carr_name = value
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
    Public Shared Function TaskSave(ByVal mode As String, ByVal Code As String, ByVal Description As String, ByVal roleId As String, ByVal carrId As String, ByVal DashboardColumn As String, ByVal ProcessId As String, ByVal TaskId As String, ByVal ActiveFlag As String, ByVal rntbTaskSeq As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_Task As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            con.Open()
            query = "   DECLARE " & _
                   "       l_err_point	NUMBER := 0 ; " & _
                   "       l_err_code  NUMBER ;    " & _
                               "   BEGIN " & _
                   "       IF :P_MODE = 'INSERT' THEN " & _
                   "           l_err_point := 1 ; " & _
                   "           INSERT INTO " & _
                   "               wf_tasks   ( " & _
                   "                      task_code " & _
                   " 	                , task_desc " & _
                   " 	                , role_name " & _
                   "                    , dashboard_column " & _
                   "                    , wf_process_id " & _
                   " 	                , wf_carr_id " & _
                   "                    , active_flag " & _
                   "                    , display_seq " & _
                   "                              ) " & _
                   "               VALUES  ( " & _
                   " 	                      :P_TASK_CODE " & _
                   " 	                    , :P_TASK_DESC " & _
                   " 	                    , :P_ROLE_NAME " & _
                   "                        , :P_DASHBOARD_COLUMN " & _
                   "                        , :P_WF_PROCESS_ID " & _
                   " 	                    , :P_WF_CARR_ID " & _
                   "                        , :P_ACTIVE_FLAG " & _
                   "                        , :P_DISPLAY_SEQ " & _
                   "                       ) " & _
                   "           RETURNING " & _
                   " 	            wf_task_id " & _
                   "           INTO " & _
                   "               :P_WF_TASK_ID ; " & _
                   "       ELSIF :P_MODE = 'UPDATE' THEN " & _
                   "           l_err_point := 2 ; " & _
                   "           UPDATE  " & _
                   "               wf_tasks  " & _
                   "           SET  " & _
                   " 	            task_code	= :P_TASK_CODE  " & _
                   "               , task_desc	= :P_TASK_DESC  " & _
                   "               , role_name = :P_ROLE_NAME " & _
                   "               , dashboard_column = :P_DASHBOARD_COLUMN " & _
                   "               , active_flag= :P_ACTIVE_FLAG " & _
                   "               , display_seq = :P_DISPLAY_SEQ " & _
                   "               , WF_CARR_ID = :P_WF_CARR_ID" & _
                   "           WHERE " & _
                   "               wf_task_id = :P_WF_TASK_ID  ; " & _
                   "       ELSIF :P_MODE = 'DELETE' THEN " & _
                   "           l_err_point := 3 ; " & _
                   "           DELETE FROM wf_tasks  WHERE wf_task_id = :P_WF_TASK_ID ; " & _
                   "       END IF ; " & _
                   "       :P_MESSAGE := 'SUCCESS' ; " & _
                   "   EXCEPTION " & _
                   "       WHEN OTHERS THEN " & _
                   "           l_err_code := SQLCODE ; " & _
                   "           IF l_err_code = -2292 THEN " & _
                   "               :P_MESSAGE := 'REF_EXISTS';  " & _
                   "           ELSIF l_err_code = -1 THEN      " & _
                   "               :P_MESSAGE := 'DUPLICATE_TASK';  " & _
                   "           ELSE " & _
                   " 	        :P_MESSAGE := 'ERROR' || l_err_point || ' IN MANAGE WF_TASKS - ' || SQLERRM ; " & _
                   "            END IF; " & _
                   " 	        ROLLBACK ; " & _
                   "   END; "


            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_Task = New OracleParameter("P_WF_TASK_ID", OracleType.Number, 10)
            l_Task.Direction = ParameterDirection.InputOutput
            If TaskId = "" Then
                l_Task.Value = DBNull.Value
            Else
                l_Task.Value = TaskId
            End If
            cmd.Parameters.Add(l_Task)
            cmd.Parameters.Add("P_TASK_CODE", OracleType.VarChar, 20).Value = IIf(Code <> "", Code, DBNull.Value)
            cmd.Parameters.Add("P_TASK_DESC", OracleType.VarChar, 255).Value = IIf(Description <> "", Description, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_ROLE_NAME", OracleType.VarChar, 20).Value = IIf(roleId <> "", roleId, DBNull.Value)
            cmd.Parameters.Add("P_DASHBOARD_COLUMN", OracleType.VarChar, 20).Value = IIf(DashboardColumn <> "", DashboardColumn, DBNull.Value)
            cmd.Parameters.Add("P_WF_CARR_ID", OracleType.Number, 10).Value = IIf(carrId <> "", carrId, DBNull.Value)
            cmd.Parameters.Add("P_WF_PROCESS_ID", OracleType.Number, 10).Value = IIf(ProcessId <> "", ProcessId, DBNull.Value)
            cmd.Parameters.Add("P_ACTIVE_FLAG", OracleType.VarChar, 1).Value = IIf(ActiveFlag <> "", ActiveFlag, DBNull.Value)
            cmd.Parameters.Add("P_DISPLAY_SEQ", OracleType.Number, 5).Value = IIf(rntbTaskSeq <> "", rntbTaskSeq, DBNull.Value)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If mode <> "DELETE" Then
                    result = result + "|" + l_Task.Value.ToString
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCarrier(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " & _
                    " wf_carr_id " & _
                    " , wf_carr_code " & _
                    " , wf_carr_name " & _
                " FROM " & _
                    " wf_carriers " & _
                " ORDER BY " & _
                    " wf_carr_code "

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daGroup As New OracleDataAdapter(cmd)
        Dim dtGroup As New DataTable()

        Try
            con.Open()
            daGroup.Fill(dtGroup)
            For Each dtRow As DataRow In dtGroup.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("wf_carr_code").ToString()
                itemData.Value = dtRow("wf_carr_id").ToString()
                itemData.Attributes("wf_carr_name") = dtRow("wf_carr_name").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtGroup.Dispose()
            daGroup.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRole(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " & _
                    "  role_name " & _
                    " , role_description " & _
                " FROM " & _
                    " vw_wf_roles " & _
                " ORDER BY " & _
                    " role_name "

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daGroup As New OracleDataAdapter(cmd)
        Dim dtGroup As New DataTable()

        Try
            con.Open()
            daGroup.Fill(dtGroup)
            For Each dtRow As DataRow In dtGroup.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("role_name").ToString()
                itemData.Value = dtRow("role_name").ToString()
                itemData.Attributes("role_description") = dtRow("role_description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtGroup.Dispose()
            daGroup.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetDependencies(ByVal TaskId As String) As System.Collections.Generic.IList(Of Dependencies)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_dependencies As New Dependencies
        Dim DependenciesList As New System.Collections.Generic.List(Of Dependencies)
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_dependencies = New Dependencies
            l_dependencies.ErrMsg = "Session Expired"
            DependenciesList.Add(l_dependencies)
            Return DependenciesList
        End If

        Try
            con.Open()

            query = "  SELECT " & _
                              " 'Task        '                  Type" & _
                              " , wc.wf_task_id  " & _
                              " , wft.task_code                 code" & _
                              " , wft.task_desc                 code_desc" & _
                              " , 'Child'                       dep_Type" & _
                              " , 0                             sort_order " & _
                    "  FROM   " & _
                              " wf_tasks                  wt  " & _
                              " JOIN wf_conditions        wc          ON ( wt.wf_task_id = wc.wf_task_id )   " & _
                              " JOIN wf_tasks             wft         ON ( wc.cond_wf_task_id = wft.wf_task_id ) " & _
                    "  WHERE  " & _
                              " wt.wf_task_id = " & TaskId & _
                    "  UNION ALL " & _
                    "  SELECT " & _
                              " 'Task       '               Type" & _
                              " , wc.wf_task_id  " & _
                              " , wft.task_code             code" & _
                              " , wft.task_desc             code_desc" & _
                              " , 'Parent'                  dep_Type" & _
                              " , 0                         sort_order " & _
                    "  FROM   " & _
                              " wf_tasks                  wt " & _
                              " JOIN wf_conditions        wc          ON ( wt.wf_task_id = wc.cond_wf_task_id ) " & _
                              " JOIN wf_tasks             wft         ON ( wc.wf_task_id = wft.wf_task_id ) " & _
                    "  WHERE  " & _
                              "   wt.wf_task_id = " & TaskId & _
                    " UNION ALL " & _
                    " SELECT  " & _
                              " 'Response      '             Type" & _
                              " ,wft.wf_task_id   " & _
                              " , wft.task_code              code" & _
                              " , wft.task_desc              code_desc" & _
                              " , ''                     dep_Type" & _
                              " , 2                          sort_order " & _
                    " FROM    " & _
                              "   wf_tasks                 wt " & _
                              "   JOIN wf_responses        wr           ON ( wt.wf_task_id = wr.followup_wf_task_id )" & _
                              "   JOIN wf_tasks            wft          ON ( wr.wf_task_id = wft.wf_task_id ) " & _
                    " WHERE   " & _
                              " wt.wf_task_id = " & TaskId & _
                    " UNION ALL" & _
                    " SELECT  " & _
                              " 'Process    '                          Type " & _
                              " , wc.wf_process_id " & _
                              " , wfp.process_code                      code " & _
                              "  , wfp.process_desc                     code_desc " & _
                              " , 'Child'                              dep_Type " & _
                              " , 1                                    sort_order " & _
                    " FROM    " & _
                              "  wf_tasks  wt " & _
                              "   JOIN wf_conditions        wc          ON ( wt.wf_task_id = wc.wf_task_id ) " & _
                              " JOIN wf_processes           wfp         ON ( wc.cond_wf_process_id = wfp.wf_process_id ) " & _
                    "  WHERE  " & _
                              " wt.wf_task_id = " & TaskId & _
                    " UNION ALL" & _
                    " SELECT " & _
                             "  ' Process        '                     Type " & _
                             "  , wc.wf_task_id " & _
                             " , wfp.process_code                   code " & _
                             "  , wfp.process_desc                  code_desc" & _
                             " , 'Parent'                           dep_Type " & _
                             " , 1                                  sort_order " & _
                    " FROM   " & _
                             "  wf_tasks                              wt " & _
                             "  JOIN wf_conditions        wc          ON ( wt.wf_task_id = wc.cond_wf_task_id ) " & _
                             "  JOIN wf_processes         wfp         ON ( wc.wf_process_id = wfp.wf_process_id ) " & _
                    " WHERE  " & _
                             " wt.wf_task_id = " & TaskId & _
                    " ORDER BY   " & _
                             "   sort_order " & _
                             "  , dep_type " & _
                             "  , code "



            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_dependencies = New Dependencies
                l_dependencies.code = dr("code").ToString
                l_dependencies.code_desc = dr("code_desc").ToString
                l_dependencies.Type = dr("Type").ToString
                l_dependencies.dep_Type = dr("dep_Type").ToString
                l_dependencies.ErrMsg = "SUCCESS"
                DependenciesList.Add(l_dependencies)
            Next
        Catch ex As Exception
            l_dependencies = New Dependencies
            l_dependencies.ErrMsg = ex.Message.Replace("""", "'")
            DependenciesList.Add(l_dependencies)
        Finally
            da.Dispose()
            ds.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return DependenciesList
    End Function

    Public Class Dependencies
        Private _ErrMsg As String
        Private _code As String
        Private _code_desc As String
        Private _Type As String
        Private _dep_Type As String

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

        Public Property dep_Type() As String
            Get
                Return Me._dep_Type
            End Get
            Set(ByVal value As String)
                If Me._dep_Type <> value Then
                    Me._dep_Type = value
                End If
            End Set
        End Property

        Public Property code_desc() As String
            Get
                Return Me._code_desc
            End Get
            Set(ByVal value As String)
                If Me._code_desc <> value Then
                    Me._code_desc = value
                End If
            End Set
        End Property

        Public Property Type() As String
            Get
                Return Me._Type
            End Get
            Set(ByVal value As String)
                If Me._Type <> value Then
                    Me._Type = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetResponse(ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression), ByVal TaskId As String) As System.Collections.Generic.IList(Of ResponseClass)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_Response As New ResponseClass
        Dim ResponseList As New System.Collections.Generic.List(Of ResponseClass)
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty
        Dim l_filterExpression As String = ""
        Dim filterExp As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " active_flag desc , display_seq", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp
            End If
            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, "response_desc", "UPPER(response_desc)")
            End If
        Next
        If HttpContext.Current.Session("username") Is Nothing Then
            l_Response = New ResponseClass
            l_Response.ErrMsg = "Session Expired"
            ResponseList.Add(l_Response)
            Return ResponseList
        End If

        Try
            con.Open()
            query = " SELECT                                                " & _
                    "       q.*                                             " & _
                    "       , ROW_NUMBER() OVER ( " & sortExpression & " )  " & _
                    " FROM  (                                                 " & _
                        "   SELECT " & _
                             " wfr.wf_resp_id " & _
                            " , wfr.response_desc " & _
                            " , wfr.notes " & _
                            " , wfp.wf_process_id " & _
                            " , wfp.process_code	    next_process " & _
                            " , wfp.process_desc	    next_process_desc" & _
                            " , wft.wf_task_id " & _
                            " , wft.task_code		    next_task " & _
                            " , wft.task_desc           next_task_desc" & _
                            " , wfr.followup_days  " & _
                            " , wfr.active_flag " & _
                            " , wfr.followup_wf_task_id " & _
                            " , wfr.followup_wf_process_id " & _
                            " , wfr.display_description " & _
                            " , wfr.display_seq " & _
                            " , DECODE((SELECT COUNT(*) FROM wf_task_txn_dtls wftd WHERE wftd.wf_resp_id = wfr.wf_resp_id), 0, 'Y', 'N') editable_flag " & _
                            " , ( SELECT COUNT(att.att_id) FROM attachments att WHERE att.wf_resp_id = wfr.wf_resp_id) att_count " & _
                        " FROM " & _
                            " wf_responses	 	        wfr " & _
                            " LEFT JOIN wf_processes 	wfp	ON ( wfp.wf_process_id = wfr.followup_wf_process_id ) " & _
                            " LEFT JOIN wf_tasks	    wft	ON ( wft.wf_task_id = wfr.followup_wf_task_id ) " & _
                        " WHERE  " & _
                            " wfr.wf_task_id = " & TaskId & _
                    " ) q  " & _
                         "WHERE" & _
                            "   1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_Response = New ResponseClass
                l_Response.wf_resp_id = dr("wf_resp_id").ToString
                l_Response.wf_process_id = dr("wf_process_id").ToString
                l_Response.wf_task_id = dr("wf_task_id").ToString
                l_Response.response_desc = dr("response_desc").ToString
                l_Response.next_process = dr("next_process").ToString
                l_Response.next_task = dr("next_task").ToString
                l_Response.next_process_desc = dr("next_process_desc").ToString
                l_Response.next_task_desc = dr("next_task_desc").ToString
                l_Response.followup_days = dr("followup_days").ToString
                l_Response.active_flag = dr("active_flag").ToString
                l_Response.display_description = dr("display_description").ToString
                l_Response.notes = dr("notes").ToString
                l_Response.followup_wf_task_id = dr("followup_wf_task_id").ToString
                l_Response.followup_wf_process_id = dr("followup_wf_process_id").ToString
                l_Response.editable_flag = dr("editable_flag").ToString
                l_Response.att_count = dr("att_count").ToString
                l_Response.display_seq = dr("display_seq").ToString
                l_Response.ErrMsg = "SUCCESS"
                ResponseList.Add(l_Response)
            Next

        Catch ex As Exception
            l_Response = New ResponseClass
            l_Response.ErrMsg = ex.Message.Replace("""", "'")
            ResponseList.Add(l_Response)
        Finally

            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ResponseList

    End Function

    Public Class ResponseClass
        Private _wf_resp_id As String
        Private _wf_process_id As String
        Private _followup_wf_task_id As String
        Private _followup_wf_process_id As String
        Private _wf_task_id As String
        Private _response_desc As String
        Private _next_process As String
        Private _editable_flag As String
        Private _next_task As String
        Private _next_task_desc As String
        Private _next_process_desc As String
        Private _followup_days As String
        Private _active_flag As String
        Private _notes As String
        Private _display_description As String
        Private _att_count As String
        Private _ErrMsg As String
        Private _display_seq As String

        Public Property wf_resp_id() As String
            Get
                Return Me._wf_resp_id
            End Get
            Set(ByVal value As String)
                If Me._wf_resp_id <> value Then
                    Me._wf_resp_id = value
                End If
            End Set
        End Property

        Public Property followup_wf_task_id() As String
            Get
                Return Me._followup_wf_task_id
            End Get
            Set(ByVal value As String)
                If Me._followup_wf_task_id <> value Then
                    Me._followup_wf_task_id = value
                End If
            End Set
        End Property

        Public Property followup_wf_process_id() As String
            Get
                Return Me._followup_wf_process_id
            End Get
            Set(ByVal value As String)
                If Me._followup_wf_process_id <> value Then
                    Me._followup_wf_process_id = value
                End If
            End Set
        End Property

        Public Property wf_process_id() As String
            Get
                Return Me._wf_process_id
            End Get
            Set(ByVal value As String)
                If Me._wf_process_id <> value Then
                    Me._wf_process_id = value
                End If
            End Set
        End Property

        Public Property wf_task_id() As String
            Get
                Return Me._wf_task_id
            End Get
            Set(ByVal value As String)
                If Me._wf_task_id <> value Then
                    Me._wf_task_id = value
                End If
            End Set
        End Property

        Public Property response_desc() As String
            Get
                Return Me._response_desc
            End Get
            Set(ByVal value As String)
                If Me._response_desc <> value Then
                    Me._response_desc = value
                End If
            End Set
        End Property

        Public Property display_description() As String
            Get
                Return Me._display_description
            End Get
            Set(ByVal value As String)
                If Me._display_description <> value Then
                    Me._display_description = value
                End If
            End Set
        End Property

        Public Property next_task_desc() As String
            Get
                Return Me._next_task_desc
            End Get
            Set(ByVal value As String)
                If Me._next_task_desc <> value Then
                    Me._next_task_desc = value
                End If
            End Set
        End Property

        Public Property display_seq() As String
            Get
                Return Me._display_seq
            End Get
            Set(ByVal value As String)
                If Me._display_seq <> value Then
                    Me._display_seq = value
                End If
            End Set
        End Property

        Public Property next_process() As String
            Get
                Return Me._next_process
            End Get
            Set(ByVal value As String)
                If Me._next_process <> value Then
                    Me._next_process = value
                End If
            End Set
        End Property

        Public Property editable_flag() As String
            Get
                Return Me._editable_flag
            End Get
            Set(ByVal value As String)
                If Me._editable_flag <> value Then
                    Me._editable_flag = value
                End If
            End Set
        End Property

        Public Property next_process_desc() As String
            Get
                Return Me._next_process_desc
            End Get
            Set(ByVal value As String)
                If Me._next_process_desc <> value Then
                    Me._next_process_desc = value
                End If
            End Set
        End Property

        Public Property next_task() As String
            Get
                Return Me._next_task
            End Get
            Set(ByVal value As String)
                If Me._next_task <> value Then
                    Me._next_task = value
                End If
            End Set
        End Property

        Public Property followup_days() As String
            Get
                Return Me._followup_days
            End Get
            Set(ByVal value As String)
                If Me._followup_days <> value Then
                    Me._followup_days = value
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

        Public Property active_flag() As String
            Get
                Return Me._active_flag
            End Get
            Set(ByVal value As String)
                If Me._active_flag <> value Then
                    Me._active_flag = value
                End If
            End Set
        End Property

        Public Property att_count() As String
            Get
                Return Me._att_count
            End Get
            Set(ByVal value As String)
                If Me._att_count <> value Then
                    Me._att_count = value
                End If
            End Set
        End Property

        Public Property notes() As String
            Get
                Return Me._notes
            End Get
            Set(ByVal value As String)
                If Me._notes <> value Then
                    Me._notes = value
                End If
            End Set
        End Property
    End Class

    ''Added by Anuranjana A on  16-Nov-2018 for Report calling path via New web service 
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunWfChart(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "WfChart", ParamList, "pdf")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetNextProcess(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " & _
                    " wf_process_id " & _
                    " , process_code " & _
                    " , entity_type " & _
                    " , process_desc " & _
                " FROM " & _
                    " wf_processes " & _
                " WHERE " & _
                    " active_flag='Y' " & _
                    " AND wf_process_id <> " & context("ProcessId") &
                " ORDER BY " & _
                    " display_seq " & _
                    " , entity_type " & _
                    " , process_code "


        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daGroup As New OracleDataAdapter(cmd)
        Dim dtGroup As New DataTable()

        Try
            con.Open()
            daGroup.Fill(dtGroup)
            For Each dtRow As DataRow In dtGroup.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("process_code").ToString()
                itemData.Value = dtRow("wf_process_id").ToString()
                itemData.Attributes("entity_type") = dtRow("entity_type").ToString()
                itemData.Attributes("process_desc") = dtRow("process_desc").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtGroup.Dispose()
            daGroup.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetNextTask(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " & _
                    "  wt.wf_task_id " & _
                    " , wp.wf_process_id " & _
                    " , wp.entity_type " & _
                    " , wt.task_code " & _
                    " , wt.task_desc " & _
                    " , wp.process_code " & _
                " FROM " & _
                    " wf_tasks           wt " & _
                    " JOIN wf_processes  wp ON ( wp.wf_process_id = wt.wf_process_id ) " & _
                " WHERE " & _
                    " wt.active_flag     = 'Y' " & _
                    " AND wp.active_flag = 'Y' " & _
                    " AND wp.wf_process_id = " & context("ProcessId") &
                " ORDER BY " & _
                    " wp.display_seq " & _
                    " , wp.entity_type " & _
                    " , wp.process_code " & _
                    " , wt.display_seq " & _
                    " , wt.task_code "

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daGroup As New OracleDataAdapter(cmd)
        Dim dtGroup As New DataTable()

        Try
            con.Open()
            daGroup.Fill(dtGroup)
            For Each dtRow As DataRow In dtGroup.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("task_code").ToString()
                itemData.Value = dtRow("wf_task_id").ToString()
                itemData.Attributes("task_desc") = dtRow("task_desc").ToString()
                itemData.Attributes("process_code") = dtRow("process_code").ToString()
                itemData.Attributes("entity_type") = dtRow("entity_type").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtGroup.Dispose()
            daGroup.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ResponseSave(ByVal mode As String, ByVal Description As String, ByVal NextTaskId As String, ByVal NextProcessId As String, ByVal FollowUpDays As String, ByVal activeflag As String, ByVal notes As String, ByVal responseId As String, ByVal TaskId As String, ByVal display_description As String, ByVal rntbResSeq As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_Response As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            con.Open()
            query = "   DECLARE " & _
                   "       l_err_point	NUMBER := 0 ; " & _
                   "       l_err_code  NUMBER ;    " & _
                   "   BEGIN " & _
                   "       IF :P_MODE = 'INSERT' THEN " & _
                   "           l_err_point := 1 ; " & _
                   "           INSERT INTO " & _
                   "               wf_responses   ( " & _
                   "                      response_desc " & _
                   " 	                , followup_days " & _
                   " 	                , wf_task_id " & _
                   " 	                , followup_wf_process_id " & _
                   " 	                , followup_wf_task_id " & _
                   "                    , active_flag " & _
                   "                    , display_description " & _
                   "                    , display_seq " & _
                   "                    , notes  " & _
                   "                              ) " & _
                   "               VALUES  ( " & _
                   " 	                      :P_RESPONSE_DESC " & _
                   " 	                    , :P_FOLLOWUP_DAYS " & _
                   " 	                    , :P_WF_TASK_ID " & _
                   "                        , :P_FOLLOWUP_WF_PROCESS_ID " & _
                   " 	                    , :P_FOLLOWUP_WF_TASK_ID " & _
                   "                        , :P_ACTIVE_FLAG " & _
                   "                        , :P_DISPLAY_DESCRIPTION " & _
                   "                        , :P_DISPLAY_SEQ " & _
                   " 	                    , :P_NOTES " & _
                   "                       ) " & _
                   "           RETURNING " & _
                   " 	            wf_resp_id " & _
                   "           INTO " & _
                   "               :P_WF_RESP_ID  ; " & _
                   "       ELSIF :P_MODE = 'UPDATE' THEN " & _
                   "           l_err_point := 2 ; " & _
                   "           UPDATE  " & _
                   "               wf_responses  " & _
                   "           SET  " & _
                   " 	            response_desc	        = :P_RESPONSE_DESC  " & _
                   "               , followup_days	        = :P_FOLLOWUP_DAYS  " & _
                   "               , wf_task_id		        = :P_WF_TASK_ID " & _
                   "               , followup_wf_process_id = :P_FOLLOWUP_WF_PROCESS_ID " & _
                   "               , followup_wf_task_id    = :P_FOLLOWUP_WF_TASK_ID " & _
                   "               , active_flag            = :P_ACTIVE_FLAG " & _
                   "               , display_description    = :P_DISPLAY_DESCRIPTION  " & _
                   "               , display_seq            = :P_DISPLAY_SEQ " & _
                   "               , notes                  = :P_NOTES " & _
                   "           WHERE " & _
                   "               wf_resp_id  = :P_WF_RESP_ID   ; " & _
                   "       ELSIF :P_MODE = 'DELETE' THEN " & _
                   "           l_err_point := 3 ; " & _
                   "           DELETE FROM wf_responses WHERE wf_resp_id  = :P_WF_RESP_ID  ; " & _
                   "       END IF ; " & _
                   "       :P_MESSAGE := 'SUCCESS' ; " & _
                   "   EXCEPTION " & _
                   "       WHEN OTHERS THEN " & _
                   "           l_err_code := SQLCODE ; " & _
                   "           IF l_err_code = -2292 THEN " & _
                   "               :P_MESSAGE := 'REF_EXISTS';  " & _
                   "           ELSIF l_err_code = -1 THEN      " & _
                   "               :P_MESSAGE := 'DUPLICATE_RESPONSE';  " & _
                   "           ELSE " & _
                   " 	        :P_MESSAGE := 'ERROR' || l_err_point || ' IN MANAGE WF_RESPONSES - ' || SQLERRM ; " & _
                   "           END IF ; " & _
                   " 	        ROLLBACK ; " & _
                   "   END; "


            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_Response = New OracleParameter("P_WF_RESP_ID", OracleType.Number, 10)
            l_Response.Direction = ParameterDirection.InputOutput

            If responseId = "" Then
                l_Response.Value = DBNull.Value
            Else
                l_Response.Value = responseId
            End If
            cmd.Parameters.Add(l_Response)
            cmd.Parameters.Add("P_RESPONSE_DESC", OracleType.VarChar, 60).Value = IIf(Description <> "", Description, DBNull.Value)
            cmd.Parameters.Add("P_FOLLOWUP_DAYS", OracleType.Number, 3).Value = IIf(FollowUpDays <> "", FollowUpDays, DBNull.Value)
            cmd.Parameters.Add("P_NOTES", OracleType.Clob).Value = IIf(notes <> "", notes, DBNull.Value)
            cmd.Parameters.Add("P_WF_TASK_ID", OracleType.Number, 10).Value = IIf(TaskId <> "", TaskId, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_FOLLOWUP_WF_PROCESS_ID", OracleType.Number, 10).Value = IIf(NextProcessId <> "", NextProcessId, DBNull.Value)
            cmd.Parameters.Add("P_FOLLOWUP_WF_TASK_ID", OracleType.Number, 10).Value = IIf(NextTaskId <> "", NextTaskId, DBNull.Value)
            cmd.Parameters.Add("P_ACTIVE_FLAG", OracleType.VarChar, 1).Value = IIf(activeflag <> "", activeflag, DBNull.Value)
            cmd.Parameters.Add("P_DISPLAY_DESCRIPTION", OracleType.VarChar, 20).Value = IIf(display_description <> "", display_description, DBNull.Value)
            cmd.Parameters.Add("P_DISPLAY_SEQ", OracleType.Number, 5).Value = IIf(rntbResSeq <> "", rntbResSeq, DBNull.Value)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If mode <> "DELETE" Then
                    result = result + "|" + l_Response.Value.ToString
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

    '' Nandhini - Added a Dependent 

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetProcTaskDependencies(ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression), ByVal processId As String, ByVal taskId As String) As System.Collections.Generic.IList(Of DependencyList)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daDependency As New OracleDataAdapter
        Dim dsDependency As New DataSet
        Dim l_Dependency As New DependencyList
        Dim DependencyList As New System.Collections.Generic.List(Of DependencyList)
        Dim l_connstr As New ConnString
        Dim l_filterExpression As String = ""
        Dim filterExp As String
        Dim query As String = String.Empty
        Dim whereCondition As String = ""

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Dependency = New DependencyList
            l_Dependency.ErrMsg = "Session Expired"
            DependencyList.Add(l_Dependency)
            Return DependencyList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " q.sort_order ", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp
            End If
        Next

        If processId <> "" Then
            whereCondition = " wc.wf_process_id = " & processId
        End If

        If taskId <> "" Then
            whereCondition = " wc.wf_task_id = " & taskId
        End If

        Try
            con.Open()
            query = " SELECT   " & _
                    "       q.* " & _
                    "       , ROW_NUMBER() OVER ( " & sortExpression & " )  " & _
                    " FROM ( " & _
                            " SELECT " & _
                                " wc.wf_cond_id " & _
                                " , wp_cond.entity_type" & _
                                " , wc.wf_process_id " & _
                                " , wt.wf_task_id " & _
                                " , ps_cond.payroll_state_id                       " & _
                                " , wc.entity_type 		         dependency_type   " & _
                                " , wc.condition                 dependency_cond   " & _
                                " , DECODE(wp_cond.process_code, NULL, DECODE(wt_cond.task_code, NULL, DECODE(ps_cond.payroll_state_id,  " & _
                                "           NULL, adm_serv.adm_serv_code , ps_cond.state_code), wt_cond.task_code), wp_cond.process_code ) condition_code" & _
                                " , DECODE(wc.entity_type,'PROCESS',1,'TASK',2,3)    sort_order " & _
                                " , COUNT(ps_cond.payroll_state_id) OVER () state_count " & _
                                " , adm_serv.adm_serv_id " & _
                                " , COUNT(adm_serv.adm_serv_id) OVER () service_count " & _
                            " FROM " & _
                                " wf_conditions                   wc " & _
                                " LEFT JOIN wf_processes          wp          ON ( wp.wf_process_id = wc.wf_process_id ) " & _
                                " LEFT JOIN wf_tasks              wt          ON ( wt.wf_task_id = wc.wf_task_id ) " & _
                                " LEFT JOIN wf_tasks              wt_cond     ON ( wt_cond.wf_task_id = wc.cond_wf_task_id ) " & _
                                " LEFT JOIN wf_processes          wp_cond     ON ( wp_cond.wf_process_id = wc.cond_wf_process_id ) " & _
                                " LEFT JOIN payroll_states        ps_cond     ON ( ps_cond.payroll_state_id = wc.cond_payroll_state_id ) " & _
                                " LEFT JOIN admin_services        adm_serv    ON ( adm_serv.adm_serv_id = wc.cond_adm_serv_id)  " & _
                            " WHERE " & _
                                    whereCondition & _
                         " ) q " & _
                    " WHERE " & _
                         "   1 = 1 " & l_filterExpression.ToUpper


            cmd = New OracleCommand(query, con)
            daDependency.SelectCommand = cmd
            daDependency.Fill(dsDependency)

            For Each dr As DataRow In dsDependency.Tables(0).Rows
                l_Dependency = New DependencyList
                l_Dependency.wf_cond_id = dr("wf_cond_id").ToString
                l_Dependency.wf_process_id = dr("wf_process_id").ToString
                l_Dependency.wf_task_id = dr("wf_task_id").ToString
                l_Dependency.dependency_type = dr("dependency_type").ToString
                l_Dependency.entity_type = dr("entity_type").ToString
                l_Dependency.condition_code = dr("condition_code").ToString
                l_Dependency.dependency_cond = dr("dependency_cond").ToString
                l_Dependency.state_count = dr("state_count").ToString
                l_Dependency.service_count = dr("service_count").ToString
                l_Dependency.ErrMsg = "SUCCESS"
                DependencyList.Add(l_Dependency)
            Next
        Catch ex As Exception
            l_Dependency = New DependencyList
            l_Dependency.ErrMsg = ex.Message.Replace("""", "'")
            DependencyList.Add(l_Dependency)
        Finally
            dsDependency.Clear()
            daDependency.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return DependencyList
    End Function

    Public Class DependencyList
        Private _wf_cond_id As String
        Private _wf_process_id As String
        Private _wf_task_id As String
        Private _dependency_type As String
        Private _entity_type As String
        Private _condition_code As String
        Private _dependency_cond As String
        Private _state_count As String
        Private _service_count As String
        Private _ErrMsg As String

        Public Property wf_cond_id() As String
            Get
                Return Me._wf_cond_id
            End Get
            Set(ByVal value As String)
                If Me._wf_cond_id <> value Then
                    Me._wf_cond_id = value
                End If
            End Set
        End Property

        Public Property wf_process_id() As String
            Get
                Return Me._wf_process_id
            End Get
            Set(ByVal value As String)
                If Me._wf_process_id <> value Then
                    Me._wf_process_id = value
                End If
            End Set
        End Property

        Public Property state_count() As String
            Get
                Return Me._state_count
            End Get
            Set(ByVal value As String)
                If Me._state_count <> value Then
                    Me._state_count = value
                End If
            End Set
        End Property

        Public Property wf_task_id() As String
            Get
                Return Me._wf_task_id
            End Get
            Set(ByVal value As String)
                If Me._wf_task_id <> value Then
                    Me._wf_task_id = value
                End If
            End Set
        End Property

        Public Property dependency_type() As String
            Get
                Return Me._dependency_type
            End Get
            Set(ByVal value As String)
                If Me._dependency_type <> value Then
                    Me._dependency_type = value
                End If
            End Set
        End Property

        Public Property entity_type() As String
            Get
                Return Me._entity_type
            End Get
            Set(ByVal value As String)
                If Me._entity_type <> value Then
                    Me._entity_type = value
                End If
            End Set
        End Property

        Public Property condition_code() As String
            Get
                Return Me._condition_code
            End Get
            Set(ByVal value As String)
                If Me._condition_code <> value Then
                    Me._condition_code = value
                End If
            End Set
        End Property

        Public Property dependency_cond() As String
            Get
                Return Me._dependency_cond
            End Get
            Set(ByVal value As String)
                If Me._dependency_cond <> value Then
                    Me._dependency_cond = value
                End If
            End Set
        End Property

        Public Property service_count() As String
            Get
                Return Me._service_count
            End Get
            Set(ByVal value As String)
                If Me._service_count <> value Then
                    Me._service_count = value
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

    '' Condition Process

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCondProcess(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_where As String = ""
        Dim l_whereStr As String = ""
        Dim l_entityType As String = context("entity_type").ToString

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray
            Return comboData
        End If

        If context("hfDepTask").ToString <> "" Then
            l_where = " OR ( NOT EXISTS ( SELECT 1 FROM wf_conditions wc WHERE wc.cond_wf_process_id = wp.wf_process_id AND wc.wf_task_id = " & context("hfDepTask") & ") )"
        End If

        If l_entityType = "PROV_FACILITY" Then
            l_whereStr = " AND entity_type IN ('SCHOOL', 'FACILITY', 'PROVIDER', 'PROV_FACILITY') "
        ElseIf l_entityType = "TRAINER_FACILITY" Then
            l_whereStr = " AND entity_type IN ('SCHOOL', 'FACILITY', 'TRAINER', 'TRAINER_FACILITY') "
        ElseIf l_entityType = "PROVIDER" Then
            l_whereStr = " AND entity_type IN ('SCHOOL', 'PROVIDER' ) "
        ElseIf l_entityType = "TRAINER" Then
            l_whereStr = " AND entity_type IN ('SCHOOL', 'TRAINER' ) "
        ElseIf l_entityType = "FACILITY" Then
            l_whereStr = " AND entity_type IN ('SCHOOL', 'FACILITY' ) "
        ElseIf l_entityType = "CARRIER_SCHOOL" Then
            l_whereStr = " AND entity_type IN ('SCHOOL', 'CARRIER_SCHOOL' ) "
        ElseIf l_entityType = "SCHOOL" Then
            l_whereStr = " AND entity_type IN ('SCHOOL')"
        End If

        If context("hfDepProcess").ToString <> "" Or context("hfDepTask").ToString <> "" Then
            query = " SELECT " &
                            " wf_process_id " &
                            " , entity_type " &
                            " , process_code " &
                            " , process_desc " &
                    " FROM " &
                            " wf_processes wp " &
                    " WHERE " &
                            " active_flag = 'Y' " &
                            " AND wf_process_id <> " & context("hfDepProcess") &
                            " AND ( " & _
                                    " ( " &
                                        " NOT EXISTS ( SELECT 1 FROM wf_conditions wc WHERE wc.cond_wf_process_id = wp.wf_process_id AND wc.wf_process_id = " & context("hfDepProcess") & " ) " & _
                                    " ) " & _
                                    l_where &
                                " ) " & _
                            l_whereStr & _
                            " AND ( " &
                            "       process_code LIKE '%" & context("matchStr") & "%'" &
                            "   OR  " &
                            "       process_desc LIKE '%" & context("matchStr") & "%'" &
                            " ) " &
                    " ORDER BY " &
                            " display_seq " &
                            " , entity_type " &
                            " , process_code "

            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim da As New OracleDataAdapter(cmd)
            Dim dt As New DataTable()

            Try
                con.Open()
                da.Fill(dt)
                For Each drRow As DataRow In dt.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = drRow("process_code").ToString
                    itemData.Value = drRow("wf_process_id").ToString
                    itemData.Attributes("process_desc") = drRow("process_desc").ToString
                    itemData.Attributes("entity_type") = drRow("entity_type").ToString
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dt.Dispose()
                da.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    '' Condition Task

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCondTask(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_Where As String = ""
        Dim l_whereStr As String = ""

        Dim l_entityType As String = context("entity_type").ToString

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray
            Return comboData
        End If

        If context("hfDepProcess").ToString <> "" And context("hfDepTask").ToString = "" Then
            l_Where = " AND wp.wf_process_id <> " & context("hfDepProcess") & _
                        " AND NOT EXISTS (SELECT 1 FROM wf_conditions wc WHERE wc.cond_wf_task_id = wt.wf_task_id AND wc.wf_process_id = " & context("hfDepProcess") & ") "
        End If

        If context("hfDepTask").ToString <> "" And context("hfDepProcess").ToString <> "" Then
            l_Where = " AND wt.wf_task_id <> " & context("hfDepTask") & _
                        " AND NOT EXISTS (SELECT 1 FROM wf_conditions wc WHERE wc.cond_wf_task_id = wt.wf_task_id AND wc.wf_task_id = " & context("hfDepTask") & ") "
        End If

        If l_entityType = "PROV_FACILITY" Then
            l_whereStr = " AND wp.entity_type IN ('SCHOOL', 'FACILITY', 'PROVIDER', 'PROV_FACILITY') "
        ElseIf l_entityType = "TRAINER_FACILITY" Then
            l_whereStr = " AND wp.entity_type IN ('SCHOOL', 'FACILITY', 'TRAINER', 'TRAINER_FACILITY') "
        ElseIf l_entityType = "PROVIDER" Then
            l_whereStr = " AND wp.entity_type IN ('SCHOOL', 'PROVIDER' ) "
        ElseIf l_entityType = "TRAINER" Then
            l_whereStr = " AND wp.entity_type IN ('SCHOOL', 'TRAINER' ) "
        ElseIf l_entityType = "FACILITY" Then
            l_whereStr = " AND wp.entity_type IN ('SCHOOL', 'FACILITY' ) "
        ElseIf l_entityType = "CARRIER_SCHOOL" Then
            l_whereStr = " AND wp.entity_type IN ('SCHOOL', 'CARRIER_SCHOOL' ) "
        ElseIf l_entityType = "SCHOOL" Then
            l_whereStr = " AND wp.entity_type IN ('SCHOOL')"
        End If

        query = " SELECT " &
                        " wp.wf_process_id   cond_process_id " &
                        " , wt.wf_task_id    cond_task_id " &
                        " , wt.task_code " &
                        " , wt.task_desc " &
                        " , wp.process_code " &
                        " , wp.entity_type " &
                " FROM " &
                        "  wf_tasks              wt " &
                        "  JOIN wf_processes     wp   ON  ( wp.wf_process_id = wt.wf_process_id ) " &
                " WHERE " &
                        " wt.active_flag = 'Y' " &
                        " AND wp.active_flag = 'Y' " &
                        l_Where &
                        l_whereStr & _
                        " AND ( " &
                        "       wt.task_code LIKE '%" & context("matchStr") & "%'" &
                        "   OR  " &
                        "       wt.task_desc LIKE '%" & context("matchStr") & "%'" &
                        " ) " &
        " ORDER BY " &
                        " wp.display_seq, wp.entity_type, wp.process_code, wt.display_seq, wt.task_code "


        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)
            For Each drRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = drRow("task_code").ToString
                itemData.Value = drRow("cond_task_id").ToString
                itemData.Attributes("cond_process_id") = drRow("cond_process_id").ToString
                itemData.Attributes("task_desc") = drRow("task_desc").ToString
                itemData.Attributes("process_code") = drRow("process_code").ToString
                itemData.Attributes("entity_type") = drRow("entity_type").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    '' Condition State

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCondState(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim l_Where As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            EnterKeyCond = String.Format("AND ps.state_code LIKE '{0}%'", context("matchStr").ToString.ToUpper)
        End If

        If context("hfDepProcess").ToString <> "" Then
            l_Where = " wc.wf_process_id = " & context("hfDepProcess")
        End If

        If context("hfDepTask").ToString <> "" Then
            l_Where = " wc.wf_task_id = " & context("hfDepTask")
        End If


        query = " SELECT " &
                        " ps.payroll_state_id " &
                        " , ps.state_code " &
                        " , ps.state_name " &
                "  FROM " &
                        " payroll_states ps " &
                " WHERE " &
                        " ( " &
                            " NOT EXISTS ( SELECT 1 FROM wf_conditions wc WHERE wc.cond_payroll_state_id = ps.payroll_state_id AND " & l_Where & " ) " &
                        " ) " &
                            EnterKeyCond &
                " ORDER BY ps.state_code "

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daStateCode As New OracleDataAdapter(cmd)
            Dim dtStateCode As New DataTable()

            Try
                con.Open()
                daStateCode.Fill(dtStateCode)
                For Each dtRow As DataRow In dtStateCode.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("state_code").ToString()
                    itemData.Value = dtRow("payroll_state_id").ToString()
                    itemData.Attributes("state_name") = dtRow("state_name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStateCode.Dispose()
                daStateCode.Dispose()
                cmd.Dispose()
                con.Close()
            End Try

            Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function DependencySave(ByVal CondId As String, ByVal ProcessId As String, ByVal TaskId As String, ByVal Type As String, ByVal Condition As String, ByVal CondProcessId As String, ByVal CondTaskId As String, ByVal CondStateId As String, ByVal CondServiceId As String, ByVal Mode As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim result As String = "SUCCESS"
        Dim message, P_CondId As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " DECLARE " &
                         " l_err_point	NUMBER := 0 ; " &
                         " l_err_code  NUMBER ;    " & _
                    " BEGIN " &
                            " IF :P_MODE = 'INSERT' THEN " &
                            " l_err_point := 1 ; " &
                                    " INSERT INTO " &
                                            " wf_conditions( " &
                                                    " entity_type " &
                                                    " , condition " &
                                                    " , wf_task_id " &
                                                    " , wf_process_id " &
                                                    " , cond_wf_task_id " &
                                                    " , cond_wf_process_id " &
                                                    " , cond_payroll_state_id " &
                                                    " , cond_adm_serv_id " &
                                            " ) " &
                                            " VALUES( " &
                                                    " :P_ENTITY_TYPE " &
                                                    " , :P_CONDITION " &
                                                    " , :P_WF_TASK_ID " &
                                                    " , :P_WF_PROCESS_ID " &
                                                    " , :P_COND_WF_TASK_ID " &
                                                    " , :P_COND_WF_PROCESS_ID " &
                                                    " , :P_COND_PAYROLL_STATE_ID " &
                                                    " , :P_COND_ADM_SERV_ID " &
                                            " ) " &
                                            " RETURNING " &
                                                    " wf_cond_id " &
                                            " INTO " &
                                                    " :P_WF_COND_ID ; " &
                            " ELSIF :P_MODE = 'DELETE' THEN " &
                                " l_err_point := 3 ; " &
                                " DELETE FROM wf_conditions WHERE wf_cond_id = :P_WF_COND_ID ; " &
                            " END IF ; " &
                            " :P_MESSAGE := 'SUCCESS' ; " &
                    " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                        "   l_err_code := SQLCODE ; " & _
                        "   IF l_err_code = -1 THEN      " & _
                        "       :P_MESSAGE := 'DUPLICATE_DEPENDENCY';  " & _
                        "   ELSE " & _
                        "       :P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE WF_CONDITIONS - ' || SQLERRM ; " &
                        "   END IF; " & _
                        " ROLLBACK ; " &
                    " END ; "


            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_WF_PROCESS_ID", OracleType.Number, 10).Value = IIf(ProcessId <> "", ProcessId, DBNull.Value)
            cmd.Parameters.Add("P_WF_TASK_ID", OracleType.Number, 10).Value = IIf(TaskId <> "", TaskId, DBNull.Value)
            cmd.Parameters.Add("P_ENTITY_TYPE", OracleType.VarChar, 10).Value = IIf(Type <> "", Type, DBNull.Value)
            cmd.Parameters.Add("P_CONDITION", OracleType.VarChar, 10).Value = IIf(Condition <> "", Condition, DBNull.Value)
            cmd.Parameters.Add("P_COND_WF_PROCESS_ID", OracleType.Number, 10).Value = IIf(CondProcessId <> "", CondProcessId, DBNull.Value)
            cmd.Parameters.Add("P_COND_WF_TASK_ID", OracleType.Number, 10).Value = IIf(CondTaskId <> "", CondTaskId, DBNull.Value)
            cmd.Parameters.Add("P_COND_PAYROLL_STATE_ID", OracleType.Number, 10).Value = IIf(CondStateId <> "", CondStateId, DBNull.Value)
            cmd.Parameters.Add("P_COND_ADM_SERV_ID", OracleType.Number, 10).Value = IIf(CondServiceId <> "", CondServiceId, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode

            P_CondId = New OracleParameter("P_WF_COND_ID", OracleType.Number, 10)
            P_CondId.Direction = Data.ParameterDirection.InputOutput
            If CondId = "" Then
                P_CondId.Value = DBNull.Value
            Else
                P_CondId.Value = CondId
            End If
            cmd.Parameters.Add(P_CondId)
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            If message.Value.ToString <> "SUCCESS" Then
                result = "ERROR|" + message.Value.ToString
            Else
                result = result + "|" + P_CondId.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCondService(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim l_Where As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            EnterKeyCond = String.Format("AND adm_serv_code LIKE '{0}%'", context("matchStr").ToString.ToUpper)
        End If

        If context("hfDepProcess").ToString <> "" Then
            l_Where = " wc.wf_process_id = " & context("hfDepProcess")
        End If

        If context("hfDepTask").ToString <> "" Then
            l_Where = " wc.wf_task_id = " & context("hfDepTask")
        End If

        query = " SELECT " &
                        "  adm.adm_serv_id " &
                        " ,adm.adm_serv_code " &
                        " ,adm. description " &
                "  FROM " &
                        " admin_services adm " &
                " WHERE " &
                        " show_in_onb_rule_flag = 'Y' " &
                        " AND " &
                        "   ( " &
                                " NOT EXISTS ( SELECT 1 FROM wf_conditions wc WHERE wc.cond_adm_serv_id = adm.adm_serv_id AND " & l_Where & " ) " &
                        "   ) " &
                          EnterKeyCond &
                " ORDER BY adm_serv_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)
            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("adm_serv_code").ToString()
                itemData.Value = dtRow("adm_serv_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class