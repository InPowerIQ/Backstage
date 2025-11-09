'=====================================================================================
'' Purpose : To do Post the ERA Claims
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Santhi                9-Jul-15             Initial
'' 
''  Santhi                24-Aug-15            Change the alignment for Filter Control
''
''  Santhi                24-Aug-15            Remove MyConnStr in sdsERAClaims
''
''  Santhi                19-Nov-15            Changed Group Case-sensitive as 'false' for rgERAClaims radgrid, Changed Query for Displaying Date of Service and charge amount
''
''  Balkis                20-Nov-15            Changed Reasoncode as a linkbutton for Showing the description of that code
''
''  Santhi                10-Dec-15            Added 'PR Total' column and orderby in rgERAClaims radgrid
''                                             , 'Allowed Amount' and column orderby in rgERAClaimDetails radgrid
''
''  Balkis                11-Dec-15            While Clicking Expand all, Expand the nested grid too.
''
''  Balkis                23-Dec-15            Added "GridItemSelectableMode.ServerAndClientSide" in rgERAClaims_ItemDataBound.           
''
''  Santhi                13-Apr-16            Changed P_EDI_ERA_CLM_HDR_ID Parameter DataType to VarChar in rbPostERA_Click
''
''  Balkis                15-Apr-16            Changed the header text "Amount Charged" to "Amount Billed" in rgERAClaims and rgERAClaimDetails radgrid.
''
''  Santhi                26-Apr-16            Disabled Post ERA Button While PostERA Button Clicked.
''
''  Santhi                28-Apr-16            Modified query in BindERAClaims() function.
''
''  Balkis                29-Apr-16            Show ERA Payment column in rgERAClaims grid. 
''                                             Show posted amount as linkbutton for the posted status claim.
''                                             While click posted amount show journal (claim level).
''
''===========================================================================================================================  
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Drawing

