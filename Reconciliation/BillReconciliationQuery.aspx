<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BillReconciliationQuery.aspx.vb"
    Inherits="Reconciliation_BillReconciliationQueryNew" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmBillReconQuery" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmBillReconQuery" runat="server" EnablePageMethods="true"
            AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpBillReconQuery" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbBillReconQuery" runat="server">
            <script type="text/javascript" language="javascript">
                var BilRecHdrID = "";

                // Redirect to WelcomeScreen.aspx
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function pageLoad() {

                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                    // ---- Bill Reconciliation Hdrs Part Begin ----
                    var rgBillReconHdrs = $find("<%= rgBillReconHdrs.ClientID %>");
                    var filterRow = $telerik.$(rgBillReconHdrs.get_element()).find(".rgFilterRow");
                    var GroupNum = $telerik.findElement(filterRow[0], "grp_num");
                    var PtyNum = $telerik.findElement(filterRow[0], "pty_num");
                    var Status = $telerik.findElement(filterRow[0], "status");
                    var AuditFlag = $telerik.findElement(filterRow[0], "rcbAuditFlag");
                    var EcsBillDate = $telerik.findElement(filterRow[0], "ecs_bill_date");
                    var CarrierBillDate = $telerik.findElement(filterRow[0], "carrier_bill_date");
                    var CarrierBillAmt = $telerik.findElement(filterRow[0], "carrier_billed_amt");
                    var CarrierRefNum = $telerik.findElement(filterRow[0], "carrier_ref_number");
                    var EcsPaidDate = $telerik.findElement(filterRow[0], "ecs_paid_date");
                    var Name = $telerik.findElement(filterRow[0], "name");

                    if (GroupNum.value == "" && PtyNum.value == "" && Status.value == "" && AuditFlag.value == "All" && EcsBillDate.value == "" && CarrierBillDate.value == "" && CarrierBillAmt.value == "" && CarrierRefNum.value == "" && EcsPaidDate.value == "" && Name.value == "") {
                        BindReconHdrsEmptyGrid();
                        var rtsBillReconQuery = $find("<%= rtsBillReconQuery.ClientID %>");
                        if (rtsBillReconQuery != null) {
                            if (rtsBillReconQuery.get_selectedTab().get_value() == "DETAILS") {
                                BindDetailsEmptyGrid();
                                if ($telerik.findElement($find("<%= rgDetails.ClientID %>").get_element(), "lnkDetailsShowFilter").innerHTML == "Hide Filter")
                                    $telerik.findElement($find("<%= rgDetails.ClientID %>").get_element(), "lnkDetailsShowFilter").click();
                            }
                            if (rtsBillReconQuery.get_selectedTab().get_value() == "PAYMENT") {
                                BindPaymentsEmptyGrid();
                            }
                            if (rtsBillReconQuery.get_selectedTab().get_value() == "ACTIONS") {
                                BindActionsEmptyGrid();
                            }
                            if (rtsBillReconQuery.get_selectedTab().get_value() == "HISTORY") {
                                BindHistoryEmptyGrid();
                            }
                        }
                    }
                    // ---- Bill Reconciliation Hdrs Part End ----
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charCode || evt.keyCode;
                            if (keyCode === 8) {
                                if (evt.preventDefault) {
                                    evt.preventDefault();
                                } else {
                                    evt.returnValue = false;
                                }
                            }
                        }
                    }
                }

                function radGrid_OnGridCreated(sender, args) {
                    var browserWinHeight;

                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }
                    browserWinHeight = (browserWinHeight - 370);

                    var scrollArea = sender.GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.56;

                    if (provdecidedHt < 50)
                        provdecidedHt = 50;

                    if (scrollArea != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }
                    }
                }

                function getFilterQuery(fieldName, FieldValue, filterFunction) {
                    var FilterExpressionVal = "";
                    var strExpression;
                    switch (filterFunction) {
                        case "NoFilter":
                            FilterExpressionVal = "1 = 1";
                            break;
                        case "Contains":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '%{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "DoesNotContain":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} NOT LIKE '%{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "StartsWith":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "EndsWith":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '%{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "EqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "NotEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "GreaterThan":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} > '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "LessThan":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} < '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "GreaterThanOrEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} >= '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "LessThanOrEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <= '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "Between":
                            if (FieldValue != "") {
                                strExpression = FieldValue.split(" ")
                                FilterExpressionVal = String.format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression[0], strExpression[1]);
                                break;
                            }
                        case "NotBetween":
                            if (FieldValue != "") {
                                strExpression = FieldValue.split(" ")
                                FilterExpressionVal = String.format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression[0], strExpression[1]);
                                break;
                            }
                        case "IsEmpty":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "NotIsEmpty":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "IsNull":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} IS NULL ", fieldName);
                                break;
                            }
                        case "NotIsNull":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" NOT {0} IS NULL ", fieldName);
                                break;
                            }
                    }
                    return FilterExpressionVal;
                }

                function getFilterExpression(sender) {
                    var FilterExpressionQuery = "";
                    var l_filterExpression = "";

                    var rgBillReconHdrs = $find("<%= rgBillReconHdrs.ClientID %>");
                    var filterRow = $telerik.$(rgBillReconHdrs.get_element()).find(".rgFilterRow");
                    var GroupNum = $telerik.findElement(filterRow[0], "grp_num");
                    var PtyNum = $telerik.findElement(filterRow[0], "pty_num");
                    var Status = $telerik.findElement(filterRow[0], "status");
                    var rcbAuditFlag = $telerik.findElement(filterRow[0], "rcbAuditFlag");
                    var EcsBillDate = $telerik.findElement(filterRow[0], "ecs_bill_date");
                    var CarrierBillDate = $telerik.findElement(filterRow[0], "carrier_bill_date");
                    var CarrierBillAmt = $telerik.findElement(filterRow[0], "carrier_billed_amt");
                    var CarrierRefNum = $telerik.findElement(filterRow[0], "carrier_ref_number");
                    var EcsPaidDate = $telerik.findElement(filterRow[0], "ecs_paid_date");
                    var Name = $telerik.findElement(filterRow[0], "name");

                    if (GroupNum.value != "") {
                        FilterExpressionQuery = getFilterQuery("grp_num", GroupNum.value, sender.get_masterTableView().getColumnByUniqueName("grp_num").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (PtyNum.value != "") {
                        FilterExpressionQuery = getFilterQuery("pty_num", PtyNum.value, sender.get_masterTableView().getColumnByUniqueName("pty_num").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (Status.value != "") {
                        FilterExpressionQuery = getFilterQuery("status", Status.value, sender.get_masterTableView().getColumnByUniqueName("status").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (rcbAuditFlag.value != "All") {
                        var AuditFlag = "";
                        if (rcbAuditFlag.value == "Yes") {
                            AuditFlag = "Y";
                        }
                        else {
                            AuditFlag = "N";
                        }
                        l_filterExpression = l_filterExpression + " AND audit_flag = '" + AuditFlag + "'";
                    }

                    if (EcsBillDate.value != "") {
                        if (EcsBillDate.value.indexOf("%") >= 0) {
                            FilterExpressionQuery = " TO_CHAR(ecs_bill_date,'MM-DD-YYYY') LIKE '" + EcsBillDate.value + "'";
                        }
                        else {
                            FilterExpressionQuery = getFilterQuery("ecs_bill_date", new Date(EcsBillDate.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("ecs_bill_date").get_filterFunction());
                        }
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (CarrierBillDate.value != "") {
                        if (CarrierBillDate.value.indexOf("%") >= 0) {
                            FilterExpressionQuery = " TO_CHAR(carrier_bill_date,'MM-DD-YYYY') LIKE '" + CarrierBillDate.value + "'";
                        }
                        else {
                            FilterExpressionQuery = getFilterQuery("carrier_bill_date", new Date(CarrierBillDate.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("carrier_bill_date").get_filterFunction());
                        }
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (CarrierBillAmt.value != "") {
                        FilterExpressionQuery = getFilterQuery("carrier_billed_amt", CarrierBillAmt.value, sender.get_masterTableView().getColumnByUniqueName("carrier_billed_amt").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (CarrierRefNum.value != "") {
                        FilterExpressionQuery = getFilterQuery("carrier_ref_number", CarrierRefNum.value, sender.get_masterTableView().getColumnByUniqueName("carrier_ref_number").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (EcsPaidDate.value != "") {
                        if (EcsPaidDate.value.indexOf("%") >= 0) {
                            FilterExpressionQuery = " TO_CHAR(ecs_paid_date,'MM-DD-YYYY') LIKE '" + EcsPaidDate.value + "'";
                        }
                        else {
                            FilterExpressionQuery = getFilterQuery("ecs_paid_date", new Date(EcsPaidDate.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("ecs_paid_date").get_filterFunction());
                        }
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (Name.value != "") {
                        FilterExpressionQuery = getFilterQuery("name", Name.value, sender.get_masterTableView().getColumnByUniqueName("name").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    return l_filterExpression;
                }

                function rbGetRecord_OnClientClicking(sender, args) {
                    var rgBillReconHdrs = $find("<%= rgBillReconHdrs.ClientID %>");
                    var filterRow = $telerik.$(rgBillReconHdrs.get_element()).find(".rgFilterRow");
                    var GroupNum = $telerik.findElement(filterRow[0], "grp_num");
                    var PtyNum = $telerik.findElement(filterRow[0], "pty_num");
                    var Status = $telerik.findElement(filterRow[0], "status");
                    var AuditFlag = $telerik.findElement(filterRow[0], "rcbAuditFlag");
                    var EcsBillDate = $telerik.findElement(filterRow[0], "ecs_bill_date");
                    var CarrierBillDate = $telerik.findElement(filterRow[0], "carrier_bill_date");
                    var CarrierBillAmt = $telerik.findElement(filterRow[0], "carrier_billed_amt");
                    var CarrierRefNum = $telerik.findElement(filterRow[0], "carrier_ref_number");
                    var EcsPaidDate = $telerik.findElement(filterRow[0], "ecs_paid_date");
                    var Name = $telerik.findElement(filterRow[0], "name");

                    if (GroupNum.value == "" && PtyNum.value == "" && Status.value == "" && AuditFlag.value == "All" && EcsBillDate.value == "" && CarrierBillDate.value == "" && CarrierBillAmt.value == "" && CarrierRefNum.value == "" && EcsPaidDate.value == "" && Name.value == "") {
                        alert("Please enter some criteria.")
                        args.set_cancel(true);
                    }
                    else {
                        if (EcsBillDate.value.indexOf("%") < 0 && EcsBillDate.value.indexOf("-") < 0) {
                            if (EcsBillDate.value.length >= 6) {
                                EcsBillDate.value = EcsBillDate.value.substring(0, 2) + "-" + EcsBillDate.value.substring(2, 4) + "-" + EcsBillDate.value.substring(4);
                            }
                        }
                        if (CarrierBillDate.value.indexOf("%") < 0 && CarrierBillDate.value.indexOf("-") < 0) {
                            if (CarrierBillDate.value.length >= 6) {
                                CarrierBillDate.value = CarrierBillDate.value.substring(0, 2) + "-" + CarrierBillDate.value.substring(2, 4) + "-" + CarrierBillDate.value.substring(4);
                            }
                        }
                        if (EcsPaidDate.value.indexOf("%") < 0 && EcsPaidDate.value.indexOf("-") < 0) {
                            if (EcsPaidDate.value.length >= 6) {
                                EcsPaidDate.value = EcsPaidDate.value.substring(0, 2) + "-" + EcsPaidDate.value.substring(2, 4) + "-" + EcsPaidDate.value.substring(4);
                            }
                        }
                        BindReconHdrsGrid();
                    }
                }

                function rbClear_OnClientClicking(sender, args) {
                    var rgBillReconHdrs = $find("<%= rgBillReconHdrs.ClientID %>");
                    var filterRow = $telerik.$(rgBillReconHdrs.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "grp_num").value = "";
                    $telerik.findElement(filterRow[0], "pty_num").value = "";
                    $telerik.findElement(filterRow[0], "status").value = "";
                    $telerik.findElement(filterRow[0], "rcbAuditFlag").value = "";
                    $telerik.findControl(document, "rcbAuditFlag").set_text("All");
                    $telerik.findElement(filterRow[0], "ecs_bill_date").value = "";
                    $telerik.findElement(filterRow[0], "carrier_bill_date").value = "";
                    $telerik.findElement(filterRow[0], "carrier_billed_amt").value = "";
                    $telerik.findElement(filterRow[0], "carrier_ref_number").value = "";
                    $telerik.findElement(filterRow[0], "ecs_paid_date").value = "";
                    $telerik.findElement(filterRow[0], "name").value = "";
                    BilRecHdrID = "";
                    BindReconHdrsEmptyGrid();
                    var rtsBillReconQuery = $find("<%= rtsBillReconQuery.ClientID %>");
                    if (rtsBillReconQuery != null) {
                        if (rtsBillReconQuery.get_selectedTab().get_value() == "DETAILS") {
                            $telerik.findElement(document, "lblFooterEcsBillAmt").innerHTML = "";
                            $telerik.findElement(document, "lblFooterEcsReceivedAmt").innerHTML = "";
                            $telerik.findElement(document, "lblFooterCarrierPayAmt").innerHTML = "";
                            BindDetailsEmptyGrid();
                        }
                        else if (rtsBillReconQuery.get_selectedTab().get_value() == "PAYMENT") {
                            BindPaymentsEmptyGrid();
                        }
                        else if (rtsBillReconQuery.get_selectedTab().get_value() == "ACTIONS") {
                            BindActionsEmptyGrid();
                        }
                        else if (rtsBillReconQuery.get_selectedTab().get_value() == "HISTORY") {
                            BindHistoryEmptyGrid();
                        }
                    }
                }

                function rtsBillReconQuery_OnClientTabSelected(sender, args) {
                    if (sender.get_selectedTab().get_value() == "DETAILS") {
                        if ($find("<%= rgBillReconHdrs.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                            BindDetailsGrid();
                        }
                        else {
                            $telerik.findElement(document, "lblFooterEcsBillAmt").innerHTML = "";
                            $telerik.findElement(document, "lblFooterEcsReceivedAmt").innerHTML = "";
                            $telerik.findElement(document, "lblFooterCarrierPayAmt").innerHTML = "";
                            BindDetailsEmptyGrid();
                        }
                    }
                    else if (sender.get_selectedTab().get_value() == "PAYMENT") {
                        if ($find("<%= rgBillReconHdrs.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                            BindPaymentGrid();
                        }
                        else {
                            BindPaymentsEmptyGrid();
                        }
                        if ($telerik.findElement($find("<%= rgPayment.ClientID %>").get_element(), "lnkPaymentShowFilter").innerHTML == "Hide Filter")
                            $telerik.findElement($find("<%= rgPayment.ClientID %>").get_element(), "lnkPaymentShowFilter").click();
                    }
                    else if (sender.get_selectedTab().get_value() == "ACTIONS") {
                        if ($find("<%= rgBillReconHdrs.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                            BindActionsGrid();
                        }
                        else {
                            BindActionsEmptyGrid();
                        }
                        if ($telerik.findElement($find("<%= rgActions.ClientID %>").get_element(), "lnkActionsShowFilter").innerHTML == "Hide Filter")
                            $telerik.findElement($find("<%= rgActions.ClientID %>").get_element(), "lnkActionsShowFilter").click();
                    }
                    else if (sender.get_selectedTab().get_value() == "HISTORY") {
                        if ($find("<%= rgBillReconHdrs.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                            BindHistoryGrid();
                        }
                        else {
                            BindHistoryEmptyGrid();
                        }
                        if ($telerik.findElement($find("<%= rgHistory.ClientID %>").get_element(), "lnkHisShowFilter").innerHTML == "Hide Filter")
                            $telerik.findElement($find("<%= rgHistory.ClientID %>").get_element(), "lnkHisShowFilter").click();
                    }
                }

                // ---- Bill Reconciliation Hdrs Part Begin ----
                function BindReconHdrsEmptyGrid() {
                    var rgBillReconHdrs = $find("<%= rgBillReconHdrs.ClientID %>").get_masterTableView();
                    rgBillReconHdrs.clearSelectedItems();
                    rgBillReconHdrs.set_virtualItemCount(0);
                    rgBillReconHdrs.set_dataSource(new Array());
                    rgBillReconHdrs.dataBind();
                    radGrid_OnGridCreated($find("<%= rgBillReconHdrs.ClientID %>"), '');
                }

                function BindReconHdrsGrid() {
                    $find("<%= ralpBillReconQuery.ClientID %>").show("<%= tblBillReconHdrs.ClientID %>");
                    BilRecHdrID = "";
                    var rgBillReconHdrs = $find("<%= rgBillReconHdrs.ClientID %>");
                    rgBillReconHdrs.get_masterTableView().clearSelectedItems();
                    var filterExpressionsAsSQL = getFilterExpression(rgBillReconHdrs);

                    PageMethods.BindReconciliationHdrs(rgBillReconHdrs.get_masterTableView().get_currentPageIndex(), rgBillReconHdrs.get_masterTableView().get_pageSize(), filterExpressionsAsSQL, rgBillReconHdrs.get_masterTableView().get_sortExpressions().toString(), GetBindReconciliationHdrsSuccess, GetBindReconciliationHdrsFailure);
                }

                function GetBindReconciliationHdrsSuccess(result) {
                    var rgBillReconHdrs = $find("<%= rgBillReconHdrs.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgBillReconHdrs.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgBillReconHdrs.get_masterTableView().set_dataSource(result);
                            rgBillReconHdrs.get_masterTableView().dataBind();
                            radGrid_OnGridCreated(rgBillReconHdrs, '');
                            rgBillReconHdrs.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindReconHdrsEmptyGrid();
                        var rtsBillReconQuery = $find("<%= rtsBillReconQuery.ClientID %>");
                        if (rtsBillReconQuery != null) {
                            if (rtsBillReconQuery.get_selectedTab().get_value() == "DETAILS") {
                                $telerik.findElement(document, "lblFooterEcsBillAmt").innerHTML = "";
                                $telerik.findElement(document, "lblFooterEcsReceivedAmt").innerHTML = "";
                                $telerik.findElement(document, "lblFooterCarrierPayAmt").innerHTML = "";
                                BindDetailsEmptyGrid();
                            }
                            else if (rtsBillReconQuery.get_selectedTab().get_value() == "PAYMENT") {
                                BindPaymentsEmptyGrid();
                            }
                            else if (rtsBillReconQuery.get_selectedTab().get_value() == "ACTIONS") {
                                BindActionsEmptyGrid();
                            }
                            else if (rtsBillReconQuery.get_selectedTab().get_value() == "HISTORY") {
                                BindHistoryEmptyGrid();
                            }
                        }
                    }
                    $find("<%= ralpBillReconQuery.ClientID %>").hide("<%= tblBillReconHdrs.ClientID %>");
                }

                function GetBindReconciliationHdrsFailure(result) {
                    $find("<%= ralpBillReconQuery.ClientID %>").hide("<%= tblBillReconHdrs.ClientID %>");
                    alert(result.get_message());
                }

                function gridKeyDown(evt) {
                    var rgBillReconHdrs = $find("<%= rgBillReconHdrs.ClientID %>");
                    var filterRow = $telerik.$(rgBillReconHdrs.get_element()).find(".rgFilterRow");
                    var EcsBillDate = $telerik.findElement(filterRow[0], "ecs_bill_date");
                    var CarrierBillDate = $telerik.findElement(filterRow[0], "carrier_bill_date");
                    var EcsPaidDate = $telerik.findElement(filterRow[0], "ecs_paid_date");

                    if (document.activeElement.id == EcsBillDate.id) {
                        if (EcsBillDate.value.indexOf("%") < 0 && EcsBillDate.value.indexOf("-") < 0) {
                            if (EcsBillDate.value.length >= 6) {
                                EcsBillDate.value = EcsBillDate.value.substring(0, 2) + "-" + EcsBillDate.value.substring(2, 4) + "-" + EcsBillDate.value.substring(4);
                            }
                        }
                    }
                    else if (document.activeElement.id == CarrierBillDate.id) {
                        if (CarrierBillDate.value.indexOf("%") < 0 && CarrierBillDate.value.indexOf("-") < 0) {
                            if (CarrierBillDate.value.length >= 6) {
                                CarrierBillDate.value = CarrierBillDate.value.substring(0, 2) + "-" + CarrierBillDate.value.substring(2, 4) + "-" + CarrierBillDate.value.substring(4);
                            }
                        }
                    }
                    else if (document.activeElement.id == EcsPaidDate.id) {
                        if (EcsPaidDate.value.indexOf("%") < 0 && EcsPaidDate.value.indexOf("-") < 0) {
                            if (EcsPaidDate.value.length >= 6) {
                                EcsPaidDate.value = EcsPaidDate.value.substring(0, 2) + "-" + EcsPaidDate.value.substring(2, 4) + "-" + EcsPaidDate.value.substring(4);
                            }
                        }
                    }

                    if (evt.keyCode == 119) {
                        setTimeout(function () {
                            rbGetRecord.click();
                        }, 100)
                    }
                }

                function rgBillReconHdrs_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        var rgBillReconHdrs = $find("<%= rgBillReconHdrs.ClientID %>");
                        var filterRow = $telerik.$(rgBillReconHdrs.get_element()).find(".rgFilterRow");
                        var GroupNum = $telerik.findElement(filterRow[0], "grp_num");
                        var PtyNum = $telerik.findElement(filterRow[0], "pty_num");
                        var Status = $telerik.findElement(filterRow[0], "status");
                        var AuditFlag = $telerik.findElement(filterRow[0], "rcbAuditFlag");
                        var EcsBillDate = $telerik.findElement(filterRow[0], "ecs_bill_date");
                        var CarrierBillDate = $telerik.findElement(filterRow[0], "carrier_bill_date");
                        var CarrierBillAmt = $telerik.findElement(filterRow[0], "carrier_billed_amt");
                        var CarrierRefNum = $telerik.findElement(filterRow[0], "carrier_ref_number");
                        var EcsPaidDate = $telerik.findElement(filterRow[0], "ecs_paid_date");
                        var Name = $telerik.findElement(filterRow[0], "name");

                        if (GroupNum.value == "" && PtyNum.value == "" && Status.value == "" && AuditFlag.value == "All" && EcsBillDate.value == "" && CarrierBillDate.value == "" && CarrierBillAmt.value == "" && CarrierRefNum.value == "" && EcsPaidDate.value == "" && Name.value == "") {
                            args.set_cancel(true);
                        }
                        else {
                            if (EcsBillDate.value.indexOf("%") < 0 && EcsBillDate.value.indexOf("-") < 0) {
                                if (EcsBillDate.value.length >= 6) {
                                    EcsBillDate.value = EcsBillDate.value.substring(0, 2) + "-" + EcsBillDate.value.substring(2, 4) + "-" + EcsBillDate.value.substring(4);
                                }
                            }
                            if (CarrierBillDate.value.indexOf("%") < 0 && CarrierBillDate.value.indexOf("-") < 0) {
                                if (CarrierBillDate.value.length >= 6) {
                                    CarrierBillDate.value = CarrierBillDate.value.substring(0, 2) + "-" + CarrierBillDate.value.substring(2, 4) + "-" + CarrierBillDate.value.substring(4);
                                }
                            }
                            if (EcsPaidDate.value.indexOf("%") < 0 && EcsPaidDate.value.indexOf("-") < 0) {
                                if (EcsPaidDate.value.length >= 6) {
                                    EcsPaidDate.value = EcsPaidDate.value.substring(0, 2) + "-" + EcsPaidDate.value.substring(2, 4) + "-" + EcsPaidDate.value.substring(4);
                                }
                            }
                            BindReconHdrsGrid();
                        }
                    }
                }

                function rgBillReconHdrs_OnRowDataBound(sender, args) {
                    var cbAuditFlag = args.get_item().findElement("cbAuditFlag");
                    var rtbCarrierRefNum = args.get_item().findElement("rtbCarrierRefNum");

                    if (args.get_dataItem()["carrier_ref_number"] != null) {
                        rtbCarrierRefNum.value = args.get_dataItem()["carrier_ref_number"];
                    }
                    else {
                        rtbCarrierRefNum.value = "";
                    }

                    if (cbAuditFlag != null) {
                        if (args.get_dataItem()["audit_flag"] == "N")
                            cbAuditFlag.checked = false;
                        else
                            cbAuditFlag.checked = true;
                    }

                    if (BilRecHdrID == "") {
                        BilRecHdrID = args.get_dataItem()["bil_rec_hdr_id"];
                    }
                    else {
                        BilRecHdrID = BilRecHdrID + "," + args.get_dataItem()["bil_rec_hdr_id"];
                    }
                }
                // ---- Post Query ----
                function rgBillReconHdrs_OnDataBound(sender, args) {
                    if (BilRecHdrID != "") {
                        PageMethods.UpdRecAmtDetails(BilRecHdrID, UpdRecAmtDetailsSuccess, UpdRecAmtDetailsFailure);

                        function UpdRecAmtDetailsSuccess(result) {
                            if (result.split("|")[0] != "SUCCESS") {
                                $find("<%= ralpBillReconQuery.ClientID %>").hide("<%= tblBillReconHdrs.ClientID %>");
                                alert(result.split("|")[1]);
                            }
                        }

                        function UpdRecAmtDetailsFailure(result) {
                            $find("<%= ralpBillReconQuery.ClientID %>").hide("<%= tblBillReconHdrs.ClientID %>");
                            alert(result.get_message());
                        }
                    }
                }

                function rgBillReconHdrs_OnRowSelected(sender, args) {
                    var rtsBillReconQuery = $find("<%= rtsBillReconQuery.ClientID %>");
                    if (rtsBillReconQuery != null) {
                        if (rtsBillReconQuery.get_selectedTab().get_value() == "DETAILS") {
                            BindDetailsGrid();
                        }
                        else if (rtsBillReconQuery.get_selectedTab().get_value() == "PAYMENT") {
                            BindPaymentGrid();
                        }
                        else if (rtsBillReconQuery.get_selectedTab().get_value() == "ACTIONS") {
                            BindActionsGrid();
                        }
                        else if (rtsBillReconQuery.get_selectedTab().get_value() == "HISTORY") {
                            BindHistoryGrid();
                        }
                    }
                }

                // ---- Bill Reconciliation Hdrs Part End ----

                // ---- Details Tab Part Begin ----

                function BindDetailsEmptyGrid() {
                    var rgDetails = $find("<%= rgDetails.ClientID %>").get_masterTableView();
                    rgDetails.clearSelectedItems();
                    rgDetails.set_virtualItemCount(0);
                    rgDetails.set_dataSource(new Array());
                    rgDetails.dataBind();
                    radGrid_OnGridCreated($find("<%= rgDetails.ClientID %>"), '');
                }

                function BindDetailsGrid() {
                    if ($find("<%= rgBillReconHdrs.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                        $find("<%= ralpBillReconQuery.ClientID %>").show("<%= tblBillReconHdrs.ClientID %>");
                        var rgDetails = $find("<%= rgDetails.ClientID %>");
                        rgDetails.get_masterTableView().clearSelectedItems();
                        var bil_rec_hdr_id = $find("<%= rgBillReconHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_rec_hdr_id");
                        var filterExpressions = rgDetails.get_masterTableView().get_filterExpressions();

                        PageMethods.BindReconciliationDetails(rgDetails.get_masterTableView().get_currentPageIndex(), rgDetails.get_masterTableView().get_pageSize(), bil_rec_hdr_id, filterExpressions.toString(), rgDetails.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindReconciliationDetailsSuccess, GetBindReconciliationDetailsFailure);
                    }
                }

                function GetBindReconciliationDetailsSuccess(result) {
                    var rgDetails = $find("<%= rgDetails.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgDetails.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgDetails.get_masterTableView().set_dataSource(result);
                            rgDetails.get_masterTableView().dataBind();
                            radGrid_OnGridCreated(rgDetails, '');
                            rgDetails.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        $telerik.findElement(document, "lblFooterEcsBillAmt").innerHTML = "";
                        $telerik.findElement(document, "lblFooterEcsReceivedAmt").innerHTML = "";
                        $telerik.findElement(document, "lblFooterCarrierPayAmt").innerHTML = "";
                        BindDetailsEmptyGrid();
                    }
                    $find("<%= ralpBillReconQuery.ClientID %>").hide("<%= tblBillReconHdrs.ClientID %>");
                }

                function GetBindReconciliationDetailsFailure(result) {
                    $find("<%= ralpBillReconQuery.ClientID %>").hide("<%= tblBillReconHdrs.ClientID %>");
                    alert(result.get_message());
                }

                function rgDetails_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindDetailsGrid();
                    }
                }

                function rgDetails_OnRowDataBound(sender, args) {
                    var cbECSCobraFlag = args.get_item().findElement("cbECSCobraFlag");
                    var lblFooterEcsBillAmt = $telerik.findElement(document, "lblFooterEcsBillAmt");
                    var lblFooterEcsReceivedAmt = $telerik.findElement(document, "lblFooterEcsReceivedAmt");
                    var lblFooterCarrierPayAmt = $telerik.findElement(document, "lblFooterCarrierPayAmt");
                    var lblDetailsReconComment = args.get_item().findElement("lblDetailsReconComment");
                    var lnkbViewReconComment = args.get_item().findElement("lnkbViewReconComment");
                    var lblDetailsActionResolver = args.get_item().findElement("lblDetailsActionResolver");
                    var lnkbViewDetailsResolComment = args.get_item().findElement("lnkbViewDetailsResolComment");

                    lblFooterEcsBillAmt.innerHTML = args.get_dataItem()["tot_ecs_bill_amt"];
                    lblFooterEcsReceivedAmt.innerHTML = args.get_dataItem()["tot_ecs_received_amt"];
                    lblFooterCarrierPayAmt.innerHTML = args.get_dataItem()["tot_carrier_payable_amt"];

                    args.get_item().findElement("imgViewBill").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());

                    if (cbECSCobraFlag != null) {
                        if (args.get_dataItem()["ecs_cobra_flag"] == "N")
                            cbECSCobraFlag.checked = false;
                        else
                            cbECSCobraFlag.checked = true;
                    }

                    if (args.get_dataItem()["recon_comment"] != null) {
                        if (args.get_dataItem()["recon_comment"].length > 40) {
                            lnkbViewReconComment.innerHTML = args.get_dataItem()["recon_comment"].substring(0, 40) + " ...";
                            lnkbViewReconComment.style.visibility = "visible";
                            lnkbViewReconComment.style.display = "block";
                            lblDetailsReconComment.style.visibility = "hidden";
                            lblDetailsReconComment.style.display = "none";
                        }
                        else {
                            lblDetailsReconComment.innerHTML = args.get_dataItem()["recon_comment"];
                            lblDetailsReconComment.style.visibility = "visible";
                            lblDetailsReconComment.style.display = "block";
                            lnkbViewReconComment.style.visibility = "hidden";
                            lnkbViewReconComment.style.display = "none";
                        }
                    }
                    else {
                        lnkbViewReconComment.innerHTML = "";
                        lblDetailsReconComment.innerHTML = "";
                    }

                    if (args.get_dataItem()["action_resolver_comment"] != null) {
                        if (args.get_dataItem()["action_resolver_comment"].length > 40) {
                            lnkbViewDetailsResolComment.innerHTML = args.get_dataItem()["action_resolver_comment"].substring(0, 40) + " ...";
                            lnkbViewDetailsResolComment.style.visibility = "visible";
                            lnkbViewDetailsResolComment.style.display = "block";
                            lblDetailsActionResolver.style.visibility = "hidden";
                            lblDetailsActionResolver.style.display = "none";
                        }
                        else {
                            lblDetailsActionResolver.innerHTML = args.get_dataItem()["action_resolver_comment"];
                            lblDetailsActionResolver.style.visibility = "visible";
                            lblDetailsActionResolver.style.display = "block";
                            lnkbViewDetailsResolComment.style.visibility = "hidden";
                            lnkbViewDetailsResolComment.style.display = "none";
                        }
                    }
                    else {
                        lnkbViewDetailsResolComment.innerHTML = "";
                        lblDetailsActionResolver.innerHTML = "";
                    }

                    if (args.get_dataItem()["user_record_action"] == "MODIFIED") {
                        sender.get_masterTableView().getCellByColumnUniqueName(args.get_item().get_element().control, "last_name").style.backgroundColor = "#FFC0FF";   // LightMagenta
                        sender.get_masterTableView().getCellByColumnUniqueName(args.get_item().get_element().control, "first_name").style.backgroundColor = "#FFC0FF";  // LightMagenta
                    }
                    else if (args.get_dataItem()["user_record_action"] == "ADDED") {
                        sender.get_masterTableView().getCellByColumnUniqueName(args.get_item().get_element().control, "last_name").style.backgroundColor = "#FFFF80";   // LightYellow
                        sender.get_masterTableView().getCellByColumnUniqueName(args.get_item().get_element().control, "first_name").style.backgroundColor = "#FFFF80";  // LightYellow
                    }
                    else if (args.get_dataItem()["user_record_action"] == "SYSTEM") {
                        sender.get_masterTableView().getCellByColumnUniqueName(args.get_item().get_element().control, "last_name").style.backgroundColor = "";
                        sender.get_masterTableView().getCellByColumnUniqueName(args.get_item().get_element().control, "first_name").style.backgroundColor = "";
                    }
                }

                function CommentWindow(GridRowIndex, Comment, GridName) {
                    if (GridName == "Details") {
                        $find("<%= rgDetails.ClientID %>").clearSelectedItems();
                        $find("<%= rgDetails.ClientID %>").get_masterTableView().get_dataItems()[GridRowIndex].set_selected(true);
                    }
                    else if (GridName == "Actions") {
                        $find("<%= rgActions.ClientID %>").clearSelectedItems();
                        $find("<%= rgActions.ClientID %>").get_masterTableView().get_dataItems()[GridRowIndex].set_selected(true);
                    }
                    document.getElementById("rwReconComment_C_lblReComment").innerHTML = Comment;
                    $find("<%= rwReconComment.ClientID %>").show();
                    $find("<%= rwReconComment.ClientID %>").set_height(document.getElementById("<%= tblReconComment.ClientID %>").clientHeight + 50);
                    $find("<%= rwReconComment.ClientID %>").set_width(document.getElementById("<%= tblReconComment.ClientID %>").clientWidth + 20);
                }

                function lnkbViewReconComment_OnClientClick(sender) {
                    var GridRowIndex = sender.parentElement.parentElement.rowIndex - 1;
                    var Comment = $find("<%= rgDetails.ClientID %>").get_masterTableView().get_dataItems()[GridRowIndex].getDataKeyValue("recon_comment");
                    CommentWindow(GridRowIndex, Comment, "Details");
                    return false;
                }

                function lnkbViewDetailsResolComment_OnClientClick(sender) {
                    var GridRowIndex = sender.parentElement.parentElement.rowIndex - 1;
                    var Comment = $find("<%= rgDetails.ClientID %>").get_masterTableView().get_dataItems()[GridRowIndex].getDataKeyValue("action_resolver_comment");
                    CommentWindow(GridRowIndex, Comment, "Details");
                    return false;
                }

                function lnkDetailsClearFilter_OnClientClick(sender) {
                    ClearDetailsFilter();
                    return false;
                }

                function lnkDetailsShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgDetails.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgDetails.ClientID %>").get_element(), "lnkDetailsClearFilter").style.display = "";
                        radGrid_OnGridCreated($find("<%= rgDetails.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgDetails.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgDetails.ClientID %>").get_element(), "lnkDetailsClearFilter").style.display = "none";
                        ClearDetailsFilter();
                    }
                    return false;
                }

                function imgDetailsRefresh_OnClientClick(sender) {
                    BindDetailsGrid();
                    return false;
                }

                function ClearDetailsFilter() {
                    var rgDetails = $find("<%= rgDetails.ClientID %>");
                    var filterRow = $telerik.$(rgDetails.get_element()).find(".rgFilterRow");
                    rgDetails.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "last_name").value = "";
                    $telerik.findElement(filterRow[0], "first_name").value = "";
                    $telerik.findElement(filterRow[0], "ecs_bill_amt").value = "";
                    $telerik.findElement(filterRow[0], "ecs_received_amt").value = "";
                    $telerik.findElement(filterRow[0], "carrier_payable_amt").value = "";
                    $telerik.findElement(filterRow[0], "ecs_coverage").value = "";
                    $telerik.findElement(filterRow[0], "ecs_plan_type").value = "";
                    $telerik.findElement(filterRow[0], "ssn").value = "";
                    $telerik.findControl(document, "rcbECSCobraFlag").set_text("All");
                    $telerik.findElement(filterRow[0], "bil_rec_chg_code").value = "";
                    $telerik.findElement(filterRow[0], "recon_comment").value = "";
                    $telerik.findElement(filterRow[0], "action_resolver_comment").value = "";
                    $telerik.findElement(filterRow[0], "ecs_bill_type").value = "";
                    $telerik.findElement(filterRow[0], "ecs_bill_period_from").value = "";
                    $telerik.findElement(filterRow[0], "ecs_bill_period_upto").value = "";
                    $telerik.findElement(filterRow[0], "user_action_status").value = "";
                    $telerik.findElement(filterRow[0], "user_record_action").value = "";

                    BindDetailsGrid();
                }

                // ---- View Bill Details Button part Begin ----

                function imgViewBill_OnClientClick(sender) {
                    if ($find("<%= rgDetails.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Bill Details");
                        return false;
                    }
                    else {
                        $find("<%= rgDetails.ClientID %>").clearSelectedItems();
                        $find("<%= rgDetails.ClientID%>").get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
                        var lastName = $find("<%= rgDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("last_name");
                        var firstName = $find("<%= rgDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("first_name");
                        var ssn = $find("<%= rgDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ssn");
                        $find("<%= rwVwBilDtls.ClientID %>").set_title("Bill Details for - " + firstName.charAt(0).toUpperCase() + firstName.slice(1).toLowerCase() + " " + lastName.charAt(0).toUpperCase() + lastName.slice(1).toLowerCase() + " (" + ssn + ")");
                        var BilRecDtlID = $find("<%= rgDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_rec_dtl_id");
                        $find("<%=ralpBillReconQuery.ClientID %>").show("<%=tblBillReconHdrs.ClientID %>");

                        PageMethods.GetViewBillDetails(BilRecDtlID, GetViewBillDetailsSuccess, GetViewBillDetailsFailure);
                        return false;
                    }
                }

                function GetViewBillDetailsSuccess(result) {
                    var rgVwBilDtls = $find("<%= rgVwBilDtls.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            $find("<%= rwVwBilDtls.ClientID %>").show();
                            rgVwBilDtls.set_virtualItemCount(result[0].RowCount);
                            rgVwBilDtls.set_dataSource(result);
                            rgVwBilDtls.dataBind();
                            rgVwBilDtls_OnGridCreated($find("<%= rgVwBilDtls.ClientID %>"), '');
                            $find("<%= rwVwBilDtls.ClientID %>").set_height(document.getElementById("<%= tblVwBilDtls.ClientID %>").clientHeight + 50);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        ViewBillDetailsEmptyGrid();
                    }
                    $find("<%=ralpBillReconQuery.ClientID %>").hide("<%=tblBillReconHdrs.ClientID %>");
                }

                function GetViewBillDetailsFailure(result) {
                    $find("<%=ralpBillReconQuery.ClientID %>").hide("<%=tblBillReconHdrs.ClientID %>");
                    alert(result.get_message());
                }

                function ViewBillDetailsEmptyGrid() {
                    $find("<%= rgVwBilDtls.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgVwBilDtls.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rwVwBilDtls.ClientID %>").set_height(document.getElementById("<%= tblVwBilDtls.ClientID %>").clientHeight + 50);
                    $find("<%= rwVwBilDtls.ClientID %>").show();
                }

                function rgVwBilDtls_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (scrollArea != null) {
                        if (150 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = 120 + "px";
                        }
                    }
                }

                function rwVwBilDtls_OnClientShow(sender, args) {
                    rgVwBilDtls_OnGridCreated($find("<%= rgVwBilDtls.ClientID %>"), '');
                    $find("<%= rwVwBilDtls.ClientID %>").set_height(document.getElementById("<%= tblVwBilDtls.ClientID %>").clientHeight + 50);
                }

                // ---- View Bill Details Button part End ----

                // ---- Details Tab Part End ----

                // ---- Payment Tab Part Begin ----

                function BindPaymentsEmptyGrid() {
                    var rgPayment = $find("<%= rgPayment.ClientID %>").get_masterTableView();
                    rgPayment.clearSelectedItems();
                    rgPayment.set_virtualItemCount(0);
                    rgPayment.set_dataSource(new Array());
                    rgPayment.dataBind();
                    radGrid_OnGridCreated($find("<%= rgPayment.ClientID %>"), '');
                }

                function BindPaymentGrid() {
                    if ($find("<%= rgBillReconHdrs.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                        $find("<%= ralpBillReconQuery.ClientID %>").show("<%= tblBillReconHdrs.ClientID %>");
                        var rgPayment = $find("<%= rgPayment.ClientID %>");
                        rgPayment.get_masterTableView().clearSelectedItems();
                        var bil_rec_hdr_id = $find("<%= rgBillReconHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_rec_hdr_id");
                        var filterExpressions = rgPayment.get_masterTableView().get_filterExpressions();

                        PageMethods.BindPaymentsTab(bil_rec_hdr_id, filterExpressions.toString(), rgPayment.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindPaymentSuccess, GetBindPaymentFailure);
                    }
                }

                function GetBindPaymentSuccess(result) {
                    var rgPayment = $find("<%= rgPayment.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgPayment.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgPayment.get_masterTableView().set_dataSource(result);
                            rgPayment.get_masterTableView().dataBind();
                            radGrid_OnGridCreated(rgPayment, '');
                            rgPayment.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindPaymentsEmptyGrid();
                    }
                    $find("<%= ralpBillReconQuery.ClientID %>").hide("<%= tblBillReconHdrs.ClientID %>");
                }

                function GetBindPaymentFailure(result) {
                    $find("<%= ralpBillReconQuery.ClientID %>").hide("<%= tblBillReconHdrs.ClientID %>");
                    alert(result.get_message());
                }

                function rgPayment_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        BindPaymentGrid();
                    }
                }

                function lnkPaymentClearFilter_OnClientClick(sender) {
                    ClearPaymentsFilter();
                    return false;
                }

                function lnkPaymentShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgPayment.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgPayment.ClientID %>").get_element(), "lnkPaymentClearFilter").style.display = "";
                        radGrid_OnGridCreated($find("<%= rgPayment.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgPayment.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPayment.ClientID %>").get_element(), "lnkPaymentClearFilter").style.display = "none";
                        ClearPaymentsFilter();
                    }
                    return false;
                }

                function imgPaymentRefresh_OnClientClick(sender) {
                    BindPaymentGrid();
                    return false;
                }

                function ClearPaymentsFilter() {
                    var rgPayment = $find("<%= rgPayment.ClientID %>");
                    var filterRow = $telerik.$(rgPayment.get_element()).find(".rgFilterRow");
                    rgPayment.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "chk_number").value = "";
                    $telerik.findElement(filterRow[0], "chk_date").value = "";
                    $telerik.findElement(filterRow[0], "amount_chk").value = "";
                    $telerik.findElement(filterRow[0], "chk_void_date").value = "";
                    $telerik.findElement(filterRow[0], "amount_void").value = "";
                    $telerik.findElement(filterRow[0], "chk_bat_id").value = "";
                    $telerik.findElement(filterRow[0], "chk_status").value = "";
                    $telerik.findElement(filterRow[0], "bnk_acc_code").value = "";

                    BindPaymentGrid();
                }

                // ---- Payment Tab Part End ----

                // ---- Actions Tab Part Begin ----

                function BindActionsEmptyGrid() {
                    var rgActions = $find("<%= rgActions.ClientID %>").get_masterTableView();
                    rgActions.clearSelectedItems();
                    rgActions.set_virtualItemCount(0);
                    rgActions.set_dataSource(new Array());
                    rgActions.dataBind();
                    radGrid_OnGridCreated($find("<%= rgActions.ClientID %>"), '');
                }

                function BindActionsGrid() {
                    if ($find("<%= rgBillReconHdrs.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                        $find("<%= ralpBillReconQuery.ClientID %>").show("<%= tblBillReconHdrs.ClientID %>");
                        var rgActions = $find("<%= rgActions.ClientID %>");
                        rgActions.get_masterTableView().clearSelectedItems();
                        var bil_rec_hdr_id = $find("<%= rgBillReconHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_rec_hdr_id");
                        var filterExpressions = rgActions.get_masterTableView().get_filterExpressions();

                        PageMethods.BindActions(rgActions.get_masterTableView().get_currentPageIndex(), rgActions.get_masterTableView().get_pageSize(), bil_rec_hdr_id, filterExpressions.toString(), rgActions.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindActionsSuccess, GetBindActionsFailure);
                    }
                }

                function GetBindActionsSuccess(result) {
                    var rgActions = $find("<%= rgActions.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgActions.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgActions.get_masterTableView().set_dataSource(result);
                            rgActions.get_masterTableView().dataBind();
                            radGrid_OnGridCreated(rgActions, '');
                            rgActions.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindActionsEmptyGrid();
                    }
                    $find("<%= ralpBillReconQuery.ClientID %>").hide("<%= tblBillReconHdrs.ClientID %>");
                }

                function GetBindActionsFailure(result) {
                    $find("<%= ralpBillReconQuery.ClientID %>").hide("<%= tblBillReconHdrs.ClientID %>");
                    alert(result.get_message());
                }

                function rgActions_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindActionsGrid();
                    }
                }

                function rgActions_OnRowDataBound(sender, args) {
                    var lblActionResolverComment = args.get_item().findElement("lblActionResolverComment");
                    var lnkActionResolverComment = args.get_item().findElement("lnkActionResolverComment");
                    var lblActionReconComment = args.get_item().findElement("lblActionReconComment");
                    var lnkActionReconComment = args.get_item().findElement("lnkActionReconComment");
                    var cbActCobraFlag = args.get_item().findElement("cbActCobraFlag");

                    if (cbActCobraFlag != null) {
                        if (args.get_dataItem()["ecs_cobra_flag"] == "N")
                            cbActCobraFlag.checked = false;
                        else
                            cbActCobraFlag.checked = true;
                    }

                    if (args.get_dataItem()["action_resolver_comment"] != null) {
                        if (args.get_dataItem()["action_resolver_comment"].length > 40) {
                            lnkActionResolverComment.innerHTML = args.get_dataItem()["action_resolver_comment"].substring(0, 40) + " ...";
                            lnkActionResolverComment.style.visibility = "visible";
                            lnkActionResolverComment.style.display = "block";
                            lblActionResolverComment.style.visibility = "hidden";
                            lblActionResolverComment.style.display = "none";
                        }
                        else {
                            lblActionResolverComment.innerHTML = args.get_dataItem()["action_resolver_comment"];
                            lblActionResolverComment.style.visibility = "visible";
                            lblActionResolverComment.style.display = "block";
                            lnkActionResolverComment.style.visibility = "hidden";
                            lnkActionResolverComment.style.display = "none";
                        }
                    }
                    else {
                        lblActionResolverComment.innerHTML = "";
                        lnkActionResolverComment.innerHTML = "";
                    }

                    if (args.get_dataItem()["recon_comment"] != null) {
                        if (args.get_dataItem()["recon_comment"].length > 40) {
                            lnkActionReconComment.innerHTML = args.get_dataItem()["recon_comment"].substring(0, 40) + " ...";
                            lnkActionReconComment.style.visibility = "visible";
                            lnkActionReconComment.style.display = "block";
                            lblActionReconComment.style.visibility = "hidden";
                            lblActionReconComment.style.display = "none";
                        }
                        else {
                            lblActionReconComment.innerHTML = args.get_dataItem()["recon_comment"];
                            lblActionReconComment.style.visibility = "visible";
                            lblActionReconComment.style.display = "block";
                            lnkActionReconComment.style.visibility = "hidden";
                            lnkActionReconComment.style.display = "none";
                        }
                    }
                    else {
                        lnkActionReconComment.innerHTML = "";
                        lblActionReconComment.innerHTML = "";
                    }
                }

                function lnkActionsClearFilter_OnClientClick(sender) {
                    ClearActionFilter();
                    return false;
                }

                function lnkActionsShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgActions.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgActions.ClientID %>").get_element(), "lnkActionsClearFilter").style.display = "";
                        radGrid_OnGridCreated($find("<%= rgActions.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgActions.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgActions.ClientID %>").get_element(), "lnkActionsClearFilter").style.display = "none";
                        ClearActionFilter();
                    }
                    return false;
                }

                function imgActionRefresh_OnClientClick(sender) {
                    BindActionsGrid();
                    return false;
                }

                function ClearActionFilter() {
                    var rgActions = $find("<%= rgActions.ClientID %>");
                    var filterRow = $telerik.$(rgActions.get_element()).find(".rgFilterRow");
                    rgActions.get_masterTableView().get_filterExpressions().clear();

                    $telerik.findElement(filterRow[0], "last_name").value = "";
                    $telerik.findElement(filterRow[0], "first_name").value = "";
                    $telerik.findElement(filterRow[0], "ecs_plan_type").value = "";
                    $telerik.findElement(filterRow[0], "ssn").value = "";
                    $telerik.findElement(filterRow[0], "ecs_coverage").value = "";
                    $telerik.findElement(filterRow[0], "user_action_status").value = "";
                    $telerik.findElement(filterRow[0], "recon_comment").value = "";
                    $telerik.findElement(filterRow[0], "action_resolver_comment").value = "";
                    $telerik.findElement(filterRow[0], "bil_rec_chg_code").value = "";
                    $telerik.findControl(document, "rcbActCobraFlag").set_text("All");

                    BindActionsGrid();
                }

                function lnkActionResolverComment_OnClientClick(sender) {
                    var GridRowIndex = sender.parentElement.parentElement.rowIndex - 1;
                    var Comment = $find("<%= rgActions.ClientID %>").get_masterTableView().get_dataItems()[GridRowIndex].getDataKeyValue("action_resolver_comment");
                    CommentWindow(GridRowIndex, Comment, "Actions");
                    return false;
                }

                function lnkActionReconComment_OnClientClick(sender) {
                    var GridRowIndex = sender.parentElement.parentElement.rowIndex - 1;
                    var Comment = $find("<%= rgActions.ClientID %>").get_masterTableView().get_dataItems()[GridRowIndex].getDataKeyValue("recon_comment");
                    CommentWindow(GridRowIndex, Comment, "Actions");
                    return false;
                }

                // ---- Actions Tab Part End ----

                // ---- History Tab Part Begin ----

                function BindHistoryEmptyGrid() {
                    var rgHistory = $find("<%= rgHistory.ClientID %>").get_masterTableView();
                    rgHistory.clearSelectedItems();
                    rgHistory.set_virtualItemCount(0);
                    rgHistory.set_dataSource(new Array());
                    rgHistory.dataBind();
                    radGrid_OnGridCreated($find("<%= rgHistory.ClientID %>"), '');
                }

                function BindHistoryGrid() {
                    if ($find("<%= rgBillReconHdrs.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                        $find("<%= ralpBillReconQuery.ClientID %>").show("<%= tblBillReconHdrs.ClientID %>");
                        var rgHistory = $find("<%= rgHistory.ClientID %>");
                        rgHistory.get_masterTableView().clearSelectedItems();
                        var bil_rec_hdr_id = $find("<%= rgBillReconHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_rec_hdr_id");
                        var filterExpressions = rgHistory.get_masterTableView().get_filterExpressions();

                        PageMethods.BindHistoryTab(bil_rec_hdr_id, filterExpressions.toString(), rgHistory.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindHistorySuccess, GetBindHistoryFailure);
                    }
                }

                function GetBindHistorySuccess(result) {
                    var rgHistory = $find("<%= rgHistory.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgHistory.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgHistory.get_masterTableView().set_dataSource(result);
                            rgHistory.get_masterTableView().dataBind();
                            radGrid_OnGridCreated(rgHistory, '');
                            rgHistory.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindHistoryEmptyGrid();
                    }
                    $find("<%= ralpBillReconQuery.ClientID %>").hide("<%= tblBillReconHdrs.ClientID %>");
                }

                function GetBindHistoryFailure(result) {
                    $find("<%= ralpBillReconQuery.ClientID %>").hide("<%= tblBillReconHdrs.ClientID %>");
                    alert(result.get_message());
                }

                function rgHistory_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        BindHistoryGrid();
                    }
                }

                function lnkHisClearFilter_OnClientClick(sender) {
                    ClearHistoryFilter();
                    return false;
                }

                function lnkHisShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgHistory.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgHistory.ClientID %>").get_element(), "lnkHisClearFilter").style.display = "";
                        radGrid_OnGridCreated($find("<%= rgHistory.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgHistory.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgHistory.ClientID %>").get_element(), "lnkHisClearFilter").style.display = "none";
                        ClearHistoryFilter();
                    }
                    return false;
                }

                function imgHisRefresh_OnClientClick(sender) {
                    BindHistoryGrid();
                    return false;
                }

                function ClearHistoryFilter() {
                    var rgHistory = $find("<%= rgHistory.ClientID %>");
                    var filterRow = $telerik.$(rgHistory.get_element()).find(".rgFilterRow");
                    rgHistory.get_masterTableView().get_filterExpressions().clear();

                    $telerik.findElement(filterRow[0], "time_stamp").value = "";
                    $telerik.findElement(filterRow[0], "status").value = "";
                    $telerik.findElement(filterRow[0], "created_by").value = "";

                    BindHistoryGrid();
                }

                // ---- History Tab Part End ----

            </script>
        </telerik:RadScriptBlock>
        <table id="tblBillReconHdrs" runat="server" cellpadding="0" cellspacing="0" width="100%"
            style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadButton ID="rbGetRecord" runat="server" Text="Get Record - F8" OnClientClicking="rbGetRecord_OnClientClicking"
                        Width="130px" AutoPostBack="false">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbClear" runat="server" Text="Clear Filter" OnClientClicking="rbClear_OnClientClicking"
                        Width="130px" AutoPostBack="false">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <table runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgBillReconHdrs" runat="server" AllowPaging="true" PageSize="100"
                                    Width="100%" GridLines="None" PagerStyle-AlwaysVisible="true" PagerStyle-Visible="true"
                                    AllowFilteringByColumn="true" AllowSorting="true" AutoGenerateColumns="false"
                                    onkeydown="gridKeyDown(event);">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                        <ClientEvents OnGridCreated="radGrid_OnGridCreated" OnCommand="rgBillReconHdrs_OnCommand"
                                            OnRowDataBound="rgBillReconHdrs_OnRowDataBound" OnRowSelected="rgBillReconHdrs_OnRowSelected"
                                            OnDataBound="rgBillReconHdrs_OnDataBound" />
                                    </ClientSettings>
                                    <MasterTableView CommandItemDisplay="None" DataKeyNames="bil_rec_hdr_id" ClientDataKeyNames="bil_rec_hdr_id"
                                        AllowMultiColumnSorting="true">
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                No records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group Num" FilterControlAltText="Filter grp_num column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="80%" SortExpression="grp_num"
                                                DataType="System.String" UniqueName="grp_num">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="pty_num" HeaderText="Carrier" FilterControlAltText="Filter pty_num column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="80%" SortExpression="pty_num"
                                                DataType="System.String" UniqueName="pty_num">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="status" HeaderText="Status" FilterControlAltText="Filter status column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%" SortExpression="status"
                                                DataType="System.String" UniqueName="status">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="audit_flag" FilterControlAltText="Filter audit_flag column"
                                                HeaderText="Audited?" SortExpression="audit_flag" UniqueName="audit_flag" DataType="System.String">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbAuditFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("audit_flag").CurrentFilterValue %>'
                                                        Width="50px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                        AutoPostBack="false">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbAuditFlag" runat="server" Enabled="False" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="ecs_bill_date" HeaderText="ECS Bill Date" DataType="System.DateTime"
                                                SortExpression="ecs_bill_date" UniqueName="ecs_bill_date" FilterControlWidth="80%"
                                                CurrentFilterFunction="EqualTo">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="carrier_bill_date" HeaderText="Carrier Bill Date"
                                                CurrentFilterFunction="EqualTo" DataType="System.DateTime" SortExpression="carrier_bill_date"
                                                UniqueName="carrier_bill_date" FilterControlWidth="80%">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="carrier_billed_amt" HeaderText="Carrier Billed Amt"
                                                FilterControlAltText="Filter carrier_billed_amt column" CurrentFilterFunction="EqualTo"
                                                FilterControlWidth="70%" SortExpression="carrier_billed_amt" UniqueName="carrier_billed_amt">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="130px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="carrier_ref_number" HeaderText="Carrier Ref Number"
                                                DataType="System.String" FilterControlAltText="Filter carrier_ref_number column"
                                                CurrentFilterFunction="Contains" FilterControlWidth="70%" SortExpression="carrier_ref_number"
                                                UniqueName="carrier_ref_number">
                                                <ItemTemplate>
                                                    <telerik:RadTextBox ID="rtbCarrierRefNum" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" Width="95%">
                                                    </telerik:RadTextBox>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="280px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="280px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="ecs_paid_date" HeaderText="ECS Paid Date" DataType="System.DateTime"
                                                SortExpression="ecs_paid_date" UniqueName="ecs_paid_date" FilterControlWidth="80%"
                                                CurrentFilterFunction="EqualTo">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="name" HeaderText="Name" FilterControlAltText="Filter name column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="75%" SortExpression="name"
                                                DataType="System.String" UniqueName="name">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="350px" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <telerik:RadTabStrip ID="rtsBillReconQuery" runat="server" MultiPageID="rmpBillReconQuery"
                        SelectedIndex="0" OnClientTabSelected="rtsBillReconQuery_OnClientTabSelected">
                        <Tabs>
                            <telerik:RadTab Text="Details" Value="DETAILS" runat="server" PageViewID="rpvDetails"
                                Selected="true">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Payment" Value="PAYMENT" runat="server" PageViewID="rpvPayment">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Actions" Value="ACTIONS" runat="server" PageViewID="rpvActions">
                            </telerik:RadTab>
                            <telerik:RadTab Text="History" Value="HISTORY" runat="server" PageViewID="rpvHistory">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="rmpBillReconQuery" runat="server" SelectedIndex="0" Width="100%">
                        <telerik:RadPageView ID="rpvDetails" runat="server" Width="100%">
                            <table id="tblDetails" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgDetails" runat="server" AutoGenerateColumns="false" Width="100%"
                                            GridLines="None" AllowFilteringByColumn="true" AllowSorting="true" AllowPaging="true"
                                            PageSize="100" PagerStyle-AlwaysVisible="true">
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                <ClientEvents OnGridCreated="radGrid_OnGridCreated" OnCommand="rgDetails_OnCommand"
                                                    OnRowDataBound="rgDetails_OnRowDataBound" />
                                            </ClientSettings>
                                            <MasterTableView CommandItemDisplay="Top" DataKeyNames="bil_rec_dtl_id,recon_comment,action_resolver_comment"
                                                ClientDataKeyNames="bil_rec_dtl_id,recon_comment,action_resolver_comment,last_name,first_name,ssn"
                                                ShowFooter="true" AllowMultiColumnSorting="true">
                                                <NoRecordsTemplate>
                                                    <div style="text-align: center">
                                                        No records to display
                                                    </div>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table id="tblCmdDetails" runat="server" width="100%">
                                                        <tr>
                                                            <td style="white-space: nowrap">
                                                                <asp:Label ID="lblDetails" runat="server" Text="Details" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkDetailsClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lnkDetailsClearFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkDetailsShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                    OnClientClick="return lnkDetailsShowFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgDetailsRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgDetailsRefresh_OnClientClick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridTemplateColumn AllowSorting="false" AllowFiltering="false">
                                                        <ItemTemplate>
                                                            <asp:ImageButton ID="imgViewBill" runat="server" Height="18px" Width="18px" ToolTip="View Bill Details"
                                                                ImageUrl="~/Picture/ViewBill.jpg" OnClientClick="return imgViewBill_OnClientClick(this);" />
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="last_name" HeaderText="Last Name" FilterControlAltText="Filter last_name column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="75%"
                                                        SortExpression="last_name" UniqueName="last_name">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="first_name" HeaderText="First Name" FilterControlAltText="Filter first_name column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="75%"
                                                        SortExpression="first_name" UniqueName="first_name">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn DataField="ecs_bill_amt" DataType="System.Decimal" FilterControlAltText="Filter ecs_bill_amt column"
                                                        HeaderText="ECS Bill Amt" SortExpression="ecs_bill_amt" UniqueName="ecs_bill_amt"
                                                        AutoPostBackOnFilter="true" ReadOnly="true" FilterControlWidth="75%" CurrentFilterFunction="EqualTo">
                                                        <ClientItemTemplate>
                                                             #=ecs_bill_amt#
                                                        </ClientItemTemplate>
                                                        <FooterTemplate>
                                                            <asp:Label ID="lblFooterEcsBillAmt" runat="server"></asp:Label>
                                                        </FooterTemplate>
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                        <FooterStyle Font-Bold="true" HorizontalAlign="Right" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ecs_received_amt" DataType="System.Decimal"
                                                        FilterControlAltText="Filter ecs_received_amt column" HeaderText="Received Amt"
                                                        SortExpression="ecs_received_amt" UniqueName="ecs_received_amt" AutoPostBackOnFilter="true"
                                                        ReadOnly="true" FilterControlWidth="75%" CurrentFilterFunction="EqualTo">
                                                        <ClientItemTemplate>
                                                             #=ecs_received_amt#
                                                        </ClientItemTemplate>
                                                        <FooterTemplate>
                                                            <asp:Label ID="lblFooterEcsReceivedAmt" runat="server"></asp:Label>
                                                        </FooterTemplate>
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                        <FooterStyle Font-Bold="true" HorizontalAlign="Right" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="carrier_payable_amt" DataType="System.Decimal"
                                                        AutoPostBackOnFilter="true" ReadOnly="true" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter carrier_payable_amt column"
                                                        HeaderText="Payable Amt" SortExpression="carrier_payable_amt" UniqueName="carrier_payable_amt"
                                                        FilterControlWidth="75%">
                                                        <ClientItemTemplate>
                                                            #=carrier_payable_amt#
                                                        </ClientItemTemplate>
                                                        <FooterTemplate>
                                                            <asp:Label ID="lblFooterCarrierPayAmt" runat="server"></asp:Label>
                                                        </FooterTemplate>
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                        <FooterStyle Font-Bold="true" HorizontalAlign="Right" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="ecs_coverage" HeaderText="Coverage" FilterControlAltText="Filter ecs_coverage column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%"
                                                        SortExpression="ecs_coverage" UniqueName="ecs_coverage">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="80px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ecs_plan_type" HeaderText="Plan Type" FilterControlAltText="Filter ecs_plan_type column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="75%"
                                                        SortExpression="ecs_plan_type" UniqueName="ecs_plan_type">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="120px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ssn" HeaderText="SSN" FilterControlAltText="Filter ssn column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="75%"
                                                        SortExpression="ssn" UniqueName="ssn">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn DataField="ecs_cobra_flag" FilterControlAltText="Filter ecs_cobra_flag column"
                                                        HeaderText="Cobra?" SortExpression="ecs_cobra_flag" UniqueName="ecs_cobra_flag"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="50%">
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="cbECSCobraFlag" runat="server" Enabled="False" />
                                                        </ItemTemplate>
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbECSCobraFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ecs_cobra_flag").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbECSCobraFlag_OnClientSelectedIndexChanged" Width="50px"
                                                                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                                ChangeTextOnKeyBoardNavigation="true">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbECSCobraFlag" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbECSCobraFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("ecs_cobra_flag", args.get_item().get_value(), "NoFilter");
                                                                        else
                                                                            tableView.filter("ecs_cobra_flag", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="bil_rec_chg_code" HeaderText="Chg reason" FilterControlAltText="Filter bil_rec_chg_code column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="75%"
                                                        SortExpression="bil_rec_chg_code" UniqueName="bil_rec_chg_code">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn DataField="recon_comment" HeaderText="Change Comment"
                                                        FilterControlAltText="Filter recon_comment column" AutoPostBackOnFilter="true"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="75%" SortExpression="recon_comment"
                                                        UniqueName="recon_comment">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDetailsReconComment" runat="server" Style="display: none; visibility: hidden"
                                                                SkinID="NoBold"></asp:Label>
                                                            <asp:LinkButton ID="lnkbViewReconComment" runat="server" ForeColor="Blue" OnClientClick="return lnkbViewReconComment_OnClientClick(this);"></asp:LinkButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="350px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="action_resolver_comment" HeaderText="Resolver Comment"
                                                        FilterControlAltText="Filter action_resolver_comment column" AutoPostBackOnFilter="true"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="75%" SortExpression="action_resolver_comment"
                                                        UniqueName="action_resolver_comment">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDetailsActionResolver" runat="server" SkinID="NoBold" Style="display: none;
                                                                visibility: hidden"></asp:Label>
                                                            <asp:LinkButton ID="lnkbViewDetailsResolComment" runat="server" ForeColor="Blue"
                                                                OnClientClick="return lnkbViewDetailsResolComment_OnClientClick(this);"></asp:LinkButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="350px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="ecs_bill_type" HeaderText="Bill Type" FilterControlAltText="Filter ecs_bill_type column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%"
                                                        SortExpression="ecs_bill_type" UniqueName="ecs_bill_type">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridDateTimeColumn DataField="ecs_bill_period_from" HeaderText="Billed From"
                                                        PickerType="None" AutoPostBackOnFilter="true" ReadOnly="true" FilterControlWidth="75%"
                                                        DataType="System.DateTime" SortExpression="ecs_bill_period_from" FilterDateFormat="MM-dd-yyyy"
                                                        UniqueName="ecs_bill_period_from" CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy}">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridDateTimeColumn DataField="ecs_bill_period_upto" HeaderText="Billed Upto"
                                                        PickerType="None" ReadOnly="true" FilterControlWidth="75%" DataType="System.DateTime"
                                                        AutoPostBackOnFilter="true" SortExpression="ecs_bill_period_upto" FilterDateFormat="MM-dd-yyyy"
                                                        UniqueName="ecs_bill_period_upto" CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy}">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridBoundColumn DataField="user_action_status" HeaderText="Action" FilterControlAltText="Filter user_action_status column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%"
                                                        SortExpression="user_action_status" UniqueName="user_action_status">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="user_record_action" HeaderText="Record Type"
                                                        FilterControlAltText="Filter user_record_action column" AutoPostBackOnFilter="true"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="60%" SortExpression="user_record_action"
                                                        UniqueName="user_record_action">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvPayment" runat="server" Width="100%">
                            <table id="tblPayment" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgPayment" runat="server" AutoGenerateColumns="false" HeaderStyle-Font-Bold="true"
                                            Width="100%" GridLines="None" AllowFilteringByColumn="true" AllowSorting="true">
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                <ClientEvents OnGridCreated="radGrid_OnGridCreated" OnCommand="rgPayment_OnCommand" />
                                            </ClientSettings>
                                            <MasterTableView CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                <NoRecordsTemplate>
                                                    <div style="text-align: center">
                                                        No records to display
                                                    </div>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table id="tblCmdPayment" runat="server" width="100%">
                                                        <tr>
                                                            <td style="white-space: nowrap">
                                                                <asp:Label ID="lblPayment" runat="server" Text="Payment" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkPaymentClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lnkPaymentClearFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkPaymentShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                    OnClientClick="return lnkPaymentShowFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgPaymentRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgPaymentRefresh_OnClientClick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="chk_number" HeaderText="Check" FilterControlAltText="Filter chk_number column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                        SortExpression="chk_number" UniqueName="chk_number">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridDateTimeColumn DataField="chk_date" HeaderText="Check Dt" ReadOnly="true"
                                                        PickerType="None" FilterControlWidth="75%" DataType="System.DateTime" AutoPostBackOnFilter="true"
                                                        SortExpression="chk_date" FilterDateFormat="MM-dd-yyyy" UniqueName="chk_date"
                                                        CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy}">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridBoundColumn DataField="amount_chk" HeaderText="Check Amt" FilterControlAltText="Filter amount_chk column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                                        SortExpression="amount_chk" UniqueName="amount_chk" DataFormatString="{0:n2}">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridDateTimeColumn DataField="chk_void_date" HeaderText="Void Dt" ReadOnly="true"
                                                        PickerType="None" FilterControlWidth="75%" DataType="System.DateTime" AutoPostBackOnFilter="true"
                                                        SortExpression="chk_void_date" FilterDateFormat="MM-dd-yyyy" UniqueName="chk_void_date"
                                                        CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy}">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridBoundColumn DataField="amount_void" HeaderText="Void Amt" FilterControlAltText="Filter amount_void column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="75%"
                                                        SortExpression="amount_void" UniqueName="amount_void" DataFormatString="{0:n2}">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="chk_bat_id" HeaderText="Batch" FilterControlAltText="Filter chk_bat_id column"
                                                        AutoPostBackOnFilter="true" SortExpression="chk_bat_id" CurrentFilterFunction="EqualTo"
                                                        FilterControlWidth="70%" UniqueName="chk_bat_id">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="chk_status" HeaderText="Status" FilterControlAltText="Filter chk_status column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                        SortExpression="chk_status" UniqueName="chk_status">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="bnk_acc_code" HeaderText="Bank Acc" FilterControlAltText="Filter bnk_acc_code column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                        SortExpression="bnk_acc_code" UniqueName="bnk_acc_code">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvActions" runat="server" Width="100%">
                            <table id="tblAction" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgActions" runat="server" AutoGenerateColumns="false" HeaderStyle-Font-Bold="true"
                                            Width="100%" GridLines="None" AllowFilteringByColumn="true" AllowSorting="true"
                                            AllowPaging="true" PageSize="100" PagerStyle-AlwaysVisible="true">
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                <ClientEvents OnGridCreated="radGrid_OnGridCreated" OnCommand="rgActions_OnCommand"
                                                    OnRowDataBound="rgActions_OnRowDataBound" />
                                            </ClientSettings>
                                            <MasterTableView CommandItemDisplay="Top" AllowMultiColumnSorting="true" ClientDataKeyNames="action_resolver_comment,recon_comment">
                                                <NoRecordsTemplate>
                                                    <div style="text-align: center">
                                                        No records to display
                                                    </div>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table id="tblCmdAction" runat="server" width="100%">
                                                        <tr>
                                                            <td style="white-space: nowrap">
                                                                <asp:Label ID="lblActions" runat="server" Text="Actions" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkActionsClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lnkActionsClearFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkActionsShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                    OnClientClick="return lnkActionsShowFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgActionRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgActionRefresh_OnClientClick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="last_name" HeaderText="Last Name" FilterControlAltText="Filter last_name column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="75%"
                                                        SortExpression="last_name" UniqueName="last_name">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="170px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="170px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="first_name" HeaderText="First Name" FilterControlAltText="Filter first_name column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="75%"
                                                        SortExpression="first_name" UniqueName="first_name">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="170px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="170px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="user_action_status" HeaderText="Status" FilterControlAltText="Filter user_action_status column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%"
                                                        SortExpression="user_action_status" UniqueName="user_action_status">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="110px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn DataField="action_resolver_comment" HeaderText="Resolver Comment"
                                                        FilterControlAltText="Filter action_resolver_comment column" AutoPostBackOnFilter="true"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="75%" SortExpression="action_resolver_comment"
                                                        UniqueName="action_resolver_comment">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblActionResolverComment" runat="server" SkinID="NoBold" Style="display: none;
                                                                visibility: hidden"></asp:Label>
                                                            <asp:LinkButton ID="lnkActionResolverComment" runat="server" ForeColor="Blue" OnClientClick="return lnkActionResolverComment_OnClientClick(this);"></asp:LinkButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="350px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="ssn" HeaderText="SSN" FilterControlAltText="Filter ssn column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%"
                                                        SortExpression="ssn" UniqueName="ssn">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ecs_coverage" HeaderText="Coverage" FilterControlAltText="Filter ecs_coverage column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%"
                                                        SortExpression="ecs_coverage" UniqueName="ecs_coverage">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ecs_plan_type" HeaderText="Plan Type" FilterControlAltText="Filter ecs_plan_type column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%"
                                                        SortExpression="ecs_plan_type" UniqueName="ecs_plan_type">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="120px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="bil_rec_chg_code" HeaderText="Chg reason" FilterControlAltText="Filter bil_rec_chg_code column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                        SortExpression="bil_rec_chg_code" UniqueName="bil_rec_chg_code">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn DataField="recon_comment" HeaderText="Change Comment"
                                                        FilterControlAltText="Filter recon_comment column" AutoPostBackOnFilter="true"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="75%" SortExpression="recon_comment"
                                                        UniqueName="recon_comment">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblActionReconComment" runat="server" SkinID="NoBold" Style="display: none;
                                                                visibility: hidden"></asp:Label>
                                                            <asp:LinkButton ID="lnkActionReconComment" runat="server" ForeColor="Blue" OnClientClick="return lnkActionReconComment_OnClientClick(this);"></asp:LinkButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="350px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ecs_cobra_flag" FilterControlAltText="Filter ecs_cobra_flag column"
                                                        HeaderText="Cobra?" SortExpression="ecs_cobra_flag" UniqueName="ecs_cobra_flag"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="50%">
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="cbActCobraFlag" runat="server" Enabled="False" />
                                                        </ItemTemplate>
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbActCobraFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ecs_cobra_flag").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbActCobraFlag_OnClientSelectedIndexChanged" Width="50px"
                                                                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                                ChangeTextOnKeyBoardNavigation="true">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbActCobraFlag" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbActCobraFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("ecs_cobra_flag", args.get_item().get_value(), "NoFilter");
                                                                        else
                                                                            tableView.filter("ecs_cobra_flag", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                    </telerik:GridTemplateColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvHistory" runat="server" Width="100%">
                            <table>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgHistory" runat="server" AutoGenerateColumns="false" HeaderStyle-Font-Bold="true"
                                            Width="600px" GridLines="None" AllowFilteringByColumn="true" AllowSorting="true">
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnGridCreated="radGrid_OnGridCreated" OnCommand="rgHistory_OnCommand" />
                                            </ClientSettings>
                                            <MasterTableView CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                <NoRecordsTemplate>
                                                    <div style="text-align: center">
                                                        No records to display
                                                    </div>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table id="tblCmdAction" runat="server" width="100%">
                                                        <tr>
                                                            <td style="white-space: nowrap">
                                                                <asp:Label ID="lblHistory" runat="server" Text="History" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkHisClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lnkHisClearFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkHisShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                    OnClientClick="return lnkHisShowFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgHisRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgHisRefresh_OnClientClick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridDateTimeColumn DataField="time_stamp" HeaderText="Date" ReadOnly="true"
                                                        FilterControlWidth="75%" DataType="System.DateTime" PickerType="None" AutoPostBackOnFilter="true"
                                                        SortExpression="time_stamp" FilterDateFormat="MM-dd-yyyy" UniqueName="time_stamp"
                                                        EnableTimeIndependentFiltering="true" CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy hh:mm:ss tt}">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Wrap="false" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridBoundColumn DataField="status" HeaderText="Status" FilterControlAltText="Filter status column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                        SortExpression="status" UniqueName="status">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="130px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="created_by" HeaderText="User" FilterControlAltText="Filter created_by column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="75%"
                                                        SortExpression="created_by" UniqueName="created_by">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="220px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="220px" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwVwBilDtls" runat="server" Modal="true" KeepInScreenBounds="true"
                        OnClientShow="rwVwBilDtls_OnClientShow" Behaviors="Close, Move" Width="650px"
                        VisibleStatusbar="false">
                        <ContentTemplate>
                            <table id="tblVwBilDtls" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgVwBilDtls" runat="server" HeaderStyle-Font-Bold="true" Width="620px">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgVwBilDtls_OnGridCreated" OnCommand="function(){}" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="false">
                                                <NoRecordsTemplate>
                                                    <div style="text-align: center">
                                                        No records to display
                                                    </div>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="bil_hdr_id" HeaderText="Bill #" FilterControlAltText="Filter bil_hdr_id column"
                                                        SortExpression="bil_hdr_id" UniqueName="bil_hdr_id">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="bil_typ_code" HeaderText="Type" FilterControlAltText="Filter bil_typ_code column"
                                                        SortExpression="bil_typ_code" UniqueName="bil_typ_code">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="period_start_date" HeaderText="Start Dt" FilterControlAltText="Filter period_start_date column"
                                                        SortExpression="period_start_date" UniqueName="period_start_date" DataFormatString="{0:MM-dd-yyyy}">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="period_end_date" HeaderText="End Dt" FilterControlAltText="Filter period_end_date column"
                                                        SortExpression="period_end_date" UniqueName="period_end_date" DataFormatString="{0:MM-dd-yyyy}">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="fee_code" HeaderText="Fee Code" FilterControlAltText="Filter fee_code column"
                                                        SortExpression="fee_code" UniqueName="fee_code">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="bil_amt" HeaderText="Amount" FilterControlAltText="Filter bil_amt column"
                                                        SortExpression="bil_amt" UniqueName="bil_amt">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwReconComment" runat="server" Modal="true" VisibleStatusbar="false"
                        Behaviors="Move, Close" Title="Comment">
                        <ContentTemplate>
                            <table id="tblReconComment" runat="server" width="750px">
                                <tr>
                                    <td id="tblComment" runat="server" style="padding-left: 10px">
                                        <asp:Label ID="lblReComment" runat="server" SkinID="NoBold"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
