''==========================================================================
'' Purpose: To Print Aging Report - Claims Status Summary.
''
''  Who                     When                        What
''============          ==============          ====================
''  K.Ramsekar              09-May-16               Initial
''  K.Ramsekar              28-Jul-16               Changes for Call Claims Query Screen and Telerik Report Design
''                                                  changed from Landscape to Portrait.
''  K.Ramsekar              16-Aug-16               Changes in OpenWindow() to call Claims Query screen.
''
''  Freeda.S.N              10-Oct-16               To add AjaxLoading Panel
''
''  Malathy S               28-Dec-2016             Channges for Claims Query screen refersh Instead of open a new window
''
''  Ramsekar.K              24-Jan-2017             Implement Paging in rgClaimUser Grid. Query changes (getClaimUser) for performance issue.
''
''  Ramsekar.K              12-Apr-2017             Additional wherecond added in Details Grid Bind function (getClaimUser) and Run Report function GetUnpaidReportFileName.
''                                                  Changed dynamically pass Print Details Report Query in GetUnpaidReportFileName().
''
''  Ramsekar.K              18-Apr-2017             Added Excel Option for Aging Report and Print Details Report.
''
''  Ramsekar.K              19-Apr-2017             Changed all Reports button into image button in Rad Grid command item template.
''  
''  Jusmitha.K              24-May-2017             Added new column Amount to Pay in GetUnpaidReportFileName
''
''  KKSri                   25-May-2017             Fix for replicating the claim informations with Claim Lines
''
''  Sangeetha K             16-Aug-2018             Added a Repriced Amount column in query (GetUnpaidReportFileName).
''
''  Anusha S                12-Mar-2019             Changed Report calling path via ReportsWS webservice.
''
''  GnanaJothi S            06-June-2020            Removed PDF option in rgClaimStatus and rgClaimUser Grid and GetUnpaidReportFileName().
''
''  KKSri                   30-Jul-2020             Added Refund Request Amount next to Amount Paid Column in EXCEL Sheet
''
''  GnanaJothi S            04-Aug-2020             Changed Report calling path via Procedure for the concept of dynamic query excel report in (GetUnpaidReportFileName).
''
''  GnanaJothi S            11-Aug-2020             Removed P_DELIMITER in GetUnpaidReportFileName and set default value for P_DELIMITER in Procedure.
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.IO
Imports Telerik.Reporting
Imports Telerik.ReportViewer
Imports Telerik.ReportViewer.WebForms
Imports System.Xml
Imports ReportsWS

