'=====================================================================================
'' Purpose : To Open/Unpost Receipts
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis                 03-Jun-15          Initial
''
''  Balkis                 24-Aug-15          Use pm_inv_pkg.get_carrier_name() function to get the carrier name in query.
''
''  Santhi                 24-Aug-15          Remove MyConnStr in SDSReceipts
''
'' Jeyashree               09-Oct-2015        Added Page_Unload Event  
''
'' Vijayalakshmi           06-Nov-2015         Added grouping case sensitive property and get_carrier_name() grp_id parameter added
''
'' Vijayalakshmi           11-Nov-2015        Added left join condition in groups table
''
'' Vijayalakshmi           12-Nov-2015        Added Confirmation for clicking open/unpost link button
''
'' Vijayalakshmi           23-Nov-2015        Added AllowPaging property  
''
'' Vijayalakshmi           23-Nov-2015        Added School combobox for filtering receitps
'' 
'' Santhi                  03-Dec-2015        Exposed Address Columns in rgReceipts grid , removed EditTemplatecolumn in Amount column
''
'' Balkis                  28-Dec-2015        Fixed issue(javascript error thrown) while refresh the grid.       
''
'' Balkis                  13-Jan-2016        Set "lnkOpenUnpost" linkButton's text as "Open". 
''                                            While open the receipt, check for "bill_through_amd_flag" instead of "lnkOpenUnpost" linkbutton's text.
''
'' Vijaya Vaishnavi.J.M    13-Sep-2016        Add StyleSheet
''
'' Balkis                  28-Sep-2016        Change ucAttachment.ascx user control into ucClientAttachments.ascx user control and made corresponding changes.
''
'' Vignesh Babu.S.S        30-Nov-2016        To Add F8 Option for Get Receipts, Row Select when clicking Open link button 

'' Rajaganapathy           11-Aug-2017        Added BatchDate Column
''================================================================================================ 

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient

