'=======================================================================================
'' Purpose : To Resend Fax or Mail

''   Who                    When                What  
'' ----------            -----------           -------
''  Jaiyanthi            29-03-2016           Initial
''
''  Vijaya Vaishnavi     14-09-2016           Add StyleSheet
''
''  Sridevi K R          03-11-2016           Change to ucClientAttachments
''
''  Poorna K             31-Mar-2020          Changed the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                            To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''
'' Karthika R            10-Nov-2020         Rdf to Trdx Conversion and TrdxReport calling via New Webservice call.  
'========================================================================================


Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web
Imports System.Web.Services
Imports System.Data
Imports ReportsWS
Partial Class PM_ARResendFaxOrMail
    Inherits System.Web.UI.Page
    Dim l_constr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim report As New wsBackStage
    Dim ReportsWSObj As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        sdsQueueQuery.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        sdsEmpty.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        If Not Page.IsPostBack Then
            tblOutboundType.Visible = False
            rgARQueue.DataSourceID = sdsEmpty.ID
            rgARQueue.Rebind()
            hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        End If

        '' Added by Sridevi on 12-07-2016
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    Protected Sub rbGetARRecord_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetARRecord.Click
        Dim sdr As OracleDataReader
        Dim ArRefNum As String = rtbARRefNo.Text

        rtbFax.Text = ""
        rtbAddress1.Text = ""
        rtbAddr2.Text = ""
        rtbCity.Text = ""
        rtbState.Text = ""
        rtbCarrZip.Text = ""
        rtbNotes.Text = ""
        rtbAttention.Text = ""
        rtbCarName.Text = ""

        rtbPreOutBoundType.Text = ""
        rmtbPreFax.Text = ""
        rtbPreAddress1.Text = ""
        rtbPreAddress2.Text = ""
        rtbPreCity.Text = ""
        rtbPreZip.Text = ""
        rtbPreState.Text = ""
        rtbMailPreAttension.Text = ""
        rtbPreName.Text = ""

        Dim stuInsInfoId As String = ""
        Dim OutBoundStatus As String = ""

        Try
            con.ConnectionString = l_constr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            cmd.Connection = con
            cmd.CommandText = "SELECT " & _
                                        "  paqt.address_1                Address1 " & _
                                        " , paqt.address_2                Address2 " & _
                                        " , paqt.city " & _
                                        " , paqt.state " & _
                                        " , paqt.zip " & _
                                        " , paqt.fax_number " & _
                                        " , paqt.attention_to " & _
                                        " , paqt.pm_ar_queue_txn_id " & _
                                        " , paqt.Notes " & _
                                        " , paqt.outbound_type " & _
                                        " , paqt.carrier_name " & _
                                        " , paqt.stu_ins_info_id " & _
                                        " , paqt.outbound_status " & _
                            "FROM   " & _
                                        " pm_ar_queue_txns  		paqt " & _
                            " WHERE " & _
                                         " paqt.pm_ar_queue_txn_id = " & ArRefNum & ""

            con.Open()

            sdr = cmd.ExecuteReader()
            sdr.Read()
            If sdr.HasRows Then
                stuInsInfoId = sdr("stu_ins_info_id").ToString
                OutBoundStatus = sdr("outbound_status").ToString
                rcbOutBoundType.SelectedValue = sdr("outbound_type").ToString
                rtbFaxAttention.Text = sdr("attention_to").ToString
                rtbFax.Text = sdr("fax_number").ToString
                rtbAddress1.Text = sdr("Address1").ToString
                rtbAddr2.Text = sdr("Address2").ToString
                rtbCity.Text = sdr("city").ToString
                rtbState.Text = sdr("state").ToString
                rtbCarrZip.Text = sdr("zip").ToString
                rtbNotes.Text = sdr("Notes").ToString
                rtbAttention.Text = sdr("attention_to").ToString
                rtbCarName.Text = sdr("carrier_name").ToString


                rtbPreOutBoundType.Text = sdr("outbound_type").ToString
                rtbPreAttension.Text = sdr("attention_to").ToString
                rmtbPreFax.Text = sdr("fax_number").ToString
                rtbPreAddress1.Text = sdr("Address1").ToString
                rtbPreAddress2.Text = sdr("Address2").ToString
                rtbPreCity.Text = sdr("city").ToString
                rtbPreState.Text = sdr("state").ToString
                rtbPreZip.Text = sdr("zip").ToString

                rtbMailPreAttension.Text = sdr("attention_to").ToString
                rtbPreName.Text = sdr("carrier_name").ToString
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        If stuInsInfoId = "" Then
            tblOutboundType.Visible = False
            rgARQueue.DataSourceID = sdsEmpty.ID
            rgARQueue.Rebind()
        End If


        If rcbOutBoundType.SelectedValue <> "" And OutBoundStatus <> "" And stuInsInfoId <> "" And OutBoundStatus = "SENT" Then
            tblOutboundType.Visible = True
        Else
            If stuInsInfoId <> "" Then
                ramARQuery.Alert("There is NO Fax/Mail information for this AR Transaction.")
                tblOutboundType.Visible = False
            End If
        End If



        If stuInsInfoId <> "" Then
            GetArRecords()
        End If


    End Sub

    Protected Sub rgClaimDetails_OnItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs)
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

    Protected Sub rgARQueue_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgARQueue.ItemCommand
        If e.CommandName = "Filter" Or e.CommandName = "Sort" Or e.CommandName = "Page" Or e.CommandName = "ChangePageSize" Then
            GetArRecords()
        End If

        If e.CommandName = RadGrid.ExpandCollapseCommandName Then
            BindPostingDetails(rgARQueue, e.Item.ItemIndex, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pm_ar_queue_txn_id").ToString)
            Dim rgClaimDetails As RadGrid = TryCast(rgARQueue.MasterTableView.Items(e.Item.ItemIndex).ChildItem.FindControl("rgClaimDetails"), RadGrid)

        End If
    End Sub


    Protected Sub rgARQueue_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgARQueue.ItemDataBound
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


    Protected Sub rgClaimDetails_OnItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs)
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
        End If
    End Sub

    Protected Sub rgClaimLines_OnItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs)
        If TypeOf e.Item Is GridDataItem Then

            Dim lnkAllocation As LinkButton = DirectCast(e.Item.FindControl("lnkAllocation"), LinkButton)
            lnkAllocation.OnClientClick = String.Format("return lnkAllocation_OnClientClick('{0}', '{1}', '{2}', '{3}', '{4}');", TryCast(sender, RadGrid).ClientID, e.Item.ItemIndex, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("claimdetno").ToString(), e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("procCode").ToString(), e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("amd_clm_hdr_id").ToString())
        End If
    End Sub

    Public Sub GetArRecords()
        Dim flagWhere As String = ""

        If rtbARRefNo.Text <> "" Then
            If flagWhere <> "" Then
                flagWhere += " AND "
            End If
            flagWhere += " paqt.pm_ar_queue_txn_id = " & rtbARRefNo.Text & " "
        End If
        If flagWhere <> "" Then


            sdsQueueQuery.SelectCommand = " SELECT " & _
                                                             "   paqt.pm_ar_queue_txn_id  " & _
                                                             " , (SELECT TRIM(name)    " & _
                                                             "   || DECODE(suffix, NULL, NULL, ' ' || trim(suffix) )   " & _
                                                             "   || DECODE(first_name, null, '', ', ')   " & _
                                                             "   || TRIM(first_name )     " & _
                                                             "    || DECODE(middle_initial, NULL, NULL, ' ' || trim(middle_initial)) " & _
                                                          " FROM parties WHERE pty_id = stu.pty_id)                                         studentname " & _
                                                              "  , sii.stu_id   " & _
                                                              " , g.name  	schoolname " & _
                                                              "  , ROUND(TRUNC(SYSDATE) - paqt.followup_date)                                        AR_Age " & _
                                                              " , pm_inv_pkg.get_carrier_name(sii.ins_car_id, sii.pm_ins_car_id, stu.grp_id)      pricarriername " & _
                                                              "  , TO_CHAR(paqt.followup_date, 'MM-dd-yyyy') 	                                    Followup_date " & _
                                                              "  , DECODE(paqt.application_name, 'PM', 'HEALTH','ADS', 'ATHLETIC', paqt.application_name )           application_name " & _
                                                              " , pac.description                                                                 Category " & _
                                                              " , paqt.stu_ins_info_id  " & _
                                                              " , ou.username 		Owner " & _
                                                              " , stu.grp_id " & _
                                                              "  , paqt.org_usr_id " & _
                                                              "  , paqt.pm_ar_cat_id " & _
                                                              "  , paqt.application_name                   claimsource " & _
                                                              "  , (SELECT count(a.att_id) FROM attachments a where a.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id ) att_count " & _
                                                              "  , paqt.UTAB_completed_flag  usercompleteFlag " & _
                                                              " , paqt.ar_balance " & _
                                                              " , paqt.open_claims " & _
                                                              " , aa.description    action_desc " & _
                                                              " , ar.description    resp_desc " & _
                                                              " , rou.username  resolved_user " & _
                                                              " , pu.username   port_user " & _
                                                              " , paqt.notes    notes" & _
                                                              " , paqt.System_closed_flag       Systemclosedflag" & _
                                                              " , paqt.Reason                   Reason" & _
                                                              " , paqt.outbound_type " & _
                                                              " , paqt.outbound_status " & _
                                                              " , paqt.Corrected_Flag           CorrectedFlag" & _
                                                              " , paqt.Corrected_note           Corrected_note" & _
                                                              " , paqt.Resolved_on              ResolvedDate" & _
                                                              " , CASE WHEN paqt.ar_resp_id IS NULL AND paqt.system_closed_flag = 'N' THEN 'OPEN' ELSE 'CLOSED' END     status " & _
                                                         " FROM " & _
                                                              " pm_ar_queue_txns  		paqt " & _
                                                              " JOIN student_insurance_info   	sii   	ON    	( sii.stu_ins_info_id = paqt.stu_ins_info_id )  " & _
                                                              " JOIN students 			stu     ON 	( stu.stu_id = sii.stu_id) " & _
                                                              " JOIN pm_ar_categories 		pac	ON 	( pac.pm_ar_cat_id = paqt.pm_ar_cat_id) " & _
                                                              " JOIN groups			g	ON	( stu.grp_id = g.grp_id ) " & _
                                                              " JOIN organization_users		ou	ON	( paqt.org_usr_id = ou.org_usr_id ) " & _
                                                              " LEFT JOIN ar_responses ar       ON ( ar.ar_resp_id = paqt.ar_resp_id ) " & _
                                                              " LEFT JOIN ar_actions    aa      ON ( aa.ar_action_id = paqt.ar_action_id ) " & _
                                                              " LEFT JOIN organization_users		rou	ON	( paqt.resolved_org_usr_id = rou.org_usr_id ) " & _
                                                              " LEFT JOIN portal_users  pu      ON ( pu.port_user_id = paqt.port_user_id ) " & _
                                     " WHERE " & _
                                                              "  " & flagWhere & "" & _
                                      " ORDER BY " & _
                                                        " ResolvedDate DESC NULLS LAST "





            rgARQueue.DataSourceID = sdsQueueQuery.ID
            rgARQueue.Rebind()

        End If
    End Sub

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

    Protected Sub btnHcfaButton_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnHcfaButton.Click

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

    Protected Sub rbResend_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbResend.Click
        con = New OracleConnection(l_constr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim l_msg As OracleParameter
        Dim attension As String
        Dim faxNum As String

        If rtbAttention.Text <> "" Then
            attension = rtbAttention.Text
        Else
            attension = rtbFaxAttention.Text
        End If


        Try
            con.Open()
            cmd = New OracleCommand("PM_AR_PKG.RESEND_AR_FAX", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_PM_AR_Q_TXN_ID", OracleType.Number, 10).Value = Convert.ToDouble(IIf(rtbARRefNo.Text = "", DBNull.Value, rtbARRefNo.Text))
            cmd.Parameters.Add("P_OUTBOUND_TYPE", OracleType.VarChar, 10).Value = rcbOutBoundType.SelectedValue
            cmd.Parameters.Add("P_ADDRESS1", OracleType.VarChar, 60).Value = rtbAddress1.Text
            cmd.Parameters.Add("P_ADDRESS2", OracleType.VarChar, 60).Value = rtbAddr2.Text
            cmd.Parameters.Add("P_CITY", OracleType.VarChar, 30).Value = rtbCity.Text
            cmd.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = rtbState.Text
            cmd.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = rtbCarrZip.Text
            cmd.Parameters.Add("P_FAX_NUMBER", OracleType.VarChar, 20).Value = rtbFax.Text
            cmd.Parameters.Add("P_ATTENTION_TO", OracleType.VarChar, 60).Value = attension
            cmd.Parameters.Add("P_NOTES", OracleType.VarChar, 4000).Value = rtbNotes.Text
            cmd.Parameters.Add("P_CARRIER_NAME", OracleType.VarChar, 125).Value = rtbCarName.Text


            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 1040)
            l_msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_msg)
            cmd.ExecuteNonQuery()

            l_msg.Value = l_msg.Value.ToString().Trim()
            If l_msg.Value.ToString <> "SUCCESS" Then
                ramARQuery.Alert(l_msg.Value.Replace("""", "'").ToString())
            Else
                ramARQuery.Alert("Sent successfully.")

            End If

        Catch ex As Exception
            ramARQuery.Alert(ex.Message.Replace("""", "'").ToString)
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        GetArRecords()
    End Sub

    Protected Sub rbCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCancel.Click
        rtbFax.Text = ""
        rtbAddress1.Text = ""
        rtbAddr2.Text = ""
        rtbCity.Text = ""
        rtbState.Text = ""
        rtbCarrZip.Text = ""
        rtbNotes.Text = ""
        rtbAttention.Text = ""
        rtbCarName.Text = ""
        rtbPreOutBoundType.Text = ""
        rmtbPreFax.Text = ""
        rtbPreAddress1.Text = ""
        rtbPreAddress2.Text = ""
        rtbPreCity.Text = ""
        rtbPreZip.Text = ""
        rtbPreState.Text = ""
        rtbMailPreAttension.Text = ""
        rtbPreName.Text = ""
        tblOutboundType.Visible = False
        rgARQueue.DataSourceID = sdsEmpty.ID
        rgARQueue.Rebind()
        rtbARRefNo.Text = ""
    End Sub
    ''Added by Sridevi on 12-07-2016
    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        Dim rgAttach As RadGrid = TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow).Controls(0).FindControl("rgAttachment")
        Dim cmdItem As GridCommandItem = DirectCast(rgAttach.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        cmdItem.FindControl("AddNewRecordButton").Visible = False
        cmdItem.FindControl("InitInsertButton").Visible = False
    End Sub
End Class


