'================================================================================================================================
' Purpose : To Qualifying Event Report for Cobra.
''
''  User Control used:
''  =====================================
''      ucGroupForGrid.ascx
''      ucReportingLocation.ascx
''  =====================================
'   Who             When           What
'' --------        -------        -------
''  kprem         22-Sep-15       Intial
''
'' Jaiyanthi      19-Jan-16       Added RequiredFeildValidator and CompareValidator to From Date and To Date,Added Page-Unload event,AutoComplete-Off
''                                session TimeOut-RedirectToWelcomeScreen() functions added .TabIndex Removed for Name fields.Removed button-btnPrintPdf
''                                and HiddenFeilds -hfReplocID and hfGrpID.Allignment Changes done.
''  Ramsekar.K    18-Feb-16       Revisit page.    
''  
''  Poorna.K      25-Oct-2016     To add Ajax Loading Panel
''
''  Ramya V       05-Jul-2019     added the style sheet link
''
''  Rama.G,        01-Oct-2019     Calling CobraQualifyingEventReport from ReportsWS
''  Abinaya B
''
'' Muthukaalai G   18-Mar-2021     Added timeout for CobraQualifyingEventReport for Operation has timeout error.
''
'' Muthukaalai G   22-Mar-2021     Added CallTRDXStoredProcedure to run the Excel report (CobraQualifyingRep).
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS
Partial Class Cobra_QualifyingEventReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "Group_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = "1"
        rcbGroup.Focus()

        Dim rcbReportingLocation As RadComboBox = TryCast(ucReportingLocation.FindControl("rcbReportingLocation"), RadComboBox)
        rcbReportingLocation.OnClientSelectedIndexChanged = "ReportingLocation_SelectedIndexChanged"
        rcbReportingLocation.OnClientDropDownClosed = "ReportingLocation_DropDownClosed"
        rcbReportingLocation.TabIndex = "2"
        rbPrintExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rbfile_Click(sender As Object, e As System.EventArgs) Handles rbfile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    'Added - Calling TelerikReport (CobraQualifyingReport) From ReportsWS  02-Oct-2019   Rama G,Abinaya B
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCobraQualifyingEventReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        ReportsWSObj.Timeout = "600000"
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "CobraQualifyingRep", paramlist, "PDF")
        Return OutFileName
    End Function
    'Added - CallTRDXStoredProcedure to run the Excel report (CobraQualifyingReport) 22-Mar-2021 - Muthukaalai G
    <WebMethod(EnableSession:=True)>
    Public Shared Function CallTRDXStoredProcedure(ByVal p_rep_loc_id As String, ByVal p_grp_id As String, ByVal p_from_date As String, ByVal p_to_date As String) As String
        Dim Con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        Dim p_sql_query As String = ""
        Dim retVal As String = ""
        Dim destination_file_name, message As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        If p_rep_loc_id = "" Then
            p_rep_loc_id = "NULL"
        End If

        If p_grp_id = "" Then
            p_grp_id = "NULL"
        End If

        Try
            p_sql_query = " SELECT " &
                                    " q.grp_name                                                                                                                        "" Group Name ""                  " &
                                    " , q.employee_name                                                                                                                 "" Employee Name ""               " &
                                    " , q.fid_ssn                                                                                                                       "" ID ""                          " &
                                    " , q.dep_name                                                                                                                      "" Qualifying Participant ""      " &
                                    " , TO_CHAR(q.term_date, 'MM-dd-yyyy')                                                                                              "" Employment Termination ""      " &
                                    " , TO_CHAR(q.emp_notfi_date, 'MM-dd-yyyy')                                                                                         "" Employee Notification ""       " &
                                    " , TO_CHAR(GREATEST((term_date + 1 + cobra_election_due_days), (emp_notfi_date + cobra_election_due_days) - 1), 'MM-dd-yyyy')      "" Cobra Deadline ""              " &
                            " FROM ( " &
                                    " SELECT " &
                                            " DISTINCT pty_pkg.get_pty_name (gi.pty_id) 	                                                    employee_name               " &
                                            " , '****'|| SUBSTR(p.fid_ssn,-4)   			                                                    fid_ssn                     " &
                                            " , p.fid_ssn 						                                                                ssn                         " &
                                            " , gi.termination_date  					                                                        event_date                  " &
                                            " , p.name || ', ' ||  p.first_name 			                                                    dep_name                    " &
                                            " , gi.termination_date  		            		                                                gi_termination_date         " &
                                            " , col.printed_date  				                                                                emp_notfi_date              " &
                                            " , col.grp_ins_id                                                                                                              " &
                                            " , gi.grp_id						                                                                grp_id                      " &
                                            " , pp.pty_id                                                                                                                   " &
                                            " , ete.cobra_election_due_days				                                                        cobra_election_due_days     " &
                                            " , g.name                                                                                          grp_name                    " &
                                             " , CASE                                                                                                                       " &
                                                " WHEN gi.termination_date IS NOT NULL THEN gi.termination_date                                                             " &
                                                    " ELSE(                                                                                                                 " &
                                                            " SELECT                                                                                                        " &
                                                                " MAX(plp.termination_date)                                                                                 " &
                                                            " FROM                                                                                                          " &
                                                                " plan_participants   plp                                                                                   " &
                                                            " WHERE                                                                                                         " &
                                                                " plp.grp_ins_id = col.grp_ins_id                                                                           " &
                                                                " AND plp.pty_id = pp.pty_id                                                                                " &
                                                                " AND plp.termination_date IS NOT NULL                                                                      " &
                                                            " )                                                                                                             " &
                                                    " END          	                                                                            term_date                   " &
                                            " , 'Group: '|| LTRIM(RTRIM(g.grp_num))||'  '||LTRIM(RTRIM(g.name))                                                             " &
                                                " || NVL2(" & p_rep_loc_id & ", (                                                                                           " &
                                                        " SELECT                                                                                                            " &
                                                            " ' ( Location: '||description || ')'                                                                           " &
                                                        " FROM                                                                                                              " &
                                                            " reporting_locations                                                                                           " &
                                                        " WHERE                                                                                                             " &
                                                            " rep_loc_id =  " & p_rep_loc_id &
                                                          " ),'')					                                                            disp_group                  " &
                                        " FROM                                                                                                                              " &
                                            " cobra_letter_types        clt                                                                                                 " &
                                            " , cobra_outbound_letters	col                                                                                                 " &
                                            " , plans				    pl                                                                                                  " &
                                            " , plan_participants		pp	                                                                                                " &
                                            " , parties			        p                                                                                                   " &
                                            " , group_insured			gi                                                                                                  " &
                                            " , enroll_term_events		ete                                                                                                 " &
                                            " , groups			        g                                                                                                   " &
                                        " WHERE                                                                                                                             " &
                                            " clt.rdf_name Like 'COBRA_QUAL%'                                                                                               " &
                                            " AND col.cbr_let_id = clt.cbr_let_id                                                                                           " &
                                            " AND TRUNC(col.printed_date ) BETWEEN NVL('" & p_from_date & "', TRUNC(col.printed_date) )  AND NVL('" & p_to_date & "', TRUNC(col.printed_date) )  " &
                                            " AND gi.grp_ins_id = col.grp_ins_id                                                                                            " &
                                            " AND pp.grp_ins_id = col.grp_ins_id                                                                                            " &
                                            " AND pp.pty_id = p.pty_id                                                                                                      " &
                                            " AND pl.pln_id = pp.pln_id                                                                                                     " &
                                            " AND pl.grp_id = gi.grp_id                                                                                                     " &
                                            " AND g.grp_id = gi.grp_id                                                                                                      " &
                                            " AND NVL(g.cobra_admin,'X') IN ('G','T')                                                                                       " &
                                            " AND col.enr_trm_evt_id = ete.enr_trm_evt_id                                                                                   " &
                                            " AND (                                                                                                                         " &
                                                " (gi.pty_id = col.recipient_pty_id AND TRUNC(NVL(gi.termination_date,pp.termination_date))BETWEEN TRUNC(pp.effective_date) AND TRUNC(pp.termination_date)) " &
                                                    "	OR                                                                                                                  " &
                                                     "	( gi.pty_id <> col.recipient_pty_id AND pp.pty_id = col.recipient_pty_id )                                          " &
                                                    " )                                                                                                                     " &
                                            " AND (                                                                                                                         " &
                                                     " ( " & p_rep_loc_id & " IS NULL AND 1 = 1 )                                                                           " &
                                                " OR                                                                                                                        " &
                                                    " (" & p_rep_loc_id & " IS NOT NULL                                                                                     " &
                                                    " AND EXISTS (                                                                                                          " &
                                                        " SELECT                                                                                                            " &
                                                                " 1                                                                                                         " &
                                                        " FROM                                                                                                              " &
                                                                " plan_participants             emp_pp                                                                      " &
                                                                " , part_reporting_locations	prt_rl	                                                                    " &
                                                                " , reporting_locations	 	    rl 	                                                                        " &
                                                        " WHERE " &
                                                                " gi.grp_ins_id = emp_pp.grp_ins_id                                                                         " &
                                                                " AND gi.pty_id = emp_pp.pty_id	                                                                            " &
                                                                " AND pp.pln_id = emp_pp.pln_id                                                                             " &
                                                                " AND emp_pp.pln_prt_id = prt_rl.pln_prt_id                                                                 " &
                                                                " AND TRUNC(emp_pp.effective_date) BETWEEN TRUNC(prt_rl.effective_date)                                     " &
                                                                " AND TRUNC(COALESCE(prt_rl.termination_date,emp_pp.termination_date, pl.termination_date))                 " &
                                                                " AND prt_rl.rep_loc_id = rl.rep_loc_id                                                                     " &
                                                                " AND rl.grp_id = gi.grp_id                                                                                 " &
                                                                " AND rl.rep_loc_id = " & p_rep_loc_id &
                                                        " )	                                                                                                                " &
                                                    " )                                                                                                                     " &
                                                  " )                                                                                                                       " &
                                           " AND (                                                                                                                          " &
                                                " " & p_grp_id & " IS NULL                                                                                                  " &
                                                " Or                                                                                                                        " &
                                                " ( " & p_grp_id & " IS NOT NULL AND gi.grp_id = " & p_grp_id & " )                                                         " &
                                            " )                                                                                                                             " &
                                    " )q                                                                                                                                    " &
                                    " ORDER BY                                                                                                                              " &
                                            " grp_name " &
                                            " , employee_name "

            Con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", Con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 200).Value = "CobraQualifyingRep"
            cmd.Parameters.Add("P_SQL_QUERY", OracleType.Clob).Value = p_sql_query
            cmd.Parameters.Add("P_FILE_FORMAT", OracleType.VarChar, 20).Value = "XLS"
            cmd.Parameters.Add("P_RPT_SOURCE", OracleType.VarChar, 20).Value = "BS"
            destination_file_name = New OracleParameter("P_DES_FILE_NAME", OracleType.Char, 200)
            destination_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(destination_file_name)
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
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

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
