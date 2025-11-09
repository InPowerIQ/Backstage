'================================================================================================================================
' Purpose : To View Patient Billing History.

' Who             When           What
''--------        -------        -------
''Yogesh         07-July-15        Intial

''Yogesh         15-Sep-15        Fix the dropdown tab and enter key issue.
''
''Prasanna       09-Oct-2015      Added Page_Unload Event  
''
''Vijayalakshmi  02-Nov-2015      Refresh text set as empty

'' Yogesh        03-Dec-2015      While changing the group dropdown clear all the existing filter options and empty the grid. And also in 'BindBillingHistory', 'ExcelBindGetBillHistory', 'PDFBindGetBatches' 
''                                function where condition  acd.bill_method = 'I' is added.     

'' Yogesh       07-Dec-2015       To show all the allocation details whether it will have a pm_rec_id or not in ExcelBindGetBillHistory(), PDFBindGetBatches() & BindBillingClaimDetails() function.

'' Yogesh       24-Mar-2016       Modified the Query in BindBillingClaimDetails(), ExcelBindGetBillHistory() & PDFBindGetBatches() functions.

'' Yogesh       31-Mar-2016       Added two columns check date & created by in BindBillingClaimDetails(), ExcelBindGetBillHistory() & PDFBindGetBatches() functions.

'' Yogesh       15-Apr-2016       Removed the where condition bill_method = 'I' in BindBillingHistory(), ExcelBindGetBillHistory() & PDFBindGetBatches() functions.
''                                And also if the bill_method <> 'I' means I changed the color to Gray.

'' Yogesh       21-June-2016      Changed the interface into posting screen type. 
''
'' Jaiyanthi    05-Jul-2016       Added Insurance Icon near Student ComboBox,Added Columns First Submit Date,Payer Ctrl# and Last Submit Date,Added Image Buttons EDI History Icon,
''                                AR History icon,Notes Icon, Receipt History Icon.
''
'' Jaiyanthi    19-Jul-2016       Removed Validation in selecting Detail.set expand all rows when selecting detail.
''
''  Shabitha S  10-Nov-2016       Changes made in date format for filters.
''
'' Priyanka C.S. 23-Apr-2018      Adjust the window size for ucInsuranceInfo.
'' 
'' Priyanka C.S. 30-Jan-2019      Changed report calling path via new webservice.
''
'' Poorna K      01-Apr-2020      Changed the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''
'' Karthika R    10-Nov-2020       Rdf to Trdx Conversion and TrdxReport calling via New Webservice call.  
''================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Drawing
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports System.IO
Imports System.Data
Imports ReportsWS

