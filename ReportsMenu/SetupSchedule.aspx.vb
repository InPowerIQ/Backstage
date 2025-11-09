'=====================================================================================
'' Purpose : To Setup Schedule for send Reports

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            11-JUL-2016           Initial
''
''  Saranya. A           03-Oct-2016           To add validation and view report
''
''  Saranya. A           24-Oct-2016           Implement F8 Short cut key
''
''  Prem Kuma K.K.       16-Nov-2016           Date filter changed
''
''  Karthik              14-Dec-2016           Implemented F3 and F4 option.
''
''  Nandhinidevi         20-Dec-2016           Filter the Records By Using ComboBox.
''
''  Balkis               29-Dec-2016           Fixed the issue while filtering bank and frequency dropdown.
''
''  Nandhinidevi         25-Jan-2017           In GroupNum Column, filter the Records by using WsBackStage(GetGroups).
''
''  Nandhinidevi         02-Feb-2017           Fix the issue in filter columns .
''
''  Poorna K             02-15-2017            Adjust width and make Uppercase in Send By and Email Subject textbox.
''
''  Poorna K             02-22-2017            Adjust the Grid Columns
''  
''  Poorna K             03-08-2017            Changed Default Page Size to 100
''  
''  Poorna K             03-10-2017            In GetScheduleReports function, Recipient Name column is directly taken from Parties table.
''
''  Poorna K             03-28-2017            Added Paging in rgSchStatus grid.
''
''  R.MANOHARAN          06-12-2017            Change script function getFilterExpression for effetive date and termination date
''
''  Poorna K             03-17-2017            Implemented BatchEdit,f3,f4 in rgSetupSchedule grid
''
''  Poorna K             09-20-2017            Show entire records for group in rcbGrpNum combobox.
''
''  Poorna K             09-25-2017            To increase the row height.
''  
''  Poorna K             10-16-2017            On f4, populate the records in radwindow and generate report for "REINS_HEADCOUNT"
''
''  Poorna K             10-20-2017            Added F4 caption.
''
''  Poorna K             10-23-2017            Hide F4 caption for View Schedule.
''
''  Poorna K             10-24-2017            Show Forms on clicking Add.
''
'' Kamatchi              02-09-2018            Align the GetSchedule button on the top 
''
''  Poorna K             02-13-2018            In imgViewSch_OnClientClick, ReportFormat for CHK_RECON report is changed to DELIMITEDDATA_ONLY.
''
''  Poorna K             02-13-2018            In imgViewSch_OnClientClick, ReportFormat for CHK_REG report is changed to DELIMITEDDATA_ONLY.
''
''  Poorna K             02-13-2018            Revert the previous changes for CHK_REG report format.
''
''  Poorna K             02-14-2018            In imgViewSch_OnClientClick, ReportFormat for CHK_REG report is changed to DELIMITEDDATA_ONLY.
''
''  Poorna K             02-14-2018            In imgViewSch_OnClientClick, ReportFormat for CHK_REG report is changed to DELIMITEDDATA+DELIMITED_HDR=NO.
''
''  Poorna K             02-16-2018            In imgViewSch_OnClientClick, Removed ReportFormat(DELIMITEDDATA+DELIMITED_HDR=NO) for CHK_REG report
''
''  Kamatchi M           03-01-2018            Removed context["grp_id"] in rcbGrpNum_OnClientItemsRequesting and removed MarkFirstMatch,Filter in rcbGroup.
''
''  Poorna K             03-12-2018            In imgViewSch_OnClientClick, pass value of rep_loc_id to the report only if rep_by_loc_flg is 'Y'
''
''  Kamatchi M           03-13-2018            Added New  Magnify Button{imgbtnFind}and RadWindow{rwGroups} and radGrid{rgFindGroup} to filter Group list and
'                                              Removed the radcombobox {rcbgrpnum} in edititemtemplate of rgSetupSchedule
''
'' Priyanka C.S.        03-22-2018             Added p_from_date, p_to_date parameter in CBR_ENROLL report.
''
'' Poorna K              04-02-2018            Reduce the size of some columns in grid(rgSetupSchedule).
''
'' Nandhinidevi          06-15-2018            Implement CHK_EOB Report.
'' 
'' Surya K               02-20-2020            Implement for CLAIM_DETAIL_BY_EMP Report
''
'' Surya K              02-26-2020             Fixed Empty File Issue in CHK_REG Report
''
'' Pavithra K           03-03-2020             Added Show Inactive Checkbox in tblSetupSchedule
''
'' Divya V              07-Apr-2020            Cloud Migration - Changed Varchar As Char With size 2000
''
'' Monica V K           05-06-2020             To include future records in GetScheduleReports function
''
'' Muthukaalai G,       05-06-2020             Added calling_type column and RunSetupScheduleReport method for Schedule Report Change
'' Monica V K                                  Changed date format in AppendScheduleXML() based on the Browser
''
'' Monica V K           07-22-2020             Schedule report change for CBR_DISBURSEMENT_DTL report
''
'' Monica V K           08-12-2020             To filter output type based on allow_pdf_flag and allow_excel_flag columns
''
'' Kowsalya L           09-03-2020             Schedule report change for CBR_NOTIFY report
''
'' Kowsalya L           09-11-2020             Schedule report change for FLEX_RED report
''
'' Muthukaalai G,       09-11-2020             Schedule report change for CBR_PYM_BRK, CBR_TERM, CBR_QUALIFY and CBR_ENROLL reports
'' Monica V K, Haris
''
'' Abinaya B            09-22-2020             Schedule report change for FLEX_QTLY_SUMM report.
''
'' Divyaeswari R        10-02-2020             Rdf to Trdx Conversion for COMP_CHK_REG report.
''
'' Kavitha N            11-02-2020             Schedule report change for CHK_REG report.
''
'' Yohapriya S,         11-04-2020             Schedule report change for REINS_HEADCOUNT, SPEC_SUMM reports.
'' Sruthi V
''
'' ArunPrasad           11-05-2020             Schedule report change for AGG_SUMM report.
''
'' Kiruthiga S          11-19-2020             Schedule report change for CLAIM_DETAIL_BY_EMP report.
''
'' Deepika G            11-20-2020              Schedule report change for CHK_RECON report.
''
'' Sruthi V             12-10-2020             Schedule report change for CHK_EOB report.
''
'' Yohapriya S          14-Dec-2020            Schedule report changes for BILL_GEN reports.
''
'' Yohapriya S          29-Dec-2020            Added P_ADD_ID parameter in report paramlist and changed RunSetupScheduleReport() and GetBillRepLocId() for multiple address changes in BILL_GEN reports.
''
'' Yogeshkumar KG       04-Jun-2021            Added ReportsWSObj.Timeout = "600000" in RunSetupScheduleReport for operation timed out issue.

'' AjayPandian S        23-Feb-2024            Changed column name Sent By to Sender Email, Contact Info to Recipient Email in rgSetupSchedule Grid and rwScheduleSave Window
'=====================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic
Imports ReportsWS

