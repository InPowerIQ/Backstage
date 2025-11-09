''  Purpose : Upload CampEnrollment
''=======================================================================================================
''
'    Who              When            Purpose
''--------            -------         ------
'' Manoj R            04-18-2023       Initial

''=======================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Data.OleDb
Imports System.IO
Imports System.Web.Services
Imports System.Collections.Generic
Imports ClosedXML.Excel
Partial Class ADS_UploadCampEnrollment
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim strPath As String
    Dim msg As OracleParameter
    Dim l_conn_str As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_conn_str.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub
    Public Class CampWorkQueue
        Private _grp_name As String
        Private _stu_bch_date As String
        Private _status As String
        Private _file_name As String
        Private _stu_bch_id As String
        Private _error_count As String
        Private _camp_name As String
        Private _row_count As String
        Private _err_msg As String
        Public Property grp_name As String
            Get
                Return Me._grp_name
            End Get
            Set(ByVal value As String)
                If Me._grp_name <> value Then
                    Me._grp_name = value
                End If
            End Set
        End Property
        Public Property stu_bch_date As String
            Get
                Return Me._stu_bch_date
            End Get
            Set(ByVal value As String)
                If Me._stu_bch_date <> value Then
                    Me._stu_bch_date = value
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
        Public Property file_name As String
            Get
                Return Me._file_name
            End Get
            Set(ByVal value As String)
                If Me._file_name <> value Then
                    Me._file_name = value
                End If
            End Set
        End Property
        Public Property stu_bch_id As String
            Get
                Return Me._stu_bch_id
            End Get
            Set(ByVal value As String)
                If Me._stu_bch_id <> value Then
                    Me._stu_bch_id = value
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
        Public Property camp_name As String
            Get
                Return Me._camp_name
            End Get
            Set(ByVal value As String)
                If Me._camp_name <> value Then
                    Me._camp_name = value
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
    Public Shared Function getStudentCampWorkQueue(ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As Generic.List(Of CampWorkQueue)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString
        Dim WorkQueueList As New Generic.List(Of CampWorkQueue)
        Dim l_Work_Queue_list As New CampWorkQueue
        Dim dtWorkQueue As New DataTable
        Dim daWorkQueue As New OracleDataAdapter
        Dim fromRecNo, toRecNo As Integer
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_Work_Queue_list = New CampWorkQueue
            l_Work_Queue_list.err_msg = "Session Expired"
            WorkQueueList.Add(l_Work_Queue_list)
            Return WorkQueueList
        End If

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExplist
            If expression.FieldName = "stu_bch_date" Then
                expression.FieldName = "filter_date"
            End If
            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
            End If
        Next

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " TO_DATE(stu_bch_date,'MM-DD-YYYY HH:MI:SS AM') DESC ", sortExp)
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Dim query As String = " SELECT *																												" &
                                " FROM ( 																												" &
                                        " SELECT 																										" &
                                        " q.*																											" &
                                        " , ROW_NUMBER() OVER ( " & sortExp & ")                            rnum                                        " &
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 )                             rows_count                              	" &
                                        " FROM (    																									" &
                                                " SELECT 																								" &
                                                     "	 g.name             					            grp_name                                	" &
                                                     " , ci.camp_description					            camp_name                               	" &
                                                     " , TO_CHAR(sb.stu_bch_date, 'MM-DD-YYYY HH:MI:SS AM') stu_bch_date                            	" &
                                                     " , TO_CHAR(sb.stu_bch_date,'MM-dd-yyyy')              filter_date                                 " &
                                                     " , sb.status        					                status                                  	" &
                                                     " , sb.file_name     					                file_name                               	" &
                                                     " , sb.stu_bch_id    					                stu_bch_id                              	" &
                                                     " , (SELECT   																						" &
                                                            "	COUNT(*)   																				" &
                                                          " FROM  																						" &
                                                             "	student_batch_errors                        sbe			                                " &
                                                             " WHERE                                                                                    " &
                                                             "	sbe.stu_bch_id = sb.stu_bch_id                                                          " &
                                                             "	AND sb.error_exists_flag ='Y'                                                           " &
                                                        " )	                    							error_count                             	" &
                                                " FROM   																								" &
                                                     " camp_info				                            ci                                      	" &
                                                     " JOIN student_batches                                 sb	    ON ( ci.camp_id = sb.camp_id )  	" &
                                                     " JOIN groups                                          g       ON (sb.grp_id = g.grp_id)       	" &
                                               " WHERE   																								" &
                                                     "	sb.batch_type = 'CAMP'                                                                      	" &
                                     " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            daWorkQueue.SelectCommand = cmd
            daWorkQueue.Fill(dtWorkQueue)

            For Each drEmpQueue As DataRow In dtWorkQueue.Rows
                l_Work_Queue_list = New CampWorkQueue
                l_Work_Queue_list.grp_name = drEmpQueue("grp_name").ToString
                l_Work_Queue_list.stu_bch_date = drEmpQueue("stu_bch_date").ToString
                l_Work_Queue_list.status = drEmpQueue("status").ToString
                l_Work_Queue_list.file_name = drEmpQueue("file_name").ToString.ToUpper
                l_Work_Queue_list.stu_bch_id = drEmpQueue("stu_bch_id").ToString
                l_Work_Queue_list.error_count = drEmpQueue("error_count").ToString
                l_Work_Queue_list.camp_name = drEmpQueue("camp_name").ToString
                l_Work_Queue_list.row_count = drEmpQueue("rows_count").ToString
                l_Work_Queue_list.err_msg = "SUCCESS"
                WorkQueueList.Add(l_Work_Queue_list)
            Next
        Catch ex As Exception
            l_Work_Queue_list = New CampWorkQueue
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
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCampEnrollment(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData()
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim comboData As New RadComboBoxData
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Dim query As String = " SELECT " &
                                        " ci.camp_id                                          " &
                                        " , ci.camp_code                                      " &
                                        " , ci.camp_description                               " &
                              " FROM                                                          " &
                                        " camp_info ci                                        " &
                              " WHERE                                                         " &
                                        " ci.grp_id = " & context("GrpID") &
                                        " AND ci.status = 'PUBLISHED'                         " &
                                        " AND TRUNC( ci.termination_date ) >= TRUNC( SYSDATE )" &
                              " ORDER BY                                            " &
                                        " effective_date desc                       " &
                                        " , ci.camp_description "

        Dim cmd As New OracleCommand(query, con)
        Dim daCamp As New OracleDataAdapter(cmd)
        Dim dtCamp As New DataTable
        Try
            con.Open()
            daCamp.Fill(dtCamp)
            For Each dtRow As DataRow In dtCamp.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("camp_code").ToString()
                itemData.Value = dtRow("camp_id").ToString()
                itemData.Attributes("camp_code") = dtRow("camp_code").ToString()
                itemData.Attributes("camp_description") = dtRow("camp_description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtCamp.Dispose()
            daCamp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData

    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroup(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_connStr As New ConnString
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT  " &
                            " g.grp_id    " &
                            " , g.grp_num " &
                            " , g.name    " &
                    " FROM                " &
                            " groups g    " &
                    " WHERE               " &
                            EnterKeyCond &
                            " AND  g.school_flag = 'Y'   " &
                    " ORDER BY  " &
                            " g.grp_num "

            Dim con As New OracleConnection
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGrp As New OracleDataAdapter(cmd)
            Dim dtGrp As New DataTable()

            Try
                con.Open()
                daGrp.Fill(dtGrp)

                For Each dtRow As DataRow In dtGrp.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("grp_num") = dtRow("grp_num").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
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
                dtGrp.Dispose()
                daGrp.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetError(ByVal bch_id As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As Generic.List(Of Errors)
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
        sortExp = " ORDER BY " & If(sortExp = String.Empty, " player_name, error_message  ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Dim query As String = " SELECT * FROM ( " &
                                                " SELECT " &
                                                         " q.* " &
                                                         " , ROW_NUMBER() OVER (" & sortExp & ")                                 rnum                                                       " &
                                                         " , MAX(ROWNUM) OVER ( PARTITION BY 1 )                                 rows_count                                                 " &
                                                " FROM ( " &
                                                            " SELECT " &
                                                                " si.last_name  || NVL2( si.last_name, NVL2( si.first_name , ',' , NULL ) ,NULL ) || si.first_name      player_name         " &
                                                                " , sbe.description										        error_message                                               " &
                                                            " FROM   " &
                                                                "	student_batch_errors 	                                    sbe                                                         " &
                                                                "	JOIN student_interface	                                    si 	ON ( sbe.stu_int_id = si.stu_int_id )                   " &
                                                            " WHERE  " &
                                                                " sbe.stu_bch_id = :P_BATCH_ID " &
                                                         " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_BATCH_ID", OracleType.Number).Value = bch_id
            daError.SelectCommand = cmd
            daError.Fill(dtError)
            For Each drErrHist As DataRow In dtError.Rows
                l_error = New Errors
                l_error.player_name = drErrHist("player_name").ToString
                l_error.error_message = drErrHist("error_message").ToString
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
        Private _player_name As String
        Private _error_message As String
        Private _row_count As String
        Private _err_msg As String
        Public Property player_name As String
            Get
                Return Me._player_name
            End Get
            Set(ByVal value As String)
                If Me._player_name <> value Then
                    Me._player_name = value
                End If
            End Set
        End Property
        Public Property error_message As String
            Get
                Return Me._error_message
            End Get
            Set(ByVal value As String)
                If Me._error_message <> value Then
                    Me._error_message = value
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
    Protected Sub rbImport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbImportEnroll.Click
        If ruDownload.UploadedFiles.Count <> 0 Then

            Dim FName As String = ruDownload.UploadedFiles.Item(0).FileName
            Dim uploadAttachFile As UploadedFile = ruDownload.UploadedFiles.Item(0)
            Dim strFilePath As String = Session("blob_dir") & FName
            uploadAttachFile.SaveAs(strFilePath, True)

            Try
                con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand("ads_camp_pkg.import_camp_students", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.Number, 10).Value = DBNull.Value
                cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 60).Value = FName
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = rcbDestGrp.SelectedValue
                cmd.Parameters.Add("P_CAMP_ID", OracleType.Number, 10).Value = rcbDestCamp.SelectedValue
                Dim stu_bch_id As New OracleParameter
                stu_bch_id = New OracleParameter("P_STU_BCH_ID", OracleType.Number, 10)
                stu_bch_id.Direction = Data.ParameterDirection.InputOutput
                stu_bch_id.Value = DBNull.Value
                cmd.Parameters.Add(stu_bch_id)
                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                msg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(msg)

                cmd.ExecuteNonQuery()

                msg.Value = msg.Value.ToString().Trim()

                If msg.Value = "SUCCESS" Then
                    ramCampEnrollment.Alert("IMPORT COMPLETED")
                    rtbGrpName.Text = ""
                    rtbDesCampName.Text = ""
                    rcbDestGrp.Text = ""
                    rcbDestCamp.Text = ""
                Else
                    ramCampEnrollment.Alert(msg.Value)
                    rtbGrpName.Text = ""
                    rtbDesCampName.Text = ""
                    rcbDestGrp.Text = ""
                    rcbDestCamp.Text = ""
                End If
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Error Occured")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

    End Sub
    Protected Sub rbHiddenWorkQueueExport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbHiddenWorkQueueExport.Click
        downloadFile(hfReqId.Value, "CSV_FILE", hfExcelFile.Value)
    End Sub
    Private Sub downloadFile(ByVal bchID As String, ByVal fileType As String, ByVal fileName As String)
        Dim dQuery As String

        Try
            dQuery = " SELECT " &
                                 fileType &
                        " FROM " &
                                " student_batches sb " &
                        " WHERE " &
                                " sb.stu_bch_id = " & bchID

            Dim dr As OracleDataReader
            con.Open()
            cmd = New OracleCommand(dQuery, con)
            dr = cmd.ExecuteReader
            dr.Read()
            Response.Clear()
            Response.Buffer = True
            Response.AddHeader("Content-Disposition", "attachment;filename=" & fileName & "")
            Response.ContentType = "application/octet-stream"
            If Not fileName.ToString.Split(".")(1).ToUpper = "CSV" Then
                Response.AddHeader("Content-Length", dr(0).ToString.Length)
                Response.Write(dr(0).ToString)
            Else
                Response.Charset = ""
                Response.Cache.SetCacheability(HttpCacheability.NoCache)
                Response.BinaryWrite(DirectCast(dr(0), Byte()))
            End If
            dr.Close()
            Response.End()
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
End Class
