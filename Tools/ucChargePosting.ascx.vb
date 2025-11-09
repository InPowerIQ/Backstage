'=====================================================================================
'' Purpose : To do Charge Posting
''
'=====================================================================================
'' Following code should be added in calling programs :
''
'' Add this function in javascript of calling page :
''      ucChargePost(GRPID,RecptID,eraFlag,EdiERAID,PostingMode,insCarID,PMInsCarID,carrierName){
''          
''      }
''================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name                           Created By
'' ----------------------------------------------------------------------------------------
'' PM/Receipts.aspx                 PM/PM Receipts                     Vijayalakshmi
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis                21-Apr-15             Initial
''  
''  Balkis                24-Aug-15             Adjust Grid height based on browser height.
''                                              Set defaul value and restrict negative values in additional allocation codes.
''                                              Bind empty additional allocation codes.
''
''  Santhi                24-Aug-15             Remove MyConnStr in sdsNotPostedClaims
''
'' Prasanna               29-Oct-15             Bind Query Modified
''
'' Balkis                 06-Nov-15             Add grp_id as additional parameter in get_carrier_name() function,
''                                              Modified search condition in BindNotPostedClaims().   
''                                              Change caption to "Claim/Patient's Acc #"
''
'' Balkis                 03-Dec-15             Add "AND acd.bill_method = 'I'" condition in BindClaimDetails().
''
'' Balkis                 07-Dec-15             Used "pm_inv_pkg.get_clm_charged_amt(ach.amd_clm_hdr_id)" in BindNotPostedClaims().
''
'' Balkis                 11-Dec-15             Remove "pm_inv_pkg.get_clm_charged_amt(ach.amd_clm_hdr_id)" function and use subquery.
''                                              Dynamically load the following user controls - ucPostedClaims.ascx, ucPostERA.ascx, ucReverseClaims.ascx.
''                                              While click the "Preview ERA" button, retain the existing state of user controls.
''                                              Add "Penalty/Interest" option in claim level.
''
'' Balkis                  28-Dec-15            Modified screen design to enter memo for insurance paid,copay,deductibles,co-insurance.
''                                              Include allowed and discount amount calculation.
''
'' Balkis                  13-Jan-16            Added void option in journal. 
''
'' Balkis                  19-Jan-16            Added Payer Control #.
''
'' Balkis                  27-Jan-16            Ask confirmation while making the receipt status as "Posted".
''
'' Balkis                  24-Feb-16            Call "PM_AR_PKG.MNG_AR_CLAIM" procedure after Void.
'' 
'' Balkis                  13-Apr-16            Modified to show the excluded items.
''
''================================================================================================  

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Drawing
Imports System.Data
Imports System.Reflection

