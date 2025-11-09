'=====================================================================================
'' Purpose : To show Invoice and Revenue share details of the invoice

''   Who                    When                What  
'' ----------            -----------           -------
'' Vigneshwari            29- May-2015           Initial
''
'' Vigneshwari            24-Aug-2015          Reorder columns in Revenueshare details 
''
'' Jaiyanthi              17-09-2015           In all Combo Box did changes for dropdown selection using tab,Width for MailingInstruction
''
'' Prasanna               09-Oct-2015          Added Page_Unload Event  
''
'' Vigneshwari            12-Nov-2015          Restrict case sencitive for filter 
''
'' Vijayalakshmi          16-Nov-2015          Refresh text set as empty and added grp_id parameter in get_carrier_name() 
''
'' Vigneshwari            20-Nov-2015          Query changed for Invoice detail and revenue share detail for new invoice line type
''                                             Added Carrier Address Columns
''
'' Vigneshwari            07-Dec-2015         Added new Column Claim Source
''
'' Vigneshwari            16-Dec-2015         Change Query for InvoiceDetail,Revenue Share Details for adding new inv_line_type REVENUE_EXCESS
''                                            and add new column type
''
'' Vigneshwari            21-Jan-2015         Sort order changed in sdsInvoiceDetail query
''
'' Jaiyanthi              16-Feb-2016          Changed Query sdsRevShareDetail for getting Carrier Name
''
'' Jaiyanthi              11-Mar-2016          Changed Query sdsRevShareDetail for getting  ChargeAmount
''
'' Jaiyanthi              29-Mar-2016          Sorting Option enable in RadGrid:rgInvoices, Changed Query sdsRevShareDetail and sdsInvoiceDetail
''
'' Prasanna               07-Apr-2016          Order by changed in Revenue Share Details and Invoice Details query.
''                                             Exposed creation_date column 
''
'' Vijaya Vaishnavi.J.M   13-Sep-2016          Add StyleSheet
''
'' Shabitha S             10-Nov-2016          Changes made in date format for filters,
''
'' Shabitha S             28-Nov-2016          Added Get Reports Button and F8 option to filter records.

'' Naveen Kumar K         20-Feb-2019          Changed Report calling path via New web service
''
'' Abinaya B              18-Sep-2019          To Bind the empty grid initially. 

' --------------------------------------------------------------------------------------------------------------------------------------------

