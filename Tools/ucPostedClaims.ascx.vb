'=====================================================================================
'' Purpose : To view and void the claims
''
'' Parameters : hfPostReceiptID = Optional parameter - If receipt Id is givent, it will bind based on the receipt otherwise it wil show all
''              hfAllowVoid     = Valid values are "allow" or "not_allow"   
''              hfCallingProgram = Optional parameter - Valid Value = Parent page Name (Based on that, bind posted claims)
''
'=====================================================================================
''
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name                           Created By
'' ----------------------------------------------------------------------------------------
'' Tools/ucChargePosting.aspx     PM/PM Receipts                           Balkis
'' PM/VoidPosting.aspx            PM/Void Posting                          Santhi  (This page is removed from production on 18-Jan-2016 )
'' PM/Receipts                    PM/PM Receipts (Query Tab)               Vijayalakshmi
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis                27-May-15             Initial
''  
''  Santhi                24-Aug-15             To bind posted claims, based on hfCallingProgrm hidden field and Change the alignment for Filter Control
''
''  Santhi                24-Aug-15             Remove MyConnStr in sdsPostedClaims
''
''  Balkis                17-Nov-15             Set CaseSensitive=false for rgPostedClaims radgrid.
''
''  Balkis                23-Nov-15             Showed allocation code as linkbutton, while clicking on that show description.
''
''  Balkis                03-Dec-15             Add "AND acd.bill_method = 'I'" condition in BindPostedClaims() and BindPostedClaimDetails().
''
''  Balkis                07-Dec-15             Used "pm_inv_pkg.get_clm_charged_amt(ach.amd_clm_hdr_id)" in BindPostedClaims().
''
''  Balkis                11-Dec-15             Remove "pm_inv_pkg.get_clm_charged_amt(ach.amd_clm_hdr_id)" function and use subquery.
''                                              While Clicking Expand all, expand the nested grid too.
''                                              After click the void button, expand the corresponding record.
''                                              Add excess_amount column in rgPostedClaims radgrid.
''                                              Show claims which has excess amount but not posted along with the posted claims.
''
'' Santhi,Balkis          22-Dec-15             Changed in rgPostedClaims_ItemCommand, rgPostedClaims_OnCommand, BindPostedClaims, for Group filter changes in Void Posting Screen.
''                                              Changed GridTemplateColumn as a GridBoundColumn in 'PostedClaimsClearFilter'. Add DOS column.          
''  
'' Balkis                 13-Jan-16             Add P_PM_REC_ID in PM_INV_PKG.VOID_AMD_REC_CLM_DET procedure.
''                                              Remove the codes required for "VoidPosting.aspx" page. Because this page is removed from production.
''
'' Balkis                 22-Jan-16             Added Payer Control # column in rgPostedClaims radgrid.
''
'' Balkis                 27-Jan-16             Added User column in rgPostingDetails radgrid.
''
'' Balkis                 24-Feb-16             Call "PM_AR_PKG.MNG_AR_CLAIM" procedure after Void.
''
'' Balkis                 13-Apr-16             Modified to show the excluded items.
''
''==================================================================================================================================================  

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Drawing

