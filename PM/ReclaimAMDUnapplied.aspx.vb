'==========================================================================
'' Purpose: To do Reclaim the Amount
'' Who                    When               What
''-----                 ---------          ----------
''Santhi                11-Apr-2016         Initial
''
''Vijaya Vaishnavi.J.M  13-Sep-2016         Add StyleSheet
''
''Karthik               06-Oct-2016         Changed ucAttachemnt to ucClientAttachments.
''
''Balkis                24-Oct-2016         Modified Where condition "vpr.status = 'POSTED'" to "vpr.status in ('POSTED','VERIFIED')" in sdsReclaim sqldatasource. 
''
''Vignesh Babu.S.S      23-Dec-2016         To Add F8 Option for rgReclaim Grid
''
''Karthik               09-Mar-2017         Fixed amount format issue.
''
''Nathiya               22-Mar-2018         Added new Payment Type (CREDITCARD).
''=========================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports System.IO
Partial Class PM_ReclaimAMDUnapplied
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsReclaim.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

        TryCast(ucClaimPost.FindControl("rgReceiptApplication"), RadGrid).MasterTableView.GetColumn("DelCmdClmn").Display = False
        TryCast(ucClaimPost.FindControl("rgReceiptApplication"), RadGrid).MasterTableView.GetColumn("ReclaimAmt").Visible = True
        TryCast(ucClaimPost.FindControl("rgReceiptApplication"), RadGrid).MasterTableView.GetColumn("AfterReclaim").Visible = True
        TryCast(ucClaimPost.FindControl("rgReceiptApplication"), RadGrid).MasterTableView.CommandItemSettings.ShowCancelChangesButton = False
        TryCast(ucClaimPost.FindControl("rgReceiptApplication"), RadGrid).MasterTableView.CommandItemSettings.ShowAddNewRecordButton = False
        TryCast(ucClaimPost.FindControl("rgReceiptApplication"), RadGrid).MasterTableView.CommandItemSettings.ShowSaveChangesButton = False
        TryCast(ucClaimPost.FindControl("rbAmdPostReceipt"), RadButton).Visible = False
        TryCast(ucClaimPost.FindControl("rbReClaim"), RadButton).Visible = True
        TryCast(ucClaimPost.FindControl("rbCancel"), RadButton).Visible = True
        TryCast(ucClaimPost.FindControl("hfPageName"), HiddenField).Value = "ReClaim"

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        '' Added By Vignesh Babu.S.S on 12-23-2016 
        If Not Page.IsPostBack Then
            BindRecords()
        End If
    End Sub

    '' Modified By Vignesh Babu.S.S on 12-23-2016 
    Protected Sub rgReclaim_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReclaim.ItemCommand
        If e.CommandName = "RowClick" Then
            If e.Item.ItemIndex <> -1 Then
                hfPostingRowSelect.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_REC_ID").ToString
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgReclaim.AllowFilteringByColumn = True
            TryCast(rgReclaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReclaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "RemoveFilter"
            'rgReclaim.Rebind()
            BindRecords()

        ElseIf e.CommandName = "RemoveFilter" Then
            hfPostERAComboValue.Value = ""
            hfPostpaymentTypeComboValue.Value = ""
            rgReclaim.AllowFilteringByColumn = False
            ClearFilter(rgReclaim)
            TryCast(rgReclaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReclaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "ShowFilter"
            'rgReclaim.Rebind()
            BindRecords()

        ElseIf e.CommandName = "ClearFilter" Then
            hfPostERAComboValue.Value = ""
            hfPostpaymentTypeComboValue.Value = ""
            ClearFilter(rgReclaim)
            'rgReclaim.Rebind()
            BindRecords()

        ElseIf e.CommandName = "RebindGrid" Then
            'rgReclaim.Rebind()
            BindRecords()

        ElseIf e.CommandName <> "RowClick" Then
            If TypeOf e.Item Is GridFilteringItem Then
                If TryCast(rgReclaim.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbPostingERA"), RadComboBox).SelectedValue <> "" Then
                    hfPostERAComboValue.Value = ""
                    hfPostERAComboValue.Value = TryCast(rgReclaim.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbPostingERA"), RadComboBox).SelectedValue
                End If
                If TryCast(rgReclaim.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbPostPaymentType"), RadComboBox).SelectedValue <> "" Then
                    hfPostpaymentTypeComboValue.Value = ""
                    hfPostpaymentTypeComboValue.Value = TryCast(rgReclaim.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbPostPaymentType"), RadComboBox).SelectedValue
                End If
            End If
            BindRecords()
        End If
    End Sub

    Protected Sub ClearFilter(ByVal filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clumn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    '' Modified By Vignesh Babu.S.S on 12-23-2016 
    Protected Sub rgReclaim_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgReclaim.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim imgBtnAttach As ImageButton = TryCast(e.Item.FindControl("imgbtnPostingAttach"), ImageButton)
            imgBtnAttach.OnClientClick = String.Format("return imgbtnAttach_OnClientClick(this, '{0}','{1}');", e.Item.ItemIndex, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_REC_ID"))

            Dim lnkReclaim As LinkButton = TryCast(e.Item.FindControl("lnkReclaim"), LinkButton)
            lnkReclaim.OnClientClick = String.Format("return lnkReclaim_OnClientClick(this, '{0}','{1}','{2}','{3}','{4}','{5}','{6}');", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("carrier_Name"), Format(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_REC_BCH_DATE"), "MM-dd-yyyy"), String.Format("{0:n2}", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("amount")), e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("name"), e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_REC_ID"), e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("grp_id"), e.Item.ItemIndex)
        End If
        If TypeOf e.Item Is GridFilteringItem Then
            If hfPostERAComboValue.Value <> "" Then
                TryCast(rgReclaim.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbPostingERA"), RadComboBox).SelectedValue = hfPostERAComboValue.Value
            End If
            If hfPostpaymentTypeComboValue.Value <> "" Then
                TryCast(rgReclaim.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbPostPaymentType"), RadComboBox).SelectedValue = hfPostpaymentTypeComboValue.Value
            End If
        End If
    End Sub

    Protected Sub rgReclaim_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReclaim.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgReclaim.AllowFilteringByColumn Then
                TryCast(rgReclaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgReclaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "RemoveFilter"

            ElseIf Not rgReclaim.AllowFilteringByColumn Then
                TryCast(rgReclaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgReclaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgReclaim.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        ''While Clicking attachment button the row Select 
        If hfPostingRowSelect.Value = "" Then
            If rgReclaim.Items.Count > 0 And rgReclaim.EditIndexes.Count = 0 And rgReclaim.SelectedIndexes.Count = 0 Then
                rgReclaim.Items(0).Selected = True
                rgReclaim.SelectedIndexes.Add(0)
            End If
        Else
            If rgReclaim.MasterTableView.FindItemByKeyValue("PM_REC_ID", Convert.ToDecimal(hfPostingRowSelect.Value)) IsNot Nothing Then
                rgReclaim.MasterTableView.FindItemByKeyValue("PM_REC_ID", Convert.ToDecimal(hfPostingRowSelect.Value)).Selected = True
            End If
        End If
    End Sub

    ''For Getting Attachment ID
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAttachmentIDs(ByVal PMRecID As String) As String
        Dim l_attIDs As String = ""
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString
        Dim dtAttach As New DataTable
        Dim daAttach As New OracleDataAdapter

        con = New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try

            Dim query As String = " SELECT " & _
                                            " att_id " & _
                                  " FROM " & _
                                            " attachments " & _
                                   " WHERE " & _
                                            " pm_rec_id =" & PMRecID

            con.Open()
            cmd = New OracleCommand(query, con)
            daAttach.SelectCommand = cmd
            daAttach.Fill(dtAttach)

            If dtAttach.Rows.Count > 0 Then
                For Each row As DataRow In dtAttach.Rows
                    If l_attIDs = "" Then
                        l_attIDs = row("att_id")
                    Else
                        l_attIDs = String.Format("{0}|{1}", l_attIDs, row("att_id"))
                    End If
                Next
            End If
        Catch ex As Exception
            l_attIDs = "ERROR" + "|" + ex.Message.ToString
        Finally
            dtAttach.Dispose()
            daAttach.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return l_attIDs
    End Function

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgReclaim.MasterTableView.GetColumn("PM_REC_BCH_DATE").CurrentFilterValue = "" Then
            rgReclaim.MasterTableView.GetColumn("PM_REC_BCH_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgReclaim.MasterTableView.GetColumn("GRP_NAME").CurrentFilterValue = "" Then
            rgReclaim.MasterTableView.GetColumn("GRP_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReclaim.MasterTableView.GetColumn("INS_CARR_NAME").CurrentFilterValue = "" Then
            rgReclaim.MasterTableView.GetColumn("INS_CARR_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReclaim.MasterTableView.GetColumn("AMOUNT").CurrentFilterValue = "" Then
            rgReclaim.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgReclaim.MasterTableView.GetColumn("OPEN_AMOUNT").CurrentFilterValue = "" Then
            rgReclaim.MasterTableView.GetColumn("OPEN_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgReclaim.MasterTableView.GetColumn("PAYMENT_TYPE").CurrentFilterValue = "" Then
            rgReclaim.MasterTableView.GetColumn("PAYMENT_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReclaim.MasterTableView.GetColumn("DOCUMENT_NUM").CurrentFilterValue = "" Then
            rgReclaim.MasterTableView.GetColumn("DOCUMENT_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReclaim.MasterTableView.GetColumn("ERA_FLAG").CurrentFilterValue = "" Then
            rgReclaim.MasterTableView.GetColumn("ERA_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReclaim.MasterTableView.GetColumn("BILLING_MEMO").CurrentFilterValue = "" Then
            rgReclaim.MasterTableView.GetColumn("BILLING_MEMO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReclaim.MasterTableView.GetColumn("GRP_NUM").CurrentFilterValue = "" Then
            rgReclaim.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReclaim.MasterTableView.GetColumn("INS_CARR_ADDRESS_1").CurrentFilterValue = "" Then
            rgReclaim.MasterTableView.GetColumn("INS_CARR_ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReclaim.MasterTableView.GetColumn("INS_CARR_ADDRESS_2").CurrentFilterValue = "" Then
            rgReclaim.MasterTableView.GetColumn("INS_CARR_ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReclaim.MasterTableView.GetColumn("INS_CARR_CITY").CurrentFilterValue = "" Then
            rgReclaim.MasterTableView.GetColumn("INS_CARR_CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReclaim.MasterTableView.GetColumn("INS_CARR_STATE").CurrentFilterValue = "" Then
            rgReclaim.MasterTableView.GetColumn("INS_CARR_STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReclaim.MasterTableView.GetColumn("INS_CARR_ZIP").CurrentFilterValue = "" Then
            rgReclaim.MasterTableView.GetColumn("INS_CARR_ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    '' Modified By Vignesh Babu.S.S on 12-23-2016 
    Protected Sub btnPostingClose_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnPostingClose.Click
        ''rgReclaim.Rebind()
        BindRecords()
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    '' Added By Vignesh Babu.S.S on 12-23-2016 
    Protected Sub rbGetRecord_Click(sender As Object, e As System.EventArgs) Handles rbGetRecord.Click
        If rgReclaim.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each item As GridFilteringItem In rgReclaim.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

    '' Added By Vignesh Babu.S.S on 12-23-2016 
    Protected Sub BindRecords()
        Dim whereCond_FilterExp As String = ""

        If hfPostERAComboValue.Value <> "All" And hfPostERAComboValue.Value <> "" Then
            whereCond_FilterExp = whereCond_FilterExp + " AND vpr.era_flag = '" + hfPostERAComboValue.Value + "' "
        End If
        If hfPostpaymentTypeComboValue.Value <> "All" And hfPostpaymentTypeComboValue.Value <> "" Then
            whereCond_FilterExp = whereCond_FilterExp + " AND vpr.payment_type = '" + hfPostpaymentTypeComboValue.Value + "' "
        End If

        Try

            Dim Query As String = String.Format(" SELECT " & _
                                                        " vpr.pm_rec_id " & _
                                                        " , vpr.grp_id  " & _
                                                        " , vpr.pm_rec_bch_date " & _
                                                        " , vpr.ins_carr_name             carrier_Name " & _
                                                        " , vpr.amount   " & _
                                                        " , vpr.status   " & _
                                                        " , vpr.open_amount                openamount   " & _
                                                        " , vpr.payment_type   " & _
                                                        " , vpr.era_flag   " & _
                                                        " , vpr.document_num   " & _
                                                        " , vpr.billing_memo   " & _
                                                        " , vpr.grp_num   " & _
                                                        " , vpr.grp_name                   name   " & _
                                                        " , vpr.bill_through_amd_flag   " & _
                                                        " , vpr.edi_era_id                 EdiEraID   " & _
                                                        " , vpr.ins_car_id   " & _
                                                        " , vpr.pm_ins_car_id   " & _
                                                        " , vpr.ins_carr_address_1         address_1     " & _
                                                        " , vpr.ins_carr_address_2         address_2   " & _
                                                        " , vpr.ins_carr_city              city   " & _
                                                        " , vpr.ins_carr_state             state     " & _
                                                        " , vpr.ins_carr_zip               zip   " & _
                                                " FROM " & _
                                                        " vw_pm_receipts vpr " & _
                                                " WHERE " & _
                                                    " vpr.status IN ('POSTED','VERIFIED') " & _
                                                    " AND EXISTS ( " & _
                                                        " SELECT 1 FROM pm_receipt_applications pca WHERE pca.pm_rec_id = vpr.pm_rec_id  " & _
                                                                "  )  " & _
                                                         whereCond_FilterExp & _
                                            "  ORDER BY  " & _
                                                     " vpr.pm_rec_bch_date, vpr.grp_name ")

            sdsReclaim.SelectCommand = Query
            rgReclaim.DataSourceID = "sdsReclaim"
            rgReclaim.Rebind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub

End Class
