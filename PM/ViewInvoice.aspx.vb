'=====================================================================================
'' Purpose : View Invoice
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Prasanna             25-Jun-2015           Initial
''  Jaiyanthi            18-Sep-2015           Set Show Filter and Hide Filter
''
''  Jeyashree            09-Oct-2015           Added Page_Unload Event  
''
''  Vigneshwari          07-Dec-2015           Added new column Claim Source
''
''  Vigneshwari          22-Jan-2016          Added Summary and Detail link for Invoice grid,
''                                            Add Sub Total in Summary/Detail  Excel Export
''                                            To show the carrier info from claim hdrs instead of pm receipts.
''
''  Jaiyanthi           28-Mar-2016           Enable Sorting Option in RadGrid-rgInvoices.
''                                            Summary and Details queries are changed.
''
'' Prasanna             29-Mar-2016           Grouping changed in Excel report.
''
'' Prasanna             07-Apr-2016           Order by changed in query of Summary and Details.
''                                            Exposed creation_date column.  
''
''Vijaya Vaishnavi.J.M  13-Sep-2016           Add StyleSheet
''
''Vignesh Babu.S.S      28-Dec-2016           To Add F8 Option in "rgInvoices" Grid
''
'' Monica.V.K,          24-Sep-2018           Added new column(School can view?) in rgInvoices grid.
'' Yogesh Kumar.K.G,
'' Muthukaalai.G 
'' 
'' Jone Selas N         03-Oct-2018           Added Paging for rgInvoices grid.

'' Naveen Kumar K       20-Feb-2019           Changed Report calling path via New web service.
'' Monica V K           06-Mar-2019           Added Export to Excel option.
''
'' Ramsekar.K           07-Aug-2019           Added state column in grid and Export to Excel. 
''
''Abinaya B             16-Oct-2019           Added check information columns in grid and Export to Excel.
''
'' Miranda,Mohana       07-Apr-2020          Changed to Char datatype for the output oracle parameter for cloud migration
''
'' Sathesh kumar K      24-Mar-2022          Added the health centre code in Grid and Excel Report
'' 
'' Padmanaban R         17-May-2023          Added rgInvoices_OnRowClick() in rgInvoices grid.

'' Krishnan J           10-Oct-2023          Modified  filter condition in Get Record Click
'===========================================================================================================
Imports Telerik.ReportViewer
Imports Telerik.Reporting
Imports Telerik.ReportViewer.WebForms
Imports System.IO
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Drawing

