'' Purpose:  Reconciliation Action
''
'' Modification History:
'' 
''    Who             When             What
'' --------         ---------       -------------- 
'' Siddharth      22-Dec-2015          Intial
''
'' Ramsekar.K     04-Oct-2016          Revisit Page.
''
'' Ramsekar.K     08-Nov-2016          Implement F8 Option. Implement Batch Edit Option in Rad Grid. Implement Drop down Filter
''                                     Option for GrpNum and Carrier column.
''
'' Ramsekar.K     11-Nov-2016          Restrict Right Click Option. In Resolver Comment,remove ( ...) in link button.
''
'' Ramsekar.K     16-Nov-2016          Implement F3 Option. Disable View Button. Show Last Name and First Name Column in Text Box.
''
'' Ramsekar.K     28-Nov-2016          Restrict Required Field Messages while select a row, when resolver comment column is empty.
''                                     Show Selected Row Number in Rad Grid. 
''
'' Ramsekar.K     09-Dec-2016          Fix the Binding Problem while save more records.
''
'' Ramsekar.K     15-Dec-2016          Restrict Post Back while record didn't save. Show Resolved status after save record.
''
'' Ramsekar.K     22-Dec-2016          rbEligibility_Click event is changed into Pagemethod OpenEnrollmentScreen().   
''
'' Karthik        27-Dec-2016          Modified OpenWindow function to fix performance issue.
''
'' Ramsekar.K     04-Jan-2017          Fixed Scrolling Issue. Implemented Count Matching Records button to show records count. 
''
'' Ramsekar.K     24-Jan-2017          Changed to Client Side. 
''
'' Ramsekar.K     30-Jan-2017          Implemented l_clob parameter in ReconActionUpdate() vb side. 
''
'' Ramsekar.K     10-Mar-2017          As per discuss with Jambu, implemented additional where condition brh.status <> 'CANCEL' 
''                                     in GetReconcileActionRecord() and GetMatchCount(). 
''
'' Ramsekar.K     24-Mar-2017          Pass Empty value to lnkbViewReconComment and lblReconComment, while recon_comment is null.(rgReconcile_OnRowDataBound)
''
'' Ramsekar.K     30-Mar-2017          Implemented templob variable to pass clob parameter. Show Resolved status record until user requery the record.
''
'' Ramsekar.K     04-Apr-2017          Added primary key in sortexpression (GetReconcileActionRecord). Implemented style to adjust record Height.   
''
'' Madan          30-Mar-2020          Data type changed from varchar to char - Cloud Migration
''
'' Yohapriya S    01-Jul-2020          Changed Report path calling via new web service in rbAllocation for BillingStatementSummary and BillingStatementDetails Reports.
''
'' Yohapriya S    16-Oct-2020          Changed GetBillStatementSuccess() to pass single paramlist to report.
''
'' Yohapriya S    11-Dec-2020          Changed GetBillSuccess in rbViewBill_OnClientClicking() to call reports(rdf and trdx) based on the calling type. 
''
'' Yohapriya S    18-Dec-2020          To check buttontype based on the show_report_button and default_to_trdx buttons
''
'' Yohapriya S    28-Dec-2020          Added P_ADD_ID parameter in report paramlist and changed GetBillDetRepLocId() and RunBillReports() to get add_id for multiple address changes.
''
'' Nivetha P      22-Apr-2022          Added Pending status in rcbStatus ComboBox and disabled the 'NEW' status while it is in 'PENDING' status in rgReconcile_OnBatchEditOpened(). 
''===============================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data

