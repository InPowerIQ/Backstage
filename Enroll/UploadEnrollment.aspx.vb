'' ============================================================================================
''
'' Purpose : Online Enrollment - To validate raw data file
''
'' Who                                When                 What
'' -------------------------         -----------           -------------------------------------
'' 
'' Priyadharshini P, Santhosh S      13-Apr-2022          Initial
''
'' Priyadharshini P                  22-Feb-2023          Added ruAttachAdhocFiles to validate Adhoc file
'' ==============================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Data.OleDb
Imports System.IO
Imports System.Web.Services
Imports System.Collections.Generic
Imports ClosedXML.Excel
Partial Class Enroll_UploadEnrollment
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim strPath As String
    Dim l_errMsg As OracleParameter
    Dim l_conn_str As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        rbImportEnroll.Enabled = False
        ruAttachEnrollmentFiles.Enabled = False
        ruAttachAdhocFiles.Enabled = False
        Dim rcbGroup As RadComboBox = TryCast(ucGroupGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        TryCast(ucGroupGrid.FindControl("hfCorporate"), HiddenField).Value = "Y"
        con.ConnectionString = l_conn_str.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
    End Sub
    Protected Sub rbImportEnroll_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbImportEnroll.Click
        strPath = Session("blob_dir")
        Dim enrollmentResult As String = ""
        Dim status As String = ""
        Dim rcbGroup As RadComboBox = TryCast(ucGroupGrid.FindControl("rcbGroup"), RadComboBox)
        If ruAttachEnrollmentFiles.UploadedFiles.Count > 0 Then
            enrollmentResult = filesAttachment(ruAttachEnrollmentFiles)
        ElseIf ruAttachAdhocFiles.UploadedFiles.Count > 0 Then
            enrollmentResult = filesAttachment(ruAttachAdhocFiles)
        End If
        lblInformation.Text = ""
        If enrollmentResult.Split("|")(0) = "SUCCESS" Then
            Dim value As String = enrollmentResult.Split("|")(1).ToString
            Dim query = " SELECT " &
                            " status " &
                    " FROM " &
                            " enroll_requests " &
                    " WHERE " &
                            " enr_req_id = " & value
            Try
                con.Open()
                cmd = New OracleCommand(query, con)
                status = cmd.ExecuteScalar()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Finally
                con.Close()
                cmd.Dispose()
            End Try

            If status = "ERROR" Then
                RadAjaxManager.GetCurrent(Me).Alert("Request created With Errors.\nRequest ID - " & value & "\nPlease see the Error Details in Work Queue tab.")
            Else
                RadAjaxManager.GetCurrent(Me).Alert("Request created Successfully.\nRequest ID - " & value & "\nPlease see the Uploaded Details in Work Queue tab.")
            End If
            rcbGroup.Text = ""
            rcbGroup.ClearSelection()
            rtbGrpName.Text = ""
            rbImportEnroll.Enabled = False
            ruAttachEnrollmentFiles.Enabled = False
            ruAttachAdhocFiles.Enabled = False
        ElseIf enrollmentResult = "NO_MATCH" Then
            RadAjaxManager.GetCurrent(Me).Alert("Worksheet name should be Employees, Plans and Dependents.")
            rcbGroup.Text = ""
            rcbGroup.ClearSelection()
            rtbGrpName.Text = ""
            rbImportEnroll.Enabled = False
            ruAttachEnrollmentFiles.Enabled = False
            ruAttachAdhocFiles.Enabled = False
        ElseIf enrollmentResult = "NULL" Then
            lblInformation.Text = "First Column of Employees, Plans and Dependents Excel sheet cannot be empty."
        ElseIf enrollmentResult = "FAILURE" Then
            lblInformation.Text = "Problem in getting Blob Directory Location. Please Contact Administrator."
        Else
            lblInformation.Text = "Problem in creating Request. Please contact Administrator."
        End If
    End Sub
    Function filesAttachment(ByVal AttachedFiles As RadAsyncUpload) As String
        Dim uploadResult As String = ""
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand

        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        If strPath <> "ERROR" Then
            Try
                Dim employeesFilename As String = ""
                Dim plansFilename As String = ""
                Dim dependentsFilename As String = ""
                Dim excelFileName As String = ""
                excelFileName = importEnrollmentFiles(AttachedFiles)
                Dim Enr_req_id As New OracleParameter
                Dim filename() As String = excelFileName.Split(".")
                Dim fileExtension As String = filename(filename.Length - 1).ToString.ToUpper
                Dim conStr As String = ""
                Dim strEnrollmentFilePath As String = strPath & excelFileName
                Dim SheetName = ""
                Try
                    Select Case fileExtension
                        Case "XLS"
                            conStr = "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" & strEnrollmentFilePath & ";  Extended Properties='Excel 8.0;HDR={1}'"
                            Exit Select
                        Case "XLSX"
                            conStr = "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" & strEnrollmentFilePath & "; Extended Properties='Excel 12.0 Xml;HDR={1};IMEX=1'"
                            Exit Select
                    End Select
                    Dim connection As New OleDbConnection(conStr)
                    connection.Open()
                    Dim dtSheets As DataTable = connection.GetOleDbSchemaTable(OleDbSchemaGuid.Tables, Nothing)
                    Dim listSheet As New List(Of String)
                    Dim drSheet As DataRow
                    For Each drSheet In dtSheets.Rows
                        listSheet.Add(drSheet("TABLE_NAME").ToString())
                    Next
                    For Each sheet As String In listSheet
                        SheetName = sheet.ToString.ToUpper()
                        If ruAttachEnrollmentFiles.UploadedFiles.Count > 0 Then
                            uploadResult = SeperateEnrollmentFile(conStr, SheetName)
                            If uploadResult <> "" And uploadResult <> "NULL" Then
                                If SheetName = "EMPLOYEES$" Then
                                    employeesFilename = uploadResult
                                ElseIf SheetName = "PLANS$" Then
                                    plansFilename = uploadResult
                                ElseIf SheetName = "DEPENDENTS$" Then
                                    dependentsFilename = uploadResult
                                End If
                            End If
                        ElseIf ruAttachAdhocFiles.UploadedFiles.Count > 0 Then
                            uploadResult = SeperateEnrollmentFile(conStr, SheetName)
                        End If
                    Next
                    connection.Close()
                Catch ex As Exception
                    lblInformation.Text = "Problem in getting Directory Location. Please Contact Administrator."
                End Try

                If employeesFilename <> "" And plansFilename <> "" And dependentsFilename <> "" And excelFileName <> "" Then
                    con.Open()
                    cmd = New OracleCommand("ONLINE_ENROLL_PKG.ENROLL_CREATE_REQ", con)
                    cmd.CommandType = Data.CommandType.StoredProcedure
                    cmd.Parameters.Add("P_EMPLOYMENT_FILE_NAME", OracleType.VarChar, 225).Value = employeesFilename
                    cmd.Parameters.Add("P_PLANS_FILE_NAME", OracleType.VarChar, 225).Value = plansFilename
                    cmd.Parameters.Add("P_DEPENDENTS_FILE_NAME", OracleType.VarChar, 225).Value = dependentsFilename
                    cmd.Parameters.Add("P_EXCEL_FILE_NAME", OracleType.VarChar, 225).Value = excelFileName
                    cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = hfGrpID.Value
                    cmd.Parameters.Add("P_ENROLL_TYPE", OracleType.VarChar, 10).Value = "ONLINE"
                    Enr_req_id = New OracleParameter("P_ENR_REQ_ID", OracleType.Number, 10)
                    Enr_req_id.Direction = ParameterDirection.InputOutput
                    l_errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                    l_errMsg.Direction = ParameterDirection.Output
                    cmd.Parameters.Add(Enr_req_id)
                    cmd.Parameters.Add(l_errMsg)
                    cmd.ExecuteNonQuery()
                    cmd.Dispose()
                    con.Close()
                    l_errMsg.Value = l_errMsg.Value.ToString().Trim()
                    Enr_req_id.Value = Enr_req_id.Value.ToString().Trim()
                    If l_errMsg.Value = "SUCCESS" Then
                        uploadResult = "SUCCESS|" + Enr_req_id.Value.ToString
                    Else
                        uploadResult = l_errMsg.Value.ToString
                    End If
                ElseIf uploadResult <> "" Then
                    con.Open()
                    cmd = New OracleCommand("ONLINE_ENROLL_PKG.ENROLL_CREATE_REQ", con)
                    cmd.CommandType = Data.CommandType.StoredProcedure
                    cmd.Parameters.Add("P_EXCEL_FILE_NAME", OracleType.VarChar, 225).Value = excelFileName
                    cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = hfGrpID.Value
                    cmd.Parameters.Add("P_ENROLL_TYPE", OracleType.VarChar, 10).Value = "EE_NAV"
                    cmd.Parameters.Add("P_NAVIGATOR_FILE_NAME", OracleType.VarChar, 225).Value = uploadResult
                    Enr_req_id = New OracleParameter("P_ENR_REQ_ID", OracleType.Number, 10)
                    Enr_req_id.Direction = ParameterDirection.InputOutput
                    l_errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                    l_errMsg.Direction = ParameterDirection.Output
                    cmd.Parameters.Add(Enr_req_id)
                    cmd.Parameters.Add(l_errMsg)
                    cmd.ExecuteNonQuery()
                    cmd.Dispose()
                    con.Close()
                    l_errMsg.Value = l_errMsg.Value.ToString().Trim()
                    Enr_req_id.Value = Enr_req_id.Value.ToString().Trim()
                    If l_errMsg.Value = "SUCCESS" Then
                        uploadResult = "SUCCESS|" + Enr_req_id.Value.ToString
                    Else
                        uploadResult = l_errMsg.Value.ToString
                    End If
                ElseIf uploadResult <> "NULL" Then
                    uploadResult = "NO_MATCH"
                End If
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        Else
            lblInformation.Text = "Problem in getting Blob Directory Location. Please Contact Administrator."
        End If
        Return uploadResult
    End Function
    Function importEnrollmentFiles(ByVal uploadedEnrollmentFiles As RadAsyncUpload) As String
        Dim fName As String = uploadedEnrollmentFiles.UploadedFiles.Item(0).FileName
        Dim filname() As String = fName.Split("\")
        Dim file_name As String = filname(filname.Length - 1)
        Dim filename() As String = file_name.Split(".")
        file_name = "ONLINEENROLLMENT_" + Format(DateTime.Now, "HHmmssffff") + "." + filename(filename.Length - 1).ToString().ToUpper()
        Dim uploadAttachedFile As UploadedFile = uploadedEnrollmentFiles.UploadedFiles.Item(0)
        Dim strEnrollmentFilePath As String = strPath + file_name
        uploadAttachedFile.SaveAs(strEnrollmentFilePath)
        Return file_name
    End Function
    Function SeperateEnrollmentFile(ByVal StrConn As String, ByVal SheetName As String) As String
        Dim resultFileName As String = "FAILURE"
        Dim query As String = ""
        Dim EnrollmentSheetName As String = ""
        Dim EmptyColumn As String = "N"
        If SheetName <> "" Then
            EnrollmentSheetName = SheetName
            query = "SELECT * From [" & SheetName & "]"
        End If
        Try
            Dim oda As New OleDbDataAdapter(query, StrConn)
            Using dt As New DataTable
                oda.Fill(dt)
                Dim sb As New StringBuilder()
                If dt.Columns.Count <> 0 Then
                    Dim headerCnt As Integer = 1
                    For Each column As DataColumn In dt.Columns
                        If column.Caption = "F1" Then
                            EmptyColumn = "Y"
                        ElseIf column.Caption <> "F" & headerCnt Then
                            sb.Append(column.ColumnName.Trim + Chr(9))
                            headerCnt = headerCnt + 1
                        Else
                            Exit For
                        End If
                    Next

                    sb.Append(vbCr & vbLf)


                    For Each row As DataRow In dt.Rows

                        Dim rowCnt As Integer = 1
                        For Each column As DataColumn In dt.Columns
                            If column.Caption <> "F" & rowCnt Then
                                sb.Append(row(column).ToString().Trim.ToUpper() + Chr(9))
                                rowCnt = rowCnt + 1
                            Else
                                Exit For
                            End If
                        Next

                        sb.Append(vbCr & vbLf)
                    Next
                End If

                If EmptyColumn <> "Y" Then
                    resultFileName = "OnlineEnrollment_" & Format(DateTime.Now, "HHmmssffff") & "_" & EnrollmentSheetName & ".txt"
                    File.WriteAllText(strPath & resultFileName, sb.ToString)
                Else
                    resultFileName = "NULL"
                End If
            End Using
        Catch ex As Exception

        Finally

        End Try
        Return resultFileName
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function getEmployeeWorkQueue(ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As Generic.List(Of EmployeeWorkQueue)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString
        Dim WorkQueueList As New Generic.List(Of EmployeeWorkQueue)
        Dim l_Work_Queue_list As New EmployeeWorkQueue
        Dim dtWorkQueue As New DataTable
        Dim daWorkQueue As New OracleDataAdapter
        Dim fromRecNo, toRecNo As Integer
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_Work_Queue_list = New EmployeeWorkQueue
            l_Work_Queue_list.err_msg = "Session Expired"
            WorkQueueList.Add(l_Work_Queue_list)
            Return WorkQueueList
        End If

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExplist
            If expression.FieldName = "upload_date" Then
                expression.FieldName = "filter_date"
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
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
        sortExp = " ORDER BY " & If(sortExp = String.Empty, " status_date DESC ", sortExp)
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Dim query As String = " SELECT * FROM ( " &
                                    " SELECT " &
                                        " q.* " &
                                        " , ROW_NUMBER() OVER ( " & sortExp & ") rnum  " &
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                            " SELECT " &
                                                   " g.grp_num " &
                                                   " , g.name " &
                                                   " , TO_CHAR(er.upload_date,'MM-dd-yyyy HH:MI:SS AM')  upload_date " &
                                                   " , TO_CHAR(er.upload_date,'MM-dd-yyyy')  filter_date " &
                                                   " , er.status " &
                                                   " , er.username " &
                                                   " , er.excel_file_name " &
                                                   " , er.enr_req_id " &
                                                   " , ( " &
                                                        " SELECT " &
                                                            " COUNT(*) cnt " &
                                                        " FROM " &
                                                                " enroll_req_errors " &
                                                        " WHERE " &
                                                                " enr_req_id = er.enr_req_id " &
                                                                " And alert_type =  'ERROR' " &
                                                   " ) Error_count " &
                                                   " , g.grp_id " &
                                                   " , er.status_date " &
                                                " FROM " &
                                                    " enroll_requests    er " &
                                                    " JOIN groups        g   ON (er.grp_id = g.grp_id) " &
                                                " WHERE " &
                                                     " er.status NOT IN ('TEMPLATE', 'TEMP_VALIDATE') " &
                                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            daWorkQueue.SelectCommand = cmd
            daWorkQueue.Fill(dtWorkQueue)

            For Each drEmpQueue As DataRow In dtWorkQueue.Rows
                l_Work_Queue_list = New EmployeeWorkQueue
                l_Work_Queue_list.grp_num = drEmpQueue("grp_num").ToString
                l_Work_Queue_list.name = drEmpQueue("name").ToString
                l_Work_Queue_list.upload_date = drEmpQueue("upload_date").ToString
                l_Work_Queue_list.status = drEmpQueue("status").ToString
                l_Work_Queue_list.username = drEmpQueue("username").ToString
                l_Work_Queue_list.excel_file_name = drEmpQueue("excel_file_name").ToString.ToUpper
                l_Work_Queue_list.enr_req_id = drEmpQueue("enr_req_id").ToString
                l_Work_Queue_list.error_count = drEmpQueue("Error_count").ToString
                l_Work_Queue_list.grp_id = drEmpQueue("grp_id").ToString
                l_Work_Queue_list.row_count = drEmpQueue("rows_count").ToString
                l_Work_Queue_list.err_msg = "SUCCESS"
                WorkQueueList.Add(l_Work_Queue_list)
            Next
        Catch ex As Exception
            l_Work_Queue_list = New EmployeeWorkQueue
            l_Work_Queue_list.err_msg = ex.Message.ToString.Replace("""", "'")
            WorkQueueList.Add(l_Work_Queue_list)
        Finally
            daWorkQueue.Dispose()
            dtWorkQueue.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return WorkQueueList
    End Function
    Public Class EmployeeWorkQueue
        Private _grp_num As String
        Private _name As String
        Private _upload_date As String
        Private _status As String
        Private _user_name As String
        Private _excel_file_name As String
        Private _enr_req_id As String
        Private _error_count As String
        Private _grp_id As String
        Private _row_count As String
        Private _err_msg As String
        Public Property grp_num As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property
        Public Property name As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property
        Public Property upload_date As String
            Get
                Return Me._upload_date
            End Get
            Set(ByVal value As String)
                If Me._upload_date <> value Then
                    Me._upload_date = value
                End If
            End Set
        End Property
        Public Property status As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property
        Public Property username As String
            Get
                Return Me._user_name
            End Get
            Set(ByVal value As String)
                If Me._user_name <> value Then
                    Me._user_name = value
                End If
            End Set
        End Property
        Public Property excel_file_name As String
            Get
                Return Me._excel_file_name
            End Get
            Set(ByVal value As String)
                If Me._excel_file_name <> value Then
                    Me._excel_file_name = value
                End If
            End Set
        End Property
        Public Property enr_req_id As String
            Get
                Return Me._enr_req_id
            End Get
            Set(ByVal value As String)
                If Me._enr_req_id <> value Then
                    Me._enr_req_id = value
                End If
            End Set
        End Property
        Public Property error_count As String
            Get
                Return Me._error_count
            End Get
            Set(ByVal value As String)
                If Me._error_count <> value Then
                    Me._error_count = value
                End If
            End Set
        End Property
        Public Property row_count As String
            Get
                Return Me._row_count
            End Get
            Set(ByVal value As String)
                If Me._row_count <> value Then
                    Me._row_count = value
                End If
            End Set
        End Property
        Public Property grp_id As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property
        Public Property err_msg As String
            Get
                Return Me._err_msg
            End Get
            Set(ByVal value As String)
                If Me._err_msg <> value Then
                    Me._err_msg = value
                End If
            End Set
        End Property
    End Class
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetError(ByVal reqID As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As Generic.List(Of Errors)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString
        Dim ErrorList As New Generic.List(Of Errors)
        Dim l_error As New Errors
        Dim dtError As New DataTable
        Dim daError As New OracleDataAdapter
        Dim fromRecNo, toRecNo As Integer
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_error = New Errors
            l_error.err_msg = "Session Expired"
            ErrorList.Add(l_error)
            Return ErrorList
        End If

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        sortExp = " ORDER BY " & If(sortExp = String.Empty, " enr_req_err_id, alert_type, source, column_name, column_data ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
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

        Dim query As String = " SELECT * FROM ( " &
                                    " SELECT " &
                                        " q.* " &
                                        " , ROW_NUMBER() OVER (" & sortExp & ") rnum  " &
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                        " SELECT " &
                                            " ere.alert_type  " &
                                            ", ere.source  " &
                                            ", ere.record_identifier  " &
                                            ", ere.column_name  " &
                                            ", ere.column_data  " &
                                            ", ere.alert_message " &
                                            ", ere.enr_req_err_id " &
                                        " FROM " &
                                            " enroll_req_errors  ere " &
                                        " WHERE " &
                                            "  ere.enr_req_id = :P_ENR_REQ_ID  " &
                                    " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_ENR_REQ_ID", OracleType.Number).Value = reqID
            daError.SelectCommand = cmd
            daError.Fill(dtError)
            For Each drErrHist As DataRow In dtError.Rows
                l_error = New Errors
                l_error.Source = drErrHist("source").ToString
                l_error.record_identifier = drErrHist("record_identifier").ToString
                l_error.column_name = drErrHist("column_name").ToString
                l_error.column_data = drErrHist("column_data").ToString
                l_error.alert_type = drErrHist("alert_type").ToString
                l_error.alert_message = drErrHist("alert_message").ToString
                l_error.row_count = drErrHist("rows_count").ToString
                l_error.err_msg = "SUCCESS"
                ErrorList.Add(l_error)
            Next
        Catch ex As Exception
            l_error = New Errors
            l_error.err_msg = ex.Message.ToString.Replace("""", "'")
            ErrorList.Add(l_error)
        Finally
            daError.Dispose()
            dtError.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return ErrorList
    End Function
    Public Class Errors
        Private _record_identifier As String
        Private _source As String
        Private _column_name As String
        Private _column_data As String
        Private _alert_type As String
        Private _alert_message As String
        Private _row_count As String
        Private _err_msg As String
        Public Property record_identifier As String
            Get
                Return Me._record_identifier
            End Get
            Set(ByVal value As String)
                If Me._record_identifier <> value Then
                    Me._record_identifier = value
                End If
            End Set
        End Property
        Public Property source As String
            Get
                Return Me._source
            End Get
            Set(ByVal value As String)
                If Me._source <> value Then
                    Me._source = value
                End If
            End Set
        End Property
        Public Property column_name As String
            Get
                Return Me._column_name
            End Get
            Set(ByVal value As String)
                If Me._column_name <> value Then
                    Me._column_name = value
                End If
            End Set
        End Property
        Public Property column_data As String
            Get
                Return Me._column_data
            End Get
            Set(ByVal value As String)
                If Me._column_data <> value Then
                    Me._column_data = value
                End If
            End Set
        End Property
        Public Property alert_type As String
            Get
                Return Me._alert_type
            End Get
            Set(ByVal value As String)
                If Me._alert_type <> value Then
                    Me._alert_type = value
                End If
            End Set
        End Property
        Public Property alert_message As String
            Get
                Return Me._alert_message
            End Get
            Set(ByVal value As String)
                If Me._alert_message <> value Then
                    Me._alert_message = value
                End If
            End Set
        End Property
        Public Property row_count As String
            Get
                Return Me._row_count
            End Get
            Set(ByVal value As String)
                If Me._row_count <> value Then
                    Me._row_count = value
                End If
            End Set
        End Property
        Public Property err_msg As String
            Get
                Return Me._err_msg
            End Get
            Set(ByVal value As String)
                If Me._err_msg <> value Then
                    Me._err_msg = value
                End If
            End Set
        End Property
    End Class
    Protected Sub rbHiddenWorkQueueExport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbHiddenWorkQueueExport.Click
        Dim excelFilename = hfExcelFile.Value
        Dim reqID = hfReqId.Value
        Dim fileType As String
        fileType = "excel_file"
        Dim type = "UPLOAD_FILE"
        downloadFile(reqID, fileType, excelFilename, type)
    End Sub
    Private Sub downloadFile(ByVal reqID As String, ByVal fileType As String, ByVal fileName As String, ByVal type As String)
        Dim dQuery As String
        Dim whereCond As String
        Try
            If type <> "" Then
                If type = "UPLOAD_FILE" Then
                    whereCond = " er.enr_req_id = " & reqID
                Else
                    whereCond = " status = '" & type & "'"
                End If

                dQuery = " SELECT " &
                                 fileType &
                        " FROM " &
                                " enroll_requests er " &
                        " WHERE " &
                                 whereCond

                Dim dr As OracleDataReader
                con.Open()
                cmd = New OracleCommand(dQuery, con)
                dr = cmd.ExecuteReader
                dr.Read()
                Response.Clear()
                Response.Buffer = True
                Response.AddHeader("Content-Disposition", "attachment;filename=" & fileName & "")
                Response.ContentType = "application/octet-stream"
                If Not fileName.ToString.Split(".")(1).ToUpper = "XLSX" Then
                    Response.AddHeader("Content-Length", dr(0).ToString.Length)
                    Response.Write(dr(0).ToString)
                Else
                    Response.Charset = ""
                    Response.Cache.SetCacheability(HttpCacheability.NoCache)
                    Response.BinaryWrite(DirectCast(dr(0), Byte()))
                End If
                dr.Close()
                Response.End()
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    Protected Sub rbHiddenErrorExport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbHiddenErrorExport.Click
        Dim daError As New OracleDataAdapter
        Dim dtError As New DataTable
        Dim query As String = " SELECT " &
                                            " ere.alert_type  " &
                                            ", ere.source  " &
                                            ", ere.record_identifier  " &
                                            ", ere.column_name  " &
                                            ", ere.column_data  " &
                                            ", ere.alert_message " &
                                        " FROM " &
                                            " enroll_req_errors  ere " &
                                        " WHERE " &
                                            "  ere.enr_req_id = :P_ENR_REQ_ID  " &
                                        " ORDER BY " &
                                            " alert_type, source, column_name, column_data "
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_ENR_REQ_ID", OracleType.Number).Value = hfReqId.Value
            daError.SelectCommand = cmd
            daError.Fill(dtError)
            dtError.Columns("alert_type").ColumnName = "Alert Type"
            dtError.Columns("source").ColumnName = "Source"
            dtError.Columns("record_identifier").ColumnName = "Record Identifier"
            dtError.Columns("column_name").ColumnName = "Column Name"
            dtError.Columns("column_data").ColumnName = "Column Data"
            dtError.Columns("alert_message").ColumnName = "Alert Message"

            Dim wb As New XLWorkbook
            wb.Worksheets.Add("Errors")
            wb.Worksheets.Worksheet("Errors").Cell(1, 1).InsertTable(dtError)
            Response.Clear()
            Response.Buffer = True
            Response.Charset = ""
            Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
            Response.AddHeader("content-disposition", "attachment;filename=ERROR_" & hfExcelFile.Value)
            Using MyMemoryStream As New MemoryStream()
                wb.SaveAs(MyMemoryStream)
                MyMemoryStream.WriteTo(Response.OutputStream)
                Response.Flush()
                Response.End()
            End Using
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
        Finally
            dtError.Clear()
            daError.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    Protected Sub rbHiddenTempFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbHiddenTempFile.Click
        Dim type = "TEMPLATE"
        downloadFile("", "excel_file", "TEMPLATE_FILE.xlsx", type)
    End Sub
    Protected Sub rbHiddenTempValidate_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbHiddenTempValidate.Click
        Dim type = "TEMP_VALIDATE"
        downloadFile("", "excel_file", "TEMPLATE_VALIDATION.xlsx", type)
    End Sub
End Class