Partial Class Tools_ucPostedClaims
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsPostedClaims.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsPMSystem.asmx"))

        If Not Page.IsPostBack Then
            hfPostFiltering.Value = "No"
            rgPostedClaims.AllowFilteringByColumn = False

            rgPostedClaims.DataSource = String.Empty
            rgPostedClaims.Rebind()
        End If
    End Sub

    Public Sub BindPostedClaims()
        Dim whereCond1 As String = ""
        Dim whereCond2 As String = ""
        Dim GrpID As String = ""

        Try
            sdsPostedClaims.SelectCommand = " SELECT " & _
                                                     " ach.amd_clm_hdr_id                                   claimNo " & _
                                                     " , acr.charged                                        amtCharged " & _
                                                     " , acr.billed                                         amtBilled " & _
                                                     " , ( SELECT NVL(SUM(arcd_p.amount),0) FROM amd_claim_details acd_p JOIN amd_receipt_claim_details arcd_p ON (arcd_p.amd_clm_det_id = acd_p.amd_clm_det_id) WHERE acd_p.amd_clm_hdr_id = ach.amd_clm_hdr_id AND arcd_p.pm_rec_id = " & hfPostedReceiptID.Value & " AND arcd_p.allocation_type = 'PAYMENT')	payment_posted " & _
                                                     " , ( SELECT NVL(SUM(arcd_a.amount),0) FROM amd_claim_details acd_a JOIN amd_receipt_claim_details arcd_a ON (arcd_a.amd_clm_det_id = acd_a.amd_clm_det_id) WHERE acd_a.amd_clm_hdr_id = ach.amd_clm_hdr_id AND arcd_a.pm_rec_id = " & hfPostedReceiptID.Value & " AND arcd_a.allocation_type = 'WRITEOFF')	adjustment_posted " & _
                                                     " , ( SELECT NVL(SUM(acep.excess_amount),0) FROM amd_clm_excess_pymts acep WHERE acep.amd_clm_hdr_id = ach.amd_clm_hdr_id AND acep.pm_rec_id = " & hfPostedReceiptID.Value & " )   excess_amount " & _
                                                     " , pm_inv_pkg.get_clm_open_amt( ach.amd_clm_hdr_id )	clm_open_amt " & _
                                                     " , pm_pkg.get_student_name( ach.stu_id )		        studName " & _
                                                     " , pm_pkg.get_resource_name( ach.orig_pm_res_id )	    provName " & _
                                                     " , ach.dos " & _
                                                     " , ach.clm_payer_ctrl_num                             payerCtrlNum " & _
                                            " FROM " & _
                                                     " amd_claim_hdrs ach " & _
                                                     " JOIN amd_claim_recons acr ON (acr.amd_clm_hdr_id = ach.amd_clm_hdr_id) " & _
                                            " WHERE " & _
                                                     " EXISTS ( " & _
                                                                      " SELECT " & _
                                                                                    " 1 " & _
                                                                      " FROM " & _
                                                                           " amd_claim_details		acd " & _
                                                                           " JOIN amd_receipt_claim_details	arcd	ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " & _
                                                                      "WHERE " & _
                                                                            " acd.amd_clm_hdr_id = ach.amd_clm_hdr_id " & _
                                                                            " AND arcd.pm_rec_id = " & hfPostedReceiptID.Value & _
                                                                 " )" & _
                                            " UNION ALL " & _
                                            " SELECT " & _
                                            "       acep.amd_clm_hdr_id     claimNo " & _
                                            "       , acr.charged           amtCharged " & _
                                            "       , acr.billed            amtBilled " & _
                                            "       , 0     payment_posted " & _
                                            "       , 0     adjustment_posted " & _
                                            "       , acep.excess_amount " & _
                                            "       , pm_inv_pkg.get_clm_open_amt( acep.amd_clm_hdr_id )	clm_open_amt " & _
                                            "       , pm_pkg.get_student_name( ach.stu_id )		            studName " & _
                                            "       , pm_pkg.get_resource_name( ach.orig_pm_res_id )        provName " & _
                                            "       , ach.dos " & _
                                            "       , ach.clm_payer_ctrl_num                                payerCtrlNum " & _
                                            " FROM " & _
                                            "       amd_clm_excess_pymts acep " & _
                                            "       JOIN amd_claim_hdrs ach ON ( ach.amd_clm_hdr_id = acep.amd_clm_hdr_id ) " & _
                                            "       JOIN amd_claim_recons acr ON (acr.amd_clm_hdr_id = ach.amd_clm_hdr_id) " & _
                                            " WHERE " & _
                                            "       acep.pm_rec_id = " & hfPostedReceiptID.Value & _
                                            "       AND NOT EXISTS ( " & _
                                            "           SELECT " & _
                                            "               1 " & _
                                            "           FROM " & _
                                            "               amd_claim_details		acd " & _
                                            "               JOIN amd_receipt_claim_details	arcd	ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " & _
                                            "           WHERE " & _
                                            "               acd.amd_clm_hdr_id = ach.amd_clm_hdr_id " & _
                                            "               AND arcd.pm_rec_id = " & hfPostedReceiptID.Value & _
                                            "       )" & _
                                            " ORDER BY claimNo "

            rgPostedClaims.DataSourceID = sdsPostedClaims.ID
            rgPostedClaims.Rebind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub

    Protected Sub BindPostedClaimDetails(ByVal index As Int32)
        Try
            Dim rgPostedClaimDetails As RadGrid = TryCast(rgPostedClaims.MasterTableView.Items(index).ChildItem.FindControl("rgPostedClaimDetails"), RadGrid)
            Dim sdsPostedClaimDetails As SqlDataSource = TryCast(rgPostedClaims.MasterTableView.Items(index).ChildItem.FindControl("sdsPostedClaimDetails"), SqlDataSource)
            sdsPostedClaimDetails.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            hfPostedClmHdrID.Value = rgPostedClaims.MasterTableView.Items(index).GetDataKeyValue("claimNo")
            hfStuName.Value = rgPostedClaims.MasterTableView.Items(index).GetDataKeyValue("studName")

            sdsPostedClaimDetails.SelectCommand = " SELECT " & _
                                                    "  acd.amd_clm_det_id                                  claimdetno " & _
                                                    " , ach.dos                                             dos " & _
                                                    " , (acd.amount_charged * acd.units)                    amtCharge " & _
                                                    " , acd.entered_prc_code                                procCode " & _
                                                    " , ( SELECT NVL(SUM(arcd_p.amount), 0) FROM amd_receipt_claim_details arcd_p WHERE arcd_p.amd_clm_det_id = acd.amd_clm_det_id AND arcd_p.pm_rec_id = " & hfPostedReceiptID.Value & " AND arcd_p.allocation_type='PAYMENT')  paid_amt " & _
                                                    " , ( SELECT NVL(SUM(arcd_a.amount), 0) FROM amd_receipt_claim_details arcd_a WHERE arcd_a.amd_clm_det_id = acd.amd_clm_det_id AND arcd_a.pm_rec_id = " & hfPostedReceiptID.Value & " AND arcd_a.allocation_type='WRITEOFF')  adj_amt " & _
                                                    " , pm_inv_pkg.get_clm_det_open_amt(acd.amd_clm_det_id) clmDetOpenAmt " & _
                                                    " , acd.posting_status " & _
                                                    " , ach.amd_clm_hdr_id " & _
                                                    " , acd.bill_method                                     billMethod " & _
                                          " FROM " & _
                                                   " amd_claim_hdrs ach " & _
                                                   " JOIN amd_claim_details acd ON (acd.amd_clm_hdr_id=ach.amd_clm_hdr_id) " & _
                                      " WHERE " & _
                                                   " ach.amd_clm_hdr_id = " & rgPostedClaims.MasterTableView.Items(index).GetDataKeyValue("claimNo") & _
                                        " ORDER BY " & _
                                                    " DECODE(acd.bill_method, 'I', '1', acd.bill_method), amtCharge desc"

            rgPostedClaimDetails.DataSourceID = sdsPostedClaimDetails.ID
            rgPostedClaimDetails.DataBind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub

    Protected Sub BindPostingDetails(ByVal rgPostedClaimDetails As RadGrid, ByVal index As Int32)
        Try
            Dim rgPostingDetails As RadGrid = TryCast(rgPostedClaimDetails.MasterTableView.Items(index).ChildItem.FindControl("rgPostingDetails"), RadGrid)
            Dim sdsPostingDetails As SqlDataSource = TryCast(rgPostedClaimDetails.MasterTableView.Items(index).ChildItem.FindControl("sdsPostingDetails"), SqlDataSource)
            sdsPostingDetails.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            hfProcCode.Value = rgPostedClaimDetails.MasterTableView.Items(index).GetDataKeyValue("procCode")
            hfPostedClmHdrID.Value = rgPostedClaimDetails.MasterTableView.Items(index).GetDataKeyValue("amd_clm_hdr_id").ToString

            sdsPostingDetails.SelectCommand = "    SELECT " & _
                                                          " arcd.amd_rec_clm_det_id " & _
                                                          " , arcd.allocation_code " & _
                                                          " , TO_CHAR(arcd.allocation_date, 'MM-DD-YYYY HH:MI:SS AM') allocation_date " & _
                                                          " , arcd.allocation_type " & _
                                                          " , arcd.amount " & _
                                                          " , arcd.txn_type " & _
                                                          " , arcd.orig_amd_rec_clm_det_id " & _
                                                          " , arcd.memo " & _
                                                          " , acd.amd_clm_det_id " & _
                                                          " , DECODE(" & _
                                                          "     arcd.txn_type" & _
                                                          "         , 'VOID'" & _
                                                          "             , 'DONT_SHOW' " & _
                                                          "         , DECODE(" & _
                                                          "             (SELECT COUNT(*) FROM amd_receipt_claim_details arcd_v WHERE arcd_v.orig_amd_rec_clm_det_id = arcd.amd_rec_clm_det_id)" & _
                                                          "                 , 0" & _
                                                          "                 ,'SHOW'" & _
                                                          "                 , 'DONT_SHOW'" & _
                                                          "     ))  showVoidBtn " & _
                                                          " , arcd.last_updated_by " & _
                                           " FROM " & _
                                                          " amd_claim_details acd " & _
                                                          " JOIN amd_receipt_claim_details arcd ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " & _
                                                          " JOIN pm_receipts pr ON ( pr.pm_rec_id = arcd.pm_rec_id ) " & _
                                         " WHERE " & _
                                                         " acd.amd_clm_det_id = " & rgPostedClaimDetails.MasterTableView.Items(index).GetDataKeyValue("claimdetno") & _
                                                         " AND arcd.pm_rec_id = " & hfPostedReceiptID.Value & _
                                                         " AND arcd.allocation_Type IN ('PAYMENT','WRITEOFF') " & _
                                         " ORDER BY " & _
                                                         "allocation_date, allocation_type, txn_type "

            rgPostingDetails.DataSourceID = sdsPostingDetails.ID
            rgPostingDetails.DataBind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub

    Protected Sub BindAmount()

        Dim l_PMSystem As New wsPMSystem
        Dim ucChargePosting As UserControl = TryCast(Me.Parent.Parent.Parent.Parent.Parent.Parent, UserControl)
        Dim result As String = l_PMSystem.GetChkNumAmt(hfPostedReceiptID.Value)

        If result.Split("|")(0) = "SUCCESS" Then
            TryCast(ucChargePosting.FindControl("lblChkNumValue"), Label).Text = result.Split("|")(1)
            TryCast(ucChargePosting.FindControl("lblBatchDateValue"), Label).Text = String.Format("{0:MM-dd-yyyy}", Convert.ToDateTime(result.Split("|")(5)))

            TryCast(ucChargePosting.FindControl("lblRcptAmountValue"), Label).Text = String.Format("{0:n}", Convert.ToDouble(result.Split("|")(2)))

            If result.Split("|")(3).ToString <> "" Then
                TryCast(ucChargePosting.FindControl("lblRcptPostedAmt"), Label).Text = String.Format("{0:n}", Convert.ToDouble(result.Split("|")(3)))
            Else
                TryCast(ucChargePosting.FindControl("lblRcptPostedAmt"), Label).Text = "0.00"
            End If

            If result.Split("|")(4).ToString <> "" Then
                TryCast(ucChargePosting.FindControl("lblRcptOpenAmt"), Label).Text = String.Format("{0:n}", Convert.ToDouble(result.Split("|")(4)))

            Else
                TryCast(ucChargePosting.FindControl("lblRcptOpenAmt"), Label).Text = "0.00"
                TryCast(ucChargePosting.FindControl("rbPostReceipt"), RadButton).Style.Add("display", "")
            End If

            If result.Split("|")(4).ToString <> "0" Then
                TryCast(ucChargePosting.FindControl("rbPostReceipt"), RadButton).Style.Add("display", "none")
            Else
                TryCast(ucChargePosting.FindControl("rbPostReceipt"), RadButton).Style.Add("display", "")
            End If

        Else
            RadAjaxManager.GetCurrent(Me.Page).Alert(result.Split("|")(1))
        End If

    End Sub

    Protected Sub rgPostedClaims_DataBound(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPostedClaims.DataBound
        For Each item As GridDataItem In rgPostedClaims.Items
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("background-color", "Transparent")
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("border-width", "0px")
        Next
    End Sub

    Protected Sub rgPostedClaims_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPostedClaims.ItemCommand
        If e.CommandName = "ShowFilter" Then
            hfPostFiltering.Value = "Yes"
            rgPostedClaims.AllowFilteringByColumn = True
            TryCast(rgPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "RemoveFilter"
            BindPostedClaims()

        ElseIf e.CommandName = "RemoveFilter" Then
            hfPostFiltering.Value = "No"
            rgPostedClaims.AllowFilteringByColumn = False
            PostedClaimsClearFilter(rgPostedClaims)
            TryCast(rgPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "ShowFilter"
            BindPostedClaims()

        ElseIf e.CommandName = "ClearFilter" Then
            PostedClaimsClearFilter(rgPostedClaims)
            rgPostedClaims.AllowFilteringByColumn = True
            BindPostedClaims()

        ElseIf e.CommandName = "RebindGrid" Or e.CommandName = "Filter" Or e.CommandName = "Sort" Then
            BindPostedClaims()
        End If

        If e.CommandName = RadGrid.ExpandCollapseCommandName Then
            hfPostedExpClaimIndex.Value = e.Item.ItemIndex
            BindPostedClaimDetails(e.Item.ItemIndex)
        End If
    End Sub

    Protected Sub PostedClaimsClearFilter(ByVal filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridBoundColumn Then
                Dim Clumn As GridBoundColumn = TryCast(Col, GridBoundColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPostedClaims_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPostedClaims.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("lnkFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgPostedClaims_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPostedClaims.PreRender
        If rgPostedClaims.AllowFilteringByColumn Then
            hfPostFiltering.Value = "Yes"
            If rgPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                TryCast(rgPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "RemoveFilter"
            End If

        ElseIf Not rgPostedClaims.AllowFilteringByColumn Then
            hfPostFiltering.Value = "No"
            If rgPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                TryCast(rgPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        For Each item As GridDataItem In rgPostedClaims.MasterTableView.Items
            If item.Expanded Then
                item.BackColor = Color.AntiqueWhite
            Else

                If item.ItemType = GridItemType.AlternatingItem Then
                    item.BackColor = Color.FromArgb(224, 224, 224)
                Else
                    item.BackColor = Color.FromArgb(255, 255, 255)
                End If
            End If
        Next
    End Sub

    Protected Sub rgPostedClaimDetails_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs)
        Dim rgPostedClaimDetails As RadGrid = TryCast(sender, RadGrid)
        If e.CommandName = RadGrid.ExpandCollapseCommandName Then
            BindPostingDetails(rgPostedClaimDetails, e.Item.ItemIndex)
        End If
    End Sub

    Protected Sub rgPostedClaimDetails_DataBound(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim rgPostedClaimDetails As RadGrid = TryCast(sender, RadGrid)
        For Each item As GridDataItem In rgPostedClaimDetails.Items
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("background-color", "Transparent")
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("border-width", "0px")

            If hfClmDetID.Value <> "" Then
                If item.GetDataKeyValue("claimdetno").ToString = hfClmDetID.Value Then
                    rgPostedClaimDetails.MasterTableView.Items(item.ItemIndex).Expanded = True
                    BindPostingDetails(rgPostedClaimDetails, item.ItemIndex)
                    hfClmDetID.Value = ""
                End If
            End If

            If item.GetDataKeyValue("billMethod").ToString <> "I" Then
                item.BackColor = Color.Gray
            End If
        Next
    End Sub

    Protected Sub rgPostingDetails_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs)
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            Dim rgPostingDetails As RadGrid = TryCast(sender, RadGrid)
            If hfAllowVoid.Value = "not_allow" Then
                rgPostingDetails.MasterTableView.GetColumn("reversePostingDtl").Display = False
            Else
                rgPostingDetails.MasterTableView.GetColumn("reversePostingDtl").Display = True
            End If

            If e.Item.ItemIndex >= 0 Then
                If e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("showVoidBtn") = "SHOW" Then
                    Dim nestedViewItem As GridNestedViewItem = TryCast(e.Item.Parent.Parent.Parent.Parent.Parent.Parent, GridNestedViewItem)
                    TryCast(dataItem.FindControl("imgPostedRevPostingDtl"), ImageButton).OnClientClick = String.Format("return imgPostedRevPostingDtl_OnClientClick(this,'{0}','{1}','{2}','{3}','{4}','{5}','{6}')", hfPostedClmHdrID.Value, hfStuName.Value, hfProcCode.Value, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("allocation_code").ToString, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("amd_rec_clm_det_id").ToString, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("amd_clm_det_id").ToString, TryCast(nestedViewItem.ParentItem.Parent.Parent.Parent.Parent.Parent.Parent, GridNestedViewItem).ParentItem.ItemIndex)
                    TryCast(dataItem.FindControl("imgPostedRevPostingDtl"), ImageButton).Style.Add("display", "")
                Else
                    TryCast(dataItem.FindControl("imgPostedRevPostingDtl"), ImageButton).OnClientClick = ""
                    TryCast(dataItem.FindControl("imgPostedRevPostingDtl"), ImageButton).Style.Add("display", "none")
                End If

                If dataItem("TxnType").Text = "VOID" Then
                    TryCast(dataItem.FindControl("lnkAllocCode"), LinkButton).ForeColor = Color.Gray
                    dataItem.ForeColor = Color.Gray
                Else
                    If dataItem("allocation_type").Text = "PAYMENT" Then
                        TryCast(dataItem.FindControl("lnkAllocCode"), LinkButton).ForeColor = Color.Green
                        dataItem.ForeColor = Color.Green
                    ElseIf dataItem("allocation_type").Text = "WRITEOFF" Then
                        TryCast(dataItem.FindControl("lnkAllocCode"), LinkButton).ForeColor = Color.Red
                        dataItem.ForeColor = Color.Red
                    End If
                End If
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgPostedClaims.MasterTableView.GetColumn("claimNo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPostedClaims.MasterTableView.GetColumn("dos").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPostedClaims.MasterTableView.GetColumn("amtCharged").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPostedClaims.MasterTableView.GetColumn("amtBilled").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPostedClaims.MasterTableView.GetColumn("payment_posted").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPostedClaims.MasterTableView.GetColumn("adjustment_posted").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPostedClaims.MasterTableView.GetColumn("clm_open_amt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPostedClaims.MasterTableView.GetColumn("excess_amount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPostedClaims.MasterTableView.GetColumn("provName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPostedClaims.MasterTableView.GetColumn("studName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub btnReversePostingDtls_Click(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim AMDRecClmDetID As String = ""
        AMDRecClmDetID = TryCast(TryCast(sender, Button).NamingContainer.FindControl("hfAMDRecClmDetID"), HiddenField).Value
        Dim rgPostedClaimDetails As RadGrid = TryCast(TryCast(TryCast(sender, Button).NamingContainer.Parent.Parent.Parent, RadGrid).Parent.Parent.Parent.Parent.Parent.Parent, RadGrid)
        Dim item As GridNestedViewItem = TryCast(TryCast(TryCast(sender, Button).NamingContainer.Parent.Parent.Parent, RadGrid).Parent.Parent.Parent, GridNestedViewItem)
        Dim parentItem As GridDataItem = TryCast(TryCast(item, GridNestedViewItem).ParentItem, GridDataItem)

        Dim ErrMsg As New OracleParameter
        Try
            con.Open()
            cmd = New OracleCommand("PM_INV_PKG.VOID_AMD_REC_CLM_DET", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_AMD_REC_CLM_DET_ID", OracleType.Number, 10).Value = AMDRecClmDetID
            cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 10).Value = hfPostedReceiptID.Value
            cmd.Parameters.Add("P_VOID_NOTE", OracleType.VarChar, 255).Value = rtbNotes.Text
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert("Successfully Voided this post")
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        'Added by Balkis on 24-Feb-2016 - Begin
        If ErrMsg.Value.ToString = "SUCCESS" Then
            Try
                con.Open()
                cmd = New OracleCommand("PM_AR_PKG.MNG_AR_CLAIM", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = hfPostedClmHdrID.Value
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                If ErrMsg.Value.ToString <> "SUCCESS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
                End If

            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        'Added by Balkis on 24-Feb-2016 - End

        BindAmount()
        BindPostedClaims()
        rgPostedClaims.MasterTableView.Items(hfClmIndex.Value).Expanded = True
        BindPostedClaimDetails(hfClmIndex.Value)
    End Sub

    Protected Sub lnkExpandCollapse_Click(ByVal sender As Object, ByVal e As System.EventArgs)
        If TryCast(sender, LinkButton).Text = "Expand All" Then
            Dim index As Integer = 0
            For Each item As GridDataItem In rgPostedClaims.Items
                BindPostedClaimDetails(index)
                item.Expanded = True

                Dim rgPostedClaimDetails As RadGrid = TryCast(item.ChildItem.FindControl("rgPostedClaimDetails"), RadGrid)
                Dim InnerIndex As Integer = 0
                For Each InnerItem As GridDataItem In rgPostedClaimDetails.Items
                    BindPostingDetails(rgPostedClaimDetails, InnerIndex)
                    InnerItem.Expanded = True
                    InnerIndex = InnerIndex + 1
                Next

                index = index + 1
            Next
            TryCast(sender, LinkButton).Text = "Collapse All"

        Else
            For Each item As GridDataItem In rgPostedClaims.Items
                item.Expanded = False
            Next
            TryCast(sender, LinkButton).Text = "Expand All"
        End If
    End Sub

End Class
