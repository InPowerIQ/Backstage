''========================================================================
' Purpose : To Generate the payroll qtd accumulator report
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            26-Aug-15        Initial 
'' Palani               20-Oct-15        Changed format type "DELIMITEDDATA" to "DELIMITEDDATA+DELIMITED_HDR=NO" for report.
'' Ramsekar.K           29-Mar-16        Restrict backspace. Alignment fixed. Changed format type "DELIMITEDDATA+DELIMITED_HDR=NO" to "Excel" for report.
''                                       (Reason:In Report, Header text is missing). Implement welcome screeen rebind.
'' M.Ushanandhini        13-Sep-2016      To add Stylesheet
'' Vignesh Babu.S.S     05-Oct-2016       To add ajax loading panel.
'' Karthick R.M         15-Jun-2020      RDF to Trdx conversion and Report calling path via ReportsWS webservice for PayrollQTDAccumulatorReport
'' Karthick R.M         29-Jul-2020      Added CallTRDXStoredProcedure function to get Report OutfileName from Procedure and Removed RunPayrollAccumulatorBucketReport function.
'' Karthick R.M         11-Aug-2020      Removed P_DELIMITER parameter inside CallTRDXStoredProcedure function.
''==========================================================================================================================

Imports System.Data
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Payroll_PayrollAccumulatorBucketReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    '' Updated By Vignesh Babu.S.S on 10-07-2016 to Include wsBackstage.asmx File 
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        hfUserName.Value = Session("username")
        Dim rcbPayrollGroups As RadComboBox = TryCast(ucGroupsPayroll.FindControl("rcbPayrollGroups"), RadComboBox)
        rcbPayrollGroups.OnClientSelectedIndexChanged = "rcbPayrollGroups_SelectedIndexChanged"
        rcbPayrollGroups.OnClientDropDownClosed = "rcbPayrollGroups_DropDownClosed"
        If Not Page.IsPostBack Then
            rntbReportYear.Text = Format(System.DateTime.Now, "yyyy")
        End If
        rntbReportYear.Focus()
        rcbPayrollGroups.TabIndex = "2"
        rbReport.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    '' Added by Vignesh Babu.S.S on 10-07-2016 to get the groupId count in page method -- Start
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCount(ByVal GroupId As String) As Array
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim validationCount(2) As String

        If GroupId <> "" Then
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Try
                con.Open()
                Dim count As String = " SELECT " & _
                                               " count(*) " & _
                                      " FROM " & _
                                               " view_rules vr " & _
                                      " WHERE " & _
                                               " vr.grp_id = " & GroupId

                cmd = New OracleCommand(count, con)
                validationCount(1) = cmd.ExecuteScalar.ToString
                validationCount(0) = "SUCCESS"

            Catch ex As Exception
                validationCount(0) = ex.Message.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return validationCount
    End Function
    ''Added by Karthick R M on 29-JULY-2020 for get Report OutfileName via procedure

    <WebMethod(EnableSession:=True)>
    Public Shared Function CallTRDXStoredProcedure(ByVal GroupId As String, ByVal RepYear As String, ByVal cbAnnualVal As String, ByVal cbQtr01Val As String,
                                               ByVal cbQtr02Val As String, ByVal cbQtr03Val As String, ByVal cbQtr04Val As String,
                                               ByVal cbMth01Val As String, ByVal cbMth02Val As String, ByVal cbMth03Val As String, ByVal cbMth04Val As String,
                                               ByVal cbMth05Val As String, ByVal cbMth06Val As String, ByVal cbMth07Val As String, ByVal cbMth08Val As String,
                                               ByVal cbMth09Val As String, ByVal cbMth10Val As String, ByVal cbMth11Val As String, ByVal cbMth12Val As String) As String
        Dim l_where As String = ""
        Dim l_whereQuery As String = ""
        Dim Con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        Dim p_sql_query As String = ""
        Dim retVal As String = ""
        Dim destination_file_name, message As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        If GroupId <> "" Then
            l_whereQuery = " AND g.grp_id = " & GroupId
        End If

        If cbAnnualVal = "Y" Then
            l_where = l_where + " pab.bucket_type = 'YTD' "
        End If

        If cbQtr01Val = "Y" Then
            If l_where <> "" Then
                l_where = l_where + " OR "
            End If
            l_where = l_where + " ( pab.bucket_type = 'QTD' AND pab.bucket_number = 1 ) "
        End If

        If cbQtr02Val = "Y" Then
            If l_where <> "" Then
                l_where = l_where + " OR "
            End If
            l_where = l_where + " ( pab.bucket_type = 'QTD' AND pab.bucket_number = 2 ) "
        End If

        If cbQtr03Val = "Y" Then
            If l_where <> "" Then
                l_where = l_where + " OR "
            End If
            l_where = l_where + " ( pab.bucket_type = 'QTD' AND pab.bucket_number = 3 ) "
        End If

        If cbQtr04Val = "Y" Then
            If l_where <> "" Then
                l_where = l_where + " OR "
            End If
            l_where = l_where + " ( pab.bucket_type = 'QTD' AND pab.bucket_number = 4 ) "
        End If

        If cbMth01Val = "Y" Then
            If l_where <> "" Then
                l_where = l_where + " OR "
            End If
            l_where = l_where + " ( pab.bucket_type = 'MTD' AND pab.bucket_number = 1 ) "
        End If

        If cbMth02Val = "Y" Then
            If l_where <> "" Then
                l_where = l_where + " OR "
            End If
            l_where = l_where + " ( pab.bucket_type = 'MTD' AND pab.bucket_number = 2 ) "
        End If

        If cbMth03Val = "Y" Then
            If l_where <> "" Then
                l_where = l_where + " OR "
            End If
            l_where = l_where + " ( pab.bucket_type = 'MTD' AND pab.bucket_number = 3 ) "
        End If

        If cbMth04Val = "Y" Then
            If l_where <> "" Then
                l_where = l_where + " OR "
            End If
            l_where = l_where + " ( pab.bucket_type = 'MTD' AND pab.bucket_number = 4 ) "
        End If

        If cbMth05Val = "Y" Then
            If l_where <> "" Then
                l_where = l_where + " OR "
            End If
            l_where = l_where + " ( pab.bucket_type = 'MTD' AND pab.bucket_number = 5 ) "
        End If

        If cbMth06Val = "Y" Then
            If l_where <> "" Then
                l_where = l_where + " OR "
            End If
            l_where = l_where + " ( pab.bucket_type = 'MTD' AND pab.bucket_number = 6 ) "
        End If

        If cbMth07Val = "Y" Then
            If l_where <> "" Then
                l_where = l_where + " OR "
            End If
            l_where = l_where + " ( pab.bucket_type = 'MTD' AND pab.bucket_number = 7 ) "
        End If

        If cbMth08Val = "Y" Then
            If l_where <> "" Then
                l_where = l_where + " OR "
            End If
            l_where = l_where + " ( pab.bucket_type = 'MTD' AND pab.bucket_number = 8 ) "
        End If

        If cbMth09Val = "Y" Then
            If l_where <> "" Then
                l_where = l_where + " OR "
            End If
            l_where = l_where + " ( pab.bucket_type = 'MTD' AND pab.bucket_number = 9 ) "
        End If

        If cbMth10Val = "Y" Then
            If l_where <> "" Then
                l_where = l_where + " OR "
            End If
            l_where = l_where + " ( pab.bucket_type = 'MTD' AND pab.bucket_number = 10 ) "
        End If

        If cbMth11Val = "Y" Then
            If l_where <> "" Then
                l_where = l_where + " OR "
            End If
            l_where = l_where + " ( pab.bucket_type = 'MTD' AND pab.bucket_number = 11 ) "
        End If

        If cbMth12Val = "Y" Then
            If l_where <> "" Then
                l_where = l_where + " OR "
            End If
            l_where = l_where + " ( pab.bucket_type = 'MTD' AND pab.bucket_number = 12 ) "
        End If

        If l_where <> "" Then
            l_whereQuery = l_whereQuery + " AND ( " + l_where + " ) "
        End If

        Try
            p_sql_query = " SELECT                                                                                                                                              " &
                                                 " pa.pay_acc_id                                                                                                                " &
                                                 " , pab.pay_acc_buc_id                                                                                                         " &
                                                 " , pab.amount				                                            old_amount                                              " &
                                                 " , pab.units				                                            old_units                                               " &
                                                 " , pab.gross_wages			                                        old_gross_wages                                         " &
                                                 " , pab.subject_wages			                                        old_subject_wages                                       " &
                                                 " , g.grp_num                                                                                                                  " &
                                                 " , pty.name				                                            LastName                                                " &
                                                 " , pty.first_name                                                                                                             " &
                                                 " , pty.fid_ssn                                                                                                                " &
                                                 " , epi.filing_status_type                                                                                                     " &
                                                 " , rl.rep_loc_code                                                                                                            " &
                                                 " , cws.work_site_code                                                                                                         " &
                                                 " , ccc.cost_center_code                                                                                                       " &
                                                 " , NVL2( pa.tax_id, 'TAX',                                                                                                    " &
                                                 "   NVL2( pa.client_deduction_id, 'DEDUCTION',                                                                                 " &
                                                 "   NVL2( pa.client_earning_id, 'EARNING',                                                                                     " &
                                                 "   NVL2( pa.cli_pay_time_id, 'HOURS',                                                                                         " &
                                                 "   NVL2( pa.cli_mch_hdr_id, 'MATCH',                                                                                          " &
                                                 "   NVL2( pa.cli_wrk_comp_id, 'WORKCOMP',                                                                                      " &
                                                 "   NULL  ) ) ) ) ) )                                                  context                                                 " &
                                                 " , COALESCE(                                                                                                                  " &
                                                 "             pa.tax_id                                                                                                        " &
                                                 "             , cptc.client_pay_time_desc                                                                                      " &
                                                 "             , ce.client_earning_desc                                                                                         " &
                                                 "             , cd.client_deduction_desc                                                                                       " &
                                                 "             , cmh.description                                                                                                " &
                                                 "             , wcc.wrk_comp_code                                                                                              " &
                                                 "         )				                                            accum_desc                                              " &
                                                 " , pa.accum_for                                                                                                               " &
                                                 " , pab.bucket_year                                                                                                            " &
                                                 " , pab.bucket_type                                                                                                            " &
                                                 " , pab.bucket_number                                                                                                          " &
                                                 " , pab.amount                                                                                                                 " &
                                                 " , pab.units                                                                                                                  " &
                                                 " , pab.gross_wages                                                                                                            " &
                                                 " , pab.subject_wages                                                                                                          " &
                                                 " , NVL2(ce.client_earning_desc, ce.taxable_flag, NULL ) 				taxable_earnings                                        " &
                                                 " , NVL2( cd.client_deduction_id, d.deduction_category,	NULL )		deduction_category                                      " &
                                                 " , cpi.legal_name                                                                                                             " &
                                         " FROM                                                                                                                                 " &
                                                 " groups g                                                                                                                     " &
                                                 " JOIN client_payroll_info	 	     cpi	ON ( g.grp_id = cpi.grp_id )                                                        " &
                                                 " JOIN emp_payroll_info		     epi	ON ( cpi.client_pay_info_id = epi.client_pay_info_id  )                             " &
                                                 " JOIN client_payroll_cycles	     cpc	ON ( epi.client_prc_id = cpc.client_prc_id )                                        " &
                                                 " JOIN group_insured		         gi	    ON ( epi.grp_ins_id = gi.grp_ins_id )                                               " &
                                                 " JOIN parties			             pty	ON ( gi.pty_id = pty.pty_id )                                                       " &
                                                 " JOIN reporting_locations	 	     rl	    ON ( epi.rep_loc_id = rl.rep_loc_id )                                               " &
                                                 " JOIN client_work_sites		     cws	ON ( epi.client_work_site_id = cws.client_work_site_id )                            " &
                                                 " JOIN client_cost_centers	 	     ccc	ON ( epi.client_cost_center_id = ccc.client_cost_center_id )                        " &
                                                 " JOIN payroll_accums		         pa	    ON ( epi.emp_pay_info_id = pa.emp_pay_info_id )                                     " &
                                                 " JOIN payroll_accum_buckets	     pab	ON ( pa.pay_acc_id = pab.pay_acc_id )                                               " &
                                                 " LEFT JOIN client_pay_time_codes	 cptc	ON ( pa.cli_pay_time_id = cptc.cli_pay_time_id )                                    " &
                                                 " LEFT JOIN client_earnings	 	 ce	    ON ( pa.client_earning_id = ce.client_earning_id )                                  " &
                                                 " LEFT JOIN client_deductions	 	 cd	    ON ( pa.client_deduction_id = cd.client_deduction_id )                              " &
                                                 " LEFT JOIN deductions		         d	    ON ( cd.deduction_id = d.deduction_id )                                             " &
                                                 " LEFT JOIN client_match_hdrs	 	 cmh	ON ( pa.cli_mch_hdr_id = cmh.cli_mch_hdr_id )                                       " &
                                                 " LEFT JOIN client_work_comp_class  cwcc	ON ( pa.cli_wrk_comp_id = cwcc.cli_wrk_comp_id )                                    " &
                                                 " LEFT JOIN workers_comp_class	     wcc	ON ( cwcc.wrk_comp_id = wcc.wrk_comp_id )                                           " &
                                        " WHERE                                                                                                                                 " &
                                                " pab.bucket_year = " & RepYear &
                                                " AND (                                                                                                                         " &
                                                       " ( USER NOT IN ( 'YourRepName', 'ECS' ) AND NOT EXISTS ( SELECT 1 FROM view_rules vr WHERE vr.grp_id = g.grp_id ) )      " &
                                                       " OR                                                                                                                     " &
                                                       "  USER IN ( 'YourRepName', 'ECS' )                                                                                       " &
                                                    " )	                                                                                                                        " &
                                                    l_whereQuery &
                                        " ORDER BY                                                                                                                              " &
                                                " g.grp_num                                                                                                                     " &
                                                " , pty.name                                                                                                                    " &
                                                " , pty.first_name                                                                                                              " &
                                                " , pty.fid_ssn                                                                                                                 " &
                                                " , rl.rep_loc_code                                                                                                             " &
                                                " , cws.work_site_code                                                                                                          " &
                                                " , ccc.cost_center_code                                                                                                        "

            Con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", Con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 200).Value = "PayrollQTDAccumulatorReport"
            cmd.Parameters.Add("P_SQL_QUERY", OracleType.Clob).Value = p_sql_query
            cmd.Parameters.Add("P_FILE_FORMAT", OracleType.VarChar, 20).Value = "XLS"
            cmd.Parameters.Add("P_RPT_SOURCE", OracleType.VarChar, 20).Value = "BS"
            destination_file_name = New OracleParameter("P_DES_FILE_NAME", OracleType.Char, 200)
            destination_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(destination_file_name)
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            destination_file_name.Value = destination_file_name.Value.ToString().Trim()
            If message.Value <> "SUCCESS" Then
                retVal = message.Value
            Else
                retVal = message.Value + "|" + destination_file_name.Value
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return retVal
    End Function
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    '' -- End

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
