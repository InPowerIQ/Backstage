<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GenerateBillTest.aspx.vb" Inherits="Bill_GenerateBill" %>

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
    <form id="frmGenBilling" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmGenBilling" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpGenBilling" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramGenBilling" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblGenBillingLoc">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblGenBillingLoc" LoadingPanelID="ralpGenBilling" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="rbGetReportingLocation">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblGenBillingLoc" LoadingPanelID="ralpGenBilling" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbGenBill" runat="server">
                <script type="text/javascript">

                    var alertFlag = "YES";
                    var Cancelled = "N";
                    var cbInactive = "N";
                    var IsFlag = "N";

                    function pageLoad() {
                        document.getElementById("<%= cbInactive.ClientID %>").checked = false;
                    document.getElementById("<%= cbCancelled.ClientID %>").checked = false;
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    BindrgGenBillingLocEmpGrid();
                    BindrgGenerateBillEmpGrid();
                    BindEmprgActivity();
                    if ($telerik.findElement($find("<%= rgGenerateBill.ClientID %>").get_element(), "lnkShowHideFilter").innerHTML == "Hide Filter")
                        $telerik.findElement($find("<%= rgGenerateBill.ClientID %>").get_element(), "lnkShowHideFilter").click();
                    }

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

                    function GridCreated(sender, args) {
                        if (typeof (window.innerWidth) == 'number') {       //Non-IE
                            browserWinHeight = window.innerHeight;
                            browserWinWidth = window.innerWidth;
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {       //IE 6+
                            browserWinHeight = document.documentElement.clientHeight;
                            browserWinWidth = document.documentElement.clientWidth;
                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {            //IE 4
                            browserWinHeight = document.body.clientHeight;
                            browserWinWidth = document.body.clientWidth;
                        }
                        var OtherCtrlHT = 40;
                        var GridHt = (browserWinHeight - OtherCtrlHT) * 0.25;
                        if (sender != null) {
                            var scrollArea = sender.GridDataDiv;
                            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                            if (GridHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 0 + "px";
                            }
                            else {
                                scrollArea.style.height = GridHt + "px";
                            }
                        }
                    }

                    //Empty Grid
                    function BindrgGenBillingLocEmpGrid() {
                        var rgGenBillingLoc = $find("<%=rgGenBillingLoc.ClientID %>").get_masterTableView();
                    rgGenBillingLoc.clearSelectedItems();
                    rgGenBillingLoc.set_virtualItemCount(0);
                    rgGenBillingLoc.set_dataSource(new Array());
                    rgGenBillingLoc.dataBind();
                    GridCreated($find("<%=rgGenBillingLoc.ClientID %>"), '');
                        return false;
                    }

                    function BindrgGenerateBillEmpGrid() {
                        var rgGenerateBill = $find("<%=rgGenerateBill.ClientID %>").get_masterTableView();
                    rgGenerateBill.clearSelectedItems();
                    rgGenerateBill.set_virtualItemCount(0);
                    rgGenerateBill.set_dataSource(new Array());
                    rgGenerateBill.dataBind();
                    GridCreated($find("<%=rgGenerateBill.ClientID %>"), '');
                        return false;
                    }

                    function BindEmprgActivity() {
                        var rgActivity = $find("<%=rgActivity.ClientID %>").get_masterTableView();
                    rgActivity.clearSelectedItems();
                    rgActivity.set_virtualItemCount(0);
                    rgActivity.set_dataSource(new Array());
                    rgActivity.dataBind();
                    GridCreated($find("<%=rgActivity.ClientID %>"), '');
                        return false;
                    }

                    //GridBinding
                    function BindrgGenBillingLoc() {
                        var rgGenBillingLoc = $find("<%= rgGenBillingLoc.ClientID%>");
                    var filterExpression = getFilterExpression();
                    if (document.getElementById("<%= cbInactive.ClientID %>").checked == true) {
                        cbInactive = "Y";
                    }
                    else {
                        cbInactive = "N";
                    }
                    $find("<%=ralpGenBilling.ClientID %>").show("<%=tblGenBillingLoc.ClientID %>");
                        PageMethods.BillGenLoc(cbInactive, rgGenBillingLoc.get_masterTableView().get_currentPageIndex(), rgGenBillingLoc.get_masterTableView().get_pageSize(), rgGenBillingLoc.get_masterTableView().get_sortExpressions().toString(), filterExpression, GenBillingLocSuccess, GenBillFailure);

                        return false;
                    }

                    function GenBillingLocSuccess(result) {
                        var rgGenBillingLoc = $find("<%= rgGenBillingLoc.ClientID%>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgGenBillingLoc.set_virtualItemCount(result[0].RowCount);
                            rgGenBillingLoc.set_dataSource(result);
                            rgGenBillingLoc.dataBind();
                            GridCreated($find("<%= rgGenBillingLoc.ClientID %>"), '');
                            rgGenBillingLoc.selectItem(rgGenBillingLoc.get_dataItems()[0].get_element());
                            BindrgGenerateBill();
                            $find("<%=ralpGenBilling.ClientID %>").hide("<%=tblGenBillingLoc.ClientID %>");
                            var LocCnt = rgGenBillingLoc.get_dataItems().length;
                            var index, row;
                            if ($telerik.findElement($find("<%= rgGenBillingLoc.ClientID %>").get_element(), "cbSelectAll") != null) {
                                if ($telerik.findElement(document, "cbSelectAll").checked == true) {
                                    for (index = 0; index < LocCnt; index++) {
                                        row = rgGenBillingLoc.get_dataItems()[index];
                                        if ($telerik.findElement(document, "cbSelectAll").checked == true) {
                                            document.getElementById(row.findElement("cbSelect").id).checked = true;
                                            rgGenBillingLoc.selectItem(rgGenBillingLoc.get_dataItems()[index].get_element());
                                        }
                                        else {
                                            rgGenBillingLoc.get_dataItems()[index].set_selected(false);
                                            document.getElementById(row.findElement("cbSelect").id).checked = false;
                                        }
                                    }
                                }
                            }
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }

                    else {
                        BindrgGenBillingLocEmpGrid();
                        BindrgGenerateBillEmpGrid();
                        $find("<%=ralpGenBilling.ClientID %>").hide("<%=tblGenBillingLoc.ClientID %>");
                    }
                    document.getElementById("<%=hfCommandName.ClientID %>").value = "";
                    GridCreated($find("<%= rgGenBillingLoc.ClientID %>"), "");
                    $find("<%=ralpGenBilling.ClientID %>").hide("<%=tblGenBillingLoc.ClientID %>");
                        return false;
                    }

                    function BindrgActivity() {
                        $find("<%=ralpGenBilling.ClientID %>").show("<%=tblGenBillingLoc.ClientID %>");
                    PageMethods.Activity($find("<%=rgGenerateBill.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_hdr_id"), ActivitySuccess, GenBillFailure);
                        return false;
                    }

                    function ActivitySuccess(result) {
                        var rgActivity = $find("<%= rgActivity.ClientID%>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgActivity.set_virtualItemCount(result[0].RowCount);
                            rgActivity.set_dataSource(result);
                            rgActivity.clearSelectedItems();
                            rgActivity.dataBind();
                            if (rgActivity.get_selectedItems().length == 0)
                                rgActivity.selectItem(rgActivity.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmprgActivity();
                    }
                    GridCreated($find("<%= rgActivity.ClientID %>"), '');
                    $find("<%=ralpGenBilling.ClientID %>").hide("<%=tblGenBillingLoc.ClientID %>");
                        return false;
                    }

                    function BindrgGenerateBill() {
                        $find("<%=ralpGenBilling.ClientID %>").show("<%=tblGenBillingLoc.ClientID %>");
                    var rgGenerateBill = $find("<%=rgGenerateBill.ClientID%>").get_masterTableView();
                    if ($find("<%=rgGenBillingLoc.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        PageMethods.GetGenerateBill($find("<%=rgGenBillingLoc.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rep_loc_id"), Cancelled, rgGenerateBill.get_currentPageIndex(), rgGenerateBill.get_pageSize(),
                                rgGenerateBill.get_sortExpressions().toString(),
                                rgGenerateBill.get_filterExpressions().toList(),
                                GenerateBillSuccess, GenBillFailure);
                        }
                        else {
                            BindrgGenerateBillEmpGrid();
                        }
                        return false;
                    }

                    function GenerateBillSuccess(result) {
                        var rgGenerateBill = $find("<%= rgGenerateBill.ClientID%>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgGenerateBill.set_virtualItemCount(result[0].RowCount);
                            rgGenerateBill.set_dataSource(result);
                            rgGenerateBill.clearSelectedItems();
                            rgGenerateBill.dataBind();
                            if (rgGenerateBill.get_selectedItems().length == 0)
                                rgGenerateBill.selectItem(rgGenerateBill.get_dataItems()[0].get_element());
                            $find("<%=ralpGenBilling.ClientID %>").hide("<%=tblGenBillingLoc.ClientID %>");
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindrgGenerateBillEmpGrid();
                    }
                    $find("<%=ralpGenBilling.ClientID %>").hide("<%=tblGenBillingLoc.ClientID %>");
                    GridCreated($find("<%= rgGenerateBill.ClientID %>"), '');
                        return false;
                    }

                    function GenBillFailure(result) {
                        $find("<%=ralpGenBilling.ClientID %>").hide("<%=tblGenBillingLoc.ClientID %>");
                        alert(result.get_message());
                    }

                    function lnkRepLocClearFilter_OnClientClick(sender, args) {
                        var grid = $find("<%= rgGenBillingLoc.ClientID%>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "rcbGroupfilter").value = "";
                    $telerik.findControl(filterRow[0], "rcbGroupfilter").clearSelection();
                    $telerik.findControl(filterRow[0], "rcbGroupfilter").clearItems();
                    $telerik.findElement(filterRow[0], "description").value = "";
                    $telerik.findElement(filterRow[0], "rep_loc_code").value = "";
                    $telerik.findElement(filterRow[0], "name").value = "";
                    $telerik.findElement(filterRow[0], "company_name").value = "";
                    if ($telerik.findElement(grid.get_element(), "cbSelectAll") != null) {
                        $telerik.findElement(grid.get_element(), "cbSelectAll").checked = false;
                    }
                    grid.get_masterTableView().get_filterExpressions().clear();
                    BindrgGenBillingLocEmpGrid();

                    var rgGenerateBill = $find("<%= rgGenerateBill.ClientID %>");
                        var filterRow = $telerik.$(rgGenerateBill.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "rcbRateBreak").value = "";
                        $telerik.findElement(filterRow[0], "rcbCensusBreak").value = "";
                        $telerik.findElement(filterRow[0], "rcbDeptSummary").value = "";
                        $telerik.findElement(filterRow[0], "bil_period_start_date").value = "";
                        $telerik.findElement(filterRow[0], "bil_period_end_date").value = "";
                        $telerik.findElement(filterRow[0], "bill_num").value = "";
                        $telerik.findElement(filterRow[0], "bill_status_code").value = "";
                        $telerik.findElement(filterRow[0], "memo").value = "";
                        $telerik.findElement(filterRow[0], "void_reason").value = "";
                        rgGenerateBill.get_masterTableView().get_filterExpressions().clear();

                        BindrgGenerateBillEmpGrid();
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

                    function getFilterExpression() {
                        var FilterExpressionQuery = "";
                        var l_filterExpression = "";
                        var rgGenBillingLoc = $find("<%= rgGenBillingLoc.ClientID%>");
                        var filterRow = $telerik.$(rgGenBillingLoc.get_element()).find(".rgFilterRow");
                        var grp_num = $telerik.findControl(filterRow[0], "rcbGroupfilter");
                        var description = $telerik.findElement(filterRow[0], "description");
                        var rep_loc_code = $telerik.findElement(filterRow[0], "rep_loc_code");
                        var name = $telerik.findElement(filterRow[0], "name");
                        var company_name = $telerik.findElement(filterRow[0], "company_name");

                        if (grp_num.get_text() != "") {
                            FilterExpressionQuery = getFilterQuery("grp_num", grp_num.get_text(), rgGenBillingLoc.get_masterTableView().getColumnByUniqueName("grp_num").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (description.value != "") {
                            FilterExpressionQuery = getFilterQuery("description", description.value, rgGenBillingLoc.get_masterTableView().getColumnByUniqueName("description").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (rep_loc_code.value != "") {
                            FilterExpressionQuery = getFilterQuery("rep_loc_code", rep_loc_code.value, rgGenBillingLoc.get_masterTableView().getColumnByUniqueName("rep_loc_code").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (name.value != "") {
                            FilterExpressionQuery = getFilterQuery("name", name.value, rgGenBillingLoc.get_masterTableView().getColumnByUniqueName("name").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (company_name.value != "") {
                            FilterExpressionQuery = getFilterQuery("company_name", company_name.value, rgGenBillingLoc.get_masterTableView().getColumnByUniqueName("company_name").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        return l_filterExpression;
                    }

                    function lnkShowHideFilter_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgGenerateBill.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgGenerateBill.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgGenerateBill.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgGenerateBill.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                            clearFilter();
                        }
                        return false;
                    }


                    function lnkClearFilter_OnClientClick(sender, args) {
                        clearFilter();
                        return false;
                    }

                    function clearFilter() {
                        var rgGenerateBill = $find("<%= rgGenerateBill.ClientID %>");
                        var filterRow = $telerik.$(rgGenerateBill.get_element()).find(".rgFilterRow");
                        var rcbRateBreak = $telerik.findControl(filterRow[0], "rcbRateBreak");
                        var rcbCensusBreak = $telerik.findControl(filterRow[0], "rcbCensusBreak");
                        var rcbDeptSummary = $telerik.findControl(filterRow[0], "rcbDeptSummary");
                        var bil_period_start_date = $telerik.findElement(filterRow[0], "bil_period_start_date");
                        var bil_period_end_date = $telerik.findElement(filterRow[0], "bil_period_end_date");
                        var bill_num = $telerik.findElement(filterRow[0], "bill_num");
                        var bill_status_code = $telerik.findElement(filterRow[0], "bill_status_code");
                        var memo = $telerik.findElement(filterRow[0], "memo");
                        var void_reason = $telerik.findElement(filterRow[0], "void_reason");

                        rgGenerateBill.get_masterTableView().get_filterExpressions().clear();

                        if (rcbRateBreak.get_value() != "All" || rcbCensusBreak.get_value() != "All" || rcbDeptSummary.get_value() != "All" ||
                            bil_period_start_date.value != "" || bil_period_end_date.value != "" || bill_num.value != "" || bill_status_code.value != "" || memo.value != "" || void_reason.value != "") {
                            BindrgGenerateBill();
                        }
                        if (rcbRateBreak.get_value() != "All")
                            rcbRateBreak.findItemByText("All").select();
                        if (rcbCensusBreak.get_value() != "All")
                            rcbCensusBreak.findItemByText("All").select();
                        if (rcbDeptSummary.get_value() != "All")
                            rcbDeptSummary.findItemByText("All").select();
                        bil_period_start_date.value = "";
                        bil_period_end_date.value = "";
                        bill_num.value = "";
                        bill_status_code.value = "";
                        memo.value = "";
                        void_reason.value = "";

                    }

                    function rcbGroupfilter_OnClientItemsRequested(sender, args) {
                        if (sender.get_items().get_count() != 0) {
                            if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert("Session Expired");
                                    return false;
                                }
                            }
                            else {
                                if (sender.get_items().getItem(0).get_text() == "Error") {
                                    sender.hideDropDown();
                                    if (alertFlag == "YES") {
                                        alertFlag = "NO";
                                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                        sender.get_items().clear();
                                        return false;
                                    }
                                }
                            }
                        }
                    }

                    function rcbGroupFilter_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["grpUniversity"] = "N";
                        args.get_context()["Corporate"] = "N";
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());

                            }
                        }
                    }

                    function imgRefresh_OnClientClick(sender, args) {
                        if ($find("<%= rgGenBillingLoc.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                            BindrgGenBillingLoc();
                        }
                        else {
                            BindrgGenBillingLocEmpGrid();
                        }
                        return false;
                    }

                    function rgGenBillingLoc_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "PageSize" || args.get_commandName() == "Page" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                            if ($find("<%= rgGenBillingLoc.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select a reporting location");
                            return false;
                        }
                        document.getElementById("<%=hfCommandName.ClientID %>").value = args.get_commandName();
                            BindrgGenBillingLoc();
                        }
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function rgGenerateBill_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "PageSize" || args.get_commandName() == "Page" || args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                            if ($find("<%= rgGenBillingLoc.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select a reporting location");
                            return false;
                        }
                        BindrgGenerateBill();
                    }
                    if (args.get_commandName() == "Edit") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfBilHdrId.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bil_hdr_id");
                        $telerik.findControl(document, "rtbmemo").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("memo"));
                        $telerik.findControl(document, "rtbvoidreason").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("void_reason"));
                        $find("<%= rwGenerateBill.ClientID%>").set_title("Edit Bill: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bill_num"));
                        $find("<%= rwGenerateBill.ClientID%>").show();
                            $telerik.findControl(document, "rtbmemo").focus();
                        }
                    }

                    function cbInactive_OnClick(sender) {
                        if (document.getElementById("<%= cbInactive.ClientID %>").checked == true) {
                            cbInactive = "Y";
                        }
                        else {
                            cbInactive = "N";
                        }
                    }

                    function cbCancelled_OnClick(sender) {
                        if ($find("rgGenBillingLoc").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select a Reporting Location");
                            return false;
                        }
                        if (document.getElementById("<%= cbCancelled.ClientID %>").checked == true) {
                            Cancelled = "Y";
                        }
                        else {
                            Cancelled = "N";
                        }
                        BindrgGenerateBill();
                    }

                    function CheckFilteropt() {
                        var rgGenBillingLoc = $find("<%= rgGenBillingLoc.ClientID %>");
                        var filterRow = $telerik.$(rgGenBillingLoc.get_element()).find(".rgFilterRow");
                        var grp_num = $telerik.findControl(filterRow[0], "rcbGroupfilter");
                        var name = $telerik.findElement(filterRow[0], "name");
                        var rep_loc_code = $telerik.findElement(filterRow[0], "rep_loc_code");
                        var description = $telerik.findElement(filterRow[0], "description");
                        if (grp_num.value == "" && name.value == "" && rep_loc_code.value == "" && description.value == "") {
                            IsFlag = "Y";
                        }
                    }

                    function rbGetReportingLocation_OnClientClicking(sender, args) {
                        if (document.getElementById("<%= cbInactive.ClientID %>").checked == true) {
                        cbInactive = "Y";
                    }
                    else {
                        cbInactive = "N";
                    }
                    var rgGenBillingLoc = $find("<%= rgGenBillingLoc.ClientID%>")
                    if ($telerik.findElement($find("<%= rgGenBillingLoc.ClientID %>").get_element(), "cbSelectAll") != null) {
                        $telerik.findElement($find("<%= rgGenBillingLoc.ClientID %>").get_element(), "cbSelectAll").checked = false;
                        }
                        var filterRow = $telerik.$(rgGenBillingLoc.get_element()).find(".rgFilterRow");
                        var grp_num = $telerik.findControl(filterRow[0], "rcbGroupfilter");
                        var description = $telerik.findElement(filterRow[0], "description");
                        var rep_loc_code = $telerik.findElement(filterRow[0], "rep_loc_code");
                        var name = $telerik.findElement(filterRow[0], "name");
                        var company_name = $telerik.findElement(filterRow[0], "company_name");
                        if (grp_num.get_text() == "" && description.value == "" && rep_loc_code.value == "" && name.value == "" && company_name.value == "") {
                            alert("Please enter any one filter criteria.");
                            return false;
                        }
                        else {
                            BindrgGenBillingLoc();
                        }
                    }

                    function gridKeyDown(evt) {
                        if (evt.keyCode == 119) {
                            $telerik.findElement($find("<%= rgGenBillingLoc.ClientID %>").get_element(), "rbGetReportingLocation").click();
                        }
                    }

                    function rgGenBillingLoc_OnRowDataBound(sender, args) {
                        var masterTableView = sender.get_masterTableView();
                        masterTableView.clearSelectedItems();
                        if ($telerik.findElement($find("<%= rgGenBillingLoc.ClientID %>").get_element(), "cbSelectAll") != null) {
                        if ($telerik.findElement($find("<%= rgGenBillingLoc.ClientID %>").get_element(), "cbSelectAll").checked) {
                            $telerik.findElement($find("<%= rgGenBillingLoc.ClientID %>").get_element(), "cbSelect").checked = true;
                            masterTableView.selectItem(args.get_item().get_element());
                        }
                    }

                    if (args.get_dataItem()["rep_loc_id"] == document.getElementById("<%= hfRepLocId.ClientID %>").value) {
                            masterTableView.selectItem(args.get_item().get_element());
                        }

                        var cbSelect = args.get_item().findElement("cbSelect");
                        if (cbSelect != null) {
                            if (args.get_dataItem()["Selectbill"] == "Y")
                                cbSelect.checked = true;
                            else
                                cbSelect.checked = false;
                        }
                        var Index = args.get_item().get_itemIndex();
                        if (args.get_item().findElement("cbSelect") != null) {
                            document.getElementById(args.get_item().findElement("cbSelect").id).setAttribute("Index", Index);
                            document.getElementById(args.get_item().findElement("cbSelect").id).setAttribute("onclick", "javascript:return cbSelect_onclick(this);");
                        }
                    }

                    function rgGenerateBill_OnRowDataBound(sender, args) {
                        var cbRateFlag = args.get_item().findElement("cbRateFlag");
                        if (cbRateFlag != null) {
                            if (args.get_dataItem()["bil_rate_break"] == "Y")
                                cbRateFlag.checked = true;
                            else
                                cbRateFlag.checked = false;
                        }
                        var cbCensusFlag = args.get_item().findElement("cbCensusFlag");
                        if (cbCensusFlag != null) {
                            if (args.get_dataItem()["bil_census_break"] == "Y")
                                cbCensusFlag.checked = true;
                            else
                                cbCensusFlag.checked = false;
                        }
                        var cbDeptSumm = args.get_item().findElement("cbDeptSumm");
                        if (cbDeptSumm != null) {
                            if (args.get_dataItem()["rep_loc_summary_flag"] == "Y")
                                cbDeptSumm.checked = true;
                            else
                                cbDeptSumm.checked = false;
                        }
                        var lblmemo = args.get_item().findElement("lblmemo");
                        if (lblmemo != null) {
                            if (args.get_dataItem()["memo"] == null)
                                lblmemo.innerHTML = "";
                            else
                                lblmemo.innerHTML = args.get_dataItem()["memo"];
                        }
                        var lblvoidreason = args.get_item().findElement("lblvoidreason");
                        if (lblvoidreason != null) {
                            if (args.get_dataItem()["void_reason"] == null)
                                lblvoidreason.innerHTML = "";
                            else
                                lblvoidreason.innerHTML = args.get_dataItem()["void_reason"];
                        }
                        if (document.getElementById("<%=hfBilHdrId.ClientID %>").value == args.get_dataItem()["bil_hdr_id"]) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                        }
                    }

                    function OnRowSelected(sender, args) {
                        if ($find("<%=rgGenBillingLoc.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                        if ((document.getElementById("<%=hfCommandName.ClientID %>").value == "PageSize") || (document.getElementById("<%=hfCommandName.ClientID %>").value == "Page")) {
                            return false;
                        }
                        else {
                            BindrgGenerateBill();
                        }
                    }
                    document.getElementById("<%=hfCommandName.ClientID %>").value = "";
                    }

                    function rbSaveBill_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("vgGenerateBill")) {
                            args.set_cancel(true);
                        }
                        else {

                            $find("<%=ralpGenBilling.ClientID %>").show("<%=tblGenBillingLoc.ClientID %>");
                        var masterTableView = $find("<%=rgGenerateBill.ClientID%>").get_masterTableView();
                        document.getElementById("<%= hfBilHdrId.ClientID%>").value = masterTableView.get_selectedItems()[0].getDataKeyValue("bil_hdr_id");
                        var rtbVoidReason = $find("<%= rtbVoidReason.ClientID %>").get_value();
                        var rtbMemo = $find("<%= rtbMemo.ClientID %>").get_value();
                        PageMethods.ManageGenerateBill(document.getElementById("<%= hfBilHdrId.ClientID%>").value, rtbMemo, rtbVoidReason, ManageGenerateBillSuccess, GenBillFailure);
                        }
                        return false;
                    }

                    function ManageGenerateBillSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfBilHdrId.ClientID%>").value = result.split("|")[1];
                        $find("<%=ralpGenBilling.ClientID %>").hide("<%=tblGenBillingLoc.ClientID %>");
                        $find("<%=rwGenerateBill.ClientID %>").close();
                        BindrgGenerateBill();
                        return false;
                    }
                    else {
                        $find("<%=ralpGenBilling.ClientID %>").hide("<%=tblGenBillingLoc.ClientID %>");
                            alert(result.split("|")[1]);
                        }
                    }

                    function rbCancelBill_OnClientClicked(sender, args) {
                        $find("<%=rwGenerateBill.ClientID %>").close();
                        return false;
                    }

                    function rbGenerate_OnClientClicking(sender, args) {
                        var rgGenBillingLoc = $find("<%= rgGenBillingLoc.ClientID%>").get_masterTableView();
                    var filterExpression = getFilterExpression();
                    var RepLocId = "";
                    if (document.getElementById("<%= cbInactive.ClientID %>").checked == true) {
                        cbInactive = "Y";
                    }
                    else {
                        cbInactive = "N";
                    }
                    if ($telerik.findElement($find("<%= rgGenBillingLoc.ClientID %>").get_element(), "cbSelectAll") != null) {
                        if ($telerik.findElement(document, "cbSelectAll").checked == true) {
                            $find("<%=ralpGenBilling.ClientID %>").show("<%=tblGenBillingLoc.ClientID %>");
                            PageMethods.GenerateButton("ALL", cbInactive, RepLocId, filterExpression, $find("<%= rcbMonth.ClientID %>").get_value(), $find("<%= rtbYear.ClientID %>").get_value(), GenerateButtonSuccess, GenerateButtonFailure);
                        }
                        else {
                            var location = rgGenBillingLoc.get_dataItems().length;
                            var index, row;
                            for (index = 0; index < location; index++) {
                                row = rgGenBillingLoc.get_dataItems()[index];
                                if (document.getElementById(row.findElement("cbSelect").id).checked == true) {
                                    if (RepLocId == "") {
                                        RepLocId = row.get_dataItem().rep_loc_id;
                                    }
                                    else {
                                        RepLocId = RepLocId + "|" + row.get_dataItem().rep_loc_id;
                                    }
                                }
                            }
                            if (RepLocId == "") {
                                alert("Please select a location");
                                return false;
                            }
                            else {
                                $find("<%=ralpGenBilling.ClientID %>").show("<%=tblGenBillingLoc.ClientID %>");
                                PageMethods.GenerateButton("SEL", cbInactive, RepLocId, filterExpression, $find("<%= rcbMonth.ClientID %>").get_value(), $find("<%= rtbYear.ClientID %>").get_value(), GenerateButtonSuccess, GenerateButtonFailure);
                                }
                            }
                        }
                        return false;
                    }

                    function GenerateButtonSuccess(result) {
                        $find("<%=ralpGenBilling.ClientID %>").hide("<%=tblGenBillingLoc.ClientID %>");
                        if (result.split("|")[0] == "SUCCESS") {
                            BindrgGenerateBill();
                            alert("Bill Generation Successful");
                            return false;
                        }
                        else {
                            alert(result.split("|")[1]);
                        }
                    }

                    function GenerateButtonFailure(result) {
                        $find("<%=ralpGenBilling.ClientID %>").hide("<%=tblGenBillingLoc.ClientID %>");
                        alert(result.split("|")[1]);
                    }

                    //Allocation Button
                    function rbAllocation_OnClientClicking(sender, args) {
                        if ($find("<%=rgGenerateBill.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a Bill.");
                            args.set_cancel(true);
                        }
                    }

                    function rbAllocation_OnClientClicked(sender, args) {
                        $find("<%= ralpGenBilling.ClientID %>").show("<%= tblGenBillingLoc.ClientID %>");
                    var reportname = "BillFundAllocations"
                    var destformat = "PDF"
                    var paramlist = "+P_BIL_HDR_ID=" + $find("<%=rgGenerateBill.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_hdr_id") + "+P_REPORT_CALLING_PLACE=STATEMENT";
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunBillReports(paramlist, reportname, destformat, RunReportSuccess, GenBillFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("bill_fund_allocations", "PDF", paramlist, RunReportSuccess, GenBillFailure);
                                    break;
                                }
                            }
                        }
                    }
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("bill_fund_allocations", "PDF", paramlist, RunReportSuccess, GenBillFailure);
                            }
                            else {
                                PageMethods.RunBillReports(paramlist, reportname, destformat, RunReportSuccess, GenBillFailure);
                            }
                        }

                    }

                    //Void Button
                    function rbVoid_OnClientClicking(sender, args) {
                        if ($find("rgGenerateBill").get_masterTableView().get_selectedItems().length > 0) {
                            $find("<%= ralpGenBilling.ClientID %>").show("<%= tblGenBillingLoc.ClientID %>");
                            PageMethods.VoidFormat($find("rgGenerateBill").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_hdr_id"), VoidFormatSuccess, GenBillFailure);
                            return false;
                        }
                        else {
                            alert("Please select a Bill.");
                            args.set_cancel(true);
                        }
                    }

                    function VoidFormatSuccess(result) {
                        $find("<%= ralpGenBilling.ClientID %>").hide("<%= tblGenBillingLoc.ClientID %>");
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[1] == "FALSE") {
                            alert("Bill Can Not Be Cancelled/Voided");
                            return false;
                        }
                        else {
                            var VoidReason = $find("rgGenerateBill").get_masterTableView().get_selectedItems()[0].getDataKeyValue("void_reason");
                            if (VoidReason != null) {
                                if (!confirm("Are you sure you want to cancel this bill ?")) {
                                    return false;
                                }
                                PageMethods.VoidCancel($find("rgGenerateBill").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_hdr_id"), function VoidCancelSuccess(result) {
                                    var rgGenerateBill = $find("<%= rgGenerateBill.ClientID%>").get_masterTableView();
                                    if (result == "SUCCESS") {
                                        BindrgGenerateBill();
                                    }
                                    $find("<%=ralpGenBilling.ClientID %>").hide("<%=tblGenBillingLoc.ClientID %>");
                                }, GenBillFailure);
                                return false;
                            }
                            else if (VoidReason == null) {
                                alert("Cancel/Void Reason Should Be Entered ");
                                $find("<%= rwGenerateBill.ClientID%>").show();
                                $find("<%= rtbmemo.ClientID %>").set_value($find("rgGenerateBill").get_masterTableView().get_selectedItems()[0].getDataKeyValue("memo"));
                                $find("<%= rtbVoidReason.ClientID %>").set_value($find("rgGenerateBill").get_masterTableView().get_selectedItems()[0].getDataKeyValue("void_reason"));
                                    $telerik.findControl(document, "rtbmemo").focus();
                                }
                            }
                        }
                        if (result.split("|")[0] == "ERROR") {
                            if (result.split("|")[1] != "") {
                                alert(result.split("|")[1]);
                                return false;
                            }
                        }
                    }

                    //View(In PDF)
                    function rbViewPdf_OnClientClicking(sender, args) {
                        if ($find("rgGenerateBill").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a Bill.");
                            args.set_cancel(true);
                        }
                    }

                    function rbViewPdf_OnClientClicked(sender, args) {
                        $find("<%= ralpGenBilling.ClientID %>").show("<%= tblGenBillingLoc.ClientID %>");
                    PageMethods.GetPDFFileName($find("<%=rgGenerateBill.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_hdr_id"), GetPDFFileNameSuccess, GenBillFailure);
                        return false;
                    }

                    function GetPDFFileNameSuccess(result) {
                        if (result.split("|")[0] == "ERROR") {
                            $find('<%= ralpGenBilling.ClientID %>').hide('<%= tblGenBillingLoc.ClientID %>');
                        alert(result.split("|")[1]);
                        return false;
                    }
                    else if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[1] == "FILE_NAME") {
                            $find('<%= ralpGenBilling.ClientID %>').hide('<%= tblGenBillingLoc.ClientID %>');
                            document.getElementById("<%= hfParam.ClientID%>").value = result.split("|")[2];
                            $find("<%=rbFile.ClientID %>").click();
                        }
                        else if (result.split("|")[1] == "FILE_FORMAT") {
                            var masterTableView = $find("<%=rgGenerateBill.ClientID%>").get_masterTableView();
                            if (result.split("|")[2] == "PORTRAIT") {
                                //debugger;
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                var BIL_HDR_ID = masterTableView.get_selectedItems()[0].getDataKeyValue("bil_hdr_id");
                                                var SHOW_RATE_BREAKUP = (masterTableView.get_selectedItems()[0].findElement('cbRateFlag').checked == true) ?"Y" : "N";
                                                var CENSUS_BREAKUP = (masterTableView.get_selectedItems()[0].findElement('cbCensusFlag').checked == true) ? "Y" : "N";
                                                var SHOW_REP_LOC_DUE_BREAKUP =(masterTableView.get_selectedItems()[0].findElement('cbDeptSumm').checked == true) ? "Y" : "N";
                                                PageMethods.RunEmployeeCensusRpt(BIL_HDR_ID,SHOW_RATE_BREAKUP,CENSUS_BREAKUP,SHOW_REP_LOC_DUE_BREAKUP,RunReportSuccess, GenBillFailure);                                                
                                                //break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                var paramlist = "+P_BIL_HDR_ID=" + masterTableView.get_selectedItems()[0].getDataKeyValue("bil_hdr_id") +
                                                    "+P_SHOW_RATE_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbRateFlag').checked == true) ? "Y" : "N") +
                                                    "+P_CENSUS_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbCensusFlag').checked == true) ? "Y" : "N") +
                                                    "+P_SHOW_REP_LOC_DUE_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbDeptSumm').checked == true) ? "Y" : "N");
                                                wsBackStage.GetReportFileName("employee_census", "PDF", paramlist, RunReportSuccess, GenBillFailure);
                                                //break;
                                            }
                                        }
                                    }
                                }
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        var paramlist = "+P_BIL_HDR_ID=" + masterTableView.get_selectedItems()[0].getDataKeyValue("bil_hdr_id") +
                                            "+P_SHOW_RATE_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbRateFlag').checked == true) ? "Y" : "N") +
                                            "+P_CENSUS_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbCensusFlag').checked == true) ? "Y" : "N") +
                                            "+P_SHOW_REP_LOC_DUE_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbDeptSumm').checked == true) ? "Y" : "N");
                                        wsBackStage.GetReportFileName("employee_census", "PDF", paramlist, RunReportSuccess, GenBillFailure);
                                    }
                                    else {
                                        var BIL_HDR_ID = masterTableView.get_selectedItems()[0].getDataKeyValue("bil_hdr_id");
                                        var SHOW_RATE_BREAKUP = (masterTableView.get_selectedItems()[0].findElement('cbRateFlag').checked == true) ?"Y" : "N";
                                        var CENSUS_BREAKUP = (masterTableView.get_selectedItems()[0].findElement('cbCensusFlag').checked == true) ? "Y" : "N";
                                        var SHOW_REP_LOC_DUE_BREAKUP =(masterTableView.get_selectedItems()[0].findElement('cbDeptSumm').checked == true) ? "Y" : "N";
                                        PageMethods.RunEmployeeCensusRpt(BIL_HDR_ID,SHOW_RATE_BREAKUP,CENSUS_BREAKUP,SHOW_REP_LOC_DUE_BREAKUP,RunReportSuccess, GenBillFailure);                                                
                                        
                                    }
                                }
                            }
                            else {
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                var BIL_HDR_ID = masterTableView.get_selectedItems()[0].getDataKeyValue("bil_hdr_id");
                                                var SHOW_RATE_BREAKUP = (masterTableView.get_selectedItems()[0].findElement('cbRateFlag').checked == true) ?"Y" : "N";
                                                var CENSUS_BREAKUP = (masterTableView.get_selectedItems()[0].findElement('cbCensusFlag').checked == true) ? "Y" : "N";
                                                var SHOW_REP_LOC_DUE_BREAKUP =(masterTableView.get_selectedItems()[0].findElement('cbDeptSumm').checked == true) ? "Y" : "N";
                                                PageMethods.RunEmployeeCensusRpt(BIL_HDR_ID,SHOW_RATE_BREAKUP,CENSUS_BREAKUP,SHOW_REP_LOC_DUE_BREAKUP,RunReportSuccess, GenBillFailure);                                                
                                                //break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                var paramlist = "+P_BIL_HDR_ID=" + masterTableView.get_selectedItems()[0].getDataKeyValue("bil_hdr_id") +
                                                    "+P_SHOW_RATE_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbRateFlag').checked == true) ? "Y" : "N") +
                                                    "+P_CENSUS_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbCensusFlag').checked == true) ? "Y" : "N") +
                                                    "+P_SHOW_REP_LOC_DUE_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbDeptSumm').checked == true) ? "Y" : "N");
                                                wsBackStage.GetReportFileName("employee_census_landscape", "PDF", paramlist, RunReportSuccess, GenBillFailure);
                                                //break;
                                            }
                                        }
                                    }
                                }
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                            var paramlist = "+P_BIL_HDR_ID=" + masterTableView.get_selectedItems()[0].getDataKeyValue("bil_hdr_id") +
                                                "+P_SHOW_RATE_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbRateFlag').checked == true) ? "Y" : "N") +
                                                "+P_CENSUS_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbCensusFlag').checked == true) ? "Y" : "N") +
                                                "+P_SHOW_REP_LOC_DUE_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbDeptSumm').checked == true) ? "Y" : "N");
                                            wsBackStage.GetReportFileName("employee_census_landscape", "PDF", paramlist, RunReportSuccess, GenBillFailure);
                                        }
                                        else {
                                                var BIL_HDR_ID = masterTableView.get_selectedItems()[0].getDataKeyValue("bil_hdr_id");
                                                var SHOW_RATE_BREAKUP = (masterTableView.get_selectedItems()[0].findElement('cbRateFlag').checked == true) ?"Y" : "N";
                                                var CENSUS_BREAKUP = (masterTableView.get_selectedItems()[0].findElement('cbCensusFlag').checked == true) ? "Y" : "N";
                                                var SHOW_REP_LOC_DUE_BREAKUP =(masterTableView.get_selectedItems()[0].findElement('cbDeptSumm').checked == true) ? "Y" : "N";
                                                PageMethods.RunEmployeeCensusRpt(BIL_HDR_ID,SHOW_RATE_BREAKUP,CENSUS_BREAKUP,SHOW_REP_LOC_DUE_BREAKUP,RunReportSuccess, GenBillFailure);                                                
                                                //break;
                                        }
                                    }
                                }
                            }
                        }
                    }

                    function GetBillSummarySuccess(result) {
                        ///debugger;
                    <%--var masterTableView = $find("<%= rgGenerateBill.ClientID%>").get_masterTableView();   
                    var reportName = "EmployeeCensus,EmployeeCensus1";
                    var paramlist1 = "+P_BIL_HDR_ID=" + masterTableView.get_selectedItems()[0].getDataKeyValue("bil_hdr_id") +
                         "+P_SHOW_RATE_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbRateFlag').checked == true) ? "Y" : "N") +
                        "+P_SHOW_REP_LOC_DUE_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbDeptSumm').checked == true) ? "Y" : "N");
                    for (i = 0; i < result.length; i++) {
                        var rep_loc_id = result[0].bs_rep_loc_id;
                        var paramlist2 = "+P_BIL_HDR_ID=" + masterTableView.get_selectedItems()[0].getDataKeyValue("bil_hdr_id") +
                            "+P_CENSUS_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbCensusFlag').checked == true) ? "Y" : "N") +
                            "+P_REP_LOC_ID=" + rep_loc_id;
                        var paramlist = paramlist1 + "," + paramlist2
                        wsTelerikReport.RunEmployeeCensusRpt(reportName, paramlist, "PDF", RunReportSuccess, GenBillFailure);
                    }--%>
                        var masterTableView = $find("<%= rgGenerateBill.ClientID%>").get_masterTableView();
                        var rep_loc_id = "";
                        for (i = 0; i < result.length; i++) {
                            //var rep_loc_id = result[i].bs_rep_loc_id;
                            if (rep_loc_id == "") {
                               var rep_loc_id = result[i].bs_rep_loc_id;
                            }
                            else {
                                rep_loc_id = rep_loc_id + "," + result[i].bs_rep_loc_id;
                            }
                        }
                        var BIL_HDR_ID = masterTableView.get_selectedItems()[0].getDataKeyValue("bil_hdr_id");
                        var SHOW_RATE_BREAKUP = (masterTableView.get_selectedItems()[0].findElement('cbRateFlag').checked == true) ? "Y" : "N";
                        var CENSUS_BREAKUP = (masterTableView.get_selectedItems()[0].findElement('cbCensusFlag').checked == true) ? "Y" : "N";
                        var SHOW_REP_LOC_DUE_BREAKUP = (masterTableView.get_selectedItems()[0].findElement('cbDeptSumm').checked == true) ? "Y" : "N";
                        PageMethods.RunEmployeeCensusRpt(BIL_HDR_ID, SHOW_RATE_BREAKUP, CENSUS_BREAKUP, SHOW_REP_LOC_DUE_BREAKUP, rep_loc_id, RunReportSuccess, GenBillFailure);

                        return false;
                    }                    
                    function GetEmployeeCensusLandscapeSuccess(result) {
                        //debugger;
                    <%--var masterTableView = $find("<%= rgGenerateBill.ClientID%>").get_masterTableView();   
                    var reportName = "EmployeeCensus,EmployeeCensus1";
                    var paramlist1 = "+P_BIL_HDR_ID=" + masterTableView.get_selectedItems()[0].getDataKeyValue("bil_hdr_id") +
                         "+P_SHOW_RATE_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbRateFlag').checked == true) ? "Y" : "N") +
                        "+P_SHOW_REP_LOC_DUE_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbDeptSumm').checked == true) ? "Y" : "N");
                    for (i = 0; i < result.length; i++) {
                        var rep_loc_id = result[0].bs_rep_loc_id;
                        var paramlist2 = "+P_BIL_HDR_ID=" + masterTableView.get_selectedItems()[0].getDataKeyValue("bil_hdr_id") +
                            "+P_CENSUS_BREAKUP=" + ((masterTableView.get_selectedItems()[0].findElement('cbCensusFlag').checked == true) ? "Y" : "N") +
                            "+P_REP_LOC_ID=" + rep_loc_id;
                        var paramlist = paramlist1 + "," + paramlist2
                        wsTelerikReport.RunEmployeeCensusRpt(reportName, paramlist, "PDF", RunReportSuccess, GenBillFailure);
                    }--%>
                        var masterTableView = $find("<%= rgGenerateBill.ClientID%>").get_masterTableView();
                        var rep_loc_id = "";
                        for (i = 0; i < result.length; i++) {
                            //var rep_loc_id = result[i].bs_rep_loc_id;
                            if (rep_loc_id == "") {
                               var rep_loc_id = result[i].bs_rep_loc_id;
                            }
                            else {
                                rep_loc_id = rep_loc_id + "," + result[i].bs_rep_loc_id;
                            }
                        }
                        var BIL_HDR_ID = masterTableView.get_selectedItems()[0].getDataKeyValue("bil_hdr_id");
                        var SHOW_RATE_BREAKUP = (masterTableView.get_selectedItems()[0].findElement('cbRateFlag').checked == true) ? "Y" : "N";
                        var CENSUS_BREAKUP = (masterTableView.get_selectedItems()[0].findElement('cbCensusFlag').checked == true) ? "Y" : "N";
                        var SHOW_REP_LOC_DUE_BREAKUP = (masterTableView.get_selectedItems()[0].findElement('cbDeptSumm').checked == true) ? "Y" : "N";
                        PageMethods.RunEmployeeCensusLandscapeRpt(BIL_HDR_ID, SHOW_RATE_BREAKUP, CENSUS_BREAKUP, SHOW_REP_LOC_DUE_BREAKUP, rep_loc_id, RunReportSuccess, GenBillFailure);

                        return false;
                    } 

                    function GetBillSummaryFailure(result) {

                    }

                    //Balance Forward Details
                    function rbBalFwd_OnClientClicking(sender, args) {
                        if ($find("rgGenerateBill").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a Bill.");
                            args.set_cancel(true);
                        }
                    }

                    function rbBalFwd_OnClientClicked(sender, args) {
                        $find("<%= ralpGenBilling.ClientID %>").show("<%= tblGenBillingLoc.ClientID %>");
                    PageMethods.BalFwd($find("<%=rgGenerateBill.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_hdr_id"), BalFwdSuccess, GenBillFailure);
                        return false;
                    }

                    function BalFwdSuccess(result) {
                        if (result.split("|")[0] == "ERROR") {
                            alert(result.split("|")[1]);
                            $find('<%= ralpGenBilling.ClientID %>').hide('<%= tblGenBillingLoc.ClientID %>');
                    }
                    else if (result.split("|")[0] == "SUCCESS") {
                        var paramlist = "+P_BIL_HDR_ID=" + $find("<%=rgGenerateBill.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_hdr_id");
                        if (result.split("|")[1] != 0) {
                            var reportname = "BalFwdDetailsForBillNewlogic";
                            var destformat = "PDF";
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunBillReports(paramlist, reportname, destformat, RunReportSuccess, GenBillFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("bal_fwd_details_for_bill_newlogic", "PDF", paramlist, RunReportSuccess, GenBillFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("bal_fwd_details_for_bill_newlogic", "PDF", paramlist, RunReportSuccess, GenBillFailure);
                                }
                                else {
                                    PageMethods.RunBillReports(paramlist, reportname, destformat, RunReportSuccess, GenBillFailure);
                                }
                            }
                        }
                        else {
                            var reportname = "BalFwdDetailsForBill";
                            var destformat = "xlsx";
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                                // If NewTechnolgy and rdf radio buttons are created
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunBillReports(paramlist, reportname, destformat, RunReportSuccess, GenBillFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("bal_fwd_details_for_bill", "PDF", paramlist, RunReportSuccess, GenBillFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        wsBackStage.GetReportFileName("bal_fwd_details_for_bill", "PDF", paramlist, RunReportSuccess, GenBillFailure);
                                    }
                                    else {
                                        PageMethods.RunBillReports(paramlist, reportname, destformat, RunReportSuccess, GenBillFailure);
                                    }
                                }
                            }
                        }
                    }

                    function RunReportSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find('<%= ralpGenBilling.ClientID %>').hide('<%= tblGenBillingLoc.ClientID %>');
                        return false;
                    }

                    // View(In XLS) Button
                    function rbViewXls_OnClientClicked(sender, args) {
                        $find("<%= ralpGenBilling.ClientID %>").show("<%= tblGenBillingLoc.ClientID %>");
                    PageMethods.GetExcelFileName($find("<%=rgGenerateBill.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_hdr_id"), GetXlsFileNameSuccess, GenBillFailure);
                        return false;
                    }

                    function GetXlsFileNameSuccess(result) {
                        if (result.split("|")[0] == "ERROR") {
                            alert(result.split("|")[1]);
                            $find('<%= ralpGenBilling.ClientID %>').hide('<%= tblGenBillingLoc.ClientID %>');
                    }
                    else if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[1] == "FILE_NAME") {
                            $find('<%= ralpGenBilling.ClientID %>').hide('<%= tblGenBillingLoc.ClientID %>');
                            document.getElementById("<%= hfParam.ClientID%>").value = result.split("|")[2];
                            $find("<%=rbFile.ClientID %>").click();
                        }
                        else {
                            var paramlist = "+P_BIL_HDR_ID=" + $find("rgGenerateBill").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_hdr_id");
                            var reportname = "EcsBillExcelFormat";
                            var destformat = "xlsx";

                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunBillReports(paramlist, reportname, destformat, RunReportSuccess, GenBillFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            if ($find("<%=rgGenerateBill.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bill_status_code") == "NEW") {
                                                $find('<%= ralpGenBilling.ClientID %>').hide('<%= tblGenBillingLoc.ClientID %>');
                                                document.getElementById("<%= hfParam.ClientID%>").value = result.split("|")[2];
                                                $find("<%=rbFile.ClientID %>").click();
                                            }
                                            else {
                                                wsBackStage.GetReportFileName("ecs_bill_excel_format", "DELIMITEDDATA+DELIMITED_HDR=NO", paramlist, RunReportExcelSuccess, GenBillFailure);
                                            }
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    if ($find("<%=rgGenerateBill.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bill_status_code") == "NEW") {
                                        $find('<%= ralpGenBilling.ClientID %>').hide('<%= tblGenBillingLoc.ClientID %>');
                                        document.getElementById("<%= hfParam.ClientID%>").value = result.split("|")[2];
                                        $find("<%=rbFile.ClientID %>").click();
                                        }
                                        else {
                                            wsBackStage.GetReportFileName("ecs_bill_excel_format", "DELIMITEDDATA+DELIMITED_HDR=NO", paramlist, RunReportExcelSuccess, GenBillFailure);
                                        }
                                    }
                                    else {
                                        PageMethods.RunBillReports(paramlist, reportname, destformat, RunReportSuccess, GenBillFailure);
                                    }
                                }
                            }
                        }

                    }

                    function RunReportExcelSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                    }
                    $find('<%= ralpGenBilling.ClientID %>').hide('<%= tblGenBillingLoc.ClientID %>');
                        return false;
                    }

                    function rbViewXls_OnClientClicking(sender, args) {
                        if ($find("rgGenerateBill").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a Bill.");
                            args.set_cancel(true);
                        }
                    }

                    //Activity Button
                    function rbActivities_OnClientClicking(sender, args) {
                        if ($find("rgGenerateBill").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a Bill.");
                            args.set_cancel(true);
                        }
                        else {
                            BindrgActivity();
                            $find("<%= rwActivity.ClientID%>").set_title("ACTIVITIES FOR " + $find("rgGenBillingLoc").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_num") + " -" + $find("rgGenBillingLoc").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rep_loc_code") + ": BILL " + $find("rgGenerateBill").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_period_start_date") + " TO " + $find("rgGenerateBill").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_period_end_date"));
                        $find("<%= rwActivity.ClientID%>").show();
                            return false;
                        }
                    }



                    function rgActivity_OnRowDataBound(sender, args) {
                        var cbprint = args.get_item().findElement("cbprint");
                        if (cbprint != null) {
                            if (args.get_dataItem()["print_flag"] == "Y")
                                cbprint.checked = true;
                            else
                                cbprint.checked = false;
                        }
                        var lblAction = args.get_item().findElement("lblAction");
                        if (lblAction != null) {
                            if (args.get_dataItem()["action"] == "T")
                                lblAction.innerHTML = "Terminated";
                            else if (args.get_dataItem()["action"] == "M")
                                lblAction.innerHTML = "Modified";
                            else if (args.get_dataItem()["action"] == "A")
                                lblAction.innerHTML = "Added";
                        }
                        if (document.getElementById("<%= hfBilActId.ClientID%>").value == args.get_dataItem()["bil_act_id"]) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                        }
                    }

                    function rgActivity_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Edit") {
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                            document.getElementById("<%= hfBilActId.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bil_act_id");
                        $telerik.findControl(document, "rtbAction").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("action"));
                        $telerik.findControl(document, "rtbScript").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("script"));
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("print_flag") == "Y")
                            $telerik.findElement(document, "cbPrintflag").checked = true;
                        else
                            $telerik.findElement(document, "cbPrintflag").checked = false;
                        var Action = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("action");
                        if (Action != null) {
                            if (Action == "T")
                                $telerik.findControl(document, "rtbAction").set_value("Terminated");
                            else if (Action == "M")
                                $telerik.findControl(document, "rtbAction").set_value("Modified");
                            else if (Action == "A")
                                $telerik.findControl(document, "rtbAction").set_value("Added");
                        }
                        document.getElementById("<%= rtbAction.ClientID %>").readOnly = true;
                        document.getElementById("<%= rtbScript.ClientID %>").readOnly = false;
                        var Action = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("action");
                        var ActionTitle = "";
                        if (Action == "T")
                            ActionTitle = "Terminated";
                        else if (Action == "M")
                            ActionTitle = "Modified";
                        else if (Action == "A")
                            ActionTitle = "Added";
                        $find("<%= rwActivityEdit.ClientID%>").set_title("Edit Activity: " + ActionTitle);
                        $find("<%= rwActivityEdit.ClientID%>").show();
                        }
                    }

                    function rwActivity_OnClientClose(sender, args) {
                        document.getElementById("<%= hfActivity.ClientID %>").value = "";
                    }

                    function rbSaveActivity_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("vgActivity")) {
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%=ralpGenBilling.ClientID %>").show("<%=tblGenBillingLoc.ClientID %>");
                        var cbPrintflag = document.getElementById("<%= cbPrintflag.ClientID %>").checked == true ? "Y" : "N";
                        PageMethods.ManageActivities(document.getElementById("<%= hfBilActId.ClientID%>").value, cbPrintflag, $find("<%= rtbScript.ClientID %>").get_value(), ManageActivitiesSuccess, GenBillFailure);
                        }
                        return false;
                    }


                    function ManageActivitiesSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfBilActId.ClientID%>").value = result.split("|")[1];
                        $find("<%=ralpGenBilling.ClientID %>").hide("<%=tblGenBillingLoc.ClientID %>");
                        $find("<%=rwActivityEdit.ClientID %>").close();
                        BindrgActivity();
                        return false;
                    }
                    else {
                        $find("<%=ralpGenBilling.ClientID %>").hide("<%=tblGenBillingLoc.ClientID %>");
                            alert(result.split("|")[1]);
                        }
                    }

                    function rbCancelActivity_OnClientClicked(sender, args) {
                        $find("<%=rwActivityEdit.ClientID %>").close();
                        return false;
                    }

                    function cbSelectAll_OnClientClicked(sender) {
                        var Grid = $find("<%= rgGenBillingLoc.ClientID%>").get_masterTableView();
                        var count = Grid.get_dataItems().length;
                        var index, row;
                        for (index = 0; index < count; index++) {
                            row = Grid.get_dataItems()[index];
                            if (sender.checked) {
                                document.getElementById(row.findElement("cbSelect").id).checked = true;
                                Grid.selectItem(Grid.get_dataItems()[index].get_element());
                            }
                            else {
                                Grid.get_dataItems()[index].set_selected(false);
                                document.getElementById(row.findElement("cbSelect").id).checked = false;
                            }
                        }
                        if (count > 1) {
                            Grid.selectItem(Grid.get_dataItems()[0].get_element());
                        }
                    }

                    function cbSelect_onclick(sender) {
                        var Index = sender.getAttribute("Index");
                        if (sender.checked == false) {
                            $find("<%=rgGenBillingLoc.ClientID %>").get_masterTableView().get_dataItems()[Index].set_selected(false);
                        if ($telerik.findElement(document, "cbSelectAll").checked == true)
                            $telerik.findElement(document, "cbSelectAll").checked = false;
                    }
                    else {
                        $find("<%= rgGenBillingLoc.ClientID %>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                            sender.checked = true;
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
            <table id="tblGenBillingLoc" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgGenBillingLoc" runat="server" AllowPaging="true" AllowSorting="true"
                                        AllowFilteringByColumn="true" Width="100%" HeaderStyle-Font-Bold="true" AllowMultiColumnSorting="true"
                                        OnkeyDown="gridKeyDown(event);" PageSize="50" PagerStyle-AlwaysVisible="true"
                                        AllowMultiRowSelection="true" GridLines="None">
                                        <ClientSettings EnablePostBackOnRowClick="false">
                                            <ClientEvents OnGridCreated="GridCreated" OnCommand="rgGenBillingLoc_OnCommand" OnRowDataBound="rgGenBillingLoc_OnRowDataBound"
                                                OnRowSelected="OnRowSelected" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <Selecting AllowRowSelect="true" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                            Width="100%" ClientDataKeyNames="grp_id,description,rep_loc_code,grp_num,name,rep_loc_id,company_name">
                                            <CommandItemTemplate>
                                                <table id="tblReportLoc" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 1%"></td>
                                                        <td>
                                                            <telerik:RadButton ID="rbGetReportingLocation" runat="server" CommandName="GetReportingLocation"
                                                                AutoPostBack="false" Text="Get ReportingLocation (F8)" ToolTip="Get ReportingLocation (F8)"
                                                                OnClientClicking="rbGetReportingLocation_OnClientClicking">
                                                            </telerik:RadButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 30px;">
                                                            <asp:LinkButton ID="lnkRepLocClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkRepLocClearFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 30px">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <NoRecordsTemplate>
                                                No records to display.
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                                    HeaderText="Group Num" SortExpression="grp_num" FilterControlWidth="77%" AllowFiltering="true"
                                                    UniqueName="grp_num" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                    AllowSorting="true">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbGroupfilter" runat="server" EmptyMessage="" Width="95px"
                                                            HighlightTemplatedItems="true" OnClientItemsRequested="rcbGroupfilter_OnClientItemsRequested"
                                                            OnClientItemsRequesting="rcbGroupFilter_OnClientItemsRequesting" DataTextField="grp_num"
                                                            DataValueField="grp_id" DropDownWidth="370px" AutoPostBackOnFilter="true" EnableLoadOnDemand="true"
                                                            Filter="StartsWith" MarkFirstMatch="true">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="width: 70px; min-width: 70px; max-width: 70px;">
                                                                            <asp:Label ID="lblGroup" runat="server" Text="Group #"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 250px; min-width: 250px; max-width: 250px;">
                                                                            <asp:Label ID="lblLocfilter" runat="server" Text="GroupName">
                                                                            </asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" align="left" style="width: 70px; min-width: 70px; max-width: 70px;">
                                                            #= Text #
                                                        </td>
                                                        <td valign="top" align="left" style="width: 250px; min-width: 250px; max-width: 250px;">
                                                            #=  Attributes.name #
                                                        </td>
                                                     </tr>
                                                </table>
                                                            </ClientItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblGrp" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </FilterTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="12%" Font-Bold="true"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="12%" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name column"
                                                    HeaderText="Name" UniqueName="name" AutoPostBackOnFilter="false" FilterControlWidth="77%"
                                                    CurrentFilterFunction="StartsWith" SortExpression="name" AllowFiltering="true">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35%" Wrap="true"
                                                        Font-Bold="true" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="35%" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="rep_loc_code" FilterControlAltText="Filter rep_loc_code column"
                                                    HeaderText="Location" SortExpression="rep_loc_code" UniqueName="rep_loc_code"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false" FilterControlWidth="65%"
                                                    AllowFiltering="true">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="12%" Font-Bold="true"
                                                        Wrap="true" />
                                                    <ItemStyle HorizontalAlign="Left" Width="12%" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                    UniqueName="description" SortExpression="description" FilterControlWidth="65%"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false" HeaderText="Location"
                                                    AllowFiltering="true">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25%" Font-Bold="true" />
                                                    <ItemStyle HorizontalAlign="Left" Width="25%" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="company_name" FilterControlAltText="Filter company_name column" UniqueName="company_name" SortExpression="company_name"
                                                    FilterControlWidth="80%" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" HeaderText="Company Name">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="22%" Font-Bold="true"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="22%" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn DataField="Selectbill" FilterControlAltText="Filter Selectbill column"
                                                    AutoPostBackOnFilter="false" HeaderText="Sel ?" UniqueName="Selectbill" FilterControlWidth="100%"
                                                    AllowFiltering="false" AllowSorting="false" CurrentFilterFunction="StartsWith"
                                                    SortExpression="Selectbill">
                                                    <HeaderTemplate>
                                                        <asp:Label ID="lblSelectAll" Text="Sel ?" runat="server">
                                                        </asp:Label>
                                                        <asp:CheckBox ID="cbSelectAll" runat="server" AutoPostBack="false" Checked="false"
                                                            onclick="return cbSelectAll_OnClientClicked(this);" CssClass="SmallCheckbox" />
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbSelect" runat="server" onclick="return cbSelect_onclick(this);"
                                                            CssClass="SmallCheckbox" />
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Width="7%" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="true" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:HiddenField ID="hfRepLocId" runat="server" />
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td valign="middle" style="padding-left: 6px">
                                                <asp:CheckBox ID="cbInactive" runat="server" AutoPostBack="false" Checked="false"
                                                    OnClick="return cbInactive_OnClick(this);" />
                                            </td>
                                            <td valign="middle">
                                                <asp:Label ID="lblInactive" runat="server" Text="Inactive?" CssClass="SmallCheckbox">
                                                </asp:Label>
                                            </td>
                                            <td valign="middle" style="padding-left: 6px">
                                                <asp:CheckBox ID="cbCancelled" runat="server" AutoPostBack="false" Checked="false"
                                                    OnClick="return cbCancelled_OnClick(this);" />
                                            </td>
                                            <td valign="middle">
                                                <asp:Label ID="lblCancelled" runat="server" Text="Cancelled?" CssClass="SmallCheckbox">
                                                </asp:Label>
                                            </td>
                                            <td valign="middle" style="padding-left: 50px">
                                                <asp:Label ID="lblYear" runat="server" Text="Year" />
                                            </td>
                                            <td valign="top" style="padding-left: 2px">
                                                <telerik:RadNumericTextBox ID="rtbYear" Width="40px" runat="server" NumberFormat-GroupSeparator=""
                                                    NumberFormat-DecimalDigits="0" MaxLength="4">
                                                </telerik:RadNumericTextBox>
                                            </td>
                                            <td valign="middle" style="padding-left: 60px">
                                                <asp:Label ID="lblMonth" runat="server" Text="Month" />
                                            </td>
                                            <td valign="top" style="padding-left: 2px">
                                                <telerik:RadComboBox ID="rcbMonth" runat="server" Width="90px" MarkFirstMatch="True"
                                                    EmptyMessage="Select">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="January" Value="01" />
                                                        <telerik:RadComboBoxItem Text="February" Value="02" />
                                                        <telerik:RadComboBoxItem Text="March" Value="03" />
                                                        <telerik:RadComboBoxItem Text="April" Value="04" />
                                                        <telerik:RadComboBoxItem Text="May" Value="05" />
                                                        <telerik:RadComboBoxItem Text="June" Value="06" />
                                                        <telerik:RadComboBoxItem Text="July" Value="07" />
                                                        <telerik:RadComboBoxItem Text="August" Value="08" />
                                                        <telerik:RadComboBoxItem Text="September" Value="09" />
                                                        <telerik:RadComboBoxItem Text="October" Value="10" />
                                                        <telerik:RadComboBoxItem Text="November" Value="11" />
                                                        <telerik:RadComboBoxItem Text="December" Value="12" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td valign="top" style="padding-left: 70px">
                                                <telerik:RadButton ID="rbGenerate" Text="Generate" ToolTip="Enter value for Generate"
                                                    Width="120px" runat="server" AutoPostBack="false" OnClientClicking="rbGenerate_OnClientClicking">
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
                                    <telerik:RadGrid ID="rgGenerateBill" runat="server" AutoGenerateColumns="false" AllowPaging="true"
                                        AllowCustomPaging="true" PagerStyle-AlwaysVisible="true" PageSize="50" AllowSorting="true"
                                        GroupPanelPosition="Top" GridLines="None" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                        AllowFilteringByColumn="true">
                                        <ValidationSettings ValidationGroup="vgGenerateBill" />
                                        <ClientSettings EnablePostBackOnRowClick="false">
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <ClientEvents OnGridCreated="GridCreated" OnCommand="rgGenerateBill_OnCommand" OnRowDataBound="rgGenerateBill_OnRowDataBound" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" Width="100%" AllowMultiColumnSorting="true"
                                            CommandItemDisplay="Top" ClientDataKeyNames="bil_hdr_id,bil_rate_break,bil_census_break ,rep_loc_summary_flag,bil_period_start_date,bil_period_end_date,bill_num,bill_status_code,memo,void_reason">
                                            <CommandItemTemplate>
                                                <table id="tblGenBill" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 1%"></td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:Label ID="lblBills" runat="server" Text="Bills" SkinID="NoBold">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="70px" style="white-space: nowrap">
                                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap;" width="35px">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" UniqueName="GenBillEditCmdClmn">
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridTemplateColumn DataField="bil_rate_break" HeaderText="Rate Break?" FilterControlWidth="60%"
                                                    AutoPostBackOnFilter="true" UniqueName="bil_rate_break" FilterControlAltText="Filter bil_rate_break  column"
                                                    SortExpression="bil_rate_break">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbRateBreak" runat="server" Filter="StartsWith" AutoPostBack="false"
                                                            MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbRateBreak_OnClientSelectedIndexChanged"
                                                            Width="50px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("bil_rate_break").CurrentFilterValue %>'>
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbRateBreak" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbRateBreak_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("bil_rate_break", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("bil_rate_break", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbRateFlag" runat="server" TabIndex="3" CssClass="SmallCheckbox" />
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbRateFlag" runat="server" CssClass="SmallCheckbox" />
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Width="70px" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="true" />
                                                    <ItemStyle HorizontalAlign="Center" Width="70px" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="bil_census_break" FilterControlAltText="Filter bil_census_break column"
                                                    HeaderText="Census Break?" SortExpression="bil_census_break" UniqueName="bil_census_break"
                                                    FilterControlWidth="90%" AutoPostBackOnFilter="true">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbCensusBreak" runat="server" Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("bil_census_break").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbCensusBreak_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbCensusBreak" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbCensusBreak_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("bil_census_break", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("bil_census_break", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbCensusFlag" runat="server" CssClass="SmallCheckbox" />
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Width="7%" VerticalAlign="Top" Font-Bold="true" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="rep_loc_summary_flag" FilterControlAltText="Filter rep_loc_summary_flag column"
                                                    FilterControlWidth="91%" AutoPostBackOnFilter="true" HeaderText="Dept Summary?"
                                                    SortExpression="rep_loc_summary_flag" UniqueName="rep_loc_summary_flag">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbDeptSummary" runat="server" Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("rep_loc_summary_flag").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbDeptSummary_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbDeptSummary" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbDeptSummary_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("rep_loc_summary_flag", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("rep_loc_summary_flag", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbDeptSumm" runat="server" CssClass="SmallCheckbox" />
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Width="8%" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="Center" Width="8%" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridDateTimeColumn DataField="bil_period_start_date" HeaderText="Period Start Date"
                                                    DataFormatString="{0:MM-dd-yy}" FilterControlWidth="57%" HeaderStyle-Width="12%"
                                                    PickerType="None" SortExpression="bil_period_start_date" FilterDateFormat="MM-dd-yyyy"
                                                    UniqueName="bil_period_start_date" ItemStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Width="12%" ReadOnly="true" HeaderStyle-HorizontalAlign="Center"
                                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false"
                                                    CurrentFilterFunction="EqualTo">
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridDateTimeColumn DataField="bil_period_end_date" HeaderText="Period End Date"
                                                    DataFormatString="{0:MM-dd-yy}" FilterControlWidth="57%" HeaderStyle-Width="12%"
                                                    PickerType="None" SortExpression="bil_period_end_date" FilterDateFormat="MM-dd-yyyy"
                                                    UniqueName="bil_period_end_date" ItemStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true"
                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Width="12%" ReadOnly="true" HeaderStyle-HorizontalAlign="Center"
                                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false"
                                                    CurrentFilterFunction="EqualTo">
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridBoundColumn DataField="bill_num" FilterControlAltText="Filter bill_num column"
                                                    FilterControlWidth="60%" HeaderText="Bill Number" SortExpression="bill_num" UniqueName="bill_num"
                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                    <HeaderStyle HorizontalAlign="Center" Width="8%" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="Right" Width="8%" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="bill_status_code" UniqueName="bill_status_code"
                                                    SortExpression="bill_status_code" FilterControlWidth="60%" HeaderText="Status"
                                                    AutoPostBackOnFilter="true" FilterControlAltText="Filter bill_status_code column"
                                                    CurrentFilterFunction="StartsWith">
                                                    <HeaderStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="left" Width="10%" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn DataField="memo" SortExpression="memo" FilterControlAltText="Filter memo column"
                                                    UniqueName="memo" HeaderText="Memo" FilterControlWidth="86%" AutoPostBackOnFilter="true"
                                                    CurrentFilterFunction="StartsWith">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbMemo" runat="server" TabIndex="1" Width="85%" MaxLength="255">
                                                        </telerik:RadTextBox>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblmemo" runat="server" SkinID="NoBold">
                                                        </asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Width="20%" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="left" Width="20%" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="void_reason" FilterControlAltText="Filter void_reason column"
                                                    SortExpression="void_reason" FilterControlWidth="68%" HeaderText="Void Reason"
                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" UniqueName="void_reason">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbvoidreason" runat="server" MaxLength="255" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblvoidreason" runat="server" SkinID="NoBold">
                                                        </asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Width="20%" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="left" Width="20%" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td valign="top" style="padding-left: 20px">
                                                <telerik:RadButton ID="rbAllocation" Width="105px" Text="Allocation" runat="server"
                                                    ToolTip="Enter value for Allocation" OnClientClicking="rbAllocation_OnClientClicking"
                                                    OnClientClicked="rbAllocation_OnClientClicked" AutoPostBack="false">
                                                </telerik:RadButton>
                                            </td>
                                            <td valign="top" style="padding-left: 30px">
                                                <telerik:RadButton ID="rbActivities" Width="100px" Text="Activities" runat="server"
                                                    ToolTip="Enter value for Activities" OnClientClicking="rbActivities_OnClientClicking"
                                                    AutoPostBack="false">
                                                </telerik:RadButton>
                                            </td>
                                            <td valign="top" style="padding-left: 30px">
                                                <telerik:RadButton ID="rbVoid" Width="90px" Text="Void" runat="server" OnClientClicking="rbVoid_OnClientClicking"
                                                    ToolTip="Enter value for Void" AutoPostBack="false">
                                                </telerik:RadButton>
                                                <telerik:RadButton ID="rbHfVoid" runat="server" Style="display: none;" AutoPostBack="true">
                                                </telerik:RadButton>
                                            </td>
                                            <td valign="top" style="padding-left: 30px">
                                                <telerik:RadButton ID="rbViewPdf" Width="110px" Text="View ( in PDF )" runat="server"
                                                    ToolTip="Enter value for View ( in PDF )" AutoPostBack="false" OnClientClicking="rbViewPdf_OnClientClicking"
                                                    OnClientClicked="rbViewPdf_OnClientClicked">
                                                </telerik:RadButton>
                                            </td>
                                            <td valign="top" style="padding-left: 30px">
                                                <telerik:RadButton ID="rbBalFwd" Width="120px" Text="Bal Fwd Details" runat="server"
                                                    ToolTip="Enter value for Bal Fwd Details" AutoPostBack="false" OnClientClicking="rbBalFwd_OnClientClicking"
                                                    OnClientClicked="rbBalFwd_OnClientClicked">
                                                </telerik:RadButton>
                                            </td>
                                            <td valign="top" style="padding-left: 30px">
                                                <telerik:RadButton ID="rbViewXls" Width="120px" Text="View ( in XLS )" runat="server"
                                                    ToolTip="Enter value for View ( in XLS )" AutoPostBack="false" OnClientClicking="rbViewXls_OnClientClicking"
                                                    OnClientClicked="rbViewXls_OnClientClicked">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                        <table id="tblGenerateBill" runat="server" width="100%" style="display: none;">
                            <tr>
                                <td>
                                    <telerik:RadWindow ID="rwGenerateBill" runat="server" Modal="true" VisibleStatusbar="false"
                                        Behaviors="Move,Close" Width="450px" Height="200px" KeepInScreenBounds="true">
                                        <ContentTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td valign="top" width="70px">
                                                        <asp:Label ID="lblMemo" runat="server" Text="Memo"></asp:Label>
                                                    </td>
                                                    <td valign="top" width="120px">
                                                        <telerik:RadTextBox ID="rtbmemo" TextMode="MultiLine" TabIndex="1" runat="server"
                                                            Width="250px" MaxLength="255" Style="text-transform: uppercase;">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td align="left" valign="top">
                                                        <asp:Label ID="lblVoidreason" runat="server" Text="Void Reason"></asp:Label>
                                                    </td>
                                                    <td align="left" valign="top" style="width: 20px">
                                                        <telerik:RadTextBox ID="rtbvoidreason" TabIndex="2" TextMode="MultiLine" runat="server"
                                                            Width="250px" MaxLength="255" Style="text-transform: uppercase;">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblRfvoidreason" runat="server" ForeColor="Red" Text="*">
                                                        </asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvVoidReason" runat="server" Display="Dynamic" ErrorMessage="Please enter Void Reason"
                                                            ForeColor="Red" ValidationGroup="vgGenerateBill" ControlToValidate="rtbvoidreason">
                                                        </asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table width="100%">
                                                <tr align="center">
                                                    <td>
                                                        <telerik:RadButton ID="rbSaveBill" runat="server" Text="Save" AutoPostBack="false"
                                                            TabIndex="3" CausesValidation="true" ValidationGroup="vgGenerateBill" ToolTip="Save"
                                                            OnClientClicking="rbSaveBill_OnClientClicking">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbCancelBill" runat="server" Text="Cancel" AutoPostBack="false"
                                                            TabIndex="4" ToolTip="Cancel" OnClientClicked="rbCancelBill_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ContentTemplate>
                                    </telerik:RadWindow>
                                </td>
                            </tr>
                        </table>
                        <table id="tblActivityEditWindow" runat="server" width="100%" style="display: none;">
                            <tr>
                                <td>
                                    <telerik:RadWindow ID="rwActivityEdit" runat="server" Modal="true" VisibleStatusbar="false"
                                        Behaviors="Move,Close" Width="550px" Height="200px" KeepInScreenBounds="true">
                                        <ContentTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td valign="top" width="70px">
                                                        <asp:Label ID="lblPrintflag" runat="server" Text="Print?">
                                                        </asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:CheckBox ID="cbPrintflag" runat="server" CssClass="SmallCheckbox" />
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td align="left" valign="top">
                                                        <asp:Label ID="lblAction" runat="server" Text="Action:">
                                                        </asp:Label>
                                                    </td>
                                                    <td align="left" valign="top" style="width: 20px">
                                                        <telerik:RadTextBox ID="rtbAction" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td align="left" valign="top">
                                                        <asp:Label ID="lblScript" runat="server" Text="Script:"></asp:Label>
                                                    </td>
                                                    <td align="left" valign="top" style="width: 20px">
                                                        <telerik:RadTextBox ID="rtbScript" TextMode="MultiLine" runat="server" Width="400px"
                                                            MaxLength="200" Style="text-transform: uppercase;">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfScript1" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvScript1" runat="server" ControlToValidate="rtbScript"
                                                            Display="Dynamic" ErrorMessage="<br/>Please enter the Script" ForeColor="Red"
                                                            ValidationGroup="vgActivity"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table width="100%">
                                                <tr align="center">
                                                    <td>
                                                        <telerik:RadButton ID="rbSaveActivity" runat="server" Text="Save" AutoPostBack="false"
                                                            CausesValidation="true" ValidationGroup="vgGenerateBill" ToolTip="Save" OnClientClicking="rbSaveActivity_OnClientClicking">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbCancelActivity" runat="server" Text="Cancel" AutoPostBack="false"
                                                            ToolTip="Cancel" OnClientClicked="rbCancelActivity_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ContentTemplate>
                                    </telerik:RadWindow>
                                </td>
                            </tr>
                        </table>
                        <telerik:RadWindow ID="rwActivity" runat="server" VisibleStatusbar="false" Behaviors="Close, Move"
                            Width="860px" Height="350px" EnableShadow="true" Modal="true" KeepInScreenBounds="true"
                            OnClientClose="rwActivity_OnClientClose">
                            <ContentTemplate>
                                <table id="tbActivity" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgActivity" Width="100%" runat="server" GridLines="None" PageSize="100"
                                                GroupPanelPosition="Top">
                                                <ValidationSettings ValidationGroup="vgActivity" />
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <Selecting AllowRowSelect="True" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnCommand="rgActivity_OnCommand" OnRowDataBound="rgActivity_OnRowDataBound"
                                                        OnGridCreated="GridCreated" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" Width="100%" ClientDataKeyNames="action,script,print_flag,bil_hdr_id,bil_act_id">
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" UniqueName="GenBillEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="print" HeaderText="Print?" UniqueName="print">
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbprint" runat="server" CssClass="SmallCheckbox" Enabled="false" />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="7%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="true" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="action" HeaderText="Action" SortExpression="action"
                                                            UniqueName="action">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAction" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="script" HeaderText="Script" SortExpression="script"
                                                            UniqueName="script">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbScript" runat="server" TabIndex="2" TextMode="MultiLine"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    MaxLength="200" Width="" Style="text-transform: uppercase">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                             #= script #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="410px" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" Width="410px" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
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
            </table>
            <asp:HiddenField ID="hfBilHdrId" runat="server" />
            <asp:HiddenField ID="hfparam" runat="server" />
            <asp:HiddenField ID="hfActivity" runat="server" />
            <asp:HiddenField ID="hfBilActId" runat="server" />
            <asp:HiddenField ID="hfCommandName" runat="server" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
        </div>
    </form>
</body>
</html>
