'=======================================================================================
'' Purpose : To View The all the Records

''   Who                    When                    What  
'' ----------            -----------                -------
'' Kavikumar               23-Nov-2015             Initial
''
'' Kavikumar                12-Feb-2015             Attachment Added and Changed the GetARRecords Query
'' kavikumar                15-Feb- 2015            Fixed The Alignment of Expanded Columns
'' 
'' Kavikumar                25-Feb-2015             To Change Query for getting AR balance
''
'' Jeyashree                01-Mar-2016             To change query to show status  
''
'' Jeyashree                25-Mar-2016             Added NPI, TIN and changed docuement num with check number
'' Vijaya Vaishnavi.J.M     14-Sep-2016             Add StyleSheet
''
'' Sridevi K R              17-Nov-2016             Change ucAttachment.ascx into ucClientAttachment.ascx
''
'' Priyanka C.S.            17-Nov-2017             Added claimcount column,ARHistroy button and fixed resolveddate issuse.
''
'' Deepika G                01-Aug-2018             To add Nutrition as application name for Nutrition claims
''
''Keerthana A               04-Jan-2020             Changed the greater spelling in the alert.
''
'' Karthika R               21-Nov-2020             Rdf to Trdx Conversion and TrdxReport calling via New Webservice call.  
'=========================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class PM_ARQueueQuery
    Inherits System.Web.UI.Page
    Dim l_constr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim report As New wsBackStage
    Dim ReportsWSObj As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        sdsARCategoery.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsUserFilter.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsQueueQuery.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        sdsEmpty.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        If Not Page.IsPostBack Then
            rgARQueue.DataSourceID = sdsEmpty.ID
            rgARQueue.Rebind()
            hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        End If
        rdpReslovedFrom.MaxDate = Date.Now
        rdpResolveTO.MaxDate = Date.Now

        '' Added by Sridevi on 12-07-2016
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsPMSystem.asmx"))
    End Sub

    Protected Sub rbGetARRecord_Click(sender As Object, e As System.EventArgs) Handles rbGetARRecord.Click
        GetArRecords()
    End Sub

    Protected Sub rgClaimDetails_OnItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs)
        Dim rgClaimDetails = TryCast(sender, RadGrid)
        If e.CommandName = RadGrid.ExpandCollapseCommandName Then
            rgClaimDetails.SelectedIndexes.Add(e.Item.ItemIndex)
            rgClaimDetails.Items(e.Item.ItemIndex).Selected = True
            rgClaimDetails.Items(e.Item.ItemIndex).FireCommandEvent("RowClick", "")
            BindPostingValues(rgClaimDetails, e.Item.ItemIndex, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("amd_clm_hdr_id").ToString)
        End If
    End Sub

    Protected Sub BindPostingValues(ByVal rgClaimDetails As RadGrid, ByVal index As Int32, ByVal claimNo As String)
        Try
            Dim rgClaimLines As RadGrid = TryCast(rgClaimDetails.MasterTableView.Items(index).ChildItem.FindControl("rgClaimLines"), RadGrid)
            rgClaimLines.DataSource = getClmLineDetails(claimNo)
            rgClaimLines.Rebind()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
        End Try
    End Sub

    Protected Sub rgARQueue_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgARQueue.ItemCommand
        If e.CommandName = "Filter" Or e.CommandName = "Sort" Or e.CommandName = "Page" Or e.CommandName = "ChangePageSize" Then
            GetArRecords()
        End If

        If e.CommandName = RadGrid.ExpandCollapseCommandName Then
            BindPostingDetails(rgARQueue, e.Item.ItemIndex, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pm_ar_queue_txn_id").ToString)
            Dim rgClaimDetails As RadGrid = TryCast(rgARQueue.MasterTableView.Items(e.Item.ItemIndex).ChildItem.FindControl("rgClaimDetails"), RadGrid)

        End If
    End Sub


    Protected Sub rgARQueue_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgARQueue.ItemDataBound
        For Each item As GridDataItem In rgARQueue.Items
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("background-color", "Transparent")
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("border-width", "0px")

        Next
        If TypeOf e.Item Is GridDataItem Then
            Dim imgAttment As ImageButton = TryCast(e.Item.FindControl("imgAttment"), ImageButton)
            imgAttment.Attributes.Add("onclick", String.Format("javascript: return imgAttment_OnClientClick('{0}');", e.Item.ItemIndex))

            If (e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("att_count") <> "0") Then
                Dim item As GridDataItem = DirectCast(e.Item, GridDataItem)
                TryCast(item("imgAttmentColumn"), GridTableCell).Style.Add("background-color", "#FFB6C1")
            End If
        End If
    End Sub


    Protected Sub rgClaimDetails_OnItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs)
        Dim rgClaimDetails As RadGrid = TryCast(sender, RadGrid)
        For Each item As GridDataItem In rgClaimDetails.Items
            Dim ClmCount As String = rgClaimDetails.MasterTableView.DataKeyValues(item.ItemIndex)("EdiClmCnt").ToString
            If ClmCount = 0 Then
                TryCast(item("hcfaColumn").FindControl("imgBtnAttach"), ImageButton).Visible = False
            End If
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("background-color", "Transparent")
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("border-width", "0px")
        Next
        If TypeOf e.Item Is GridDataItem Then
            Dim imgBtnAttach As ImageButton = DirectCast(e.Item.FindControl("imgbtnAttach"), ImageButton)
            imgBtnAttach.OnClientClick = String.Format("return imgbtnAttach_OnClientClick(this,'{0}');", e.Item.ItemIndex)
            Dim imgARHistory As ImageButton = DirectCast(e.Item.FindControl("imgARHistory"), ImageButton)
            imgARHistory.OnClientClick = String.Format("return imgARHistory_OnClientClick(this,'{0}');", e.Item.ItemIndex)
        End If
        
    End Sub

    Protected Sub rgClaimLines_OnItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs)
        If TypeOf e.Item Is GridDataItem Then

            Dim lnkAllocation As LinkButton = DirectCast(e.Item.FindControl("lnkAllocation"), LinkButton)
            lnkAllocation.OnClientClick = String.Format("return lnkAllocation_OnClientClick('{0}', '{1}', '{2}', '{3}', '{4}');", TryCast(sender, RadGrid).ClientID, e.Item.ItemIndex, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("claimdetno").ToString(), e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("procCode").ToString(), e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("amd_clm_hdr_id").ToString())
        End If
    End Sub


    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgARQueue.MasterTableView.Columns.FindByUniqueName("application_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgARQueue.MasterTableView.Columns.FindByUniqueName("Category").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgARQueue.MasterTableView.Columns.FindByUniqueName("AR_Age").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgARQueue.MasterTableView.Columns.FindByUniqueName("AR_Balance").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgARQueue.MasterTableView.Columns.FindByUniqueName("pricarriername").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgARQueue.MasterTableView.Columns.FindByUniqueName("studentname").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgARQueue.MasterTableView.Columns.FindByUniqueName("action_desc").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgARQueue.MasterTableView.Columns.FindByUniqueName("resp_desc").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgARQueue.MasterTableView.Columns.FindByUniqueName("notes").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgARQueue.MasterTableView.Columns.FindByUniqueName("followup_date").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgARQueue.MasterTableView.Columns.FindByUniqueName("status").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgARQueue.MasterTableView.Columns.FindByUniqueName("resolved_user").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgARQueue.MasterTableView.Columns.FindByUniqueName("ResolvedDate").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgARQueue.MasterTableView.Columns.FindByUniqueName("port_user").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgARQueue.MasterTableView.Columns.FindByUniqueName("Systemclosedflag").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgARQueue.MasterTableView.Columns.FindByUniqueName("Owner").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgARQueue.MasterTableView.Columns.FindByUniqueName("pm_ar_queue_txn_id").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgARQueue.MasterTableView.Columns.FindByUniqueName("userCompleteFlag").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgARQueue.MasterTableView.Columns.FindByUniqueName("Reason").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgARQueue.MasterTableView.Columns.FindByUniqueName("Corrected_note").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgARQueue.MasterTableView.Columns.FindByUniqueName("CorrectedFlag").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgARQueue.MasterTableView.Columns.FindByUniqueName("ClaimCount").CurrentFilterFunction = GridKnownFunction.EqualTo

        '' Added by Sridevi on 12-07-2016
        Dim rgAttach As RadGrid = TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow).Controls(0).FindControl("rgAttachment")
        Dim cmdItem As GridCommandItem = DirectCast(rgAttach.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        cmdItem.FindControl("AddNewRecordButton").Visible = False
        cmdItem.FindControl("InitInsertButton").Visible = False
    End Sub

    Public Function GetArRecords()
        Dim flagWhere As String = ""
        If rcbPMGroup.SelectedValue <> "" Then
            If flagWhere <> "" Then
                flagWhere += " AND "
            End If
            flagWhere += " stu.grp_id = " & rcbPMGroup.SelectedValue & ""
        End If
        If rcbCategory.SelectedValue <> "" Then
            If flagWhere <> "" Then
                flagWhere += " AND "
            End If
            flagWhere += " paqt.pm_ar_cat_id = " & rcbCategory.SelectedValue & ""
        End If
        If rtbClaimNum.Text <> "" Then
            If flagWhere <> "" Then
                flagWhere += " AND "
            End If
            flagWhere += " EXISTS ( SELECT 1 FROM pm_ar_queue_claims pmaqc WHERE pmaqc.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id AND pmaqc.amd_clm_hdr_id = " & rtbClaimNum.Text & ")" & ""
        End If
        If rdpReslovedFrom.SelectedDate IsNot Nothing And rdpResolveTO.SelectedDate IsNot Nothing Then
            If flagWhere <> "" Then
                flagWhere += " AND "
            End If
            flagWhere += " paqt.resolved_on BETWEEN TO_DATE ('" & Format(Convert.ToDateTime(rdpReslovedFrom.SelectedDate), "dd-MMM-yyyy hh:mm:ss tt") & "','DD-MON-YYYY HH:MI:SS AM') AND TO_DATE( '" & Format(Convert.ToDateTime(rdpResolveTO.SelectedDate), "dd-MMM-yyyy hh:mm:ss tt") & "','DD-MON-YYYY HH:MI:SS AM')"

        End If
        If rcbUsers.SelectedValue <> "" Then
            If flagWhere <> "" Then
                flagWhere += " AND "
            End If
            flagWhere += " paqt.org_usr_id = " & rcbUsers.SelectedValue & ""
        End If
        If rcbSearchStud.SelectedValue <> "" Then
            If flagWhere <> "" Then
                flagWhere += " AND "
            End If
            flagWhere += " stu.stu_id = " & rcbSearchStud.SelectedValue & " "
        End If
        If rtbARRefNo.Text <> "" Then
            If flagWhere <> "" Then
                flagWhere += " AND "
            End If
            flagWhere += " paqt.pm_ar_queue_txn_id = " & rtbARRefNo.Text & " "
        End If
        If flagWhere <> "" Then


            sdsQueueQuery.SelectCommand = " SELECT " &
                                                             "   paqt.pm_ar_queue_txn_id  " &
                                                             " , (SELECT TRIM(name)    " &
                                                             "   || DECODE(suffix, NULL, NULL, ' ' || trim(suffix) )   " &
                                                             "   || DECODE(first_name, null, '', ', ')   " &
                                                             "   || TRIM(first_name )     " &
                                                             "    || DECODE(middle_initial, NULL, NULL, ' ' || trim(middle_initial)) " &
                                                          " FROM parties WHERE pty_id = stu.pty_id)                                         studentname " &
                                                              "  , sii.stu_id   " &
                                                              " , g.name  	schoolname " &
                                                              "  , ROUND(TRUNC(SYSDATE) - paqt.followup_date)                                        AR_Age " &
                                                              " , pm_inv_pkg.get_carrier_name(sii.ins_car_id, sii.pm_ins_car_id, stu.grp_id)      pricarriername " &
                                                              "  , paqt.followup_date	                                    Followup_date " &
                                                              "  , DECODE(paqt.application_name, 'PM', 'HEALTH', 'ADS', DECODE (paqt.nutrition_flag , 'N', 'ATHLETIC', 'NUTRITION') , paqt.application_name )           application_name " &
                                                              " , pac.description                                                                 Category " &
                                                              " , paqt.stu_ins_info_id  " &
                                                              " , ou.username 		Owner " &
                                                              " , stu.grp_id " &
                                                              "  , paqt.org_usr_id " &
                                                              "  , paqt.pm_ar_cat_id " &
                                                              "  , paqt.application_name                   claimsource " &
                                                              "  , (SELECT count(a.att_id) FROM attachments a where a.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id ) att_count " &
                                                              "  , paqt.UTAB_completed_flag  usercompleteFlag " &
                                                              " , paqt.ar_balance " &
                                                              " , paqt.open_claims " &
                                                              " , aa.description    action_desc " &
                                                              " , ar.description    resp_desc " &
                                                              " , rou.username  resolved_user " &
                                                              " , pu.username   port_user " &
                                                              " , paqt.notes    notes" &
                                                              " , paqt.System_closed_flag       Systemclosedflag" &
                                                              " , paqt.Reason                   Reason" &
                                                              " , paqt.Corrected_Flag           CorrectedFlag" &
                                                              " , paqt.Corrected_note           Corrected_note" &
                                                              " , paqt.Resolved_on              ResolvedDate" &
                                                              " , (SELECT count(*) FROM pm_ar_queue_claims WHERE pm_Ar_queue_txn_id = paqt.pm_ar_queue_txn_id)  ClaimCount" &
                                                              " , CASE WHEN paqt.ar_resp_id IS NULL AND paqt.system_closed_flag = 'N' THEN 'OPEN' ELSE 'CLOSED' END     status " &
                                                         " FROM " &
                                                              " pm_ar_queue_txns  		paqt " &
                                                              " JOIN student_insurance_info   	sii   	ON    	( sii.stu_ins_info_id = paqt.stu_ins_info_id )  " &
                                                              " JOIN students 			stu     ON 	( stu.stu_id = sii.stu_id) " &
                                                              " JOIN pm_ar_categories 		pac	ON 	( pac.pm_ar_cat_id = paqt.pm_ar_cat_id) " &
                                                              " JOIN groups			g	ON	( stu.grp_id = g.grp_id ) " &
                                                              " JOIN organization_users		ou	ON	( paqt.org_usr_id = ou.org_usr_id ) " &
                                                              " LEFT JOIN ar_responses ar       ON ( ar.ar_resp_id = paqt.ar_resp_id ) " &
                                                              " LEFT JOIN ar_actions    aa      ON ( aa.ar_action_id = paqt.ar_action_id ) " &
                                                              " LEFT JOIN organization_users		rou	ON	( paqt.resolved_org_usr_id = rou.org_usr_id ) " &
                                                              " LEFT JOIN portal_users  pu      ON ( pu.port_user_id = paqt.port_user_id ) " &
                                     " WHERE " &
                                                              "  " & flagWhere & "" &
                                      " ORDER BY " &
                                                        " ResolvedDate DESC NULLS LAST "


            rgARQueue.DataSourceID = sdsQueueQuery.ID

            rgARQueue.Rebind()
        End If
    End Function

    Protected Sub BindPostingDetails(ByVal rgARQueue As RadGrid, ByVal index As Int32, ByVal PmArQueueTxnId As String)
        Try
            Dim rgClaimDetails As RadGrid = TryCast(rgARQueue.MasterTableView.Items(index).ChildItem.FindControl("rgClaimDetails"), RadGrid)
            Dim sdsClaimDetails As SqlDataSource = TryCast(rgARQueue.MasterTableView.Items(index).ChildItem.FindControl("sdsClaimDetails"), SqlDataSource)
            sdsClaimDetails.ConnectionString = l_constr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            sdsClaimDetails.SelectCommand = " SELECT " & _
                                              " DISTINCT  ach.grp_id " & _
                                              " , ach.claim_source " & _
                                              " , ach.total_charge                  amtCharge " & _
                                              " ,TO_CHAR(ach.dos, 'MM-dd-yyyy')   DateOfService " & _
                                              " , pm_inv_pkg.get_clm_open_amt( ach.amd_clm_hdr_id )	clm_open_amt " & _
                                              " , pm_pkg.get_resource_name( ach.orig_pm_res_id )	    provName  " & _
                                              " , parc.pm_ar_queue_txn_id  " & _
                                              " , ach.patient_name " & _
                                              " , ach.amd_clm_hdr_id " & _
                                              " ,parc.Resolved_on " & _
                                              " ,(SELECT username FROM organization_users oru WHERE oru.org_usr_id = parc.resolved_org_usr_id ) ResolvedUser  " & _
                                              " ,parc.system_closed_flag " & _
                                              " ,parc.notes " & _
                                              " ,parc.this_claim_notes " & _
                                              " ,parc.followup_date " & _
                                              " , parc.ar_Amount    AR_amt" & _
                                              " ,CASE WHEN parc.resolved_org_usr_id IS NULL THEN 'OPEN' ELSE 'CLOSED' END  status  " & _
                                              " , ( SELECT COUNT(*) FROM edi_billing_claim_hdrs ebhdr WHERE ebhdr.amd_clm_hdr_id = ach.amd_clm_hdr_id )  EdiClmCnt  " & _
                                              " , ( SELECT NVL(SUM(arcd_p.amount),0) FROM amd_claim_details acd_p JOIN amd_receipt_claim_details arcd_p ON (arcd_p.amd_clm_det_id = acd_p.amd_clm_det_id) WHERE acd_p.amd_clm_hdr_id = ach.amd_clm_hdr_id AND acd_p.bill_method = 'I' AND arcd_p.allocation_type = 'PAYMENT')	payment_posted " & _
                                              " , ( SELECT NVL(SUM(arcd_a.amount),0) FROM amd_claim_details acd_a JOIN amd_receipt_claim_details arcd_a ON (arcd_a.amd_clm_det_id = acd_a.amd_clm_det_id) WHERE acd_a.amd_clm_hdr_id = ach.amd_clm_hdr_id AND acd_a.bill_method = 'I' AND arcd_a.allocation_type = 'WRITEOFF')	adjustment_posted " & _
                                              " , hc.hc_npi " & _
                                              " , hc.hc_tin " & _
                        " FROM  " & _
                             "  pm_ar_queue_claims      parc " & _
                             "  JOIN amd_claim_hdrs     ach         ON      ( ach.amd_clm_hdr_id = parc.amd_clm_hdr_id ) " & _
                             "  JOIN health_centers     hc          ON      ( hc.hc_id = ach.hc_id ) " & _
                        " WHERE " & _
                              " parc.pm_ar_queue_txn_id = " & PmArQueueTxnId & " " & _
                       " ORDER BY " & _
                              " DateOfService  DESC"
            rgClaimDetails.DataSourceID = sdsClaimDetails.ID
            rgClaimDetails.Rebind()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
        End Try
    End Sub

    Protected Sub rgEdiClm_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEdiClm.ItemCommand
        If e.CommandName = "Preview" Then
            Dim OutFileName As String = ""
            Dim clmDetails As String() = TryCast(TryCast(e.CommandSource, ImageButton).NamingContainer.FindControl("hfEdiClmBatHdrID"), HiddenField).Value.Split("|")
            Dim reportName As String = "hcfa_claim_paper"
            Dim paramList As String = "+P_PREVIEW_ONLY=Y+P_EDI_CLM_BAT_ID=" + clmDetails(1) + "+P_EDI_CLM_HDR_ID=" + clmDetails(0)
            If hfDefaultToTrdx.Value = "Y" Then
                OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "HCFAClaimPaper", paramList, "PDF")
                If OutFileName.Split("|")(0) = "SUCCESS" Then
                    report.ShowBlobDirFile(OutFileName.Split("|")(1).ToString)
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(OutFileName.Split("|")(1).ToString)
                End If
            Else
                report.RunReport(reportName, "PDF", paramList)
            End If
        End If
    End Sub

    Protected Sub btnHcfaButton_Click(sender As Object, e As System.EventArgs) Handles btnHcfaButton.Click

        Dim query As String
        Dim l_EdiClmBatId As String = ""
        Try
            con = New OracleConnection(l_constr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            con.Open()
            ' Displays Student's Information
            query = " SELECT " & _
                      " ebhdr.edi_clm_hdr_id ||'|'|| ebhdr.edi_clm_bat_id EdiClmBatId " & _
                 " FROM  " & _
                      " edi_billing_claim_hdrs 		ebhdr " & _
                 " WHERE  " & _
                      " ebhdr.amd_clm_hdr_id =" & hfClmHdrId.Value

            cmd = con.CreateCommand
            cmd.CommandText = query
            l_EdiClmBatId = cmd.ExecuteScalar()

        Catch ex As Exception
            ramARQuery.Alert(ex.Message)
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        GetHcfa(l_EdiClmBatId)
    End Sub

    Protected Sub GetHcfa(ByVal EdiclmBatId As String)
        Dim OutFileName As String = ""
        Dim reportName As String = "hcfa_claim_paper"
        Dim clmDetails As String() = EdiclmBatId.ToString.Split("|")
        Dim paramList As String = "+P_PREVIEW_ONLY=Y+P_EDI_CLM_BAT_ID=" + clmDetails(1) + "+P_EDI_CLM_HDR_ID=" + clmDetails(0)
        If hfDefaultToTrdx.Value = "Y" Then
            OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "HCFAClaimPaper", paramList, "PDF")
            If OutFileName.Split("|")(0) = "SUCCESS" Then
                report.ShowBlobDirFile(OutFileName.Split("|")(1).ToString)
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(OutFileName.Split("|")(1).ToString)
            End If
        Else
            report.RunReport(reportName, "PDF", paramList)
        End If
    End Sub
    <WebMethod(EnableSession:=True)> _
    Public Shared Function getPostedClmDetails(ByVal l_amdClmDetID As String) As Generic.List(Of PostedLineDetails)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim clmList As New System.Collections.Generic.List(Of PostedLineDetails)
        Dim daclmList As New OracleDataAdapter
        Dim dsClmList As New DataSet
        Dim l_claim As New PostedLineDetails
        Try
            query = "    SELECT " & _
                                                              " arcd.amd_rec_clm_det_id " & _
                                                              " , arcd.allocation_code " & _
                                                              " , TO_CHAR(arcd.allocation_date, 'MM-DD-YYYY') allocation_date " & _
                                                              " , (SELECT cac.description FROM claim_allocation_codes cac WHERE cac.allocation_code = arcd.allocation_code)      alloc_description" & _
                                                              " , arcd.allocation_type " & _
                                                              " , arcd.amount " & _
                                                              " , arcd.txn_type " & _
                                                              " , arcd.orig_amd_rec_clm_det_id " & _
                                                              " , arcd.memo " & _
                                                              " , arcd.ar_flag " & _
                                                              " , NVL(pr.document_num, arcd.check_number) document_num" & _
                                                              " , TO_CHAR(prb.pm_rec_bch_date, 'MM-DD-YYYY')    ReceiptDate " & _
                                             " FROM " & _
                                                              " amd_claim_details acd " & _
                                                              " JOIN amd_receipt_claim_details arcd ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " & _
                                                              " LEFT JOIN pm_receipts pr ON ( pr.pm_rec_id = arcd.pm_rec_id ) " & _
                                                              " LEFT JOIN pm_receipt_batches  prb     ON  (prb.pm_rec_bch_id = pr.pm_rec_bch_id) " & _
                                             " WHERE " & _
                                                             " acd.amd_clm_det_id = " & l_amdClmDetID & _
                                                             " AND arcd.allocation_Type IN ('PAYMENT','WRITEOFF') " & _
                                             " ORDER BY " & _
                                                             "allocation_date, allocation_type, txn_type "
            con.Open()
            cmd = New OracleCommand(query, con)
            daclmList.SelectCommand = cmd
            daclmList.Fill(dsClmList)
            For Each drclmList As DataRow In dsClmList.Tables(0).Rows
                l_claim = New PostedLineDetails
                l_claim.amd_rec_clm_det_id = drclmList("amd_rec_clm_det_id").ToString
                l_claim.allocation_code = drclmList("allocation_code").ToString
                l_claim.allocation_date = drclmList("allocation_date").ToString
                l_claim.allocation_type = drclmList("allocation_type").ToString
                l_claim.alloc_description = drclmList("alloc_description").ToString
                l_claim.document_num = drclmList("document_num").ToString
                l_claim.ReceiptDate = drclmList("ReceiptDate").ToString
                l_claim.amount = String.Format("{0:n2}", drclmList("amount"))
                l_claim.txn_type = drclmList("txn_type").ToString
                l_claim.memo = drclmList("memo").ToString
                l_claim.ErrMsg = "SUCCESS"
                clmList.Add(l_claim)
            Next
        Catch ex As Exception
            l_claim = New PostedLineDetails
            l_claim.ErrMsg = ex.Message.ToString.Replace("""", "'")
            clmList.Add(l_claim)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return clmList
    End Function

    Public Class PostedLineDetails
        Private _allocation_code As String
        Private _allocation_date As String
        Private _allocation_type, _alloc_description As String
        Private _amount, _amd_rec_clm_det_id, _document_num, _ReceiptDate As String
        Private _txn_type As String
        Private _memo, _ErrMsg As String

        Public Property alloc_description() As String
            Get
                Return Me._alloc_description
            End Get
            Set(ByVal value As String)
                If Me._alloc_description <> value Then
                    Me._alloc_description = value
                End If
            End Set
        End Property

        Public Property ReceiptDate() As String
            Get
                Return Me._ReceiptDate
            End Get
            Set(ByVal value As String)
                If Me._ReceiptDate <> value Then
                    Me._ReceiptDate = value
                End If
            End Set
        End Property

        Public Property document_num() As String
            Get
                Return Me._document_num
            End Get
            Set(ByVal value As String)
                If Me._document_num <> value Then
                    Me._document_num = value
                End If
            End Set
        End Property

        Public Property amd_rec_clm_det_id As String
            Get
                Return Me._amd_rec_clm_det_id
            End Get
            Set(ByVal value As String)
                If Me._amd_rec_clm_det_id <> value Then
                    Me._amd_rec_clm_det_id = value
                End If
            End Set
        End Property

        Public Property allocation_code As String
            Get
                Return Me._allocation_code
            End Get
            Set(ByVal value As String)
                If Me._allocation_code <> value Then
                    Me._allocation_code = value
                End If
            End Set
        End Property

        Public Property allocation_date As String
            Get
                Return _allocation_date
            End Get
            Set(ByVal value As String)
                If Me._allocation_date <> value Then
                    Me._allocation_date = value
                End If
            End Set
        End Property

        Public Property allocation_type As String
            Get
                Return Me._allocation_type
            End Get
            Set(ByVal value As String)
                If Me._allocation_type <> value Then
                    Me._allocation_type = value
                End If
            End Set
        End Property

        Public Property amount As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property

        Public Property txn_type As String
            Get
                Return Me._txn_type
            End Get
            Set(ByVal value As String)
                If Me._txn_type <> value Then
                    Me._txn_type = value
                End If
            End Set
        End Property

        Public Property memo As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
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
    End Class

    Public Function getClmLineDetails(ByVal l_amdClmHdrID As String) As Generic.List(Of ClaimLineValues)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim clmList As New System.Collections.Generic.List(Of ClaimLineValues)
        Dim daclmList As New OracleDataAdapter
        Dim dsClmList As New DataSet
        Dim l_claim As New ClaimLineValues
        Try
            query = " SELECT " & _
                                                     "  acd.amd_clm_det_id                                   claimdetno " & _
                                                     " , ach.dos                                             dos " & _
                                                     " , (acd.amount_charged * acd.units)                    amtCharge " & _
                                                     " , acd.entered_prc_code                                procCode " & _
                                                     " , NVL2(acd.entered_mod_code,acd.entered_mod_code,NULL) || NVL2(acd.entered_mod_code_2, ', ' || acd.entered_mod_code_2, NULL) || NVL2(acd.entered_mod_code_3, ', ' || acd.entered_mod_code_3, NULL) || NVL2(acd.entered_mod_code_4, ', ' || acd.entered_mod_code_4, NULL) Modifier " & _
                                                                                                          " , acd.dx_sequence " & _
                                                     " , RTRIM( " & _
                                                      " CASE WHEN INSTR(REPLACE(REPLACE(REPLACE(acd.dx_sequence, '10', 'TEN'), '11', 'ELEVEN'), '12', 'TWELVE'), '1') > 0 THEN " & _
                                                      " 	acdc.dx_code || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(REPLACE(acd.dx_sequence, '12', 'TWELVE'), '2') > 0 THEN " & _
                                                      " 	acdc.dx_code_2 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '3') > 0 THEN " & _
                                                      " 	acdc.dx_code_3 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '4') > 0 THEN " & _
                                                      " 	acdc.dx_code_4 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '5') > 0 THEN " & _
                                                      " 	acdc.dx_code_5 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '6') > 0 THEN " & _
                                                      " 	acdc.dx_code_6 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '7') > 0 THEN " & _
                                                      " 	acdc.dx_code_7 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '8') > 0 THEN " & _
                                                      " 	acdc.dx_code_8 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '9') > 0 THEN " & _
                                                      " 	acdc.dx_code_9 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '10') > 0 THEN " & _
                                                      " 	acdc.dx_code_10 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '11') > 0 THEN " & _
                                                      " 	acdc.dx_code_11 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '12') > 0 THEN " & _
                                                      " 	acdc.dx_code_12 " & _
                                                      " END " & _
                                                     " , ', ')	DX_Code	 " & _
                                                     " , ( SELECT pc.description from procedure_codes pc where pc.prc_code = TO_CHAR(acd.entered_prc_code)) cpt_desc " & _
                                                     " , ( SELECT NVL(SUM(arcd_p.amount), 0) FROM amd_receipt_claim_details arcd_p WHERE arcd_p.amd_clm_det_id = acd.amd_clm_det_id AND arcd_p.allocation_type='PAYMENT')  paid_amt " & _
                                                     " , ( SELECT NVL(SUM(arcd_a.amount), 0) FROM amd_receipt_claim_details arcd_a WHERE arcd_a.amd_clm_det_id = acd.amd_clm_det_id AND arcd_a.allocation_type='WRITEOFF')  adj_amt " & _
                                                     " , pm_inv_pkg.get_clm_det_open_amt(acd.amd_clm_det_id) clmDetOpenAmt " & _
                                                     " , acd.posting_status " & _
                                                     " , acd.amd_clm_hdr_id " & _
                                                     " , pm_inv_pkg.get_clm_det_open_amt(acd.amd_clm_det_id) + ( " & _
                                                     " SELECT " & _
                                                                " NVL(SUM(arcd_ar.amount),0) " & _
                                                      " FROM " & _
                                                               " amd_receipt_claim_details	    arcd_ar " & _
                                                      " WHERE " & _
                                                               " arcd_ar.amd_clm_det_id = acd.amd_clm_det_id " & _
                                                               " AND arcd_ar.allocation_type in ('PAYMENT', 'WRITEOFF') " & _
                                                               " AND arcd_ar.ar_flag = 'Y' " & _
                                                               " AND NOT EXISTS ( SELECT 1 FROM amd_claim_ar_writeoffs acaw WHERE acaw.amd_rec_clm_det_id = arcd_ar.amd_rec_clm_det_id ) " & _
                                                      " ) AR_amt" & _
                                           " FROM " & _
                                                    " amd_claim_hdrs ach " & _
                                                    " JOIN amd_claim_details acd ON (acd.amd_clm_hdr_id=ach.amd_clm_hdr_id) " & _
                                                    " LEFT JOIN amd_claim_dx_codes acdc ON ( acdc.amd_clm_hdr_id = acd.amd_clm_hdr_id ) " & _
                                       " WHERE " & _
                                                    " acd.amd_clm_hdr_id = " & l_amdClmHdrID & _
                                                    " AND acd.bill_method = 'I' " & _
                                         " ORDER BY " & _
                                                     " amtCharge desc"
            con.Open()
            cmd = New OracleCommand(query, con)
            daclmList.SelectCommand = cmd
            daclmList.Fill(dsClmList)
            For Each drclmList As DataRow In dsClmList.Tables(0).Rows
                l_claim = New ClaimLineValues
                l_claim.claimdetno = drclmList("claimdetno").ToString
                l_claim.dos = drclmList("dos").ToString
                l_claim.procCode = drclmList("procCode").ToString
                l_claim.DX_Code = drclmList("DX_Code").ToString
                l_claim.cpt_desc = drclmList("cpt_desc").ToString
                l_claim.amd_clm_hdr_id = drclmList("amd_clm_hdr_id").ToString
                l_claim.Modifier = drclmList("Modifier").ToString
                l_claim.paid_amt = String.Format("{0:n2}", drclmList("paid_amt"))
                l_claim.adj_amt = String.Format("{0:n2}", drclmList("adj_amt"))
                l_claim.clmDetOpenAmt = String.Format("{0:n2}", drclmList("clmDetOpenAmt"))
                l_claim.amtCharge = String.Format("{0:n2}", drclmList("amtCharge"))
                l_claim.AR_amt = String.Format("{0:n2}", drclmList("AR_amt"))
                l_claim.ErrMsg = "SUCCESS"
                clmList.Add(l_claim)
            Next
        Catch ex As Exception
            l_claim = New ClaimLineValues
            l_claim.ErrMsg = ex.Message.ToString.Replace("""", "'")
            clmList.Add(l_claim)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return clmList
    End Function

    Public Class ClaimLineValues
        Private _claimdetno As String
        Private _dos As String
        Private _procCode As String
        Private _paid_amt As String
        Private _adj_amt As String
        Private _clmDetOpenAmt, _cpt_desc As String
        Private _amtCharge, _Modifier, _DX_Code As String
        Private _ErrMsg, _amd_clm_hdr_id, _AR_amt As String

        Public Property cpt_desc As String
            Get
                Return Me._cpt_desc
            End Get
            Set(ByVal value As String)
                If Me._cpt_desc <> value Then
                    Me._cpt_desc = value
                End If
            End Set
        End Property

        Public Property DX_Code As String
            Get
                Return Me._DX_Code
            End Get
            Set(ByVal value As String)
                If Me._DX_Code <> value Then
                    Me._DX_Code = value
                End If
            End Set
        End Property

        Public Property Modifier As String
            Get
                Return Me._Modifier
            End Get
            Set(ByVal value As String)
                If Me._Modifier <> value Then
                    Me._Modifier = value
                End If
            End Set
        End Property

        Public Property AR_amt As String
            Get
                Return Me._AR_amt
            End Get
            Set(ByVal value As String)
                If Me._AR_amt <> value Then
                    Me._AR_amt = value
                End If
            End Set
        End Property

        Public Property amd_clm_hdr_id As String
            Get
                Return Me._amd_clm_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._amd_clm_hdr_id <> value Then
                    Me._amd_clm_hdr_id = value
                End If
            End Set
        End Property

        Public Property claimdetno As String
            Get
                Return Me._claimdetno
            End Get
            Set(ByVal value As String)
                If Me._claimdetno <> value Then
                    Me._claimdetno = value
                End If
            End Set
        End Property

        Public Property dos As String
            Get
                Return _dos
            End Get
            Set(ByVal value As String)
                If Me._dos <> value Then
                    Me._dos = value
                End If
            End Set
        End Property

        Public Property procCode As String
            Get
                Return Me._procCode
            End Get
            Set(ByVal value As String)
                If Me._procCode <> value Then
                    Me._procCode = value
                End If
            End Set
        End Property

        Public Property paid_amt As String
            Get
                Return Me._paid_amt
            End Get
            Set(ByVal value As String)
                If Me._paid_amt <> value Then
                    Me._paid_amt = value
                End If
            End Set
        End Property

        Public Property adj_amt As String
            Get
                Return Me._adj_amt
            End Get
            Set(ByVal value As String)
                If Me._adj_amt <> value Then
                    Me._adj_amt = value
                End If
            End Set
        End Property

        Public Property clmDetOpenAmt As String
            Get
                Return Me._clmDetOpenAmt
            End Get
            Set(ByVal value As String)
                If Me._clmDetOpenAmt <> value Then
                    Me._clmDetOpenAmt = value
                End If
            End Set
        End Property

        Public Property amtCharge As String
            Get
                Return Me._amtCharge
            End Get
            Set(ByVal value As String)
                If Me._amtCharge <> value Then
                    Me._amtCharge = value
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
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getEdiClam(ByVal amd_clm_hdr_id As String) As System.Collections.Generic.IList(Of EdiClaimDtls)
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daEdiClam As New OracleDataAdapter
        Dim dsEdiClam As New Data.DataSet
        Dim EdiClam As New System.Collections.Generic.List(Of EdiClaimDtls)
        Dim EdiClamDet As New EdiClaimDtls
        Dim l_connstr As New ConnString
        Dim l_sortExpressions As String = ""
        Dim Query As String
        '    Dim drCarrierUrl As Data.DataRow
        Try
            con.Open()
            Query = " SELECT " & _
                      " ebhdr.edi_clm_hdr_id " & _
                      " , ebhdr.edi_clm_bat_id  " & _
                      " , ebcb.date_submitted " & _
                      " ,  ebhdr.amd_clm_hdr_id ClaimNo " & _
                 " FROM  " & _
                      " edi_billing_claim_hdrs 		ebhdr " & _
                      " JOIN edi_billing_claim_batches  ebcb	ON ( ebcb.edi_clm_bat_id = ebhdr.edi_clm_bat_id ) " & _
                 " WHERE  " & _
                      " ebhdr.amd_clm_hdr_id = " & amd_clm_hdr_id & " " & _
                 " ORDER BY " & _
                      " ebcb.date_submitted DESC "

            cmd = New OracleCommand(Query, con)
            daEdiClam.SelectCommand = cmd
            daEdiClam.Fill(dsEdiClam)

            For Each drClaimBat As DataRow In dsEdiClam.Tables(0).Rows
                EdiClamDet = New EdiClaimDtls
                EdiClamDet.edi_clm_hdr_id = drClaimBat("edi_clm_hdr_id").ToString
                EdiClamDet.edi_clm_bat_id = drClaimBat("edi_clm_bat_id").ToString
                EdiClamDet.date_submitted = drClaimBat("date_submitted").ToString
                EdiClamDet.ClaimNo = drClaimBat("ClaimNo").ToString
                EdiClamDet.ErrMsg = "SUCCESS"
                EdiClam.Add(EdiClamDet)
            Next
        Catch ex As Exception
            EdiClamDet = New EdiClaimDtls
            EdiClamDet.ErrMsg = " Problem in retrieving EDI Claim Details. Please Contact Administrator. " & ex.Message.ToString.Replace("""", "'")
            EdiClam.Add(EdiClamDet)
        Finally
            dsEdiClam.Clear()
            dsEdiClam.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return EdiClam

    End Function

    Public Class EdiClaimDtls
        Private _edi_clm_hdr_id, _edi_clm_bat_id, _date_submitted, _ClaimNo, _ErrMsg As String

        Public Property edi_clm_hdr_id() As String
            Get
                Return Me._edi_clm_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._edi_clm_hdr_id <> value Then
                    Me._edi_clm_hdr_id = value
                End If
            End Set
        End Property

        Public Property edi_clm_bat_id() As String
            Get
                Return Me._edi_clm_bat_id
            End Get
            Set(ByVal value As String)
                If Me._edi_clm_bat_id <> value Then
                    Me._edi_clm_bat_id = value
                End If
            End Set
        End Property

        Public Property date_submitted() As String
            Get
                Return Me._date_submitted
            End Get
            Set(ByVal value As String)
                If Me._date_submitted <> value Then
                    Me._date_submitted = value
                End If
            End Set
        End Property

        Public Property ClaimNo() As String
            Get
                Return Me._ClaimNo
            End Get
            Set(ByVal value As String)
                If Me._ClaimNo <> value Then
                    Me._ClaimNo = value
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
    End Class
    <WebMethod(EnableSession:=True)> _
    Public Shared Function getClmDetailsHistory(ByVal pm_ar_queue_txn_id As String, ByVal amd_clm_hdr_id As String) As Generic.List(Of ClaimDetailsHistory)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim clmList As New System.Collections.Generic.List(Of ClaimDetailsHistory)
        Dim daclmList As New OracleDataAdapter
        Dim dsClmList As New DataSet
        Dim l_claim As New ClaimDetailsHistory
        Try
            query = " SELECT   " & _
                                  " paqt.pm_ar_queue_txn_id        " & _
                                  " , paqt.source_pm_ar_queue_txn_id        " & _
                                  " , TO_CHAR(paqc.resolved_on, 'MM-DD-YYYY HH:MI AM')                                          last_update_date  " & _
                                  " , (SELECT ou.username FROM  organization_users  ou WHERE ou.org_usr_id = paqt.org_usr_id )  user_name " & _
                                  " , pac.description                                                                           category " & _
                                  " , ar.description                                                                            response   " & _
                                  " , pu.username                                                                               PortalUser   " & _
                                  " , paqc.notes  " & _
                                  " , (SELECT count(a.att_id) FROM attachments a where a.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id)  att_count" & _
                                  " , (SELECT org_usr.username FROM organization_users org_usr WHERE org_usr.org_usr_id = paqc.resolved_org_usr_id )    resolver" & _
                                  " , paqc.system_closed_flag  sys_closed " & _
                                  " , paqc.this_claim_notes   this_claim_notes " & _
                            " FROM        " & _
                                  " pm_ar_queue_txns                    paqt  " & _
                                  " JOIN pm_ar_queue_claims             paqc    ON  (paqc.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id AND paqc.amd_clm_hdr_id=" & amd_clm_hdr_id & "  )" & _
                                  " JOIN pm_ar_categories               pac     ON  (pac.pm_ar_cat_id = paqt.pm_ar_cat_id) " & _
                                  " LEFT JOIN ar_responses              ar      ON  (ar.ar_resp_id = paqt.ar_resp_id)" & _
                                  " LEFT JOIN portal_users              pu      ON  (pu.port_user_id = paqt.port_user_id)" & _
                            " WHERE        " & _
                                  " EXISTS (SELECT " & _
                                            "  1 " & _
                                        " FROM " & _
                                            " pm_ar_queue_claims paqc " & _
                                        " WHERE " & _
                                            " paqc.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id " & _
                                            " AND paqc.amd_clm_hdr_id = " & amd_clm_hdr_id & " )       " & _
                                            " AND paqt.pm_ar_queue_txn_id <> " & pm_ar_queue_txn_id & "  " & _
                                        " ORDER BY  paqc.resolved_on desc "

            con.Open()
            cmd = New OracleCommand(query, con)
            daclmList.SelectCommand = cmd
            daclmList.Fill(dsClmList)
            For Each drclmList As DataRow In dsClmList.Tables(0).Rows
                l_claim = New ClaimDetailsHistory
                l_claim.pm_ar_queue_txn_id = drclmList("pm_ar_queue_txn_id").ToString
                l_claim.last_updated_date = drclmList("last_update_date").ToString
                l_claim.user_name = drclmList("user_name").ToString
                l_claim.category = drclmList("category").ToString
                l_claim.response = drclmList("response").ToString
                l_claim.notes = drclmList("notes").ToString
                l_claim.att_count = drclmList("att_count").ToString
                l_claim.resolver = drclmList("resolver").ToString
                l_claim.sys_closed = (drclmList("sys_closed").ToString = "Y")
                l_claim.PortalUser = drclmList("PortalUser").ToString
                l_claim.ThisClaimNotes = drclmList("this_claim_notes").ToString
                l_claim.ErrMsg = "SUCCESS"
                clmList.Add(l_claim)
            Next
        Catch ex As Exception
            l_claim = New ClaimDetailsHistory
            l_claim.ErrMsg = ex.Message.ToString.Replace("""", "'")
            clmList.Add(l_claim)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return clmList
    End Function
    Public Class ClaimDetailsHistory
        Private _pm_ar_queue_txn_id As String
        Private _last_updated_date As String
        Private _user_name As String
        Private _category As String
        Private _response As String
        Private l_portalUser As String
        Private _notes, _ErrMsg, _att_count, _resolver, _this_claim_notes As String
        Private _sysclosed As Boolean

        Public Property sys_closed As Boolean
            Get
                Return Me._sysclosed
            End Get
            Set(ByVal value As Boolean)
                If Me._sysclosed <> value Then
                    Me._sysclosed = value
                End If
            End Set
        End Property


        Public Property resolver As String
            Get
                Return Me._resolver
            End Get
            Set(ByVal value As String)
                If Me._resolver <> value Then
                    Me._resolver = value
                End If
            End Set
        End Property

        Public Property PortalUser As String
            Get
                Return Me.l_portalUser
            End Get
            Set(ByVal value As String)
                If Me.l_portalUser <> value Then
                    Me.l_portalUser = value
                End If
            End Set
        End Property

        Public Property att_count As String
            Get
                Return Me._att_count
            End Get
            Set(ByVal value As String)
                If Me._att_count <> value Then
                    Me._att_count = value
                End If
            End Set
        End Property

        Public Property pm_ar_queue_txn_id As String
            Get
                Return Me._pm_ar_queue_txn_id
            End Get
            Set(ByVal value As String)
                If Me._pm_ar_queue_txn_id <> value Then
                    Me._pm_ar_queue_txn_id = value
                End If
            End Set
        End Property

        Public Property last_updated_date As String
            Get
                Return _last_updated_date
            End Get
            Set(ByVal value As String)
                If Me._last_updated_date <> value Then
                    Me._last_updated_date = value
                End If
            End Set
        End Property

        Public Property user_name As String
            Get
                Return Me._user_name
            End Get
            Set(ByVal value As String)
                If Me._user_name <> value Then
                    Me._user_name = value
                End If
            End Set
        End Property

        Public Property category As String
            Get
                Return Me._category
            End Get
            Set(ByVal value As String)
                If Me._category <> value Then
                    Me._category = value
                End If
            End Set
        End Property

        Public Property response As String
            Get
                Return Me._response
            End Get
            Set(ByVal value As String)
                If Me._response <> value Then
                    Me._response = value
                End If
            End Set
        End Property

        Public Property notes As String
            Get
                Return Me._notes
            End Get
            Set(ByVal value As String)
                If Me._notes <> value Then
                    Me._notes = value
                End If
            End Set
        End Property

        Public Property ThisClaimNotes As String
            Get
                Return Me._this_claim_notes
            End Get
            Set(ByVal value As String)
                If Me._this_claim_notes <> value Then
                    Me._this_claim_notes = value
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
    End Class
End Class



