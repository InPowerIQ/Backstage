'================================================================================================================================
' Purpose : To Approve Bill.

'   Who             When           What
'' --------        -------        -------
''  Bala          31-Aug-15        Intial
''  Revathy       02-Nov-2015      Added Page unload For connection pool.
''  Revathy       11-Nov-2015      Changes Done for Filter Conditions.
''  Ramsekar.K    03-Dec-2015      Inverse Selection Button Implemented. hfView Button removed. Implemented Validation message.
''  Saravanan     19-Sep-2016      Revisit
''  Santhi        14-Mar-2017      Changed Period Start Date and Period End Date column as 'GridDateTimeColumn'
''  Nishanthi.D   20-Jul-2017      ClientSide Conversion
''  Nishanthi.D   14-Sep-2017      To Change the GridCreated function  
''  Sangeetha M   01-Apr-2020      To change oracle parameter datatype from Varchar to Char for Cloud Migration
''  Yohapriya S   19-Jun-2020      Changed Report path calling via new web service in rbAllocation for BillingStatementSummary and BillingStatementDetails.
''  Yohapriya S   16-Oct-2020      Changed GetBillStatementSuccess() to pass single paramlist to report.
''  Yohapriya S   11-Dec-2020      Changed rbView_OnClientClicking to call reports(rdf and trdx) based on the calling type.
''  Yohapriya S   18-Dec-2020      To check buttontype based on the show_report_button and default_to_trdx buttons
''  Yohapriya S   28-Dec-2020      Added P_ADD_ID parameter in report paramlist and changed GetBillDetRepLocId() and RunBillReports() to get add_id for multiple address changes.
''================================================================================================================================
Imports System.Collections.Generic
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports System.Data.OracleClient.OracleLob

