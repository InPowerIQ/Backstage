'========================================================================
''Purpose : To add Diagnosis Verification Rules

''Who             When           What
''--------        -------        ----------------------
''Revathy       02-Nov-15     Initial   
''
''Revathy       23-Nov-15     Made Changes for filtering.
''
''Ramsekar.K    07-Dec-15     Alignment Issue. Print Button Click - Validation Alert. 
''
''Surendar.R    23-Sep-16     Revisit
''
''Nishanthi     10-Aug-17     ClientSide Conversion
''
''Sangeetha M   01-Dec-2020   RDF to New technology conversion
''
''Sangeetha M   15-Dec-2020   Changed the function call for report new technology conversion
''=======================================================================
Imports System.Web.Services
Imports System.Collections.Generic
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports ASPPDFLib

Partial Class Bill_PrintAutoBill
    Inherits System.Web.UI.Page
    Dim Report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Not Page.IsPostBack Then
            GetBlobDirectory()
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBatchBill(ByVal SortExpression As String, ByVal BillHdrId As String, ByVal desc As String, ByVal BatchDate As String) As System.Collections.Generic.IList(Of BillBatchFind)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_BillFind As New BillBatchFind
        Dim BillFindList As New System.Collections.Generic.List(Of BillBatchFind)
        Dim query As String
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim whereCond As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_BillFind = New BillBatchFind
            l_BillFind.ErrMsg = "Session Expired"
            BillFindList.Add(l_BillFind)
            Return BillFindList
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        SortExpression = " ORDER BY " & If(SortExpression = String.Empty, " BillbchID  DESC ", SortExpression)

        If BillHdrId <> "" Then
            whereCond = "AND bpb.Bil_bch_id  like ('" & Trim(BillHdrId) & "%' )"
        End If
        If desc <> "" Then
            whereCond = whereCond + "AND  UPPER(bpb.description)  like('" & UCase(Trim(desc)) & "%' )"
        End If
        If BatchDate <> "" Then
            whereCond = whereCond + "AND bpb.bil_bch_date = '" & Trim(BatchDate) & "'"
        End If

        Try
            con.Open()

            query = "  SELECT " & _
                            "   bpb.bil_bch_id              BillbchID " & _
                            " , bpb.description             DataDesc " & _
                            " , bpb.status                  Status  " & _
                            " , bpb.bil_bch_date            BatchDate " & _
                    " FROM " & _
                            "   bill_print_batches bpb " & _
                    " WHERE " & _
                            "   bpb.Status = 'NEW' " & _
                                whereCond & SortExpression.ToUpper

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each drPortal As DataRow In ds.Tables(0).Rows
                l_BillFind = New BillBatchFind
                l_BillFind.BillbchID = drPortal("BillbchID").ToString
                l_BillFind.DataDesc = drPortal("DataDesc").ToString
                l_BillFind.Status = drPortal("Status").ToString
                l_BillFind.BatchDate = Format(drPortal("BatchDate"), "dd-MMM-yy").ToUpper
                l_BillFind.ErrMsg = "SUCCESS"
                BillFindList.Add(l_BillFind)
            Next

        Catch ex As Exception
            l_BillFind = New BillBatchFind
            l_BillFind.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BillFindList.Add(l_BillFind)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return BillFindList
    End Function

    Public Class BillBatchFind
        Private _BillbchID As String
        Private _DataDesc As String
        Private _Status As String
        Private _BatchDate As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property BillbchID() As String
            Get
                Return Me._BillbchID
            End Get
            Set(ByVal value As String)
                If Me._BillbchID <> value Then
                    Me._BillbchID = value
                End If
            End Set
        End Property

        Public Property DataDesc() As String
            Get
                Return Me._DataDesc
            End Get
            Set(ByVal value As String)
                If Me._DataDesc <> value Then
                    Me._DataDesc = value
                End If
            End Set
        End Property

        Public Property BatchDate() As String
            Get
                Return Me._BatchDate
            End Get
            Set(ByVal value As String)
                If Me._BatchDate <> value Then
                    Me._BatchDate = value
                End If
            End Set
        End Property

        Public Property Status() As String
            Get
                Return Me._Status
            End Get
            Set(ByVal value As String)
                If Me._Status <> value Then
                    Me._Status = value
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

        Public Property RowCount As String
            Get
                Return _RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
    End Class


    <WebMethod(EnableSession:=True)> _
    Public Shared Function GeneratePrintBill(ByVal hfBillHdrFind As String, ByVal PageIndex As Int32, ByVal PageSize As Int32, ByVal SortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of BindBill)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_BindBill As New BindBill
        Dim l_BindBillList As New System.Collections.Generic.List(Of BindBill)
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim result As String = "SUCCESS|"
        Dim query, filterExpressionVal As String
        Dim fromRecNo, toRecNo As Integer
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_BindBill = New BindBill
            l_BindBill.ErrMsg = "Session Expired"
            l_BindBillList.Add(l_BindBill)
            Return l_BindBillList
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()

        fromRecNo = (PageIndex * PageSize) + 1
        toRecNo = fromRecNo + PageSize - 1

        SortExpression = " ORDER BY " & If(SortExpression = String.Empty, "name, bill_date DESC , bil_hdr_id ", SortExpression)

        For Each expression As GridFilterExpression In filterExpression

            If expression.ColumnUniqueName = "bil_period_start_date" Or expression.ColumnUniqueName = "bil_period_end_date" Or expression.ColumnUniqueName = "bill_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBill.GetFilterExpression(expression)

            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next
        Try
            query = " SELECT * FROM ( " &
                          " SELECT " &
                                 " q.* " &
                                 " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " &
                                 " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) RowCount " &
                          " FROM " &
                                 " (   SELECT " &
                                 "   bh.bil_hdr_id                     " &
                                 " , bh.bill_date                      " &
                                 " , g.grp_num                         " &
                                 " , g.name                            " &
                                 " , g.grp_id                          " &
                                 " , bh.bil_period_start_date          " &
                                 " , bh.bil_period_end_date            " &
                                 " , rl.rep_loc_code                   " &
                                 " , rl.rep_loc_id                     " &
                                 " , NVL(rl.bil_rate_break,'N')            bil_rate_break         " &
                                 " , NVL(rl.rep_loc_summary_flag, 'N')     rep_loc_summary_flag   " &
                     " FROM " &
                                " bill_hdrs                         bh                                          " &
                                " JOIN reporting_locations          rl  ON  ( rl.rep_loc_id = bh.rep_loc_id )   " &
                                " JOIN groups                       g   ON  ( g.grp_id = rl.grp_id )            " &
                                " JOIN bill_print_details           bpd ON  ( bpd.bil_hdr_id = bh.bil_hdr_id )  " &
                    " WHERE " &
                                " bpd.bil_bch_id = " & hfBillHdrFind & "  " &
                                " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper & SortExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_BindBill = New BindBill
                l_BindBill.bil_hdr_id = dr("bil_hdr_id").ToString
                If dr("bill_date").ToString <> "" Then
                    l_BindBill.bill_date = Format(dr("bill_date"), "MM-dd-yyyy")
                End If
                l_BindBill.grp_num = dr("grp_num").ToString
                l_BindBill.grp_id = dr("grp_id").ToString
                l_BindBill.name = dr("name").ToString
                If dr("bil_period_start_date").ToString <> "" Then
                    l_BindBill.bil_period_start_date = Format(dr("bil_period_start_date"), "MM-dd-yy")
                End If
                If dr("bil_period_end_date").ToString <> "" Then
                    l_BindBill.bil_period_end_date = Format(dr("bil_period_end_date"), "MM-dd-yy")
                End If
                l_BindBill.rep_loc_code = dr("rep_loc_code").ToString
                l_BindBill.rep_loc_id = dr("rep_loc_id").ToString
                l_BindBill.bil_rate_break = dr("bil_rate_break").ToString
                l_BindBill.rep_loc_summary_flag = dr("rep_loc_summary_flag").ToString
                l_BindBill.RowCount = dr("RowCount").ToString
                l_BindBill.ErrMsg = "SUCCESS"
                l_BindBillList.Add(l_BindBill)
            Next

        Catch ex As Exception
            l_BindBill = New BindBill
            l_BindBill.ErrMsg = ex.Message.ToString.Replace("""", "'")
            l_BindBillList.Add(l_BindBill)
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_BindBillList
    End Function

    Public Class BindBill
        Private _bil_hdr_id As String
        Private _bill_date As String
        Private _grp_num As String
        Private _name As String
        Private _bil_period_start_date As String
        Private _bil_period_end_date As String
        Private _rep_loc_code As String
        Private _rep_loc_id As String
        Private _bil_rate_break As String
        Private _rep_loc_summary_flag As String
        Private _ErrMsg As String
        Private _grp_id As String
        Private _RowCount As String

        Public Property bil_hdr_id As String
            Get
                Return Me._bil_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._bil_hdr_id <> value Then
                    Me._bil_hdr_id = value
                End If
            End Set
        End Property

        Public Property bill_date As String
            Get
                Return Me._bill_date
            End Get
            Set(ByVal value As String)
                If Me._bill_date <> value Then
                    Me._bill_date = value
                End If
            End Set
        End Property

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

        Public Property bil_period_start_date As String
            Get
                Return Me._bil_period_start_date
            End Get
            Set(ByVal value As String)
                If Me._bil_period_start_date <> value Then
                    Me._bil_period_start_date = value
                End If
            End Set
        End Property

        Public Property bil_period_end_date As String
            Get
                Return Me._bil_period_end_date
            End Get
            Set(ByVal value As String)
                If Me._bil_period_end_date <> value Then
                    Me._bil_period_end_date = value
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

        Public Property rep_loc_id As String
            Get
                Return Me._rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
                End If
            End Set
        End Property

        Public Property bil_rate_break As String
            Get
                Return Me._bil_rate_break
            End Get
            Set(ByVal value As String)
                If Me._bil_rate_break <> value Then
                    Me._bil_rate_break = value
                End If
            End Set
        End Property

        Public Property rep_loc_summary_flag As String
            Get
                Return Me._rep_loc_summary_flag
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_summary_flag <> value Then
                    Me._rep_loc_summary_flag = value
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

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBill(ByVal hfBillHdrFind As String) As String
        Dim Billdr As OracleDataReader
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()

        Try
            Dim query As String = " SELECT " &
                                                           "   bpb.Bil_bch_id               BillBchId " &
                                                           " , bpb.description              Description " &
                                                           " , bpb.Status                   Status " &
                                                           " , bpb.bil_bch_date             BatchDate " &
                                  " FROM  " &
                                                           "   bill_print_batches bpb" &
                                  " WHERE " &
                                                           "   bpb.Bil_bch_id =" & hfBillHdrFind & ""

            cmd = New OracleCommand(query, con)
            cmd = con.CreateCommand
            cmd.CommandText = query
            Billdr = cmd.ExecuteReader

            If Billdr.HasRows Then
                Billdr.Read()
                result = String.Format("{0}|{1}|{2}|{3}", "SUCCESS", Billdr("BillBchId"), Billdr("Description"), Billdr("Status"), Billdr("BatchDate"))
            End If

            Billdr.Close()

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunBillReports(ByVal paramlist As String) As String
        Dim fileName As String = ""
        Dim result As String = ""
        Dim OutFile, concatString, param As String
        Dim pdf As New PdfManager
        Dim parentDoc As IPdfDocument = pdf.CreateDocument
        Dim childDoc As IPdfDocument = pdf.CreateDocument
        Try
            For index As Integer = 0 To paramlist.Split("|").Length - 1
                param = paramlist.Split("|")(index)
                concatString = DateTime.Now.Year.ToString + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString
                fileName = "BillStatementSummary_" & concatString & ".pdf"
                childDoc = pdf.OpenDocument(HttpContext.Current.Session("blobDirectory") & param)
                parentDoc.AppendDocument(childDoc)
                parentDoc.Save(HttpContext.Current.Session("blobDirectory") & fileName)
                parentDoc = pdf.OpenDocument(HttpContext.Current.Session("blobDirectory") & fileName)
                GC.Collect()
            Next
            result = "SUCCESS" & "|" & fileName
        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        End Try
        OutFile = result

        Return OutFile
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAttFile(ByVal BatBchId As String) As String
        Dim cmd As New OracleCommand
        Dim l_sqlConnStr As New ConnString
        Dim ParmList As OracleParameter
        Dim Result As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR~Session Expired"
        End If
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            con.Open()
            cmd = New OracleCommand("TELERIK_REP_PKG.GET_PRT_BIL_FILES", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            ParmList = New OracleParameter()
            ParmList.Direction = ParameterDirection.ReturnValue
            ParmList.OracleType = OracleType.Clob
            cmd.Parameters.Add(ParmList)
            cmd.Parameters.Add("P_BIL_BCH_ID", OracleType.Number, 10).Value = IIf(BatBchId <> "", BatBchId, DBNull.Value)
            cmd.ExecuteNonQuery()
            If cmd.Parameters(0).Value.ToString() <> "" Then
                Result = "SUCCESS~" + DirectCast(cmd.Parameters(0).Value, OracleLob).Value.ToString().Trim()
            Else
                Result = "ERROR~Problem in getting file name.Please contact Administrator."
            End If

        Catch ex As Exception
            Result = "ERROR~" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return Result
    End Function

    Private Sub GetBlobDirectory()
        Dim cmd As New OracleCommand
        Dim l_sqlConnStr As New ConnString
        Dim dt As New DataTable

        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try
            con.Open()
            cmd = New OracleCommand("SELECT ecs_pkg.get_blob_dir('PORTAL') BlobPath FROM DUAL", con)

            dt.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
            cmd.ExecuteNonQuery()

            For rowIndex As Integer = 1 To dt.Rows.Count
                If Session("blobDirectory") Is Nothing Then
                    Session("blobDirectory") = dt.Rows(rowIndex - 1)("BlobPath")
                End If
            Next
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            dt.Clear()
            dt.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