Imports Telerik.ReportViewer
Imports Telerik.Reporting
Imports Telerik.ReportViewer.WebForms
Imports System.IO
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class PM_InvoiceDetailsReport
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim l_Grpnum, grp_num As String
    Dim wsBackstage As New wsBackStage
    Dim streams As New System.Collections.Generic.List(Of System.IO.Stream)()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsInvoices.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsRevShareDetail.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsInvoiceDetail.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Not Page.IsPostBack Then
            ''To Bind the empty grid initially
            rgInvoices.DataSource = String.Empty
            rgInvoices.Rebind()
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    

    Protected Sub rgInvoices_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInvoices.ItemCommand
        If e.CommandName = "ClearFilter" Then
            hfInvoiceType.Value = ""
            hfStatus.Value = ""
            hfincludedrevshare.Value = ""
            InvoiceClearFilter(rgInvoices)
        End If

        If e.CommandName = "RowClick" Then
            hfGrpNum.Value = rgInvoices.MasterTableView.Items(e.Item.ItemIndex)("grp_num").Text
            rgRevShareDetail.Rebind()
        End If

        If e.CommandName <> "RowClick" Then
            If TypeOf e.Item Is GridFilteringItem Then
                If TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbInvoiceType"), RadComboBox).SelectedValue <> "" Then
                    hfInvoiceType.Value = ""
                    hfInvoiceType.Value = TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbInvoiceType"), RadComboBox).SelectedValue
                End If
                If TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbInvoiceStatus"), RadComboBox).SelectedValue <> "" Then
                    hfStatus.Value = ""
                    hfStatus.Value = TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbInvoiceStatus"), RadComboBox).SelectedValue
                End If
                If TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbIncinRev"), RadComboBox).SelectedValue <> "" Then
                    hfincludedrevshare.Value = ""
                    hfincludedrevshare.Value = TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbIncinRev"), RadComboBox).SelectedValue
                End If
            End If
            BindInvoices()
        End If

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgInvoices.MasterTableView.GetColumn("grp_num").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoices.MasterTableView.GetColumn("hc_name").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("hc_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoices.MasterTableView.GetColumn("name").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoices.MasterTableView.GetColumn("pm_inv_id").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("pm_inv_id").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInvoices.MasterTableView.GetColumn("invoice_date").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("invoice_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInvoices.MasterTableView.GetColumn("invoice_amount").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("invoice_amount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInvoices.MasterTableView.GetColumn("period_from").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("period_from").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInvoices.MasterTableView.GetColumn("period_to").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("period_to").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInvoices.MasterTableView.GetColumn("Included_rev_share_flag").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("Included_rev_share_flag").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInvoices.MasterTableView.GetColumn("mailing_instructions").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("mailing_instructions").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoices.MasterTableView.GetColumn("memo").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("memo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoices.MasterTableView.GetColumn("ClaimSource").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("ClaimSource").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoices.MasterTableView.GetColumn("Charges").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("Charges").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInvoices.MasterTableView.GetColumn("Collections").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("Collections").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInvoices.MasterTableView.GetColumn("creation_date").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("creation_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If



        If rgRevShareDetail.MasterTableView.GetColumn("ins_paid").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("ins_paid").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("school_share_amount").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("school_share_amount").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("our_amt").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("our_amt").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("entered_prc_code").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("entered_prc_code").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("proc_grp_name").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("proc_grp_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("dos").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("dos").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("ChargeAmount").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("ChargeAmount").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("clm_num").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("clm_num").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("stu_name").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("stu_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("CarrierName").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("CarrierName").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("provName").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("provName").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("school_perc").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("school_perc").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("our_perc").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("our_perc").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("school_cost").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("school_cost").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("less_school_cost").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("less_school_cost").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("Allocationdate").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("Allocationdate").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("car_address_1").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("car_address_1").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("car_address_2").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("car_address_2").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("car_city").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("car_city").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("car_state").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("car_state").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("car_zip").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("car_zip").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgRevShareDetail.MasterTableView.GetColumn("type").CurrentFilterValue = "" Then
            rgRevShareDetail.MasterTableView.GetColumn("type").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgInvoices_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgInvoices.ItemDataBound
        If TypeOf e.Item Is GridFilteringItem Then
            If hfInvoiceType.Value <> "" Then
                TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbInvoiceType"), RadComboBox).SelectedValue = hfInvoiceType.Value
            End If
            If hfStatus.Value <> "" Then
                TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbInvoiceStatus"), RadComboBox).SelectedValue = hfStatus.Value
            End If
            If hfincludedrevshare.Value <> "" Then
                TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbIncinRev"), RadComboBox).SelectedValue = hfincludedrevshare.Value
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            TryCast(dataItem.FindControl("lnkView"), LinkButton).OnClientClick = String.Format("return lnkView_OnClient(this, '{0}')", e.Item.ItemIndex)
        End If

    End Sub

    Protected Sub rgInvoices_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInvoices.PreRender

        If rgInvoices.Items.Count > 0 And rgInvoices.EditIndexes.Count = 0 And Not rgInvoices.MasterTableView.IsItemInserted And rgInvoices.SelectedIndexes.Count = 0 Then
            rgInvoices.Items(0).Selected = True
            rgInvoices.SelectedIndexes.Add(0)
            rgInvoices.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgInvoices.EditIndexes.Count > 0 Then
            rgInvoices.EditItems(0).Selected = True
            rgInvoices.EditItems(0).FireCommandEvent("RowClick", "")
        End If

        If rgInvoices.EditIndexes.Count = 1 Or rgInvoices.MasterTableView.IsItemInserted Then
            rgInvoices.ClientSettings.Selecting.AllowRowSelect = False
            rgInvoices.ClientSettings.EnablePostBackOnRowClick = False
        End If


    End Sub

    Protected Sub rgRevShareDetail_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRevShareDetail.ItemCommand
        Dim hf As String = TryCast(FindControl("hfGrpNum"), HiddenField).Value

        If e.CommandName = "ShowFilter" Then
            rgRevShareDetail.AllowFilteringByColumn = True
            TryCast(rgRevShareDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRevShareDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).CommandName = "RemoveFilter"
            rgRevShareDetail.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRevShareDetail.AllowFilteringByColumn = False
            InvoiceClearFilter(rgRevShareDetail)
            TryCast(rgRevShareDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRevShareDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).CommandName = "ShowFilter"
            rgRevShareDetail.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            InvoiceClearFilter(rgRevShareDetail)
            rgRevShareDetail.Rebind()
            rgRevShareDetail.AllowFilteringByColumn = True
        End If



        If e.CommandName = "RebindGrid" Then
            rgRevShareDetail.AllowFilteringByColumn = False
            InvoiceClearFilter(rgRevShareDetail)
            TryCast(rgRevShareDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRevShareDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).CommandName = "ShowFilter"
            rgRevShareDetail.Rebind()
        End If
        If e.CommandName = "ExportToExcelCommandName" Then
            If rgInvoices.Items.Count > 0 Then
                Dim GroupNum As String = rgInvoices.MasterTableView.Items(rgInvoices.MasterTableView.GetSelectedItems(0).ItemIndex)("grp_num").Text
                Dim GroupName As String = rgInvoices.MasterTableView.Items(rgInvoices.MasterTableView.GetSelectedItems(0).ItemIndex)("name").Text
                Dim HealthCenter As String = rgInvoices.MasterTableView.Items(rgInvoices.MasterTableView.GetSelectedItems(0).ItemIndex)("hc_name").Text
                Dim Invoice As String = rgInvoices.MasterTableView.Items(rgInvoices.MasterTableView.GetSelectedItems(0).ItemIndex)("pm_inv_id").Text

                Dim InvDate As String = Format(rgInvoices.MasterTableView.DataKeyValues(rgInvoices.MasterTableView.GetSelectedItems(0).ItemIndex)("invoice_date"), "MM-dd-yyyy")

                Dim InvType As String = rgInvoices.MasterTableView.DataKeyValues(rgInvoices.MasterTableView.GetSelectedItems(0).ItemIndex)("invoicing_type").ToString.Replace("_", " ")
                Dim InvAmt As String = rgInvoices.MasterTableView.DataKeyValues(rgInvoices.MasterTableView.GetSelectedItems(0).ItemIndex)("invoice_amount")
                Dim Periodfrom As String = Format(rgInvoices.MasterTableView.DataKeyValues(rgInvoices.MasterTableView.GetSelectedItems(0).ItemIndex)("period_from"), "MM-dd-yyyy")
                Dim Periodto As String = Format(rgInvoices.MasterTableView.DataKeyValues(rgInvoices.MasterTableView.GetSelectedItems(0).ItemIndex)("period_to"), "MM-dd-yyyy")



                rgRevShareDetail.MasterTableView.Caption = "<div align='center'style='font-size:15px'><b> Group Num </b> : </ <b>" + GroupNum + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp;<b> Group Name : </b> " + GroupName + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b>Health Center : </b>" + HealthCenter + "</div>" & _
                                                     "<div align='center' style='font-size:9pt'><b>  Invoice ID : </b> " + Invoice + "&nbsp;&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; <b>  Invoice Date : </b> " + InvDate + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp;<b> Invoice Type : </b> " + InvType + "</div>" & _
                                                      "<div align='center' style='font-size:9pt'><b> Invoice Amount : </b> " + InvAmt + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp;<b>  Period From : </b> " + Periodfrom + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> Period To : </b> " + Periodto + "</div>"

                rgRevShareDetail.MasterTableView.ExportToExcel()
            Else

                rgRevShareDetail.MasterTableView.ExportToExcel()
            End If

        End If

    End Sub

    Protected Sub InvoiceClearFilter(ByVal filtergrid As RadGrid)
        For Each AddressCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf AddressCol Is GridBoundColumn Then
                Dim AddressClmn As GridBoundColumn = TryCast(AddressCol, GridBoundColumn)
                AddressClmn.CurrentFilterValue = String.Empty
            End If
            If TypeOf AddressCol Is GridTemplateColumn Then
                Dim AddressClmn As GridTemplateColumn = TryCast(AddressCol, GridTemplateColumn)
                AddressClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgRevShareDetail_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgRevShareDetail.PreRender
        Dim grp_num As String = l_Grpnum
        If rgRevShareDetail.AllowFilteringByColumn Then
            TryCast(rgRevShareDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRevShareDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRevShareDetail.AllowFilteringByColumn Then
            TryCast(rgRevShareDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRevShareDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRevShareDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgRevShareDetail_ExportCellFormatting(ByVal sender As Object, ByVal e As Telerik.Web.UI.ExportCellFormattingEventArgs) Handles rgRevShareDetail.ExportCellFormatting

        e.Cell.BorderWidth = "1"

        If e.FormattedColumn.UniqueName = "clm_num" Then
            e.Cell.Style("mso-number-format") = "0"
        End If
    End Sub

    Protected Sub chkShowCancel_CheckedChanged(ByVal sender As Object, ByVal e As System.EventArgs) Handles chkShowCancel.CheckedChanged
        BindInvoices()
    End Sub
    Protected Sub rbGetInvoiceDetailsReport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetInvoiceDetailsReport.Click
        InvoiceClearFilter(rgInvoices)
        If rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each item As GridFilteringItem In rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

    Protected Sub BindInvoices()
        Dim whereCond_FilterExp As String = ""

        If hfInvoiceType.Value <> "All" And hfInvoiceType.Value <> "" Then
            whereCond_FilterExp = whereCond_FilterExp + "AND pi.invoicing_type = '" + hfInvoiceType.Value + "'"
        End If

        If hfStatus.Value <> "All" And hfStatus.Value <> "" Then
            whereCond_FilterExp = whereCond_FilterExp + "AND pi.status = '" + hfStatus.Value + "'"
        End If

        If hfincludedrevshare.Value <> "All" And hfincludedrevshare.Value <> "" Then
            whereCond_FilterExp = whereCond_FilterExp + "AND pi.included_rev_share_flag = '" + hfincludedrevshare.Value + "'"
        End If

        Try
            Dim Query As String = String.Format("SELECT " &
                                                      " g.grp_num " &
                                                      " , g.name " &
                                                      " , hc.hc_name " &
                                                      " , pi.pm_inv_id " &
                                                      " , pi.invoice_date " &
                                                      " , pi.invoicing_type " &
                                                      " , pi.invoice_amount " &
                                                      " , pi.applied_amount " &
                                                      " , pi.open_amount " &
                                                      " , pi.status " &
                                                      " , pi.period_from " &
                                                      " , pi.period_to " &
                                                      " , pi.included_rev_share_flag " &
                                                      " , pi.mailing_instructions " &
                                                      " , pi.memo " &
                                                      " , (SELECT NVL(SUM(pid.amount),0) FROM pm_invoice_details pid WHERE pid.pm_inv_id = pi.pm_inv_id AND pid.pm_hc_misc_charge_id IS NOT NULL) Charges " &
                                                      " , (SELECT NVL(SUM(pid.amount),0) FROM pm_invoice_details pid WHERE pid.pm_inv_id = pi.pm_inv_id AND pid.pm_mon_rev_share_id IS NOT NULL) Collections " &
                                                            " , DECODE(hc.athletic_billing_center_flag " &
                                                                  " , 'Y' " &
                                                                        " , 'ADS' " &
                                                                " , DECODE(hc.counseling_center_flag " &
                                                                      " ,'Y' " &
                                                                            " ,'COUNSEL' " &
                                                                      " ,'PM' " &
                                                             " ) " &
                                                    " )                                    ClaimSource " &
                                                    " , pi.creation_date " &
                                            " FROM " &
                                                " pm_invoices pi " &
                                                " JOIN health_centers hc ON (hc.hc_id = pi.hc_id) " &
                                                " JOIN groups g ON (g.grp_id = hc.grp_id) " &
                                           " WHERE " &
                                                " (('" & IIf(chkShowCancel.Checked, "Y", "N") & "' = 'Y' AND 1=1) " &
                                                " OR " &
                                                " ('" & IIf(chkShowCancel.Checked, "Y", "N") & "' = 'N' AND pi.status IN ('NEW', 'APPROVED'))) " &
                                                whereCond_FilterExp &
                                           " ORDER BY " &
                                                " pi.invoice_date desc, g.grp_num, hc.hc_name")

            sdsInvoices.SelectCommand = Query
            rgInvoices.DataSourceID = "sdsInvoices"
            rgInvoices.Rebind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunInvoiceDetailsReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "PMInvoice", ParamList, "PDF")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackstage.ShowBlobDirFile(hfparam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class


