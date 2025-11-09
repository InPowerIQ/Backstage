'================================================================================================================================
' Purpose : To Bill Generate Info.

'   Who                 When           What
'' --------           -------        -------
''  Revathy          13-Oct-15        Intial
''
''  Revathy          11-Nov-15        Made changes For Filter Conditions and Model Name Changes.
''
''  Ramsekar.K       08-Dec-15        Implemented Dept Summary? flag and Inverse selection button. Fix the Alignment Issue and RadGrid Scrolling. 
''
''  Arantxa.J        19-Sep-16        Revisit

''  Nishanthi        07-Aug-17	      ClientSide Conversion
''
''  Sangeetha M      01-Apr-2020      To change oracle parameter datatype from Varchar to Char for Cloud Migration
''
''  Sangeetha M      01-Dec-2020      RDF to New technology conversion 
''
''  Sangeetha M      10-Dec-2020      Fixed the legacy report loading issue
''
''  Sangeetha M      11-Dec-2020      Added new column Batch# for rdf to new technology conversion
''
''  Sangeetha M      15-Dec-2020      Changed the function call for report new technology conversion 
'' ================================================================================================================================
Imports System.Web.Services
Imports System.Collections.Generic
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports ASPPDFLib

Partial Class Bill_PrintBill
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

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
    Public Shared Function GetPrintBill(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of PrintBillClientSide)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_PrintBill As New PrintBillClientSide
        Dim PrintBillList As New System.Collections.Generic.List(Of PrintBillClientSide)
        Dim query As String
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PrintBill = New PrintBillClientSide
            l_PrintBill.ErrMsg = "Session Expired"
            PrintBillList.Add(l_PrintBill)
            Return PrintBillList
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "name, bill_date desc,bil_hdr_id", sortExpression)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            If filterExpression <> "" Then
                con.Open()
                query = " SELECT * FROM ( " &
                          " SELECT " &
                                 " q.* " &
                                 " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                 " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) RowCount " &
                        " FROM   " &
                                 " (  SELECT  " &
                                        "   bh.bil_hdr_id " &
                                        " , bh.bill_date " &
                                        " , bh.void_reason " &
                                        " , bh.description " &
                                        " , bh.bil_typ_id " &
                                        " , bh.inv_date " &
                                        " , bh.bil_period_start_date " &
                                        " , bh.bil_period_end_date" &
                                        " , bh.bil_sta_id " &
                                        " , rl.rep_loc_code " &
                                        " , rl.rep_loc_id " &
                                        " , NVL(rl.bil_rate_break, 'N')         show_rate_breakup " &
                                        " , NVL(rl.rep_loc_summary_flag, 'N')   show_rep_loc_summary " &
                                        " , g.grp_num " &
                                        " , g.name " &
                                        " , g.grp_id " &
                                        " , pa.port_att_id  " &
                                        " , bpd.bil_bch_id  " &
                                " FROM " &
                                        " bill_hdrs                         bh " &
                                        " JOIN reporting_locations	        rl  ON  ( rl.rep_loc_id = bh.rep_loc_id ) " &
                                        " JOIN groups	                    g   ON  ( g.grp_id = rl.grp_id ) " &
                                        " JOIN portal_attachments	        pa  ON  ( pa.bil_hdr_id = bh.bil_hdr_id ) 	" &
                                        " JOIN portal_attachment_types		pt  ON  ( pa.port_att_typ_id = pt.port_att_typ_id AND pt.port_att_typ_code = 'BILL' ) " &
                                        " LEFT JOIN bill_print_details      bpd ON  ( bpd.bil_hdr_id = bh.bil_hdr_id ) " &
                                " WHERE " &
                                        " bh.bil_typ_id = bil_pkg.get_bill_bill_typ_id      " &
                                        " AND ( bh.bil_sta_id = bil_pkg.get_bil_sta_new_id  " &
                                                " OR  bh.bil_sta_id = bil_pkg.get_bil_sta_appr_id " &
                                        "     ) " &
                                  " ) q WHERE 1 = 1 " & filterExpression.ToUpper & sortExpression.ToUpper &
                   " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

                cmd = New OracleCommand(query, con)
                da.SelectCommand = cmd
                da.Fill(ds)

                For Each dr As DataRow In ds.Tables(0).Rows
                    l_PrintBill = New PrintBillClientSide
                    l_PrintBill.BIL_HDR_ID = dr("bil_hdr_id").ToString
                    l_PrintBill.VOID_REASON = dr("void_reason").ToString
                    l_PrintBill.DESCRIPTION = dr("description").ToString
                    If dr("bill_date").ToString <> "" Then
                        l_PrintBill.BILL_DATE = Format(dr("bill_date"), "MM-dd-yyyy")
                    End If
                    If dr("bil_period_start_date").ToString <> "" Then
                        l_PrintBill.BIL_PERIOD_START_DATE = Format(dr("bil_period_start_date"), "MM-dd-yy")
                    End If
                    If dr("bil_period_end_date").ToString <> "" Then
                        l_PrintBill.BIL_PERIOD_END_DATE = Format(dr("bil_period_end_date"), "MM-dd-yy")
                    End If
                    l_PrintBill.show_rate_breakup = dr("show_rate_breakup").ToString
                    l_PrintBill.show_rep_loc_summary = dr("show_rep_loc_summary").ToString
                    l_PrintBill.INV_DATE = dr("inv_date").ToString
                    l_PrintBill.BIL_STA_ID = dr("bil_sta_id").ToString
                    l_PrintBill.BIL_TYP_ID = dr("bil_typ_id").ToString
                    l_PrintBill.REP_LOC_ID = dr("rep_loc_id").ToString
                    l_PrintBill.REP_LOC_CODE = dr("rep_loc_code").ToString
                    l_PrintBill.GRP_NUM = dr("grp_num").ToString
                    l_PrintBill.NAME = dr("name").ToString
                    l_PrintBill.grp_id = dr("grp_id").ToString
                    If dr("port_att_id").ToString <> "" Then
                        l_PrintBill.port_att_id = dr("port_att_id").ToString
                    End If
                    l_PrintBill.BIL_BCH_ID = dr("bil_bch_id").ToString
                    l_PrintBill.RowCount = dr("RowCount").ToString
                    l_PrintBill.ErrMsg = "SUCCESS"
                    PrintBillList.Add(l_PrintBill)
                Next
            End If

        Catch ex As Exception
            l_PrintBill = New PrintBillClientSide
            l_PrintBill.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PrintBillList.Add(l_PrintBill)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PrintBillList
    End Function

    Public Class PrintBillClientSide
        Private _BIL_HDR_ID As String
        Private _BIL_PERIOD_START_DATE As String
        Private _BIL_PERIOD_END_DATE As String
        Private _VOID_REASON As String
        Private _DESCRIPTION As String
        Private _BIL_TYP_ID As String
        Private _BILL_DATE As String
        Private _INV_DATE As String
        Private _BIL_STA_ID As String
        Private _REP_LOC_ID As String
        Private _REP_LOC_CODE As String
        Private _GRP_NUM As String
        Private _NAME As String
        Private _grp_id As String
        Private _port_att_id As String
        Private _BIL_BCH_ID As String
        Private _RowCount As String
        Private _ErrMsg As String
        Private _show_rep_loc_summary As String
        Private _show_rate_breakup As String


        Public Property BIL_HDR_ID() As String
            Get
                Return Me._BIL_HDR_ID
            End Get
            Set(ByVal value As String)
                If Me._BIL_HDR_ID <> value Then
                    Me._BIL_HDR_ID = value
                End If
            End Set
        End Property

        Public Property BIL_PERIOD_START_DATE() As String
            Get
                Return Me._BIL_PERIOD_START_DATE
            End Get
            Set(ByVal value As String)
                If Me._BIL_PERIOD_START_DATE <> value Then
                    Me._BIL_PERIOD_START_DATE = value
                End If
            End Set
        End Property

        Public Property BIL_PERIOD_END_DATE() As String
            Get
                Return Me._BIL_PERIOD_END_DATE
            End Get
            Set(ByVal value As String)
                If Me._BIL_PERIOD_END_DATE <> value Then
                    Me._BIL_PERIOD_END_DATE = value
                End If
            End Set
        End Property

        Public Property VOID_REASON() As String
            Get
                Return Me._VOID_REASON
            End Get
            Set(ByVal value As String)
                If Me._VOID_REASON <> value Then
                    Me._VOID_REASON = value
                End If
            End Set
        End Property

        Public Property DESCRIPTION() As String
            Get
                Return Me._DESCRIPTION
            End Get
            Set(ByVal value As String)
                If Me._DESCRIPTION <> value Then
                    Me._DESCRIPTION = value
                End If
            End Set
        End Property

        Public Property BIL_TYP_ID() As String
            Get
                Return Me._BIL_TYP_ID
            End Get
            Set(ByVal value As String)
                If Me._BIL_TYP_ID <> value Then
                    Me._BIL_TYP_ID = value
                End If
            End Set
        End Property

        Public Property BILL_DATE() As String
            Get
                Return Me._BILL_DATE
            End Get
            Set(ByVal value As String)
                If Me._BILL_DATE <> value Then
                    Me._BILL_DATE = value
                End If
            End Set
        End Property

        Public Property INV_DATE() As String
            Get
                Return Me._INV_DATE
            End Get
            Set(ByVal value As String)
                If Me._INV_DATE <> value Then
                    Me._INV_DATE = value
                End If
            End Set
        End Property

        Public Property BIL_STA_ID() As String
            Get
                Return Me._BIL_STA_ID
            End Get
            Set(ByVal value As String)
                If Me._BIL_STA_ID <> value Then
                    Me._BIL_STA_ID = value
                End If
            End Set
        End Property

        Public Property REP_LOC_ID() As String
            Get
                Return Me._REP_LOC_ID
            End Get
            Set(ByVal value As String)
                If Me._REP_LOC_ID <> value Then
                    Me._REP_LOC_ID = value
                End If
            End Set
        End Property

        Public Property REP_LOC_CODE() As String
            Get
                Return Me._REP_LOC_CODE
            End Get
            Set(ByVal value As String)
                If Me._REP_LOC_CODE <> value Then
                    Me._REP_LOC_CODE = value
                End If
            End Set
        End Property

        Public Property show_rate_breakup() As String
            Get
                Return Me._show_rate_breakup
            End Get
            Set(ByVal value As String)
                If Me._show_rate_breakup <> value Then
                    Me._show_rate_breakup = value
                End If
            End Set
        End Property

        Public Property show_rep_loc_summary() As String
            Get
                Return Me._show_rep_loc_summary
            End Get
            Set(ByVal value As String)
                If Me._show_rep_loc_summary <> value Then
                    Me._show_rep_loc_summary = value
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

        Public Property port_att_id() As String
            Get
                Return Me._port_att_id
            End Get
            Set(ByVal value As String)
                If Me._port_att_id <> value Then
                    Me._port_att_id = value
                End If
            End Set
        End Property

        Public Property BIL_BCH_ID() As String
            Get
                Return Me._BIL_BCH_ID
            End Get
            Set(ByVal value As String)
                If Me._BIL_BCH_ID <> value Then
                    Me._BIL_BCH_ID = value
                End If
            End Set
        End Property

        Public Property NAME() As String
            Get
                Return Me._NAME
            End Get
            Set(ByVal value As String)
                If Me._NAME <> value Then
                    Me._NAME = value
                End If
            End Set
        End Property

        Public Property GRP_NUM() As String
            Get
                Return Me._GRP_NUM
            End Get
            Set(ByVal value As String)
                If Me._GRP_NUM <> value Then
                    Me._GRP_NUM = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function rbPrintBill(ByVal bil_hdr_id As String, ByVal mode As String, ByVal filterExpression As String) As String
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection
        Dim l_OracleConnstr As New ConnString
        Dim result As String = "SUCCESS~"
        Dim ErrMsg, replocSel As OracleParameter
        Dim l_where As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR~Session Expired"
        End If
        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()


        If mode = "ALL" Then
            l_where = " SELECT bh.bil_hdr_id " &
                                " FROM " &
                                        " bill_hdrs                 bh " &
                                        " JOIN reporting_locations	rl  ON (rl.rep_loc_id = bh.rep_loc_id) " &
                                        " JOIN groups	            g 	ON (g.grp_id = rl.grp_id) " &
                                " WHERE " &
                                        " bh.bil_typ_id = bil_pkg.get_bill_bill_typ_id " &
                                        " AND ( bh.bil_sta_id = bil_pkg.get_bil_sta_new_id " &
                                        "        OR  bh.bil_sta_id = bil_pkg.get_bil_sta_appr_id " &
                                        "     ) " & filterExpression.ToUpper
        Else
            l_where = bil_hdr_id
        End If
        Try
            Dim query As String = " DECLARE " &
                                    " l_rep_sel_bch_id      NUMBER  := 0; " &
                                " BEGIN " &
                                    " SELECT cla_prt_bat_seq.NEXTVAL INTO l_rep_sel_bch_id FROM DUAL ; " &
                                    " INSERT INTO " &
                                        " check_batch_print ( " &
                                            " prt_bat_id " &
                                            " , chk_reg_id " &
                                            " ) " &
                                        " SELECT " &
                                            "  l_rep_sel_bch_id " &
                                            " , bil_hdr_id " &
                                        " FROM " &
                                            " bill_hdrs " &
                                        " WHERE " &
                                            " bil_hdr_id IN (" & l_where & ") ; " &
                                    " :P_REP_SEL_ID := l_rep_sel_bch_id ; " &
                                    " :P_MESSAGE := 'SUCCESS' ; " &
                                " EXCEPTION " &
                                    " WHEN OTHERS THEN " &
                                        " :P_MESSAGE := 'CONTACT ADMINISTRATOR - ' || SQLERRM ; " &
                                        " ROLLBACK ; " &
                                " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            replocSel = New OracleParameter("P_REP_SEL_ID", OracleType.Char, 500)
            replocSel.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(replocSel)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            replocSel.Value = replocSel.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                If replocSel.Value <> 0 Then
                    result = String.Format("{0}~{1}", "SUCCESS", replocSel.Value)
                End If
            End If
        Catch ex As Exception
            result = String.Format("{0}~{1}", "ERROR", ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunBillReports(ByVal paramlist As String) As String
        Dim fileName As String = ""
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

            OutFile = "SUCCESS" & "|" & fileName

        Catch ex As Exception
            OutFile = "ERROR" & "|" & ex.Message.ToString.Replace("""", "'")
        End Try

        Return OutFile
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAttFile(ByVal PrtBatId As String, ByVal PortAttId As String) As String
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
            cmd.Parameters.Add("P_PRT_BAT_ID", OracleType.Number, 10).Value = IIf(PrtBatId <> "", PrtBatId, DBNull.Value)
            cmd.Parameters.Add("P_PORT_ATT_ID", OracleType.Number, 10).Value = IIf(PortAttId <> "", PortAttId, DBNull.Value)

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

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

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
End Class

