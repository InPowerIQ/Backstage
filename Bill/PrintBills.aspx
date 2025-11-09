<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PrintBills.aspx.vb" Inherits="Bill_PrintBill" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .SmallCheckbox input
        {
            width: 18px;
            height: 10px;
        }
    </style>
</head>
<body>
    <form id="fmPrint" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPrintBill" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
<asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
<asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
<asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPrintBill" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbPrintBill" runat="server">
            <script type="text/javascript" language="javascript">

                var selFirstEvalCode = "Y";
                var browserWinHeight = "";
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    BindrgPrintBillEmptyGrid();
                }

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function rgPrintBill_OnGridCreated(sender, args) {
                    if (typeof (window.innerWidth) == 'number') {
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        browserWinHeight = document.body.clientHeight;
                    }

                    var scrollArea = $find("<%= rgPrintBill.ClientID %>").GridDataDiv;
                    var PrintBillHeight = browserWinHeight - 250;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgPrintBill.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (PrintBillHeight > dataHeight) {
                            scrollArea.style.height = dataHeight + 0 + "px";
                        }
                        else {
                            scrollArea.style.height = PrintBillHeight + "px";
                        }
                    }
                }
                window.onresize = function () {
                    rgPrintBill_OnGridCreated($find("<%= rgPrintBill.ClientID %>"), '');
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rgPrintBill_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "PageSize" || args.get_commandName() == "Page" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        BindrgPrintBill();
                    }
                }

                function BindrgPrintBill() {
                    $find("<%=ralpPrintBill.ClientID %>").show("<%=tblPrintBill.ClientID %>");
                    var rgPrintBill = $find("<%=rgPrintBill.ClientID %>").get_masterTableView();
                    var filterExpression = getFilterExpression();
                    if (rgPrintBill != null) {
                        PageMethods.GetPrintBill(rgPrintBill.get_currentPageIndex(),
                                                   rgPrintBill.get_pageSize(),
                                                   rgPrintBill.get_sortExpressions().toString(),
                                                   filterExpression,
                                                   GetPrintBillSuccess, GetPrintBillFailure);
                    }
                    else {
                        BindrgPrintBillEmptyGrid();
                    }
                    return false;

                }

                function GetPrintBillSuccess(result) {
                    var rgPrintBill = $find("<%=rgPrintBill.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgPrintBill.set_virtualItemCount(result[0].RowCount);
                            rgPrintBill.set_dataSource(result);
                            rgPrintBill.dataBind();
                            rgPrintBill_OnGridCreated($find("<%= rgPrintBill.ClientID %>"), "");
                            var billcount = rgPrintBill.get_dataItems().length;
                            var index, row;
                            if ($telerik.findElement(document, "cbPrintAll").checked == true) {
                                for (index = 0; index < billcount; index++) {
                                    row = rgPrintBill.get_dataItems()[index];
                                    if ($telerik.findElement(document, "cbPrintAll").checked == true) {
                                        document.getElementById(row.findElement("cbPrint").id).checked = true;
                                        rgPrintBill.selectItem(rgPrintBill.get_dataItems()[index].get_element());
                                    }
                                    else {
                                        $find("<%=rgPrintBill.ClientID %>").get_masterTableView().get_dataItems()[index].set_selected(false);
                                        document.getElementById(row.findElement("cbPrint").id).checked = false;
                                    }
                                }
                            }
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindrgPrintBillEmptyGrid();
                    }
                    rgPrintBill_OnGridCreated($find("<%= rgPrintBill.ClientID %>"), "");
                    $find("<%=ralpPrintBill.ClientID %>").hide("<%=tblPrintBill.ClientID %>");
                    return false;
                }

                function GetPrintBillFailure(result) {
                    $find("<%=ralpPrintBill.ClientID %>").hide("<%=tblPrintBill.ClientID %>");
                    alert(result.get_message());
                }

                function BindrgPrintBillEmptyGrid() {
                    var rgPrintBill = $find("<%=rgPrintBill.ClientID %>").get_masterTableView();
                    rgPrintBill.set_virtualItemCount(0);
                    rgPrintBill.set_dataSource(new Array());
                    rgPrintBill.dataBind();
                    rgPrintBill_OnGridCreated($find("<%= rgPrintBill.ClientID %>"), "");
                    return false;
                }

                //Clear Filter
                function lnkClearFilter_OnClientClick(sender, args) {
                    var rgPrintBill = $find("<%=rgPrintBill.ClientID%>");
                    var filterRow = $telerik.$(rgPrintBill.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "BIL_HDR_ID").value = "";
                    $telerik.findElement(filterRow[0], "GRP_NUM").value = "";
                    $telerik.findElement(filterRow[0], "NAME").value = "";
                    $telerik.findElement(filterRow[0], "REP_LOC_CODE").value = "";
                    $telerik.findElement(filterRow[0], "BILL_DATE").value = "";
                    $telerik.findControl(filterRow[0], "rcbBilRateBreak").clearSelection();
                    $telerik.findControl(filterRow[0], "rcbSummaryFlag").clearSelection();
                    $telerik.findElement(filterRow[0], "BIL_PERIOD_START_DATE").value = "";
                    $telerik.findElement(filterRow[0], "BIL_PERIOD_END_DATE").value = "";
                    $telerik.findElement(filterRow[0], "BIL_BCH_ID").value = "";
                    $find("<%=rgPrintBill.ClientID %>").get_masterTableView().get_filterExpressions().clear();
                    BindrgPrintBillEmptyGrid();
                    if ($telerik.findControl(filterRow[0], "rcbBilRateBreak").get_value() != "All") {
                        $telerik.findControl(filterRow[0], "rcbBilRateBreak").findItemByText("All").select();
                    }
                    if ($telerik.findControl(filterRow[0], "rcbSummaryFlag").get_value() != "All") {
                        $telerik.findControl(filterRow[0], "rcbSummaryFlag").findItemByText("All").select();
                    }
                    return false;
                }

                function imgRefresh_OnClientClick(sender, args) {
                    $find("<%=ralpPrintBill.ClientID %>").show("<%=tblPrintBill.ClientID %>");
                    if ($find("<%= rgPrintBill.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                        BindrgPrintBill();
                    }
                    else {
                        BindrgPrintBillEmptyGrid();
                    }
                    $find("<%=ralpPrintBill.ClientID %>").hide("<%=tblPrintBill.ClientID %>");
                    return false;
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
                    var rgPrintBill = $find("<%= rgPrintBill.ClientID %>");
                    var filterRow = $telerik.$(rgPrintBill.get_element()).find(".rgFilterRow");
                    var BIL_HDR_ID = $telerik.findElement(filterRow[0], "BIL_HDR_ID");
                    var GRP_NUM = $telerik.findElement(filterRow[0], "GRP_NUM");
                    var NAME = $telerik.findElement(filterRow[0], "NAME");
                    var REP_LOC_CODE = $telerik.findElement(filterRow[0], "REP_LOC_CODE");
                    var BILL_DATE = $telerik.findElement(filterRow[0], "BILL_DATE");
                    var rcbBilRateBreak = $telerik.findControl(filterRow[0], "rcbBilRateBreak");
                    var rcbSummaryFlag = $telerik.findControl(filterRow[0], "rcbSummaryFlag");
                    var BIL_PERIOD_START_DATE = $telerik.findElement(filterRow[0], "BIL_PERIOD_START_DATE");
                    var BIL_PERIOD_END_DATE = $telerik.findElement(filterRow[0], "BIL_PERIOD_END_DATE");
                    var BIL_BCH_ID = $telerik.findElement(filterRow[0], "BIL_BCH_ID");

                    if (rcbBilRateBreak.get_value() != "All") {
                        var RateBreak = "";
                        if (rcbBilRateBreak.get_value() == "Y") {
                            RateBreak = "Y";
                        }
                        else {
                            RateBreak = "N";
                        }
                        l_filterExpression = l_filterExpression + " AND show_rate_breakup = '" + RateBreak + "'";
                    }


                    if (rcbSummaryFlag.get_value() != "All") {
                        var SummaryFlag = "";
                        if (rcbSummaryFlag.get_value() == "Y") {
                            SummaryFlag = "Y";
                        }
                        else {
                            SummaryFlag = "N";
                        }
                        l_filterExpression = l_filterExpression + " AND show_rep_loc_summary = '" + SummaryFlag + "'";
                    }

                    if (GRP_NUM.value != "") {
                        FilterExpressionQuery = getFilterQuery("GRP_NUM", GRP_NUM.value, rgPrintBill.get_masterTableView().getColumnByUniqueName("GRP_NUM").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (BIL_HDR_ID.value != "") {
                        FilterExpressionQuery = getFilterQuery("BIL_HDR_ID", BIL_HDR_ID.value, rgPrintBill.get_masterTableView().getColumnByUniqueName("BIL_HDR_ID").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (NAME.value != "") {
                        FilterExpressionQuery = getFilterQuery("NAME", NAME.value, rgPrintBill.get_masterTableView().getColumnByUniqueName("NAME").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (BILL_DATE.value != "") {
                        FilterExpressionQuery = getFilterQuery("BILL_DATE", new Date(BILL_DATE.value.trim()).format("dd-MMM-yyyy"), rgPrintBill.get_masterTableView().getColumnByUniqueName("BILL_DATE").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (REP_LOC_CODE.value != "") {
                        FilterExpressionQuery = getFilterQuery("REP_LOC_CODE", REP_LOC_CODE.value, rgPrintBill.get_masterTableView().getColumnByUniqueName("REP_LOC_CODE").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (BIL_PERIOD_START_DATE.value != "") {
                        FilterExpressionQuery = getFilterQuery("BIL_PERIOD_START_DATE", new Date(BIL_PERIOD_START_DATE.value.trim()).format("dd-MMM-yyyy"), rgPrintBill.get_masterTableView().getColumnByUniqueName("BIL_PERIOD_START_DATE").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (BIL_PERIOD_END_DATE.value != "") {
                        FilterExpressionQuery = getFilterQuery("BIL_PERIOD_END_DATE", new Date(BIL_PERIOD_END_DATE.value.trim()).format("dd-MMM-yyyy"), rgPrintBill.get_masterTableView().getColumnByUniqueName("BIL_PERIOD_END_DATE").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (BIL_BCH_ID.value != "") {
                        FilterExpressionQuery = getFilterQuery("BIL_BCH_ID", BIL_BCH_ID.value, rgPrintBill.get_masterTableView().getColumnByUniqueName("BIL_BCH_ID").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    return l_filterExpression;
                }

                function rgPrintBill_OnRowDataBound(sender, args) {
                    var masterTableView = sender.get_masterTableView();
                    masterTableView.clearSelectedItems();
                    if ($telerik.findElement($find("<%= rgPrintBill.ClientID %>").get_element(), "cbPrintAll").checked) {
                        $telerik.findElement($find("<%= rgPrintBill.ClientID %>").get_element(), "cbPrint").checked = true;
                        masterTableView.selectItem(args.get_item().get_element());
                    }

                    if (args.get_dataItem()["BIL_HDR_ID"] == document.getElementById("<%=hfBilHdrId.ClientID %>").value && selFirstEvalCode == "Y") {
                        selFirstEvalCode = "N";
                        masterTableView.selectItem(args.get_item().get_element());
                    }

                    var cbRateFlag = args.get_item().findElement("cbRateFlag");
                    if (cbRateFlag != null) {
                        if (args.get_dataItem()["show_rate_breakup"] == "Y")
                            cbRateFlag.checked = true;
                        else
                            cbRateFlag.checked = false;
                    }

                    var cbSummaryFlag = args.get_item().findElement("cbSummaryFlag");
                    if (cbSummaryFlag != null) {
                        if (args.get_dataItem()["show_rep_loc_summary"] == "Y")
                            cbSummaryFlag.checked = true;
                        else
                            cbSummaryFlag.checked = false;
                    }

                    var cbPrint = args.get_item().findElement("cbPrint");
                    if (cbPrint != null) {
                        if (args.get_dataItem()["PRINT_BILL"] == "Y")
                            cbPrint.checked = true;
                        else
                            cbPrint.checked = false;
                    }

                    var Index = args.get_item().get_itemIndex();
                    if (args.get_item().findElement("cbPrint") != null) {
                        document.getElementById(args.get_item().findElement("cbPrint").id).setAttribute("Index", Index);
                        document.getElementById(args.get_item().findElement("cbPrint").id).setAttribute("onclick", "javascript:return cbPrint_onclick(this);");
                    }
                }


                function cbPrintAll_OnClientClicked(sender) {
                    var rgPrintBill = $find("<%= rgPrintBill.ClientID%>").get_masterTableView();
                    var billcount = rgPrintBill.get_dataItems().length;
                    var index, row;
                    for (index = 0; index < billcount; index++) {
                        row = rgPrintBill.get_dataItems()[index];
                        if (sender.checked) {
                            document.getElementById(row.findElement("cbPrint").id).checked = true;
                            rgPrintBill.selectItem(rgPrintBill.get_dataItems()[index].get_element());
                        }
                        else {
                            $find("<%=rgPrintBill.ClientID %>").get_masterTableView().get_dataItems()[index].set_selected(false);
                            document.getElementById(row.findElement("cbPrint").id).checked = false;
                        }
                    }
                    if ($find("rgPrintBill").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select Bill");
                    }
                }

                function cbPrint_onclick(sender) {
                    var Index = sender.getAttribute("Index");
                    if (sender.checked == false) {
                        $find("<%=rgPrintBill.ClientID %>").get_masterTableView().get_dataItems()[Index].set_selected(false);
                        if ($telerik.findElement(document, "cbPrintAll").checked == true)
                            $telerik.findElement(document, "cbPrintAll").checked = false;
                    }
                    else {
                        $find("<%=rgPrintBill.ClientID %>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                        sender.checked = true;
                    }

                }

                // when click view button
                function rbView_OnClientClicking(sender, args) {
                    if ($find("rgPrintBill").get_masterTableView().get_selectedItems().length != 0) {
                        $find("<%= ralpPrintBill.ClientID %>").show("<%= tblPrintBill.ClientID %>");
                        var bil_hdr_id = $find("<%= rgPrintBill.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("BIL_HDR_ID");
                        var att_id = $find("<%= rgPrintBill.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("port_att_id");
                        if (bil_hdr_id != null ) {
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.GetAttFile( "" , att_id, GetAttFileSuccess, rbPrintBillFailure);
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            var param = "+P_REP_SEL_BCH_ID=+P_BIL_HDR_ID=" + bil_hdr_id;
                                            bil_hdr_id = "";
                                            wsBackStage.GetReportFileName("employee_census_barcode", "PDF", param, RunReportSuccess, RunReportFailure);
                                        }
                                    }
                                }
                            }
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    var param = "+P_REP_SEL_BCH_ID=+P_BIL_HDR_ID=" + bil_hdr_id;
                                    bil_hdr_id = "";
                                    wsBackStage.GetReportFileName("employee_census_barcode", "PDF", param, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                     PageMethods.GetAttFile( "" , att_id, GetAttFileSuccess, rbPrintBillFailure);
                                }
                            }
                            args.set_cancel(true);
                          }
                        }
                        else {
                            alert("Please select Bill");
                            return false;
                    }
                }

                function GetAttFileSuccess(result) {
                    var paramlist = "";
                    if (result.split("~")[0] == "SUCCESS") {
                        if (result.split("~")[1] != "") {
                            paramlist = result.split("~")[1];
                            PageMethods.RunBillReports(paramlist, RunReportSuccess, RunReportFailure);
                        }
                    }
                    else {
                        $find("<%=ralpPrintBill.ClientID %>").hide("<%=tblPrintBill.ClientID %>");
                        alert(result.split("~")[1]);
                        return false;
                    }
                }


                // For Print Button
                function rbPrint_OnClientClicked(sender, args) {
                        var rgPrintBill = $find("<%= rgPrintBill.ClientID %>").get_masterTableView();
                        var filterExpression = getFilterExpression();
                        var bil_hdr_id = "";
                     if ($telerik.findElement(document, "cbPrintAll").checked == true) {
                            $find("<%=ralpPrintBill.ClientID %>").show("<%=tblPrintBill.ClientID %>");
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {               
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.rbPrintBill(bil_hdr_id, "ALL", filterExpression, rbRepSelSuccess, rbPrintBillFailure);
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            PageMethods.rbPrintBill(bil_hdr_id, "ALL", filterExpression, rbPrintBillSuccess, rbPrintBillFailure);
                                        }
                                    }
                                }
                            }
                            else{
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    PageMethods.rbPrintBill(bil_hdr_id, "ALL", filterExpression, rbPrintBillSuccess, rbPrintBillFailure);
                                }
                                else {
                                    PageMethods.rbPrintBill(bil_hdr_id, "ALL", filterExpression, rbRepSelSuccess, rbPrintBillFailure);
                                }
                            }
                        }
                        else {
                            var billcount = rgPrintBill.get_dataItems().length;
                            var index, row;
                            for (index = 0; index < billcount; index++) {
                                row = rgPrintBill.get_dataItems()[index];
                                if (document.getElementById(row.findElement("cbPrint").id).checked == true) {
                                    if (bil_hdr_id == "") {
                                        bil_hdr_id = row.get_dataItem().BIL_HDR_ID;
                                    }
                                    else {
                                        bil_hdr_id = bil_hdr_id + "," + row.get_dataItem().BIL_HDR_ID;
                                    }
                                }
                            }
                            if (bil_hdr_id == "") {
                                alert("Please select Bill");
                                return false;
                            }
                            else {
                                $find("<%=ralpPrintBill.ClientID %>").show("<%=tblPrintBill.ClientID %>");
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {               
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                PageMethods.rbPrintBill(bil_hdr_id, "", filterExpression, rbRepSelSuccess, rbPrintBillFailure);
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                PageMethods.rbPrintBill(bil_hdr_id, "", filterExpression, rbPrintBillSuccess, rbPrintBillFailure);
                                            }
                                        }
                                    }
                                }
                                else{
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        PageMethods.rbPrintBill(bil_hdr_id, "", filterExpression, rbPrintBillSuccess, rbPrintBillFailure);
                                    }
                                    else {
                                        PageMethods.rbPrintBill(bil_hdr_id, "", filterExpression, rbRepSelSuccess, rbPrintBillFailure);
                                    }
                                }
                                
                          }
                        }   
                        return false;
                 }

                function rbRepSelSuccess(Result) {
                   if (Result.split("~")[0] == "SUCCESS") {
                        PageMethods.GetAttFile(Result.split("~")[1], "" , GetBillSuccess, RunReportFailure);
                   }
                   else {
                        $find("<%= ralpPrintBill.ClientID %>").hide("<%= tblPrintBill.ClientID %>");
                        alert(Result.split("~")[1]);
                        return false;
                   }
                }

                function rbPrintBillSuccess(Result) {
                   if (Result.split("~")[0] == "SUCCESS") {
                        if (Result.split("~")[1] != null) {
                            var paramlist = "+P_REP_SEL_BCH_ID=" + Result.split("~")[1] + "+P_BIL_HDR_ID="
                            wsBackStage.GetReportFileName("employee_census_barcode", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                        }
                    }
                   else {
                       $find("<%= ralpPrintBill.ClientID %>").hide("<%= tblPrintBill.ClientID %>");
                       alert(Result.split("~")[1]);
                       return false;
                   }
                }

                function rbPrintBillFailure(Result) {
                    $find("<%= ralpPrintBill.ClientID %>").hide("<%= tblPrintBill.ClientID %>");
                    alert(Result.get_message());
                }

                function GetBillSuccess(result) {
                    var paramlist = "";
                    if (result.split("~")[0] == "SUCCESS") {
                            paramlist = result.split("~")[1];
                            PageMethods.RunBillReports(paramlist, RunReportSuccess, RunReportFailure);
                    }
                    else {
                            $find("<%=ralpPrintBill.ClientID %>").hide("<%=tblPrintBill.ClientID %>");
                            alert(result.split("~")[1]);
                            return false;
                    }
                }

                function RunReportSuccess(retval) {
                    $find("<%= ralpPrintBill.ClientID %>").hide("<%= tblPrintBill.ClientID %>");
                    if (retval.split("|")[0] == "SUCCESS") {
                        BindrgPrintBill();
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                    }
                    $find("<%= ralpPrintBill.ClientID %>").hide("<%= tblPrintBill.ClientID %>");

                }

                function RunReportFailure(retval) {
                    $find("<%= ralpPrintBill.ClientID %>").hide("<%= tblPrintBill.ClientID %>");
                    alert(retval.get_message());
                }

                //To get record
                function rbGetRecord_OnClientClicking(sender, args) {
                    var rgPrintBill = $find("<%= rgPrintBill.ClientID %>");
                    $telerik.findElement($find("<%= rgPrintBill.ClientID %>").get_element(), "cbPrintAll").checked = false;
                    var filterRow = $telerik.$(rgPrintBill.get_element()).find(".rgFilterRow");
                    var BilHdrId = $telerik.findElement(filterRow[0], "BIL_HDR_ID");
                    var Group = $telerik.findElement(filterRow[0], "GRP_NUM");
                    var Name = $telerik.findElement(filterRow[0], "NAME");
                    var Location = $telerik.findElement(filterRow[0], "REP_LOC_CODE");
                    var BillDate = $telerik.findElement(filterRow[0], "BILL_DATE");
                    var RateBreak = $telerik.findControl(filterRow[0], "rcbBilRateBreak");
                    var DeptSummary = $telerik.findControl(filterRow[0], "rcbSummaryFlag");
                    var PeriodStartDate = $telerik.findElement(filterRow[0], "BIL_PERIOD_START_DATE");
                    var PeriodEndDate = $telerik.findElement(filterRow[0], "BIL_PERIOD_END_DATE");
                    var BilBchId = $telerik.findElement(filterRow[0], "BIL_BCH_ID");

                    if (BilHdrId.value == "" && Group.value == "" && Name.value == "" && Location.value == "" && BillDate.value == "" && RateBreak.get_value() == "All" && DeptSummary.get_value() == "All" && PeriodStartDate.value == "" && PeriodEndDate.value == "" && BilBchId.value == "") {
                        alert("Please enter any one filter criteria.");
                        args.set_cancel(true);
                    }
                    else {
                        BindrgPrintBill();
                    }
                    return false;
                }

                function gridKeyDown(evt) {
                    if (evt.keyCode == 119) {
                        evt.preventDefault();
                        document.activeElement.blur();
                        setTimeout(function () { rbGetRecord.click(); }, 50);
                        return false;
                    }
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPrintBill" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadButton ID="rbGetRecord" runat="server" Text="Get Record (F8)" OnClientClicking="rbGetRecord_OnClientClicking"
                        AutoPostBack="false">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfBilHdrId" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPrintBill" runat="server" AutoGenerateColumns="False" AllowMultiRowSelection="true"
                        AllowPaging="true" AllowSorting="true" GridLines="None" TabIndex="1" HeaderStyle-HorizontalAlign="Center"
                        HeaderStyle-Font-Bold="true" AllowFilteringByColumn="True" OnkeyDown="gridKeyDown(event);"
                        PageSize="50">
                        <ClientSettings>
                            <Selecting AllowRowSelect="True" />
                            <ClientEvents OnGridCreated="rgPrintBill_OnGridCreated" OnCommand="rgPrintBill_OnCommand"
                                OnRowDataBound="rgPrintBill_OnRowDataBound" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" Width="100%" AllowMultiColumnSorting="true"
                            ClientDataKeyNames="BIL_HDR_ID,GRP_NUM,NAME,REP_LOC_CODE,BILL_DATE,BIL_RATE_BREAK,REP_LOC_SUMMARY_FLAG,BIL_PERIOD_START_DATE,BIL_PERIOD_END_DATE, port_att_id"
                            CommandItemDisplay="Top">
                            <CommandItemTemplate>
                                <table id="tblCmdItmTem" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblSelFilter" runat="server" Text="Print Bill" Style="white-space: nowrap"
                                                Width="200px" Font-Bold="false" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td align="right" style="padding-right: 12px;" width="70px">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <NoRecordsTemplate>
                                No records to display
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="BIL_HDR_ID" FilterControlAltText="Filter BIL_HDR_ID column"
                                    CurrentFilterFunction="EqualTo" DataType="System.Int32" HeaderText="Bill Num"
                                    SortExpression="BIL_HDR_ID" FilterControlWidth="65%" UniqueName="BIL_HDR_ID"
                                    AutoPostBackOnFilter="false">
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="12%" Wrap="false" />
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="12%" Wrap="false"
                                        Font-Bold="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                    HeaderText="Group" SortExpression="GRP_NUM" FilterControlWidth="74%" UniqueName="GRP_NUM"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                    HeaderText="Name" SortExpression="NAME" FilterControlWidth="85%" UniqueName="NAME"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25%" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="REP_LOC_CODE" FilterControlAltText="Filter REP_LOC_CODE column"
                                    HeaderText="Location" SortExpression="REP_LOC_CODE" FilterControlWidth="65%"
                                    UniqueName="REP_LOC_CODE" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="13%" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="13%" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField="BILL_DATE" HeaderText="Bill Date" FilterControlAltText="Filter BILL_DATE column"
                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="70%" HeaderStyle-Width="12%"
                                    DataType="System.DateTime" PickerType="None" SortExpression="BILL_DATE" AutoPostBackOnFilter="false"
                                    FilterDateFormat="MM-dd-yyyy" UniqueName="BILL_DATE" ItemStyle-HorizontalAlign="Center"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Width="12%" ReadOnly="true" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false"
                                    CurrentFilterFunction="EqualTo">
                                </telerik:GridDateTimeColumn>
                                 <telerik:GridBoundColumn DataField="BIL_BCH_ID" FilterControlAltText="Filter BIL_BCH_ID column"
                                    CurrentFilterFunction="EqualTo" DataType="System.Int32" HeaderText="Batch#"
                                    SortExpression="BIL_BCH_ID" FilterControlWidth="65%" UniqueName="BIL_BCH_ID"
                                    AutoPostBackOnFilter="false">
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="12%" Wrap="false" />
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="12%" Wrap="false"
                                        Font-Bold="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="PRINT_BILL" FilterControlAltText="Filter PRINT_BILL column"
                                    AllowFiltering="false" HeaderText="Print?" SortExpression="PRINT_BILL" UniqueName="PRINT_BILL"
                                    AutoPostBackOnFilter="false" AllowSorting="false" CurrentFilterFunction="StartsWith"
                                    FilterControlWidth="100%">
                                    <HeaderTemplate>
                                        <asp:Label ID="lblPrint" Text="Print?" runat="server">
                                        </asp:Label>
                                        <asp:CheckBox ID="cbPrintAll" runat="server" Checked="false" onclick="return cbPrintAll_OnClientClicked(this);"
                                            CssClass="SmallCheckbox" />
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbPrint" runat="server" onclick="return cbPrint_onclick(this);"
                                            CssClass="SmallCheckbox" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="8%" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" Width="8%" VerticalAlign="Top" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BIL_RATE_BREAK" FilterControlAltText="Filter BIL_RATE_BREAK column"
                                    HeaderText="Rate Break?" SortExpression="BIL_RATE_BREAK" CurrentFilterFunction="StartsWith"
                                    UniqueName="BIL_RATE_BREAK" AutoPostBackOnFilter="false" FilterControlWidth="70%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbBilRateBreak" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("BIL_RATE_BREAK").CurrentFilterValue %>'
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbRateFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="13%" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" Width="13%" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="REP_LOC_SUMMARY_FLAG" FilterControlAltText="Filter REP_LOC_SUMMARY_FLAG column"
                                    HeaderText="Dept Summary?" SortExpression="REP_LOC_SUMMARY_FLAG" CurrentFilterFunction="StartsWith"
                                    UniqueName="REP_LOC_SUMMARY_FLAG" AutoPostBackOnFilter="false" FilterControlWidth="70%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbSummaryFlag" runat="server" Width="60%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("REP_LOC_SUMMARY_FLAG").CurrentFilterValue %>'
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbSummaryFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="16%" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" Width="16%" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridDateTimeColumn DataField="BIL_PERIOD_START_DATE" HeaderText="Period Start Date"
                                    FilterDateFormat="MM-dd-yyyy" FilterControlAltText="Filter BIL_PERIOD_END_DATE column"
                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="75%" HeaderStyle-Width="18%"
                                    DataType="System.DateTime" PickerType="None" SortExpression="BIL_PERIOD_START_DATE"
                                    AutoPostBackOnFilter="false" UniqueName="BIL_PERIOD_START_DATE" ItemStyle-HorizontalAlign="Center"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Width="18%" ReadOnly="true" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false"
                                    CurrentFilterFunction="EqualTo">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="BIL_PERIOD_END_DATE" HeaderText="Period End Date"
                                    FilterControlAltText="Filter BIL_PERIOD_END_DATE column" DataFormatString="{0:MM-dd-yyyy}"
                                    FilterControlWidth="75%" HeaderStyle-Width="18%" DataType="System.DateTime" PickerType="None"
                                    SortExpression="BIL_PERIOD_END_DATE" AutoPostBackOnFilter="false" FilterDateFormat="MM-dd-yyyy"
                                    UniqueName="BIL_PERIOD_END_DATE" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Width="18%" ReadOnly="true" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                    HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false" CurrentFilterFunction="EqualTo">
                                </telerik:GridDateTimeColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" style="padding-left: 500px">
                                <telerik:RadButton ID="rbView" Width="120px" Text="View" runat="server" AutoPostBack="false"
                                    OnClientClicking="rbView_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                            <td valign="top" style="padding-left: 30px">
                                <telerik:RadButton ID="rbPrint" Width="120px" Text="Print" runat="server" AutoPostBack="false"
                                    OnClientClicked="rbPrint_OnClientClicked">
                                </telerik:RadButton>
                            </td>                        
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