Partial Class PM_BillingHistory
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim con, conBill As New OracleConnection
    Dim cmd, cmdBill As New OracleCommand
    Dim dateFilter As String = ""
    Dim caption As String
    Dim FilterExpression As String = ""
    Dim statusfilter As String = ""
    Dim removefilter As String = ""
    Dim GetFile As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me).Services.Add(New ServiceReference("~/wsPMSystem.asmx"))

        sdsProvider.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsPostedClaims.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Not Page.IsPostBack Then
            rgBillingHistory.DataSource = String.Empty
            rgBillingHistory.Rebind()
            hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        End If
        If hfBillHisGrpID.Value = "" Then
            rcbSearchStudents.Enabled = False
            rcbProvider.Enabled = False
        Else
            rcbSearchStudents.Enabled = True
            rcbProvider.Enabled = True
        End If

        If TryCast(ucInsuranceInfo.FindControl("hfStudentid"), HiddenField).Value = "" Then
            rwInsurance.VisibleOnPageLoad = False
            rwInsurance.Visible = False
        End If

        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim rcbBillHisGrp As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        AddHandler rcbBillHisGrp.SelectedIndexChanged, AddressOf rcbBillHisGrp_SelectedIndexChanged

        rcbBillHisGrp.OnClientSelectedIndexChanged = "BillHisSelectedIndexChanged"
        rcbBillHisGrp.AutoPostBack = True
        rcbBillHisGrp.Width = Unit.Pixel(100)
        rcbBillHisGrp.TabIndex = 1

        rcbProvider.ToolTip = rcbProvider.Text
        rcbSearchStudents.ToolTip = rcbSearchStudents.Text

    End Sub

    Protected Sub rcbBillHisGrp_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        Dim rcbBill As RadComboBox = TryCast(sender, RadComboBox)

        If rcbBill.SelectedValue <> "" Then
            rcbBill.Focus()
            rcbProvider.Items.Clear()
            rcbProvider.DataBind()
            rcbProvider.Items.Insert(0, New RadComboBoxItem("All Providers", ""))
            BindBillingHistory(statusfilter)
            'If rcbProvider.Items.Count <> 0 Then
            '    rcbProvider.Items.Clear()
            'End If
            'rcbProvider.DataBind()
            'sdsProvider.DataBind()
        Else
            rtbName.Text = ""
            rcbProvider.Text = "All Providers"
            rcbSearchStudents.Text = ""
            hfStuID.Value = "0"
            rcbDateType.ClearSelection()
            rcbViewBy.ClearSelection()
            rcbClmSource.ClearSelection()
            rdpFrmDate.Clear()
            rdpToDate.Clear()
            rblSumDet.Text = "Summary"
            rcbSearchStudents.Enabled = False
            rcbProvider.Enabled = False
            BindBillingHistory(statusfilter)
        End If

    End Sub

    Protected Sub BindBillingClaimDetails(ByVal index As Int32)
        Dim rgBillingDetail As RadGrid = TryCast(rgBillingHistory.MasterTableView.Items(index).ChildItem.FindControl("rgBillingDetail"), RadGrid)
        Dim sdsBillingDetail As SqlDataSource = TryCast(rgBillingHistory.MasterTableView.Items(index).ChildItem.FindControl("sdsBillingDetail"), SqlDataSource)
        sdsBillingDetail.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        hfclmHdrid.Value = rgBillingHistory.MasterTableView.Items(index).GetDataKeyValue("claimNo")

        Try
            sdsBillingDetail.SelectCommand = " SELECT " & _
                                                            " q.* " & _
                                                            " , (q.charged - q.applied)               balance " & _
                                              " FROM " & _
                                                            " ( " & _
                                                                " SELECT " & _
                                                                        " acd.entered_prc_code " & _
                                                                        " , acd.dos_from " & _
                                                                        " , acd.bill_method " & _
                                                                        " , acd.amd_clm_det_id " & _
                                                                        " , (NVL(acd.units, 1) * NVL(acd.amount_charged, 0))       charged " & _
                                                                        " ,               (   " & _
                                                                " SELECT  " & _
                                                                                " NVL(SUM(arcd.amount), 0)  " & _
                                                                " FROM   " & _
                                                                                " amd_receipt_claim_details         arcd " & _
                                                                " WHERE  " & _
                                                                                " arcd.amd_clm_det_id = acd.amd_clm_det_id " & _
                                                                                " AND arcd.allocation_type IN ('PAYMENT', 'WRITEOFF')  " & _
                                                                " )              applied " & _
                                                         " FROM " & _
                                                                        " amd_claim_details                 acd " & _
                                                        " WHERE " & _
                                                                       " acd.amd_clm_hdr_id = " & rgBillingHistory.MasterTableView.Items(index).GetDataKeyValue("claimNo") & _
                                                        " ) q "


            rgBillingDetail.DataSourceID = sdsBillingDetail.ID
            rgBillingDetail.Rebind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
        End Try
    End Sub
    Protected Sub BindBillingClaimDetailsAlloc(ByVal rgBillingDetail As RadGrid, ByVal index As Int32)
        Dim rgBillingDetailAllocation As RadGrid = TryCast(rgBillingDetail.MasterTableView.Items(index).ChildItem.FindControl("rgBillingDetailAllocation"), RadGrid)
        Dim sdsBillingDetailAllocation As SqlDataSource = TryCast(rgBillingDetail.MasterTableView.Items(index).ChildItem.FindControl("sdsBillingDetailAllocation"), SqlDataSource)

        sdsBillingDetailAllocation.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim paymntdate As String = ""

        If rdpFrmDate.SelectedDate IsNot Nothing And rdpToDate.SelectedDate IsNot Nothing Then
            If rcbDateType.Text = "PAYMENT" Then
                paymntdate = " AND TRUNC(arcd.allocation_date) BETWEEN TRUNC(TO_DATE( '" & rdpFrmDate.SelectedDate & "', 'MM/dd/yyyy')) AND  TRUNC(TO_DATE('" & rdpToDate.SelectedDate & "', 'MM/dd/yyyy')) "
            End If
        End If
        Try

            sdsBillingDetailAllocation.SelectCommand = " SELECT " & _
                                                        " arcd.allocation_code " & _
                                                         " , arcd.allocation_date serv_date " & _
                                                         " , arcd.amd_rec_clm_det_id allocation_no " & _
                                                         " , arcd.orig_amd_rec_clm_det_id Origin_no " & _
                                                         " , NVL(( SELECT pr.document_num FROM pm_receipts pr WHERE pr.pm_rec_id = arcd.pm_rec_id ), arcd.check_number)   chk_num " & _
                                                         " , arcd.amount   paid_applied " & _
                                                         " , arcd.allocation_type " & _
                                                         " , arcd.txn_type " & _
                                                         " , arcd.memo " & _
                                                         " , arcd.created_by             user_name " & _
                                                         " , prb.pm_rec_bch_date         Check_date" & _
                                         " FROM " & _
                                                         " amd_claim_details                 acd " & _
                                                         " JOIN amd_receipt_claim_details    arcd    ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " & _
                                                         " LEFT JOIN pm_receipts             pr      ON ( arcd.pm_rec_id = pr.pm_rec_id) " & _
                                                         " LEFT JOIN pm_receipt_batches      prb     ON ( prb.pm_rec_bch_id = pr.pm_rec_bch_id) " & _
                                        " WHERE " & _
                                                        " acd.amd_clm_det_id = " & rgBillingDetail.MasterTableView.Items(index).GetDataKeyValue("amd_clm_det_id") & _
                                                        " AND arcd.allocation_Type <> 'ALLOWED' " & _
                                                        paymntdate &
                                        " ORDER BY " & _
                                                        "serv_date DESC,arcd.allocation_code   "

            rgBillingDetailAllocation.DataSourceID = sdsBillingDetailAllocation.ID
            rgBillingDetailAllocation.Rebind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
        End Try
    End Sub
    Protected Sub rgBillingDetail_OnItemDataBound(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim rgBillingDetail As RadGrid = TryCast(sender, RadGrid)
        For Each item As GridDataItem In rgBillingDetail.Items
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("background-color", "Transparent")
            TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("border-width", "0px")

            If item.GetDataKeyValue("bill_method").ToString <> "I" Then
                item.BackColor = Color.Gray
            End If
        Next
    End Sub

    Protected Sub rbGetClaim_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetClaim.Click
        BindBillingHistory(statusfilter)
        If rblSumDet.Text = "Detail" Then
            For Each item As GridDataItem In rgBillingHistory.Items
                BindBillingClaimDetails(item.ItemIndex)
                item.Expanded = True



                'If item.GetDataKeyValue("status") = "COMPLETED" Or item.GetDataKeyValue("status") = "RECONCILE" Then
                '    If item.GetDataKeyValue("amtCharge") = "0" Then
                '        item.Expanded = False
                '    Else
                '        BindBillingClaimDetails(item.ItemIndex)
                '        item.Expanded = True
                '    End If
                'End If
            Next
        Else
            For Each item As GridDataItem In rgBillingHistory.Items
                item.Expanded = False
            Next
        End If
    End Sub

    Protected Sub BiillHistoryClearFilter(ByVal filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridBoundColumn Then
                Dim Clumn As GridBoundColumn = TryCast(Col, GridBoundColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgBillingHistory_ExportCellFormatting(ByVal sender As Object, ByVal e As Telerik.Web.UI.ExportCellFormattingEventArgs) Handles rgBillingHistory.ExportCellFormatting
        e.Cell.BorderColor = Drawing.Color.Black
        e.Cell.BorderWidth = "1"
    End Sub

    Protected Sub rgBillingHistory_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBillingHistory.ItemCommand

        If e.CommandName = "Sort" Or e.CommandName = "RebindGrid" Or e.CommandName = "Filter" Then
            BindBillingHistory(statusfilter)
        End If

        If e.CommandName = "ExportToPdfCommandName" Then
            Dim datecaption As String
            If rdpFrmDate.DateInput.Text <> "" And rdpToDate.DateInput.Text <> "" Then
                datecaption = "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> From Date : </b> " + Format(rdpFrmDate.SelectedDate, "MM-dd-yyyy") + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> To Date : </b> " + Format(rdpToDate.SelectedDate, "MM-dd-yyyy")
                caption = "<div align='left' style='font-size: 9pt'><b> Student : </b> " + rcbSearchStudents.Text + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> Provider : </b>  " + rcbProvider.Text + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> Claim Source : </b>   " + rcbClmSource.Text + datecaption + "</div>"
            Else
                caption = "<div align='left' style='font-size: 9pt'><b> Student : </b> " + rcbSearchStudents.Text + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> Provider : </b>  " + rcbProvider.Text + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> Claim Source : </b>   " + rcbClmSource.Text + "</div>"
            End If

            Dim dtPdfBIllHis As New Data.DataTable
            Try
                con.Open()
                Dim BillHisquery As String = " SELECT " & _
                                                          " ach.amd_clm_hdr_id                                      ""ClaimNo"" " & _
                                                          " , acd.entered_prc_code                                  ""CPT""  " & _
                                                          " , ach.dos                     ""DOS""  " & _
                                                          " , acd.units*acd.amount_charged                          ""Charged"" " & _
                                                          " , ( SELECT NVL(SUM(arcd.amount), 0) FROM amd_receipt_claim_details arcd WHERE arcd.amd_clm_det_id = acd.amd_clm_det_id AND arcd.allocation_type IN ('PAYMENT', 'WRITEOFF') )  ""Applied"" " & _
                                                          " , pm_inv_pkg.get_clm_det_open_amt(acd.amd_clm_det_id)   ""Balance"" " & _
                                                          " , DECODE(acd.bill_method, 'I', 'INSURANCE', 'E', 'EXCLUDE', 'W', 'WRITEOFF', 'P', 'PATIENT')  ""Bill Method"" " & _
                                                          " , pm_pkg.get_resource_name(ach.orig_pm_res_id)          ""Provider"" " & _
                                                          " , hc.hc_name                                            ""Health Center""  " & _
                                                          " , ach.claim_source                                      ""Claim Source"" " & _
                                                          " , ach.status                                            ""Status""  " & _
                                                          " , arcd.allocation_code                                  ""Allocation Code"" " & _
                                                          " , TO_CHAR(arcd.allocation_date, 'MM-DD-YYYY')           ""Allocation Date"" " & _
                                                          " , arcd.amd_rec_clm_det_id                               ""Allocation #"" " & _
                                                          " , arcd.orig_amd_rec_clm_det_id                          ""Origin Alloc #"" " & _
                                                          " , NVL(( SELECT pr.document_num FROM pm_receipts pr WHERE pr.pm_rec_id = arcd.pm_rec_id ), arcd.check_number)  ""Check #"" " & _
                                                          " , TO_CHAR(prb.pm_rec_bch_date, 'MM-DD-YYYY')             ""Check date"" " & _
                                                          " , arcd.amount                                           ""Applied Amt"" " & _
                                                          " , arcd.allocation_type                                  ""Allocation Type"" " & _
                                                          " , arcd.txn_type                                         ""Transaction Type"" " & _
                                                          " , arcd.created_by                                        ""User"" " & _
                                                          " , arcd.memo                                             ""Memo"" " & _
                                                          " , ach.clm_payer_ctrl_num      ""Payer_Ctrl"" " & _
                                                          " , ach.edi_first_sent_date       " & _
                                                          " , ach.edi_last_sent_date        " & _
                                            " FROM  " & _
                                                          " amd_claim_hdrs ach " & _
                                                          " JOIN health_centers hc ON (hc.hc_id=ach.hc_id) " & _
                                                          " JOIN amd_claim_details acd ON (acd.amd_clm_hdr_id=ach.amd_clm_hdr_id) " & _
                                                          " JOIN pm_visit_proc_codes pvpc ON (pvpc.pm_visit_proc_id = acd.pm_visit_proc_id) " & _
                                                          " LEFT JOIN amd_receipt_claim_details arcd ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id AND arcd.allocation_type IN ('PAYMENT', 'WRITEOFF'))  " & _
                                                          " LEFT JOIN pm_receipts                pr  ON ( arcd.pm_rec_id = pr.pm_rec_id) " & _
                                                          " LEFT JOIN pm_receipt_batches         prb ON ( prb.pm_rec_bch_id = pr.pm_rec_bch_id) " & _
                                             " WHERE " & _
                                                          " ach.stu_id = " & hfStuID.Value & _
                                            " ORDER BY " & _
                                                          " ach.dos desc, DECODE(acd.bill_method, 'I', '1', acd.bill_method), arcd.allocation_date desc, arcd.allocation_code "
                cmdBill = New OracleCommand(BillHisquery, con)
                dtPdfBIllHis.Load(cmdBill.ExecuteReader, Data.LoadOption.OverwriteChanges)
                cmdBill.ExecuteNonQuery()

                rgHiddenBillingGrid.AutoGenerateColumns = False
                rgHiddenBillingGrid.ExportSettings.OpenInNewWindow = True
                rgHiddenBillingGrid.MasterTableView.AllowPaging = False
                rgHiddenBillingGrid.ExportSettings.Pdf.PageWidth = "2480"
                rgHiddenBillingGrid.ExportSettings.Pdf.PageHeight = "900"
                rgHiddenBillingGrid.ExportSettings.Pdf.PaperSize = GridPaperSize.A4


                rgHiddenBillingGrid.DataSource = dtPdfBIllHis

            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
            Finally
                cmdBill.Dispose()
                con.Close()
                dtPdfBIllHis.Dispose()
            End Try
            rgHiddenBillingGrid.Rebind()
            rgHiddenBillingGrid.MasterTableView.ExportToPdf()

        End If

        If e.CommandName = RadGrid.ExpandCollapseCommandName Then
            hfclmHdrid.Value = e.Item.ItemIndex
            BindBillingClaimDetails(e.Item.ItemIndex)
        End If




    End Sub
    Protected Sub rgBillingDetail_OnItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs)
        Dim rgBillingDetail As RadGrid = TryCast(sender, RadGrid)
        If e.CommandName = RadGrid.ExpandCollapseCommandName Then
            BindBillingClaimDetailsAlloc(rgBillingDetail, e.Item.ItemIndex)
        End If
    End Sub
    Protected Sub rgBillingDetailAllocation_OnItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs)
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.ItemIndex >= 0 Then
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

    Public Sub BindBillingHistory(ByVal filterexp As String)
        Dim pmresid As String = ""
        Dim status As String = ""
        Dim clmsource As String = ""
        Dim joinCondition As String = ""
        Dim datecaption As String
        Dim Statfilter As String = ""

        If rcbProvider.SelectedValue <> "" Then
            'And rcbProvider.SelectedValue <> 0
            pmresid = " AND ach.orig_pm_res_id = " & rcbProvider.SelectedValue
        End If

        If rdpFrmDate.SelectedDate IsNot Nothing And rdpToDate.SelectedDate IsNot Nothing Then
            datecaption = "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> From Date : </b> " + Format(rdpFrmDate.SelectedDate, "MM-dd-yyyy") + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> To Date : </b> " + Format(rdpToDate.SelectedDate, "MM-dd-yyyy")
            If rcbDateType.Text = "SERVICE" Then
                dateFilter = " AND TRUNC(ach.dos) BETWEEN TRUNC(TO_DATE( '" & rdpFrmDate.SelectedDate & "', 'MM/dd/yyyy')) AND  TRUNC(TO_DATE('" & rdpToDate.SelectedDate & "', 'MM/dd/yyyy')) "
            Else
                dateFilter = " AND EXISTS (SELECT 1 FROM amd_receipt_claim_details arcd WHERE arcd.amd_clm_det_id = acd.amd_clm_det_id AND TRUNC(arcd.allocation_date) BETWEEN TRUNC(TO_DATE( '" & rdpFrmDate.SelectedDate & "', 'MM/dd/yyyy')) AND  TRUNC(TO_DATE('" & rdpToDate.SelectedDate & "', 'MM/dd/yyyy'))) "
            End If

        Else
            datecaption = ""
        End If

        If rcbViewBy.Text = "Open Items" Then
            status = "AND ach.status <> 'COMPLETED' "
        End If

        If filterexp <> "" Then
            Statfilter = "AND ach.status IN (" & filterexp & ")"
        End If

        If rcbClmSource.Text = "ADS" Then
            clmsource = "AND ach.claim_source = 'ADS' "
        ElseIf rcbClmSource.Text = "PM" Then
            clmsource = "AND ach.claim_source = 'PM' "
        ElseIf rcbClmSource.Text = "EMR" Then
            clmsource = "AND ach.claim_source = 'EMR' "
        ElseIf rcbClmSource.Text = "EXTERNAL" Then
            clmsource = "AND ach.claim_source = 'EXTERNAL' "
        ElseIf rcbClmSource.Text = "COUNSEL" Then
            clmsource = "AND ach.claim_source = 'COUNSEL' "
        End If
        Try
            sdsPostedClaims.SelectCommand = " SELECT " & _
                                                        " ach.amd_clm_hdr_id                                    claimNo " & _
                                                        " ,TRUNC(ach.dos)                     dos  " & _
                                                        " , ach.claim_source                                   claimsource " & _
                                                        " , ach.status                                          status " & _
                                                        " , pm_inv_pkg.get_clm_charged_amt(ach.amd_clm_hdr_id)  amtCharge " & _
                                                        " , acr.billed                                          billedAmt " & _
                                                        " , pm_pkg.get_resource_name(ach.orig_pm_res_id)        provName " & _
                                                        " , hc.hc_name                                          hcname " & _
                                                            " , (  " & _
                                                                 "  SELECT " & _
                                                                                 "  NVL(SUM(arcd.amount), 0) " & _
                                                                 "  FROM " & _
                                                                                 "  amd_claim_details                          acd " & _
                                                                                 "  JOIN amd_receipt_claim_details              arcd       ON ( acd.amd_clm_det_id = arcd.amd_clm_det_id ) " & _
                                                                 "  WHERE  " & _
                                                                                 "  acd.amd_clm_hdr_id = ach.amd_clm_hdr_id " & _
                                                                                 "  AND arcd.allocation_type IN ('PAYMENT', 'WRITEOFF')  " & _
                                                             "  )  paid_amt " & _
                                                        " , ach.clm_payer_ctrl_num      Payer_ctrl " & _
                                                        " , TRUNC(ach.edi_first_sent_date)  edi_first_sent_date " & _
                                                        " , TRUNC(ach.edi_last_sent_date)   edi_last_sent_date  " & _
                                            " FROM " & _
                                                        " amd_claim_hdrs ach " & _
                                                        " JOIN amd_claim_recons acr ON  (ach.amd_clm_hdr_id = acr.amd_clm_hdr_id)" & _
                                                        " JOIN health_centers hc ON (hc.hc_id=ach.hc_id) " & _
                                             " WHERE " & _
                                                         " ach.stu_id = " & hfStuID.Value & _
                                                          pmresid &
                                                           dateFilter &
                                                           status &
                                                           clmsource &
                                                           Statfilter &
                                          " ORDER BY " & _
                                                          " ach.dos desc "


            rgBillingHistory.DataSourceID = sdsPostedClaims.ID
            rgBillingHistory.Rebind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
        End Try
    End Sub

    Private Sub ExpandButtonStyle(ByVal expandButton As Button)
        expandButton.Style.Add("background-color", "Transparent")
        expandButton.Style.Add("border-bottom", "None")
        expandButton.Style.Add("border-left", "None")
        expandButton.Style.Add("border-right", "None")
        expandButton.Style.Add("border-top", "None")
    End Sub

    Protected Sub rgBillingHistory_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBillingHistory.ItemDataBound


        If TypeOf e.Item Is GridDataItem Then
            Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgBillingHistory As RadGrid = TryCast(sender, RadGrid)
            Dim expandButton As Button = TryCast(item("ExpandColumn").Controls(0), Button)
            ExpandButtonStyle(expandButton)
            Dim STATUS As String = DataBinder.Eval(e.Item.DataItem, "STATUS")
            Dim CHARGE As String = DataBinder.Eval(e.Item.DataItem, "AMTCHARGE").ToString

            'TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("visibility", "hidden")

            'If STATUS = "COMPLETED" Or STATUS = "RECONCILE" Then
            '    If CHARGE = "0" Then
            '        TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("visibility", "hidden")
            '    Else
            '        TryCast(item("ExpandColumn").Controls(0), Button).Style.Add("visibility", "visible")
            '    End If
            'End If

            rgBillingHistory.MasterTableView.ExpandCollapseColumn.Visible = False
            rgBillingHistory.MasterTableView.ExpandCollapseColumn.Display = False

            TryCast(e.Item.FindControl("imgbtnHistories"), ImageButton).OnClientClick = String.Format("return imgbtnHistories_OnClientClick('{0}' ,'{1}');", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("claimNo").ToString(), e.Item.ItemIndex)
            TryCast(e.Item.FindControl("imgbtnHistories"), ImageButton).Visible = True

            Dim imgUtabHist As ImageButton = DirectCast(e.Item.FindControl("imgUtabHist"), ImageButton)
            imgUtabHist.OnClientClick = String.Format("return imgUtabHist_OnClientClick(this,'{0}');", e.Item.ItemIndex)

            Dim imgARHistory As ImageButton = DirectCast(e.Item.FindControl("imgARHistory"), ImageButton)
            imgARHistory.OnClientClick = String.Format("return imgARHistory_OnClientClick(this,'{0}');", e.Item.ItemIndex)

            Dim imgReceiptHist As ImageButton = DirectCast(e.Item.FindControl("imgReceiptHist"), ImageButton)
            imgReceiptHist.OnClientClick = String.Format("return imgReceiptHist_OnClientClick(this,'{0}');", e.Item.ItemIndex)


        End If
    End Sub

    Protected Sub btnBillSelect_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnBillSelect.Click
        If hfBillHisGrpID.Value <> "" Then
            rcbSearchStudents.Enabled = True
            rcbProvider.Enabled = True
            rtbName.Text = hfGrpName.Value
            rcbProvider.Text = "All Providers"
            rcbSearchStudents.Text = ""
            hfStuID.Value = "0"
            rcbDateType.ClearSelection()
            rcbViewBy.ClearSelection()
            rcbClmSource.ClearSelection()
            rdpFrmDate.Clear()
            rdpToDate.Clear()
            rblSumDet.Text = "Summary"
            rcbProvider.Items.Clear()
            rcbProvider.DataBind()
            rcbProvider.Items.Insert(0, New RadComboBoxItem("All Providers", ""))
            BindBillingHistory(statusfilter)
        Else
            rcbSearchStudents.Enabled = False
            rcbProvider.Enabled = False
        End If
    End Sub

    Protected Sub rcbClmStatus_OnSelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        For Each item As RadComboBoxItem In TryCast(sender, RadComboBox).CheckedItems
            If statusfilter = "" Then
                statusfilter = "'" & item.Text & "'"
            Else
                statusfilter = statusfilter + "," + "'" + item.Text + "'"
            End If
        Next
        removefilter = statusfilter

        BindBillingHistory(statusfilter)
    End Sub

    Protected Sub rcbClmStatus_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim filterString As String() = removefilter.Replace("'", "").Split(",")

        For item As Integer = 0 To filterString.Length - 1
            If TryCast(sender, RadComboBox).FindItemByText(filterString(item).Trim) IsNot Nothing Then
                TryCast(sender, RadComboBox).FindItemByText(filterString(item).Trim).Checked = True
            End If
        Next
    End Sub

    Protected Sub dgExcelGrid_ItemDataBound(ByVal sender As Object, ByVal e As DataGridItemEventArgs)
        If e.Item.ItemType = ListItemType.Item Or e.Item.ItemType = ListItemType.AlternatingItem Then
            'To format Charged Column in Amount format
            e.Item.Cells(4).Style("mso-number-format") = "0.00"
            'To format Applied Column in Amount format
            e.Item.Cells(5).Style("mso-number-format") = "0.00"
            'To format Balance Column in Amount format
            e.Item.Cells(6).Style("mso-number-format") = "0.00"
            'To format Applied Amt Column in Amount format
            e.Item.Cells(20).Style("mso-number-format") = "0.00"
            'To Align First Submit date
            e.Item.Cells(12).HorizontalAlign = HorizontalAlign.Center
            'To Align Last Submit date
            e.Item.Cells(13).HorizontalAlign = HorizontalAlign.Center
            'To Align DOS
            e.Item.Cells(3).HorizontalAlign = HorizontalAlign.Center
            'To Align Allocation Code
            e.Item.Cells(14).HorizontalAlign = HorizontalAlign.Left
            'To Align Allocation Date
            e.Item.Cells(15).HorizontalAlign = HorizontalAlign.Center
            'To Align Check Date
            e.Item.Cells(19).HorizontalAlign = HorizontalAlign.Center
            'To Align Payer Ctrl#
            e.Item.Cells(1).HorizontalAlign = HorizontalAlign.Left
        End If
    End Sub

    Protected Sub rgHiddenBillingGrid_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgHiddenBillingGrid.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            TryCast(e.Item, GridDataItem)("ClaimNo").HorizontalAlign = HorizontalAlign.Right
            TryCast(e.Item, GridDataItem)("Payer_Ctrl").HorizontalAlign = HorizontalAlign.Left

            TryCast(e.Item, GridDataItem)("Charged").HorizontalAlign = HorizontalAlign.Right
            TryCast(e.Item, GridDataItem)("Applied").HorizontalAlign = HorizontalAlign.Right
            TryCast(e.Item, GridDataItem)("Balance").HorizontalAlign = HorizontalAlign.Right

            TryCast(e.Item, GridDataItem)("Applied Amt").HorizontalAlign = HorizontalAlign.Right
            TryCast(e.Item, GridDataItem)("Allocation #").HorizontalAlign = HorizontalAlign.Right
            TryCast(e.Item, GridDataItem)("Origin Alloc #").HorizontalAlign = HorizontalAlign.Right
            TryCast(e.Item, GridDataItem)("Check date").HorizontalAlign = HorizontalAlign.Center
            TryCast(e.Item, GridDataItem)("edi_first_sent_date").HorizontalAlign = HorizontalAlign.Center
            TryCast(e.Item, GridDataItem)("edi_last_sent_date").HorizontalAlign = HorizontalAlign.Center
            TryCast(e.Item, GridDataItem)("Allocation Date").HorizontalAlign = HorizontalAlign.Center
            TryCast(e.Item, GridDataItem)("DOS").HorizontalAlign = HorizontalAlign.Center
            TryCast(e.Item, GridDataItem)("CPT").HorizontalAlign = HorizontalAlign.Right
        End If

        If TypeOf e.Item Is GridHeaderItem Then
            e.Item.HorizontalAlign = HorizontalAlign.Center
        End If
    End Sub

    Protected Sub rgHiddenBillingGrid_PdfExporting(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridPdfExportingArgs) Handles rgHiddenBillingGrid.PdfExporting
        e.RawHTML = "<div align='center' style='font-size: 12pt'><b>" + "PATIENT BILLING HISTORY " + "</b></div> <div align='center' style='font-size: 10pt'><b>" + rtbName.Text + "</b> </div>" + caption + " <div align ='right' style='font-size: 8pt'><b align='right'> Report Date : </b>" + Date.Today.ToString("MM-dd-yyyy") + "</div>" + e.RawHTML

    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgBillingHistory.MasterTableView.GetColumn("dos").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgBillingHistory.MasterTableView.GetColumn("claimNo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgBillingHistory.MasterTableView.GetColumn("Payer_ctrl").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgBillingHistory.MasterTableView.GetColumn("amtCharge").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgBillingHistory.MasterTableView.GetColumn("paid_amt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgBillingHistory.MasterTableView.GetColumn("TotalBalance").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgBillingHistory.MasterTableView.GetColumn("provName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgBillingHistory.MasterTableView.GetColumn("hcname").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgBillingHistory.MasterTableView.GetColumn("edi_first_sent_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgBillingHistory.MasterTableView.GetColumn("edi_last_sent_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rgBillingHistory_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBillingHistory.PreRender
        For Each item As GridDataItem In rgBillingHistory.MasterTableView.Items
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
    Protected Sub imgbtnInsurance_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)

        TryCast(ucInsuranceInfo.FindControl("hfStudentid"), HiddenField).Value = rcbSearchStudents.SelectedValue
        TryCast(ucInsuranceInfo.FindControl("hfSelectedGrpID"), HiddenField).Value = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox).SelectedValue
        TryCast(ucInsuranceInfo.FindControl("hfAddInsurance"), HiddenField).Value = "Yes"
        TryCast(ucInsuranceInfo.FindControl("rgInsurance"), RadGrid).MasterTableView.IsItemInserted = False


        TryCast(ucInsuranceInfo.FindControl("rgInsurance"), RadGrid).Rebind()
        TryCast(ucInsuranceInfo.FindControl("rwImageDetails"), RadWindow).Title = String.Format("Insurance - {0} - {1}", rcbSearchStudents.Text, rtbName.Text)
        rwInsurance.Title = String.Format("Insurance Info - {0} ({1})", rcbSearchStudents.SelectedItem, rtbName.Text)
        rwInsurance.VisibleOnPageLoad = True
        rwInsurance.Visible = True

    End Sub


    Public Sub CloseAction(ByVal result As String)
        If result = "CLOSE" Then
            rwInsurance.Visible = False
            rwInsurance.VisibleOnPageLoad = False
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEDIClaimHistories(ByVal clmHdrID As String) As Generic.IList(Of EDIClaimHistories)
        Dim l_ConnStr As New ConnString
        Dim conError As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim daError As New OracleDataAdapter
        Dim cmdError As New OracleCommand
        Dim dsError As New Data.DataSet
        Dim errorList As New Generic.List(Of EDIClaimHistories)()
        Dim l_error As EDIClaimHistories
        '  filterExpression = If(filterExpression <> "", " AND " & filterExpression, "")
        Try
            conError.Open()

            Dim query As String = String.Format(" SELECT " & _
 " ebch.edi_clm_hdr_id " & _
 " , TO_CHAR(ebch.status_datetime, 'MM-dd-yyyy') StatusDate " & _
 " , ebch.source " & _
 " , ebch.doc_type " & _
 " , ebch.status " & _
 " , ebch.message " & _
 " , (SELECT ebhdr.edi_clm_bat_id FROM edi_billing_claim_hdrs ebhdr WHERE ebhdr.edi_clm_hdr_id = ebch.edi_clm_hdr_id ) EDIClmBatID  " & _
 " , ebch.ch_claim_status  " & _
 " , ebch.payer_claim_ctrl_no " & _
 " , ebch.clm_pat_acct_num " & _
" FROM " & _
 " edi_billing_claim_histories ebch" & _
" WHERE " & _
 " ebch.amd_clm_hdr_id = {0} " & _
" ORDER BY " & _
 " ebch.status_datetime desc ", clmHdrID)

            cmdError = New OracleCommand(query, conError)
            daError.SelectCommand = cmdError
            daError.Fill(dsError)

            For Each row As DataRow In dsError.Tables(0).Rows
                l_error = New EDIClaimHistories
                l_error.EdiClmHdrID = row("edi_clm_hdr_id").ToString
                l_error.StatusDate = row("StatusDate").ToString
                l_error.Source = row("source").ToString
                l_error.DocType = row("doc_type").ToString
                l_error.Status = row("status").ToString
                l_error.ClaimStatus = row("ch_claim_status").ToString
                l_error.Message = row("message").ToString
                l_error.EDIClmBatID = row("EDIClmBatID").ToString
                l_error.PayerClmID = row("payer_claim_ctrl_no").ToString
                l_error.ClaimPatAcctNum = row("clm_pat_acct_num").ToString
                l_error.ErrorMsg = "SUCCESS"
                errorList.Add(l_error)
            Next

        Catch ex As Exception
            l_error = New EDIClaimHistories
            l_error.ErrorMsg = ex.Message.Replace("""", "'")
            errorList.Add(l_error)
        Finally
            dsError.Dispose()
            daError.Dispose()
            cmdError.Dispose()
            conError.Close()
        End Try

        Return errorList
    End Function

    Public Class EDIClaimHistories
        Private l_statusDate, l_source, l_docType, l_status, l_message, _errorMsg, l_Claimstatus, l_payerClmID, l_ediClmHdrID, l_ediClmBatID, l_clm_pat_acct_num As String

        Public Property StatusDate() As String
            Get
                Return Me.l_statusDate
            End Get
            Set(ByVal value As String)
                If (Me.l_statusDate <> value) Then
                    Me.l_statusDate = value
                End If
            End Set
        End Property

        Public Property Source() As String
            Get
                Return Me.l_source
            End Get
            Set(ByVal value As String)
                If (Me.l_source <> value) Then
                    Me.l_source = value
                End If
            End Set
        End Property

        Public Property DocType() As String
            Get
                Return Me.l_docType
            End Get
            Set(ByVal value As String)
                If (Me.l_docType <> value) Then
                    Me.l_docType = value
                End If
            End Set
        End Property

        Public Property Status() As String
            Get
                Return Me.l_status
            End Get
            Set(ByVal value As String)
                If (Me.l_status <> value) Then
                    Me.l_status = value
                End If
            End Set
        End Property

        Public Property Message() As String
            Get
                Return Me.l_message
            End Get
            Set(ByVal value As String)
                If (Me.l_message <> value) Then
                    Me.l_message = value
                End If
            End Set
        End Property

        Public Property ErrorMsg As String
            Get
                Return _errorMsg
            End Get
            Set(ByVal value As String)
                If Me._errorMsg <> value Then
                    Me._errorMsg = value
                End If
            End Set
        End Property

        Public Property ClaimStatus() As String
            Get
                Return Me.l_Claimstatus
            End Get
            Set(ByVal value As String)
                If (Me.l_Claimstatus <> value) Then
                    Me.l_Claimstatus = value
                End If
            End Set
        End Property

        Public Property PayerClmID() As String
            Get
                Return Me.l_payerClmID
            End Get
            Set(ByVal value As String)
                If (Me.l_payerClmID <> value) Then
                    Me.l_payerClmID = value
                End If
            End Set
        End Property

        Public Property EdiClmHdrID As String
            Get
                Return l_ediClmHdrID
            End Get
            Set(ByVal value As String)
                If Me.l_ediClmHdrID <> value Then
                    Me.l_ediClmHdrID = value
                End If
            End Set
        End Property

        Public Property ClaimPatAcctNum() As String
            Get
                Return Me.l_clm_pat_acct_num
            End Get
            Set(ByVal value As String)
                If (Me.l_clm_pat_acct_num <> value) Then
                    Me.l_clm_pat_acct_num = value
                End If
            End Set
        End Property
        Public Property EDIClmBatID As String
            Get
                Return l_ediClmBatID
            End Get
            Set(ByVal value As String)
                If Me.l_ediClmBatID <> value Then
                    Me.l_ediClmBatID = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getUtabNotesHistroy(ByVal amd_clm_hdr_id As String) As System.Collections.Generic.IList(Of UtabNotesHistory)
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daUtabNotes As New OracleDataAdapter
        Dim dsUtabNotes As New Data.DataSet
        Dim UtabNotesHistories As New System.Collections.Generic.List(Of UtabNotesHistory)
        Dim UtabNotesHistory As New UtabNotesHistory
        Dim l_connstr As New ConnString
        Dim l_sortExpressions As String = ""
        Dim Query As String
        Try
            con.Open()
            Query = String.Format(" SELECT " & _
                                        " notes_date " & _
                                        " , DECODE(notes_type, 'UTAB-REQ', 'REBILL-DENY', notes_type) NotesType " & _
                                        " , notes " & _
                                        " , username " & _
                                    " FROM " & _
                                        " vw_claim_notes_history " & _
                                    " WHERE " & _
                                        " amd_clm_hdr_id = {0} " & _
                                    " ORDER BY notes_date desc ", amd_clm_hdr_id)

            cmd = New OracleCommand(Query, con)
            daUtabNotes.SelectCommand = cmd
            daUtabNotes.Fill(dsUtabNotes)

            For Each drClaimBat As DataRow In dsUtabNotes.Tables(0).Rows
                UtabNotesHistory = New UtabNotesHistory
                UtabNotesHistory.NotesDate = Format(drClaimBat("notes_date"), "MM-dd-yyyy")
                UtabNotesHistory.NotesType = drClaimBat("NotesType").ToString
                UtabNotesHistory.Notes = drClaimBat("notes")
                UtabNotesHistory.UserName = drClaimBat("username").ToString
                UtabNotesHistory.ErrMsg = "SUCCESS"
                UtabNotesHistories.Add(UtabNotesHistory)
            Next
        Catch ex As Exception
            UtabNotesHistory = New UtabNotesHistory
            UtabNotesHistory.ErrMsg = ex.Message.ToString.Replace("""", "'")
            UtabNotesHistories.Add(UtabNotesHistory)
        Finally
            dsUtabNotes.Clear()
            dsUtabNotes.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return UtabNotesHistories

    End Function

    Public Class UtabNotesHistory
        Private _notesDate, _notesType, _notes, _userName, _ErrMsg As String

        Public Property NotesDate() As String
            Get
                Return Me._notesDate
            End Get
            Set(ByVal value As String)
                If Me._notesDate <> value Then
                    Me._notesDate = value
                End If
            End Set
        End Property

        Public Property NotesType() As String
            Get
                Return Me._notesType
            End Get
            Set(ByVal value As String)
                If Me._notesType <> value Then
                    Me._notesType = value
                End If
            End Set
        End Property

        Public Property Notes() As String
            Get
                Return Me._notes
            End Get
            Set(ByVal value As String)
                If Me._notes <> value Then
                    Me._notes = value
                End If
            End Set
        End Property

        Public Property UserName() As String
            Get
                Return Me._userName
            End Get
            Set(ByVal value As String)
                If Me._userName <> value Then
                    Me._userName = value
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
    Public Shared Function getClmDetailsHistory(ByVal amd_clm_hdr_id As String) As Generic.List(Of ClaimDetailsHistory)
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
                                  " pm_ar_queue_claims                  paqc " & _
                                  " JOIN pm_ar_queue_txns               paqt    ON  (paqc.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id )  " & _
                                  " JOIN pm_ar_categories               pac     ON  (pac.pm_ar_cat_id = paqt.pm_ar_cat_id) " & _
                                  " LEFT JOIN ar_responses              ar      ON  (ar.ar_resp_id = paqt.ar_resp_id)" & _
                                  " LEFT JOIN portal_users              pu      ON  (pu.port_user_id = paqt.port_user_id)" & _
                            " WHERE        " & _
                                  " paqc.amd_clm_hdr_id = " & amd_clm_hdr_id &
                            " ORDER BY paqc.pm_ar_queue_txn_id, paqc.resolved_on desc "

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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getReceiptDetails(ByVal amd_clm_hdr_id As String) As System.Collections.Generic.IList(Of EdiClaimRecDtls)
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daEdiClamRec As New OracleDataAdapter
        Dim dsEdiClamRec As New Data.DataSet
        Dim EdiClamRec As New System.Collections.Generic.List(Of EdiClaimRecDtls)
        Dim EdiClamRecDet As New EdiClaimRecDtls
        Dim l_connstr As New ConnString
        Dim l_sortExpressions As String = ""
        Dim Query As String
        '    Dim drCarrierUrl As Data.DataRow
        Try
            con.Open()
            Query = String.Format(" SELECT " & _
                         " pr.pm_rec_id " & _
                         " , pr.document_num " & _
                         " , pr.amount " & _
                         " , pr.era_flag " & _
                         " , ee.edi_era_id " & _
                         " , ( SELECT count(*) FROM attachments a WHERE a.pm_rec_id = pr.pm_rec_id)         att_cnt " & _
                         " , TO_CHAR(prb.pm_rec_bch_date, 'MM-DD-YYYY')    ReceiptDate" & _
                    " FROM " & _
                         " pm_receipts		        pr " & _
                         " JOIN pm_receipt_batches  prb         ON  (prb.pm_rec_bch_id = pr.pm_rec_bch_id) " & _
                         " LEFT JOIN edi_eras       ee          ON  (ee.pm_rec_id = pr.pm_rec_id)" & _
                    " WHERE " & _
                         " EXISTS ( " & _
                                    " SELECT " & _
                                                "  1 " & _
                                    " FROM " & _
                                                   " amd_claim_details		        acd " & _
                                                   " JOIN amd_receipt_claim_details	arcd	ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " & _
                                    " WHERE " & _
                                                   " acd.amd_clm_hdr_id = {0} " & _
                                                   " AND arcd.pm_rec_id = pr.pm_rec_id " & _
                                    " ) ", amd_clm_hdr_id)

            cmd = New OracleCommand(Query, con)
            daEdiClamRec.SelectCommand = cmd
            daEdiClamRec.Fill(dsEdiClamRec)

            For Each drClaimBat As DataRow In dsEdiClamRec.Tables(0).Rows
                EdiClamRecDet = New EdiClaimRecDtls
                EdiClamRecDet.pm_rec_id = drClaimBat("pm_rec_id").ToString
                EdiClamRecDet.document_num = drClaimBat("document_num").ToString
                EdiClamRecDet.amount = String.Format("{0:n2}", drClaimBat("amount"))
                EdiClamRecDet.era_flag = drClaimBat("era_flag").ToString
                EdiClamRecDet.att_cnt = drClaimBat("att_cnt").ToString
                EdiClamRecDet.edi_era_id = drClaimBat("edi_era_id").ToString
                EdiClamRecDet.ReceiptDate = drClaimBat("ReceiptDate").ToString
                EdiClamRecDet.ErrMsg = "SUCCESS"
                EdiClamRec.Add(EdiClamRecDet)
            Next
        Catch ex As Exception
            EdiClamRecDet = New EdiClaimRecDtls
            EdiClamRecDet.ErrMsg = ex.Message.ToString.Replace("""", "'")
            EdiClamRec.Add(EdiClamRecDet)
        Finally
            dsEdiClamRec.Clear()
            dsEdiClamRec.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return EdiClamRec

    End Function

    Public Class EdiClaimRecDtls
        Private _pm_rec_id, _document_num, _amount, _era_flag, _att_cnt, _edi_era_id, _ReceiptDate, _ErrMsg As String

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

        Public Property pm_rec_id() As String
            Get
                Return Me._pm_rec_id
            End Get
            Set(ByVal value As String)
                If Me._pm_rec_id <> value Then
                    Me._pm_rec_id = value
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

        Public Property amount() As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property

        Public Property era_flag() As String
            Get
                Return Me._era_flag
            End Get
            Set(ByVal value As String)
                If Me._era_flag <> value Then
                    Me._era_flag = value
                End If
            End Set
        End Property

        Public Property att_cnt() As String
            Get
                Return Me._att_cnt
            End Get
            Set(ByVal value As String)
                If Me._att_cnt <> value Then
                    Me._att_cnt = value
                End If
            End Set
        End Property

        Public Property edi_era_id() As String
            Get
                Return Me._edi_era_id
            End Get
            Set(ByVal value As String)
                If Me._edi_era_id <> value Then
                    Me._edi_era_id = value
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

    Protected Sub rgEdiClaimHistories_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEdiClaimHistories.ItemCommand
        If e.CommandName = "Preview" Then
            Dim report As New wsBackStage
            Dim ReportsWSObj As New ReportsWS.wsTelerikReport
            Dim OutFileName As String = ""
            Dim clmDetails As String() = TryCast(TryCast(e.CommandSource, ImageButton).NamingContainer.FindControl("hfEdiClmBatHdrID"), HiddenField).Value.Split("-")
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

    Protected Sub btnViewAtt_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnViewAtt.Click
        If hfERAFlagRecIdEraId.Value.Split("|")(0) = "N" Then
            Dim pm_rec_id As Integer = hfERAFlagRecIdEraId.Value.Split("|")(1)

            Dim att_id As Integer
            Try
                con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

                con.Open()
                cmd = New OracleCommand("SELECT att.att_id FROM attachments att WHERE att.pm_rec_id = " & pm_rec_id, con)
                att_id = cmd.ExecuteScalar().ToString
                cmd.Dispose()
                con.Close()

            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            ViewAttachments(att_id)
        Else
            If hfERAFlagRecIdEraId.Value.Split("|")(2) <> "null" Then
                ViewERA(hfERAFlagRecIdEraId.Value.Split("|")(2))
            End If

        End If
    End Sub

    Public Sub ViewAttachments(ByVal att_id As String)
        Dim _FileName As String
        Dim Report_file_name As New OracleParameter
        Dim strFilePath = Session("blob_dir")
        Try
            con = New OracleConnection(l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db")))
            con.Open()
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = att_id
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)
            cmd.ExecuteNonQuery()
            Report_file_name.Value = Report_file_name.Value.ToString().Trim()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            _FileName = Server.MapPath("EmptyFile.txt")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        If File.Exists(strFilePath & Report_file_name.Value) Then
            _FileName = Report_file_name.Value
        Else
            _FileName = Server.MapPath("EmptyFile.txt")
        End If

        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & _FileName)
        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(_FileName, 4)) = ".PDF" Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(strFilePath & Report_file_name.Value) Then
            Response.TransmitFile(strFilePath & Report_file_name.Value)
        End If
        Response.End()
    End Sub
    Private Sub ViewERA(ByVal EDIERAID As String)
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        Dim paramlist = "+P_EDI_ERA_ID=" + EDIERAID
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "Report_ERA", paramlist, "PDF")
        If OutFileName.Split("|")(0) = "ERROR" Then
            RadAjaxManager.GetCurrent(Me.Page).Alert(OutFileName.Split("|")(1).ToString)
        Else
            GetFile.ShowBlobDirFile(OutFileName.Split("|")(1).ToString)
        End If
    End Sub
    Protected Sub imgbtnExportToExcelButton_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)

        Dim datecaption As String
        If rdpFrmDate.DateInput.Text <> "" And rdpToDate.DateInput.Text <> "" Then
            datecaption = "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> From Date : </b> " + Format(rdpFrmDate.SelectedDate, "MM-dd-yyyy") + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> To Date : </b> " + Format(rdpToDate.SelectedDate, "MM-dd-yyyy")
            caption = "<div align='center' style='font-size: 12pt'><b>" + "PATIENT BILLING HISTORY " + "</b></div> <div align='center' style='font-size: 10pt'><b>" + rtbName.Text + "</b> </div><b> </b></div>" & _
                      "<div align='left' style='font-size: 9pt'><b> Student : </b> " + rcbSearchStudents.Text + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> Provider : </b>  " + rcbProvider.Text + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> Claim Source : </b>   " + rcbClmSource.Text + datecaption + "</div>"
        Else
            caption = "<div align='center' style='font-size: 12pt'><b>" + "PATIENT BILLING HISTORY " + "</b></div> <div align='center' style='font-size: 10pt'><b>" + rtbName.Text + "</b> </div><b>  </b></div>" & _
                      "<div align='left' style='font-size: 9pt'><b> Student : </b> " + rcbSearchStudents.Text + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> Provider : </b>  " + rcbProvider.Text + "&nbsp;&nbsp; &nbsp;&nbsp;&nbsp; &nbsp; <b> Claim Source : </b>   " + rcbClmSource.Text + "</div>"
        End If

        Dim dtExcelBill As New Data.DataTable

        Dim tw As New System.IO.StringWriter()
        Dim hw As New System.Web.UI.HtmlTextWriter(tw)
        Dim style As String = "<style>.text {mso-number-format:\@; } .td {mso-number-format:\#\,\#\#0\.00;} </style>"

        Try
            con.Open()
            Dim BillHisquery As String = " SELECT " & _
                                                      " ach.amd_clm_hdr_id                                      ""Claim#"" " & _
                                                      " , ach.clm_payer_ctrl_num      ""Payer Ctrl#"" " & _
                                                      " , acd.entered_prc_code                                  ""CPT""  " & _
                                                      " , TO_CHAR(ach.dos, 'MM-DD-YYYY')                        ""DOS""  " & _
                                                      " , acd.units*acd.amount_charged                         ""Charged"" " & _
                                                      " , ( SELECT NVL(SUM(arcd.amount), 0) FROM amd_receipt_claim_details arcd WHERE arcd.amd_clm_det_id = acd.amd_clm_det_id AND arcd.allocation_type IN ('PAYMENT', 'WRITEOFF') )  ""Applied"" " & _
                                                      " , pm_inv_pkg.get_clm_det_open_amt(acd.amd_clm_det_id)   ""Balance"" " & _
                                                      " , DECODE(acd.bill_method, 'I', 'INSURANCE', 'E', 'EXCLUDE', 'W', 'WRITEOFF', 'P', 'PATIENT')  ""Bill Method"" " & _
                                                      " , pm_pkg.get_resource_name(ach.orig_pm_res_id)          ""Provider"" " & _
                                                      " , hc.hc_name                                            ""Health Center""  " & _
                                                      " , ach.claim_source                                      ""Claim Source"" " & _
                                                      " , ach.status                                            ""Status""  " & _
                                                      " , TO_CHAR(ach.edi_first_sent_date, 'MM-DD-YYYY')        ""First Submit Date""  " & _
                                                      " , TO_CHAR(ach.edi_last_sent_date, 'MM-DD-YYYY')         ""Last Submit Date""  " & _
                                                      " , arcd.allocation_code                                  ""Allocation Code"" " & _
                                                      " , TO_CHAR(arcd.allocation_date, 'MM-DD-YYYY')           ""Allocation Date"" " & _
                                                      " , arcd.amd_rec_clm_det_id                               ""Allocation #"" " & _
                                                      " , arcd.orig_amd_rec_clm_det_id                          ""Origin Alloc #"" " & _
                                                      " , NVL(( SELECT pr.document_num FROM pm_receipts pr WHERE pr.pm_rec_id = arcd.pm_rec_id ), arcd.check_number)  ""Check #"" " & _
                                                      " , TO_CHAR(prb.pm_rec_bch_date, 'MM-DD-YYYY')          ""Check date"" " & _
                                                      " , TO_CHAR(arcd.amount, '999,999,990.00' )             ""Applied Amt"" " & _
                                                      " , arcd.allocation_type                                  ""Allocation Type"" " & _
                                                      " , arcd.txn_type                                         ""Transaction Type"" " & _
                                                      " , arcd.created_by                                        ""User"" " & _
                                                      " , arcd.memo                                             ""Memo"" " & _
                                         " FROM  " & _
                                                      " amd_claim_hdrs ach " & _
                                                      " JOIN health_centers hc ON (hc.hc_id=ach.hc_id) " & _
                                                      " JOIN amd_claim_details acd ON (acd.amd_clm_hdr_id=ach.amd_clm_hdr_id) " & _
                                                      " JOIN pm_visit_proc_codes pvpc ON (pvpc.pm_visit_proc_id = acd.pm_visit_proc_id) " & _
                                                      " LEFT JOIN amd_receipt_claim_details arcd ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id AND arcd.allocation_type IN ('PAYMENT', 'WRITEOFF'))  " & _
                                                      " LEFT JOIN pm_receipts                pr  ON ( arcd.pm_rec_id = pr.pm_rec_id) " & _
                                                      " LEFT JOIN pm_receipt_batches         prb ON ( prb.pm_rec_bch_id = pr.pm_rec_bch_id) " & _
                                         " WHERE " & _
                                                      " ach.stu_id = " & hfStuID.Value & _
                                         " ORDER BY " & _
                                                      " ach.dos desc, DECODE(acd.bill_method, 'I', '1', acd.bill_method), arcd.allocation_date desc, arcd.allocation_code "
            cmdBill = New OracleCommand(BillHisquery, con)
            dtExcelBill.Load(cmdBill.ExecuteReader, Data.LoadOption.OverwriteChanges)

            Dim dgExcelGrid As New DataGrid()
            AddHandler dgExcelGrid.ItemDataBound, AddressOf dgExcelGrid_ItemDataBound
            dgExcelGrid.DataSource = dtExcelBill

            '   Get the HTML for the control.
            dgExcelGrid.HeaderStyle.Font.Bold = True
            dgExcelGrid.BackColor = Drawing.Color.White
            dgExcelGrid.Font.Size = 10

            'dgExcelGrid.ItemStyle.CssClass = "td"
            dgExcelGrid.Caption = "<div align='center' style='font-size: 10pt'></div>" + caption + " <div align ='right' style='font-size: 8pt'><b align='right'> Report Date : </b>" + Date.Today.ToString("MM-dd-yyyy") + "</div>"
            dgExcelGrid.HeaderStyle.HorizontalAlign = HorizontalAlign.Center

            dgExcelGrid.DataBind()

            dgExcelGrid.RenderControl(hw)


            '   Write the HTML back to the browser.
            Response.AddHeader("content-disposition", "attachment; filename=Billing_History_Report.xls")
            Response.ContentType = "application/excel"
            Me.EnableViewState = False
            Response.Write(style.ToString)
            Response.Write(tw.ToString())
            Response.End()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
        Finally
            cmdBill.Dispose()
            con.Close()
            dtExcelBill.Dispose()
        End Try

    End Sub

End Class