Partial Class Claims_UnpaidClaimsStatusSummary
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim report As New wsBackStage
    Dim totalSlot1 As String = ""
    Dim totalSlot2 As String = ""
    Dim totalSlot3 As String = ""
    Dim totalSlot4 As String = ""
    Dim totalSlot5 As String = ""
    Dim totalSlot6 As String = ""
    Dim P_WHERE As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If rcbUser.SelectedValue = "" Then
            rtbName.Text = "ALL USERS"
        End If
        If Not Page.IsPostBack Then
            rgClaimStatus.DataSource = ""
            rgClaimStatus.Rebind()
            rgClaimUser.DataSource = ""
            rgClaimUser.Rebind()
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ''Added by Anusha on 12-Mar-2019 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunUnpaidClaimsStatusSummaryReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "claim_status_summary_xls", ParamList, "xlsx")
        Return OutFileName
    End Function

    Protected Sub rbGetSummary_Click(sender As Object, e As System.EventArgs) Handles rbGetSummary.Click
        rtbAsOf.Text = Format(DateTime.Now.ToString("MM-dd-yyy hh:mm:ss tt"))
        getClaimStatus()
    End Sub

    Protected Sub getClaimStatus()
        Dim daDTL As New OracleDataAdapter
        Dim dsDTL As New System.Data.DataSet

        Try
            Dim query As String = " SELECT " & _
                                            "           clm_sta_code	clm_sta_code " & _
                                            "           , clm_sta_id	clm_sta_id " & _
                                            "           , complete_flag	complete_flag " & _
                                            "           , slot1	slot1 " & _
                                            "           , slot2	slot2 " & _
                                            "           , slot3	slot3 " & _
                                            "           , slot4	slot4 " & _
                                            "           , slot5	slot5 " & _
                                            "           , slot7	TotalSlot " & _
                                            " FROM " & _
                                            " ( " & _
                                            " SELECT " & _
                                            "           clm_sta_code " & _
                                            "           , clm_sta_id " & _
                                            "           , complete_flag " & _
                                            "           , NVL(slot, 7)         slot " & _
                                            "           , COUNT(*)   cnt " & _
                                            " FROM " & _
                                            " ( " & _
                                            "           SELECT   " & _
                                            "                    cs.clm_sta_code                                  clm_sta_code " & _
                                            "                    , cs.clm_sta_id                                   clm_sta_id " & _
                                            "                    , ch.complete_flag                               complete_flag " & _
                                            "                    , DECODE (SIGN(TRUNC(SYSDATE) - ch.claim_age_date-46) " & _
                                            "                              , -1, DECODE (SIGN(TRUNC(SYSDATE) - ch.claim_age_date-31)  " & _
                                            "                                       , -1, DECODE (SIGN(TRUNC(SYSDATE) - ch.claim_age_date-21) " & _
                                            "                                                 , -1, DECODE (SIGN(TRUNC(SYSDATE) - ch.claim_age_date-6) " & _
                                            "                                                           , -1, 5 " & _
                                            "                                                           , 4 " & _
                                            "                                                           ) " & _
                                            "                                                 , 3 " & _
                                            "                                                 ) " & _
                                            "                                       , 2 " & _
                                            "                                       ) " & _
                                            "                              , 1 " & _
                                            "                              )                                                                            slot      " & _
                                            "           FROM            " & _
                                            "                    claim_status cs    " & _
                                            "                    , claim_hdrs ch      " & _
                                            "           WHERE                     " & _
                                            "                    cs.clm_sta_code IN ( 'PRELOG', 'REPRICE', 'ADJUDICATE', 'AUDIT', 'PAY') " & _
                                            "                    AND cs.clm_sta_id = ch.clm_sta_id " & _
                                            "                    AND NOT EXISTS " & _
                                            "                    ( " & _
                                            "                              SELECT  " & _
                                            "                                       1 " & _
                                            "                              FROM " & _
                                            "                                       claim_hdrs      orig_clm_hdr " & _
                                            "                                       , claim_hdrs    this_clm_hdr " & _
                                            "                              WHERE " & _
                                            "                                       this_clm_hdr.clm_hdr_id           = ch.clm_hdr_id " & _
                                            "                                       AND this_clm_hdr.orig_clm_hdr_id      = orig_clm_hdr.clm_hdr_id " & _
                                            "                                       AND orig_clm_hdr.reversal_clm_hdr_id  = ch.clm_hdr_id " & _
                                            "                    ) " & _
                                            "                    AND DECODE( :P_ORG_USR_ID , NULL, ch.org_usr_id, :P_ORG_USR_ID ) = ch.org_usr_id    " & _
                                            "                    AND EXISTS                 " & _
                                            "                    (          " & _
                                            "                              ( " & _
                                            "                                                 SELECT " & _
                                            "                                                 1 " & _
                                            "                                       FROM " & _
                                            "                                                 DUAL " & _
                                            "                                       WHERE " & _
                                            "                                                 :P_CLAIM_TYPE = 'A' " & _
                                            "                                       UNION ALL " & _
                                            "                                       SELECT " & _
                                            "                                                 1 " & _
                                            "                                       FROM " & _
                                            "                                                 claim_hdrs   ch2 " & _
                                            "                                       WHERE " & _
                                            "                                                 :P_CLAIM_TYPE = 'P' " & _
                                            "                                                 AND ch2.clm_hdr_id = ch.clm_hdr_id " & _
                                            "                                                 AND not_pkg.claim_has_rmi_pend (ch2.clm_hdr_id) = ecs_pkg.const_true " & _
                                            "                                       UNION ALL " & _
                                            "                                       SELECT " & _
                                            "                                                 1 " & _
                                            "                                       FROM " & _
                                            "                                                 claim_hdrs   ch2 " & _
                                            "                                       WHERE " & _
                                            "                                                 :P_CLAIM_TYPE = 'E' " & _
                                            "                                                 AND ch2.clm_hdr_id = ch.clm_hdr_id " & _
                                            "                                                 AND not_pkg.claim_has_rmi_pend (ch2.clm_hdr_id) = ecs_pkg.const_false " & _
                                            "                              ) " & _
                                            "                    ) " & _
                                            "           ) " & _
                                            " GROUP BY " & _
                                            "           clm_sta_code " & _
                                            "           , clm_sta_id " & _
                                            "           , complete_flag " & _
                                            "           , ROLLUP (slot) " & _
                                            " ) " & _
                                            " PIVOT " & _
                                            "           ( " & _
                                            "                    max (cnt) " & _
                                            "           FOR slot IN ('1' as slot1, '2' as slot2, '3' as slot3, '4' as slot4, '5' as slot5, '7' as slot7) " & _
                                            "           ) " & _
                                            " ORDER BY " & _
                                            "           clm_sta_id " & _
                                            "           , complete_flag "


            con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(query, con)

            If rcbUser.SelectedValue <> "" Then
                cmd.Parameters.Add(New OracleParameter("P_ORG_USR_ID", OracleType.Number, 10)).Value = rcbUser.SelectedValue
            Else
                cmd.Parameters.Add(New OracleParameter("P_ORG_USR_ID", OracleType.Number, 10)).Value = DBNull.Value
            End If
            cmd.Parameters.Add(New OracleParameter("P_CLAIM_TYPE", OracleType.VarChar, 10)).Value = rcbFor.SelectedValue
            daDTL.SelectCommand = cmd
            daDTL.Fill(dsDTL)

            rgClaimStatus.DataSource = dsDTL
            rgClaimStatus.Rebind()

        Catch ex As Exception
            ramUnpaidClaims.Alert(ex.Message.Replace("""", "'"))
        Finally
            dsDTL.Dispose()
            daDTL.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

    End Sub

    'Commenetd by Freeda
    'Protected Sub rbAgingReport_Click(sender As Object, e As System.EventArgs) Handles rbAgingReport.Click
    '    Dim paramlist As String = "+P_ORG_USR_ID=" + rcbUser.SelectedValue + "+P_CLAIM_TYPE=" + rcbFor.SelectedValue
    '    report.RunReport("claim_status_summary", "PDF", paramlist)
    'End Sub

    Protected Sub rgClaimStatus_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgClaimStatus.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim rtbSlot1 As RadTextBox = DirectCast(e.Item.FindControl("rtbSlot1"), RadTextBox)
            Dim rtbSlot2 As RadTextBox = DirectCast(e.Item.FindControl("rtbSlot2"), RadTextBox)
            Dim rtbSlot3 As RadTextBox = DirectCast(e.Item.FindControl("rtbSlot3"), RadTextBox)
            Dim rtbSlot4 As RadTextBox = DirectCast(e.Item.FindControl("rtbSlot4"), RadTextBox)
            Dim rtbSlot5 As RadTextBox = DirectCast(e.Item.FindControl("rtbSlot5"), RadTextBox)
            Dim rtbTotal As RadTextBox = DirectCast(e.Item.FindControl("rtbTotal"), RadTextBox)

            If rtbSlot1.Text <> "" Then
                If totalSlot1 = "" Then
                    totalSlot1 = Convert.ToInt32(rtbSlot1.Text)
                Else
                    totalSlot1 = Convert.ToInt32(totalSlot1) + Convert.ToInt32(rtbSlot1.Text)
                End If
            End If

            If rtbSlot2.Text <> "" Then
                If totalSlot2 = "" Then
                    totalSlot2 = Convert.ToInt32(rtbSlot2.Text)
                Else
                    totalSlot2 = Convert.ToInt32(totalSlot2) + Convert.ToInt32(rtbSlot2.Text)
                End If
            End If

            If rtbSlot3.Text <> "" Then
                If totalSlot3 = "" Then
                    totalSlot3 = Convert.ToInt32(rtbSlot3.Text)
                Else
                    totalSlot3 = Convert.ToInt32(totalSlot3) + Convert.ToInt32(rtbSlot3.Text)
                End If
            End If

            If rtbSlot4.Text <> "" Then
                If totalSlot4 = "" Then
                    totalSlot4 = Convert.ToInt32(rtbSlot4.Text)
                Else
                    totalSlot4 = Convert.ToInt32(totalSlot4) + Convert.ToInt32(rtbSlot4.Text)
                End If
            End If

            If rtbSlot5.Text <> "" Then
                If totalSlot5 = "" Then
                    totalSlot5 = Convert.ToInt32(rtbSlot5.Text)
                Else
                    totalSlot5 = Convert.ToInt32(totalSlot5) + Convert.ToInt32(rtbSlot5.Text)
                End If
            End If

            If rtbTotal.Text <> "" Then
                If totalSlot6 = "" Then
                    totalSlot6 = Convert.ToInt32(rtbTotal.Text)
                Else
                    totalSlot6 = Convert.ToInt32(totalSlot6) + Convert.ToInt32(rtbTotal.Text)
                End If
            End If

        ElseIf TypeOf e.Item Is GridFooterItem Then
            Dim rtbTotalSlot1 As RadTextBox = DirectCast(e.Item.FindControl("rtbTotalSlot1"), RadTextBox)
            rtbTotalSlot1.Text = totalSlot1
            Dim rtbTotalSlot2 As RadTextBox = DirectCast(e.Item.FindControl("rtbTotalSlot2"), RadTextBox)
            rtbTotalSlot2.Text = totalSlot2
            Dim rtbTotalSlot3 As RadTextBox = DirectCast(e.Item.FindControl("rtbTotalSlot3"), RadTextBox)
            rtbTotalSlot3.Text = totalSlot3
            Dim rtbTotalSlot4 As RadTextBox = DirectCast(e.Item.FindControl("rtbTotalSlot4"), RadTextBox)
            rtbTotalSlot4.Text = totalSlot4
            Dim rtbTotalSlot5 As RadTextBox = DirectCast(e.Item.FindControl("rtbTotalSlot5"), RadTextBox)
            rtbTotalSlot5.Text = totalSlot5
            Dim rtbFtrTotal As RadTextBox = DirectCast(e.Item.FindControl("rtbFtrTotal"), RadTextBox)
            rtbFtrTotal.Text = totalSlot6
        End If

    End Sub

    'Commented by Freeda
    'Protected Sub rbPrintDetails_Click(sender As Object, e As System.EventArgs) Handles rbPrintDetails.Click
    '    If hfColumnName.Value = "Slot" And hfClmStatusId.Value <> "" Then
    '        If hfSlotNumber.Value = "6" Then
    '            P_WHERE = "SLOT_6"
    '        Else
    '            P_WHERE = "SLOT_NOT_6"
    '        End If
    '    ElseIf hfColumnName.Value = "Total" Then
    '        If hfSlotNumber.Value <> "6" Then
    '            P_WHERE = "TOTAL_NOT_6"
    '        Else
    '            P_WHERE = "TOTAL_6"
    '        End If
    '    End If
    '    Dim paramlist As String = "+P_CLAIM_TYPE=" + rcbFor.SelectedValue + "+P_ORG_USR_ID=" + rcbUser.SelectedValue + "+P_WHERE=" + P_WHERE + "+P_CLM_STA_ID=" + hfClmStatusId.Value + "+P_COMP_FLAG=" + hfCompleteFlag.Value + "+P_SLOT_NUM=" + hfSlotNumber.Value
    '    report.RunTelerikReport("slot_claim", paramlist, "slot_claim_" & Format(System.DateTime.Now, "MMddHmmss"), "pdf")
    'End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getClaimUser(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal ClaimType As String, ByVal OrgUsrId As String, ByVal SlotNumber As String, ByVal claimStatusId As String, ByVal completeFlag As String, ByVal ColumnName As String) As System.Collections.Generic.IList(Of ClaimUser)
        Dim whereCond As String = ""
        Dim slotCond As String = ""
        Dim l_connStr As New ConnString
        Dim con As New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daUser As New OracleDataAdapter
        Dim dsUser As New DataSet
        Dim User As New ClaimUser
        Dim UserList As New System.Collections.Generic.List(Of ClaimUser)
        Dim fromRecNo, toRecNo As Integer

        '-- Initialize Where Condition Variable
        If ClaimType = "A" Then
            whereCond = " 1 = 1 "
        ElseIf ClaimType = "P" Then
            whereCond = " not_pkg.claim_has_rmi_pend (ch.clm_hdr_id) = ecs_pkg.const_true "
        ElseIf ClaimType = "E" Then
            whereCond = " not_pkg.claim_has_rmi_pend (ch.clm_hdr_id) = ecs_pkg.const_false "
        End If

        '-- Exclude Alpha Prime (Reversal) Claims ( This WhereCond is implemented in Query - Ramsekar - 01-24-2017)
        ' whereCond = whereCond + " AND clm_pkg.clm_is_reversal (ch.clm_hdr_id) = ecs_pkg.const_false "

        If ColumnName = "Slot" And claimStatusId <> "" Then
            If OrgUsrId <> "" Then
                whereCond = whereCond + " AND ch.org_usr_id = " & OrgUsrId
            End If

            If SlotNumber = 6 Then
                whereCond = whereCond + " AND ch.clm_sta_id = " & claimStatusId & " AND ch.complete_flag = '" & completeFlag & "'"
            Else
                whereCond = whereCond + " AND ch.clm_sta_id = " & claimStatusId & " AND ch.complete_flag = '" & completeFlag & "' AND ( TRUNC(SYSDATE) - ch.claim_age_date ) "
                If SlotNumber = 1 Then
                    slotCond = " > 45 "
                ElseIf SlotNumber = 2 Then
                    slotCond = " BETWEEN 31 AND 45 "
                ElseIf SlotNumber = 3 Then
                    slotCond = " BETWEEN 21 AND 30 "
                ElseIf SlotNumber = 4 Then
                    slotCond = " BETWEEN 6 AND 20 "
                ElseIf SlotNumber = 5 Then
                    slotCond = " BETWEEN 1 AND 5 "
                Else
                    slotCond = " <= 1 "
                End If
                whereCond = whereCond + slotCond
            End If

            '-- order by Days Desc and then Claim Ref Number ( This OrderBy is implemented in Query - Ramsekar - 01-24-2017)
            ' whereCond = whereCond + " ORDER BY ch.clm_sta_id, ch.complete_flag, ( TRUNC(SYSDATE) - ch.claim_age_date ) DESC, (SELECT username FROM organization_users WHERE org_usr_id = ch.org_usr_id ) "

        ElseIf ColumnName = "Total" Then
            ' --- Added by Ramsekar.K - total records count mismatch (04-12-2017)
            whereCond = whereCond + " AND ch.clm_sta_id IN ( SELECT cs.clm_sta_id FROM claim_status cs WHERE cs.clm_sta_code IN ('PRELOG', 'REPRICE', 'ADJUDICATE', 'AUDIT', 'PAY') ) "

            '-- Check for any user specific
            If OrgUsrId <> "" Then
                whereCond = whereCond + " AND ch.org_usr_id = " & OrgUsrId
            End If

            If SlotNumber <> 6 Then
                whereCond = whereCond + " AND ( TRUNC(SYSDATE) - ch.claim_age_date ) "
                If SlotNumber = 1 Then
                    slotCond = " > 45 "
                ElseIf SlotNumber = 2 Then
                    slotCond = " BETWEEN 31 AND 45 "
                ElseIf SlotNumber = 3 Then
                    slotCond = " BETWEEN 21 AND 30 "
                ElseIf SlotNumber = 4 Then
                    slotCond = " BETWEEN 6 AND 20 "
                ElseIf SlotNumber = 5 Then
                    slotCond = " BETWEEN 1 AND 5 "
                Else
                    slotCond = " <= 1 "
                End If
                whereCond = whereCond + slotCond
            End If
            '-- order by Days Desc and then Claim Ref Number (This OrderBy is implemented in Query - Ramsekar - 01-24-2017)
            'whereCond = whereCond + " ORDER BY ch.clm_sta_id, ch.complete_flag, ( TRUNC(SYSDATE) - ch.claim_age_date ) DESC , (SELECT username FROM organization_users WHERE org_usr_id = ch.org_usr_id ) "

        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            con.Open()
            Dim ClaimsQuery As String = " SELECT " & _
                                        "   q.* " & _
                                        " FROM " & _
                                        " ( " & _
                                        " 		SELECT " & _
                                        " 			ch.clm_hdr_id clmHdrID " & _
                                        " 			, ou.username	userName " & _
                                        " 			, ch.claim_ref	claimRef " & _
                                        " 			, TO_CHAR (ch.received_date, 'MM-DD-RRRR')	receivedDate " & _
                                        " 			, TO_CHAR (ch.repriced_date, 'MM-DD-RRRR')	repricedDate " & _
                                        " 			, TRUNC(SYSDATE) - DECODE(orig_clm_hdr_id, NULL, DECODE(repr_clm_hdr_id,  NULL, TRUNC(LEAST(received_date, NVL(repriced_date, received_date))),TRUNC(received_date)), TRUNC(received_date)) days  " & _
                                        " 			, exm_pkg.get_clm_prev_status ( ch.clm_hdr_id)	PrevStatus " & _
                                        " 			, DECODE (not_pkg.claim_has_rmi_pend (ch.clm_hdr_id), 'TRUE', 'Y', 'FALSE', 'N') pendFlag " & _
                                        " 			, ch.clm_sta_id " & _
                                        " 			, ch.complete_flag " & _
                                        " 			, ch.claim_age_date " & _
                                        "           , ROW_NUMBER() OVER (ORDER BY ch.clm_sta_id, ch.complete_flag, ( TRUNC(SYSDATE) - ch.claim_age_date ) DESC, ou.username, ch.clm_hdr_id)	rnum" & _
                                        " 		FROM " & _
                                        " 			claim_hdrs ch " & _
                                        " 			JOIN organization_users ou ON ( ou.org_usr_id = ch.org_usr_id ) " & _
                                        " 		WHERE " & _
                                                    whereCond &
                                        " 			AND NOT EXISTS ( " & _
                                                                "   SELECT 1 " & _
                                        "         			        FROM     " & _
                                                                "       claim_hdrs  orig_clm_hdr " & _
                                        " 			                WHERE " & _
                                        "  				                ch.orig_clm_hdr_id = orig_clm_hdr.clm_hdr_id " & _
                                        " 				                AND orig_clm_hdr.reversal_clm_hdr_id = ch.clm_hdr_id " & _
                                        " 	) " & _
                                        " ) q " & _
                                        " where rnum between " & fromRecNo & " and " & toRecNo & _
                                        " ORDER BY rnum "

            cmd = New OracleCommand(ClaimsQuery, con)
            daUser.SelectCommand = cmd
            daUser.Fill(dsUser)

            ClaimsQuery = " SELECT " & _
                            " 			count(*) " & _
                            " 		FROM " & _
                            " 			claim_hdrs ch " & _
                            " 			JOIN organization_users ou ON ( ou.org_usr_id = ch.org_usr_id ) " & _
                            " 		WHERE " & _
                                        whereCond &
                            " 			AND NOT EXISTS ( " & _
                            "                               SELECT 1 " & _
                            "         			            FROM     " & _
                            "                                   claim_hdrs  orig_clm_hdr " & _
                            " 			                    WHERE " & _
                            "  				                    ch.orig_clm_hdr_id = orig_clm_hdr.clm_hdr_id            " & _
                            " 				                    AND orig_clm_hdr.reversal_clm_hdr_id = ch.clm_hdr_id    " & _
                            " 	) "

            cmd = New OracleCommand(ClaimsQuery, con)
            Dim Count As Integer = cmd.ExecuteScalar

            For Each dr As DataRow In dsUser.Tables(0).Rows
                User = New ClaimUser
                User.clmHdrID = dr("clmHdrID").ToString
                User.userName = dr("userName").ToString
                User.claimRef = dr("claimRef").ToString
                User.receivedDate = dr("receivedDate").ToString
                User.repricedDate = dr("repricedDate").ToString
                User.days = dr("days").ToString
                User.PrevStatus = dr("PrevStatus").ToString
                User.pendFlag = (dr("pendFlag").ToString = "Y")
                User.RowCount = Count
                User.ErrMsg = "SUCCESS"
                UserList.Add(User)
            Next

        Catch ex As Exception
            User = New ClaimUser
            User.ErrMsg = ex.Message.Replace("""", "'")
            UserList.Add(User)
        Finally
            dsUser.Clear()
            daUser.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return UserList
    End Function

    Public Class ClaimUser
        Private _clmHdrID As Int32
        Private _userName As String
        Private _claimRef As String
        Private _receivedDate As String
        Private _repricedDate As String
        Private _days As String
        Private _prevStatus As String
        Private _pendFlag As Boolean
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property clmHdrID() As Int32
            Get
                Return Me._clmHdrID
            End Get
            Set(ByVal value As Int32)
                If Me._clmHdrID <> value Then
                    Me._clmHdrID = value
                End If
            End Set
        End Property

        Public Property userName() As String
            Get
                Return Me._userName
            End Get
            Set(ByVal value As String)
                If Me._userName <> value Then
                    Me._userName = value
                End If
            End Set
        End Property

        Public Property claimRef() As String
            Get
                Return Me._claimRef
            End Get
            Set(ByVal value As String)
                If Me._claimRef <> value Then
                    Me._claimRef = value
                End If
            End Set
        End Property

        Public Property receivedDate() As String
            Get
                Return Me._receivedDate
            End Get
            Set(ByVal value As String)
                If Me._receivedDate <> value Then
                    Me._receivedDate = value
                End If
            End Set
        End Property

        Public Property repricedDate() As String
            Get
                Return Me._repricedDate
            End Get
            Set(ByVal value As String)
                If Me._repricedDate <> value Then
                    Me._repricedDate = value
                End If
            End Set
        End Property

        Public Property days() As String
            Get
                Return Me._days
            End Get
            Set(ByVal value As String)
                If Me._days <> value Then
                    Me._days = value
                End If
            End Set
        End Property

        Public Property PrevStatus() As String
            Get
                Return Me._prevStatus
            End Get
            Set(ByVal value As String)
                If Me._prevStatus <> value Then
                    Me._prevStatus = value
                End If
            End Set
        End Property

        Public Property pendFlag() As Boolean
            Get
                Return Me._pendFlag
            End Get
            Set(ByVal value As Boolean)
                If Me._pendFlag <> value Then
                    Me._pendFlag = value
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

    Protected Sub rbfile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetUnpaidReportFileName(ByVal ClaimType As String, ByVal OrgUsrId As String, ByVal ColumnName As String, ByVal claimStatusId As String, ByVal SlotNumber As String, ByVal completeFlag As String) As String
        Dim slotCond As String = ""
        Dim whereCond As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim Con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim retVal As String = ""
        Dim Query As String = ""
        Dim destination_file_name, message As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        If ClaimType = "A" Then
            whereCond = " 1 = 1 "
        ElseIf ClaimType = "P" Then
            whereCond = " not_pkg.claim_has_rmi_pend (ch.clm_hdr_id) = ecs_pkg.const_true "
        ElseIf ClaimType = "E" Then
            whereCond = " not_pkg.claim_has_rmi_pend (ch.clm_hdr_id) = ecs_pkg.const_false "
        End If

        If ColumnName = "Slot" And claimStatusId <> "" Then
            If OrgUsrId <> "" Then
                whereCond = whereCond + " AND ch.org_usr_id = " & OrgUsrId
            End If

            If SlotNumber = 6 Then
                whereCond = whereCond + " AND ch.clm_sta_id = " & claimStatusId & " AND ch.complete_flag = '" & completeFlag & "'"
            Else
                whereCond = whereCond + " AND ch.clm_sta_id = " & claimStatusId & " AND ch.complete_flag = '" & completeFlag & "' AND ( TRUNC(SYSDATE) - ch.claim_age_date ) "
                If SlotNumber = 1 Then
                    slotCond = " > 45 "
                ElseIf SlotNumber = 2 Then
                    slotCond = " BETWEEN 31 AND 45 "
                ElseIf SlotNumber = 3 Then
                    slotCond = " BETWEEN 21 AND 30 "
                ElseIf SlotNumber = 4 Then
                    slotCond = " BETWEEN 6 AND 20 "
                ElseIf SlotNumber = 5 Then
                    slotCond = " BETWEEN 1 AND 5 "
                Else
                    slotCond = " <= 1 "
                End If
                whereCond = whereCond + slotCond
            End If

        ElseIf ColumnName = "Total" Then

            whereCond = whereCond + " AND cs.clm_sta_code IN ('PRELOG', 'REPRICE', 'ADJUDICATE', 'AUDIT', 'PAY') "

            If OrgUsrId <> "" Then
                whereCond = whereCond + " AND ch.org_usr_id = " & OrgUsrId
            End If

            If SlotNumber <> 6 Then
                whereCond = whereCond + " AND ( TRUNC(SYSDATE) - ch.claim_age_date ) "
                If SlotNumber = 1 Then
                    slotCond = " > 45 "
                ElseIf SlotNumber = 2 Then
                    slotCond = " BETWEEN 31 AND 45 "
                ElseIf SlotNumber = 3 Then
                    slotCond = " BETWEEN 21 AND 30 "
                ElseIf SlotNumber = 4 Then
                    slotCond = " BETWEEN 6 AND 20 "
                ElseIf SlotNumber = 5 Then
                    slotCond = " BETWEEN 1 AND 5 "
                Else
                    slotCond = " <= 1 "
                End If
                whereCond = whereCond + slotCond
            End If
        End If

        Try
            Query = " SELECT	" &
                                    " 	ch.clm_sta_id						                clm_sta_id	        " &
                                    " 	, DECODE(ch.complete_flag,	" &
                                    " 		'N', 'No',	" &
                                    " 		'Yes')						                    complete_flag	    " &
                                    " 	, ou.username						                username	        " &
                                    " 	, ( TRUNC(SYSDATE) - TRUNC(ch.claim_age_date) )		days_from_received	" &
                                    " 	, cs.clm_sta_code					                clm_sta_code	    " &
                                    " 	, ch.claim_ref						                claim_ref	        " &
                                    " 	, ch.received_date					                received_date	    " &
                                    " 	, ch.repriced_date					                repriced_date	    " &
                                    " 	, ch.org_usr_id						                org_usr_id	        " &
                                    " 	, ch.clm_hdr_id						                clm_hdr_id	        " &
                                    " 	, ch.total_charge					                total_charge	    " &
                                    "   , ( SELECT SUM(cd.amount_paid) FROM claim_details cd WHERE cd.clm_hdr_id = ch.clm_hdr_id )  amount_paid  " &
                                    " 	, exm_pkg.get_clm_grp_num(ch.clm_hdr_id)            grp_num			    " &
                                    "   , DECODE(                                                               " &
                                    "           not_pkg.claim_has_rmi_pend ( ch.clm_hdr_id ),                   " &
                                    "           ecs_pkg.const_true,	'Yes',                                      " &
                                    "           NULL                                                            " &
                                    "           )						is_pending                              " &
                                    " 	, TRIM(ins_pty.NAME ) 	    " &
                                    " 		|| NVL2(ins_pty.suffix, ' ' || ins_pty.suffix, NULL)	            " &
                                    " 		|| NVL2(ins_pty.first_name, ', ' || ins_pty.first_name, NULL )	    " &
                                    " 		|| NVL2(ins_pty.middle_initial, ' ' || ins_pty.middle_initial, NULL )   employee_name	" &
                                    " 	, TRIM(pro_pty.NAME ) 	        " &
                                    " 		|| NVL2(pro_pty.suffix, ' ' || pro_pty.suffix, NULL)	        " &
                                    " 		|| NVL2(pro_pty.first_name, ', ' || pro_pty.first_name, NULL )	" &
                                    " 		|| NVL2(pro_pty.middle_initial, ' ' || pro_pty.middle_initial, NULL ) 	provider_name	" &
                                    " 	, DECODE(ch.insured_pty_id, 	" &
                                    " 		ch.patient_pty_id, NULL,	" &
                                    " 		dep_pty.first_name)				dependent_name	" &
                                    " 	, dep_pty.fid_ssn					dependent_ssn	" &
                                    " 	, COUNT(ch.claim_ref) OVER(PARTITION BY ch.clm_sta_id, ch.complete_flag)    total_claims	" &
                                     "   , ( SELECT SUM(cd.repriced_amount) FROM claim_details cd WHERE cd.clm_hdr_id = ch.clm_hdr_id )  repriced_amount  " &
                                    "	, ( SELECT  " &
                                    "            ROUND(AVG(pym_pkg.get_pym_amt ( p.pym_id ) * -1),2)   " &
                                    "        FROM  " &
                                    "            claim_details   cd " &
                                    "            JOIN claim_detail_payments  cdp ON  ( cd.clm_det_id = cdp.clm_det_id ) " &
                                    "            JOIN payments               p   ON  ( cdp.pym_id = p.pym_id AND p.pym_type = 'REFUND' ) " &
                                    "        WHERE  " &
                                    "            cd.clm_hdr_id = ch.clm_hdr_id " &
                                    "        ) Refund_Req_amt " &
                                    " FROM	" &
                                    " 	claim_hdrs 		ch  " &
                                    " 	JOIN organization_users ou 	ON  ( ch.org_usr_id = ou.org_usr_id )	        " &
                                    " 	JOIN claim_status 	    cs 	ON  ( ch.clm_sta_id = cs.clm_sta_id )	        " &
                                    " 	JOIN parties 		dep_pty	ON  ( ch.patient_pty_id = dep_pty.pty_id )	    " &
                                    " 	JOIN parties		ins_pty	ON	( ins_pty.pty_id = ch.insured_pty_id )	    " &
                                    " 	JOIN parties		pro_pty ON	( pro_pty.pty_id = ch.provider_pty_id )	" &
                                    " WHERE " &
                                        whereCond &
                                    " 	AND NOT EXISTS ( " &
                                                         "  SELECT 1 " &
                                                         "  FROM " &
                                                         "      claim_hdrs  orig_clm_hdr   " &
                                                         "  WHERE " &
                                                         "      ch.orig_clm_hdr_id = orig_clm_hdr.clm_hdr_id " &
                                                         "      AND orig_clm_hdr.reversal_clm_hdr_id = ch.clm_hdr_id " &
                                                         " 	) " &
                                    " ORDER BY	" &
                                    "      ch.clm_sta_id	" &
                                    "      , ch.complete_flag	" &
                                    "      , 4  DESC " &
                                    "      , ou.username " &
                                    "      , ch.clm_hdr_id "
            Con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", Con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 200).Value = "slot_claim_xls"
            cmd.Parameters.Add("P_SQL_QUERY", OracleType.Clob).Value = Query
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
            destination_file_name.Value = destination_file_name.Value.ToString.Trim()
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

End Class
