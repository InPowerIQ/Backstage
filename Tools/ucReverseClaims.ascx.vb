'=====================================================================================
'' Purpose : To reverse the claims
''
'' Parameters:  hfRevReceiptID     = Receipt ID
''              hfRevRecpGrpID     = Receipt's Grp ID
''              hfRevValInsCarID   = Receipt's Insurance Carrier ID
''              hfRevValPMInsCarID = Receipt's PM Insurance Carrier ID
''              hfRevRcptCarName   = Receipt's Carrier Name
''              hfRecCheckNo       = Receipt's Document Number
''
'=====================================================================================
''
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name                           Created By
'' ----------------------------------------------------------------------------------------
'' Tools/ucChargePosting.aspx       PM/PM Receipts                       Balkis
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis                03-July-15             Initial
''
''  Balkis                24-Aug-15              Adjust grid height based on browser height.
''                                               Set default value and restrict negative values in additonal allocation codes.
''                                               Bind empty additional alloctions codes after reverse.
''
''  Santhi                24-Aug-15              Remove MyConnStr in sdsRevClaims
''
'' Prasanna               29-Oct-15              Bind Query Modified
''
'' Balkis                 06-Nov-15              Add grp_id as additional parameter in get_carrier_name() function, 
''                                               Modified search condition in BindNotPostedClaims().
''                                               Change Caption to "Claim/Patient's Acc #".
''
'' Balkis                 03-Dec-15              Add "AND acd.bill_method = 'I'" condition in BindReverseClaimDetails() and pass that condition as parameter
''                                               for the function BindRevClaimDetails() in btnRevReverseClaim_Click().
''
'' Balkis                 07-Dec-15              Used "pm_inv_pkg.get_clm_charged_amt(ach.amd_clm_hdr_id)" in BindRevClaims().
''
'' Balkis                 11-Dec-15              Remove "pm_inv_pkg.get_clm_charged_amt(ach.amd_clm_hdr_id)" function and use subquery.
''                                               After clicking the reverse button, expand the corresponding record.
''
'' Balkis                 31-Dec-15              Added order by in BindReverseClaimDetails. Remove memo from rgRevAllocationCodes radgrid.
''                                               Include allowed and discount amount calculation.
''
'' Balkis                 13-Jan-16              Added EnableViewState="false" property in rgRevAllocationCodes radgrid.
''
'' Balkis                 22-Jan-16              Added Payer Control #.
''
'' Balkis                 24-Feb-16              Call "PM_AR_PKG.MNG_AR_CLAIM" procedure after Reverse (Claim level and detail level).
''
'' Balkis                 13-Apr-16              Modified to show the excluded items.
''
''================================================================================================  

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Drawing
Imports System.Data