Partial Class Reconciliation_ReconciliationAction
    Inherits System.Web.UI.Page
    Dim l_Connstr As New ConnString
    Dim wsBackstage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEmpPtyID(ByVal ssn As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim l_Connstr As New ConnString
        Dim retMsg As String = ""
        Dim p_msg, p_emp_pty_id As New OracleParameter

        Try
            con.ConnectionString = (l_Connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            query = " BEGIN " & _
                        " SELECT " & _
                            " pt.pty_id " & _
                        " INTO " & _
                            " :P_EMP_PTY_ID " & _
                        " FROM " & _
                            " parties pt " & _
                        " WHERE " & _
                            " pt.fid_ssn='" & ssn & "'" & _
                            " AND pty_pkg.pty_is_employee(pt.pty_id) = 'TRUE'; " & _
                    " :P_MESSAGE := 'SUCCESS' ;" & _
                    " EXCEPTION " & _
                        " WHEN OTHERS THEN " & _
                            ":P_MESSAGE := 'Error: ' || SQLERRM; " & _
                            " :P_EMP_PTY_ID := NULL ; " & _
                    " END ;"

            cmd = New OracleCommand(query, con)
            p_emp_pty_id = New OracleParameter("P_EMP_PTY_ID", OracleType.Number, 10)
            p_emp_pty_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(p_emp_pty_id)

            p_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            p_msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(p_msg)
            cmd.ExecuteNonQuery()

            p_msg.Value = p_msg.Value.ToString().Trim()
            If p_msg.Value.ToString = "SUCCESS" And p_emp_pty_id.Value.ToString <> "" Then
                retMsg = p_msg.Value.ToString + "|" + p_emp_pty_id.Value.ToString
            Else
                retMsg = p_msg.Value.ToString
            End If

        Catch ex As Exception
            retMsg = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retMsg
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGrpID(ByVal BillRecHdrID As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim l_Connstr As New ConnString
        Dim retMsg As String = ""
        Dim p_grp_id, p_msg As New OracleParameter

        Try
            con.ConnectionString = (l_Connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            query = " BEGIN " & _
                      " SELECT " & _
                             " g.grp_id " & _
                      " INTO " & _
                             " :P_GRP_ID " & _
                      " FROM " & _
                             " bill_reconciliation_hdrs   brh " & _
                             " , groups  g " & _
                     " WHERE " & _
                             " brh.bil_rec_hdr_id=" & BillRecHdrID & _
                             " AND g.grp_id = brh.grp_id ; " & _
                    " :P_MESSAGE := 'SUCCESS' ;" & _
                    " EXCEPTION " & _
                        " WHEN OTHERS THEN " & _
                            ":P_MESSAGE := 'Error: ' || SQLERRM; " & _
                            " :P_GRP_ID := NULL ; " & _
                    " END ;"

            cmd = New OracleCommand(query, con)
            p_grp_id = New OracleParameter("P_GRP_ID", OracleType.Number, 10)
            p_grp_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(p_grp_id)

            p_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            p_msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(p_msg)
            cmd.ExecuteNonQuery()

            p_msg.Value = p_msg.Value.ToString().Trim()
            If p_msg.Value.ToString = "SUCCESS" And p_grp_id.Value.ToString <> "" Then
                retMsg = p_msg.Value.ToString + "|" + p_grp_id.Value.ToString
            Else
                retMsg = p_msg.Value.ToString
            End If

        Catch ex As Exception
            retMsg = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retMsg
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlnID(ByVal BillRecHdrID As String, ByVal ecs_bill_date As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim l_Connstr As New ConnString
        Dim retMsg As String = ""
        Dim p_msg, p_pln_id As New OracleParameter

        Try
            con.ConnectionString = (l_Connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            query = " BEGIN " & _
                        " SELECT " & _
                            " p.pln_id " & _
                        " INTO " & _
                            " :P_PLN_ID " & _
                        " FROM " & _
                            " bill_reconciliation_hdrs brh " & _
                            " , groups g " & _
                            " , plans p " & _
                            " , plan_carriers pc " & _
                        " WHERE " & _
                            " brh.bil_rec_hdr_id=" & BillRecHdrID & _
                            " AND g.grp_id = brh.grp_id " & _
                            " AND g.grp_id = p.grp_id " & _
                            " AND pc.pln_id = p.pln_id " & _
                            " AND pc.pty_id = brh.carrier_pty_id " & _
                            " AND '" & ecs_bill_date & "' BETWEEN p.effective_date AND p.termination_date " & _
                            " AND rownum < 2 ; " & _
                    " :P_MESSAGE := 'SUCCESS' ;" & _
                    " EXCEPTION " & _
                        " WHEN OTHERS THEN " & _
                            ":P_MESSAGE := 'Error: ' || SQLERRM; " & _
                            " :P_PLN_ID := NULL ; " & _
                    " END ; "

            cmd = New OracleCommand(query, con)
            p_pln_id = New OracleParameter("P_PLN_ID", OracleType.Number, 10)
            p_pln_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(p_pln_id)

            p_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            p_msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(p_msg)
            cmd.ExecuteNonQuery()

            p_msg.Value = p_msg.Value.ToString().Trim()
            If p_msg.Value.ToString = "SUCCESS" And p_pln_id.Value.ToString <> "" Then
                retMsg = p_msg.Value.ToString + "|" + p_pln_id.Value.ToString
            Else
                retMsg = p_msg.Value.ToString
            End If

        Catch ex As Exception
            retMsg = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retMsg
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ViewBill(ByVal BillRecHdrID As String, ByVal ecs_bill_date As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_Connstr As New ConnString
        Dim p_att_count, p_bill_format, p_bill_hdr_id, p_file_name, p_msg As New OracleParameter
        Dim retMsg As String = ""

        Try
            con.ConnectionString = (l_Connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            Dim sQuery As String = " DECLARE " & _
                                             " l_port_att_id   NUMBER ; " & _
                                   " BEGIN " & _
                                        " :P_ATT_COUNT := 0 ; " & _
                                        " BEGIN " & _
                                            " SELECT " & _
                                                " DISTINCT bh.bil_hdr_id " & _
                                            " INTO " & _
                                                " :P_BIL_HDR_ID " & _
                                            " FROM   " & _
                                                " bill_reconciliation_details brd " & _
                                                " , bill_receipt_sources brs " & _
                                                " , bill_details bd " & _
                                                " , bill_hdrs bh " & _
                                                " , bill_status_types bst " & _
                                                " , bill_types bt " & _
                                            " WHERE " & _
                                                " brd.bil_rec_hdr_id =" & BillRecHdrID & _
                                                " AND brs.bil_rec_dtl_id = brd.bil_rec_dtl_id " & _
                                                " AND bd.bil_dtl_id = brs.bil_dtl_id " & _
                                                " AND bh.bil_hdr_id = bd.bil_hdr_id " & _
                                                " AND bst.bil_sta_id = bh.bil_sta_id  " & _
                                                " AND bst.bill_status_code = 'APPROVED' " & _
                                                " AND bt.bil_typ_id = bh.bil_typ_id " & _
                                                " AND bt.bil_typ_code = 'BILL' " & _
                                                " AND bh.bill_date = '" & ecs_bill_date & "' ; " & _
                                            " IF :P_BIL_HDR_ID IS NOT NULL THEN " & _
                                                " SELECT " & _
                                                        " count(*) " & _
                                                " INTO " & _
                                                        " :P_ATT_COUNT " & _
                                                " FROM " & _
                                                        " portal_attachments " & _
                                                " WHERE " & _
                                                        " bil_hdr_id = :P_BIL_HDR_ID " & _
                                                        " AND FILE_NAME LIKE '%.PDF' ; " & _
                                                " IF :P_ATT_COUNT > 0 THEN " & _
                                                    " BEGIN " & _
                                                            " SELECT " & _
                                                                        " port_att_id " & _
                                                                " INTO " & _
                                                                        " l_port_att_id " & _
                                                                " FROM " & _
                                                                        " portal_attachments " & _
                                                                " WHERE " & _
                                                                        " bil_hdr_id = :P_BIL_HDR_ID " & _
                                                                        " AND FILE_NAME LIKE '%.' || 'PDF' ; " & _
                                                    " EXCEPTION " & _
                                                                " WHEN OTHERS THEN " & _
                                                                " l_port_att_id := NULL ; " & _
                                                    " END ; " & _
                                                    " /* -- Show the attachment */ " & _
                                                    " IF l_port_att_id IS NOT NULL THEN " & _
                                                        " portal_pkg.exp_port_attachment(l_port_att_id, :P_FILE_NAME) ; " & _
                                                    " END IF ; " & _
                                              "  ELSE " & _
                                                " /* -- Get Report Orientation Format for this bill (Either Portrait/Landscape) */ " & _
                                                " :P_BILL_FORMAT := bil_pkg.find_bill_format ( :P_BIL_HDR_ID, 'N' ); " & _
                                              " END IF ;  " & _
                                            " END IF ; " & _
                                        " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := 'Error: ' || SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                                                " :P_BIL_HDR_ID := NULL ;" & _
                                                " RETURN ; " & _
                                        " END ; " & _
                                    " EXCEPTION " & _
                                                " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE :='Problem in view bill = ' || SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                                                " :P_BIL_HDR_ID := NULL ;" & _
                                                " RETURN ; " & _
                                    " END; "

            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text

            p_att_count = New OracleParameter("P_ATT_COUNT", OracleType.Number, 10)
            p_att_count.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(p_att_count)

            p_bill_format = New OracleParameter("P_BILL_FORMAT", OracleType.Char, 2000)
            p_bill_format.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(p_bill_format)

            p_bill_hdr_id = New OracleParameter("P_BIL_HDR_ID", OracleType.Number, 10)
            p_bill_hdr_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(p_bill_hdr_id)

            p_file_name = New OracleParameter("P_FILE_NAME", OracleType.Char, 2000)
            p_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(p_file_name)

            p_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            p_msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(p_msg)

            cmd.ExecuteNonQuery()

            p_bill_format.Value = p_bill_format.Value.ToString().Trim()
            p_file_name.Value = p_file_name.Value.ToString().Trim()
            p_msg.Value = p_msg.Value.ToString().Trim()

            If p_msg.Value.ToString = "" Then
                retMsg = p_msg.Value.ToString + "|" + p_att_count.Value.ToString + "|" + p_bill_format.Value.ToString + "|" + p_bill_hdr_id.Value.ToString + "|" + p_file_name.Value.ToString
            Else
                retMsg = p_msg.Value.ToString
            End If

        Catch ex As Exception
            retMsg = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retMsg
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function OpenEnrollmentScreen(ByVal SSN As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim l_Connstr As New ConnString
        Dim retMsg As String = ""
        Dim pty_id As String

        Try
            con.ConnectionString = (l_Connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            query = String.Format(" SELECT " & _
                                                     " pty.pty_id " & _
                                              " FROM " & _
                                                     " parties   pty " & _
                                             " WHERE " & _
                                                     " pty.fid_ssn= '" & SSN & "' " & _
                                                     " AND pty_pkg.pty_is_employee(pty.pty_id) = 'TRUE'  " & _
                                                     " AND pty.fid_ssn NOT LIKE '9999999%' ")

            cmd = con.CreateCommand
            cmd = New OracleCommand(query, con)
            pty_id = cmd.ExecuteScalar

            retMsg = "SUCCESS" + "|" + pty_id

        Catch ex As Exception
            retMsg = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retMsg
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        wsBackstage.ShowBlobDirFile(hfReportName.Value)
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetReconsCarrier(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND ( p.pty_num like '{0}' OR p.name LIKE '{0}' ) ", matchStr)

        If context("grp_id").ToString <> "" Then

            query = " SELECT " & _
                         " p.pty_num " & _
                         " , p.name " & _
                         " , p.pty_id " & _
                " FROM " & _
                         " parties p " & _
                " WHERE " & _
                         " p.pty_id IN " & _
                         " (SELECT " & _
                                " cpp.carrier_pty_id " & _
                          " FROM " & _
                                " carrier_premium_payments cpp " & _
                                " JOIN groups g ON ( g.grp_id = cpp.grp_id ) " & _
                          " WHERE " & _
                                " g.grp_num ='" & context("grp_num").ToString & "') " & _
                                EnterKeyCond & _
                          " ORDER BY " & _
                                " p.pty_num "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pty_num").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Clear()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetMatchCount(ByVal whereCond As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim CountQuery As String = ""
        Dim l_Connstr As New ConnString
        Dim retMsg As String = ""
        Dim Count As String

        whereCond = whereCond.Replace("brd.resolved_date", "TRUNC(brd.resolved_date)")

        Try
            con.ConnectionString = (l_Connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            CountQuery = String.Format(" SELECT " & _
                                       "    count(*) " & _
                                       " FROM " & _
                                       " 	bill_reconciliation_details brd " & _
                                       " 	JOIN bill_reconciliation_hdrs brh ON ( brh.bil_rec_hdr_id = brd.bil_rec_hdr_id ) " & _
                                       " 	LEFT JOIN bill_recon_change_codes brcc ON ( brcc.bil_rec_chg_id = brd.bil_rec_chg_id ) " & _
                                       " 	JOIN groups g ON ( g.grp_id = brh.grp_id ) " & _
                                       " 	JOIN parties p ON ( p.pty_id =  brh.carrier_pty_id ) " & _
                                       " WHERE " & _
                                       "    1 = 1 " & _
                                       "    AND brh.status <> 'CANCEL' " & _
                                            whereCond.ToUpper)

            cmd = con.CreateCommand
            cmd = New OracleCommand(CountQuery, con)
            Count = cmd.ExecuteScalar

            retMsg = "SUCCESS" + "|" + Count

        Catch ex As Exception
            retMsg = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retMsg
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetReconcileActionRecord(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal filterExpressionsAsSQL As String, ByVal sortExpressions As String, ByVal whrCondition As String) As System.Collections.Generic.IList(Of ReconcileAction)
        Dim query As String = ""
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daRecon As New OracleDataAdapter
        Dim dsRecon As New DataSet
        Dim ReconAction As New ReconcileAction
        Dim fromRecNo, toRecNo As Integer
        Dim l_sortExpressions As String
        Dim ReconActionList As New System.Collections.Generic.List(Of ReconcileAction)

        If HttpContext.Current.Session("username") Is Nothing Then
            ReconAction = New ReconcileAction
            ReconAction.ErrMsg = "Session Expired"
            ReconActionList.Add(ReconAction)
            Return ReconActionList
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & " , bil_rec_dtl_id "
        Else
            l_sortExpressions = " ORDER BY last_name, first_name desc, ecs_bill_date desc, bil_rec_dtl_id "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        filterExpressionsAsSQL = filterExpressionsAsSQL.Replace("resolved_date", "TRUNC(resolved_date)")

        Try

            query = " SELECT " & _
                    " 	r.* " & _
                    " 	, SUM(ecs_bill_amt) OVER ()                     tot_ecs_bill_amt " & _
                    " 	, SUM(ecs_received_amt) OVER ()                 tot_ecs_received_amt " & _
                    " 	, SUM(carrier_payable_amt) OVER ()              tot_carrier_payable_amt " & _
                    " FROM     " & _
                    " 	(   " & _
                    " 		SELECT     " & _
                    " 			q.*     " & _
                    " 			, Count(*) OVER()                                   HeaderCnt     " & _
                    " 			, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                    " 			, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count " & _
                    " 		FROM  	 " & _
                    " 			(   " & _
                    " 				SELECT     " & _
                    " 					brd.bil_rec_dtl_id     " & _
                    " 					, brd.last_name     " & _
                    " 					, brd.first_name     " & _
                    " 					, brd.ecs_bill_amt     " & _
                    " 					, brd.ecs_received_amt     " & _
                    " 					, brd.carrier_payable_amt     " & _
                    " 					, brd.action_resolver_comment     " & _
                    " 					, brd.user_action_status     " & _
                    " 					, brd.resolver_name     " & _
                    " 					, brd.resolved_date     " & _
                    " 					, brd.recon_comment     " & _
                    " 					, brd.ssn     " & _
                    " 					, brd.ecs_plan_type " & _
                    " 					, brd.ecs_coverage     " & _
                    " 					, brd.ecs_cobra_flag     " & _
                    " 					, brd.ecs_bill_type     " & _
                    " 					, brd.ecs_bill_period_from    " & _
                    " 					, brd.ecs_bill_period_upto  	 " & _
                    " 					, brd.user_record_action  	 " & _
                    " 					, brh.bil_rec_hdr_id 	 " & _
                    " 					, brh.ecs_bill_date  	 " & _
                    " 					, brh.ecs_paid_date 	 " & _
                    " 					, brh.status reconStatus 	 " & _
                    " 					, brh.carrier_policy_num  	 " & _
                    " 					, brh.carrier_bill_num  	 " & _
                    " 					, brh.carrier_bill_date  	 " & _
                    " 					, (SELECT brcc.bil_rec_chg_code  FROM bill_recon_change_codes 	brcc WHERE brcc.bil_rec_chg_id = brd.bil_rec_chg_id ) bil_rec_chg_code " & _
                    " 					, g.grp_num  	 " & _
                    " 					, g.name grp_name	 " & _
                    " 					, (SELECT p.pty_num FROM parties  p WHERE p.pty_id =  brh.carrier_pty_id) pty_num " & _
                    " 				FROM 	 " & _
                    " 					groups				g " & _
                    " 					JOIN bill_reconciliation_hdrs	brh	ON (g.grp_id = brh.grp_id) " & _
                    " 					JOIN bill_reconciliation_details	brd	ON (brd.bil_rec_hdr_id = brh.bil_rec_hdr_id) " & _
                    " 				WHERE   " & _
                    " 					1 = 1 " & _
                    "                   AND brh.status <> 'CANCEL' " & _
                                        whrCondition &
                    " 				ORDER BY 	 " & _
                    " 					brd.last_name  " & _
                    " 					, brd.first_name desc  	 " & _
                    " 					, brh.ecs_bill_date desc     " & _
                    " 			) q WHERE 1 = 1 " & filterExpressionsAsSQL.ToUpper &
                    " 	)r WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daRecon.SelectCommand = cmd
            daRecon.Fill(dsRecon)

            For Each drReconAction As DataRow In dsRecon.Tables(0).Rows
                ReconAction = New ReconcileAction
                ReconAction.bil_rec_dtl_id = drReconAction("bil_rec_dtl_id").ToString
                ReconAction.last_name = drReconAction("last_name").ToString
                ReconAction.first_name = drReconAction("first_name").ToString
                ReconAction.ecs_bill_amt = String.Format("{0:n2}", drReconAction("ecs_bill_amt"))
                ReconAction.ecs_received_amt = String.Format("{0:n2}", drReconAction("ecs_received_amt"))
                ReconAction.carrier_payable_amt = String.Format("{0:n2}", drReconAction("carrier_payable_amt"))
                ReconAction.action_resolver_comment = drReconAction("action_resolver_comment").ToString
                ReconAction.user_action_status = drReconAction("user_action_status").ToString
                ReconAction.resolver_name = drReconAction("resolver_name").ToString

                If drReconAction("resolved_date").ToString <> "" Then
                    ReconAction.resolved_date = Format(drReconAction("resolved_date"), "MM-dd-yyyy")
                End If

                ReconAction.recon_comment = drReconAction("recon_comment").ToString
                ReconAction.ssn = drReconAction("ssn").ToString
                ReconAction.ecs_plan_type = drReconAction("ecs_plan_type").ToString
                ReconAction.ecs_coverage = drReconAction("ecs_coverage").ToString
                ReconAction.ecs_cobra_flag = drReconAction("ecs_cobra_flag").ToString
                ReconAction.ecs_bill_type = drReconAction("ecs_bill_type").ToString

                If drReconAction("ecs_bill_period_from").ToString <> "" Then
                    ReconAction.ecs_bill_period_from = Format(drReconAction("ecs_bill_period_from"), "MM-dd-yyyy")
                End If
                If drReconAction("ecs_bill_period_upto").ToString <> "" Then
                    ReconAction.ecs_bill_period_upto = Format(drReconAction("ecs_bill_period_upto"), "MM-dd-yyyy")
                End If

                ReconAction.user_record_action = drReconAction("user_record_action").ToString
                ReconAction.bil_rec_hdr_id = drReconAction("bil_rec_hdr_id").ToString

                If drReconAction("ecs_bill_date").ToString <> "" Then
                    ReconAction.ecs_bill_date = Format(drReconAction("ecs_bill_date"), "MM-dd-yyyy")
                End If
                If drReconAction("ecs_paid_date").ToString <> "" Then
                    ReconAction.ecs_paid_date = Format(drReconAction("ecs_paid_date"), "MM-dd-yyyy")
                End If

                ReconAction.reconStatus = drReconAction("reconStatus").ToString
                ReconAction.carrier_policy_num = drReconAction("carrier_policy_num").ToString
                ReconAction.carrier_bill_num = drReconAction("carrier_bill_num").ToString

                If drReconAction("carrier_bill_date").ToString <> "" Then
                    ReconAction.carrier_bill_date = Format(drReconAction("carrier_bill_date"), "MM-dd-yyyy")
                End If

                ReconAction.bil_rec_chg_code = drReconAction("bil_rec_chg_code").ToString
                ReconAction.grp_num = drReconAction("grp_num").ToString
                ReconAction.grp_name = drReconAction("grp_name").ToString
                ReconAction.pty_num = drReconAction("pty_num").ToString
                ReconAction.tot_ecs_bill_amt = String.Format("{0:n2}", drReconAction("tot_ecs_bill_amt"))
                ReconAction.tot_ecs_received_amt = String.Format("{0:n2}", drReconAction("tot_ecs_received_amt"))
                ReconAction.tot_carrier_payable_amt = String.Format("{0:n2}", drReconAction("tot_carrier_payable_amt"))
                ReconAction.RowCount = drReconAction("HeaderCnt").ToString
                ReconAction.ErrMsg = "SUCCESS"
                ReconActionList.Add(ReconAction)
            Next

        Catch ex As Exception
            ReconAction = New ReconcileAction
            ReconAction.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ReconActionList.Add(ReconAction)
        Finally
            dsRecon.Clear()
            daRecon.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ReconActionList
    End Function

    Public Class ReconcileAction
        Private _bil_rec_dtl_id As String
        Private _last_name As String
        Private _first_name As String
        Private _ecs_bill_amt As String
        Private _ecs_received_amt As String
        Private _carrier_payable_amt As String
        Private _action_resolver_comment As String
        Private _user_action_status As String
        Private _resolver_name As String
        Private _resolved_date As String
        Private _recon_comment As String
        Private _ssn As String
        Private _ecs_plan_type As String
        Private _ecs_coverage As String
        Private _ecs_cobra_flag As String
        Private _ecs_bill_type As String
        Private _ecs_bill_period_from As String
        Private _ecs_bill_period_upto As String
        Private _user_record_action As String
        Private _bil_rec_hdr_id As String
        Private _ecs_bill_date As String
        Private _ecs_paid_date As String
        Private _reconStatus As String
        Private _carrier_policy_num As String
        Private _carrier_bill_num As String
        Private _carrier_bill_date As String
        Private _bil_rec_chg_code As String
        Private _grp_num As String
        Private _grp_name As String
        Private _pty_num As String
        Private _tot_ecs_bill_amt As String
        Private _tot_ecs_received_amt As String
        Private _tot_carrier_payable_amt As String
        Private _cnt As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property bil_rec_dtl_id() As String
            Get
                Return Me._bil_rec_dtl_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_dtl_id <> value Then
                    Me._bil_rec_dtl_id = value
                End If
            End Set
        End Property

        Public Property last_name() As String
            Get
                Return Me._last_name
            End Get
            Set(ByVal value As String)
                If Me._last_name <> value Then
                    Me._last_name = value
                End If
            End Set
        End Property

        Public Property first_name() As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property ecs_bill_amt() As String
            Get
                Return Me._ecs_bill_amt
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_amt <> value Then
                    Me._ecs_bill_amt = value
                End If
            End Set
        End Property

        Public Property ecs_received_amt() As String
            Get
                Return Me._ecs_received_amt
            End Get
            Set(ByVal value As String)
                If Me._ecs_received_amt <> value Then
                    Me._ecs_received_amt = value
                End If
            End Set
        End Property

        Public Property carrier_payable_amt() As String
            Get
                Return Me._carrier_payable_amt
            End Get
            Set(ByVal value As String)
                If Me._carrier_payable_amt <> value Then
                    Me._carrier_payable_amt = value
                End If
            End Set
        End Property

        Public Property action_resolver_comment() As String
            Get
                Return Me._action_resolver_comment
            End Get
            Set(ByVal value As String)
                If Me._action_resolver_comment <> value Then
                    Me._action_resolver_comment = value
                End If
            End Set
        End Property

        Public Property user_action_status() As String
            Get
                Return Me._user_action_status
            End Get
            Set(ByVal value As String)
                If Me._user_action_status <> value Then
                    Me._user_action_status = value
                End If
            End Set
        End Property

        Public Property resolver_name() As String
            Get
                Return Me._resolver_name
            End Get
            Set(ByVal value As String)
                If Me._resolver_name <> value Then
                    Me._resolver_name = value
                End If
            End Set
        End Property

        Public Property resolved_date() As String
            Get
                Return Me._resolved_date
            End Get
            Set(ByVal value As String)
                If Me._resolved_date <> value Then
                    Me._resolved_date = value
                End If
            End Set
        End Property

        Public Property recon_comment() As String
            Get
                Return Me._recon_comment
            End Get
            Set(ByVal value As String)
                If Me._recon_comment <> value Then
                    Me._recon_comment = value
                End If
            End Set
        End Property

        Public Property ssn() As String
            Get
                Return Me._ssn
            End Get
            Set(ByVal value As String)
                If Me._ssn <> value Then
                    Me._ssn = value
                End If
            End Set
        End Property

        Public Property ecs_plan_type() As String
            Get
                Return Me._ecs_plan_type
            End Get
            Set(ByVal value As String)
                If Me._ecs_plan_type <> value Then
                    Me._ecs_plan_type = value
                End If
            End Set
        End Property

        Public Property ecs_coverage() As String
            Get
                Return Me._ecs_coverage
            End Get
            Set(ByVal value As String)
                If Me._ecs_coverage <> value Then
                    Me._ecs_coverage = value
                End If
            End Set
        End Property

        Public Property ecs_cobra_flag() As String
            Get
                Return Me._ecs_cobra_flag
            End Get
            Set(ByVal value As String)
                If Me._ecs_cobra_flag <> value Then
                    Me._ecs_cobra_flag = value
                End If
            End Set
        End Property

        Public Property ecs_bill_type() As String
            Get
                Return Me._ecs_bill_type
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_type <> value Then
                    Me._ecs_bill_type = value
                End If
            End Set
        End Property

        Public Property ecs_bill_period_from() As String
            Get
                Return Me._ecs_bill_period_from
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_period_from <> value Then
                    Me._ecs_bill_period_from = value
                End If
            End Set
        End Property

        Public Property ecs_bill_period_upto() As String
            Get
                Return Me._ecs_bill_period_upto
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_period_upto <> value Then
                    Me._ecs_bill_period_upto = value
                End If
            End Set
        End Property

        Public Property user_record_action() As String
            Get
                Return Me._user_record_action
            End Get
            Set(ByVal value As String)
                If Me._user_record_action <> value Then
                    Me._user_record_action = value
                End If
            End Set
        End Property

        Public Property bil_rec_hdr_id() As String
            Get
                Return Me._bil_rec_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_hdr_id <> value Then
                    Me._bil_rec_hdr_id = value
                End If
            End Set
        End Property

        Public Property ecs_bill_date() As String
            Get
                Return Me._ecs_bill_date
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_date <> value Then
                    Me._ecs_bill_date = value
                End If
            End Set
        End Property

        Public Property ecs_paid_date() As String
            Get
                Return Me._ecs_paid_date
            End Get
            Set(ByVal value As String)
                If Me._ecs_paid_date <> value Then
                    Me._ecs_paid_date = value
                End If
            End Set
        End Property

        Public Property reconStatus() As String
            Get
                Return Me._reconStatus
            End Get
            Set(ByVal value As String)
                If Me._reconStatus <> value Then
                    Me._reconStatus = value
                End If
            End Set
        End Property

        Public Property carrier_policy_num() As String
            Get
                Return Me._carrier_policy_num
            End Get
            Set(ByVal value As String)
                If Me._carrier_policy_num <> value Then
                    Me._carrier_policy_num = value
                End If
            End Set
        End Property

        Public Property carrier_bill_num() As String
            Get
                Return Me._carrier_bill_num
            End Get
            Set(ByVal value As String)
                If Me._carrier_bill_num <> value Then
                    Me._carrier_bill_num = value
                End If
            End Set
        End Property

        Public Property carrier_bill_date() As String
            Get
                Return Me._carrier_bill_date
            End Get
            Set(ByVal value As String)
                If Me._carrier_bill_date <> value Then
                    Me._carrier_bill_date = value
                End If
            End Set
        End Property

        Public Property bil_rec_chg_code() As String
            Get
                Return Me._bil_rec_chg_code
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_chg_code <> value Then
                    Me._bil_rec_chg_code = value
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

        Public Property grp_name() As String
            Get
                Return Me._grp_name
            End Get
            Set(ByVal value As String)
                If Me._grp_name <> value Then
                    Me._grp_name = value
                End If
            End Set
        End Property

        Public Property pty_num() As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
                End If
            End Set
        End Property

        Public Property tot_ecs_bill_amt() As String
            Get
                Return Me._tot_ecs_bill_amt
            End Get
            Set(ByVal value As String)
                If Me._tot_ecs_bill_amt <> value Then
                    Me._tot_ecs_bill_amt = value
                End If
            End Set
        End Property

        Public Property tot_ecs_received_amt() As String
            Get
                Return Me._tot_ecs_received_amt
            End Get
            Set(ByVal value As String)
                If Me._tot_ecs_received_amt <> value Then
                    Me._tot_ecs_received_amt = value
                End If
            End Set
        End Property

        Public Property tot_carrier_payable_amt() As String
            Get
                Return Me._tot_carrier_payable_amt
            End Get
            Set(ByVal value As String)
                If Me._tot_carrier_payable_amt <> value Then
                    Me._tot_carrier_payable_amt = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ReconActionUpdate(ByVal ReconActionXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = trans
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(ReconActionXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            Dim UpdateQuery As String = " DECLARE" & _
                                            " l_clob                CLOB ; " & _
                                            " BEGIN " & _
                                                "   DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ; " & _
                                                "   l_clob := :P_BILL_REC_DTLS ; " & _
                                                    " FOR bill_rec IN  " & _
                                                        " ( " & _
                                                        " SELECT " & _
                                                        "   backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X),'/BILL_DTLS/ACT_RES_CMT')))    action_resolver_comment " & _
                                                        "   , TRIM(EXTRACTVALUE(VALUE(X),'/BILL_DTLS/USR_ACT_STAT'))                                    user_action_status " & _
                                                        "   , TRIM(EXTRACTVALUE(VALUE(X),'/BILL_DTLS/REC_DTL_ID'))                                      bil_rec_dtl_id " & _
                                                        " FROM " & _
                                                        "   TABLE(XMLSEQUENCE(XMLTYPE(l_clob).extract('/BILL_RECON_DTLS/BILL_DTLS')))         X	 " & _
                                                        " ) " & _
                                                    " LOOP " & _
                                                        " UPDATE " & _
                                                        "   bill_reconciliation_details " & _
                                                        " SET  " & _
                                                        "   action_resolver_comment = bill_rec.action_resolver_comment " & _
                                                        "   , user_action_status = bill_rec.user_action_status " & _
                                                        " WHERE " & _
                                                        "   bil_rec_dtl_id = bill_rec.bil_rec_dtl_id ; " & _
                                                    " END LOOP; " & _
                                                    " :P_MESSAGE := 'SUCCESS' ; " & _
                                               " EXCEPTION " & _
                                                    " WHEN OTHERS THEN " & _
                                                    "   :P_MESSAGE := 'ERROR IN UPD_BILL_REC_DTLS -  ' || SQLERRM; " & _
                                                    " ROLLBACK ; " & _
                                               " END; "

            cmd = New OracleCommand(UpdateQuery, con)
            cmd.Parameters.Add("P_BILL_REC_DTLS", OracleType.Clob).Value = templob

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            result = ErrMsg.Value.ToString().Trim()

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunBillReports(ByVal reportname As String, ByVal paramlist As String, ByVal destformat As String) As String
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
            cmd.Parameters.Add("P_CENSUS_BREAKUP", OracleType.VarChar, 1).Value = "Y"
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
        Result = address_ID + "^" + DetailResult + "^" + bil_hdr_id
        Return Result
    End Function
End Class