Partial Class ReportsMenu_SetupSchedule
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If

        If Request("Context") = "View" Then
            rgSetupSchedule.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            rgSetupSchedule.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            hfSchView.Value = Request("Context")
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsReportClaims.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbSchCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetScheduleReports(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExp As String, ByVal filterExplist As String, ByVal cbInactive As String) As System.Collections.Generic.IList(Of ScheduleReport)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim ScheduleReport As New ScheduleReport
        Dim query As String = String.Empty
        Dim sortExpression As String
        Dim ScheduleReportList As New System.Collections.Generic.List(Of ScheduleReport)
        Dim fromRecNo, toRecNo As Integer
        Dim whereCond As String = " "

        If HttpContext.Current.Session("username") Is Nothing Then
            ScheduleReport = New ScheduleReport
            ScheduleReport.ErrMsg = "Session Expired"
            ScheduleReportList.Add(ScheduleReport)
            Return ScheduleReportList
        End If

        If cbInactive = "FALSE" Then
            whereCond = " AND " &
                        " ( " &
                        "       (TRUNC(SYSDATE) BETWEEN TRUNC(q.effective_date) AND NVL(TRUNC(q.termination_date), TRUNC(SYSDATE))) " &
                        "       OR ( " &
                        "           TRUNC(q.effective_date) > TRUNC(SYSDATE) " &
                        "           AND " &
                        "           NVL(TRUNC(q.termination_date), TRUNC(q.effective_date)) > = TRUNC(q.effective_date) " &
                        "     ) " &
                        " ) "

        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        sortExpression = " ORDER BY " & If(sortExp = String.Empty, " grp_num, rep_loc_code, info,fid_ssn, pty_name, con_typ_code, inf_typ_code, sch_rep_id", sortExp & ", sch_rep_id")

        Try
            con.Open()

            query = "SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                                  " WITH sub_det AS ( " &
                                                                                " SELECT " &
                                                                                            " g.grp_num                             	grp_num " &
                                                                                            " , g.grp_id                             	grp_id " &
                                                                                            " , rl.rep_loc_code                      	rep_loc_code " &
                                                                                            " , rl.rep_loc_id                      	    rep_loc_id " &
                                                                                            " , p.fid_ssn                               fid_ssn " &
                                                                                            " , p.name || NVL2(p.suffix, ' ' || p.suffix, '') || NVL2(p.first_name, ', ' || p.first_name, '') || NVL2(p.middle_initial, ' ' || p.middle_initial, '') pty_name " &
                                                                                            " , ct.con_typ_code                       	con_typ_code " &
                                                                                            " , cit.inf_typ_code                     	inf_typ_code " &
                                                                                            " , ci.info                                 info " &
                                                                                            " , rl.description " &
                                                                                            " , g.name                                   " &
                                                                                            " , cci.con_con_id " &
                                                                                " FROM " &
                                                                                            " contact_contact_info                  cci " &
                                                                                            " JOIN contacts                         c           ON ( cci.con_id     = c.con_id  ) " &
                                                                                            " LEFT JOIN reporting_locations         rl          ON ( c.rep_loc_id   = rl.rep_loc_id  ) " &
                                                                                            " JOIN groups                           g           ON ( rl.grp_id    = g.grp_id  ) " &
                                                                                            " JOIN contact_info                     ci          ON ( cci.con_inf_id = ci.con_inf_id) " &
                                                                                            " JOIN parties                          p           ON ( p.pty_id       = ci.pty_id) " &
                                                                                            " JOIN contact_info_types               cit         ON ( cit.inf_typ_id = ci.inf_typ_id) " &
                                                                                            " JOIN contact_types                    ct          ON ( c.con_typ_id = ct.con_typ_id)  " &
                                                                                    " ) " &
                                                                       " SELECT " &
                                                                                    " usr.sch_rep_id " &
                                                                                    " , usr.rep_by_loc_flg " &
                                                                                    " , usr.bill_status_flg " &
                                                                                    " , usr.effective_date " &
                                                                                    " , usr.termination_date " &
                                                                                    " , UPPER(usr.sent_by)                  sent_by" &
                                                                                    " , usr.cc_sender_flag " &
                                                                                    " , usr.send_on_date " &
                                                                                    " , UPPER(usr.email_subject)            email_subject " &
                                                                                    " , usr.report_id " &
                                                                                    " , usr.bnk_acc_id " &
                                                                                    " , usr.des_id " &
                                                                                    " , usr.fmt_id " &
                                                                                    " , rdt.description        			    rep_des_code " &
                                                                                    " , sr.report_code                      report_code  " &
                                                                                    " , sr.report_name " &
                                                                                    " , srf.frequency   					Repfreq  " &
                                                                                    " , srf.sch_rpt_frq_id " &
                                                                                    " , rof.fmt_code        				fmt_code " &
                                                                                    " , sd.grp_num                          grp_num " &
                                                                                    " , sd.grp_id " &
                                                                                    " , sd.rep_loc_code                     rep_loc_code  " &
                                                                                    " , sd.rep_loc_id " &
                                                                                    " , sd.fid_ssn                          fid_ssn" &
                                                                                    " , sd.pty_name                         pty_name " &
                                                                                    " , sd.con_typ_code                     con_typ_code" &
                                                                                    " , sd.inf_typ_code                     inf_typ_code" &
                                                                                    " , sd.con_con_id " &
                                                                                    " , sd.info                             info" &
                                                                                    " , sd.description " &
                                                                                    " , sd.name                              " &
                                                                                    " , ba.bnk_acc_code                     bnk_acc_code" &
                                                                                    " , sr.allow_pdf_flag                   allow_pdf_flag " &
                                                                                    " , sr.allow_excel_flag                 allow_excel_flag " &
                                                                       " FROM " &
                                                                                    " user_scheduled_reports            usr  " &
                                                                                    " JOIN scheduled_reports            sr          ON ( sr.report_id = usr.report_id) " &
                                                                                    " JOIN report_output_formats		rof	        ON ( rof.fmt_id = usr.fmt_id ) " &
                                                                                    " JOIN report_destination_types  	rdt	        ON ( rdt.des_id = usr.des_id )" &
                                                                                    " JOIN sch_rpt_frequencies 		    srf	        ON ( srf.sch_rpt_frq_id = usr.sch_rpt_frq_id ) " &
                                                                                    " LEFT JOIN bank_accounts           ba          ON( ba.bnk_acc_id = usr.bnk_acc_id ) " &
                                                                                    " LEFT JOIN  sub_det              	sd      	ON ( sd.con_con_id = usr.con_con_id ) " &
                                                                        " ) q  WHERE  1 = 1 " & whereCond & filterExplist.ToUpper &
                                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                ScheduleReport = New ScheduleReport
                ScheduleReport.sch_rep_id = dr("sch_rep_id").ToString
                ScheduleReport.rep_by_loc_flg = (dr("rep_by_loc_flg").ToString = "Y")
                ScheduleReport.bill_status_flg = (dr("bill_status_flg").ToString = "Y")
                If dr("effective_date").ToString <> "" Then
                    ScheduleReport.effective_date = Format(Convert.ToDateTime(dr("effective_date").ToString), "MM-dd-yyyy")
                Else
                    ScheduleReport.effective_date = dr("effective_date").ToString
                End If

                If dr("termination_date").ToString <> "" Then
                    ScheduleReport.termination_date = Format(Convert.ToDateTime(dr("termination_date").ToString), "MM-dd-yyyy")
                Else
                    ScheduleReport.termination_date = dr("termination_date").ToString
                End If

                ScheduleReport.sent_by = dr("sent_by").ToString
                ScheduleReport.cc_sender_flag = (dr("cc_sender_flag").ToString = "Y")
                ScheduleReport.send_on_date = dr("send_on_date").ToString
                ScheduleReport.email_subject = dr("email_subject").ToString
                ScheduleReport.rep_des_code = dr("rep_des_code").ToString
                ScheduleReport.report_code = dr("report_code").ToString
                ScheduleReport.report_name = dr("report_name").ToString
                ScheduleReport.Repfreq = dr("Repfreq").ToString
                ScheduleReport.sch_rpt_frq_id = dr("sch_rpt_frq_id").ToString
                ScheduleReport.fmt_code = dr("fmt_code").ToString
                ScheduleReport.fmt_id = dr("fmt_id").ToString
                ScheduleReport.grp_num = dr("grp_num").ToString
                ScheduleReport.grp_id = dr("grp_id").ToString
                ScheduleReport.rep_loc_code = dr("rep_loc_code").ToString
                ScheduleReport.fid_ssn = dr("fid_ssn").ToString
                ScheduleReport.pty_name = dr("pty_name").ToString
                ScheduleReport.con_typ_code = dr("con_typ_code").ToString
                ScheduleReport.inf_typ_code = dr("inf_typ_code").ToString
                ScheduleReport.info = dr("info").ToString
                ScheduleReport.description = dr("description").ToString
                ScheduleReport.bnk_acc_code = dr("bnk_acc_code").ToString
                ScheduleReport.name = dr("name").ToString
                ScheduleReport.bnk_acc_id = dr("bnk_acc_id").ToString
                ScheduleReport.rep_loc_id = dr("rep_loc_id").ToString
                ScheduleReport.con_con_id = dr("con_con_id").ToString
                ScheduleReport.des_id = dr("des_id").ToString
                ScheduleReport.report_id = dr("report_id").ToString
                ScheduleReport.allow_pdf_flag = dr("allow_pdf_flag").ToString
                ScheduleReport.allow_excel_flag = dr("allow_excel_flag").ToString
                ScheduleReport.RowCount = dr("rows_count").ToString
                ScheduleReport.ErrMsg = "SUCCESS"
                ScheduleReportList.Add(ScheduleReport)
            Next
        Catch ex As Exception
            ScheduleReport = New ScheduleReport
            ScheduleReport.ErrMsg = ex.Message.Replace("""", "'")
            ScheduleReportList.Add(ScheduleReport)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ScheduleReportList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function SaveSetupSch(ByVal P_USR_SCHE_XML As String) As String
        Dim ErrMsg As OracleParameter
        Dim con As New OracleConnection
        Dim l_SqlConnStr As New ConnString
        Dim Cmd As New OracleCommand
        Dim Result As String = "SUCCESS"
        Dim Query As String = ""
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            Result = "Session Expired"
            Return Result
        End If

        Try
            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction
            Cmd = con.CreateCommand()
            Cmd.Transaction = trans
            Cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            Cmd.CommandType = CommandType.Text
            Cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            Cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(Cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(P_USR_SCHE_XML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            Cmd.Dispose()

            Query = " BEGIN " &
                            " FOR rec IN " &
                            " ( " &
                                    " SELECT " &
                                            " TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/sch_rep_id'))		        sch_rep_id " &
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/effective_date'))		effective_date " &
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/termination_date'))	    termination_date " &
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/sent_by'))		        sent_by " &
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/send_on_date'))		    send_on_date " &
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/report_id'))		    report_id " &
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/fmt_id'))		        fmt_id " &
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/con_con_id'))		    con_con_id " &
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/des_id'))		        des_id " &
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/con_inf_id'))		    con_inf_id " &
                                            " , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/email_subject')))		em_subj " &
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/bnk_acc_id'))		    bnk_acc_id " &
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/sch_rpt_frq_id'))		sch_rpt_frq_id " &
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/cc_sender_flag'))		cc_sender_flag " &
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/rep_by_loc_flg'))		rep_by_loc_flg " &
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/bill_status_flg'))		bill_status_flg " &
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/scheduled_rpt/mode'))			        sch_mode " &
                                    " FROM " &
                                            " TABLE(XMLSEQUENCE(XMLTYPE(:P_SCHEDULED_RPT_XML).extract('/user_sche_rpt/scheduled_rpt')))  X " &
                            " ) " &
                            " LOOP " &
                                    " IF rec.sch_mode = 'INSERT' THEN " &
                                            " INSERT INTO " &
                                                " user_scheduled_reports ( " &
                                                    " effective_date " &
                                                    " , termination_date " &
                                                    " , sent_by " &
                                                    " , send_on_date " &
                                                    " , report_id " &
                                                    " , fmt_id " &
                                                    " , con_con_id " &
                                                    " , des_id " &
                                                    " , con_inf_id " &
                                                    " , email_subject " &
                                                    " , bnk_acc_id " &
                                                    " , sch_rpt_frq_id " &
                                                    " , cc_sender_flag " &
                                                    " , rep_by_loc_flg " &
                                                    " , bill_status_flg " &
                                                    " , sch_rep_rep_by_loc_flg " &
                                            " ) " &
                                            " VALUES ( " &
                                                    " rec.effective_date " &
                                                    " , rec.termination_date " &
                                                    " , rec.sent_by " &
                                                    " , rec.send_on_date " &
                                                    " , rec.report_id " &
                                                    " , rec.fmt_id " &
                                                    " , rec.con_con_id " &
                                                    " , rec.des_id " &
                                                    " , rec.con_inf_id " &
                                                    " , rec.em_subj " &
                                                    " , rec.bnk_acc_id " &
                                                    " , rec.sch_rpt_frq_id " &
                                                    " , rec.cc_sender_flag " &
                                                    " , rec.rep_by_loc_flg " &
                                                    " , rec.bill_status_flg " &
                                                    " , 'N' " &
                                            " ) ; " &
                                    " ELSIF rec.sch_mode = 'UPDATE' THEN " &
                                            " UPDATE " &
                                                    " user_scheduled_reports " &
                                            " SET " &
                                                    " effective_date = rec.effective_date " &
                                                    " , termination_date = rec.termination_date " &
                                                    " , sent_by = rec.sent_by " &
                                                    " , send_on_date = rec.send_on_date " &
                                                    " , report_id = rec.report_id " &
                                                    " , fmt_id = rec.fmt_id " &
                                                    " , con_con_id = rec.con_con_id " &
                                                    " , des_id = rec.des_id " &
                                                    " , con_inf_id = rec.con_inf_id " &
                                                    " , email_subject = rec.em_subj " &
                                                    " , bnk_acc_id = rec.bnk_acc_id " &
                                                    " , sch_rpt_frq_id= rec.sch_rpt_frq_id " &
                                                    " , cc_sender_flag = rec.cc_sender_flag " &
                                                    " , rep_by_loc_flg = rec.rep_by_loc_flg " &
                                                    " , bill_status_flg = rec.bill_status_flg " &
                                            " WHERE " &
                                                    " sch_rep_id = rec.sch_rep_id ; " &
                                    " ELSIF rec.sch_mode = 'DELETE' THEN " &
                                            " DELETE FROM user_scheduled_reports WHERE sch_rep_id = rec.sch_rep_id ; " &
                                    " END IF ; " &
                            " END LOOP ; " &
                                    " :P_MESSAGE := 'SUCCESS' ; " &
                    " EXCEPTION " &
                            " WHEN OTHERS THEN " &
                                    " :P_MESSAGE := 'ERROR IN rec ' || SQLERRM ; " &
                                    " ROLLBACK ; " &
                    " END ; "

            Cmd = New OracleCommand(Query, con)
            Cmd.CommandType = Data.CommandType.Text
            Cmd.Parameters.Add("P_SCHEDULED_RPT_XML", OracleType.Clob).Value = templob
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)
            Cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                Result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")

        Finally
            Cmd.Dispose()
            con.Close()
        End Try
        Return Result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageSetupSch(ByVal l_sch_rep_id As String, ByVal effDate As String, ByVal termDate As String, ByVal sent_by As String, ByVal send_on_date As String, ByVal report_id As String, ByVal fmt_id As String, ByVal con_con_id As String, ByVal des_id As String, ByVal con_inf_id As String, ByVal email_sub As String, ByVal bnk_acc_ID As String, ByVal sch_rpt_fre_Id As String, ByVal CC_Sender_Flag As String, ByVal rep_loc_flag As String, ByVal bill_status_flag As String) As String
        Dim ErrMsg, Sch_Rep_id As OracleParameter
        Dim con As New OracleConnection
        Dim l_SqlConnStr As New ConnString
        Dim Cmd As New OracleCommand
        Dim Result As String = ""
        Dim Query As String = ""
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            Result = "ERROR|Session Expired"
            Return Result
        End If

        Try
            con.Open()
            Query = "DECLARE	" &
                            "	l_count	NUMBER ; " &
                  " BEGIN " &
                            " BEGIN " &
                            "  	/*  Validate records	*/ " &
                            "  		SELECT " &
                            "  			        COUNT(*) " &
                            "  		INTO " &
                            "  			        l_count " &
                            "  		FROM " &
                            "  			        sch_rep_allowed_frequencies " &
                            "  		WHERE " &
                            "  			        report_id = :P_REPORT_ID  " &
                            "  			        AND sch_rpt_frq_id = :P_SCH_RPT_FRQ_ID; " &
                            " EXCEPTION " &
                            "       WHEN OTHERS THEN " &
                            "       :P_MESSAGE := 'Problem in getting Scheduled Frequency - ' || SQLERRM ; " &
                            "  			RETURN ; " &
                            "  			END ; " &
                            "  		IF l_count = 0 THEN " &
                            "  			:P_MESSAGE := 'SEL_DIFF_FREQ'; " &
                            "  			RETURN ; " &
                            "  		END IF; " &
                            "  		        INSERT INTO  " &
                            "  			        user_scheduled_reports " &
                            "  		                 ( " &
                                                "  			effective_date " &
                                                "  			, termination_date " &
                                                "  			, sent_by " &
                                                "  			, send_on_date " &
                                                "  			, report_id " &
                                                "  			, fmt_id " &
                                                "  			, con_con_id " &
                                                "  			, des_id " &
                                                "  			, con_inf_id " &
                                                "  			, email_subject " &
                                                "  			, bnk_acc_id " &
                                                "  			, sch_rpt_frq_id " &
                                                "  			, cc_sender_flag " &
                                                "  			, rep_by_loc_flg " &
                                                "  			, bill_status_flg " &
                                                "  			, sch_rep_rep_by_loc_flg " &
                                                "  		) " &
                                                "  		VALUES ( " &
                                                "  			:P_EFFECTIVE_DATE " &
                                                "  			, :P_TERMINATION_DATE " &
                                                "  			, :P_SENT_BY " &
                                                "  			, :P_SEND_ON_DATE " &
                                                "  			, :P_REPORT_ID " &
                                                "  			, :P_FMT_ID " &
                                                "  			, :P_CON_CON_ID " &
                                                "  			, :P_DES_ID " &
                                                "  			, :P_CON_INF_ID " &
                                                "  			, :P_EMAIL_SUBJECT " &
                                                "  			, :P_BNK_ACC_ID " &
                                                "  			, :P_SCH_RPT_FRQ_ID " &
                                                "  			, :P_CC_SENDER_FLAG " &
                                                "  			, :P_REP_BY_LOC_FLG " &
                                                "  			, :P_BILL_STATUS_FLG " &
                                                "  			, 'N' " &
                                                "  		)  " &
                                                "   RETURNING " &
                                                        " sch_rep_id " &
                                                "   INTO " &
                                                        " :P_SCH_REP_ID ; " &
                        "  :P_MESSAGE := 'SUCCESS' ; " &
                        "  EXCEPTION " &
                            "  WHEN OTHERS THEN " &
                            "  :P_MESSAGE := 'Problem in Saving User Scheduled Reports - ' || SQLERRM ; " &
                            "  ROLLBACK ; " &
                        "  END ; "
            Cmd = New OracleCommand(Query, con)

            If effDate <> "" Then
                Cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = CDate(effDate)
            Else
                Cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            If termDate <> "" Then
                Cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = CDate(termDate)
            Else
                Cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            Cmd.Parameters.Add("P_SENT_BY", OracleType.VarChar, 60).Value = sent_by
            If send_on_date <> "" Then
                Cmd.Parameters.Add("P_SEND_ON_DATE", OracleType.Number, 5).Value = send_on_date
            Else
                Cmd.Parameters.Add("P_SEND_ON_DATE", OracleType.Number, 5).Value = DBNull.Value
            End If

            If report_id <> "" Then
                Cmd.Parameters.Add("P_REPORT_ID", OracleType.Number, 10).Value = report_id
            Else
                Cmd.Parameters.Add("P_REPORT_ID", OracleType.Number, 10).Value = DBNull.Value
            End If

            If fmt_id <> "" Then
                Cmd.Parameters.Add("P_FMT_ID", OracleType.Number, 10).Value = fmt_id
            Else
                Cmd.Parameters.Add("P_FMT_ID", OracleType.Number, 10).Value = DBNull.Value
            End If

            If con_con_id <> "" Then
                Cmd.Parameters.Add("P_CON_CON_ID", OracleType.Number, 10).Value = con_con_id
            Else
                Cmd.Parameters.Add("P_CON_CON_ID", OracleType.Number, 10).Value = DBNull.Value
            End If

            If des_id <> "" Then
                Cmd.Parameters.Add("P_DES_ID", OracleType.Number, 10).Value = des_id
            Else
                Cmd.Parameters.Add("P_DES_ID", OracleType.Number, 10).Value = DBNull.Value
            End If

            If con_inf_id <> "" Then
                Cmd.Parameters.Add("P_CON_INF_ID", OracleType.Number, 10).Value = con_inf_id
            Else
                Cmd.Parameters.Add("P_CON_INF_ID", OracleType.Number, 10).Value = DBNull.Value
            End If

            If email_sub <> "" Then
                Cmd.Parameters.Add("P_EMAIL_SUBJECT", OracleType.VarChar, 100).Value = email_sub
            Else
                Cmd.Parameters.Add("P_EMAIL_SUBJECT", OracleType.VarChar, 100).Value = DBNull.Value
            End If

            If bnk_acc_ID <> "" Then
                Cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number, 10).Value = bnk_acc_ID
            Else
                Cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number, 10).Value = DBNull.Value
            End If

            If sch_rpt_fre_Id <> "" Then
                Cmd.Parameters.Add("P_SCH_RPT_FRQ_ID", OracleType.Number, 10).Value = sch_rpt_fre_Id
            Else
                Cmd.Parameters.Add("P_SCH_RPT_FRQ_ID", OracleType.Number, 10).Value = DBNull.Value
            End If

            Cmd.Parameters.Add("P_CC_SENDER_FLAG", OracleType.VarChar, 1).Value = CC_Sender_Flag
            Cmd.Parameters.Add("P_REP_BY_LOC_FLG", OracleType.VarChar, 1).Value = rep_loc_flag
            Cmd.Parameters.Add("P_BILL_STATUS_FLG", OracleType.VarChar, 1).Value = bill_status_flag

            Sch_Rep_id = New OracleParameter("P_SCH_REP_ID", OracleType.Number, 10)
            Sch_Rep_id.Direction = ParameterDirection.InputOutput

            If l_sch_rep_id = "" Then
                Sch_Rep_id.Value = DBNull.Value
            Else
                Sch_Rep_id.Value = l_sch_rep_id
            End If

            Cmd.Parameters.Add(Sch_Rep_id)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)
            Cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                Result = "SUCCESS" + "|" + Sch_Rep_id.Value.ToString
            Else
                If ErrMsg.Value = "SEL_DIFF_FREQ" Then
                    Result = "ERROR" + "|" + "Select a different Frequency"
                Else
                    Result = "ERROR" + "|" + ErrMsg.Value.ToString
                End If

            End If

        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")

        Finally
            Cmd.Dispose()
            con.Close()
        End Try
        Return Result
    End Function

    <WebMethod(EnableSession:=True)>
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.DoesNotContain
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.StartsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format("UPPER({0}) LIKE '{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EndsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.Between
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.NotBetween
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.IsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.IsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                    Exit Select
                End If
        End Select
        Return New String(filterExpressionVal)
    End Function


    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSchStatus(ByVal SchRepID As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of SchStatus)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim SchStatus As New SchStatus
        Dim query As String = String.Empty
        Dim sortExpression As String
        Dim SchStatusList As New System.Collections.Generic.List(Of SchStatus)
        Dim filterExpressionVal As String = ""
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            SchStatus = New SchStatus
            SchStatus.ErrMsg = "Session Expired"
            SchStatusList.Add(SchStatus)
            Return SchStatusList
        End If

        'For Each expression As GridFilterExpression In filterExplist
        '    If expression.DataTypeName = "System.DateTime" Then
        '        If expression.FieldValue <> "" Then
        '            expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
        '        End If
        '    End If
        '    filterExpressionVal = GetFilterExpression(expression)
        '    If filterExpressionVal <> "" Then

        '        If l_filterExpression <> "" Then
        '            l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
        '        Else
        '            If filterExpressionVal <> "" Then
        '                l_filterExpression = " AND " + filterExpressionVal
        '            End If
        '        End If
        '    End If
        'Next

        For Each expression As GridFilterExpression In filterExplist
            If expression.ColumnUniqueName = "Sent_Date" Or expression.ColumnUniqueName = "Period_from" Or expression.ColumnUniqueName = "Period_to" Then
                If expression.FieldValue <> "" Then
                    If expression.FieldValue.IndexOf("-") < 0 Then
                        If expression.FieldValue.Length >= 6 Then
                            expression.FieldValue = expression.FieldValue.Substring(0, 2) + "-" + expression.FieldValue.Substring(2, 2) + "-" + expression.FieldValue.Substring(4)
                        End If
                    End If

                End If
            End If
            If expression.ColumnUniqueName = "Period_from" Or expression.ColumnUniqueName = "Period_to" Then
                If expression.FieldValue <> "" Then
                    If expression.FieldValue.Length = 10 Then
                        expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                        expression.FieldName = expression.ColumnUniqueName
                    Else
                        expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                        expression.FieldName = expression.ColumnUniqueName
                    End If
                End If
            End If

            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        sortExpression = " ORDER BY " & If(sortExp = String.Empty, "sch_txn_id DESC ", sortExp)

        Try
            con.Open()

            query = "SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                                        " SELECT " &
                                                                                    " Sent_Date " &
                                                                                    " , Sent_status " &
                                                                                    " , Sent_type " &
                                                                                    " , Bill_status " &
                                                                                    " , Sent_id " &
                                                                                    " , TRUNC(Period_from) Period_from " &
                                                                                    " , TRUNC(period_to) period_to " &
                                                                                    " , Sent_to " &
                                                                                    " , sch_txn_id " &
                                                                                    " , sch_rep_id " &
                                                                                    " , Calling_type" &
                                                                       " FROM " &
                                                                                    " schedule_status_view " &
                                                                      " WHERE " &
                                                                                    " sch_rep_id = " & SchRepID & " " &
                                                                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                SchStatus = New SchStatus
                SchStatus.sch_rep_id = dr("sch_rep_id").ToString
                SchStatus.Sch_txn_id = dr("sch_txn_id").ToString
                SchStatus.Sent_type = dr("Sent_type").ToString
                If dr("sent_date").ToString <> "" Then
                    SchStatus.Sent_Date = dr("Sent_Date").ToString
                Else
                    SchStatus.Sent_Date = dr("Sent_Date").ToString
                End If
                SchStatus.Sent_to = dr("Sent_to").ToString
                SchStatus.Sent_status = dr("Sent_status").ToString
                If dr("Period_from").ToString <> "" Then
                    SchStatus.Period_from = Format(Convert.ToDateTime(dr("Period_from").ToString), "MM-dd-yyyy")
                Else
                    SchStatus.Period_from = dr("Period_from").ToString
                End If
                If dr("period_to").ToString <> "" Then
                    SchStatus.Period_to = Format(Convert.ToDateTime(dr("Period_to").ToString), "MM-dd-yyyy")
                Else
                    SchStatus.Period_to = dr("Period_to").ToString
                End If
                SchStatus.Bill_status = dr("Bill_status").ToString
                SchStatus.Calling_type = dr("Calling_type").ToString
                SchStatus.Sent_id = dr("Sent_id").ToString
                SchStatus.RowCount = dr("rows_count").ToString
                SchStatus.ErrMsg = "SUCCESS"
                SchStatusList.Add(SchStatus)
            Next
        Catch ex As Exception
            SchStatus = New SchStatus
            SchStatus.ErrMsg = ex.Message.Replace("""", "'")
            SchStatusList.Add(SchStatus)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return SchStatusList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCountfrq(ByVal reportid As String, ByVal freqid As String) As Array
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim result(2) As String

        Try
            Dim count As String = " SELECT " &
                                        " count(srf.frequency) " &
                                    " FROM " &
                                        " sch_rpt_frequencies srf " &
                                    " WHERE " &
                                            " srf.sch_rpt_frq_id " &
                                                " IN ( " &
                                                    " SELECT " &
                                                        " sch_rpt_frq_id " &
                                                    " FROM " &
                                                        " sch_rep_allowed_frequencies " &
                                                    " WHERE " &
                                                        " report_id = " & reportid &
                                                        " AND srf.frequency = '" & freqid & "'" &
                                                " ) "

            Con.Open()
            cmd = New OracleCommand(count, Con)
            result(1) = cmd.ExecuteScalar.ToString
            result(0) = "SUCCESS"

        Catch ex As Exception
            result(0) = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGrpList(ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Group)
        Dim conGrp As New OracleConnection
        Dim l_OracleConnstr As New ConnString
        Dim cmdGrp As New OracleCommand
        Dim daGrp As New OracleDataAdapter
        Dim dsGrp As New DataSet()
        Dim GrpList As New System.Collections.Generic.List(Of Group)
        Dim Group As New Group
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        conGrp.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            Group = New Group
            Group.ErrMsg = "Session Expired"
            GrpList.Add(Group)
            Return GrpList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "effective_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If
            If expression.FieldName = "termination_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY grp_num "
        End If

        Try
            conGrp.Open()
            query = "SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                                        " SELECT " &
                                                                                " cci.con_con_id " &
                                                                                " , ci.info " &
                                                                                " , cit.inf_typ_code " &
                                                                                " , p.first_name " &
                                                                                " , p.fid_ssn " &
                                                                                " , p.name " &
                                                                                " , rl.rep_loc_code " &
                                                                                " , rl.Description  RepDesc" &
                                                                                " , g.grp_num " &
                                                                                " , g.grp_id " &
                                                                                " , g.name GrpName " &
                                                                                " , ct.con_typ_code " &
                                                                                " , p.name || decode(p.first_name, null, ' ', ',  ' )|| p.first_name    FullName" &
                                                                                " , c.effective_date " &
                                                                                " , c.termination_date " &
                                                                        " FROM " &
                                                                                " contact_contact_info                     cci " &
                                                                                " JOIN contact_info                         ci   ON (ci.con_inf_id = cci.con_inf_id) " &
                                                                                " JOIN contact_info_types                   cit  ON (cit.inf_typ_id = ci.inf_typ_id) " &
                                                                                " JOIN Parties                              p    ON (p.pty_id = ci.pty_id) " &
                                                                                " JOIN Contacts                             c    ON (c.con_id = cci.con_id) " &
                                                                                " JOIN contact_types                        ct   ON (c.con_typ_id = ct.con_typ_id) " &
                                                                                "  LEFT JOIN ( " &
                                                                                            " reporting_locations                        rl  " &
                                                                                            "  JOIN Groups                      g    ON (g.grp_id = rl.grp_id)   " &
                                                                                "  )   ON (rl.rep_loc_id = c.rep_loc_id) " &
                                                                                " AND SYSDATE BETWEEN c.effective_date AND NVL (c.termination_date, SYSDATE) " &
                                                                " ORDER BY " &
                                                                            " g.grp_num " &
                                                                            " , rl.rep_loc_code " &
                                                             " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                                    " ) "


            cmdGrp = New OracleCommand(query, conGrp)
            daGrp.SelectCommand = cmdGrp
            daGrp.Fill(dsGrp)

            For Each drGrp As DataRow In dsGrp.Tables(0).Rows
                Group = New Group
                Group.grp_id = drGrp("grp_id").ToString
                Group.con_con_id = drGrp("con_con_id").ToString
                Group.grp_num = drGrp("grp_num").ToString
                Group.rep_loc_code = drGrp("rep_loc_code").ToString
                Group.fid_ssn = drGrp("fid_ssn").ToString
                Group.FullName = drGrp("FullName").ToString
                Group.con_typ_code = drGrp("con_typ_code").ToString
                Group.inf_typ_code = drGrp("inf_typ_code").ToString
                Group.effective_date = Format(drGrp("effective_date"), "MM-dd-yyyy")
                Group.termination_date = drGrp("termination_date").ToString
                If drGrp("termination_date").ToString <> "" Then
                    Group.termination_date = Format(drGrp("termination_date"), "MM-dd-yyyy")
                Else
                    Group.termination_date = ""
                End If
                Group.info = drGrp("info").ToString
                Group.RepDesc = drGrp("RepDesc").ToString
                Group.GrpName = drGrp("GrpName").ToString
                Group.ErrMsg = "SUCCESS"
                GrpList.Add(Group)
            Next
        Catch ex As Exception
            Group = New Group
            Group.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GrpList.Add(Group)
        Finally
            dsGrp.Clear()
            daGrp.Dispose()
            cmdGrp.Dispose()
            conGrp.Close()
        End Try

        Return GrpList
    End Function

    Public Class Group
        Private _grp_id As String
        Private _con_con_id As String
        Private _grp_num As String
        Private _rep_loc_code As String
        Private _fid_ssn As String
        Private _FullName As String
        Private _con_typ_code As String
        Private _inf_typ_code As String
        Private _effective_date As String
        Private _termination_date As String
        Private _info As String
        Private _RepDesc As String
        Private _GrpName As String
        Private _errMsg As String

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

        Public Property con_con_id As String
            Get
                Return Me._con_con_id
            End Get
            Set(ByVal value As String)
                If Me._con_con_id <> value Then
                    Me._con_con_id = value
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

        Public Property fid_ssn() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property
        Public Property rep_loc_code() As String
            Get
                Return Me._rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
                End If
            End Set
        End Property

        Public Property FullName() As String
            Get
                Return Me._FullName
            End Get
            Set(ByVal value As String)
                If Me._FullName <> value Then
                    Me._FullName = value
                End If
            End Set
        End Property

        Public Property con_typ_code() As String
            Get
                Return Me._con_typ_code
            End Get
            Set(ByVal value As String)
                If Me._con_typ_code <> value Then
                    Me._con_typ_code = value
                End If
            End Set
        End Property

        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property
        Public Property inf_typ_code() As String
            Get
                Return Me._inf_typ_code
            End Get
            Set(ByVal value As String)
                If Me._inf_typ_code <> value Then
                    Me._inf_typ_code = value
                End If
            End Set
        End Property
        Public Property info() As String
            Get
                Return Me._info
            End Get
            Set(ByVal value As String)
                If Me._info <> value Then
                    Me._info = value
                End If
            End Set
        End Property
        Public Property RepDesc() As String
            Get
                Return Me._RepDesc
            End Get
            Set(ByVal value As String)
                If Me._RepDesc <> value Then
                    Me._RepDesc = value
                End If
            End Set
        End Property
        Public Property GrpName() As String
            Get
                Return Me._GrpName
            End Get
            Set(ByVal value As String)
                If Me._GrpName <> value Then
                    Me._GrpName = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class ScheduleReport
        Private _sch_rep_id As String
        Private _rep_by_loc_flg As Boolean
        Private _bill_status_flg As Boolean
        Private _effective_date As String
        Private _termination_date As String
        Private _sent_by As String
        Private _cc_sender_flag As Boolean
        Private _send_on_date As String
        Private _email_subject As String
        Private _rep_des_code As String
        Private _report_code As String
        Private _report_name As String
        Private _Repfreq As String
        Private _fmt_code As String
        Private _grp_num As String
        Private _grp_id As String
        Private _rep_loc_code As String
        Private _fid_ssn As String
        Private _pty_name As String
        Private _con_typ_code As String
        Private _info As String
        Private _description As String
        Private _RowCount As String
        Private _inf_typ_code As String
        Private _name As String
        Private _ErrMsg As String
        Private _con_con_id As String
        Private _report_id As String
        Private _bnk_acc_id As String
        Private _rep_loc_id As String
        Private _des_id As String
        Private _fmt_id As String
        Private _sch_rpt_frq_id As String
        Private _bnk_acc_code As String
        Private _allow_pdf_flag As String
        Private _allow_excel_flag As String

        Public Property sch_rep_id As String
            Get
                Return _sch_rep_id
            End Get
            Set(ByVal value As String)
                If Me._sch_rep_id <> value Then
                    Me._sch_rep_id = value
                End If
            End Set
        End Property

        Public Property rep_by_loc_flg As Boolean
            Get
                Return _rep_by_loc_flg
            End Get
            Set(ByVal value As Boolean)
                If Me._rep_by_loc_flg <> value Then
                    Me._rep_by_loc_flg = value
                End If
            End Set
        End Property

        Public Property bill_status_flg As Boolean
            Get
                Return _bill_status_flg
            End Get
            Set(ByVal value As Boolean)
                If Me._bill_status_flg <> value Then
                    Me._bill_status_flg = value
                End If
            End Set
        End Property

        Public Property effective_date As String
            Get
                Return _effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property termination_date As String
            Get
                Return _termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property

        Public Property sent_by As String
            Get
                Return _sent_by
            End Get
            Set(ByVal value As String)
                If Me._sent_by <> value Then
                    Me._sent_by = value
                End If
            End Set
        End Property

        Public Property cc_sender_flag As Boolean
            Get
                Return _cc_sender_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._cc_sender_flag <> value Then
                    Me._cc_sender_flag = value
                End If
            End Set
        End Property

        Public Property send_on_date As String
            Get
                Return _send_on_date
            End Get
            Set(ByVal value As String)
                If Me._send_on_date <> value Then
                    Me._send_on_date = value
                End If
            End Set
        End Property

        Public Property email_subject As String
            Get
                Return _email_subject
            End Get
            Set(ByVal value As String)
                If Me._email_subject <> value Then
                    Me._email_subject = value
                End If
            End Set
        End Property

        Public Property rep_des_code As String
            Get
                Return _rep_des_code
            End Get
            Set(ByVal value As String)
                If Me._rep_des_code <> value Then
                    Me._rep_des_code = value
                End If
            End Set
        End Property

        Public Property report_code As String
            Get
                Return _report_code
            End Get
            Set(ByVal value As String)
                If Me._report_code <> value Then
                    Me._report_code = value
                End If
            End Set
        End Property

        Public Property report_name As String
            Get
                Return _report_name
            End Get
            Set(ByVal value As String)
                If Me._report_name <> value Then
                    Me._report_name = value
                End If
            End Set
        End Property

        Public Property Repfreq As String
            Get
                Return _Repfreq
            End Get
            Set(ByVal value As String)
                If Me._Repfreq <> value Then
                    Me._Repfreq = value
                End If
            End Set
        End Property

        Public Property fmt_code As String
            Get
                Return _fmt_code
            End Get
            Set(ByVal value As String)
                If Me._fmt_code <> value Then
                    Me._fmt_code = value
                End If
            End Set
        End Property

        Public Property grp_num As String
            Get
                Return _grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property grp_id As String
            Get
                Return _grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property rep_loc_code As String
            Get
                Return _rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
                End If
            End Set
        End Property

        Public Property fid_ssn As String
            Get
                Return _fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        Public Property pty_name As String
            Get
                Return _pty_name
            End Get
            Set(ByVal value As String)
                If Me._pty_name <> value Then
                    Me._pty_name = value
                End If
            End Set
        End Property

        Public Property con_typ_code As String
            Get
                Return _con_typ_code
            End Get
            Set(ByVal value As String)
                If Me._con_typ_code <> value Then
                    Me._con_typ_code = value
                End If
            End Set
        End Property

        Public Property info As String
            Get
                Return _info
            End Get
            Set(ByVal value As String)
                If Me._info <> value Then
                    Me._info = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return _description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property RowCount() As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property inf_typ_code() As String
            Get
                Return Me._inf_typ_code
            End Get
            Set(ByVal value As String)
                If Me._inf_typ_code <> value Then
                    Me._inf_typ_code = value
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

        Public Property con_con_id() As String
            Get
                Return Me._con_con_id
            End Get
            Set(ByVal value As String)
                If Me._con_con_id <> value Then
                    Me._con_con_id = value
                End If
            End Set
        End Property

        Public Property report_id() As String
            Get
                Return Me._report_id
            End Get
            Set(ByVal value As String)
                If Me._report_id <> value Then
                    Me._report_id = value
                End If
            End Set
        End Property

        Public Property bnk_acc_code() As String
            Get
                Return Me._bnk_acc_code
            End Get
            Set(ByVal value As String)
                If Me._bnk_acc_code <> value Then
                    Me._bnk_acc_code = value
                End If
            End Set
        End Property

        Public Property bnk_acc_id() As String
            Get
                Return Me._bnk_acc_id
            End Get
            Set(ByVal value As String)
                If Me._bnk_acc_id <> value Then
                    Me._bnk_acc_id = value
                End If
            End Set
        End Property

        Public Property rep_loc_id() As String
            Get
                Return Me._rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
                End If
            End Set
        End Property

        Public Property des_id() As String
            Get
                Return Me._des_id
            End Get
            Set(ByVal value As String)
                If Me._des_id <> value Then
                    Me._des_id = value
                End If
            End Set
        End Property

        Public Property fmt_id() As String
            Get
                Return Me._fmt_id
            End Get
            Set(ByVal value As String)
                If Me._fmt_id <> value Then
                    Me._fmt_id = value
                End If
            End Set
        End Property

        Public Property sch_rpt_frq_id() As String
            Get
                Return Me._sch_rpt_frq_id
            End Get
            Set(ByVal value As String)
                If Me._sch_rpt_frq_id <> value Then
                    Me._sch_rpt_frq_id = value
                End If
            End Set
        End Property

        Public Property allow_pdf_flag As String
            Get
                Return _allow_pdf_flag
            End Get
            Set(ByVal value As String)
                If Me._allow_pdf_flag <> value Then
                    Me._allow_pdf_flag = value
                End If
            End Set
        End Property

        Public Property allow_excel_flag As String
            Get
                Return _allow_excel_flag
            End Get
            Set(ByVal value As String)
                If Me._allow_excel_flag <> value Then
                    Me._allow_excel_flag = value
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
    End Class

    Public Class SchStatus
        Private _sch_txn_id As String
        Private _Sent_type As String
        Private _sent_Date As String
        Private _Sent_to As String
        Private _Sent_id As String
        Private _Sch_rep_id As String
        Private _Sent_status As String
        Private _Period_from As String
        Private _Period_to As String
        Private _Bill_status As String
        Private _Calling_type As String
        Private _RowCount As String
        Private _ErrMsg As String


        Public Property sch_rep_id As String
            Get
                Return _Sch_rep_id
            End Get
            Set(ByVal value As String)
                If Me._Sch_rep_id <> value Then
                    Me._Sch_rep_id = value
                End If
            End Set
        End Property

        Public Property Sch_txn_id As String
            Get
                Return _sch_txn_id
            End Get
            Set(ByVal value As String)
                If Me._sch_txn_id <> value Then
                    Me._sch_txn_id = value
                End If
            End Set
        End Property

        Public Property Sent_type As String
            Get
                Return _Sent_type
            End Get
            Set(ByVal value As String)
                If Me._Sent_type <> value Then
                    Me._Sent_type = value
                End If
            End Set
        End Property

        Public Property Sent_Date As String
            Get
                Return _sent_Date
            End Get
            Set(ByVal value As String)
                If Me._sent_Date <> value Then
                    Me._sent_Date = value
                End If
            End Set
        End Property

        Public Property Sent_to As String
            Get
                Return _Sent_to
            End Get
            Set(ByVal value As String)
                If Me._Sent_to <> value Then
                    Me._Sent_to = value
                End If
            End Set
        End Property

        Public Property Sent_id As String
            Get
                Return _Sent_id
            End Get
            Set(ByVal value As String)
                If Me._Sent_id <> value Then
                    Me._Sent_id = value
                End If
            End Set
        End Property

        Public Property Sent_status As String
            Get
                Return _Sent_status
            End Get
            Set(ByVal value As String)
                If Me._Sent_status <> value Then
                    Me._Sent_status = value
                End If
            End Set
        End Property

        Public Property Period_from As String
            Get
                Return _Period_from
            End Get
            Set(ByVal value As String)
                If Me._Period_from <> value Then
                    Me._Period_from = value
                End If
            End Set
        End Property

        Public Property Period_to As String
            Get
                Return _Period_to
            End Get
            Set(ByVal value As String)
                If Me._Period_to <> value Then
                    Me._Period_to = value
                End If
            End Set
        End Property

        Public Property Bill_status As String
            Get
                Return _Bill_status
            End Get
            Set(ByVal value As String)
                If Me._Bill_status <> value Then
                    Me._Bill_status = value
                End If
            End Set
        End Property

        Public Property Calling_type As String
            Get
                Return _Calling_type
            End Get
            Set(ByVal value As String)
                If Me._Calling_type <> value Then
                    Me._Calling_type = value
                End If
            End Set
        End Property

        Public Property RowCount() As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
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
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBillGet(ByVal SendId As String) As Array
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim result(1) As String

        Try
            Con.Open()
            If SendId = "" Then
                SendId = "null"
            End If

            Dim PortraitQuery As String = " SELECT bil_pkg.find_bill_format ( " & SendId & ", 'N' ) FROM DUAL "
            cmd = New OracleCommand(PortraitQuery, Con)
            result(1) = cmd.ExecuteScalar()
            result(0) = "SUCCESS"
        Catch ex As Exception
            result(0) = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSchReins(ByVal Grpid As String, ByVal AsofDate As String) As Array
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim rag_id, try_id As New OracleParameter
        Dim retVal(2) As String

        Try
            Con.Open()
            cmd = New OracleCommand("SCH_REP_PKG.GET_SCH_REINS_VAR", Con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_RAG_TYPE", OracleType.VarChar).Value = "AGG"
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = Grpid
            cmd.Parameters.Add("P_AS_OF_DATE", OracleType.DateTime).Value = IIf(AsofDate <> "", AsofDate, DBNull.Value)
            rag_id = New OracleParameter("P_RAG_ID", OracleType.Number, 10)
            rag_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(rag_id)
            try_id = New OracleParameter("P_TRY_ID", OracleType.Number, 10)
            try_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(try_id)
            cmd.ExecuteNonQuery()
            retVal(0) = "SUCCESS"
            retVal(1) = rag_id.Value.ToString
            retVal(2) = try_id.Value.ToString

        Catch ex As Exception
            retVal(0) = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return retVal
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSchReinsSpec(ByVal Grpid As String, ByVal AsofDate As String) As Array
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim rag_id, try_id As New OracleParameter
        Dim retVal(2) As String

        Try
            Con.Open()
            cmd = New OracleCommand("SCH_REP_PKG.GET_SCH_REINS_VAR", Con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_RAG_TYPE", OracleType.VarChar).Value = "SPEC"
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = Grpid
            cmd.Parameters.Add("P_AS_OF_DATE", OracleType.DateTime).Value = IIf(AsofDate <> "", AsofDate, DBNull.Value)
            rag_id = New OracleParameter("P_RAG_ID", OracleType.Number, 10)
            rag_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(rag_id)
            try_id = New OracleParameter("P_TRY_ID", OracleType.Number, 10)
            try_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(try_id)
            cmd.ExecuteNonQuery()
            retVal(0) = "SUCCESS"
            retVal(1) = rag_id.Value.ToString
            retVal(2) = try_id.Value.ToString

        Catch ex As Exception
            retVal(0) = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return retVal
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSchReinsHeadcount(ByVal Sch_txn_id As String) As String
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            Con.Open()
            Dim query As String = " SELECT " &
                                        " rrp.rag_id " &
                                        " , rrp.rrp_id " &
                                    " FROM " &
                                        " scheduled_report_txns srt " &
                                        " JOIN reins_agreement_rep_periods rrp ON (srt.rrp_id = rrp.rrp_id) " &
                                    " WHERE " &
                                        " sch_txn_id = " & Sch_txn_id
            cmd = New OracleCommand(query, Con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("rag_id").ToString + "|" + dr("rrp_id").ToString
                dr.Close()
            End If
            dr.Dispose()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return result
    End Function

    Protected Sub rgSetupSchedule_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSetupSchedule.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgSetupSchedule.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
            Dim lblF4 As Label = DirectCast(cmdItem.FindControl("lblF4"), Label)
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("SaveChanges"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("CancelChanges"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("imgHotKeys"), ImageButton).Visible = False
            lnkinsBtn.Text = "Schedule"
            lnkinsBtn.OnClientClick = "return false"
            lnkinsBtn.Style.Add("Cursor", "default")
            lblF4.Visible = False
        End If
    End Sub

    'Added by Muthukaalai G On (02-Jan-2020) - Calling TelerikReport (FlxAccSumRpt) From ReportsWS'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunSetupScheduleReport(ByVal format As String, ByVal paramList As String, ByVal Sch_txn_id As Int64) As String
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim dr As OracleDataReader
        Dim rptname As String = ""
        Dim OutFileName As String = ""
        Dim result As String = ""
        Dim Param As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            Con.Open()
            Dim query As String = " SELECT " &
                                       " sr.trdx_report_name " &
                                  " FROM " &
                                       " scheduled_report_txns          srt " &
                                       " JOIN user_scheduled_reports    usr ON (usr.sch_rep_id = srt.sch_rep_id)" &
                                       " JOIN scheduled_reports         sr  ON (usr.report_id = sr.report_id) " &
                                  " WHERE " &
                                       " srt.sch_txn_id = " & Sch_txn_id
            cmd = New OracleCommand(query, Con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                rptname = dr("trdx_report_name").ToString
                dr.Close()
            End If
            dr.Dispose()

            ReportsWSObj.Timeout = "600000"
            If paramList.Split("^").Length = 1 Then
                If paramList.Contains("|") Then
                    Dim reportname As String = rptname + "|" + paramList.Split("|")(2)
                    OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                                            HttpContext.Current.Session("login_pwd"), "BS", reportname, paramList, format)
                    result = OutFileName
                Else
                    OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                                    HttpContext.Current.Session("login_pwd"), "BS", rptname, paramList, format)
                    result = OutFileName
                End If
            Else
                For i As Integer = 0 To paramList.Split("^").Length - 1
                    If result = "" Then
                        Param = paramList.Split("^")(i)
                        If Param.Contains("|") Then
                            Dim reportname As String = rptname + "|" + Param.Split("|")(2)
                            OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                                            HttpContext.Current.Session("login_pwd"), "BS", reportname, Param, format)
                            result = OutFileName.Split("|")(1)
                        Else
                            OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                                    HttpContext.Current.Session("login_pwd"), "BS", rptname, Param, format)
                            result = OutFileName.Split("|")(1)
                        End If
                    Else
                        Param = paramList.Split("^")(i)
                        If Param.Contains("|") Then
                            Dim reportname As String = rptname + "|" + Param.Split("|")(2)
                            OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                                            HttpContext.Current.Session("login_pwd"), "BS", reportname, Param, format)
                            If OutFileName.Split("|")(0) = "SUCCESS" Then
                                result = "SUCCESS^" + result + "|" + OutFileName.Split("|")(1)
                            Else
                                result = "ERROR^" + result + "|" + OutFileName.Split("|")(1)
                            End If
                        Else
                            OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                                    HttpContext.Current.Session("login_pwd"), "BS", rptname, Param, format)
                            If OutFileName.Split("|")(0) = "SUCCESS" Then
                                result = "SUCCESS^" + result + "|" + OutFileName.Split("|")(1)
                            Else
                                result = "ERROR^" + result + "|" + OutFileName.Split("|")(1)
                            End If
                        End If
                    End If
                Next
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        If result.Split("^")(0) = "SUCCESS" Then
            If result.Split("^")(1).Contains("|") Then
                result = "SUCCESS|" + ReportsWSObj.GetPDFAttachments(result.Split("^")(1), HttpContext.Current.Session("blob_dir"), "BillingStatementSummary")
            End If
        ElseIf result.Split("|")(0) = "SUCCESS" Then
            result = "SUCCESS|" + result.Split("|")(1)
        Else
            result = "ERROR|" + result.Split("|")(1)
        End If

        Return result
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBillPDFFileName(ByVal bil_hdr_id As String, ByVal ReportFormat As String, ByVal SchTxnid As String) As String
        Dim cmd As New OracleCommand
        Dim msg As OracleParameter
        Dim file_format As OracleParameter
        Dim file_name As OracleParameter
        Dim l_sqlConnStr As New ConnString
        Dim Result As String = "SUCCESS"
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Dim Query As String = " DECLARE " &
                                        " l_port_att_id     NUMBER ; " &
                                        " l_file_name       VARCHAR2(100) ; " &
                                        " l_count	    NUMBER;" &
                                        " BEGIN " &
                                              "SELECT count(*) " &
                                              "INTO l_count      " &
                                              "FROM portal_attachments " &
                                              "WHERE bil_hdr_id = :P_BIL_HDR_ID AND FILE_NAME LIKE '%.PDF';" &
                                              " IF l_count > 0 THEN " &
                                                        " BEGIN " &
                                                                " SELECT port_att_id " &
                                                                " INTO l_port_att_id " &
                                                                " FROM portal_attachments " &
                                                                " WHERE bil_hdr_id = :P_BIL_HDR_ID " &
                                                                " AND FILE_NAME LIKE '%.PDF';" &
                                                        " EXCEPTION " &
                                                                " WHEN OTHERS THEN " &
                                                                        " l_port_att_id := NULL ; " &
                                                        " END ; " &
                                                        " /* Show the attachment */ " &
                                                        " IF l_port_att_id IS NOT NULL THEN " &
                                                                " portal_pkg.exp_port_attachment(l_port_att_id, l_file_name) ; " &
                                                                " :P_FILE_NAME := l_file_name ; " &
                                                        " END IF ; " &
                                                " ELSE " &
                                                    "SELECT bil_pkg.find_bill_format ( :P_BIL_HDR_ID, 'N' ) INTO :P_BILL_FORMAT FROM DUAL ;" &
                                            " END IF; " &
                                            " :P_MESSAGE := 'SUCCESS' ; " &
                                            " EXCEPTION " &
                                                 " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := SQLERRM ; " &
                                                    " ROLLBACK; " &
                                            " END ; "
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BIL_HDR_ID", OracleType.Number, 10).Value = bil_hdr_id

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)

            file_format = New OracleParameter("P_BILL_FORMAT", OracleType.Char, 40)
            file_format.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(file_format)

            file_name = New OracleParameter("P_FILE_NAME", OracleType.Char, 1000)
            file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(file_name)

            cmd.ExecuteNonQuery()
            msg.Value = msg.Value.ToString().Trim()
            file_format.Value = file_format.Value.ToString().Trim()
            file_name.Value = file_name.Value.ToString().Trim()
            If msg.Value <> "SUCCESS" Then
                Result = "ERROR|" + msg.Value.ToString.Replace("""", "'")
            Else
                If file_format.Value <> "" Then
                    Result = "SUCCESS|" + "FILE_FORMAT|" + file_format.Value + "|" + bil_hdr_id + "|" + ReportFormat + "|" + SchTxnid
                ElseIf file_name.Value <> "" Then
                    Result = "SUCCESS|" + "FILE_NAME|" + file_name.Value
                End If
            End If

        Catch ex As Exception
            Result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return Result
    End Function
    Protected Sub rbBillPDFFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbBillPDFFile.Click
        If hfParam.Value.Contains(".PDF") Or hfParam.Value.Contains(".pdf") Then
            report.ShowBlobDirFile(hfParam.Value)
        Else
            report.ShowBlobDirFile(hfParam.Value & ".PDF")
        End If
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBillDetRepLocId(ByVal bil_hdr_id As String, ByVal format As String, ByVal SchTxnId As String) As String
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

        Result = address_ID + "^" + DetailResult + "^" + bil_hdr_id + "^" + format + "^" + SchTxnId
        Return Result
    End Function
End Class
