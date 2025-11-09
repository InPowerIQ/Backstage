'=====================================================================================
'' Purpose : To Print EDI Claims.

''   Who                    When                What  
'' ----------            -----------           -------
''  Vijayalakshmi         13-Jun-2016           Revisit
''  Vignesh Babu.S.S      10-Oct-2016           To Add Ajax Loading Panel.
''  Surendar.R            03-Apr-2017           Changed Sql Data Source into ClientSide.
''  Anusha S              14-Nov-2018           Changed Report calling path via ReportsWS webservice and code alignment
''  Sahimeenal K          31-Mar-2020           To change the datatype of oracleParameter VarChar to Char
''  Uma Maheswari K       15-Jul-2020           Removed cbOfficial CheckBox as per Jambu's Instruction for removal of fm_dent_clm and fm_hcfa_clm reports.
''  Sathish Kumar S       18-Jul-2020           Trdx Report calling via New Webservice call for EdiDentClm Report.
''  Sherapthi Sharan      20-Jul-2020           Trdx Report calling via New Webservice call for EdiHcfaClm Report.
''  Sathish Kumar S       03-Aug-2020           Trdx Report calling via New Webservice call for EdiUb92Clm Report.
'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System
Imports System.Web.Services
Imports System.Collections.Generic
Imports ReportsWS