Partial Class Bill_ApproveBill
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbCancelBill.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetApproveBill(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of BillApproveBillClientSide)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String
        Dim l_ApproveBil As BillApproveBillClientSide
        Dim ApproveBillList As New System.Collections.Generic.List(Of BillApproveBillClientSide)
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ApproveBil = New BillApproveBillClientSide
            l_ApproveBil.ErrMsg = "Session Expired"
            ApproveBillList.Add(l_ApproveBil)
            Return ApproveBillList
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " bil_period_start_date desc, bil_period_end_date desc, bil_hdr_id ", sortExpression)


        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            If filterExpression <> "" Then
                con.Open()
                query = " SELECT * FROM ( " & _
                          " SELECT " & _
                                 " q.* " & _
                                 " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " & _
                                 " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) RowCount " & _
                        " FROM   " & _
                                 " (  SELECT " & _
                                        "   bh.approval_pending_flag " & _
                                        " , bh.bil_hdr_id " & _
                                        " , bh.bil_period_start_date " & _
                                        " , bh.bil_period_end_date" & _
                                        " , bh.void_reason " & _
                                        " , bh.description " & _
                                        " , bh.memo " & _
                                        " , bh.bil_typ_id " & _
                                        " , bh.bill_date " & _
                                        " , bh.inv_date " & _
                                        " , bh.bil_sta_id " & _
                                        " , rl.rep_loc_code " & _
                                        " , rl.rep_loc_id " & _
                                        " , g.grp_num " & _
                                        " , g.grp_id " & _
                                " FROM " & _
                                        " bill_hdrs     bh " & _
                                        " JOIN reporting_locations	rl ON (rl.rep_loc_id = bh.rep_loc_id) " & _
                                        " JOIN groups	g 	ON (g.grp_id = rl.grp_id) " & _
                                " WHERE " & _
                                        " bh.bil_typ_id = bil_pkg.get_bill_bill_typ_id " & _
                                        " AND bh.bil_sta_id = bil_pkg.get_bil_sta_new_id " & _
                                " ) q WHERE 1 = 1 " & filterExpression.ToUpper & sortExpression.ToUpper & _
                   " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

                cmd = New OracleCommand(query, con)
                da.SelectCommand = cmd
                da.Fill(ds)

                For Each dr As DataRow In ds.Tables(0).Rows
                    l_ApproveBil = New BillApproveBillClientSide
                    l_ApproveBil.APPROVAL_PENDING_FLAG = dr("approval_pending_flag").ToString
                    l_ApproveBil.BIL_HDR_ID = dr("bil_hdr_id").ToString
                    l_ApproveBil.REP_LOC_CODE = dr("rep_loc_code").ToString
                    If dr("bil_period_start_date").ToString <> "" Then
                        l_ApproveBil.BIL_PERIOD_START_DATE = Format(dr("bil_period_start_date"), "MM-dd-yy")
                    End If
                    If dr("bil_period_end_date").ToString <> "" Then

                        l_ApproveBil.BIL_PERIOD_END_DATE = Format(dr("bil_period_end_date"), "MM-dd-yy")
                    End If
                    l_ApproveBil.VOID_REASON = dr("void_reason").ToString
                    l_ApproveBil.DESCRIPTION = dr("description").ToString
                    l_ApproveBil.MEMO = dr("memo").ToString
                    l_ApproveBil.INV_DATE = dr("inv_date").ToString
                    l_ApproveBil.BIL_STA_ID = dr("bil_sta_id").ToString
                    l_ApproveBil.REP_LOC_ID = dr("rep_loc_id").ToString
                    l_ApproveBil.GRP_NUM = dr("grp_num").ToString
                    l_ApproveBil.grp_id = dr("grp_id").ToString
                    l_ApproveBil.RowCount = dr("RowCount").ToString
                    l_ApproveBil.ErrMsg = "SUCCESS"
                    ApproveBillList.Add(l_ApproveBil)
                Next
            End If

        Catch ex As Exception
            l_ApproveBil = New BillApproveBillClientSide
            l_ApproveBil.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ApproveBillList.Add(l_ApproveBil)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return ApproveBillList
    End Function

    Public Class BillApproveBillClientSide
        Private _APPROVAL_PENDING_FLAG As String
        Private _BIL_HDR_ID As String
        Private _BIL_PERIOD_START_DATE As String
        Private _BIL_PERIOD_END_DATE As String
        Private _VOID_REASON As String
        Private _DESCRIPTION As String
        Private _MEMO As String
        Private _BIL_TYP_ID As String
        Private _BILL_DATE As String
        Private _INV_DATE As String
        Private _BIL_STA_ID As String
        Private _REP_LOC_ID As String
        Private _GRP_NUM As String
        Private _grp_id As String
        Private _RowCount As String
        Private _ErrMsg As String
        Private _REP_LOC_CODE As String


        Public Property APPROVAL_PENDING_FLAG() As String
            Get
                Return Me._APPROVAL_PENDING_FLAG
            End Get
            Set(ByVal value As String)
                If Me._APPROVAL_PENDING_FLAG <> value Then
                    Me._APPROVAL_PENDING_FLAG = value
                End If
            End Set
        End Property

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

        Public Property MEMO() As String
            Get
                Return Me._MEMO
            End Get
            Set(ByVal value As String)
                If Me._MEMO <> value Then
                    Me._MEMO = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageApproveBill(ByVal bil_hdr_id As String, ByVal approval_pending_flag As String, ByVal memo As String) As String
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim bilhdrid As New OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            query = " BEGIN " & _
                            " IF :P_BIL_HDR_ID IS NOT NULL THEN " & _
                                 " UPDATE " & _
                                             " bill_hdrs " & _
                                 " SET " & _
                                             " approval_pending_flag = :P_APPROVAL_PENDING_FLAG " & _
                                             " , memo = :P_MEMO " & _
                                 " WHERE " & _
                                             "   bil_hdr_id = :P_BIL_HDR_ID ; " & _
                            " END IF ; " & _
                                 " :P_MESSAGE := 'SUCCESS' ;" & _
                                 " EXCEPTION " & _
                                 " WHEN OTHERS THEN " & _
                                 " :P_MESSAGE := 'Error in updating bill_hdrs - ' || SQLERRM ; " & _
                                 " ROLLBACK ; " & _
                     " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            bilhdrid = New OracleParameter("P_BIL_HDR_ID", OracleType.Number, 10)
            bilhdrid.Direction = ParameterDirection.InputOutput

            If bil_hdr_id = "" Then
                bilhdrid.Value = DBNull.Value
            Else
                bilhdrid.Value = bil_hdr_id
            End If
            cmd.Parameters.Add(bilhdrid)
            cmd.Parameters.Add("P_APPROVAL_PENDING_FLAG", OracleType.VarChar, 1).Value = approval_pending_flag
            cmd.Parameters.Add("P_MEMO", OracleType.VarChar, 255).Value = memo
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS|" + bilhdrid.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result

    End Function


    <WebMethod(EnableSession:=True)> _
    Public Shared Function GeneraterbApprove(ByVal bil_hdr_id As String, ByVal mode As String, ByVal filterExpression As String) As String
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String
        Dim whereCondition As String = ""
        Dim ErrMsg As OracleParameter
        Dim result As String = "SUCCESS_"
        Dim l_where As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()

        If mode = "ALL" Then
            l_where = " SELECT bh.bil_hdr_id " & _
                                " FROM " & _
                                        " bill_hdrs                 bh " & _
                                        " JOIN reporting_locations	rl  ON (rl.rep_loc_id = bh.rep_loc_id) " & _
                                        " JOIN groups	            g 	ON (g.grp_id = rl.grp_id) " & _
                                " WHERE " & _
                                        " bh.bil_typ_id = bil_pkg.get_bill_bill_typ_id " & _
                                        " AND bh.bil_sta_id = bil_pkg.get_bil_sta_new_id " & _
                                        " AND  bh.approval_pending_flag = 'N'  " & filterExpression.ToUpper

        Else
            l_where = bil_hdr_id
        End If

        Try

            query = " BEGIN " & _
                        "   FOR rec IN ( " & _
                        "       SELECT bil_hdr_id " & _
                        "       FROM bill_hdrs " & _
                        "       WHERE bil_hdr_id IN ( " & l_where & " ) " & _
                        "   )" & _
                        "   LOOP      " & _
                        "       bil_pkg.approve_bill(P_BIL_HDR_ID => rec.bil_hdr_id); " & _
                        "       COMMIT ;  " & _
                        "   END LOOP; " & _
                    " :P_MESSAGE := 'SUCCESS'; " & _
                    " EXCEPTION " & _
                        " WHEN OTHERS THEN " & _
                            " :P_MESSAGE := 'CONTACT ADMINISTRATOR-'|| SQLERRM; " & _
                            " ROLLBACK ; " & _
                    " END; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR_" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR" + "_" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result

    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunBillReports(ByVal paramlist As String, ByVal reportname As String, ByVal destformat As String) As String
        Dim Param As String = ""
        Dim result As String = ""
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        For i As Integer = 0 To paramlist.Split("^").Length - 1
            If result = "" Then
                Param = paramlist.Split("^")(i)
                OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportname, Param, destformat)
                result = OutFileName.Split("|")(1)
            Else
                Param = paramlist.Split("^")(i)
                OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportname, Param, destformat)
                result = result + "|" + OutFileName.Split("|")(1)
            End If
        Next

        If result.Contains("|") Then
            result = ReportsWSObj.GetPDFAttachments(result, HttpContext.Current.Session("blob_dir"), "BillingStatementSummary")
        End If
        result = "SUCCESS|" + result
        Return result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBillDetRepLocId(ByVal bil_hdr_id As String) As String
        Dim cmd As New OracleCommand
        Dim l_sqlConnStr As New ConnString
        Dim ParmList As OracleParameter
        Dim address_ID As String = ""
        Dim DetailResult As String = ""
        Dim Result As String = ""

        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            con.Open()
            cmd = New OracleCommand("TELERIK_REP_PKG.GET_EMP_CEN_REP_LOC", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            ParmList = New OracleParameter()
            ParmList.Direction = ParameterDirection.ReturnValue
            ParmList.OracleType = OracleType.Clob
            cmd.Parameters.Add(ParmList)
            cmd.Parameters.Add("P_BILL_TYPE", OracleType.VarChar, 10).Value = "BILL"
            cmd.Parameters.Add("P_BIL_HDR_ID", OracleType.Number, 10).Value = bil_hdr_id
            cmd.ExecuteNonQuery()
            If cmd.Parameters(0).Value.ToString() <> "" Then
                DetailResult = DirectCast(cmd.Parameters(0).Value, OracleLob).Value.ToString().Trim()
            End If

        Catch ex As Exception
            DetailResult = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Try
            con.Open()
            cmd = New OracleCommand("TELERIK_REP_PKG.GET_REP_LOC_ADD_LIST", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            ParmList = New OracleParameter()
            ParmList.Direction = ParameterDirection.ReturnValue
            ParmList.OracleType = OracleType.Clob
            cmd.Parameters.Add(ParmList)
            cmd.Parameters.Add("P_BIL_HDR_ID", OracleType.Number, 10).Value = bil_hdr_id
            cmd.ExecuteNonQuery()
            If cmd.Parameters(0).Value.ToString() <> "" Then
                address_ID = DirectCast(cmd.Parameters(0).Value, OracleLob).Value.ToString().Trim()
            End If

        Catch ex As Exception
            address_ID = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Result = address_ID + "^" + DetailResult
        Return Result
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

End Class