Partial Class Tools_ucPostERA
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString
    Dim l_PMSystem As New wsPMSystem
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsERAClaims.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsPMSystem.asmx"))
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))

        If Not Page.IsPostBack Then
            rgERAClaims.DataSource = String.Empty
            rgERAClaims.Rebind()
        End If
        rgERAJournal.DataSource = String.Empty
        rgERAJournal.Rebind()
    End Sub

    Public Sub BindERAClaims()
        Try
            sdsERAClaims.SelectCommand = " SELECT " & _
                                                " eech.edi_era_clm_hdr_id       edi_era_clm_hdr_id " & _
                                                " , NVL(to_char(ach.amd_clm_hdr_id), eech.ctrl_num)               claimNo  " & _
                                                " , pm_inv_pkg.get_era_claim_status( eech.edi_era_clm_hdr_id )             status  " & _
                                                " , ach.dos                                                                              dos " & _
                                                " , pm_pkg.get_resource_name(ach.orig_pm_res_id)                                      provName  " & _
                                                " , pm_inv_pkg.get_clm_posted_amt(ach.amd_clm_hdr_id)                         clmPostedAmt  " & _
                                                " , pm_pkg.get_student_name(ach.stu_id)                                            studName  " & _
                                                " , eech.charge_amount                                                                  amtCharge  " & _
                                                " , eech.payment_amount " & _
                                                " , eech.pr_amount  " & _
                                                " , ( SELECT MAX(arcd.allocation_date) FROM amd_claim_details acd JOIN amd_receipt_claim_details arcd ON (arcd.amd_clm_det_id = acd.amd_clm_det_id) WHERE acd.amd_clm_hdr_id = ach.amd_clm_hdr_id )  allocDate  " & _
                                                " , ach.amd_clm_hdr_id " & _
                                        " FROM " & _
                                                " edi_eras  ee " & _
                                                " JOIN edi_era_claim_hdrs                                             eech      ON ( eech.edi_era_id = ee.edi_era_id ) " & _
                                                " LEFT JOIN edi_billing_claim_hdrs              ebch      ON ( ebch.edi_clm_hdr_id = eech.edi_clm_hdr_id )  " & _
                                                " LEFT JOIN amd_claim_hdrs                          ach         ON ( ach.amd_clm_hdr_id = NVL(ebch.amd_clm_hdr_id, eech.amd_clm_hdr_id) OR (ach.grp_id = ee.grp_id AND ach.amd_visit_id = TRIM(REGEXP_REPLACE(eech.ctrl_num,'\D+')))) " & _
                                        " WHERE " & _
                                                " ee.edi_era_id = " & hfERAEdiEraID.Value & _
                                        " ORDER BY " & _
                                                " eech.amd_clm_hdr_id "

            rgERAClaims.DataSourceID = sdsERAClaims.ID
            rgERAClaims.Rebind()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
        End Try
    End Sub

    Protected Sub BindERAClaimDetails(ByVal index As Int32)
        Try
            Dim rgERAClaimDetails As RadGrid = TryCast(rgERAClaims.MasterTableView.Items(index).ChildItem.FindControl("rgERAClaimDetails"), RadGrid)
            Dim sdsERAClaimDetails As SqlDataSource = TryCast(rgERAClaims.MasterTableView.Items(index).ChildItem.FindControl("sdsERAClaimDetails"), SqlDataSource)
            sdsERAClaimDetails.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

            sdsERAClaimDetails.SelectCommand = " SELECT " & _
                                                         " eecd.edi_era_clm_det_id " & _
                                                         " , eecd.proc_code        proc_code " & _
                                                         " , NVL(eecd.dos, (SELECT ebcd.dos FROM edi_billing_claim_details ebcd WHERE ebcd.edi_clm_det_id = eecd.edi_clm_det_id))              dos " & _
                                                         " , eecd.charged_amount   amtcharge " & _
                                                         " , eecd.payment_amount   payamt " & _
                                                         " , eecd.allowed_amount   allowedamt " & _
                                                         " , eecd.edi_era_clm_hdr_id " & _
                                                " FROM " & _
                                                         " edi_era_claim_dtls   eecd " & _
                                                " WHERE " & _
                                                      " eecd.edi_era_clm_hdr_id =  " & rgERAClaims.MasterTableView.Items(index).GetDataKeyValue("edi_era_clm_hdr_id") & _
                                                " ORDER BY " & _
                                                      " amtcharge desc "
            rgERAClaimDetails.DataSourceID = sdsERAClaimDetails.ID
            rgERAClaimDetails.DataBind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
        End Try
    End Sub

    Protected Sub BindERAClaimAdj(ByVal rgERAClaimDetails As RadGrid, ByVal index As Int32)
        Try
            Dim rgERAClmDetAdj As RadGrid = TryCast(rgERAClaimDetails.MasterTableView.Items(index).ChildItem.FindControl("rgERAClmDetAdj"), RadGrid)
            Dim sdsERAClmDetAdj As SqlDataSource = TryCast(rgERAClaimDetails.MasterTableView.Items(index).ChildItem.FindControl("sdsERAClmDetAdj"), SqlDataSource)
            sdsERAClmDetAdj.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

            sdsERAClmDetAdj.SelectCommand = " SELECT " & _
                                                     " eecda.edi_era_clm_dtl_adj_id " & _
                                                     " , eecda.adj_grp_code            adj_grp_code " & _
                                                     " , eecda.adj_reason_code     adj_reason_code " & _
                                                     " , eecda.adj_amount          adj_amount " & _
                                                     " , eecda.edi_era_clm_det_id " & _
                                            " FROM " & _
                                                    " edi_era_clm_dtl_adjustments   eecda " & _
                                            " WHERE " & _
                                                    " eecda.edi_era_clm_det_id = " & rgERAClaimDetails.MasterTableView.Items(index).GetDataKeyValue("edi_era_clm_det_id") & _
                                            " ORDER BY " & _
                                                    " eecda.edi_era_clm_dtl_adj_id "
            rgERAClmDetAdj.DataSourceID = sdsERAClmDetAdj.ID
            rgERAClmDetAdj.DataBind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
        End Try
    End Sub

    Protected Sub BindAmount()
        Dim l_PMSystem As New wsPMSystem
        Dim ucChargePosting As UserControl = TryCast(Me.Parent.Parent.Parent.Parent.Parent.Parent, UserControl)
        Dim result As String = l_PMSystem.GetChkNumAmt(hfERARecpID.Value)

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

    Protected Sub rgERAClaims_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgERAClaims.ItemCommand
        If e.CommandName = "ShowFilter" Then
            hfERAFiltering.Value = "Yes"
            rgERAClaims.AllowFilteringByColumn = True
            TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "RemoveFilter"
            BindERAClaims()

        ElseIf e.CommandName = "RemoveFilter" Then
            hfERAFiltering.Value = "No"
            rgERAClaims.AllowFilteringByColumn = False
            ERAClaimsClearFilter(rgERAClaims)
            TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "ShowFilter"
            BindERAClaims()

        ElseIf e.CommandName = "ClearFilter" Then
            ERAClaimsClearFilter(rgERAClaims)
            BindERAClaims()
            rgERAClaims.AllowFilteringByColumn = True

        ElseIf e.CommandName = "RebindGrid" Or e.CommandName = "Filter" Or e.CommandName = "Sort" Then
            BindERAClaims()
        End If

        If e.CommandName = RadGrid.ExpandCollapseCommandName Then
            BindERAClaimDetails(e.Item.ItemIndex)
        End If
    End Sub

    Protected Sub ERAClaimsClearFilter(ByVal filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clumn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgERAClaimDetails_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs)
        Dim rgERAClaimDetails As RadGrid = TryCast(sender, RadGrid)
        If e.CommandName = RadGrid.ExpandCollapseCommandName Then
            BindERAClaimAdj(rgERAClaimDetails, e.Item.ItemIndex)
        End If
    End Sub

    Protected Sub rgERAClaims_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgERAClaims.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim chkbx As CheckBox = TryCast(TryCast(e.Item, GridDataItem)("ERAClaims").Controls(0), CheckBox)
            TryCast(dataItem.FindControl("lblERAClmPostedAmt"), Label).Style.Add("display", "")
            TryCast(dataItem.FindControl("lnkERAClmPostedAmt"), LinkButton).Style.Add("display", "none")

            If TryCast(dataItem.FindControl("lblAutoPost"), Label).Text = "NA" Then
                TryCast(dataItem.FindControl("lblAutoPost"), Label).ForeColor = Color.Red
                dataItem.SelectableMode = GridItemSelectableMode.None
                chkbx.Visible = False

            ElseIf TryCast(dataItem.FindControl("lblAutoPost"), Label).Text = "POSTED" Then
                TryCast(dataItem.FindControl("lblAutoPost"), Label).ForeColor = Color.Green
                dataItem.SelectableMode = GridItemSelectableMode.None
                chkbx.Visible = False
                TryCast(dataItem.FindControl("lblERAClmPostedAmt"), Label).Style.Add("display", "none")
                TryCast(dataItem.FindControl("lnkERAClmPostedAmt"), LinkButton).Style.Add("display", "")

            ElseIf TryCast(dataItem.FindControl("lblAutoPost"), Label).Text = "PRE-POSTED" Then
                TryCast(dataItem.FindControl("lblAutoPost"), Label).ForeColor = Color.Red
                dataItem.SelectableMode = GridItemSelectableMode.None
                chkbx.Visible = False
                TryCast(dataItem.FindControl("lblERAClmPostedAmt"), Label).Style.Add("display", "none")
                TryCast(dataItem.FindControl("lnkERAClmPostedAmt"), LinkButton).Style.Add("display", "")

            Else
                TryCast(dataItem.FindControl("lblAutoPost"), Label).ForeColor = Color.Black
                dataItem.SelectableMode = GridItemSelectableMode.ServerAndClientSide
                chkbx.Visible = True
            End If
        End If

        For Each item As GridDataItem In rgERAClaims.Items

            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("background-color", "Transparent")
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("border-width", "0px")
        Next
    End Sub

    Protected Sub rgERAClaimDetails_OnItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs)
        If TypeOf e.Item Is GridDataItem Then
            Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgERAClaimDetails As RadGrid = TryCast(sender, RadGrid)
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("background-color", "Transparent")
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("border-width", "0px")
        End If
    End Sub

    Protected Sub lnkExpandCollapse_Click(ByVal sender As Object, ByVal e As System.EventArgs)

        If TryCast(sender, LinkButton).Text = "Expand All" Then
            Dim index As Integer = 0
            For Each item As GridDataItem In rgERAClaims.Items
                BindERAClaimDetails(index)
                item.Expanded = True

                Dim rgERAClaimDetails As RadGrid = TryCast(item.ChildItem.FindControl("rgERAClaimDetails"), RadGrid)
                Dim InnerInd As Integer = 0
                For Each InnerItm As GridDataItem In rgERAClaimDetails.Items
                    BindERAClaimAdj(rgERAClaimDetails, InnerInd)
                    InnerItm.Expanded = True
                    InnerInd = InnerInd + 1
                Next

                index = index + 1
            Next
            TryCast(sender, LinkButton).Text = "Collapse All"

        Else
            For Each item As GridDataItem In rgERAClaims.Items
                item.Expanded = False
            Next
            TryCast(sender, LinkButton).Text = "Expand All"
        End If
    End Sub

    Protected Sub rgERAClaims_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgERAClaims.PreRender
        If rgERAClaims.AllowFilteringByColumn Then
            hfERAFiltering.Value = "Yes"
            If rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "RemoveFilter"
            End If

        ElseIf Not rgERAClaims.AllowFilteringByColumn Then
            hfERAFiltering.Value = "No"
            If rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        For Each item As GridDataItem In rgERAClaims.MasterTableView.Items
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

    Protected Sub rbPostERA_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPostERA.Click
        Dim ErrMsg As New OracleParameter
        Dim a As String = hfERAEdiEraID.Value
        Dim edi_era_clm_hdr_id As String
        If rgERAClaims.MasterTableView.GetSelectedItems.Length <> 0 Then
            For Each item As GridDataItem In rgERAClaims.SelectedItems
                If edi_era_clm_hdr_id = "" Then
                    edi_era_clm_hdr_id = item.GetDataKeyValue("edi_era_clm_hdr_id")
                Else
                    edi_era_clm_hdr_id = edi_era_clm_hdr_id & "," & item.GetDataKeyValue("edi_era_clm_hdr_id")
                End If
            Next
        End If
        Try
            con.Open()
            cmd = New OracleCommand("PM_INV_PKG.POST_ERA_DATA", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_EDI_ERA_ID", OracleType.Number, 10).Value = hfERAEdiEraID.Value
            cmd.Parameters.Add("P_EDI_ERA_CLM_HDR_ID", OracleType.VarChar, 1000).Value = edi_era_clm_hdr_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.ToString)
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        BindERAClaims()
        BindAmount()
        rgERAClaims.Rebind()
        rbPostERA.Enabled = True
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgERAClaims.MasterTableView.GetColumn("status").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgERAClaims.MasterTableView.GetColumn("claimNo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgERAClaims.MasterTableView.GetColumn("dos").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgERAClaims.MasterTableView.GetColumn("amtCharge").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgERAClaims.MasterTableView.GetColumn("clmPostedAmt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgERAClaims.MasterTableView.GetColumn("pr_amount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgERAClaims.MasterTableView.GetColumn("allocDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgERAClaims.MasterTableView.GetColumn("provName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgERAClaims.MasterTableView.GetColumn("studName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub
End Class