Partial Class Claims_PrintEDIClaims
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim Con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim Query As String
    Dim report As New wsBackStage


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        '' when-new-form-instance call this block
        Dim unPrintCount, ediBatchCount, errMsg As OracleParameter
        Try
            Con.Open()
            Query = " BEGIN " & _
                            " SELECT count(*) INTO :P_EDI_BATCH_COUNT FROM edi_batch_ppo_logs WHERE date_sent IS NULL; " & _
                            " :P_UN_PRINTED_COUNT := edi_conv.edi_get_bat_unp_cnt ; " & _
                            " :P_MESSAGE := 'SUCCESS'; " & _
                            " EXCEPTION " & _
                                "  WHEN OTHERS THEN " & _
                                    " :P_MESSAGE := SQLERRM ; " & _
                    " END ; "


            cmd = New OracleCommand(Query, Con)
            cmd.CommandType = Data.CommandType.Text

            ediBatchCount = New OracleParameter("P_EDI_BATCH_COUNT", OracleType.Number, 200)
            ediBatchCount.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ediBatchCount)

            unPrintCount = New OracleParameter("P_UN_PRINTED_COUNT", OracleType.Number, 4000)
            unPrintCount.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(unPrintCount)

            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)

            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value = "SUCCESS" Then
                If ediBatchCount.Value = 0 Then
                    ramPrintEDIClaims.Alert("All batches have been printed(cnc)")
                End If
                rtbUnPrintedCount.Text = unPrintCount.Value
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ''Added by Anusha S  on 14-Nov-2018 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPrintEDIClaimsReport(ByVal reportName As String, ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportName, paramList, "pdf")
        Return OutFileName
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPrintEDIClaims(ByVal Where As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PrintEDIClaims)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daPrintEDI As New OracleDataAdapter
        Dim dsPrintEDI As New DataSet()
        Dim l_sortExpression As String
        Dim Query, filterExpression As String
        Dim PrintEDIClaims As New System.Collections.Generic.List(Of PrintEDIClaims)
        Dim l_PrintEDI As New PrintEDIClaims
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PrintEDI = New PrintEDIClaims
            l_PrintEDI.ErrMsg = "Session Expired"
            PrintEDIClaims.Add(l_PrintEDI)
            Return PrintEDIClaims
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ", edi_batch_id desc "
        Else
            l_sortExpression = " ORDER BY edi_batch_id desc "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "rcv_date" Or expression.FieldName = "process_date" Or expression.FieldName = "print_date" Then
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
                                                    " , Count(*) OVER() PrintEDICnt" & _
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                    " FROM ( " & _
                                                " SELECT " & _
                                                    " eb.edi_batch_id " & _
                                                    " , UPPER(eb.edi_source) edi_source " & _
                                                    " , eb.eb_type " & _
                                                    " , TRUNC(eb.rcv_date) rcv_date " & _
                                                    " , TRUNC(eb.process_date) process_date " & _
                                                    " , TRUNC(eb.print_date) print_date " & _
                                                    " ,(select count(*) from edi_wrapper_vw WHERE scs_flag='N' and edi_batch_id=eb.edi_batch_id)  manual_cnt " & _
                                                    " ,(select count(*) from edi_wrapper_vw WHERE scs_flag='Y' and edi_batch_id=eb.edi_batch_id)  clm_cnt " & _
                                                " FROM " & _
                                                    " edi_batches  eb " & _
                                                " WHERE " & _
                                               "( " & _
                                               " :P_WHERE = 'NULL' AND eb.print_date IS NULL " & _
                                               " OR " & _
                                               " :P_WHERE = 'NOT_NULL' AND eb.print_date IS NOT NULL " & _
                                               " ) " & _
                                            " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(Query, con)
            daPrintEDI.SelectCommand = cmd
            cmd.Parameters.Add("P_WHERE", OracleType.VarChar, 10).Value = Where
            daPrintEDI.Fill(dsPrintEDI)

            For Each drPrintEDI As DataRow In dsPrintEDI.Tables(0).Rows
                l_PrintEDI = New PrintEDIClaims
                l_PrintEDI.edi_batch_id = drPrintEDI("edi_batch_id").ToString
                l_PrintEDI.edi_source = drPrintEDI("edi_source").ToString
                l_PrintEDI.eb_type = drPrintEDI("eb_type").ToString
                If drPrintEDI("rcv_date").ToString <> "" Then
                    l_PrintEDI.rcv_date = Format(drPrintEDI("rcv_date"), "MM-dd-yyyy")
                End If
                If drPrintEDI("process_date").ToString <> "" Then
                    l_PrintEDI.process_date = Format(drPrintEDI("process_date"), "MM-dd-yyyy")
                End If
                If drPrintEDI("print_date").ToString <> "" Then
                    l_PrintEDI.print_date = Format(drPrintEDI("print_date"), "MM-dd-yyyy")
                End If
                l_PrintEDI.manual_cnt = drPrintEDI("manual_cnt").ToString
                l_PrintEDI.clm_cnt = drPrintEDI("clm_cnt").ToString
                l_PrintEDI.RowCount = drPrintEDI("PrintEDICnt").ToString
                l_PrintEDI.ErrMsg = "SUCCESS"
                PrintEDIClaims.Add(l_PrintEDI)
            Next

        Catch ex As Exception
            l_PrintEDI = New PrintEDIClaims
            l_PrintEDI.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PrintEDIClaims.Add(l_PrintEDI)
        Finally
            dsPrintEDI.Clear()
            daPrintEDI.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return PrintEDIClaims
    End Function

    Public Class PrintEDIClaims
        Private _edi_batch_id As String
        Private _edi_source As String
        Private _eb_type As String
        Private _rcv_date As String
        Private _process_date As String
        Private _print_date As String
        Private _manual_cnt As String
        Private _clm_cnt As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property edi_batch_id() As String
            Get
                Return Me._edi_batch_id
            End Get
            Set(ByVal value As String)
                If Me._edi_batch_id <> value Then
                    Me._edi_batch_id = value
                End If
            End Set
        End Property
        Public Property edi_source() As String
            Get
                Return Me._edi_source
            End Get
            Set(ByVal value As String)
                If Me._edi_source <> value Then
                    Me._edi_source = value
                End If
            End Set
        End Property
        Public Property eb_type() As String
            Get
                Return Me._eb_type
            End Get
            Set(ByVal value As String)
                If Me._eb_type <> value Then
                    Me._eb_type = value
                End If
            End Set
        End Property
        Public Property rcv_date() As String
            Get
                Return Me._rcv_date
            End Get
            Set(ByVal value As String)
                If Me._rcv_date <> value Then
                    Me._rcv_date = value
                End If
            End Set
        End Property
        Public Property process_date() As String
            Get
                Return Me._process_date
            End Get
            Set(ByVal value As String)
                If Me._process_date <> value Then
                    Me._process_date = value
                End If
            End Set
        End Property
        Public Property print_date() As String
            Get
                Return Me._print_date
            End Get
            Set(ByVal value As String)
                If Me._print_date <> value Then
                    Me._print_date = value
                End If
            End Set
        End Property
        Public Property manual_cnt() As String
            Get
                Return Me._manual_cnt
            End Get
            Set(ByVal value As String)
                If Me._manual_cnt <> value Then
                    Me._manual_cnt = value
                End If
            End Set
        End Property
        Public Property clm_cnt() As String
            Get
                Return Me._clm_cnt
            End Get
            Set(ByVal value As String)
                If Me._clm_cnt <> value Then
                    Me._clm_cnt = value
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
    Public Shared Function GetShowPrintBatch() As String
        Dim Query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim returnvalue As String = ""
        Dim l_count As String = ""
        If HttpContext.Current.Session("username") Is Nothing Then
            returnvalue = "ERROR|Session Expired"
            Return returnvalue
        End If
        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()
            Query = " SELECT " & _
                       " count(*) count" & _
                    " FROM  " & _
                        " edi_batch_ppo_logs " & _
                    " WHERE " & _
                        " date_sent IS NULL "

            cmd = New OracleCommand(Query, con)
            l_count = cmd.ExecuteScalar()
            returnvalue = "SUCCESS|" + l_count
        Catch ex As Exception
            returnvalue = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return returnvalue
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(enableSession:=True)> _
    Public Shared Function UpdatePrintEDI(ByVal EdiBatchID As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim Query As String
        Dim l_ConnStr As New ConnString
        Dim result = "SUCCESS"

        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim unPrintedCount, errMsg As OracleParameter
        If EdiBatchID <> "" Then
            Try
                con.Open()
                Query = " BEGIN " & _
                            "  UPDATE edi_batches SET print_date = trunc(sysdate) where edi_batch_id = :P_EDI_BATCH_ID ; " & _
                            " :P_UNPRINTED_COUNT := edi_conv.edi_get_bat_unp_cnt ; " & _
                            " :P_MESSAGE := 'SUCCESS'; " & _
                            " EXCEPTION " & _
                                "  WHEN OTHERS THEN " & _
                                    " :P_MESSAGE := SQLERRM ; " & _
                                    " ROLLBACK ;" & _
                        " END ; "

                cmd = New OracleCommand(Query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_EDI_BATCH_ID", OracleType.Number, 10).Value = EdiBatchID

                unPrintedCount = New OracleParameter("P_UNPRINTED_COUNT", OracleType.Char, 2000)
                unPrintedCount.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(unPrintedCount)

                errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                errMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(errMsg)

                cmd.ExecuteNonQuery()
                unPrintedCount.Value = unPrintedCount.Value.ToString().Trim()
                errMsg.Value = errMsg.Value.ToString.Trim()
                If errMsg.Value = "SUCCESS" Then
                    result = String.Format("{0}|{1}", errMsg.Value, unPrintedCount.Value)
                End If

            Catch ex As Exception
                result = ex.Message.ToString.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return result
    End Function

    '' Added By Vignesh Babu.S.S on 10-10-2016 to Retrieve the Report File
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