Partial Class PM_ViewInvoice
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim Errmsg As OracleParameter
    Dim pm_inv_str As OracleParameter
    Dim GetFile As New wsBackStage


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsInvoices.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        '' Added By Vignesh Babu.S.S on 12-27-2016
        If Not Page.IsPostBack Then
            BindRecord()
        End If

    End Sub

    Protected Sub rgInvoices_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInvoices.ItemCommand

        Dim query As String = ""
        If e.CommandName = "View" Then
            Dim l_reportSource As New UriReportSource()
            Dim OutFileName As String = ""
            Dim paramList As String = ""
            Dim ReportsWSObj As New ReportsWS.wsTelerikReport
            Dim InvoiceId As String = rgInvoices.MasterTableView.DataKeyValues(e.Item.ItemIndex)("pm_inv_id")
            paramList = "+P_PM_INV_ID=" + InvoiceId
            OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "PMInvoice", paramList, "pdf")
            If OutFileName.Split("|")(0) = "ERROR" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(OutFileName.Split("|")(1).ToString)
            Else
                GetFile.ShowBlobDirFile(OutFileName.Split("|")(1).ToString)
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            Dim cmdItem As GridCommandItem = DirectCast(rgInvoices.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.CommandName = "ShowFilter" Then
                rgInvoices.AllowFilteringByColumn = True
                ClearFilterExpression(rgInvoices)
                ''rgInvoices.Rebind()
                BindRecord()
                TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
                TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

            ElseIf e.CommandName = "RemoveFilter" Then
                rgInvoices.AllowFilteringByColumn = False
                ''rgInvoices.Rebind()
                hfIncRevShareFlag.Value = ""
                hfInvoiceStatus.Value = ""
                hfInvoiceType.Value = ""
                hfPortalViewFlag.Value = ""
                BindRecord()
                TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
                TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            ElseIf e.CommandName = "ClearFilter" Then
                hfIncRevShareFlag.Value = ""
                hfInvoiceStatus.Value = ""
                hfInvoiceType.Value = ""
                hfPortalViewFlag.Value = ""
                ClearFilterExpression(rgInvoices)
                BindRecord()
                '' Added By Vignesh Babu.S.S on 12-27-2016 To get the Filter Template Combo Box Values also sending it to whre condition in "rgInvoices" Grid Query
            ElseIf e.CommandName <> "RowClick" Then
                If TypeOf e.Item Is GridFilteringItem Then
                    If TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbIncRevShareFlag"), RadComboBox).SelectedValue <> "" Then
                        hfIncRevShareFlag.Value = ""
                        hfIncRevShareFlag.Value = TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbIncRevShareFlag"), RadComboBox).SelectedValue
                    End If
                    If TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbInvoiceStatus"), RadComboBox).SelectedValue <> "" Then
                        hfInvoiceStatus.Value = ""
                        hfInvoiceStatus.Value = TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbInvoiceStatus"), RadComboBox).SelectedValue
                    End If
                    If TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbInvoiceType"), RadComboBox).SelectedValue <> "" Then
                        hfInvoiceType.Value = ""
                        hfInvoiceType.Value = TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbInvoiceType"), RadComboBox).SelectedValue
                    End If
                    If TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbPortalViewFlag"), RadComboBox).SelectedValue <> "" Then
                        hfPortalViewFlag.Value = ""
                        hfPortalViewFlag.Value = TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbPortalViewFlag"), RadComboBox).SelectedValue
                    End If
                End If
                BindRecord()
            End If
        End If

        '' Modified by Prasanna on 07-Apr-2016
        If e.CommandName = "Summary" Then
            query = String.Format(" SELECT " &
 " type			Type " &
 " , description		Description " &
 " , ins_paid		""Ins Paid "" " &
 " , payment_received_by    ""Pymt Recvd By"" " &
 " , school_cost		""School Cost"" " &
 " , less_school_cost	""Less School Cost"" " &
 " , school_percentage	""School%"" " &
 " , school_share		""School Share"" " &
 " , our_percentage	""Vivature% "" " &
 " , vivature_share	""Vivature Share"" " &
 " , amount		""Amount"" " &
 " , due_to_school                       ""Due to School"" " &
 " , due_to_vivature                       ""Due to Vivature"" " &
 " , net_due_to_school                       ""Net Due to School"" " &
 " , grouping_type " &
 " , disp_seq " &
" FROM " &
 " vw_pm_inv_summary " &
" WHERE " &
 " pm_inv_id = {0} " &
 " ORDER BY " &
 " disp_seq, description ", rgInvoices.MasterTableView.DataKeyValues(e.Item.ItemIndex)("pm_inv_id"))


            rgShare.ExportSettings.FileName = String.Format("Summary_{0}_{1}_{2}", Format(rgInvoices.MasterTableView.DataKeyValues(e.Item.ItemIndex)("invoice_date"), "MMM-yyyy"), rgInvoices.MasterTableView.DataKeyValues(e.Item.ItemIndex)("pm_inv_id"), New Random().Next())


        ElseIf e.CommandName = "Details" Then
            query = String.Format(" SELECT " &
 " type			Type " &
 " , amd_clm_hdr_id	""Claim#"" " &
 " , description		Description " &
 " , entered_prc_code			""Prc Code"" " &
 " , TO_CHAR(dos, 'MM-dd-yyyy')			DOS " &
 " , charge_amount			""Charge Amount"" " &
 " , ins_paid			""Ins Paid"" " &
 " , payment_received_by    ""Pymt Recvd By"" " &
 " , school_cost			""School Cost"" " &
 " , less_school_cost			""Less School Cost"" " &
 " , school_percentage			""School%"" " &
 " , school_share_amount			""School Share"" " &
 " , our_percentage			""Vivature%"" " &
 " , our_share_amount			""Vivature Share"" " &
 " , amount			""Amount"" " &
 " , due_to_school                       ""Due to School"" " &
 " , due_to_vivature                       ""Due to Vivature"" " &
 " , net_due_to_school                       ""Net Due to School"" " &
 " , student_name			""Student Name"" " &
 " , carrier_name			""Carrier Name"" " &
 " , provider_name			""Provider Name"" " &
 " , TO_CHAR(allocation_date, 'MM-dd-yyyy')			""Charge Posted Date"" " &
 " , grouping_type " &
 " , disp_seq " &
" FROM " &
 " vw_pm_inv_details " &
" WHERE " &
 " pm_inv_id = {0} " &
" ORDER BY " &
 " disp_seq, description, payment_received_by desc ", rgInvoices.MasterTableView.DataKeyValues(e.Item.ItemIndex)("pm_inv_id"))


            rgShare.ExportSettings.FileName = String.Format("Details_{0}_{1}_{2}", Format(rgInvoices.MasterTableView.DataKeyValues(e.Item.ItemIndex)("invoice_date"), "MMM-yyyy"), rgInvoices.MasterTableView.DataKeyValues(e.Item.ItemIndex)("pm_inv_id"), New Random().Next())

        End If

        If e.CommandName = "Summary" Or e.CommandName = "Details" Then
            '' Added by Prasanna on 29-Mar-2016
            Dim gField As New GridGroupByField()
            Dim sField As New GridGroupByField()
            Dim gExp As New GridGroupByExpression()

            If rgShare.MasterTableView.GroupByExpressions.Item(0) IsNot Nothing Then
                rgShare.MasterTableView.GroupByExpressions.Remove(rgShare.MasterTableView.GroupByExpressions.Item(0))
            End If

            Dim daShare As New OracleDataAdapter
            Dim dsShare As New DataSet()
            con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            daShare.SelectCommand = New OracleCommand(query, con)
            daShare.Fill(dsShare)
            con.Close()
            Dim lastHdr As String = ""

            If rgInvoices.MasterTableView.DataKeyValues(e.Item.ItemIndex)("invoicing_type") = "DUE_TO" Then
                dsShare.Tables(0).Columns("Amount").ColumnName = "School Amount"
                lastHdr = "School Amount"
            Else
                lastHdr = "Vivature Amount"
                dsShare.Tables(0).Columns("Amount").ColumnName = "Vivature Amount"
            End If

            rgShare.DataSource = dsShare
            rgShare.Rebind()
            Dim amountColumn As GridBoundColumn = rgShare.MasterTableView.GetColumn(lastHdr)
            amountColumn.Aggregate = GridAggregateFunction.Sum
            amountColumn.FooterStyle.HorizontalAlign = HorizontalAlign.Right
            amountColumn.FooterAggregateFormatString = "{0}"



            Dim groupingtype As GridBoundColumn = rgShare.MasterTableView.GetColumn("grouping_type")
            groupingtype.Visible = False

            Dim dispSeq As GridBoundColumn = rgShare.MasterTableView.GetColumn("disp_seq")
            dispSeq.Visible = False

            Dim Type As GridBoundColumn = rgShare.MasterTableView.GetColumn("Type")
            Type.FooterText = "Sub Total"
            Type.FooterStyle.Font.Bold = True
            Type.Aggregate = GridAggregateFunction.Custom





            Dim insPaidColumn As GridBoundColumn = rgShare.MasterTableView.GetColumn("Ins Paid")
            insPaidColumn.Aggregate = GridAggregateFunction.Sum
            insPaidColumn.FooterStyle.HorizontalAlign = HorizontalAlign.Right
            insPaidColumn.FooterAggregateFormatString = "{0}"

            Dim schoolCostColumn As GridBoundColumn = rgShare.MasterTableView.GetColumn("School Cost")
            schoolCostColumn.Aggregate = GridAggregateFunction.Sum
            schoolCostColumn.FooterStyle.HorizontalAlign = HorizontalAlign.Right
            schoolCostColumn.FooterAggregateFormatString = "{0}"

            Dim lessSchoolCostColumn As GridBoundColumn = rgShare.MasterTableView.GetColumn("Less School Cost")
            lessSchoolCostColumn.Aggregate = GridAggregateFunction.Sum
            lessSchoolCostColumn.FooterStyle.HorizontalAlign = HorizontalAlign.Right
            lessSchoolCostColumn.FooterAggregateFormatString = "{0}"

            Dim schoolShareColumn As GridBoundColumn = rgShare.MasterTableView.GetColumn("School Share")
            schoolShareColumn.Aggregate = GridAggregateFunction.Sum
            schoolShareColumn.FooterStyle.HorizontalAlign = HorizontalAlign.Right
            schoolShareColumn.FooterAggregateFormatString = "{0}"

            Dim vivatureShareColumn As GridBoundColumn = rgShare.MasterTableView.GetColumn("Vivature Share")
            vivatureShareColumn.Aggregate = GridAggregateFunction.Sum
            vivatureShareColumn.FooterStyle.HorizontalAlign = HorizontalAlign.Right
            vivatureShareColumn.FooterAggregateFormatString = "{0}"

            If e.CommandName = "Summary" Then
                '' Added by Prasanna on 29-Mar-2016
                gField.FieldName = "grouping_type"
                gField.SortOrder = GridSortOrder.Descending
                sField.FieldName = "grouping_type"
            End If

            Dim duetoSchool As GridBoundColumn = rgShare.MasterTableView.GetColumn("Due to School")
            duetoSchool.Aggregate = GridAggregateFunction.Sum
            duetoSchool.FooterStyle.HorizontalAlign = HorizontalAlign.Right
            duetoSchool.FooterAggregateFormatString = "{0}"

            Dim dueToVivature As GridBoundColumn = rgShare.MasterTableView.GetColumn("Due to Vivature")
            dueToVivature.Aggregate = GridAggregateFunction.Sum
            dueToVivature.FooterStyle.HorizontalAlign = HorizontalAlign.Right
            dueToVivature.FooterAggregateFormatString = "{0}"

            Dim netDueToSchool As GridBoundColumn = rgShare.MasterTableView.GetColumn("Net Due to School")
            netDueToSchool.Aggregate = GridAggregateFunction.Sum
            netDueToSchool.FooterStyle.HorizontalAlign = HorizontalAlign.Right
            netDueToSchool.FooterAggregateFormatString = "{0}"

            If e.CommandName = "Details" Then
                '' Added by Prasanna on 29-Mar-2016
                gField.FieldName = "disp_seq"
                sField.FieldName = "disp_seq"

                Dim chargeAmountColumn As GridBoundColumn = rgShare.MasterTableView.GetColumn("Charge Amount")
                chargeAmountColumn.Aggregate = GridAggregateFunction.Sum
                chargeAmountColumn.FooterStyle.HorizontalAlign = HorizontalAlign.Right
                chargeAmountColumn.FooterAggregateFormatString = "{0}"
            End If

            '' Added by Prasanna on 29-Mar-2016
            gExp.GroupByFields.Add(gField)
            gExp.SelectFields.Add(sField)
            rgShare.MasterTableView.GroupByExpressions.Add(gExp)

            rgShare.Rebind()

            rgShare.MasterTableView.Caption = String.Format("<div align='center' style='font-size: 12pt'><b> {0} - {1} </b></div><div align='center' style='font-size: 12pt'><b>{2} - Invoice Ref#: {3} &nbsp;&nbsp;&nbsp;&nbsp; Invoice Date: {4} &nbsp;&nbsp;&nbsp;&nbsp; Invoice Type: {5} &nbsp;&nbsp;&nbsp;&nbsp; Period From: {6} &nbsp;&nbsp;&nbsp;&nbsp; Period To: {7}</b></div>", e.CommandName, rgInvoices.MasterTableView.DataKeyValues(e.Item.ItemIndex)("name"), rgInvoices.MasterTableView.DataKeyValues(e.Item.ItemIndex)("hc_name"), rgInvoices.MasterTableView.DataKeyValues(e.Item.ItemIndex)("pm_inv_id"), Format(rgInvoices.MasterTableView.DataKeyValues(e.Item.ItemIndex)("invoice_date"), "MM-dd-yyyy"), rgInvoices.MasterTableView.DataKeyValues(e.Item.ItemIndex)("invoicing_type"), Format(rgInvoices.MasterTableView.DataKeyValues(e.Item.ItemIndex)("period_from"), "MM-dd-yyyy"), Format(rgInvoices.MasterTableView.DataKeyValues(e.Item.ItemIndex)("period_to"), "MM-dd-yyyy"))
            rgShare.MasterTableView.ExportToExcel()

        End If
    End Sub

    Protected Sub rgShare_ExportCellFormatting(ByVal sender As Object, ByVal e As Telerik.Web.UI.ExportCellFormattingEventArgs) Handles rgShare.ExportCellFormatting
        If e.FormattedColumn.UniqueName = "Claim#" Then
            e.Cell.Style("mso-number-format") = "0"
        End If
    End Sub

    Protected Sub rgShare_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgShare.ItemDataBound
        If TypeOf e.Item Is GridFooterItem Then
            e.Item.BackColor = System.Drawing.Color.Yellow
            Dim lblTotal As New Label
            lblTotal.Text = "Total"
            TryCast(e.Item, GridFooterItem)("Type").Controls.Add(lblTotal)
            e.Item.Style("mso-number-format") = "0.00"
            e.Item.Font.Bold = True
        End If

        If TypeOf e.Item Is GridGroupFooterItem Then
            e.Item.Font.Bold = True
            e.Item.BackColor = System.Drawing.Color.Silver
            e.Item.Style("mso-number-format") = "0.00"
        End If

        For Each groupItem As GridGroupHeaderItem In rgShare.MasterTableView.GetItems(GridItemType.GroupHeader)
            groupItem.Visible = False
        Next

    End Sub

    '' Modified By Vignesh Babu.S.S on 12-27-2016 To Clear Filter in Both GridTemplateColumn and GridBoundColumn
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each RoutingCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf RoutingCol Is GridTemplateColumn Then
                Dim RoutingTemp As GridTemplateColumn = TryCast(RoutingCol, GridTemplateColumn)
                RoutingTemp.CurrentFilterValue = String.Empty
            End If
            If TypeOf RoutingCol Is GridBoundColumn Then
                Dim RoutingTemp As GridBoundColumn = TryCast(RoutingCol, GridBoundColumn)
                RoutingTemp.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    '' Modified By Vignesh Babu.S.S on 12-27-2016 To Check the Filter Value before Assigning the Filter Function Default Values
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgInvoices.MasterTableView.GetColumn("grp_num").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgInvoices.MasterTableView.GetColumn("hc_name").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("hc_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInvoices.MasterTableView.GetColumn("amd_facility_code").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("amd_facility_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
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

        If rgInvoices.MasterTableView.GetColumn("Charges").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("Charges").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgInvoices.MasterTableView.GetColumn("Collections").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("Collections").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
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
        '' Added By Ramsekar.K on 07-Aug-2019 To add state column
        If rgInvoices.MasterTableView.GetColumn("state").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("state").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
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

        If rgInvoices.MasterTableView.GetColumn("created_by").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("created_by").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgInvoices.MasterTableView.GetColumn("creation_date").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("creation_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        '' Added By Abinaya B on 17-Oct-2019 To add check information columns
        If rgInvoices.MasterTableView.GetColumn("chk_number").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("chk_number").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgInvoices.MasterTableView.GetColumn("amount_chk").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("amount_chk").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgInvoices.MasterTableView.GetColumn("chk_date").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("chk_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgInvoices.MasterTableView.GetColumn("chk_status").CurrentFilterValue = "" Then
            rgInvoices.MasterTableView.GetColumn("chk_status").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    '' Modified By Vignesh Babu.S.S on 12-27-2016 To Assign Query In rgInvoices Grid
    Protected Sub chkShowCancel_CheckedChanged(ByVal sender As Object, ByVal e As System.EventArgs) Handles chkShowCancel.CheckedChanged
        'rgInvoices.Rebind()
        BindRecord()
    End Sub

    '' Added By Vignesh Babu.S.S on 12-27-2016 To Assign Values in Filter Template Combo box
    Protected Sub rgInvoices_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgInvoices.ItemDataBound
        If TypeOf e.Item Is GridFilteringItem Then
            If hfIncRevShareFlag.Value <> "" Then
                TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbIncRevShareFlag"), RadComboBox).SelectedValue = hfIncRevShareFlag.Value
            End If
            If hfInvoiceStatus.Value <> "" Then
                TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbInvoiceStatus"), RadComboBox).SelectedValue = hfInvoiceStatus.Value
            End If
            If hfInvoiceType.Value <> "" Then
                TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbInvoiceType"), RadComboBox).SelectedValue = hfInvoiceType.Value
            End If
            If hfPortalViewFlag.Value <> "" Then
                TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbPortalViewFlag"), RadComboBox).SelectedValue = hfPortalViewFlag.Value
            End If
        End If
    End Sub

    Protected Sub rgInvoices_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInvoices.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgInvoices.AllowFilteringByColumn Then
                TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgInvoices.AllowFilteringByColumn Then
                TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgInvoices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    '' Added By Vignesh Babu.S.S on 12-27-2016 To Call the "rgInvoices" ItemCommand with the CommandName filter 
    Protected Sub rbGetRecord_Click(sender As Object, e As System.EventArgs) Handles rbGetRecord.Click
        ClearFilterExpression(rgInvoices)
        If rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each item As GridFilteringItem In rgInvoices.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        Else
            Response.Write("<script language=""javascript"">alert('Please enter any one filter criteria.');</script>")
        End If
        ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Hide Loader", "hideLoader();", True)
    End Sub

    '' Added By Vignesh Babu.S.S on 12-27-2016 To assign the Query Statement for "rgInvoices" Grid
    Protected Sub BindRecord()
        Dim where_filterExp As String = ""
        Dim P_SHOW_CANCEL As String = "N"

        If chkShowCancel.Checked Then
            P_SHOW_CANCEL = "Y"
        End If

        If hfIncRevShareFlag.Value <> "" And hfIncRevShareFlag.Value <> "All" Then
            where_filterExp = " pi.included_rev_share_flag = '" + hfIncRevShareFlag.Value + "' "
        End If

        If hfInvoiceStatus.Value <> "" And hfInvoiceStatus.Value <> "All" Then
            If where_filterExp <> "" Then
                where_filterExp = where_filterExp + " AND pi.status = '" + hfInvoiceStatus.Value + "' "
            Else
                where_filterExp = " pi.status = '" + hfInvoiceStatus.Value + "' "
            End If
        End If

        If hfInvoiceType.Value <> "" And hfInvoiceType.Value <> "All" Then
            If where_filterExp <> "" Then
                where_filterExp = where_filterExp + " AND pi.invoicing_type = '" + hfInvoiceType.Value + "' "
            Else
                where_filterExp = " pi.invoicing_type = '" + hfInvoiceType.Value + "' "
            End If

        End If
        If hfPortalViewFlag.Value <> "" And hfPortalViewFlag.Value <> "All" Then
            If where_filterExp <> "" Then
                where_filterExp = where_filterExp + "AND pi.portal_view_flag='" + hfPortalViewFlag.Value + "' "
            Else
                where_filterExp = "pi.portal_view_flag='" + hfPortalViewFlag.Value + "' "
            End If
        End If

        If where_filterExp <> "" Then
            where_filterExp = where_filterExp + " AND "
        End If

        '' Added By Ramsekar.K on 07-Aug-2019 To add state column
        '' Added By Abinaya B on 17-Oct-2019 To add check information columns
        Try
            Dim Query As String = String.Format(" SELECT " &
                                                     "   g.grp_num " &
                                                     " , hc.hc_name " &
                                                     " , hc.amd_facility_code " &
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
                                                     " , cash_rep_pkg.get_grp_state(g.grp_id) state " &
                                                     " , pi.mailing_instructions " &
                                                     " , pi.memo " &
                                                     " , g.name " &
                                                     " , ( SELECT NVL(SUM(pid.amount),0) FROM pm_invoice_details pid WHERE pid.pm_inv_id = pi.pm_inv_id AND pid.pm_hc_misc_charge_id IS NOT NULL) Charges " &
                                                     " , ( SELECT NVL(SUM(pid.amount),0) FROM pm_invoice_details pid WHERE pid.pm_inv_id = pi.pm_inv_id AND pid.pm_mon_rev_share_id IS NOT NULL) Collections " &
                                                     " , DECODE(hc.athletic_billing_center_flag , 'Y' , 'ADS' , DECODE(hc.counseling_center_flag , 'Y' ,'COUNSEL' , 'PM')) ClaimSource " &
                                                     " , pi.created_by " &
                                                     " , pi.creation_date " &
                                                     " , pi.portal_view_flag " &
                                                     " , cr.chk_number " &
                                                     " , cr.amount_chk " &
                                                     " , cr.chk_date " &
                                                     " , cs.chk_status " &
                                                "  FROM " &
                                                    " pm_invoices pi " &
                                                    " LEFT JOIN (pm_invoice_check_register    picr " &
                                                            " JOIN check_register       cr          ON ( cr.chk_reg_id = picr.chk_reg_id ) " &
                                                            " JOIN check_status         cs          ON ( cs.chk_status_id = cr.chk_status_id AND cs.chk_status <> 'VOID' )) ON ( picr.pm_inv_id = pi.pm_inv_id ) " &
                                                    " JOIN health_centers hc ON (hc.hc_id = pi.hc_id) " &
                                                    " JOIN groups g ON (g.grp_id = hc.grp_id) " &
                                                "  WHERE " & where_filterExp &
                                                    " (( '" & P_SHOW_CANCEL & "' = 'Y' AND 1=1) " &
                                                        " OR " &
                                                    " ( '" & P_SHOW_CANCEL & "' = 'N' AND pi.status IN ('NEW', 'APPROVED'))) " &
                                                "  ORDER BY " &
                                                    " pi.invoice_date desc, g.grp_num, hc.hc_name ")


            sdsInvoices.SelectCommand = Query
            rgInvoices.DataSourceID = "sdsInvoices"
            rgInvoices.Rebind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    ''Added by Monica.V.K, Yogesh Kumar.K.G, Muthukaalai.G on 24-SEP-2018. To save the selected records in School can view? column.
    Protected Sub rbSave_Click(sender As Object, e As System.EventArgs) Handles rbSave.Click
        If rgInvoices.MasterTableView.GetSelectedItems.Length <> 0 Then
            Dim l_invoice_id As String
            Dim cbPortal_view_flag As WebControls.CheckBox
            Dim l_Portal_view_flag As String
            Dim l_inv_cat As String = ""
            con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim Errmsg As OracleParameter
            Try
                For Each Items As GridDataItem In rgInvoices.SelectedItems
                    l_invoice_id = Items.GetDataKeyValue("pm_inv_id")
                    cbPortal_view_flag = Items.FindControl("cbPortal_view_flag")
                    If (cbPortal_view_flag.Checked = True) Then
                        l_Portal_view_flag = "Y"
                    Else
                        l_Portal_view_flag = "N"
                    End If
                    If (l_inv_cat <> "") Then
                        l_inv_cat = l_inv_cat + "~"
                    End If
                    l_inv_cat = l_inv_cat + l_invoice_id + ";" + l_Portal_view_flag
                Next

                con.Open()
                cmd = New OracleCommand("pm_inv_pkg.mng_inv_portal_view", con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_PM_INV_STR", OracleType.Clob).Value = IIf(l_inv_cat <> "", l_inv_cat, DBNull.Value)
                Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                Errmsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(Errmsg)
                cmd.ExecuteNonQuery()
                Errmsg.Value = Errmsg.Value.ToString().Trim()
                If Errmsg.Value <> "SUCCESS" Then
                    ramViewInvoice.Alert(Errmsg.Value.ToString.Replace("""", "'"))
                End If
            Catch ex As Exception
                ramViewInvoice.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()

            End Try
            BindRecord()
        End If

    End Sub
    Protected Sub rbCancel_Click(sender As Object, e As System.EventArgs) Handles rbCancel.Click
        BindRecord()
    End Sub
    Protected Sub ibExportToExcel_Click(sender As Object, e As ImageClickEventArgs)

        Dim where_filterExp As String = ""
        Dim P_SHOW_CANCEL As String = "N"
        Dim daExportToExcel As New OracleDataAdapter
        Dim dtExportToExcel As New DataTable

        If chkShowCancel.Checked Then
            P_SHOW_CANCEL = "Y"
        End If

        If hfIncRevShareFlag.Value <> "" And hfIncRevShareFlag.Value <> "All" Then
            where_filterExp = " pi.included_rev_share_flag = '" + hfIncRevShareFlag.Value + "' "
        End If

        If hfInvoiceStatus.Value <> "" And hfInvoiceStatus.Value <> "All" Then
            If where_filterExp <> "" Then
                where_filterExp = where_filterExp + " AND pi.status = '" + hfInvoiceStatus.Value + "' "
            Else
                where_filterExp = " pi.status = '" + hfInvoiceStatus.Value + "' "
            End If
        End If

        If hfInvoiceType.Value <> "" And hfInvoiceType.Value <> "All" Then
            If where_filterExp <> "" Then
                where_filterExp = where_filterExp + " AND pi.invoicing_type = '" + hfInvoiceType.Value + "' "
            Else
                where_filterExp = " pi.invoicing_type = '" + hfInvoiceType.Value + "' "
            End If

        End If
        If hfPortalViewFlag.Value <> "" And hfPortalViewFlag.Value <> "All" Then
            If where_filterExp <> "" Then
                where_filterExp = where_filterExp + "AND pi.portal_view_flag='" + hfPortalViewFlag.Value + "' "
            Else
                where_filterExp = "pi.portal_view_flag='" + hfPortalViewFlag.Value + "' "
            End If
        End If

        If where_filterExp <> "" Then
            where_filterExp = where_filterExp + " AND "
        End If

        Try
            con = New OracleConnection(l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            con.Open()
            '' Added By Ramsekar.K on 07-Aug-2019 To add state column
            '' Added By Abinaya B on 17-Oct-2019 To add check information columns
            Dim Query As String = String.Format(" SELECT " &
                                                     "   g.grp_num " &
                                                     " , hc.hc_name " &
                                                     " , hc.amd_facility_code " &
                                                     " , DECODE(hc.athletic_billing_center_flag , 'Y' , 'ADS' , DECODE(hc.counseling_center_flag , 'Y' ,'COUNSEL' , 'PM')) claimsource " &
                                                     " , pi.pm_inv_id " &
                                                     " , TO_CHAR(pi.invoice_date, 'MM-dd-yyyy') invoice_date " &
                                                     " , TO_CHAR(pi.period_from, 'MM-dd-yyyy')  period_from " &
                                                     " , TO_CHAR(pi.period_to, 'MM-dd-yyyy')    period_to " &
                                                     " , DECODE(pi.invoicing_type,'DUE_TO','DUE TO','DUE FROM') invoicing_type " &
                                                     " , pi.invoice_amount " &
                                                     " , ( SELECT NVL(SUM(pid.amount),0) FROM pm_invoice_details pid WHERE pid.pm_inv_id = pi.pm_inv_id AND pid.pm_hc_misc_charge_id IS NOT NULL)   charges " &
                                                     " , ( SELECT NVL(SUM(pid.amount),0) FROM pm_invoice_details pid WHERE pid.pm_inv_id = pi.pm_inv_id AND pid.pm_mon_rev_share_id IS NOT NULL)    collections " &
                                                     " , pi.status " &
                                                     " , cr.chk_number " &
                                                     " , cr.amount_chk " &
                                                     " , TO_CHAR(cr.chk_date, 'MM-dd-yyyy')     chk_date " &
                                                     " , cs.chk_status " &
                                                     " , DECODE(pi.included_rev_share_flag,'Y','Yes','No')  included_rev_share " &
                                                     " , DECODE(pi.portal_view_flag,'Y','Yes','No') portal_view_flag " &
                                                     " , cash_rep_pkg.get_grp_state(g.grp_id) state " &
                                                     " , pi.mailing_instructions " &
                                                     " , pi.memo " &
                                                     " , pi.created_by " &
                                                     " , TO_CHAR(pi.creation_date, 'MM-dd-yyyy')    creation_date " &
                                                "  FROM " &
                                                    " pm_invoices pi " &
                                                     " LEFT JOIN (pm_invoice_check_register    picr " &
                                                            " JOIN check_register       cr          ON ( cr.chk_reg_id = picr.chk_reg_id ) " &
                                                            " JOIN check_status         cs          ON ( cs.chk_status_id = cr.chk_status_id AND cs.chk_status <> 'VOID' )) ON ( picr.pm_inv_id = pi.pm_inv_id ) " &
                                                    " JOIN health_centers hc ON (hc.hc_id = pi.hc_id) " &
                                                    " JOIN groups g ON (g.grp_id = hc.grp_id) " &
                                                "  WHERE " & where_filterExp &
                                                    " (( '" & P_SHOW_CANCEL & "' = 'Y' AND 1=1) " &
                                                        " OR " &
                                                    " ( '" & P_SHOW_CANCEL & "' = 'N' AND pi.status IN ('NEW', 'APPROVED'))) " &
                                                "  ORDER BY " &
                                                    "  pi.invoice_date desc, pi.invoicing_type, g.grp_num, hc.hc_name ")

            cmd = New OracleCommand(Query, con)
            daExportToExcel.SelectCommand = cmd
            daExportToExcel.Fill(dtExportToExcel)

            rgExcelInvoice.DataSource = dtExportToExcel
            rgExcelInvoice.MasterTableView.FilterExpression = rgInvoices.MasterTableView.FilterExpression
            rgExcelInvoice.Rebind()
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(0).HeaderText = "Group #"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(0).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(1).HeaderText = "Health Center"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(1).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(2).HeaderText = "Health Center Code"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(2).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(3).HeaderText = "Claim Source"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(3).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(4).HeaderText = "Invoice Ref#"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(4).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(5).HeaderText = "Invoice Date"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(5).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(5).ItemStyle.HorizontalAlign = HorizontalAlign.Center
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(6).HeaderText = "Period From"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(6).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(6).ItemStyle.HorizontalAlign = HorizontalAlign.Center
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(7).HeaderText = "Period To"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(7).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(7).ItemStyle.HorizontalAlign = HorizontalAlign.Center
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(8).HeaderText = "Invoice Type"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(8).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(9).HeaderText = "Invoice Amount"
            TryCast(rgExcelInvoice.MasterTableView.AutoGeneratedColumns(9), GridNumericColumn).DataFormatString = "{0:###,##0.00}"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(9).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(10).HeaderText = "Miscellaneous Charges"
            TryCast(rgExcelInvoice.MasterTableView.AutoGeneratedColumns(10), GridNumericColumn).DataFormatString = "{0:###,##0.00}"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(10).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(11).HeaderText = "Collections"
            TryCast(rgExcelInvoice.MasterTableView.AutoGeneratedColumns(11), GridNumericColumn).DataFormatString = "{0:###,##0.00}"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(11).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(12).HeaderText = "Status"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(12).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(13).HeaderText = "Check #"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(13).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(14).HeaderText = "Check Amount"
            TryCast(rgExcelInvoice.MasterTableView.AutoGeneratedColumns(14), GridNumericColumn).DataFormatString = "{0:###,##0.00}"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(14).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(15).HeaderText = "Check Date"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(15).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(15).ItemStyle.HorizontalAlign = HorizontalAlign.Center
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(16).HeaderText = "Check Status"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(16).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(17).HeaderText = "Include Rev Share?"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(17).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(18).HeaderText = "School Can View?"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(18).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(19).HeaderText = "State"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(19).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(20).HeaderText = "Mailing Instructions"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(20).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(21).HeaderText = "Memo"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(21).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(22).HeaderText = "Created By"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(22).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(23).HeaderText = "Creation Date"
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(23).ItemStyle.BorderColor = Color.LightGray
            rgExcelInvoice.MasterTableView.AutoGeneratedColumns(23).ItemStyle.HorizontalAlign = HorizontalAlign.Center
            rgExcelInvoice.Rebind()
            rgExcelInvoice.MasterTableView.ExportToExcel()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            daExportToExcel.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
    End Sub


End Class

