Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

'========================================================================
' Purpose : To generate Claims Lag Report
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
'' Malathy          12-Jul-16        Initial 
''   
'' Poorna.K         23-Sep-16        To add Ajax Panel
''
'' Gowtham RK       13-Aug-20      RDF to TRDX Coversion and changed Report calling path via ReportsWS webservice
''                                 And Added CallTRDXStoredProcedure function to get Report OutfileName from Procedure for Excel format
''
'' Gowtham RK       11-Nov-20       Rearranged the Query Columns in CallTRDXStoredProcedure function.
''=======================================================================
Partial Class ReportsMenu_ClaimsLag
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsTreaty.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsPlanType.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        rcbTreaty.Focus()
        rbtnGenerateReport.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ''Added by Gowtham RK on 07-Jul-20 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunClaimsLagReport(ByVal trdxparam As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ClaimsLag", trdxparam, "PDF")
        Return OutFileName
    End Function
    ''Added by Gowtham RK on 13-Aug-20 for get Report OutfileName via procedure for Excel Format

    <WebMethod(EnableSession:=True)>
    Public Shared Function CallTRDXStoredProcedure(ByVal IncurredDateFrom As String, ByVal Through As String, ByVal PaidDateFrom As String,
                                                   ByVal PaidDateThrough As String, ByVal Treaty As String, ByVal Plantype As String,
                                                   ByVal fromgroup As String, ByVal togroup As String) As String
        Dim l_where As String = ""
        Dim Con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        Dim p_sql_query As String = ""
        Dim retVal As String = ""
        Dim destination_file_name, message As New OracleParameter
        If HttpContext.Current.Session("Username") Is Nothing Then
            Return "Session Expired"
        End If
        If Plantype <> "" Then
            l_where = "AND pt.pln_typ_id = " & Plantype
        End If
        If fromgroup <> "" And togroup <> "" Then
            l_where = l_where + " AND g.grp_num BETWEEN '" & fromgroup & "'AND '" & togroup & "'"
        ElseIf fromgroup <> "" And togroup = "" Then
            l_where = l_where + " AND g.grp_num BETWEEN '" & fromgroup & "' AND g.grp_num "
        ElseIf fromgroup = "" And togroup <> "" Then
            l_where = l_where + " AND g.grp_num BETWEEN g.grp_num AND '" & togroup & "'"
        End If
        If Treaty <> "" Then
            l_where = l_where + " AND clm_lag_pkg.get_pln_try_id(p.pln_id, cd.dos_from) = " & Treaty
        End If
        Try
            p_sql_query = " SELECT                                                                                                                                                                                          " &
                                    " ( SELECT Description FROM treaties WHERE try_id = clm_lag_pkg.get_pln_try_id(p.pln_id, cd.dos_from))      treaty                                                                      " &
                                    " , g.grp_num                                                                                               grp_num                                                                     " &
                                    " , ins.fid_ssn                                                                                             ssn                                                                         " &
                                    " , NVL(pat.dep_id , '00')                                                                                  dep                                                                         " &
                                    " , crpd.display_claim_ref                                                                                  claim                                                                       " &
                                    " , DECODE( crpd.txn_factor , 1, TRUNC ( crpd.chk_date ) , -1, TRUNC ( crpd.chk_void_date ), NULL)          paid_on                                                                     " &
                                    " , DECODE(cs.chk_Status, 'VOID', DECODE( crpd.txn_factor , 1, 1, 2  ) , 3   )                              txn_sort_order                                                              " &
                                    " , crpd.clm_line_order                                                                                     claim_line                                                                  " &
                                    " , pt.pln_typ_code                                                                                         type                                                                        " &
                                    " , b.ben_code                                                                                              benefit                                                                     " &
                                    " , TRUNC( crpd.dos_from)                                                                                   incurred_on                                                                 " &
                                    " , NVL ( crpd.amount_charged, 0 )                                                                          charge                                                                      " &
                                    " , NVL ( crpd.provider_discount_amount,0)                                                                  discount                                                                    " &
                                    " , NVL ( crpd.deductible_amount,0)                                                                         ded                                                                         " &
                                    " , clm_pkg.patient_coins_resp ( crpd.clm_det_id ) * crpd.txn_factor                                        coins                                                                       " &
                                    " , (NVL ( crpd.ineligible_amount,0) - (clm_pkg.patient_coins_resp ( crpd.clm_det_id ) * crpd.txn_factor))  inel                                                                        " &
                                    " , NVL ( crpd.amount,0)                                                                                    paid                                                                        " &
                                    " , DECODE ( ch.orig_clm_hdr_id, NULL, NULL , 'A' )                                                         remarks                                                                     " &
                                    " , crpd.chk_number                                                                                         check#                                                                      " &
                                    " , ba.bnk_acc_code                                                                                         bank                                                                        " &
                                    " , ch.received_date                                                                                        received_date                                                               " &
                                    " , ch.dos_from                                                                                             claim_dos                                                                   " &
                                    " , crpd.copay_amount                                                                                       copay                                                                       " &
                                    " , ii.inj_inc_id                                                                                           injury#                                                                     " &
                                    " , TO_CHAR(ii.injury_date, 'MM-DD-YYYY')                                                                   injury_date                                                                 " &
                                    " , irc.risk_code                                                                                           risk_code                                                                   " &
                                    " , cd.other_carrier_allowed_amount                                                                         other_allowed                                                               " &
                                    " , cd.other_carrier_paid_amount                                                                            other_paid                                                                  " &
                                    " , pat.member_id                                                                                           member_id                                                                   " &
                        " FROM                                                                                                                                                                                              " &
                                    " claim_details                     cd                                                                                                                                                  " &
                                    " , benefit_codes                   b                                                                                                                                                   " &
                                    " , groups                          g                                                                                                                                                   " &
                                    " , plan_participants               pp                                                                                                                                                  " &
                                    " , plans                           p                                                                                                                                                   " &
                                    " , plan_types                      pt                                                                                                                                                  " &
                                    " , parties                         pat                                                                                                                                                 " &
                                    " , parties                         ins                                                                                                                                                 " &
                                    " , claim_hdrs                      ch                                                                                                                                                  " &
                                    " , check_register                  cr                                                                                                                                                  " &
                                    " , check_Status                    cs                                                                                                                                                  " &
                                    " , bank_accounts                   ba                                                                                                                                                  " &
                                    " , check_reg_payment_details       crpd                                                                                                                                                " &
                                    " , injury_incidents                ii                                                                                                                                                  " &
                                    " , injury_risk_categories          irc                                                                                                                                                 " &
                        " WHERE                                                                                                                                                                                             " &
                                    " TRUNC(crpd.dos_from) BETWEEN '" & IncurredDateFrom.ToUpper & "' AND '" & Through.ToUpper & "'                                                                                         " &
                                    " AND crpd.grp_id = g.grp_id                                                                                                                                                            " &
                                    " AND crpd.ben_id = b.ben_id (+)                                                                                                                                                        " &
                                    " AND crpd.pln_prt_id = pp.pln_prt_id                                                                                                                                                   " &
                                    " AND pp.pln_id = p.pln_id                                                                                                                                                              " &
                                    " AND p.pln_typ_id = pt.pln_typ_id                                                                                                                                                      " &
                                    " AND crpd.clm_det_id = cd.clm_det_id                                                                                                                                                   " &
                                    " AND cd.clm_hdr_id = ch.clm_hdr_id                                                                                                                                                     " &
                                    " AND crpd.insured_pty_id = ins.pty_id                                                                                                                                                  " &
                                    " AND crpd.patient_pty_id = pat.pty_id                                                                                                                                                  " &
                                    " AND length(ch.claim_ref) = 12                                                                                                                                                         " &
                                    " AND DECODE ( crpd.txn_factor , 1,  TRUNC ( crpd.chk_date ), -1, TRUNC ( crpd.chk_void_date ), NULL) BETWEEN  '" & PaidDateFrom.ToUpper & "' AND '" & PaidDateThrough.ToUpper & "'     " &
                                    " AND crpd.bnk_acc_id = ba.bnk_acc_id (+)                                                                                                                                               " &
                                    " AND crpd.chk_reg_id = cr.chk_reg_id                                                                                                                                                   " &
                                    " AND cr.chk_Status_id = cs.chk_status_id                                                                                                                                               " &
                                    " AND ( ch.orig_clm_hdr_id Is NULL OR cr.amount_chk > 0 OR cr.amount_dep > 0 )                                                                                                          " &
                                    " AND cr.amount_chk >= 0                                                                                                                                                                " &
                                    " AND cd.inj_inc_id = ii.inj_inc_id (+)                                                                                                                                                 " &
                                    " AND ii.inj_ris_cat_id = irc.inj_ris_cat_id (+)                                                                                                                                        " &
                                    l_where &
                        " ORDER BY                                                                                                                                                                                          " &
                                    " treaty                                                                                                                                                                                " &
                                    " , grp_num                                                                                                                                                                              " &
                                    " , ssn                                                                                                                                                                                 " &
                                    " , dep                                                                                                                                                                                 " &
                                    " , claim                                                                                                                                                                               " &
                                    " , paid_on                                                                                                                                                                                 " &
                                    " , txn_sort_order                                                                                                                                                                                " &
                                    " , claim_line"

            Con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", Con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 100).Value = "ClaimsLag"
            cmd.Parameters.Add("P_SQL_QUERY", OracleType.Clob).Value = p_sql_query
            cmd.Parameters.Add("P_FILE_FORMAT", OracleType.VarChar, 10).Value = "XLS"
            cmd.Parameters.Add("P_RPT_SOURCE", OracleType.VarChar, 5).Value = "BS"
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
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