Partial Class Tools_ucChargePosting
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString
    Dim l_PMSystem As New wsPMSystem
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim IsShowPosted As Boolean = False
    Dim ucPostERA, ucPostedClaims, ucReverseClaims As UserControl

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsNotPostedClaims.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsPMSystem.asmx"))
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))

        If Not Page.IsPostBack Then
            rgNotPostedClaims.DataSource = String.Empty
            rgNotPostedClaims.Rebind()
        End If

        If rtsChargePost.SelectedTab IsNot Nothing Then
            If rtsChargePost.SelectedTab.Text = "Post ERA Claims" Then
                ucPostERA = DirectCast(Page.LoadControl("~/Tools/ucPostERA.ascx"), Web.UI.UserControl)
                rpvPostERA.Controls.Add(ucPostERA)
            End If
        End If
        If rtsChargePost.SelectedTab IsNot Nothing Then
            If rtsChargePost.SelectedTab.Text = "Posted Claims" Then
                ucPostedClaims = DirectCast(Page.LoadControl("~/Tools/ucPostedClaims.ascx"), Web.UI.UserControl)
                rpvPostedClaims.Controls.Add(ucPostedClaims)
            End If
        End If
        If rtsChargePost.SelectedTab IsNot Nothing Then
            If rtsChargePost.SelectedTab.Text = "Reverse Claims" Then
                ucReverseClaims = DirectCast(Page.LoadControl("~/Tools/ucReverseClaims.ascx"), Web.UI.UserControl)
                rpvReverseClaims.Controls.Add(ucReverseClaims)
            End If
        End If

    End Sub

    Protected Sub chkShowPosted_OnCheckedChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        IsShowPosted = TryCast(sender, CheckBox).Checked
        BindNotPostedClaims("")
    End Sub

    Protected Sub BindNotPostedClaims(ByVal showAmdClmHdrId As String)
        Dim showCond As String = ""
        Dim showAll As String = ""
        Dim showAmdClm As String = ""

        If Not TryCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("chkShowPosted"), CheckBox).Checked Then
            showCond = " AND ( pm_inv_pkg.get_clm_open_amt(ach.amd_clm_hdr_id) <> 0 "
            If showAmdClmHdrId <> "" Then
                showCond = showCond & " OR ach.amd_clm_hdr_id = " & showAmdClmHdrId
            End If
            showCond = showCond & " ) "
        End If

        Dim whereCond As String = ""

        Try

            If rtbClaims.Text <> "" Or hfStuID.Value <> "" Then
                If rtbClaims.Text <> "" Then
                    whereCond = " AND " & _
                                " ( " & _
                                "   ach.amd_visit_id = '" & rtbClaims.Text.Trim & "'" & _
                                "   OR EXISTS ( SELECT 1 FROM edi_billing_claim_hdrs ebch WHERE ebch.amd_clm_hdr_id = ach.amd_clm_hdr_id AND ebch.clm_pat_acct_num = '" & rtbClaims.Text.Trim & "' ) " & _
                                " ) "
                End If

                If hfStuID.Value <> "" Then
                    If rtbClaims.Text <> "" Then
                        whereCond = whereCond + " AND ach.stu_id = " & hfStuID.Value
                    Else
                        whereCond = " AND ach.stu_id = " & hfStuID.Value
                    End If
                End If

                sdsNotPostedClaims.SelectCommand = "SELECT" & _
                                                          " ach.amd_clm_hdr_id                                    claimNo " & _
                                                          " , ach.dos                                             dos " & _
                                                          " , acr.charged                                         amtCharged " & _
                                                          " , acr.billed                                          amtBilled " & _
                                                          " , pm_inv_pkg.get_clm_open_amt(ach.amd_clm_hdr_id)     clmOpenAmt " & _
                                                          " , pm_pkg.get_student_name(ach.stu_id)	                studName " & _
                                                          " , pm_pkg.get_resource_name(ach.orig_pm_res_id)        provName " & _
                                                          " , pm_inv_pkg.get_carrier_name(ach.last_sent_ins_car_id, ach.last_sent_pm_ins_car_id,ach.grp_id)  carrierName " & _
                                                          " , ach.clm_payer_ctrl_num                              payerCtrlNum " & _
                                                  " FROM " & _
                                                          " amd_claim_hdrs ach " & _
                                                          " JOIN amd_claim_recons acr ON (acr.amd_clm_hdr_id = ach.amd_clm_hdr_id) " & _
                                                  " WHERE " & _
                                                          " ach.grp_id = " & hfRecGrpID.Value & _
                                                            whereCond & _
                                                            showCond & _
                                                   " ORDER BY ach.dos, ach.amd_clm_hdr_id "

                rgNotPostedClaims.DataSourceID = sdsNotPostedClaims.ID
                rgNotPostedClaims.Rebind()
            Else
                rgNotPostedClaims.DataSourceID = ""
                rgNotPostedClaims.DataSource = String.Empty
                rgNotPostedClaims.Rebind()
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally

        End Try
    End Sub

    Protected Sub BindClaimDetails(ByVal index As Int32)
        Dim dlClaimDetails As DataList = TryCast(rgNotPostedClaims.MasterTableView.Items(index).ChildItem.FindControl("dlClaimDetails"), DataList)
        Dim sdsClaimDetails As SqlDataSource = TryCast(rgNotPostedClaims.MasterTableView.Items(index).ChildItem.FindControl("sdsClaimDetails"), SqlDataSource)
        sdsClaimDetails.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim lblClaimOpenAmtValue As Label = DirectCast(DirectCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.NestedView)(index), GridNestedViewItem).FindControl("lblClaimOpenAmtValue"), Label)
        hfClmHdrID.Value = rgNotPostedClaims.MasterTableView.Items(index).GetDataKeyValue("claimNo")
        Dim rbCancel As RadButton = TryCast(rgNotPostedClaims.MasterTableView.Items(index).ChildItem.FindControl("rbCancel"), RadButton)
        rbCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Dim rgExcessAmount As RadGrid = TryCast(rgNotPostedClaims.MasterTableView.Items(index).ChildItem.FindControl("rgExcessAmount"), RadGrid)
        hfNotPostedStuName.Value = rgNotPostedClaims.MasterTableView.Items(index).GetDataKeyValue("studName")
        Dim rtbPayerCtrlNum As RadTextBox = TryCast(rgNotPostedClaims.MasterTableView.Items(index).ChildItem.FindControl("rtbPayerCtrlNum"), RadTextBox)

        lblClaimOpenAmtValue.Text = String.Format("{0:n}", Convert.ToDouble(rgNotPostedClaims.MasterTableView.Items(index).GetDataKeyValue("clmOpenAmt").ToString))
        rtbPayerCtrlNum.Text = rgNotPostedClaims.MasterTableView.Items(index).GetDataKeyValue("payerCtrlNum").ToString

        Try
            sdsClaimDetails.SelectCommand = " SELECT " & _
                                                    " acd.amd_clm_det_id                                    amdClmDetID " & _
                                                    " , TO_CHAR(acd.dos_from,'MM-dd-yyyy')                  dos " & _
                                                    " , acd.entered_prc_code                                procCode " & _
                                                    " , (acd.amount_charged * acd.units)                    amtCharged " & _
                                                    " , acd.posting_status " & _
                                                    " , pm_inv_pkg.get_clm_det_open_amt(acd.amd_clm_det_id) clmDetOpenAmt " & _
                                                    " , acd.bill_method                                      billMethod " & _
                                            " FROM " & _
                                                    " amd_claim_details 		acd " & _
                                            " WHERE " & _
                                                    " acd.amd_clm_hdr_id = " & rgNotPostedClaims.MasterTableView.Items(index).GetDataKeyValue("claimNo") & _
                                            " ORDER BY " & _
                                                    " DECODE(acd.bill_method, 'I', '1', acd.bill_method), acd.amd_clm_det_id "

            If lblClaimOpenAmtValue.Text = 0 Then
                lblClaimOpenAmtValue.Style.Add("color", "green")
            ElseIf lblClaimOpenAmtValue.Text > 0 Then
                lblClaimOpenAmtValue.Style.Add("color", "black")
            ElseIf lblClaimOpenAmtValue.Text < 0 Then
                lblClaimOpenAmtValue.Style.Add("color", "red")
            End If

            dlClaimDetails.DataSourceID = sdsClaimDetails.ID
            dlClaimDetails.DataBind()

            If dlClaimDetails.Items.Count = 0 Then
                TryCast(dlClaimDetails.Parent.FindControl("tdSaveCancel"), HtmlTableCell).Style.Add("display", "none")
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try

        rgExcessAmount.DataSource = String.Empty
        rgExcessAmount.Rebind()
    End Sub

    Protected Sub btnRebindNotPostedClaims_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRebindNotPostedClaims.Click

        Dim result As String = l_PMSystem.GetChkNumAmt(hfReceiptID.Value)
        If result.Split("|")(0) = "SUCCESS" Then
            lblChkNumValue.Text = result.Split("|")(1)
            lblBatchDateValue.Text = String.Format("{0:MM-dd-yyyy}", Convert.ToDateTime(result.Split("|")(5)))

            lblRcptAmountValue.Text = String.Format("{0:n}", Convert.ToDouble(result.Split("|")(2)))

            If result.Split("|")(3).ToString <> "" Then
                lblRcptPostedAmt.Text = String.Format("{0:n}", Convert.ToDouble(result.Split("|")(3)))
            Else
                lblRcptPostedAmt.Text = "0.00"
            End If

            If result.Split("|")(4).ToString <> "" Then
                lblRcptOpenAmt.Text = String.Format("{0:n}", Convert.ToDouble(result.Split("|")(4)))

            Else
                lblRcptOpenAmt.Text = "0.00"
                rbPostReceipt.Style.Add("display", "")
            End If

            If result.Split("|")(6) <> 0 Then
                lblAMDPosted.Visible = True
                lblAMDPostedAmt.Visible = True
                lblAMDPostedAmt.Text = String.Format("{0:n}", Convert.ToDouble(result.Split("|")(6)))

            Else
                lblAMDPosted.Visible = False
                lblAMDPostedAmt.Visible = False
            End If

            If hfPostingMode.Value = "Edit" Then
                If result.Split("|")(4).ToString <> "0" Then
                    rbPostReceipt.Style.Add("display", "none")
                Else
                    rbPostReceipt.Style.Add("display", "")
                End If
                rbViewERA.Style.Add("display", "none")

                If hfPostLinkClick.Value = "Y" Then
                    rtsChargePost.Tabs.FindTabByValue("UnpostClaims").Selected = True
                    rpvNotPostedClaims.Selected = True
                End If

                rtsChargePost.Tabs(0).Style.Add("display", "none")
                rtsChargePost.Tabs(1).Style.Add("display", "")
                rtsChargePost.Tabs(2).Style.Add("display", "")
                rtsChargePost.Tabs(3).Style.Add("display", "")

            Else
                If hfPostingMode.Value.Contains("|") Then
                    If hfERAFlag.Value = "True" Then
                        If result.Split("|")(4).ToString <> "0" Then
                            rbPostReceipt.Style.Add("display", "none")
                            rbViewERA.Style.Add("display", "")
                        Else
                            rbPostReceipt.Style.Add("display", "")
                            rbViewERA.Style.Add("display", "")
                        End If
                    End If

                    If hfPostLinkClick.Value = "Y" Then
                        rtsChargePost.Tabs.FindTabByValue("UnpostERA").Selected = True
                        rpvPostERA.Selected = True
                    End If

                    rtsChargePost.Tabs(0).Style.Add("display", "")
                    rtsChargePost.Tabs(1).Style.Add("display", "")
                    rtsChargePost.Tabs(2).Style.Add("display", "")
                    rtsChargePost.Tabs(3).Style.Add("display", "")

                Else
                    rbPostReceipt.Style.Add("display", "none")
                    If hfERAFlag.Value = "True" Then
                        rbViewERA.Style.Add("display", "")
                    Else
                        rbViewERA.Style.Add("display", "none")
                    End If
                    rtsChargePost.Tabs.FindTabByText("Posted Claims").Selected = True
                    rpvPostedClaims.Selected = True

                    rtsChargePost.Tabs(0).Style.Add("display", "none")
                    rtsChargePost.Tabs(1).Style.Add("display", "none")
                    rtsChargePost.Tabs(2).Style.Add("display", "")
                    rtsChargePost.Tabs(3).Style.Add("display", "none")
                End If
            End If

        Else
            RadAjaxManager.GetCurrent(Me.Page).Alert(result.Split("|")(1))
        End If

        If rtsChargePost.SelectedIndex = 1 Then
            If hfPostLinkClick.Value = "Y" Then
                rtbClaims.Text = ""
                rcbStudents.Text = ""
                hfStuID.Value = ""
            End If

            If hfSaveFlag.Value = "Y" Then
                hfSaveFlag.Value = ""
                IsShowPosted = TryCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("chkShowPosted"), CheckBox).Checked
                BindNotPostedClaims(hfClmHdrID.Value)

            Else
                BindNotPostedClaims("")
            End If

            If hfPostLinkClick.Value <> "Y" Then
                rgNotPostedClaims.MasterTableView.Items(hfExpClaimIndex.Value).Expanded = True
                BindClaimDetails(hfExpClaimIndex.Value)
            End If
        End If

        If rtsChargePost.SelectedIndex = 0 Then
            TryCast(ucPostERA.FindControl("hfERARecpID"), HiddenField).Value = hfReceiptID.Value
            TryCast(ucPostERA.FindControl("hfERAGrpID"), HiddenField).Value = hfRecGrpID.Value
            TryCast(ucPostERA.FindControl("hfERAEdiEraID"), HiddenField).Value = hfEDIERAID.Value

            Dim T As Type = ucPostERA.[GetType]()
            Dim mymethod As MethodInfo = T.GetMethod("BindERAClaims")
            mymethod.Invoke(ucPostERA, New Object() {})
        End If

        If rtsChargePost.SelectedIndex = 2 Then
            If hfPostingMode.Value = "Edit" Then
                TryCast(ucPostedClaims.FindControl("hfAllowVoid"), HiddenField).Value = "allow"

            Else
                If hfPostingMode.Value.Contains("|") Then
                    If hfERAFlag.Value = "True" Then
                        TryCast(ucPostedClaims.FindControl("hfAllowVoid"), HiddenField).Value = "allow"
                    End If

                Else
                    TryCast(ucPostedClaims.FindControl("hfAllowVoid"), HiddenField).Value = "not_allow"
                End If
            End If

            TryCast(ucPostedClaims.FindControl("hfPostedReceiptID"), HiddenField).Value = hfReceiptID.Value

            Dim T As Type = ucPostedClaims.[GetType]()
            Dim mymethod As MethodInfo = T.GetMethod("BindPostedClaims")
            mymethod.Invoke(ucPostedClaims, New Object() {})
        End If

        If rtsChargePost.SelectedIndex = 3 Then
            If hfPostLinkClick.Value = "Y" Then
                TryCast(ucReverseClaims.FindControl("rtbRevClaims"), RadTextBox).Text = ""
                TryCast(ucReverseClaims.FindControl("rcbRevStudent"), RadComboBox).Text = ""
                TryCast(ucReverseClaims.FindControl("hfRevStuID"), HiddenField).Value = ""
            End If

            TryCast(ucReverseClaims.FindControl("hfRevReceiptID"), HiddenField).Value = hfReceiptID.Value
            TryCast(ucReverseClaims.FindControl("hfRevRecpGrpID"), HiddenField).Value = hfRecGrpID.Value
            TryCast(ucReverseClaims.FindControl("hfRevValInsCarID"), HiddenField).Value = hfValInsCarID.Value
            TryCast(ucReverseClaims.FindControl("hfRevValPMInsCarID"), HiddenField).Value = hfValPMInsCarID.Value
            TryCast(ucReverseClaims.FindControl("hfRevRcptCarName"), HiddenField).Value = hfRcptCarName.Value
            TryCast(ucReverseClaims.FindControl("hfRevCheckNo"), HiddenField).Value = lblChkNumValue.Text

            Dim T As Type = ucReverseClaims.[GetType]()
            Dim mymethod As MethodInfo = T.GetMethod("BindRevClaims")
            mymethod.Invoke(ucReverseClaims, New Object() {})
        End If

        If hfPostLinkClick.Value = "Y" Then
            hfPostLinkClick.Value = "N"
        End If
    End Sub

    Protected Sub rtsChargePost_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsChargePost.TabClick

        If rtsChargePost.SelectedIndex = 1 Then
            rtbClaims.Text = ""
            rcbStudents.Text = ""
            hfStuID.Value = ""
            BindNotPostedClaims("")
        End If

        If rtsChargePost.SelectedIndex = 0 Then
            TryCast(ucPostERA.FindControl("hfERARecpID"), HiddenField).Value = hfReceiptID.Value
            TryCast(ucPostERA.FindControl("hfERAGrpID"), HiddenField).Value = hfRecGrpID.Value
            TryCast(ucPostERA.FindControl("hfERAEdiEraID"), HiddenField).Value = hfEDIERAID.Value

            Dim T As Type = ucPostERA.[GetType]()
            Dim mymethod As MethodInfo = T.GetMethod("BindERAClaims")
            mymethod.Invoke(ucPostERA, New Object() {})
        End If

        If rtsChargePost.SelectedIndex = 2 Then
            TryCast(ucPostedClaims.FindControl("hfPostedReceiptID"), HiddenField).Value = hfReceiptID.Value
            TryCast(ucPostedClaims.FindControl("hfPostFiltering"), HiddenField).Value = "No"
            TryCast(ucPostedClaims.FindControl("rgPostedClaims"), RadGrid).AllowFilteringByColumn = False

            Dim T As Type = ucPostedClaims.[GetType]()
            Dim mymethod As MethodInfo = T.GetMethod("BindPostedClaims")
            mymethod.Invoke(ucPostedClaims, New Object() {})
        End If

        If rtsChargePost.SelectedIndex = 3 Then
            TryCast(ucReverseClaims.FindControl("rtbRevClaims"), RadTextBox).Text = ""
            TryCast(ucReverseClaims.FindControl("rcbRevStudent"), RadComboBox).Text = ""
            TryCast(ucReverseClaims.FindControl("hfRevStuID"), HiddenField).Value = ""
            TryCast(ucReverseClaims.FindControl("hfRevReceiptID"), HiddenField).Value = hfReceiptID.Value
            TryCast(ucReverseClaims.FindControl("hfRevRecpGrpID"), HiddenField).Value = hfRecGrpID.Value
            TryCast(ucReverseClaims.FindControl("hfRevValInsCarID"), HiddenField).Value = hfValInsCarID.Value
            TryCast(ucReverseClaims.FindControl("hfRevValPMInsCarID"), HiddenField).Value = hfValPMInsCarID.Value
            TryCast(ucReverseClaims.FindControl("hfRevRcptCarName"), HiddenField).Value = hfRcptCarName.Value
            TryCast(ucReverseClaims.FindControl("hfRevCheckNo"), HiddenField).Value = lblChkNumValue.Text

            Dim T As Type = ucReverseClaims.[GetType]()
            Dim mymethod As MethodInfo = T.GetMethod("BindRevClaims")
            mymethod.Invoke(ucReverseClaims, New Object() {})
        End If
    End Sub

    Protected Sub rbFindClaims_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFindClaims.Click
        IsShowPosted = TryCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("chkShowPosted"), CheckBox).Checked
        BindNotPostedClaims("")
        hfOpenStudentWindowFlag.Value = "Y"
    End Sub

    Protected Sub rgNotPostedClaims_DataBound(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgNotPostedClaims.DataBound
        For Each item As GridDataItem In rgNotPostedClaims.Items
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("background-color", "Transparent")
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("border-width", "0px")
            TryCast(item("ExpandColumn").Controls(0), Button).OnClientClick = String.Format("return ExpandColumn_OnClientClick(this,'{0}','{1}')", item.ItemIndex, item.OwnerTableView.DataKeyValues(item.ItemIndex)("claimNo").ToString)
        Next
    End Sub

    Protected Sub rgNotPostedClaims_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgNotPostedClaims.ItemCommand
        IsShowPosted = TryCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("chkShowPosted"), CheckBox).Checked

        If e.CommandName = "ShowFilter" Then
            hfUnPostFiltering.Value = "Yes"
            rgNotPostedClaims.AllowFilteringByColumn = True
            TryCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "RemoveFilter"
            BindNotPostedClaims("")

        ElseIf e.CommandName = "RemoveFilter" Then
            hfUnPostFiltering.Value = "No"
            rgNotPostedClaims.AllowFilteringByColumn = False
            NotPostedClaimsClearFilter(rgNotPostedClaims)
            TryCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "ShowFilter"
            BindNotPostedClaims("")

        ElseIf e.CommandName = "ClearFilter" Then
            NotPostedClaimsClearFilter(rgNotPostedClaims)
            BindNotPostedClaims("")
            rgNotPostedClaims.AllowFilteringByColumn = True

        ElseIf e.CommandName = "RebindGrid" Or e.CommandName = "Filter" Or e.CommandName = "Sort" Then
            BindNotPostedClaims("")
        End If

        If e.CommandName = "ExpandCollapseCommandName" Then
            For Each item In e.Item.OwnerTableView.Items
                item.Expanded = False
            Next

            If hfExpCollap.Value = "Expand" Then
                rgNotPostedClaims.MasterTableView.Items(hfExpClaimIndex.Value).Expanded = True
                BindClaimDetails(hfExpClaimIndex.Value)
            End If

        End If
    End Sub

    Protected Sub NotPostedClaimsClearFilter(ByVal filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clumn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgNotPostedClaims_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgNotPostedClaims.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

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

    Protected Sub rgNotPostedClaims_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgNotPostedClaims.PreRender
        TryCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("chkShowPosted"), CheckBox).Checked = IsShowPosted

        If rgNotPostedClaims.AllowFilteringByColumn Then
            hfUnPostFiltering.Value = "Yes"
            If rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                TryCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "RemoveFilter"
            End If

        ElseIf Not rgNotPostedClaims.AllowFilteringByColumn Then
            hfUnPostFiltering.Value = "No"
            If rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                TryCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        For Each item As GridDataItem In rgNotPostedClaims.MasterTableView.Items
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

    Protected Sub dlClaimDetails_ItemDataBound(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.DataListItemEventArgs)
        If TryCast(e.Item.FindControl("lblProcOpenValue"), Label).Text = 0 Then
            TryCast(e.Item.FindControl("lblProcOpenValue"), Label).Style.Add("color", "green")
            TryCast(e.Item.FindControl("rntAllwdAmt"), RadNumericTextBox).ReadOnly = True
            TryCast(e.Item.FindControl("rntDiscount"), RadNumericTextBox).ReadOnly = True
            TryCast(e.Item.FindControl("rntInsPaid"), RadNumericTextBox).ReadOnly = True
            TryCast(e.Item.FindControl("rntCopay"), RadNumericTextBox).ReadOnly = True
            TryCast(e.Item.FindControl("rntDeduction"), RadNumericTextBox).ReadOnly = True
            TryCast(e.Item.FindControl("rntCoIns"), RadNumericTextBox).ReadOnly = True
            TryCast(e.Item.FindControl("rgAllocationCodes"), RadGrid).MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
            TryCast(e.Item.FindControl("rgAllocationCodes"), RadGrid).MasterTableView.GetColumn("DeleteAllocCodes").Display = False

            TryCast(e.Item.FindControl("lblInsPaid"), Label).Style.Add("display", "")
            TryCast(e.Item.FindControl("lblCopay"), Label).Style.Add("display", "")
            TryCast(e.Item.FindControl("lblDeduction"), Label).Style.Add("display", "")
            TryCast(e.Item.FindControl("lblCoIns"), Label).Style.Add("display", "")

            TryCast(e.Item.FindControl("lnkInsPaid"), LinkButton).Style.Add("display", "none")
            TryCast(e.Item.FindControl("lnkCopay"), LinkButton).Style.Add("display", "none")
            TryCast(e.Item.FindControl("lnkDeduction"), LinkButton).Style.Add("display", "none")
            TryCast(e.Item.FindControl("lnkCoIns"), LinkButton).Style.Add("display", "none")

        ElseIf TryCast(e.Item.FindControl("lblProcOpenValue"), Label).Text > 0 Or TryCast(e.Item.FindControl("lblProcOpenValue"), Label).Text < 0 Then
            TryCast(e.Item.FindControl("rntAllwdAmt"), RadNumericTextBox).ReadOnly = False
            TryCast(e.Item.FindControl("rntDiscount"), RadNumericTextBox).ReadOnly = False
            TryCast(e.Item.FindControl("rntInsPaid"), RadNumericTextBox).ReadOnly = False
            TryCast(e.Item.FindControl("rntCopay"), RadNumericTextBox).ReadOnly = False
            TryCast(e.Item.FindControl("rntDeduction"), RadNumericTextBox).ReadOnly = False
            TryCast(e.Item.FindControl("rntCoIns"), RadNumericTextBox).ReadOnly = False
            TryCast(e.Item.FindControl("rgAllocationCodes"), RadGrid).MasterTableView.CommandItemDisplay = GridCommandItemDisplay.Top
            TryCast(e.Item.FindControl("rgAllocationCodes"), RadGrid).MasterTableView.GetColumn("DeleteAllocCodes").Display = True

            TryCast(e.Item.FindControl("lblInsPaid"), Label).Style.Add("display", "none")
            TryCast(e.Item.FindControl("lblCopay"), Label).Style.Add("display", "none")
            TryCast(e.Item.FindControl("lblDeduction"), Label).Style.Add("display", "none")
            TryCast(e.Item.FindControl("lblCoIns"), Label).Style.Add("display", "none")

            TryCast(e.Item.FindControl("lnkInsPaid"), LinkButton).Style.Add("display", "")
            TryCast(e.Item.FindControl("lnkCopay"), LinkButton).Style.Add("display", "")
            TryCast(e.Item.FindControl("lnkDeduction"), LinkButton).Style.Add("display", "")
            TryCast(e.Item.FindControl("lnkCoIns"), LinkButton).Style.Add("display", "")

            TryCast(e.Item.FindControl("lnkInsPaid"), LinkButton).OnClientClick = String.Format("return lnkMemo_OnClientClick(this,'{0}','{1}','{2}')", hfClmHdrID.Value, hfNotPostedStuName.Value, TryCast(e.Item.FindControl("lblLegProcCode"), Label).Text)
            TryCast(e.Item.FindControl("lnkCopay"), LinkButton).OnClientClick = String.Format("return lnkMemo_OnClientClick(this,'{0}','{1}','{2}')", hfClmHdrID.Value, hfNotPostedStuName.Value, TryCast(e.Item.FindControl("lblLegProcCode"), Label).Text)
            TryCast(e.Item.FindControl("lnkDeduction"), LinkButton).OnClientClick = String.Format("return lnkMemo_OnClientClick(this,'{0}','{1}','{2}')", hfClmHdrID.Value, hfNotPostedStuName.Value, TryCast(e.Item.FindControl("lblLegProcCode"), Label).Text)
            TryCast(e.Item.FindControl("lnkCoIns"), LinkButton).OnClientClick = String.Format("return lnkMemo_OnClientClick(this,'{0}','{1}','{2}')", hfClmHdrID.Value, hfNotPostedStuName.Value, TryCast(e.Item.FindControl("lblLegProcCode"), Label).Text)
        End If

        If TryCast(e.Item.FindControl("lblProcOpenValue"), Label).Text > 0 Then
            TryCast(e.Item.FindControl("lblProcOpenValue"), Label).Style.Add("color", "black")
        ElseIf TryCast(e.Item.FindControl("lblProcOpenValue"), Label).Text < 0 Then
            TryCast(e.Item.FindControl("lblProcOpenValue"), Label).Style.Add("color", "red")
        End If

        If TryCast(e.Item.FindControl("hfBillMethod"), HiddenField).Value <> "I" Then
            e.Item.BackColor = Color.Gray
        End If

        TryCast(e.Item.FindControl("rgNotPostedJournal"), RadGrid).DataSource = String.Empty
        TryCast(e.Item.FindControl("rgNotPostedJournal"), RadGrid).Rebind()

        TryCast(e.Item.FindControl("rgAllocationCodes"), RadGrid).DataSource = String.Empty
        TryCast(e.Item.FindControl("rgAllocationCodes"), RadGrid).Rebind()
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgNotPostedClaims.MasterTableView.GetColumn("claimNo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgNotPostedClaims.MasterTableView.GetColumn("dos").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgNotPostedClaims.MasterTableView.GetColumn("amtCharged").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgNotPostedClaims.MasterTableView.GetColumn("amtBilled").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgNotPostedClaims.MasterTableView.GetColumn("clmOpenAmt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgNotPostedClaims.MasterTableView.GetColumn("provName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgNotPostedClaims.MasterTableView.GetColumn("studName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgNotPostedClaims.MasterTableView.GetColumn("carrierName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub rbCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs)
        BindClaimDetails(hfExpClaimIndex.Value)
    End Sub

    Protected Sub rbViewERAHidden_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbViewERAHidden.Click
        Dim l_reportSource As New Telerik.Reporting.UriReportSource()
        l_reportSource.Uri = "Reports/Report_ERA.trdx"
        l_reportSource.Parameters.Add(New Telerik.Reporting.Parameter("P_EDI_ERA_ID", hfEDIERAID.Value))
        Dim reportProcessor As New Telerik.Reporting.Processing.ReportProcessor
        Dim result As Telerik.Reporting.Processing.RenderingResult = reportProcessor.RenderReport("pdf", l_reportSource, Nothing)

        Response.Clear()
        Response.ContentType = result.MimeType
        Response.Cache.SetCacheability(HttpCacheability.Private)
        Response.Expires = -1
        Response.Buffer = True
        ' Uncomment to handle the file as attachment
        Response.AddHeader("Content-Disposition", String.Format("{0};FileName=""{1}""", "attachment", "ERA.pdf"))
        Response.BinaryWrite(result.DocumentBytes)

        '  Response.ContentType = "application/octet-stream"
        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right("ERA", 4)) = ".PDF" Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If
        Response.End()
    End Sub

    Protected Sub divUnpostClaimDtl_Load(sender As Object, e As System.EventArgs)
        Dim divWidth As Int32 = hfUnpostBrowserWinWidth.Value - 78
        sender.style.add("width", divWidth & "px")
    End Sub

    Protected Sub btnUnpostedVoid_Click(sender As Object, e As System.EventArgs) Handles btnUnpostedVoid.Click
        IsShowPosted = TryCast(rgNotPostedClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("chkShowPosted"), CheckBox).Checked
        Dim ErrMsg As New OracleParameter

        Try
            con.Open()
            cmd = New OracleCommand("PM_INV_PKG.VOID_AMD_REC_CLM_DET", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_AMD_REC_CLM_DET_ID", OracleType.Number, 10).Value = hfAmdRecClmDetIDAlocCode.Value.Split("|")(0)
            cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 10).Value = hfReceiptID.Value
            cmd.Parameters.Add("P_VOID_NOTE", OracleType.VarChar, 255).Value = rtbUnPostedNotes.Text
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

            If ErrMsg.Value.ToString = "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("Successfully voided this post")

                If hfAmdRecClmDetIDAlocCode.Value.Split("|")(1) = "PI" Then
                    Dim result As String = l_PMSystem.GetChkNumAmt(hfReceiptID.Value)
                    If result.Split("|")(0) = "SUCCESS" Then
                        lblChkNumValue.Text = result.Split("|")(1)
                        lblBatchDateValue.Text = String.Format("{0:MM-dd-yyyy}", Convert.ToDateTime(result.Split("|")(5)))

                        lblRcptAmountValue.Text = String.Format("{0:n}", Convert.ToDouble(result.Split("|")(2)))

                        If result.Split("|")(3).ToString <> "" Then
                            lblRcptPostedAmt.Text = String.Format("{0:n}", Convert.ToDouble(result.Split("|")(3)))
                        Else
                            lblRcptPostedAmt.Text = "0.00"
                        End If

                        If result.Split("|")(4).ToString <> "" Then
                            lblRcptOpenAmt.Text = String.Format("{0:n}", Convert.ToDouble(result.Split("|")(4)))

                        Else
                            lblRcptOpenAmt.Text = "0.00"
                            rbPostReceipt.Style.Add("display", "")
                        End If

                        If result.Split("|")(4).ToString <> "0" Then
                            rbPostReceipt.Style.Add("display", "none")
                        Else
                            rbPostReceipt.Style.Add("display", "")
                        End If
                    Else
                        RadAjaxManager.GetCurrent(Me.Page).Alert(result.Split("|")(1))
                    End If
                End If

                'Added by Balkis on 24-Feb-2016 - Begin
                Try
                    con.Open()
                    cmd = New OracleCommand("PM_AR_PKG.MNG_AR_CLAIM", con)
                    cmd.CommandType = Data.CommandType.StoredProcedure
                    cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = hfClmHdrID.Value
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

                BindNotPostedClaims("")
                rgNotPostedClaims.MasterTableView.Items(hfExpClaimIndex.Value).Expanded = True
                BindClaimDetails(hfExpClaimIndex.Value)
            End If
        End Try
    End Sub
End Class
