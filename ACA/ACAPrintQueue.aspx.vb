'========================================================================
' Purpose : ACA Print Queue
''=======================================================================
''================================================================================
'    Who               When                  What
''--------           -------------        ----------------------
'' Malathy
'',Vijayalakshmi     20-Oct-2016             Initial
''
''Vijayalakshmi      16-Nov-2016             PrintReport changed.
''
''Vijayalakshmi      24-Nov-2016             Hide buttons-gen form id is null.
''
''Vijayalakshmi      29-Nov-2016             PrintQueue Query changes.
''
''Vijayalakshmi      30-Nov-2016             include order by for aca_gen_form_id get count first
''
''Vijayalakshmi      24-Jan-2017             Added Printed status displayed by default.
''
''Vijayalakshmi      17-Mar-2017             Changed 1094/1095 query and added Mailed Forms columns
''
'' Divya V              03-Mar-2020            Cloud Migration - Changed Varchar as char with size 2000
''========================================================================================
Imports System.Web.Services
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.ReportViewer
Imports Telerik.Reporting
Imports Telerik.ReportViewer.WebForms


Partial Class ACA_ACAPrintQueue
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsYear.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Page.IsPostBack = False Then
            Try
                Dim sQuery As String = "SELECT aca_rep_year_id FROM aca_reporting_year WHERE current_year_flag='Y' "
                con.Open()
                cmd = New OracleCommand(sQuery, con)
                rcbYear.SelectedValue = cmd.ExecuteScalar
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
        End If

    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetACAPrintQueue(ByVal pageIndex As Int16, ByVal filterExpressionsAsSQL As String, ByVal sortExpressions As String, ByVal Year As String, ByVal Report As String, ByVal whrCondition As String) As System.Collections.Generic.IList(Of ACAPrintQueue)
        Dim query As String = ""
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daACAPrintQueue As New OracleDataAdapter
        Dim dsACAPrintQueue As New DataSet
        Dim ACAPrintQueue As New ACAPrintQueue
        Dim fromRecNo, toRecNo As Integer
        Dim l_sortExpressions As String
        Dim print_status As String
        Dim ACAPrintQueueList As New System.Collections.Generic.List(Of ACAPrintQueue)

        If HttpContext.Current.Session("username") Is Nothing Then
            ACAPrintQueue = New ACAPrintQueue
            ACAPrintQueue.ErrMsg = "Session Expired"
            ACAPrintQueueList.Add(ACAPrintQueue)
            Return ACAPrintQueueList
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY aca_gen_form_id , ein, employer_name"
        End If

        If whrCondition = "True" Then
            print_status = "'NEW', 'PRINTED', 'MAILED' , 'UPDATED' "
        Else
            print_status = "'NEW','PRINTED','UPDATED' "
        End If

        fromRecNo = (pageIndex * 15) + 1
        toRecNo = fromRecNo + 14

        Try
            If Report = "1094" Then
                query = "SELECT " &
                                            " * " &
                                " FROM " &
                                        " ( " &
                                            "SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() HdrCnt" &
                                                    " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                            " FROM " &
                                                    " ( " &
                                                      " SELECT " &
                                                             " ari.aca_rep_info_id  " &
                                                             " , aar.aca_ann_rep_id   " &
                                                             " , ari.ein   " &
                                                             " , g.grp_num  " &
                                                             " , g.name   " &
                                                             " , ari.employer_name   " &
                                                             " , aar.report  " &
                                                             " , DECODE(aar.report, '1094B' " &
                                                              " , (SELECT COUNT(*) FROM aca_1094b a4b WHERE a4b.aca_ann_rep_id = aar.aca_ann_rep_id)  " &
                                                              " , '1094C' " &
                                                              " , (SELECT COUNT(*) FROM aca_1094c_part1_2 a4b WHERE a4b.aca_ann_rep_id = aar.aca_ann_rep_id)    " &
                                                                " ) cnt  " &
                                                              " , (SELECT status_count FROM aca_print_status_history WHERE aca_ann_rep_id = aar.aca_ann_rep_id AND status = 'MAILED' AND rownum < 2) mailed_cnt" &
                                                             " , ( " &
                                                                 " SELECT print_status FROM aca_1094b a4b WHERE a4b.aca_ann_rep_id = aar.aca_ann_rep_id" &
                                                                 " UNION" &
                                                                 " SELECT print_status FROM aca_1094c_part1_2 a4c WHERE a4c.aca_ann_rep_id = aar.aca_ann_rep_id" &
                                                                 " ) print_status" &
                                                             " , (SELECT MAX(aca_gen_form_id) FROM aca_generated_forms WHERE aca_ann_rep_id = aar.aca_ann_rep_id AND print_status NOT IN ('UPDATED', 'OLD_UPDATED')) aca_gen_form_id " &
                                                            " , (SELECT MAX(aca_gen_form_id) FROM aca_generated_forms WHERE aca_ann_rep_id = aar.aca_ann_rep_id AND print_status = 'UPDATED') upd_aca_gen_form_id " &
                                                      " FROM   " &
                                                             " aca_reporting_info      	ari   " &
                                                             " JOIN aca_annual_reports	aar	ON (aar.aca_rep_info_id = ari.aca_rep_info_id)   " &
                                                             " JOIN groups           	g   ON (ari.grp_id = g.grp_id)   " &
                                                        " WHERE   " &
                                                             " aar.aca_rep_year_id = " & Year &
                                                             " AND aar.report IN ('1094B', '1094C')  " &
                                                         " ORDER BY   " &
                                                              " aca_gen_form_id " &
                                                             " , ein " &
                                                             " , employer_name " &
                                " ) q  WHERE q.print_status IN (" & print_status & ")  " & filterExpressionsAsSQL.ToUpper &
                                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            ElseIf Report = "1095" Then
                query = "SELECT " &
                                            " * " &
                                " FROM " &
                                        " ( " &
                                            "SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() HdrCnt" &
                                                    " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                            " FROM " &
                                                    " ( " &
                                                      " SELECT " &
                                                             " ari.aca_rep_info_id  " &
                                                             " , aar.aca_ann_rep_id   " &
                                                             " , ari.ein   " &
                                                             " , g.grp_num  " &
                                                             " , g.name   " &
                                                             " , ari.employer_name   " &
                                                             " , aar.report  " &
                                                             " , DECODE(aar.report, '1095B' " &
                                                              " , (SELECT COUNT(*) FROM aca_1095b_part1_2_3 a5b WHERE a5b.aca_ann_rep_id = aar.aca_ann_rep_id)  " &
                                                              " , '1095C' " &
                                                              " , (SELECT COUNT(*) FROM aca_1095c_part1 a5b WHERE a5b.aca_ann_rep_id = aar.aca_ann_rep_id)    " &
                                                                " ) cnt  " &
                                                              " , (SELECT status_count FROM aca_print_status_history WHERE aca_ann_rep_id = aar.aca_ann_rep_id AND status = 'MAILED' AND rownum < 2) mailed_cnt" &
                                                              " , ( " &
                                                                 " SELECT print_status FROM aca_1095b_part1_2_3 a5b WHERE a5b.aca_ann_rep_id = aar.aca_ann_rep_id GROUP BY print_status" &
                                                                 " UNION" &
                                                                 " SELECT print_status FROM aca_1095c_part1 a5c WHERE a5c.aca_ann_rep_id = aar.aca_ann_rep_id GROUP BY print_status" &
                                                                " ) print_status" &
                                                             " , (SELECT MAX(aca_gen_form_id) FROM aca_generated_forms WHERE aca_ann_rep_id = aar.aca_ann_rep_id AND print_status NOT IN ('UPDATED', 'OLD_UPDATED')) aca_gen_form_id " &
                                                            " , (SELECT MAX(aca_gen_form_id) FROM aca_generated_forms WHERE aca_ann_rep_id = aar.aca_ann_rep_id AND print_status = 'UPDATED')            upd_aca_gen_form_id " &
                                                      " FROM   " &
                                                             " aca_reporting_info      	ari   " &
                                                             " JOIN aca_annual_reports		aar	ON (aar.aca_rep_info_id = ari.aca_rep_info_id)   " &
                                                             " JOIN groups           		g       ON (ari.grp_id = g.grp_id)   " &
                                                        " WHERE   " &
                                                             " aar.aca_rep_year_id = " & Year &
                                                             " AND aar.report IN ('1095B', '1095C')  " &
                                                         " ORDER BY   " &
                                                              " aca_gen_form_id " &
                                                             " , ein " &
                                                             " , employer_name " &
                                " ) q  WHERE q.print_status IN (" & print_status & ")  " & filterExpressionsAsSQL.ToUpper &
                                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            End If
            cmd = New OracleCommand(query, con)
            daACAPrintQueue.SelectCommand = cmd
            daACAPrintQueue.Fill(dsACAPrintQueue)

            For Each drACAPrintQueue As DataRow In dsACAPrintQueue.Tables(0).Rows
                ACAPrintQueue = New ACAPrintQueue
                ACAPrintQueue.aca_rep_info_id = drACAPrintQueue("aca_rep_info_id").ToString
                ACAPrintQueue.aca_gen_form_id = drACAPrintQueue("aca_gen_form_id").ToString
                ACAPrintQueue.upd_aca_gen_form_id = drACAPrintQueue("upd_aca_gen_form_id").ToString
                ACAPrintQueue.aca_ann_rep_id = drACAPrintQueue("aca_ann_rep_id").ToString
                ACAPrintQueue.ein = drACAPrintQueue("ein").ToString
                ACAPrintQueue.grp_num = drACAPrintQueue("grp_num").ToString
                ACAPrintQueue.name = drACAPrintQueue("name").ToString
                ACAPrintQueue.employer_name = drACAPrintQueue("employer_name").ToString
                ACAPrintQueue.report = drACAPrintQueue("report").ToString
                ACAPrintQueue.cnt = drACAPrintQueue("cnt").ToString
                ACAPrintQueue.mailed_cnt = drACAPrintQueue("mailed_cnt").ToString
                ACAPrintQueue.print_status = drACAPrintQueue("print_status").ToString
                ACAPrintQueue.RowCount = drACAPrintQueue("HdrCnt").ToString
                ACAPrintQueue.ErrMsg = "SUCCESS"
                ACAPrintQueueList.Add(ACAPrintQueue)
            Next

        Catch ex As Exception
            ACAPrintQueue = New ACAPrintQueue
            ACAPrintQueue.ErrMsg = ex.Message.ToString
            ACAPrintQueueList.Add(ACAPrintQueue)
        Finally
            dsACAPrintQueue.Clear()
            daACAPrintQueue.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return ACAPrintQueueList
    End Function

    Public Class ACAPrintQueue
        Private _aca_rep_info_id As String
        Private _aca_gen_form_id As String
        Private _upd_aca_gen_form_id As String
        Private _aca_ann_rep_id As String
        Private _ein As String
        Private _grp_num As String
        Private _name As String
        Private _employer_name As String
        Private _report As String
        Private _print_status As String
        Private _cnt As String
        Private _mailed_cnt As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property aca_rep_info_id() As String
            Get
                Return Me._aca_rep_info_id
            End Get
            Set(ByVal value As String)
                If Me._aca_rep_info_id <> value Then
                    Me._aca_rep_info_id = value
                End If
            End Set
        End Property

        Public Property aca_gen_form_id() As String
            Get
                Return Me._aca_gen_form_id
            End Get
            Set(ByVal value As String)
                If Me._aca_gen_form_id <> value Then
                    Me._aca_gen_form_id = value
                End If
            End Set
        End Property

        Public Property upd_aca_gen_form_id() As String
            Get
                Return Me._upd_aca_gen_form_id
            End Get
            Set(ByVal value As String)
                If Me._upd_aca_gen_form_id <> value Then
                    Me._upd_aca_gen_form_id = value
                End If
            End Set
        End Property

        Public Property aca_ann_rep_id() As String
            Get
                Return Me._aca_ann_rep_id
            End Get
            Set(ByVal value As String)
                If Me._aca_ann_rep_id <> value Then
                    Me._aca_ann_rep_id = value
                End If
            End Set
        End Property

        Public Property print_status() As String
            Get
                Return Me._print_status
            End Get
            Set(ByVal value As String)
                If Me._print_status <> value Then
                    Me._print_status = value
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

        Public Property ein() As String
            Get
                Return Me._ein
            End Get
            Set(ByVal value As String)
                If Me._ein <> value Then
                    Me._ein = value
                End If
            End Set
        End Property

        Public Property employer_name() As String
            Get
                Return Me._employer_name
            End Get
            Set(ByVal value As String)
                If Me._employer_name <> value Then
                    Me._employer_name = value
                End If
            End Set
        End Property

        Public Property report() As String
            Get
                Return Me._report
            End Get
            Set(ByVal value As String)
                If Me._report <> value Then
                    Me._report = value
                End If
            End Set
        End Property

        Public Property cnt() As String
            Get
                Return Me._cnt
            End Get
            Set(ByVal value As String)
                If Me._cnt <> value Then
                    Me._cnt = value
                End If
            End Set
        End Property

        Public Property mailed_cnt() As String
            Get
                Return Me._mailed_cnt
            End Get
            Set(ByVal value As String)
                If Me._mailed_cnt <> value Then
                    Me._mailed_cnt = value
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

    Protected Sub btnACAPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnACAPrint.Click
        Dim dQuery As String
        Try

            dQuery = " SELECT " &
                                    "   file_name           fileName" &
                                    " , generated_form      formType" &
                     " FROM " &
                                    " aca_generated_forms agf   " &
                     " WHERE " &
                                    " agf.aca_gen_form_id = " & hfAcaGenFormID.Value

            Dim dr As OracleDataReader
            con.Open()
            cmd = New OracleCommand(dQuery, con)
            dr = cmd.ExecuteReader
            dr.Read()

            Response.Clear()
            Response.Buffer = True
            Response.AddHeader("Content-Disposition", "attachment;filename=" & dr("fileName").ToString & "")
            Response.ContentType = "application/octet-stream"
            Response.Charset = ""
            Response.Cache.SetCacheability(HttpCacheability.NoCache)
            Response.BinaryWrite(DirectCast(dr("formType"), Byte()))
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

    Public Function DeserializeReport(ByVal uriReportSource As UriReportSource) As Report
        Dim settings = New System.Xml.XmlReaderSettings()
        settings.IgnoreWhitespace = True
        Using xmlReader = System.Xml.XmlReader.Create(uriReportSource.Uri, settings)
            Dim xmlSerializer = New Telerik.Reporting.XmlSerialization.ReportXmlSerializer()
            Dim report = DirectCast(xmlSerializer.Deserialize(xmlReader), Telerik.Reporting.Report)
            Return report
        End Using
    End Function

    Sub ExportToPDF(ByVal reportToExport As Telerik.Reporting.ReportSource, ByVal fileName As String)
        Dim reportProcessor As New Telerik.Reporting.Processing.ReportProcessor()
        Dim result As Telerik.Reporting.Processing.RenderingResult = reportProcessor.RenderReport("PDF", reportToExport, Nothing)
        Dim nRandom As Random = New Random(DateTime.Now.Millisecond)
        Response.Clear()
        Response.ContentType = result.MimeType
        Response.Cache.SetCacheability(HttpCacheability.Private)
        Response.Expires = -1
        Response.Buffer = True
        ' Uncomment to handle the file as attachment
        Response.AddHeader("Content-Disposition", String.Format("{0};FileName=""{1}""", "attachment", fileName & nRandom.Next & ".pdf"))
        Response.BinaryWrite(result.DocumentBytes)
        '  Response.ContentType = "application/octet-stream"

        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(fileName, 4)) = ".PDF" Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If
        Response.End()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetHistory(ByVal AcaAnnRepID As String) As System.Collections.Generic.IList(Of PrintQueueHistory)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAddress As New OracleDataAdapter
        Dim dsAddress As New DataSet
        Dim PrintQueueHistory As New PrintQueueHistory
        Dim query As String = String.Empty
        Dim PrintQueueHistoryList As New System.Collections.Generic.List(Of PrintQueueHistory)

        If HttpContext.Current.Session("username") Is Nothing Then
            PrintQueueHistory = New PrintQueueHistory
            PrintQueueHistory.ErrMsg = "Session Expired"
            PrintQueueHistoryList.Add(PrintQueueHistory)
        End If
        Try
            query = " SELECT " &
                                "  status               printStatus" &
                                " ,status_user          statusUser " &
                                " ,status_date          statusDate " &
                    " FROM " &
                               " aca_print_status_history   " &
                    " WHERE " &
                              " aca_ann_rep_id = " & AcaAnnRepID & " " &
                    " ORDER BY" &
                                " status_date desc"

            con.Open()
            cmd = New OracleCommand(query, con)
            daAddress.SelectCommand = cmd
            daAddress.Fill(dsAddress)

            For Each dr As DataRow In dsAddress.Tables(0).Rows
                PrintQueueHistory = New PrintQueueHistory
                PrintQueueHistory.printStatus = dr("printStatus").ToString
                PrintQueueHistory.statusUser = dr("statusUser").ToString
                PrintQueueHistory.statusDate = Format(dr("statusDate"), "MM-dd-yyyy HH:mm:ss tt").ToString
                PrintQueueHistory.ErrMsg = "SUCCESS"
                PrintQueueHistoryList.Add(PrintQueueHistory)
            Next
        Catch ex As Exception
            PrintQueueHistory = New PrintQueueHistory
            PrintQueueHistory.ErrMsg = ex.Message.Replace("""", "'")
            PrintQueueHistoryList.Add(PrintQueueHistory)
        Finally
            dsAddress.Clear()
            daAddress.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PrintQueueHistoryList
    End Function

    Public Class PrintQueueHistory
        Private _printStatus As String
        Private _statusUser As String
        Private _statusDate As String
        Private _errMsg As String

        Public Property printStatus() As String
            Get
                Return Me._printStatus
            End Get
            Set(ByVal value As String)
                If Me._printStatus <> value Then
                    Me._printStatus = value
                End If
            End Set
        End Property

        Public Property statusUser() As String
            Get
                Return Me._statusUser
            End Get
            Set(ByVal value As String)
                If Me._statusUser <> value Then
                    Me._statusUser = value
                End If
            End Set
        End Property

        Public Property statusDate() As String
            Get
                Return Me._statusDate
            End Get
            Set(ByVal value As String)
                If Me._statusDate <> value Then
                    Me._statusDate = value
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
    Public Shared Function UpdateStatus(ByVal annualRepID As String, ByVal report As String, ByVal printStatus As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result = "SUCCESS"
        Dim errMsg As OracleParameter

        Try
            con.Open()
            query = "  BEGIN " &
                        " UPDATE aca_generated_forms SET print_status = :P_STATUS WHERE aca_ann_rep_id = :P_ACA_ANN_REP_ID ; " &
                        " :P_MESSAGE := 'SUCCESS' ; " &
                    " EXCEPTION " &
                            " 	WHEN OTHERS THEN " &
                                    " :P_MESSAGE := 'ERROR - ' || SQLERRM ; " &
                    " END ;"


            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = printStatus
            cmd.Parameters.Add("P_ACA_ANN_REP_ID", OracleType.VarChar, 10).Value = annualRepID
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            result = String.Format(errMsg.Value.ToString().Trim())
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub rgPrintQueue_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPrintQueue.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim rbPrint As RadButton = TryCast(e.Item.FindControl("rbPrint"), RadButton)
            rbPrint.Attributes.Add("Rowindex", e.Item.ItemIndex)
            Dim rbMailed As RadButton = TryCast(e.Item.FindControl("rbMailed"), RadButton)
            rbMailed.Attributes.Add("Rowindex", e.Item.ItemIndex)
        End If
    End Sub
End Class
