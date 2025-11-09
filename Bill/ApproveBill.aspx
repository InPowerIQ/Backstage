<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ApproveBill.aspx.vb" Inherits="Bill_ApproveBill" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .SmallCheckbox input {
            width: 18px;
            height: 10px;
        }
    </style>
</head>
<body>
    <form id="frmApproveBill" runat="server">
        <telerik:RadScriptManager ID="rsmApproveBill" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpApproveBill" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramApproveBill" runat="server">
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbApproveBill" runat="server">
            <script type="text/javascript">

                var selFirstEvalCode = "Y";
                var browserWinHeight = "";
                var grp_num, approve_pending_flag, bil_hdr_id, rep_loc_code, bil_period_start_date, bil_period_end_date, memo;

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    BindrgApproveBillEmptyGrid();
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


                function rgApproveBill_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var editedIndex = args.get_commandArgument();
                    var selectedItemIndex = "";
                    if (args.get_commandName() == "PageSize" || args.get_commandName() == "Page" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        BindrgApproveBill();
                    }
                    if (args.get_commandName() == "Edit") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfBilHdrId.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("BIL_HDR_ID");
                        document.getElementById("<%= cbPend.ClientID%>").checked = (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("APPROVAL_PENDING_FLAG")) == "Y" ? true : false;
                        $telerik.findControl(document, "rtbMemo").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("MEMO"));
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("APPROVAL_PENDING_FLAG") == "Y")
                            $telerik.findElement(document, "cbPend").checked = true;
                        else
                            $telerik.findElement(document, "cbPend").checked = false;
                        $find("<%= rwApproveBill.ClientID%>").set_title("Edit Bill: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("BIL_HDR_ID"));
                        $find("<%=rwApproveBill.ClientID %>").show();
                        $telerik.findElement(document, "cbPend").focus();
                    }
                }


                function rgApproveBill_OnGridCreated(sender, args) {
                    if (typeof (window.innerWidth) == 'number') {
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        browserWinHeight = document.body.clientHeight;
                    }

                    var scrollArea = sender.GridDataDiv;
                    var GenerateBillHeight = browserWinHeight - 250;
                    if (scrollArea != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (GenerateBillHeight > dataHeight) {
                            scrollArea.style.height = dataHeight + 0 + "px";
                        }
                        else {
                            scrollArea.style.height = GenerateBillHeight + "px";
                        }
                    }
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
                window.onresize = function () {
                    rgApproveBill_OnGridCreated($find("<%= rgApproveBill.ClientID%>"), '');
                }

                // To Bind Grid
                function BindrgApproveBill() {
                    $find("<%=ralpApproveBill.ClientID %>").show("<%=tblApproveBill.ClientID %>");
                    var rgApproveBill = $find("<%=rgApproveBill.ClientID %>").get_masterTableView();
                    var filterExpression = getFilterExpression();
                    if (rgApproveBill != null) {
                        PageMethods.GetApproveBill(rgApproveBill.get_currentPageIndex(),
                            rgApproveBill.get_pageSize(),
                            rgApproveBill.get_sortExpressions().toString(),
                            filterExpression,
                            GetApproveBillSuccess, GetApproveBillFailure);
                    }
                    else {
                        BindrgApproveBillEmptyGrid();
                    }
                    return false;
                }

                function GetApproveBillSuccess(result) {
                    var rgApproveBill = $find("<%= rgApproveBill.ClientID%>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgApproveBill.set_virtualItemCount(result[0].RowCount);
                            rgApproveBill.set_dataSource(result);
                            rgApproveBill.dataBind();
                            rgApproveBill_OnGridCreated($find("<%= rgApproveBill.ClientID%>"), '');
                            var billcount = rgApproveBill.get_dataItems().length;
                            if ($telerik.findElement(document, "cbSelectAll").checked == true) {
                                for (var index = 0; index < billcount; index++) {
                                    var row = rgApproveBill.get_dataItems()[index];
                                    if ($telerik.findElement(document, "cbSelectAll").checked == true) {
                                        if (document.getElementById(row.findElement("cbPendFlag").id).checked == false) {
                                            document.getElementById(row.findElement("cbApprove").id).checked = true;
                                            rgApproveBill.selectItem(rgApproveBill.get_dataItems()[index].get_element());
                                        }
                                        else {
                                            document.getElementById(row.findElement("cbApprove").id).checked = false;
                                        }
                                    }
                                    else {
                                        rgApproveBill.get_dataItems()[index].set_selected(false);
                                        document.getElementById(row.findElement("cbApprove").id).checked = false;
                                    }
                                }
                            }
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindrgApproveBillEmptyGrid();
                    }
                    rgApproveBill_OnGridCreated($find("<%= rgApproveBill.ClientID %>"), '');
                    $find("<%=ralpApproveBill.ClientID %>").hide("<%=tblApproveBill.ClientID %>");
                    return false;
                }


                function GetApproveBillFailure(result) {
                    $find('<%= ralpApproveBill.ClientID %>').hide('<%= tblApproveBill.ClientID %>');
                    alert(result.get_message());
                }

                //Empty Grid
                function BindrgApproveBillEmptyGrid() {
                    var rgApproveBill = $find("<%=rgApproveBill.ClientID %>").get_masterTableView();
                    rgApproveBill.set_virtualItemCount(0);
                    rgApproveBill.set_dataSource(new Array());
                    rgApproveBill.dataBind();
                    rgApproveBill_OnGridCreated($find("<%= rgApproveBill.ClientID %>"), "");
                    return false;
                }

                function imgRefresh_OnClientClick(sender, args) {
                    if ($find("<%= rgApproveBill.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                        BindrgApproveBill();
                    }
                    else {
                        BindrgApproveBillEmptyGrid();
                    }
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
                    var rgApproveBill = $find("<%=rgApproveBill.ClientID %>");
                    var filterRow = $telerik.$(rgApproveBill.get_element()).find(".rgFilterRow");
                    grp_num = $telerik.findElement(filterRow[0], "GRP_NUM");
                    var rcbPendFlag = $telerik.findControl(filterRow[0], "rcbPendFlag");
                    bil_hdr_id = $telerik.findElement(filterRow[0], "BIL_HDR_ID");
                    rep_loc_code = $telerik.findElement(filterRow[0], "REP_LOC_CODE");
                    bil_period_start_date = $telerik.findElement(filterRow[0], "BIL_PERIOD_START_DATE");
                    bil_period_end_date = $telerik.findElement(filterRow[0], "BIL_PERIOD_END_DATE");
                    memo = $telerik.findElement(filterRow[0], "MEMO");

                    if (rcbPendFlag.get_value() != "All") {
                        var PendFlag = "";
                        if (rcbPendFlag.get_value() == "Y") {
                            PendFlag = "Y";
                        }
                        else {
                            PendFlag = "N";
                        }
                        l_filterExpression = l_filterExpression + " AND APPROVAL_PENDING_FLAG = '" + PendFlag + "'";
                    }

                    if (grp_num.value != "") {
                        FilterExpressionQuery = getFilterQuery("grp_num", grp_num.value, rgApproveBill.get_masterTableView().getColumnByUniqueName("GRP_NUM").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (bil_hdr_id.value != "") {
                        FilterExpressionQuery = getFilterQuery("bil_hdr_id", bil_hdr_id.value, rgApproveBill.get_masterTableView().getColumnByUniqueName("BIL_HDR_ID").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (rep_loc_code.value != "") {
                        FilterExpressionQuery = getFilterQuery("rep_loc_code", rep_loc_code.value, rgApproveBill.get_masterTableView().getColumnByUniqueName("REP_LOC_CODE").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (bil_period_start_date.value != "") {
                        FilterExpressionQuery = getFilterQuery("bil_period_start_date", new Date(bil_period_start_date.value.trim()).format("dd-MMM-yyyy"), rgApproveBill.get_masterTableView().getColumnByUniqueName("BIL_PERIOD_START_DATE").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (bil_period_end_date.value != "") {
                        FilterExpressionQuery = getFilterQuery("bil_period_end_date", new Date(bil_period_end_date.value.trim()).format("dd-MMM-yyyy"), rgApproveBill.get_masterTableView().getColumnByUniqueName("BIL_PERIOD_END_DATE").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (memo.value != "") {
                        FilterExpressionQuery = getFilterQuery("memo", memo.value, rgApproveBill.get_masterTableView().getColumnByUniqueName("MEMO").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    return l_filterExpression;
                }


                function rgApproveBill_OnRowDataBound(sender, args) {

                    var masterTableView = sender.get_masterTableView();
                    sender.get_masterTableView().clearSelectedItems();
                    if ($telerik.findElement($find("<%= rgApproveBill.ClientID %>").get_element(), "cbSelectAll").checked) {
                        if (args.get_dataItem()["APPROVAL_PENDING_FLAG"] == "Y") {
                            $telerik.findElement($find("<%= rgApproveBill.ClientID %>").get_element(), "cbApprove").checked = false;
                            masterTableView.selectItem(args.get_item().get_element());
                        }
                    }
                    if (args.get_item().findElement("cbSelectAll") != null) {
                        document.getElementById(args.get_item().findElement("cbSelectAll").id).setAttribute("bil_hdr_id", args.get_dataItem()["BIL_HDR_ID"]);
                        document.getElementById(args.get_item().findElement("cbSelectAll").id).setAttribute("RowCount", args.get_dataItem()["RowCount"]);
                        document.getElementById(args.get_item().findElement("cbSelectAll").id).setAttribute("onclick", "javascript:return cbSelect_onclick(this);");
                    }
                    if (args.get_dataItem()["BIL_HDR_ID"] == document.getElementById("<%=hfBilHdrId.ClientID %>").value && selFirstEvalCode == "Y") {
                        selFirstEvalCode = "N";
                        var masterTableView = sender.get_masterTableView();
                        masterTableView.selectItem(args.get_item().get_element());
                    }
                    var cbPendFlag = args.get_item().findElement("cbPendFlag");
                    if (cbPendFlag != null) {
                        if (args.get_dataItem()["APPROVAL_PENDING_FLAG"] == "Y")
                            cbPendFlag.checked = true;
                        else
                            cbPendFlag.checked = false;
                    }
                    var cbApprove = args.get_item().findElement("cbApprove");
                    if (cbApprove != null) {
                        if (args.get_dataItem()["SELECT_BILL"] == "Y")
                            cbApprove.checked = true;
                        else
                            cbApprove.checked = false;
                    }
                    var cbRateFlag = args.get_item().findElement("cbRateFlag");
                    if (cbRateFlag != null) {
                        cbRateFlag.checked = false;
                    }
                    var Index = args.get_item().get_itemIndex();
                    if (args.get_item().findElement("cbApprove") != null) {
                        document.getElementById(args.get_item().findElement("cbApprove").id).setAttribute("Index", Index);
                        document.getElementById(args.get_item().findElement("cbApprove").id).setAttribute("onclick", "javascript:return cbApprove_onclick(this);");
                    }
                }

                // Validation for when check Pend? 
                function cbPendFlag_onclick(sender, args) {
                    if (sender.checked) {
                        var masterTableView = $find("<% = rgApproveBill.ClientID %>").get_masterTableView();
                        var selectedRows = masterTableView.get_selectedItems();
                        var cbApprove = $telerik.findElement(selectedRows[0].get_element(), "cbApprove").checked;
                        if (cbApprove == true) {
                            sender.checked = false
                            alert("Operation not allowed.  This bill is selected for approval.");
                        }
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }


                // To click SelectAll CheckBox
                function cbSelect_onclick(sender) {
                    var bil_hdr_id = sender.getAttribute("BIL_HDR_ID");
                    var RowCount = sender.getAttribute("RowCount");
                    var rgApproveBill = $find("<%= rgApproveBill.ClientID%>").get_masterTableView();
                    var billcount = rgApproveBill.get_dataItems().length;
                    for (var index = 0; index < billcount; index++) {
                        var row = rgApproveBill.get_dataItems()[index];
                        if (sender.checked == true) {
                            if (document.getElementById(row.findElement("cbPendFlag").id).checked == true) {
                                sender.checked == false;
                                row.set_selected(true);
                            }
                        }
                    }
                    if ($find("rgApproveBill").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select Bill");
                    }

                    $find('<%= ralpApproveBill.ClientID %>').hide('<%= tblApproveBill.ClientID %>');
                }

                function cbSelectAll_OnClientClicked(sender) {
                    var rgApproveBill = $find("<%= rgApproveBill.ClientID%>").get_masterTableView();
                    var billcount = rgApproveBill.get_dataItems().length;
                    for (var index = 0; index < billcount; index++) {
                        var row = rgApproveBill.get_dataItems()[index];
                        if (sender.checked) {
                            if (document.getElementById(row.findElement("cbPendFlag").id).checked == false) {
                                document.getElementById(row.findElement("cbApprove").id).checked = true;
                                rgApproveBill.selectItem(rgApproveBill.get_dataItems()[index].get_element());
                            }
                            else {
                                document.getElementById(row.findElement("cbApprove").id).checked = false;
                            }
                        }
                        else {
                            rgApproveBill.get_dataItems()[index].set_selected(false);
                            document.getElementById(row.findElement("cbApprove").id).checked = false;
                        }
                    }
                    if ($find("rgApproveBill").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select Bill");
                    }

                }

                // Validation for when check Approve? check box
                function cbApprove_onclick(sender) {
                    var Index = sender.getAttribute("Index");
                    if (sender.checked) {
                        if (document.getElementById(sender.id.replace("cbApprove", "cbPendFlag")).checked) {
                            sender.checked = false;
                            alert("Pending bill.  Can not select bill for approval.");
                        }
                        else {
                            $find("<%=rgApproveBill.ClientID %>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                        }
                    }
                    else {
                        $find("<%=rgApproveBill.ClientID %>").get_masterTableView().get_dataItems()[Index].set_selected(false);
                        if ($telerik.findElement(document, "cbSelectAll").checked == true)
                            $telerik.findElement(document, "cbSelectAll").checked = false;
                    }
                }

                function cbRateFlag_onclick(sender) {
                    var rgApproveBill = $find("<%= rgApproveBill.ClientID%>").get_masterTableView();
                    if (sender.checked)
                        document.getElementById("<%= hfRateFlag.ClientID %>").value = "Y";
                    else
                        document.getElementById("<%= hfRateFlag.ClientID %>").value = "N";
                }


                // when click Approve Button
                function rbApprove_OnClientClicked(sender, args) {
                    var rgApproveBill = $find("<%= rgApproveBill.ClientID %>").get_masterTableView();
                    var filterExpression = getFilterExpression();
                    var bil_hdr_id = "";
                    if ($telerik.findElement(document, "cbSelectAll").checked == true) {
                        $find("<%= ralpApproveBill.ClientID %>").show("<%= tblApproveBill.ClientID %>");
                        PageMethods.GeneraterbApprove(bil_hdr_id, "ALL", filterExpression, GeneraterbApproveSuccess, GetApproveBillFailure);
                    }
                    else {
                        var billcount = rgApproveBill.get_dataItems().length;
                        for (var index = 0; index < billcount; index++) {
                            var row = rgApproveBill.get_dataItems()[index];
                            if (document.getElementById(row.findElement("cbApprove").id).checked == true) {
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
                            $find("<%= ralpApproveBill.ClientID %>").show("<%= tblApproveBill.ClientID %>");
                            PageMethods.GeneraterbApprove(bil_hdr_id, "", filterExpression, GeneraterbApproveSuccess, GetApproveBillFailure);

                        }
                    }
                    return false;
                }


                function GeneraterbApproveSuccess(result) {
                    if (result.split("_")[0] == "SUCCESS") {
                        $find("<%=rwApproveBill.ClientID %>").close();
                        $find("<%=ralpApproveBill.ClientID %>").hide("<%=tblApproveBill.ClientID %>");
                        alert("Approved the Selected Bill(s) Successfully");
                        BindrgApproveBill();
                        return false;
                    }
                    else {
                        alert(result.split("_")[1]);
                    }
                    $find("<%=ralpApproveBill.ClientID %>").hide("<%=tblApproveBill.ClientID %>");
                }


                // To Click View Button
                function rbView_OnClientClicking(sender, args) { 
                    if ($find("<%= rgApproveBill.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        $find('<%= ralpApproveBill.ClientID %>').show('<%= tblApproveBill.ClientID%>');
                        if (document.getElementById("<%= hfRateFlag.ClientID %>").value == "") {
                            document.getElementById("<%= hfRateFlag.ClientID %>").value = "N"
                        }
                        if (document.getElementById("<%= hfRateFlag.ClientID %>").value != "") {
                            var bil_hdr_id = $find("<%= rgApproveBill.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("BIL_HDR_ID");
                            var paramlist = "";
                            var buttonType = "";
                            if (bil_hdr_id != null) {
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                buttonType = "TRDX";
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                buttonType = "RDF";
                                            }
                                            break;
                                        }
                                    }
                                }
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "Y") {
                                        buttonType = "TRDX"
                                    }
                                    else if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        buttonType = "RDF"
                                    }
                                }

                                if (buttonType == "TRDX") {
                                    PageMethods.GetBillDetRepLocId(bil_hdr_id, GetBillDetRepLocSuccess, RunReportFailure);
                                }
                                else if (buttonType == "RDF") {
                                    paramlist = "+P_BIL_HDR_ID=" + bil_hdr_id +
                                        "+P_SHOW_RATE_BREAKUP=" + document.getElementById("<%= hfRateFlag.ClientID %>").value;
                                    wsBackStage.GetReportFileName("employee_census", "PDF", paramlist, FileRunReportSuccess, RunReportFailure);
                                }                           
                                args.set_cancel(true);
                            }
                            else {
                                alert("Please select Bill");
                                args.set_cancel(true);
                            }
                        }
                    }
                    else {
                        alert("Please select Bill");
                        args.set_cancel(true);
                    }

                }

                function GetBillDetRepLocSuccess(result) {
                    var masterTableView = $find("<%= rgApproveBill.ClientID%>").get_masterTableView();
                    var reportName = "";
                    var paramlist = "";
                    var rep_add_id = result.split("^")[0];
                    for (var i = 0; i < rep_add_id.split("|").length; i++) {
                        if (result.split("^")[1] == "") {
                            reportName = "BillingStatementSummary";
                            if (paramlist == "") {
                                paramlist = "+P_BIL_HDR_ID=" + masterTableView.get_selectedItems()[0].getDataKeyValue("BIL_HDR_ID") +
                                    "+P_SHOW_RATE_BREAKUP=" + document.getElementById("<%= hfRateFlag.ClientID %>").value + "+P_ADD_ID=" + rep_add_id.split("|")[i];
                            }
                            else {
                                paramlist = paramlist + "^" + "+P_BIL_HDR_ID=" + masterTableView.get_selectedItems()[0].getDataKeyValue("BIL_HDR_ID") +
                                    "+P_SHOW_RATE_BREAKUP=" + document.getElementById("<%= hfRateFlag.ClientID %>").value + "+P_ADD_ID=" + rep_add_id.split("|")[i];
                            }
                        }
                        else {
                            reportName = "BillingStatementSummary|BillingStatementDetails";
                            if (paramlist == "") {
                                paramlist = "+P_BIL_HDR_ID=" + masterTableView.get_selectedItems()[0].getDataKeyValue("BIL_HDR_ID") +
                                    "+P_SHOW_RATE_BREAKUP=" + document.getElementById("<%= hfRateFlag.ClientID %>").value + "+P_ADD_ID=" + rep_add_id.split("|")[i] + "|" + result.split("^")[1];
                            }
                            else {
                                paramlist = paramlist + "^" + "+P_BIL_HDR_ID=" + masterTableView.get_selectedItems()[0].getDataKeyValue("BIL_HDR_ID") +
                                    "+P_SHOW_RATE_BREAKUP=" + document.getElementById("<%= hfRateFlag.ClientID %>").value + "+P_ADD_ID=" + rep_add_id.split("|")[i] + "|" + result.split("^")[1];
                            }
                        }
                    }
                    PageMethods.RunBillReports(paramlist, reportName, "PDF", FileRunReportSuccess, RunReportFailure);
                }

                function FileRunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    $find('<%= ralpApproveBill.ClientID %>').hide('<%= tblApproveBill.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpApproveBill.ClientID %>').hide('<%= tblApproveBill.ClientID %>');
                    alert(retval.get_message());
                }

                // Restrict Enter Key
                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }


                // To GetRecord 
                function rbGetRecord_OnClientClicking(sender, args) {
                    var rgApproveBill = $find("<%=rgApproveBill.ClientID%>");
                    $telerik.findElement($find("<%= rgApproveBill.ClientID %>").get_element(), "cbSelectAll").checked = false;
                    var filterRow = $telerik.$(rgApproveBill.get_element()).find(".rgFilterRow");
                    grp_num = $telerik.findElement(filterRow[0], "GRP_NUM");
                    approve_pending_flag = $telerik.findControl(filterRow[0], "rcbPendFlag");
                    bil_hdr_id = $telerik.findElement(filterRow[0], "BIL_HDR_ID");
                    rep_loc_code = $telerik.findElement(filterRow[0], "REP_LOC_CODE");
                    bil_period_start_date = $telerik.findElement(filterRow[0], "BIL_PERIOD_START_DATE");
                    bil_period_end_date = $telerik.findElement(filterRow[0], "BIL_PERIOD_END_DATE");
                    memo = $telerik.findElement(filterRow[0], "MEMO");
                    if (approve_pending_flag.get_value() == "All" && grp_num.value == "" && bil_hdr_id.value == "" && rep_loc_code.value == "" && bil_period_start_date.value == "" && bil_period_end_date.value == "" && memo.value == "") {
                        alert("Please enter any one filter criteria.");
                        args.set_cancel(true);
                    }
                    else {
                        BindrgApproveBill();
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

                //Clear Filter
                function lnkClearFilter_OnClientClick(sender, args) {
                    var rgApproveBill = $find("<%=rgApproveBill.ClientID%>");
                    var filterRow = $telerik.$(rgApproveBill.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "GRP_NUM").value = "";
                    $telerik.findControl(filterRow[0], "rcbPendFlag").clearSelection();
                    $telerik.findElement(filterRow[0], "BIL_HDR_ID").value = "";
                    $telerik.findElement(filterRow[0], "REP_LOC_CODE").value = "";
                    $telerik.findElement(filterRow[0], "BIL_PERIOD_START_DATE").value = "";
                    $telerik.findElement(filterRow[0], "BIL_PERIOD_END_DATE").value = "";
                    $telerik.findElement(filterRow[0], "MEMO").value = "";
                    $find("<%=rgApproveBill.ClientID %>").get_masterTableView().get_filterExpressions().clear();
                    BindrgApproveBillEmptyGrid();
                    if ($telerik.findControl(filterRow[0], "rcbPendFlag").get_value() != "All") {
                        $telerik.findControl(filterRow[0], "rcbPendFlag").findItemByText("All").select();
                    }
                    return false;
                }

                //To  Save the Edit Bill
                function rbSaveBill_OnClientClicking(sender, args) {
                    var masterTableView = $find("<%=rgApproveBill.ClientID %>").get_masterTableView();
                    if (!Page_ClientValidate("VgGenerateBill")) {
                        args.set_cancel(true);
                        return false;
                    }
                    else {
                        document.getElementById("<%=hfBilHdrId.ClientID %>").value = masterTableView.get_selectedItems()[0].getDataKeyValue("BIL_HDR_ID");
                        var approval_pending_flag = document.getElementById("<%=cbPend.ClientID %>").checked == true ? "Y" : "N";
                        var memo = $find("<%=rtbMemo.ClientID %>").get_value();
                        if (document.getElementById("<%=cbPend.ClientID %>").checked == true) {
                            approval_pending_flag = "Y";
                        }
                        else {
                            approval_pending_flag = "N";
                        }
                        PageMethods.ManageApproveBill(document.getElementById("<%=hfBilHdrId.ClientID %>").value, approval_pending_flag, memo, ManageApproveBillSuccess, GetApproveBillFailure);
                    }
                }

                function ManageApproveBillSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%=ralpApproveBill.ClientID %>").hide("<%=tblApproveBill.ClientID %>");
                        document.getElementById("<%= hfBilHdrId.ClientID%>").value = result.split("|")[1];
                        $find("<%=rwApproveBill.ClientID %>").close();
                        BindrgApproveBill();
                        return false;
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%=ralpApproveBill.ClientID %>").hide("<%=tblApproveBill.ClientID %>");
                }

                // To Close the RadWindow
                function rbCancelBill_OnClientClicked(sender, args) {
                    $find("<%=rwApproveBill.ClientID %>").close();
                    return false;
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
        <table id="tblApproveBill" runat="server" width="100%" style="table-layout: fixed">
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
                    <asp:HiddenField ID="hfRateFlag" runat="server" />
                </td>
            </tr>
            <tr runat="server">
                <td>
                    <telerik:RadGrid ID="rgApproveBill" runat="server" AllowFilteringByColumn="true"
                        AllowMultiRowSelection="true" AllowSorting="true" AllowPaging="true" HeaderStyle-HorizontalAlign="Center"
                        HeaderStyle-Font-Bold="true" GroupPanelPosition="Top" OnkeyDown="gridKeyDown(event);"
                        AutoGenerateColumns="false" PageSize="100">
                        <ValidationSettings ValidationGroup="VgGenerateBill" />
                        <ClientSettings EnablePostBackOnRowClick="false">
                            <ClientEvents OnGridCreated="rgApproveBill_OnGridCreated" OnCommand="rgApproveBill_OnCommand"
                                OnRowDataBound="rgApproveBill_OnRowDataBound" />
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                        </ClientSettings>
                        <MasterTableView Width="100%" AllowMultiColumnSorting="true" AutoGenerateColumns="false"
                            CommandItemDisplay="Top" ClientDataKeyNames="APPROVAL_PENDING_FLAG,BIL_HDR_ID,REP_LOC_CODE,BIL_PERIOD_START_DATE,BIL_PERIOD_END_DATE,SELECT_BILL,MEMO">
                            <CommandItemTemplate>
                                <table id="tblCmdItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px"></td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkApproveBil" runat="server" Enabled="false" Text="Approve Bills">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="padding-right: 12px;" width="80px;">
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
                                No Records to Display
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" EditText="Edit" InsertText="Save"
                                    UpdateText="Update" UniqueName="EditCmdClmn">
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="APPROVAL_PENDING_FLAG" FilterControlAltText="Filter APPROVAL_PENDING_FLAG column"
                                    HeaderText="Pend?" SortExpression="APPROVAL_PENDING_FLAG" UniqueName="APPROVAL_PENDING_FLAG"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="false">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbPendFlag" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                            AutoPostBack="false" Width="90%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("APPROVAL_PENDING_FLAG").CurrentFilterValue %>'>
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbPendFlag" runat="server" TabIndex="1" OnClientClicked="return cbPendFlag_OnClientClicked(this);" CssClass="SmallCheckbox" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbPendFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="12%" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" Width="12%" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                    HeaderText="Group" SortExpression="GRP_NUM" FilterControlWidth="70%" UniqueName="GRP_NUM"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="BIL_HDR_ID" FilterControlAltText="Filter BIL_HDR_ID column"
                                    DataType="System.Int32" CurrentFilterFunction="EqualTo" FilterControlWidth="60%"
                                    HeaderText="Bill Num" SortExpression="BIL_HDR_ID" UniqueName="BIL_HDR_ID" AutoPostBackOnFilter="false">
                                    <HeaderStyle HorizontalAlign="Center" Width="15%" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Right" Width="15%" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="REP_LOC_CODE" FilterControlAltText="Filter REP_LOC_CODE column"
                                    HeaderText="Location" SortExpression="REP_LOC_CODE" UniqueName="REP_LOC_CODE"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="false">
                                    <HeaderStyle HorizontalAlign="Center" Width="15%" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" Width="15%" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField="BIL_PERIOD_START_DATE" HeaderText="Period Start Date"
                                    FilterDateFormat="MM-dd-yyyy" FilterControlAltText="Filter BIL_PERIOD_END_DATE column"
                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="70%" HeaderStyle-Width="20%"
                                    DataType="System.DateTime" PickerType="None" SortExpression="BIL_PERIOD_START_DATE"
                                    HeaderStyle-Wrap="false" AutoPostBackOnFilter="false" UniqueName="BIL_PERIOD_START_DATE"
                                    ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="20%"
                                    ReadOnly="true" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                    HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false" CurrentFilterFunction="EqualTo">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="BIL_PERIOD_END_DATE" HeaderText="Period End Date"
                                    FilterControlAltText="Filter BIL_PERIOD_END_DATE column" DataFormatString="{0:MM-dd-yyyy}"
                                    FilterControlWidth="70%" HeaderStyle-Width="18%" DataType="System.DateTime" PickerType="None"
                                    SortExpression="BIL_PERIOD_END_DATE" AutoPostBackOnFilter="false" FilterDateFormat="MM-dd-yyyy"
                                    UniqueName="BIL_PERIOD_END_DATE" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                    HeaderStyle-Wrap="false" ItemStyle-Width="18%" ReadOnly="true" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false"
                                    CurrentFilterFunction="EqualTo">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridTemplateColumn DataField="SELECT_BILL" FilterControlAltText="Filter SELECT_BILL column"
                                    AllowFiltering="false" HeaderText="Approve?" UniqueName="SELECT_BILL" FilterControlWidth="56%"
                                    AutoPostBackOnFilter="false">
                                    <HeaderTemplate>
                                        <asp:Label ID="lblApprove" Text="Approve?" runat="server">
                                        </asp:Label>
                                        <asp:CheckBox ID="cbSelectAll" runat="server" Checked="false" onclick="return cbSelectAll_OnClientClicked(this);" CssClass="SmallCheckbox" />
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbApprove" runat="server" CssClass="SmallCheckbox" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SHOW_RATE_BREAKUP" FilterControlAltText="Filter SHOW_RATE_BREAKUP column"
                                    HeaderText="Rate Break?" AllowFiltering="false" UniqueName="SHOW_RATE_BREAKUP"
                                    FilterControlWidth="56%" AutoPostBackOnFilter="false">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbRateFlag" runat="server" onclick="return cbRateFlag_onclick(this);" CssClass="SmallCheckbox" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="15%" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" Width="15%" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                    FilterControlWidth="87%" HeaderText="Memo" SortExpression="MEMO" UniqueName="MEMO"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                    <HeaderStyle HorizontalAlign="Center" Width="35%" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" Width="35%" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblbtn" runat="server">
                        <tr>
                            <td valign="top" style="padding-left: 460px">
                                <telerik:RadButton ID="rbApprove" Width="120px" Text="Approve" runat="server" OnClientClicked="rbApprove_OnClientClicked"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                            <td valign="top" style="padding-left: 30px">
                                <telerik:RadButton ID="rbView" Width="120px" Text="View" runat="server" AutoPostBack="false"
                                    OnClientClicking="rbView_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwApproveBill" runat="server" VisibleStatusbar="false" Title="Edit Approve Bill"
                        Modal="true" Behaviors="Close,Move" Height="200px" KeepInScreenBounds="true"
                        Width="400px">
                        <ContentTemplate>
                            <table width="100%">
                                <tr>
                                    <td valign="top" width="15px">
                                        <asp:Label ID="lblPend" runat="server" TabIndex="1" Text="Pend?"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <asp:CheckBox ID="cbPend" runat="server" TabIndex="1" onclick="return cbPendFlag_onclick(this);" />
                                    </td>
                                </tr>
                                <br />
                                <tr>
                                    <td align="left" valign="top" width="20px">
                                        <asp:Label ID="lblMemo" runat="server" Text="Memo"></asp:Label>
                                    </td>
                                    <td align="left" valign="top">
                                        <telerik:RadTextBox ID="rtbMemo" runat="server" TabIndex="1" TextMode="MultiLine"
                                            Width="300px" MaxLength="255" Style="text-transform: uppercase;">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfMemo" runat="server" ForeColor="Red" Text="*">
                                        </asp:Label></br>
                                    <asp:RequiredFieldValidator ID="rfvMemo" runat="server" Display="Dynamic" ErrorMessage="Please enter Memo"
                                        ForeColor="Red" ControlToValidate="rtbMemo" ValidationGroup="VgGenerateBill"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                            <br />
                            <table width="100%">
                                <tr align="center">
                                    <td style="padding-left: 0px; padding-right: 0px">
                                        <telerik:RadButton ID="rbSaveBill" runat="server" Text="Save" AutoPostBack="false"
                                            Width="60px" TabIndex="1" ToolTip="Save" CausesValidation="true" OnClientClicking="rbSaveBill_OnClientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbCancelBill" runat="server" Text="Cancel" AutoPostBack="false"
                                            Width="60px" TabIndex="1" ToolTip="Cancel" OnClientClicked="rbCancelBill_OnClientClicked">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                            <br />
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" CausesValidation="False" Style="display: none">
        </telerik:RadButton>
    </form>
</body>
</html>
