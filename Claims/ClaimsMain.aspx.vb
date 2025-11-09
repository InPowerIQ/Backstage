'' Purpose : To show the Inbox and Oubox Claims

''   Who                         When              Purpose
'' ---------                 -----------       ---------------
'' Dhamu, Malathy            20-Oct-2015        Initial 
''
'' Saravanan Thangaraj        06-Jul-2016        Added Inbox/Outbox Count and Status wise filter.
''
'' Malathy                   13-Jul-2016        changed claim ref, Patient, Provider column for copy the value
''
'' Malathy                   19-Jul-2016        Set Fore color for claim ref textbox
''
'' Malathy                   18-Aug-2016        wrapping changes for inbox and outbox grid columns
''
'' Malathy                   01-Sep-2016        Changes made for retain values after closing claims entry screen
'' 
'' Malathy                  16-Aep-2016         Added Group Dropdown for filter with pay status
''
'' Malathy                  30-Sep-2016         Client Side Conversion
''
'' Malathy                  13-Oct-2016         To Show the Selected Claim from claim Entry screen
''
'' Malathy                  29-Dec-2016         Changed parties table join to left join in GetClaims (To show the ORCHR claim to user inbox, outbox)
''
'' Malathy                  02-Jan-2017         Fixed creating duplicate Claims Entry window when click edit Button
''
'' Malathy                  04-Jan-2016         Added F3 option for Assigned To dropdown
''
'' Malathy                  12-Jan-2017         Filter added for SuspendClaim column
''
'' Malathy                  28-Mar-2017         Change the paramter for open claims entry page.
''
'' Malathy                  05-Apr-2017         Bind the Claim inbox and outbox when pay, cancel, all users checked and filter criteria entered
''
'' Malathy                  05-Apr-2017         Itemstyle vertical align set to middle because textbox used to copy the filed so vertical align top is not working
''
'' Malathy                  10-Apr-2017         Hot Key image added
''
'' Malathy                  20-Apr-2017         Trim the spaces while filtering
''
'' Malathy                  07-Jul-2017         pMessage parameter type changed from varchar to clob
''
'' Malathy                  06-Jun-2018         Changed Order by in query
''
'' Malathy                  04-Dec-2018         Fixed Filter issue for received date column
''
'' Malathy                  06-Jun-2019         Added new colour for MEDVIV plan
''
'' Anisha A                 02-Jan-2020         Added new column MemberId in both inbox, outbox grid.
''
'' Sahimeenal K             17-Mar-2020         To fixed the loading issue for history button in inbox/outbox
''
'' Sahimeenal K             25-Mar-2020         To change the datatype of oracleParameter VarChar to Char
''
'' Anusha S                 12-Jun-2020         Value passed for ShowReportButton,DefaultToTrdx to ClaimsEntry page(RDF-TRDX)
''
'' Anusha S                 17-Jun-2020         Revert- Value passed for ShowReportButton,DefaultToTrdx to ClaimsEntry page(RDF-TRDX)
''
'' Anusha S                 18-Jun-2020         Value passed for ShowReportButton,DefaultToTrdx to ClaimsEntry page(RDF-TRDX)
''
'' Yohapriya S,             05-Aug-2020         Added Trdx Report Calling in GetAttachment().
'' Sathish Kumar S
'' 
'' Sathish Kumar S          07-Oct-2020         Added Trdx Report Calling in GetAttachment() for EdiUb92Clm report.
''==========================================================================================================

Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Claims_ClaimsMain
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim drClaimsMain As OracleDataReader
    Dim l_connstr As New ConnString
    Dim Report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Page.IsPostBack = False Then
            Try
                con.Open()
                Dim query As String = " SELECT " &
                                            " clm_pkg.get_clm_sta_id('AUDIT')  AuditClmStaId " &
                                            " ,clm_pkg.get_frm_typ_id ('HRAPLUS') HraplusFrmTypId " &
                                            " ,clm_pkg.get_frm_typ_id ('FLEX') FlexFrmTypId " &
                                            " , (SELECT cft.frm_typ_id FROM claim_form_types cft WHERE cft.frm_typ_code='MEDVIV' )  MedvivFrmTypId" &
                                            " ,clm_pkg.get_clm_sta_id ('PAY') PayClmStaId " &
                                            " ,clm_pkg.get_clm_sta_id ('PAID') PaidClmStaId " &
                                            " ,clm_pkg.get_clm_sta_id ('ESTIMATE') EstClmStaId " &
                                            " ,clm_pkg.get_clm_sta_id ('CANCEL') CancelClmStaId " &
                                            " ,(select count(*) from user_role_privs where username = '" & Session("UserName") & "' AND granted_role in ( 'ECS_SUPER_USER', 'ECS_CLAIM_ADMIN', 'ECS_CLAIM_SUPERVISOR' )) Cnt" &
                                            " , clm_pkg.user_is_auditor('" & Session("UserName") & "')    userisAuditor" &
                                        " FROM " &
                                             "dual"


                cmd = con.CreateCommand
                cmd.CommandText = query
                drClaimsMain = cmd.ExecuteReader
                If drClaimsMain.HasRows Then
                    drClaimsMain.Read()
                    hfAuditClmStaId.Value = drClaimsMain("AuditClmStaId").ToString
                    hfHraplusFrmTypId.Value = drClaimsMain("HraplusFrmTypId").ToString
                    hfFlexFrmTypId.Value = drClaimsMain("FlexFrmTypId").ToString
                    hfMedvivFrmTypId.Value = drClaimsMain("MedvivFrmTypId").ToString
                    hfPayClmStaId.Value = drClaimsMain("PayClmStaId").ToString
                    hfPaidClmStaId.Value = drClaimsMain("PaidClmStaId").ToString
                    hfEstClmStaId.Value = drClaimsMain("EstClmStaId").ToString
                    hfCancelClmStaId.Value = drClaimsMain("CancelClmStaId").ToString
                    hfUserIsAuditor.Value = drClaimsMain("userisAuditor").ToString
                    hfRoleCount.Value = drClaimsMain("Cnt").ToString
                    drClaimsMain.Close()
                End If
                drClaimsMain.Dispose()
            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                drClaimsMain.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        hfShowRptButton.Value = Request("ShowReportButton")
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    '' show attachment while clik edit claim and view cliam
    Protected Sub btnViewAttach_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnViewAttach.Click
        Dim fileName = hfFileName.Value
        hfFileName.Value = ""
        Report.ShowBlobDirFile(fileName)
    End Sub

    '' show edi image while clik edit claim and view cliam
    Protected Sub btnform_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnform.Click
        Dim fileName = hfFileName.Value
        hfFileName.Value = ""
        Report.ShowBlobDirFile(fileName)
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetClaims(ByVal pageIndex As Int16, ByVal pageSize As String, ByVal sortExpressions As String, ByVal ClmType As String, ByVal hfAuditClmStaId As String, ByVal hfHraplusFrmTypId As String, ByVal hfFlexFrmTypId As String, ByVal hfPayClmStaId As String, ByVal hfPaidClmStaId As String, ByVal hfEstClmStaId As String, ByVal hfCancelClmStaId As String, ByVal hfUserIsAuditor As String, ByVal hfRoleCount As String, ByVal cbNote As String, ByVal cbPay As String, ByVal cbCancel As String, ByVal cbAll As String, ByVal medvivFrmTypId As String, ByVal filterExpressionsAsSQL As String) As System.Collections.Generic.IList(Of Claims)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daClaims As New OracleDataAdapter
        Dim dsClaims As New DataSet
        Dim l_sortExpressions As String
        Dim fromRecNo, toRecNo As Integer
        Dim whereQuery As String = ""
        Dim claim_pending As String = ""
        Dim claim_suspend As String = ""
        Dim userIsAuditor As String = ""
        Dim Claims As New Claims

        Dim ClaimsList As New System.Collections.Generic.List(Of Claims)

        If HttpContext.Current.Session("username") Is Nothing Then
            Claims = New Claims
            Claims.ErrMsg = "Session Expired"
            ClaimsList.Add(Claims)
            Return ClaimsList
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY DECODE(q.description,'AUDIT',1,2),NVL2(q.orig_clm_hdr_id, 1, NVL2(q.repr_clm_hdr_id, 1, 2)), in_claim_age DESC,q.clm_hdr_id DESC "
        End If

        If ClmType = "INBOX" Then
            whereQuery = whereQuery + " ch.complete_flag = 'N' AND "
        Else
            whereQuery = whereQuery + " ch.complete_flag = 'Y' AND "
        End If

        If hfUserIsAuditor = "TRUE" Then
            userIsAuditor = " , clm_pkg.get_clm_prv_examiner(ch.clm_hdr_id)          prv_examiner    " &
                            " , clm_pkg.get_clm_paid_amt(ch.clm_hdr_id)      clm_paid_amt  "
        Else
            userIsAuditor = " , NULL     prv_examiner    " &
                            " , NULL     clm_paid_amt  "
        End If

        If Integer.Parse(hfRoleCount) > 0 Then
            If cbAll = "FALSE" Then
                whereQuery = whereQuery + " ch.org_usr_id =" & HttpContext.Current.Session("org_usr_id") & " AND "
            End If
        Else
            whereQuery = whereQuery + " ch.org_usr_id =" & HttpContext.Current.Session("org_usr_id") & " AND "
        End If

        If cbNote = "FALSE" Then
            whereQuery = whereQuery + " not_pkg.is_claim_pending(ch.clm_hdr_id) = ecs_pkg.const_false AND "
            claim_pending = " , 'FALSE' claim_pending "
        Else
            claim_pending = " , not_pkg.is_claim_pending(ch.clm_hdr_id) claim_pending "
        End If

        If ClmType = "INBOX" Then
            If cbPay = "FALSE" Then
                whereQuery = whereQuery + " ch.clm_sta_id NOT IN (" & hfPayClmStaId & "," & hfPaidClmStaId & ")  AND "
            End If
        Else
            If cbPay = "FALSE" Then
                whereQuery = whereQuery + " ch.clm_sta_id NOT IN (" & hfPayClmStaId & "," & hfPaidClmStaId & "," & hfEstClmStaId & ")  AND "
            End If
        End If

        If cbCancel = "FALSE" Then
            whereQuery = whereQuery + " ch.clm_sta_id <> " & hfCancelClmStaId & "  AND "
        End If

        If ClmType = "INBOX" Then
            claim_suspend = " , NULL     SuspendClaim  "
        Else
            claim_suspend = " , DECODE(cobra_pkg.is_clm_suspended(ch.clm_hdr_id)  " &
                                            " , ecs_pkg.const_true     " &
                                            " , 'SUSPENDED' " &
                                            " , NULL)                        SuspendClaim           "
        End If

        Try
            Dim query As String = "SELECT " &
                                            " * " &
                                " FROM " &
                                        " ( " &
                                            "SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() ClaimHdrCnt" &
                                                    " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                            " FROM " &
                                                    " ( " &
                                                        " SELECT  " &
                                                            " ch.clm_hdr_id  " &
                                                            " , ch.clm_sta_id " &
                                                            " , ch.frm_typ_id  " &
                                                            " , ch.grp_id  " &
                                                            " , ch.provider_pty_id  " &
                                                            " , ch.patient_pty_id  " &
                                                            " , ch.org_usr_id " &
                                                            " , ch.orig_clm_hdr_id " &
                                                            " , ch.repr_clm_hdr_id " &
                                                            " , ch.claim_ref  " &
                                                            " , (SELECT g.grp_num FROM groups g WHERE g.grp_id=ch.grp_id)                                grp_num  " &
                                                            " , (SELECT al.acc_lvl_code FROM accrual_levels al WHERE al.acc_lvl_id = ch.acc_lvl_id)      acc_lvl_code  " &
                                                            " , LEAST(ch.received_date, NVL(ch.repriced_date, ch.received_date))                         received_date  " &
                                                            " , ou.username  " &
                                                                claim_pending &
                                                            " , pat_pty.fid_ssn                                                                         patient_fid_ssn    " &
                                                            " , pat_pty.member_id                                                                       patient_member_id  " &
                                                            " , pat_pty.name                                                                            patient_last_name    " &
                                                            " , pat_pty.first_name                                                                      patient_first_name  " &
                                                            " , prov_pty.fid_ssn                           provider_fid_ssn    " &
                                                            " , prov_pty.name                              provider_last_name    " &
                                                            " , prov_pty.first_name                        provider_first_name  " &
                                                            " , cs.clm_sta_code                             description  " &
                                                            " , cft.frm_typ_code  " &
                                                            " , cft.description                            frmDesc  " &
                                                            " , CASE      " &
                                                                            " WHEN ch.repr_clm_hdr_id IS NOT NULL THEN      " &
                                                                                            " 'BLACK_ON_LIGHTGREEN'      " &
                                                                            " WHEN ch.adj_clm_hdr_id IS NOT NULL OR ch.reversal_clm_hdr_id IS NOT NULL THEN      " &
                                                                                            " 'BLACK_ON_LIGHTMAGENTA'     " &
                                                                            " WHEN ch.orig_clm_hdr_id IS NOT NULL AND clm_pkg.clm_is_adjustment(ch.clm_hdr_id) = ecs_pkg.const_true THEN      " &
                                                                                            " 'BLACK_ON_LIGHTYELLOW'      " &
                                                                            " WHEN rmi_pkg.clm_has_any_rmi (ch.clm_hdr_id) = ecs_pkg.const_true THEN      " &
                                                                                            " 'WHITE_ON_BLACK'      " &
                                                                            " WHEN ch.frm_typ_id = " & hfHraplusFrmTypId & " THEN      " &
                                                                                            " 'WHITE_ON_DARKRED'      " &
                                                                            " WHEN ch.frm_typ_id = " & hfFlexFrmTypId & " THEN      " &
                                                                                            " 'BLACK_ON_GRAY'      " &
                                                                            " WHEN ch.frm_typ_id = " & medvivFrmTypId & " THEN      " &
                                                                                            " 'WHITE_ON_BLUE'      " &
                                                            " END       claim_color  " &
                                                            " , CASE      " &
                                                                            " WHEN ch.clm_sta_id = " & hfAuditClmStaId & " AND ( SELECT COUNT(*) FROM claim_audit_hdrs WHERE clm_hdr_id = ch.clm_hdr_id AND audit_type = clm_pkg.get_clm_audit_type ( ch.clm_hdr_id ) ) > 0     " &
                                                                            " THEN     " &
                                                                                            " 'BLACK_ON_LIGHTMAGENTA_AUDIT'     " &
                                                            " END       clm_sta_code_color " &
                                                            " , clm_pkg.get_clm_age(ch.clm_hdr_id) in_claim_age  " &
                                                            userIsAuditor &
                                                            claim_suspend &
                                            " FROM   " &
                                                            " claim_hdrs ch  " &
                                                            " JOIN organization_users ou ON (ou.org_usr_id = ch.org_usr_id)  " &
                                                            " LEFT JOIN parties pat_pty ON (pat_pty.pty_id = ch.patient_pty_id)  " &
                                                            " LEFT JOIN parties prov_pty ON (prov_pty.pty_id = ch.provider_pty_id)  " &
                                                            " JOIN claim_status cs ON (cs.clm_sta_id = ch.clm_sta_id)  " &
                                                            " JOIN claim_form_types cft ON (cft.frm_typ_id = ch.frm_typ_id)   " &
                                            " WHERE   " &
                                                                whereQuery &
                                                            " NOT EXISTS (    " &
                                                                            " SELECT    " &
                                                                                            " 1    " &
                                                                            " FROM    " &
                                                                                            " claim_hdrs   orig_clm_hdr    " &
                                                                                            " JOIN claim_hdrs this_clm_hdr ON (this_clm_hdr.orig_clm_hdr_id = orig_clm_hdr.clm_hdr_id)    " &
                                                                            " WHERE    " &
                                                                                            " this_clm_hdr.clm_hdr_id = ch.clm_hdr_id  " &
                                                                                            " AND orig_clm_hdr.reversal_clm_hdr_id = ch.clm_hdr_id    " &
                                                            " )   " &
                                        " ORDER BY " &
                                                                                " DECODE(description,'AUDIT',1,2),NVL2(ch.orig_clm_hdr_id, 1, NVL2(ch.repr_clm_hdr_id, 1, 2)), in_claim_age DESC,ch.clm_hdr_id DESC " &
                                                    " ) q  WHERE  1 = 1 " & filterExpressionsAsSQL.ToUpper &
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(query, con)
            daClaims.SelectCommand = cmd
            daClaims.Fill(dsClaims)

            For Each drClaims As DataRow In dsClaims.Tables(0).Rows
                Claims = New Claims
                Claims.clm_hdr_id = drClaims("clm_hdr_id").ToString
                Claims.clm_sta_id = drClaims("clm_sta_id").ToString
                Claims.frm_typ_id = drClaims("frm_typ_id").ToString
                Claims.grp_id = drClaims("grp_id").ToString
                Claims.provider_pty_id = drClaims("provider_pty_id").ToString
                Claims.patient_pty_id = drClaims("patient_pty_id").ToString
                Claims.org_usr_id = drClaims("org_usr_id").ToString
                Claims.orig_clm_hdr_id = drClaims("orig_clm_hdr_id").ToString
                Claims.claim_ref = drClaims("claim_ref").ToString
                Claims.grp_num = drClaims("grp_num").ToString
                Claims.acc_lvl_code = drClaims("acc_lvl_code").ToString

                If drClaims("received_date").ToString <> "" Then
                    Claims.received_date = Format(drClaims("received_date"), "MM-dd-yyyy")
                End If

                Claims.username = drClaims("username").ToString
                Claims.claim_pending = drClaims("claim_pending").ToString
                Claims.patient_fid_ssn = drClaims("patient_fid_ssn").ToString
                Claims.patient_member_id = drClaims("patient_member_id").ToString
                Claims.patient_last_name = drClaims("patient_last_name").ToString
                Claims.patient_first_name = drClaims("patient_first_name").ToString
                Claims.provider_fid_ssn = drClaims("provider_fid_ssn").ToString
                Claims.provider_last_name = drClaims("provider_last_name").ToString
                Claims.provider_first_name = drClaims("provider_first_name").ToString
                Claims.description = drClaims("description").ToString
                Claims.frm_typ_code = drClaims("frm_typ_code").ToString
                Claims.frmDesc = drClaims("frmDesc").ToString
                Claims.claim_color = drClaims("claim_color").ToString
                Claims.clm_sta_code_color = drClaims("clm_sta_code_color").ToString
                Claims.in_claim_age = drClaims("in_claim_age").ToString
                Claims.prv_examiner = drClaims("prv_examiner").ToString
                Claims.clm_paid_amt = String.Format("{0:n}", drClaims("clm_paid_amt"))
                Claims.SuspendClaim = drClaims("SuspendClaim").ToString
                Claims.RowCount = drClaims("ClaimHdrCnt").ToString
                Claims.ErrMsg = "SUCCESS"
                ClaimsList.Add(Claims)
            Next

        Catch ex As Exception
            Claims = New Claims
            Claims.ErrMsg = ex.Message.ToString
            ClaimsList.Add(Claims)
        Finally
            dsClaims.Clear()
            daClaims.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return ClaimsList
    End Function

    Public Class Claims
        Private _clm_hdr_id As String
        Private _clm_sta_id As String
        Private _frm_typ_id As String
        Private _grp_id As String
        Private _provider_pty_id As String
        Private _patient_pty_id As String
        Private _org_usr_id As String
        Private _orig_clm_hdr_id As String
        Private _claim_ref As String
        Private _grp_num As String
        Private _acc_lvl_code As String
        Private _received_date As String
        Private _username As String
        Private _claim_pending As String
        Private _patient_fid_ssn As String
        Private _patient_member_id As String
        Private _patient_last_name As String
        Private _patient_first_name As String
        Private _provider_fid_ssn As String
        Private _provider_last_name As String
        Private _provider_first_name As String
        Private _description As String
        Private _frm_typ_code As String
        Private _frmDesc As String
        Private _claim_color As String
        Private _clm_sta_code_color As String
        Private _in_claim_age As String
        Private _prv_examiner As String
        Private _clm_paid_amt As String
        Private _SuspendClaim As String
        Private _RowCount As Integer
        Private _errMsg As String
        Public Property clm_hdr_id() As String
            Get
                Return Me._clm_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._clm_hdr_id <> value Then
                    Me._clm_hdr_id = value
                End If
            End Set
        End Property

        Public Property clm_sta_id() As String
            Get
                Return Me._clm_sta_id
            End Get
            Set(ByVal value As String)
                If Me._clm_sta_id <> value Then
                    Me._clm_sta_id = value
                End If
            End Set
        End Property

        Public Property frm_typ_id() As String
            Get
                Return Me._frm_typ_id
            End Get
            Set(ByVal value As String)
                If Me._frm_typ_id <> value Then
                    Me._frm_typ_id = value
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

        Public Property provider_pty_id() As String
            Get
                Return Me._provider_pty_id
            End Get
            Set(ByVal value As String)
                If Me._provider_pty_id <> value Then
                    Me._provider_pty_id = value
                End If
            End Set
        End Property

        Public Property patient_pty_id() As String
            Get
                Return Me._patient_pty_id
            End Get
            Set(ByVal value As String)
                If Me._patient_pty_id <> value Then
                    Me._patient_pty_id = value
                End If
            End Set
        End Property

        Public Property org_usr_id() As String
            Get
                Return Me._org_usr_id
            End Get
            Set(ByVal value As String)
                If Me._org_usr_id <> value Then
                    Me._org_usr_id = value
                End If
            End Set
        End Property

        Public Property orig_clm_hdr_id() As String
            Get
                Return Me._orig_clm_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._orig_clm_hdr_id <> value Then
                    Me._orig_clm_hdr_id = value
                End If
            End Set
        End Property

        Public Property claim_ref() As String
            Get
                Return Me._claim_ref
            End Get
            Set(ByVal value As String)
                If Me._claim_ref <> value Then
                    Me._claim_ref = value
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

        Public Property acc_lvl_code() As String
            Get
                Return Me._acc_lvl_code
            End Get
            Set(ByVal value As String)
                If Me._acc_lvl_code <> value Then
                    Me._acc_lvl_code = value
                End If
            End Set
        End Property

        Public Property received_date() As String
            Get
                Return Me._received_date
            End Get
            Set(ByVal value As String)
                If Me._received_date <> value Then
                    Me._received_date = value
                End If
            End Set
        End Property

        Public Property username() As String
            Get
                Return Me._username
            End Get
            Set(ByVal value As String)
                If Me._username <> value Then
                    Me._username = value
                End If
            End Set
        End Property

        Public Property claim_pending() As String
            Get
                Return Me._claim_pending
            End Get
            Set(ByVal value As String)
                If Me._claim_pending <> value Then
                    Me._claim_pending = value
                End If
            End Set
        End Property

        Public Property patient_fid_ssn() As String
            Get
                Return Me._patient_fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._patient_fid_ssn <> value Then
                    Me._patient_fid_ssn = value
                End If
            End Set
        End Property
        Public Property patient_member_id() As String
            Get
                Return Me._patient_member_id
            End Get
            Set(ByVal value As String)
                If Me._patient_member_id <> value Then
                    Me._patient_member_id = value
                End If
            End Set
        End Property

        Public Property patient_last_name() As String
            Get
                Return Me._patient_last_name
            End Get
            Set(ByVal value As String)
                If Me._patient_last_name <> value Then
                    Me._patient_last_name = value
                End If
            End Set
        End Property

        Public Property patient_first_name() As String
            Get
                Return Me._patient_first_name
            End Get
            Set(ByVal value As String)
                If Me._patient_first_name <> value Then
                    Me._patient_first_name = value
                End If
            End Set
        End Property

        Public Property provider_fid_ssn() As String
            Get
                Return Me._provider_fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._provider_fid_ssn <> value Then
                    Me._provider_fid_ssn = value
                End If
            End Set
        End Property

        Public Property provider_last_name() As String
            Get
                Return Me._provider_last_name
            End Get
            Set(ByVal value As String)
                If Me._provider_last_name <> value Then
                    Me._provider_last_name = value
                End If
            End Set
        End Property

        Public Property provider_first_name() As String
            Get
                Return Me._provider_first_name
            End Get
            Set(ByVal value As String)
                If Me._provider_first_name <> value Then
                    Me._provider_first_name = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property frm_typ_code() As String
            Get
                Return Me._frm_typ_code
            End Get
            Set(ByVal value As String)
                If Me._frm_typ_code <> value Then
                    Me._frm_typ_code = value
                End If
            End Set
        End Property

        Public Property frmDesc() As String
            Get
                Return Me._frmDesc
            End Get
            Set(ByVal value As String)
                If Me._frmDesc <> value Then
                    Me._frmDesc = value
                End If
            End Set
        End Property

        Public Property claim_color() As String
            Get
                Return Me._claim_color
            End Get
            Set(ByVal value As String)
                If Me._claim_color <> value Then
                    Me._claim_color = value
                End If
            End Set
        End Property

        Public Property clm_sta_code_color() As String
            Get
                Return Me._clm_sta_code_color
            End Get
            Set(ByVal value As String)
                If Me._clm_sta_code_color <> value Then
                    Me._clm_sta_code_color = value
                End If
            End Set
        End Property

        Public Property in_claim_age() As String
            Get
                Return Me._in_claim_age
            End Get
            Set(ByVal value As String)
                If Me._in_claim_age <> value Then
                    Me._in_claim_age = value
                End If
            End Set
        End Property

        Public Property prv_examiner() As String
            Get
                Return Me._prv_examiner
            End Get
            Set(ByVal value As String)
                If Me._prv_examiner <> value Then
                    Me._prv_examiner = value
                End If
            End Set
        End Property

        Public Property clm_paid_amt() As String
            Get
                Return Me._clm_paid_amt
            End Get
            Set(ByVal value As String)
                If Me._clm_paid_amt <> value Then
                    Me._clm_paid_amt = value
                End If
            End Set
        End Property

        Public Property SuspendClaim() As String
            Get
                Return Me._SuspendClaim
            End Get
            Set(ByVal value As String)
                If Me._SuspendClaim <> value Then
                    Me._SuspendClaim = value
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
    Public Shared Function GetUsers(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"

            query = " SELECT  " & _
                         " org_usr.username    username " & _
                         " , org_usr.first_name " & _
                         " , org_usr.last_name " & _
                         " , org_usr.org_usr_id     org_usr_id " & _
                    " FROM " & _
                          " organization_users org_usr   " & _
                    "  WHERE " & _
                         " org_usr.username IN (SELECT grantee FROM dba_role_privs WHERE granted_role IN ('ECS_CLAIM_SUPERVISOR', 'ECS_CLAIM_PRELOGGER', 'ECS_CLAIM_MANUAL_PROCESSOR', 'ECS_CLAIM_EXAMINER', 'ECS_CLAIM_AUDITOR', 'ECS_CLAIM_ADMIN', 'ECS_CLAIM_ADJUSTER', 'ECS_CLAIM_ACCUM_ADJUSTER')) AND sysdate BETWEEN org_usr.effective_date AND NVL(org_usr.termination_date, sysdate) " & _
                         " AND org_usr.USERNAME LIKE '" & matchStr & "'" & _
                    " ORDER BY  " & _
                         " org_usr.username "

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim da As New OracleDataAdapter(cmd)
            Dim dt As New DataTable()

            Try
                con.Open()
                da.Fill(dt)

                For Each dtRow As DataRow In dt.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("org_usr_id").ToString()
                    itemData.Text = dtRow("username").ToString()
                    itemData.Attributes("last_name") = dtRow("last_name").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
                    result.Add(itemData)
                Next

                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dt.Dispose()
                da.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetStatus(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT  " & _
                     "   cs.clm_sta_id   " & _
                     " , cs.clm_sta_code " & _
                " FROM " & _
                      " claim_status cs   " & _
                "  WHERE " & _
                     " cs.clm_sta_code not in ( 'PAY', 'PAID', 'ESTIMATE', 'REPRICE' ) " & _
                " ORDER BY  " & _
                     " cs.clm_sta_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("clm_sta_id").ToString()
                itemData.Text = dtRow("clm_sta_code").ToString()
                result.Add(itemData)
            Next

            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function setCompleteFlag(ByVal HdrId As String, ByVal pCompletedFlag As String) As String
        Dim pMessage As New OracleParameter
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim l_Result As String = ""
        Try
            Dim sQuery As String = " DECLARE " & _
                                                   " l_cursor       SYS_REFCURSOR ; " & _
                                                   " l_clm_hdr_id   NUMBER ; " & _
                                                   " l_clm_sta_code VARCHAR2(20) ; " & _
                                                   " l_claim_ref    VARCHAR2(20) ; " & _
                                                   " l_err_claim_ref VARCHAR2(4000) ; " & _
                                       " BEGIN " & _
                                                   " OPEN l_cursor FOR " & _
                                                               " SELECT " & _
                                                                           " clm_hdr_id " & _
                                                                           " , claim_ref " & _
                                                                           " , clm_sta_code " & _
                                                               " FROM  " & _
                                                                           " claim_hdrs ch " & _
                                                                           " JOIN claim_status cs       ON (cs.clm_sta_id = ch.clm_sta_id) " & _
                                                               " WHERE " & _
                                                                           " clm_hdr_id IN (" & HdrId & ");  " & _
                                                   " LOOP " & _
                                                               " FETCH l_cursor " & _
                                                               " INTO l_clm_hdr_id, l_claim_ref, l_clm_sta_code ; " & _
                                                               " EXIT WHEN l_cursor% NOTFOUND ; " & _
                                                               " IF :P_COMPLETE_FLAG = 'Y' THEN " & _
                                                                           " /* -- Allow only for certain statuses */ " & _
                                                                           " /* -- Disallow AUDIT; Jambu; 11-16-2007 */ " & _
                                                                           " IF l_clm_sta_code IN ('PRELOG', 'REPRICE') THEN " & _
                                                                                       " BEGIN " & _
                                                                                                   " /* -- There needs to be atleast one line */ " & _
                                                                                                   " exm_pkg.clm_detail_chk(l_clm_hdr_id) ; " & _
                                                                                                   " /*  -- Check Charge Total */ " & _
                                                                                                   " exm_pkg.clm_total_chk(l_clm_hdr_id) ; " & _
                                                                                                   " /* -- Check Repriced Total */ " & _
                                                                                                   " exm_pkg.clm_repr_total_chk(l_clm_hdr_id) ; " & _
                                                                                                   " /* -- UPDATE complete_flag */ " & _
                                                                                                   " UPDATE claim_hdrs " & _
                                                                                                   " SET complete_flag = 'Y' " & _
                                                                                                   " WHERE clm_hdr_id = l_clm_hdr_id ; " & _
                                                                                       " EXCEPTION " & _
                                                                                                   " WHEN OTHERS THEN " & _
                                                                                                               " IF l_err_claim_ref IS NULL THEN " & _
                                                                                                                           " l_err_claim_ref := l_claim_ref || '-' ||SQLERRM ; " & _
                                                                                                               " ELSE " & _
                                                                                                                           " l_err_claim_ref := l_err_claim_ref || CHR(10) || l_claim_ref || '-' || SQLERRM ; " & _
                                                                                                               " END IF ; " & _
                                                                                       " END ; " & _
                                                                           " END IF; " & _
                                                               " ELSIF :P_COMPLETE_FLAG = 'N' THEN " & _
                                                                           " /* -- Allow N only for certain statuses */ " & _
                                                                           " IF l_clm_sta_code IN ('PRELOG', 'REPRICE', 'AUDIT', 'ADJUDICATE') THEN " & _
                                                                                       " /* -- UPDATE complete_flag */ " & _
                                                                                       " UPDATE claim_hdrs " & _
                                                                                       " SET complete_flag = 'N' " & _
                                                                                       " WHERE clm_hdr_id = l_clm_hdr_id ; " & _
                                                                           " END IF ; " & _
                                                               " END IF ; " & _
                                                   " END LOOP ; " & _
                                                   " CLOSE l_cursor ; " & _
                                                   " COMMIT ; " & _
                                                   " IF l_err_claim_ref  IS NULL THEN " & _
                                                               " :P_MESSAGE := 'SUCCESS' ; " & _
                                                   " ELSE " & _
                                                               " :P_MESSAGE := 'The following claim will not be sent to outbox'|| CHR(10) || l_err_claim_ref ; " & _
                                                   " END IF ; " & _
                                       " EXCEPTION " & _
                                                   " WHEN OTHERS THEN " & _
                                                               " :P_MESSAGE := SQLERRM ; " & _
                                       " END ; "


            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_COMPLETE_FLAG", OracleType.VarChar, 2).Value = pCompletedFlag

            pMessage = New OracleParameter("P_MESSAGE", OracleType.Clob)
            pMessage.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pMessage)
            cmd.ExecuteNonQuery()

            If DirectCast(pMessage.Value, System.Data.OracleClient.OracleLob).Value.ToString <> "SUCCESS" Then
                l_Result = DirectCast(pMessage.Value, System.Data.OracleClient.OracleLob).Value.Replace(Chr(10), "|").ToString()
            End If
            con.Close()
            cmd.Dispose()

        Catch ex As Exception
            l_Result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_Result

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetClaimCount(ByVal ClmType As String, ByVal hfAuditClmStaId As String, ByVal hfHraplusFrmTypId As String, ByVal hfFlexFrmTypId As String, ByVal hfPayClmStaId As String, ByVal hfPaidClmStaId As String, ByVal hfEstClmStaId As String, ByVal hfCancelClmStaId As String, ByVal hfUserIsAuditor As String, ByVal hfRoleCount As String, ByVal cbNote As String, ByVal cbPay As String, ByVal cbCancel As String, ByVal cbAll As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim ClaimCount As String = String.Empty
        Dim result = "SUCCESS"
        Dim whereQuery As String = String.Empty

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        If ClmType = "INBOX" Then
            whereQuery = whereQuery + " ch.complete_flag = 'N' AND "
        Else
            whereQuery = whereQuery + " ch.complete_flag = 'Y' AND "
        End If

        If Integer.Parse(hfRoleCount) > 0 Then
            If cbAll = "FALSE" Then
                whereQuery = whereQuery + " ch.org_usr_id =" & HttpContext.Current.Session("org_usr_id") & " AND "
            End If
        Else
            whereQuery = whereQuery + " ch.org_usr_id =" & HttpContext.Current.Session("org_usr_id") & " AND "
        End If

        If cbNote = "FALSE" Then
            whereQuery = whereQuery + " not_pkg.is_claim_pending(ch.clm_hdr_id) = ecs_pkg.const_false AND "
        End If

        If ClmType = "INBOX" Then
            If cbPay = "FALSE" Then
                whereQuery = whereQuery + " ch.clm_sta_id NOT IN (" & hfPayClmStaId & "," & hfPaidClmStaId & ")  AND "
            End If
        Else
            If cbPay = "FALSE" Then
                whereQuery = whereQuery + " ch.clm_sta_id NOT IN (" & hfPayClmStaId & "," & hfPaidClmStaId & "," & hfEstClmStaId & ")  AND "
            End If
        End If

        If cbCancel = "FALSE" Then
            whereQuery = whereQuery + " ch.clm_sta_id <> " & hfCancelClmStaId & "  AND "
        End If

        Try
            con.Open()
            query = "SELECT " & _
                            " COUNT(*) " & _
                    " FROM   " & _
                            " claim_hdrs ch  " & _
                    " WHERE   " & _
                            whereQuery & _
                            " NOT EXISTS (    " & _
                                            " SELECT    " & _
                                                            " 1    " & _
                                            " FROM    " & _
                                                            " claim_hdrs   orig_clm_hdr    " & _
                                                            " JOIN claim_hdrs this_clm_hdr ON (this_clm_hdr.orig_clm_hdr_id = orig_clm_hdr.clm_hdr_id)    " & _
                                            " WHERE    " & _
                                                            " this_clm_hdr.clm_hdr_id = ch.clm_hdr_id  " & _
                                                            " AND orig_clm_hdr.reversal_clm_hdr_id = ch.clm_hdr_id    " & _
                                        " )   "


            cmd = con.CreateCommand
            cmd.CommandText = query

            result = String.Format("{0}|{1}|{2}", "SUCCESS", cmd.ExecuteScalar.ToString(), ClmType)

        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function RouteClaim(ByVal HdrId As String) As String
        Dim pMessage As New OracleParameter
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim l_Result As String = ""
        Try
            Dim sQuery As String = " DECLARE " & _
                                            " l_cursor		SYS_REFCURSOR ; " & _
                                            " l_clm_hdr_id	NUMBER ; " & _
                                            " l_clm_sta_code	VARCHAR2(20) ; " & _
                                            " l_claim_ref	VARCHAR2(20) ; " & _
                                            " l_err_claim_ref            VARCHAR2(4000) := NULL ; " & _
                                    " BEGIN " & _
                                            " OPEN l_cursor FOR " & _
                                                            " SELECT " & _
                                                                        " clm_hdr_id " & _
                                                                        " , claim_ref " & _
                                                                        " , clm_sta_code " & _
                                                            " FROM  " & _
                                                                        " claim_hdrs	ch " & _
                                                                        " JOIN claim_status	cs	ON (cs.clm_sta_id = ch.clm_sta_id) " & _
                                                            " WHERE " & _
                                                                        " clm_hdr_id IN (" & HdrId & ") ; " & _
                                            " LOOP " & _
                                                        " FETCH l_cursor " & _
                                                        " INTO l_clm_hdr_id, l_claim_ref, l_clm_sta_code ; " & _
                                                        " EXIT WHEN l_cursor% NOTFOUND ; " & _
                                                        " BEGIN " & _
                                                                " IF l_clm_sta_code = 'PRELOG' THEN " & _
                                                                                " /* -- In case of Prelogged claims, try to determine benefits */ " & _
                                                                                " ben_rul_pkg.determine_benefits(l_clm_hdr_id) ; " & _
                                                                " END IF ; " & _
                                                                " IF l_clm_sta_code NOT IN ('CANCEL', 'PAY', 'ESTIMATE') THEN " & _
                                                                        " BEGIN " & _
                                                                                " /* -- route_claims */ " & _
                                                                                " clm_rou_pkg.route_claim(l_clm_hdr_id) ; " & _
                                                                                " COMMIT ; " & _
                                                                        " EXCEPTION " & _
                                                                                " WHEN OTHERS THEN " & _
                                                                                            " IF l_err_claim_ref IS NULL THEN " & _
                                                                                                " l_err_claim_ref := l_claim_ref || ' - ' || SQLERRM ;   " & _
                                                                                            " ELSE " & _
                                                                                                " l_err_claim_ref := l_err_claim_ref || CHR(10) ||  l_claim_ref || ' - ' || SQLERRM ; " & _
                                                                                            " END IF ; " & _
                                                                            " END ; " & _
                                                                " END IF ; " & _
                                                        " END ; " & _
                                            " END LOOP ; " & _
                                            " CLOSE l_cursor ; " & _
                                            " COMMIT ; " & _
                                            "IF l_err_claim_ref IS NULL THEN" & _
                                                        " :P_MESSAGE := 'SUCCESS' ;  " & _
                                            " ELSE " & _
                                                        " :P_MESSAGE := 'The following claim will not be routed due to an error.' || CHR(10) || l_err_claim_ref ; " & _
                                            " END IF ; " & _
                                 " EXCEPTION  " & _
                                            " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'Problem in Routing the Claim = ' || SQLERRM ; " & _
                                " END ;"
            con.Open()
            cmd = New OracleCommand(sQuery, con)

            pMessage = New OracleParameter("P_MESSAGE", OracleType.Clob)
            pMessage.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pMessage)
            cmd.ExecuteNonQuery()

            If DirectCast(pMessage.Value, System.Data.OracleClient.OracleLob).Value.ToString <> "SUCCESS" Then
                l_Result = DirectCast(pMessage.Value, System.Data.OracleClient.OracleLob).Value.Replace(Chr(10), "|").ToString()
            End If
            con.Close()
            cmd.Dispose()
        Catch ex As Exception
            l_Result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_Result

    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-25-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ClmInbox_Update(ByVal clm_Hdr_Inbox_xml As String) As String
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
            cmd = New OracleCommand("Backst_claim_pkg.update_claim_hdrs", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CLM_HDR_XML", OracleType.Clob).Value = clm_Hdr_Inbox_xml
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 1040)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value
        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result

    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-25-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAttachment(ByVal clmHdrID As String, ByVal OrigClmHdrId As String, ByVal report_type As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim pMessage, pFileName, pAttId As New OracleParameter
        Dim l_Result As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Result = "Session Expired"
            Return l_Result
        End If

        Try
            Dim sQuery As String = " DECLARE " &
                                                   " l_att_id NUMBER ; " &
                                                   " l_file_name VARCHAR(100) ; " &
                                                   " l_msg VARCHAR(4000) ; " &
                                                   " l_frm_type varchar2(10) ; " &
                                                   " l_report_name varchar2(60) ; " &
                                      " BEGIN " &
                                              " :P_FILE_NAME := NULL ; " &
                                              " if :P_CLM_HDR_ID is not null then " &
                                                          " IF clm_pkg.get_clm_edi_source(:P_CLM_HDR_ID) IS NOT NULL THEN " &
                                                                  " BEGIN " &
                                                                          " SELECT " &
                                                                                      " frm_typ_code " &
                                                                           " INTO " &
                                                                                      " l_frm_type " &
                                                                          " FROM " &
                                                                                      " claim_hdrs ch " &
                                                                                      " , claim_form_types cft " &
                                                                          " WHERE " &
                                                                                      " ch.clm_hdr_id = :P_CLM_HDR_ID " &
                                                                                      " AND cft.frm_typ_id = ch.frm_typ_id ; " &
                                                                                      " /*-- Determine report name */ " &
                                                                          " IF l_frm_type = 'UB92' THEN " &
                                                                            " IF :P_REPORT_TYPE = 'rdf' THEN" &
                                                                                " l_report_name := 'edi_ub92_clm.rdf' ; " &
                                                                            " ELSIF :P_REPORT_TYPE = 'trdx' THEN" &
                                                                                " l_report_name := 'EdiUb92Clm' ;" &
                                                                            " END IF ; " &
                                                                          " ELSIF l_frm_type = 'HCFA' THEN " &
                                                                            " IF :P_REPORT_TYPE = 'rdf' THEN" &
                                                                                " l_report_name := 'edi_hcfa_clm.rdf' ; " &
                                                                            " ELSIF :P_REPORT_TYPE = 'trdx' THEN" &
                                                                                " l_report_name := 'EdiHcfaClm' ;" &
                                                                            " END IF ; " &
                                                                          " ELSIF l_frm_type = 'DENTAL' THEN " &
                                                                            " IF :P_REPORT_TYPE = 'rdf' THEN" &
                                                                                 " l_report_name := 'edi_dent_clm.rdf' ; " &
                                                                            " ELSIF :P_REPORT_TYPE = 'trdx' THEN" &
                                                                                 " l_report_name := 'EdiDentClm' ;" &
                                                                            " END IF ; " &
                                                                          " END IF ; " &
                                                                          " /*-- Call report*/ " &
                                                                          " IF :P_REPORT_TYPE = 'rdf' THEN" &
                                                                              " sch_rep_pkg.run_report(l_report_name,  " &
                                                                              " 	'FILE',  " &
                                                                              " 	'PDF',  " &
                                                                              " 	ecs_pkg.get_blob_dir('FILE')  " &
                                                                              " 		|| :P_CLM_HDR_ID  " &
                                                                              " 		|| '.pdf', '+P_CLM_HDR_ID=' " &
                                                                              " 		|| :P_CLM_HDR_ID) ; " &
                                                                              " :P_FILE_NAME := :P_CLM_HDR_ID || '.pdf'; " &
                                                                          " ELSIF :P_REPORT_TYPE = 'trdx' THEN " &
                                                                               " telerik_rep_pkg.run_trdx_report('ECS' " &
                                                                                   " , ecs_pkg.get_database_name " &
                                                                                   " , NULL " &
                                                                                   " , l_report_name " &
                                                                                   " , '+P_CLM_HDR_ID=' " &
                                                                                   " || :P_CLM_HDR_ID " &
                                                                                   " , 'BS' " &
                                                                                   " , 'PDF' " &
                                                                                   " , '' " &
                                                                                   " , '' " &
                                                                                   " , '' " &
                                                                                   " , '' " &
                                                                                   " , '' " &
                                                                                   " , '' " &
                                                                                   " , '' " &
                                                                                   " , l_msg " &
                                                                                   " , l_file_name ) ;" &
                                                                               " :P_FILE_NAME := l_file_name ; " &
                                                                           " END IF ; " &
                                                                  " END ; " &
                                                              " ELSE " &
                                                                      " begin " &
                                                                              " select a.att_id " &
                                                                              " into l_att_id " &
                                                                              " from  attachments a " &
                                                                                       " , attachment_types t " &
                                                                              " where a.clm_hdr_id =  :P_CLM_HDR_ID " &
                                                                                      " and a.att_typ_id = t.att_typ_id " &
                                                                                      " and t.att_typ_code ='CLAIM' " &
                                                                                      " and rownum < 2 ;    " &
                                                                      " exception " &
                                                                                  " when no_data_found then " &
                                                                                              " IF :P_ORIG_CLM_HDR_ID IS NOT NULL THEN " &
                                                                                                      " BEGIN " &
                                                                                                              " select a.att_id " &
                                                                                                              " into l_att_id " &
                                                                                                              " from  attachments a " &
                                                                                                                      " , attachment_types t " &
                                                                                                              " where a.clm_hdr_id =  :P_ORIG_CLM_HDR_ID " &
                                                                                                                      " and a.att_typ_id = t.att_typ_id " &
                                                                                                                      " and t.att_typ_code ='CLAIM' " &
                                                                                                                      " and rownum < 2 ; " &
                                                                                                      " EXCEPTION " &
                                                                                                              " WHEN NO_DATA_FOUND THEN " &
                                                                                                                              " l_att_id := NULL ; " &
                                                                                                      " END ; " &
                                                                                              " END IF ; " &
                                                                                      " when others then " &
                                                                                              " null; " &
                                                                                      " end ; " &
                                                                      " END IF ; " &
                                                          " end if ; " &
                                                                              " :P_MESSAGE := 'SUCCESS' ; " &
                                                                              " :P_ATT_ID:=l_att_id; " &
                                                                              " EXCEPTION  " &
                                                                                       " WHEN OTHERS THEN " &
                                                                                      " :P_MESSAGE := 'Error: ' || SQLERRM  ;  " &
                                               " END; "

            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.VarChar, 50).Value = clmHdrID
            cmd.Parameters.Add("P_ORIG_CLM_HDR_ID", OracleType.VarChar, 50).Value = OrigClmHdrId
            cmd.Parameters.Add("P_REPORT_TYPE", OracleType.VarChar, 50).Value = report_type

            pMessage = New OracleParameter("P_MESSAGE", OracleType.Char, 1200)
            pMessage.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pMessage)
            pFileName = New OracleParameter("P_FILE_NAME", OracleType.Char, 1200)
            pFileName.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pFileName)
            pAttId = New OracleParameter("P_ATT_ID", OracleType.Char, 1200)
            pAttId.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pAttId)
            cmd.ExecuteNonQuery()
            con.Close()
            cmd.Dispose()
            pMessage.Value = pMessage.Value.ToString().Trim()
            pFileName.Value = pFileName.Value.ToString().Trim()
            pAttId.Value = pAttId.Value.ToString().Trim()
            If pMessage.Value = "SUCCESS" Then
                l_Result = String.Format("{0}|{1}|{2}", pMessage.Value, pFileName.Value, pAttId.Value)
            Else
                l_Result = pMessage.Value
            End If

        Catch ex As Exception
            l_Result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_Result

    End Function

End Class