Partial Class Tools_ucReverseClaims
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsRevClaims.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsPMSystem.asmx"))
        rwRevReverseClaim.VisibleOnPageLoad = False
        rwRevReverseClaim.Visible = False

        If Not Page.IsPostBack Then
            If hfRevReceiptID.Value <> "" Then
                rgReverseClaims.DataSource = String.Empty
                rgReverseClaims.Rebind()
            Else
                BindRevClaims()
            End If
        End If
    End Sub

    Public Sub BindRevClaims()
        Dim wherecond As String = ""

        Try
            If rtbRevClaims.Text <> "" Or hfRevStuID.Value <> "" Then
                If rtbRevClaims.Text <> "" Then

                    wherecond = " AND " & _
                              " ( " & _
                              "   ach.amd_visit_id = '" & rtbRevClaims.Text.Trim & "'" & _
                              "   OR EXISTS ( SELECT 1 FROM edi_billing_claim_hdrs ebch WHERE ebch.amd_clm_hdr_id = ach.amd_clm_hdr_id AND ebch.clm_pat_acct_num = '" & rtbRevClaims.Text.Trim & "' ) " & _
                              " ) "
                End If

                If hfRevStuID.Value <> "" Then
                    If rtbRevClaims.Text <> "" Then
                        wherecond = wherecond + " AND ach.stu_id = " & hfRevStuID.Value
                    Else
                        wherecond = " AND ach.stu_id = " & hfRevStuID.Value
                    End If
                End If

                sdsRevClaims.SelectCommand = " SELECT " & _
                                                     " ach.amd_clm_hdr_id                                    claimNo " & _
                                                     " , ach.dos                                             dos " & _
                                                     " , acr.charged                                         amtCharged " & _
                                                     " , acr.billed                                          amtBilled " & _
                                                     " , pm_inv_pkg.get_clm_posted_amt(ach.amd_clm_hdr_id)   clmPostedAmt " & _
                                                     " , pm_pkg.get_student_name(ach.stu_id)	             studName " & _
                                                     " , pm_pkg.get_resource_name(ach.orig_pm_res_id)        provName " & _
                                                     " , pm_inv_pkg.get_carrier_name(ach.last_sent_ins_car_id, ach.last_sent_pm_ins_car_id,ach.grp_id)  carrierName " & _
                                                     " , DECODE( " & _
                                                     "      ( SELECT COUNT(*) FROM amd_claim_details acd WHERE acd.amd_clm_hdr_id = ach.amd_clm_hdr_id ) " & _
                                                     "      , 0 " & _
                                                     "          , 'DONT_SHOW' " & _
                                                     "      , 'SHOW' ) show_reverse_button " & _
                                                     " , pm_inv_pkg.get_clm_open_amt(ach.amd_clm_hdr_id)     clmOpenAmt " & _
                                                     " , ach.clm_payer_ctrl_num                              payerCtrlNum " & _
                                            " FROM " & _
                                                     " amd_claim_hdrs ach " & _
                                                     " JOIN amd_claim_recons acr ON (acr.amd_clm_hdr_id = ach.amd_clm_hdr_id) " & _
                                            " WHERE " & _
                                                         " ach.grp_id = " & hfRevRecpGrpID.Value & _
                                                        wherecond & _
                                            " ORDER BY ach.dos, ach.amd_clm_hdr_id "


                rgReverseClaims.DataSourceID = sdsRevClaims.ID
                rgReverseClaims.Rebind()
            Else
                rgReverseClaims.DataSourceID = ""
                rgReverseClaims.DataSource = String.Empty
                rgReverseClaims.Rebind()
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub

    Protected Sub BindReverseClaimDetails(ByVal index As Int32)
        Dim rgReverseExcessAmount As RadGrid = TryCast(rgReverseClaims.MasterTableView.Items(index).ChildItem.FindControl("rgReverseExcessAmount"), RadGrid)

        Try
            Dim dlReverseClaimDetails As DataList = TryCast(rgReverseClaims.MasterTableView.Items(index).ChildItem.FindControl("dlReverseClaimDetails"), DataList)
            Dim sdsReverseClaimDetails As SqlDataSource = TryCast(rgReverseClaims.MasterTableView.Items(index).ChildItem.FindControl("sdsReverseClaimDetails"), SqlDataSource)
            sdsReverseClaimDetails.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim lblReverseClaimOpenAmtValue As Label = DirectCast(DirectCast(rgReverseClaims.MasterTableView.GetItems(GridItemType.NestedView)(index), GridNestedViewItem).FindControl("lblReverseClaimOpenAmtValue"), Label)
            Dim lblReversePayerCtrlNumValue As Label = DirectCast(DirectCast(rgReverseClaims.MasterTableView.GetItems(GridItemType.NestedView)(index), GridNestedViewItem).FindControl("lblReversePayerCtrlNumValue"), Label)
            hfRevClmHdrID.Value = rgReverseClaims.MasterTableView.Items(index).GetDataKeyValue("claimNo")
            hfRevStudentName.Value = rgReverseClaims.MasterTableView.Items(index).GetDataKeyValue("studName")
            lblReverseClaimOpenAmtValue.Text = String.Format("{0:n}", Convert.ToDouble(rgReverseClaims.MasterTableView.Items(index).GetDataKeyValue("clmOpenAmt").ToString))
            lblReversePayerCtrlNumValue.Text = rgReverseClaims.MasterTableView.Items(index).GetDataKeyValue("payerCtrlNum").ToString


            sdsReverseClaimDetails.SelectCommand = " SELECT " & _
                                                       " * " & _
                                               " FROM " & _
                                                   " ( " & _
                                                        " SELECT " & _
                                                                   " acd.amd_clm_det_id                            amdClmDetID " & _
                                                                   " , TO_CHAR(acd.dos_from,'MM-dd-yyyy')          dos " & _
                                                                   " , acd.entered_prc_code                        procCode " & _
                                                                   " , (acd.amount_charged * acd.units)            amtCharged " & _
                                                                   " , acd.posting_status " & _
                                                                   " , arcd.allocation_code " & _
                                                                   " , SUM(arcd.amount)                            amount  " & _
                                                                   " , pm_inv_pkg.get_clm_det_open_amt(acd.amd_clm_det_id) clmDetOpenAmt " & _
                                                                   " , acd.bill_method                              billMethod " & _
                                                         " FROM " & _
                                                                   " amd_claim_details 		acd " & _
                                                                   " LEFT JOIN amd_receipt_claim_details	arcd ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " & _
                                                         " WHERE " & _
                                                                   " acd.amd_clm_hdr_id = " & rgReverseClaims.MasterTableView.Items(index).GetDataKeyValue("claimNo") & _
                                                         " GROUP BY " & _
                                                                    " acd.amd_clm_det_id, acd.dos_from, acd.entered_prc_code, acd.amount_charged, acd.units, acd.posting_status, acd.bill_method, arcd.allocation_code " & _
                                                       " ) " & _
                                                       " PIVOT ( " & _
                                                                   " max(amount) " & _
                                                       " FOR " & _
                                                                " allocation_code IN ('ALLOW' ALLOWED, '45' DISCOUNT, 'PI' INS_PAID, '3' CO_PAY, '1' DEDUCTIBLE, '2' CO_INS)) " & _
                                                        " ORDER BY " & _
                                                            " DECODE(billMethod, 'I', '1', billMethod), amdClmDetID "

            If lblReverseClaimOpenAmtValue.Text = 0 Then
                lblReverseClaimOpenAmtValue.Style.Add("color", "green")
            ElseIf lblReverseClaimOpenAmtValue.Text > 0 Then
                lblReverseClaimOpenAmtValue.Style.Add("color", "black")
            ElseIf lblReverseClaimOpenAmtValue.Text < 0 Then
                lblReverseClaimOpenAmtValue.Style.Add("color", "red")
            End If

            dlReverseClaimDetails.DataSourceID = sdsReverseClaimDetails.ID
            dlReverseClaimDetails.DataBind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try

        rgReverseExcessAmount.DataSource = String.Empty
        rgReverseExcessAmount.Rebind()
    End Sub

    Protected Sub BindRevAmount()

        Dim l_PMSystem As New wsPMSystem
        Dim ucChargePosting As UserControl = TryCast(Me.Parent.Parent.Parent.Parent.Parent.Parent, UserControl)
        Dim result As String = l_PMSystem.GetChkNumAmt(hfRevReceiptID.Value)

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

    Protected Sub rgReverseClaims_DataBound(sender As Object, e As System.EventArgs) Handles rgReverseClaims.DataBound
        For Each item As GridDataItem In rgReverseClaims.Items
            TryCast(item("RevExpandColumn").Controls(0), Button).Style.Add("background-color", "Transparent")
            TryCast(item("RevExpandColumn").Controls(0), Button).Style.Add("border-width", "0px")
            TryCast(item("RevExpandColumn").Controls(0), Button).OnClientClick = String.Format("return RevExpandColumn_OnClientClick(this,'{0}','{1}')", item.ItemIndex, item.OwnerTableView.DataKeyValues(item.ItemIndex)("claimNo").ToString)
        Next
    End Sub

    Protected Sub rgReverseClaims_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReverseClaims.ItemCommand
        If e.CommandName = "ShowFilter" Then
            hfRevFiltering.Value = "Yes"
            rgReverseClaims.AllowFilteringByColumn = True
            TryCast(rgReverseClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReverseClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevFilter"), LinkButton).CommandName = "RemoveFilter"
            BindRevClaims()

        ElseIf e.CommandName = "RemoveFilter" Then
            hfRevFiltering.Value = "No"
            rgReverseClaims.AllowFilteringByColumn = False
            RevClaimsClearFilter(rgReverseClaims)
            TryCast(rgReverseClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReverseClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevFilter"), LinkButton).CommandName = "ShowFilter"
            BindRevClaims()

            ElseIf e.CommandName = "ClearFilter" Then
            RevClaimsClearFilter(rgReverseClaims)
            BindRevClaims()
            rgReverseClaims.AllowFilteringByColumn = True

            ElseIf e.CommandName = "RebindGrid" Or e.CommandName = "Filter" Or e.CommandName = "Sort" Then
                BindRevClaims()
            End If

            If e.CommandName = "ExpandCollapseCommandName" Then
                For Each item In e.Item.OwnerTableView.Items
                    item.Expanded = False
                Next

                If hfRevExpCollap.Value = "Expand" Then
                    rgReverseClaims.MasterTableView.Items(hfRevExpClaimIndex.Value).Expanded = True
                    BindReverseClaimDetails(hfRevExpClaimIndex.Value)
                End If
            End If
    End Sub

    Protected Sub RevClaimsClearFilter(ByVal filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clumn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgReverseClaims_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgReverseClaims.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgReverseClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkRevFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRevClearFilter"), LinkButton).Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("lnkRevFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRevClearFilter"), LinkButton).Visible = False
            End If

            If e.Item.ItemIndex >= 0 Then
                Dim imgRevReverseClaim As ImageButton = TryCast(dataItem.FindControl("imgRevReverseClaim"), ImageButton)
                If e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("show_reverse_button") = "SHOW" Then
                    imgRevReverseClaim.Style.Add("display", "")
                    imgRevReverseClaim.OnClientClick = String.Format("return imgRevReverseClaim_OnClientClick('{0}','{1}','{2}')", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("claimNo").ToString(), e.Item.ItemIndex, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("studName").ToString())
                Else
                    imgRevReverseClaim.OnClientClick = ""
                    imgRevReverseClaim.Style.Add("display", "none")
                End If
            End If
        End If
    End Sub

    Protected Sub rgReverseClaims_PreRender(sender As Object, e As System.EventArgs) Handles rgReverseClaims.PreRender
        If rgReverseClaims.AllowFilteringByColumn Then
            hfRevFiltering.Value = "Yes"
            If rgReverseClaims.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                TryCast(rgReverseClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgReverseClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevFilter"), LinkButton).CommandName = "RemoveFilter"
            End If

        ElseIf Not rgReverseClaims.AllowFilteringByColumn Then
            hfRevFiltering.Value = "No"
            If rgReverseClaims.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                TryCast(rgReverseClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgReverseClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgReverseClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRevClearFilter"), LinkButton).Visible = False
            End If
        End If

        For Each item As GridDataItem In rgReverseClaims.MasterTableView.Items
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

    Protected Sub dlReverseClaimDetails_ItemDataBound(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.DataListItemEventArgs)

        If TryCast(e.Item.FindControl("lblReverseProcOpenValue"), Label).Text = 0 Then
            TryCast(e.Item.FindControl("lblReverseProcOpenValue"), Label).Style.Add("color", "green")

        ElseIf TryCast(e.Item.FindControl("lblReverseProcOpenValue"), Label).Text > 0 Then
            TryCast(e.Item.FindControl("lblReverseProcOpenValue"), Label).Style.Add("color", "black")

        ElseIf TryCast(e.Item.FindControl("lblReverseProcOpenValue"), Label).Text < 0 Then
            TryCast(e.Item.FindControl("lblReverseProcOpenValue"), Label).Style.Add("color", "red")
        End If

        If TryCast(e.Item.FindControl("hfReverseBillMethod"), HiddenField).Value <> "I" Then
            e.Item.BackColor = Color.Gray
        End If

        TryCast(e.Item.FindControl("rgReverseJournal"), RadGrid).DataSource = String.Empty
        TryCast(e.Item.FindControl("rgReverseJournal"), RadGrid).Rebind()

        TryCast(e.Item.FindControl("rgReverseAllocationCodes"), RadGrid).DataSource = String.Empty
        TryCast(e.Item.FindControl("rgReverseAllocationCodes"), RadGrid).Rebind()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgReverseClaims.MasterTableView.GetColumn("claimNo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgReverseClaims.MasterTableView.GetColumn("dos").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgReverseClaims.MasterTableView.GetColumn("amtCharged").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgReverseClaims.MasterTableView.GetColumn("amtBilled").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgReverseClaims.MasterTableView.GetColumn("clmPostedAmt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgReverseClaims.MasterTableView.GetColumn("provName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgReverseClaims.MasterTableView.GetColumn("studName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgReverseClaims.MasterTableView.GetColumn("carrierName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub BindRevClaimDetails(ByVal index As Int32, ByVal wherecond As String)

        hfRevClmHdrID.Value = rgReverseClaims.MasterTableView.Items(index).GetDataKeyValue("claimNo")
        hfRevStudentName.Value = rgReverseClaims.MasterTableView.Items(index).GetDataKeyValue("studName")
        lblCarNameValue.Text = rgReverseClaims.MasterTableView.Items(index).GetDataKeyValue("carrierName").ToString
        lblStudNameValue.Text = rgReverseClaims.MasterTableView.Items(index).GetDataKeyValue("studName").ToString
        lblRevClaimOpenAmtValue.Text = String.Format("{0:n}", Convert.ToDouble(rgReverseClaims.MasterTableView.Items(index).GetDataKeyValue("clmOpenAmt").ToString))
        lblRevPayerCtrlNumValue.Text = rgReverseClaims.MasterTableView.Items(index).GetDataKeyValue("payerCtrlNum").ToString


        Dim da As New OracleDataAdapter
        Dim ds As New System.Data.DataSet

        Try
            con.Open()
            Dim dsdlRevClaimDetails As String = " SELECT " & _
                                                    " acd.amd_clm_det_id                                    amdClmDetID " & _
                                                    " , TO_CHAR(acd.dos_from,'MM-dd-yyyy')                  dos " & _
                                                    " , acd.entered_prc_code                                procCode " & _
                                                    " , (acd.amount_charged * acd.units)                    amtCharged " & _
                                                    " , acd.posting_status " & _
                                                    " , pm_inv_pkg.get_clm_det_open_amt(acd.amd_clm_det_id) clmDetOpenAmt " & _
                                                    " , acd.bill_method                                     billMethod " & _
                                            " FROM " & _
                                                    " amd_claim_details 		acd " & _
                                            " WHERE " & _
                                                    wherecond & _
                                            " ORDER BY " & _
                                                    " DECODE(acd.bill_method, 'I', '1', acd.bill_method), acd.amd_clm_det_id "

            cmd = New OracleCommand(dsdlRevClaimDetails, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            dlRevClaimDetails.DataSource = ds
            dlRevClaimDetails.DataBind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        rgRevExcessAmount.DataSource = String.Empty
        rgRevExcessAmount.Rebind()
    End Sub

    Protected Sub btnRevReverseClaim_Click(sender As Object, e As System.EventArgs) Handles btnRevReverseClaim.Click
        Dim ErrMsg As New OracleParameter

        Try
            con.Open()
            cmd = New OracleCommand("PM_INV_PKG.REVERSE_AMD_CLAIM", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = hfRevClmHdrID.Value
            cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 10).Value = hfRevReceiptID.Value
            cmd.Parameters.Add("P_REVERSE_NOTE", OracleType.VarChar, 255).Value = rtbRevNotes.Text
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        If ErrMsg.Value.ToString = "SUCCESS" Then
            'Added by Balkis on 24-Feb-2016 - Begin
            Try
                con.Open()
                cmd = New OracleCommand("PM_AR_PKG.MNG_AR_CLAIM", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = hfRevClmHdrID.Value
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
            'Added by Balkis on 24-Feb-2016 - End

            If hfRevExpClaimIndex.Value <> "" Then
                If rgReverseClaims.MasterTableView.Items(hfRevExpClaimIndex.Value).Expanded = True Then
                    hfClaimExpanded.Value = "Y"
                Else
                    hfClaimExpanded.Value = "N"
                End If
            Else
                hfClaimExpanded.Value = "N"
            End If

            BindRevClaimDetails(hfRevExpClaimIndex.Value, "acd.amd_clm_hdr_id = " & rgReverseClaims.MasterTableView.Items(hfRevExpClaimIndex.Value).GetDataKeyValue("claimNo"))
            rbRevCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            rtbNotes.Text = ""
            rwRevReverseClaim.VisibleOnPageLoad = True
            rwRevReverseClaim.Visible = True
        End If
    End Sub

    Protected Sub btnRevReverseClaimDtls_Click(sender As Object, e As System.EventArgs)
        Dim claimDetID As String = ""
        claimDetID = TryCast(TryCast(sender, Button).NamingContainer.FindControl("hfReverseClaimDetID"), HiddenField).Value
        Dim ErrMsg As New OracleParameter

        Try
            con.Open()
            cmd = New OracleCommand("PM_INV_PKG.REVERSE_AMD_CLM_DET", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_AMD_CLM_DET_ID", OracleType.Number, 10).Value = claimDetID
            cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 10).Value = hfRevReceiptID.Value
            cmd.Parameters.Add("P_REVERSE_NOTE", OracleType.VarChar, 255).Value = rtbRevNotes.Text
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        If ErrMsg.Value.ToString = "SUCCESS" Then
            'Added by Balkis on 24-Feb-2016 - Begin
            Try
                con.Open()
                cmd = New OracleCommand("PM_AR_PKG.MNG_AR_CLAIM", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = hfRevClmHdrID.Value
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
            'Added by Balkis on 24-Feb-2016 - End

            hfClaimExpanded.Value = "Y"
            BindRevClaimDetails(hfRevExpClaimIndex.Value, "acd.amd_clm_det_id = " & claimDetID)
            rbRevCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            rtbNotes.Text = ""
            rwRevReverseClaim.VisibleOnPageLoad = True
            rwRevReverseClaim.Visible = True
        End If
    End Sub

    Protected Sub dlRevClaimDetails_ItemDataBound(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.DataListItemEventArgs)
        Dim sdsReversedPayments As SqlDataSource = TryCast(e.Item.FindControl("sdsReversedPayments"), SqlDataSource)
        sdsReversedPayments.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        sdsReversedPayments.SelectCommand = " SELECT " & _
                                                       " arcd.allocation_code " & _
                                                       " , arcd.amount " & _
                                                       " , TO_CHAR(arcd.allocation_date,'MM-DD-YYYY HH:MI:SS AM') allocation_date " & _
                                             " FROM " & _
                                                       " amd_receipt_claim_details arcd " & _
                                             " WHERE " & _
                                                       " arcd.amd_clm_det_id = " & TryCast(e.Item.FindControl("hfRevClaimDetID"), HiddenField).Value & _
                                                       " AND arcd.pm_rec_id = " & hfRevReceiptID.Value & _
                                                       " AND arcd.txn_type = 'REVERSE'" & _
                                            " ORDER BY arcd.allocation_date DESC "
        
        TryCast(e.Item.FindControl("rgReversedPymts"), RadGrid).DataSourceID = sdsReversedPayments.ID
        TryCast(e.Item.FindControl("rgReversedPymts"), RadGrid).DataBind()

        If TryCast(e.Item.FindControl("lblRevProcOpenValue"), Label).Text = 0 Then
            TryCast(e.Item.FindControl("lblRevProcOpenValue"), Label).Style.Add("color", "green")
            TryCast(e.Item.FindControl("rntRevAllwdAmt"), RadNumericTextBox).ReadOnly = True
            TryCast(e.Item.FindControl("rntRevDiscount"), RadNumericTextBox).ReadOnly = True
            TryCast(e.Item.FindControl("rntRevInsPaid"), RadNumericTextBox).ReadOnly = True
            TryCast(e.Item.FindControl("rntRevCopay"), RadNumericTextBox).ReadOnly = True
            TryCast(e.Item.FindControl("rntRevDeduction"), RadNumericTextBox).ReadOnly = True
            TryCast(e.Item.FindControl("rntRevCoIns"), RadNumericTextBox).ReadOnly = True
            TryCast(e.Item.FindControl("rgRevAllocationCodes"), RadGrid).MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
            TryCast(e.Item.FindControl("rgRevAllocationCodes"), RadGrid).MasterTableView.GetColumn("revDeleteAllocCodes").Display = False

        ElseIf TryCast(e.Item.FindControl("lblRevProcOpenValue"), Label).Text > 0 Or TryCast(e.Item.FindControl("lblRevProcOpenValue"), Label).Text < 0 Then
            TryCast(e.Item.FindControl("rntRevAllwdAmt"), RadNumericTextBox).ReadOnly = False
            TryCast(e.Item.FindControl("rntRevDiscount"), RadNumericTextBox).ReadOnly = False
            TryCast(e.Item.FindControl("rntRevInsPaid"), RadNumericTextBox).ReadOnly = False
            TryCast(e.Item.FindControl("rntRevCopay"), RadNumericTextBox).ReadOnly = False
            TryCast(e.Item.FindControl("rntRevDeduction"), RadNumericTextBox).ReadOnly = False
            TryCast(e.Item.FindControl("rntRevCoIns"), RadNumericTextBox).ReadOnly = False
            TryCast(e.Item.FindControl("rgRevAllocationCodes"), RadGrid).MasterTableView.CommandItemDisplay = GridCommandItemDisplay.Top
            TryCast(e.Item.FindControl("rgRevAllocationCodes"), RadGrid).MasterTableView.GetColumn("revDeleteAllocCodes").Display = True
            e.Item.BackColor = Color.YellowGreen
        End If

        If TryCast(e.Item.FindControl("lblRevProcOpenValue"), Label).Text > 0 Then
            TryCast(e.Item.FindControl("lblRevProcOpenValue"), Label).Style.Add("color", "black")
        ElseIf TryCast(e.Item.FindControl("lblRevProcOpenValue"), Label).Text < 0 Then
            TryCast(e.Item.FindControl("lblRevProcOpenValue"), Label).Style.Add("color", "red")
        End If

        If TryCast(e.Item.FindControl("hfRevBillMethod"), HiddenField).Value <> "I" Then
            e.Item.BackColor = Color.Gray
        End If

        TryCast(e.Item.FindControl("rgRevJournal"), RadGrid).DataSource = String.Empty
        TryCast(e.Item.FindControl("rgRevJournal"), RadGrid).Rebind()

        TryCast(e.Item.FindControl("rgRevAllocationCodes"), RadGrid).DataSource = String.Empty
        TryCast(e.Item.FindControl("rgRevAllocationCodes"), RadGrid).Rebind()
    End Sub

    Protected Sub btnRebindReverseClaims_Click(sender As Object, e As System.EventArgs) Handles btnRebindReverseClaims.Click
        BindRevAmount()
        BindRevClaims()
        If hfClaimExpanded.Value = "Y" Then
            rgReverseClaims.MasterTableView.Items(hfRevExpClaimIndex.Value).Expanded = True
            BindReverseClaimDetails(hfRevExpClaimIndex.Value)
        End If
    End Sub

    Protected Sub btnRebindRevClaims_Click(sender As Object, e As System.EventArgs) Handles btnRebindRevClaims.Click
        rwRevReverseClaim.VisibleOnPageLoad = False
        rwRevReverseClaim.Visible = False
        BindRevAmount()
        BindRevClaims()
        If hfClaimExpanded.Value = "Y" Then
            rgReverseClaims.MasterTableView.Items(hfRevExpClaimIndex.Value).Expanded = True
            BindReverseClaimDetails(hfRevExpClaimIndex.Value)
        End If
    End Sub

    Protected Sub rbRevFindClaims_Click(sender As Object, e As System.EventArgs) Handles rbRevFindClaims.Click
        BindRevClaims()
    End Sub

    Protected Sub divReverseClaimDtl_Load(sender As Object, e As System.EventArgs)
        If hfBrowserWinWidth.Value <> "" Then
            Dim divWidth As Int32 = hfBrowserWinWidth.Value - 78
            sender.style.add("width", divWidth & "px")
        End If
    End Sub
End Class