Partial Class OpenUnpostReceipts
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim ERAFlag As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        SDSReceipts.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        If Not Page.IsPostBack Then
            BindRecords()
        End If
    End Sub

    Protected Sub rgReceipts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReceipts.ItemCommand

        If e.CommandName = "ShowFilter" Then
            hfFiltering.Value = "Yes"
            rgReceipts.AllowFilteringByColumn = True
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "RemoveFilter"
            BindRecords()

        ElseIf e.CommandName = "RemoveFilter" Then
            hfFiltering.Value = "No"
            rgReceipts.AllowFilteringByColumn = False
            ReceiptsClearFilter(rgReceipts)
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "ShowFilter"
            BindRecords()

        ElseIf e.CommandName = "ClearFilter" Then
            ReceiptsClearFilter(rgReceipts)
            BindRecords()
            rgReceipts.AllowFilteringByColumn = True

            '' Added By Vignesh Babu.S.S on 11-29-2016 To Get the rcbERAFlag ComboBox Selected Value
        ElseIf e.CommandName <> "RowClick" And hfFiltering.Value = "Yes" Then
            Dim l_add_where_cond As String = ""
            If TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbERAFlag"), RadComboBox).SelectedValue <> "All" Then
                l_add_where_cond = " AND vpr.era_flag = '" + TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbERAFlag"), RadComboBox).SelectedValue + "'"
                ERAFlag = TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbERAFlag"), RadComboBox).SelectedValue
            End If
            BindRecords(l_add_where_cond)
        Else
            BindRecords()
        End If
    End Sub

    Protected Sub ReceiptsClearFilter(ByVal filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clumn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    '' First select show filter based on that select school combobox ,to clear that filter and rebind the record

    Protected Sub rbGetRecord_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetRecord.Click
        '' Added By Vignesh Babu.S.S on 11-29-2016 To Trigger the Item Command
        If rgReceipts.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each item As GridFilteringItem In rgReceipts.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        Else
            BindRecords()

        End If
    End Sub

    '' Added Query here,for filtering school
    '' Updated By Vignesh Babu.S.S on 11-29-2016 To Add_Where_Cond in Query For Grid Filter Also Added Default Paramerter

    Protected Sub BindRecords(Optional ByVal Add_Where_Cond As String = "")

        Try
            Dim whereCond As String = " 1 = 1 "

            If hfGroupId.Value <> "" Then
                whereCond = whereCond + " AND NVL(vpr.grp_id, 0) = " & hfGroupId.Value & " "
            End If

            Dim query As String = String.Format(" SELECT " & _
                                                         " vpr.pm_rec_id " & _
                                                         " , vpr.grp_id " & _
                                                         " , vpr.amount " & _
                                                         " , vpr.payment_type " & _
                                                         " , vpr.era_flag " & _
                                                         " , vpr.document_num " & _
                                                         " , vpr.billing_memo " & _
                                                         " , vpr.grp_num " & _
                                                         " , vpr.grp_name " & _
                                                         " , vpr.bill_through_amd_flag " & _
                                                         " , vpr.ins_carr_name		CarrierName " & _
                                                         " , vpr.pm_rec_bch_date    BatchDate" & _
                                                         " , vpr.ins_carr_address_1                   Address_1 " & _
                                                         " , vpr.ins_carr_address_2                   Address_2 " & _
                                                         " , vpr.ins_carr_city                      City " & _
                                                         " , vpr.ins_carr_state                      State " & _
                                                         " , vpr.ins_carr_zip                               Zip " & _
                                                " FROM " & _
                                                         " vw_pm_receipts vpr " & _
                                                " WHERE " & _
                                                          " {0}" & _
                                                         " AND vpr.status = 'POSTED' " & _
                                                         Add_Where_Cond & _
                                                " ORDER BY " & _
                                                          " vpr.grp_name, vpr.pm_rec_bch_date ", whereCond)

            SDSReceipts.SelectCommand = query
            rgReceipts.Rebind()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try

    End Sub

    Protected Sub rgReceipts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgReceipts.ItemDataBound

        '' Added By Vignesh Babu.S.S on 11-29-2016 To Assign rcbERAFlag ComboBox Selectedvalue
        If TypeOf e.Item Is GridFilteringItem Then
            If ERAFlag <> "" Then
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbERAFlag"), RadComboBox).SelectedValue = ERAFlag
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("lnkFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            '' Modified By Vignesh Babu.S.S on 12-23-2016 To send Item Index and Document Num 
            If TypeOf e.Item Is GridDataItem Then
                TryCast(e.Item.FindControl("lnkOpenUnpost"), LinkButton).OnClientClick = String.Format("Javascript: return lnkOpenUnpost_OnClientClick(this,'{0}','{1}');", TryCast(dataItem.FindControl("lblDocumentNum"), Label).Text, e.Item.ItemIndex)
            End If
        End If
    End Sub

    Protected Sub rgReceipts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReceipts.PreRender

        If rgReceipts.AllowFilteringByColumn Then
            hfFiltering.Value = "Yes"
            If rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "RemoveFilter"
            End If

        ElseIf Not rgReceipts.AllowFilteringByColumn Then
            hfFiltering.Value = "No"
            If rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub lnkOpenUnpost_Click(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim PMRecpID As String = TryCast(TryCast(sender, LinkButton).NamingContainer.FindControl("hfPMRecpID"), HiddenField).Value

        If TryCast(TryCast(sender, LinkButton).NamingContainer.FindControl("hfBillThruAMDFlag"), HiddenField).Value = "Y" Then
            Try
                con.Open()
                Dim message As New OracleParameter

                Dim query As String = " BEGIN " & _
                                            " DELETE FROM pm_receipt_applications WHERE pm_rec_id = " & PMRecpID & " ;" & _
                                        " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                                " RAISE_APPLICATION_ERROR(-20001, 'Error in deleting : ' || SQLERRM) ;" & _
                                        " END ; "

                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Try
            con.Open()
            Dim query As String = " UPDATE pm_receipts pr SET pr.status = 'VERIFIED' WHERE pr.pm_rec_id = " & PMRecpID
            cmd = New OracleCommand(query, con)
            cmd.ExecuteNonQuery()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        BindRecords()
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgReceipts.MasterTableView.GetColumn("GRP_NAME").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("GRP_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReceipts.MasterTableView.GetColumn("CarrierName").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("CarrierName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReceipts.MasterTableView.GetColumn("BatchDate").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("BatchDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgReceipts.MasterTableView.GetColumn("PAYMENT_TYPE").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("PAYMENT_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReceipts.MasterTableView.GetColumn("DOCUMENT_NUM").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("DOCUMENT_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReceipts.MasterTableView.GetColumn("AMOUNT").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgReceipts.MasterTableView.GetColumn("BILLING_MEMO").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("BILLING_MEMO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReceipts.MasterTableView.GetColumn("GRP_NUM").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReceipts.MasterTableView.GetColumn("Address_1").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("Address_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReceipts.MasterTableView.GetColumn("Address_2").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("Address_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReceipts.MasterTableView.GetColumn("City").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("City").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReceipts.MasterTableView.GetColumn("State").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("State").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReceipts.MasterTableView.GetColumn("Zip").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("Zip").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
