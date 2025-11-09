<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollWorkQueue.aspx.vb"
    Inherits="Payroll_PayrollWorkQueue" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPayrollWorkQueue" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPayrollWorkQueue" runat="server" AsyncPostBackTimeout="9000"
            EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadWindowManager ID="rwmPayrollWorkQueue" runat="server" Localization-Cancel="No"
            Localization-OK="Yes" Skin="Web20">
        </telerik:RadWindowManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPayrollWorkQueue" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPayrollWorkQueue" runat="server">
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPayrollWorkQueue" runat="server">
            <script type="text/javascript">
                var checkBoxStatus = "PendingOnly";

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";

                }

                var UserName = '<%=Session("UserName") %>'
                var mode = "";

                function pageLoad() {
                    document.getElementById("<%= tblrcbgroups.ClientID%>").style.display = "none";
                    document.getElementById("<%= tdCheckStartdate.ClientID%>").style.display = "none";
                    var rgPayAddlCharges = $find("<%= rgPayAddlCharges.ClientID %>");
                    rgPayAddlCharges.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgPayAddlCharges.get_element(), "LnkAddlClearFilter").style.display = "none";
                    BindPayrollTxns();
                    return false;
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
                    browserWinHeight = (browserWinHeight - 320);

                    var scrollArea = sender.GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.35;

                    if (provdecidedHt < 50)
                        provdecidedHt = 50;

                    if (scrollArea != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 5 + "px";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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

                function PayrollWorkQueue_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rgPayrollTxns_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindPayrollTxns();
                    }
                    if (args.get_commandName() == "Edit") {
                        sender.clearSelectedItems();
                        sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].set_selected(true);
                        var payschid = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("payroll_sch_id");
                        document.getElementById("<%=hfPaytxnId.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pay_txn_id");
                        document.getElementById("<%=hfClientPrcId.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("client_prc_id");
                        var PayName = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("payroll_name");

                        var grp_num = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("grp_num");
                        if (grp_num != null) {
                            $find("<%= rtbGroupNumEdit.ClientID%>").set_value(grp_num);
                        }
                        else {
                            $find("<%= rtbGroupNumEdit.ClientID%>").set_value("");
                        }

                        var check_date = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("check_date");
                        if (check_date != null) {
                            $find("<%= rdpCheckDate.ClientID%>").set_selectedDate(new Date(check_date));
                        }
                        else {
                            $find("<%= rdpCheckDate.ClientID%>").set_selectedDate(null);
                        }
                        var trial_payroll_flag = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("trial_payroll_flag");
                        if (trial_payroll_flag == "Y") {
                            document.getElementById("<%= rwChkTrialPayrollflag.ClientID%>").checked = true;
                        }
                        else {
                            document.getElementById("<%= rwChkTrialPayrollflag.ClientID%>").checked = false;
                        }
                        var status = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("status");
                        var rcbStatus = $find("<%= rcbStatus.ClientID%>");
                        if (status != null) {
                            rcbStatus.findItemByText(status).select();
                        }
                        else {
                            rcbStatus.set_text("");
                            rcbStatus.set_value("");
                        }
                        Page_ClientValidate("valPayrollTxns");

                        var Payroll_type = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Payroll_type");
                        if (Payroll_type != null) {
                            $find("<%= rtbPayrollType.ClientID%>").set_value(Payroll_type);
                        }
                        else {
                            $find("<%= rtbPayrollType.ClientID%>").set_value("");
                        }
                        var legal_name = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("legal_name");
                        if (legal_name != null) {
                            $find("<%= rtblegalname.ClientID%>").set_value(legal_name);
                        }
                        else {
                            $find("<%= rtblegalname.ClientID%>").set_value("");
                        }
                        var payroll_name = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("payroll_name");
                        var rcbPayrollName = $find("<%= rcbPayrollName.ClientID%>");
                        if (payroll_name != null) {
                            rcbPayrollName.set_text(payroll_name);
                            rcbPayrollName.set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("payroll_sch_id"));
                        }
                        else {
                            rcbPayrollName.set_text("");
                            rcbPayrollName.set_value("");
                        }
                        Page_ClientValidate("valPayrollTxns");

                        var description = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description");
                        if (description != null) {
                            $find("<%= rtbDescription.ClientID%>").set_value(description);
                        }
                        else {
                            $find("<%= rtbDescription.ClientID%>").set_value("");
                        }
                        var pay_period_start_date = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pay_period_start_date");
                        if (pay_period_start_date != null) {
                            $find("<%= rtbstartdate.ClientID%>").set_value(pay_period_start_date);
                        }
                        else {
                            $find("<%= rtbstartdate.ClientID%>").set_value("");
                        }
                        var pay_period_end_date = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pay_period_end_date");
                        if (pay_period_end_date != null) {
                            $find("<%= rtbenddateperiod.ClientID%>").set_value(pay_period_end_date);
                        }
                        else {
                            $find("<%= rtbenddateperiod.ClientID%>").set_value("");
                        }
                        var username = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("username");
                        if (username != null) {
                            $find("<%= rtbusername.ClientID%>").set_value(username);
                        }
                        else {
                            $find("<%= rtbusername.ClientID%>").set_value("");
                        }
                        var payroll_message = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("payroll_message");
                        if (payroll_message != null) {
                            $find("<%= rtbPayrollMessage.ClientID%>").set_value(payroll_message);
                        }
                        else {
                            $find("<%= rtbPayrollMessage.ClientID%>").set_value("");
                        }
                        var process_date = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("process_date");
                        if (process_date != null) {
                            $find("<%= rdpProcessDate.ClientID%>").set_selectedDate(new Date(process_date));
                        }
                        else {
                            $find("<%= rdpProcessDate.ClientID%>").set_selectedDate(null);
                        }
                        var pay_period_number = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pay_period_number");
                        if (pay_period_number != null) {
                            $find("<%= rntbPayPrdNumber.ClientID%>").set_value(pay_period_number);
                        }
                        else {
                            $find("<%= rntbPayPrdNumber.ClientID%>").set_value("");
                        }
                        var pay_period_number_mtd = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pay_period_number_mtd");
                        if (pay_period_number_mtd != null) {
                            $find("<%= rntbPayPrdNumberMtd.ClientID%>").set_value(pay_period_number_mtd);
                        }
                        else {
                            $find("<%= rntbPayPrdNumberMtd.ClientID%>").set_value("");
                        }
                        var load_def_reg_hours = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("load_def_reg_hours");
                        var rcbLoadDefRegHours = $find("<%= rcbLoadDefRegHours.ClientID%>");
                        if (load_def_reg_hours != null) {
                            rcbLoadDefRegHours.findItemByText(load_def_reg_hours).select();
                        }
                        else {
                            rcbLoadDefRegHours.set_text("");
                            rcbLoadDefRegHours.set_value("");
                        }
                        Page_ClientValidate("valPayrollHdrs");
                        var clientddFlag = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("clientddFlag");
                        if (clientddFlag == "Y") {
                            document.getElementById("<%= chkBlockDDPayrolledit.ClientID%>").checked = true;
                        }
                        else {
                            document.getElementById("<%= chkBlockDDPayrolledit.ClientID%>").checked = false;
                        }
                        var payrollddFlag = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("payrollddFlag");
                        if (payrollddFlag == "Y") {
                            document.getElementById("<%= chkPayrollddflagedit.ClientID%>").checked = true;
                        }
                        else {
                            document.getElementById("<%= chkPayrollddflagedit.ClientID%>").checked = false;
                        }
                        $find("<%= rwPayrollTxnsSave.ClientID %>").set_title("Edit Group : " + grp_num + " Edit Payroll Check date: " + check_date);
                        $find("<%= rwPayrollTxnsSave.ClientID %>").show();
                        $find("<%= rdpCheckDate.ClientID %>").get_dateInput().focus();
                    }
                }

                function rwPayrollTxnsSave_OnClientClose(sender, args) {
                    var rcbPayrollName = $find("<%= rcbPayrollName.ClientID%>");
                    rcbPayrollName.clearItems();
                    rcbPayrollName.clearSelection();
                }

                function BindPayrollTxns() {
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                    var rgPayrollTxns = $find("<%= rgPayrollTxns.ClientID%>").get_masterTableView();
                    var FilterExp = getfilterExpressionQuery();
                    var chkFromDate = "";
                    var chkToDate = "";
                    if ($find("<%= rdpChkStartDt.ClientID %>").get_selectedDate() != null) {
                        chkFromDate = $find("<%= rdpChkStartDt.ClientID %>").get_selectedDate().format("dd-MMM-yy");
                    }
                    if ($find("<%= rdpChkEndDt.ClientID %>").get_selectedDate() != null) {
                        chkToDate = $find("<%= rdpChkEndDt.ClientID %>").get_selectedDate().format("dd-MMM-yy");
                    }
                    PageMethods.GetPayrollTxns(checkBoxStatus, document.getElementById("<%=hfClientGrpId.ClientID %>").value, chkFromDate, chkToDate, rgPayrollTxns.get_currentPageIndex(), rgPayrollTxns.get_pageSize(), rgPayrollTxns.get_sortExpressions().toString(), FilterExp, GetPayrollTxnsSuccess, GetPayrollTxnsFailure);
                    return false;
                }

                function GetPayrollTxnsSuccess(Result) {
                    var rgPayrollTxns = $find("<%= rgPayrollTxns.ClientID%>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgPayrollTxns.set_virtualItemCount(Result[0].RowCount);
                            rgPayrollTxns.set_dataSource(Result);
                            rgPayrollTxns.clearSelectedItems();
                            rgPayrollTxns.dataBind();
                            radGrid_OnGridCreated($find("<%= rgPayrollTxns.ClientID%>"), '');
                            if (rgPayrollTxns.get_selectedItems().length == 0)
                                rgPayrollTxns.selectItem(rgPayrollTxns.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPayrollTxn();
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    return false;
                }

                function GetPayrollTxnsFailure(Result) {
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    alert(Result.get_messgae());
                    return false;
                }

                function BindEmptyPayrollTxn() {
                    var rgPayrollTxns = $find("<%= rgPayrollTxns.ClientID%>").get_masterTableView();
                    rgPayrollTxns.clearSelectedItems();
                    rgPayrollTxns.set_virtualItemCount(0);
                    rgPayrollTxns.set_dataSource(new Array());
                    rgPayrollTxns.dataBind();
                    radGrid_OnGridCreated($find("<%= rgPayrollTxns.ClientID %>"), '');
                    BindEmptyPayrollHeader();
                    BindEmptyPayrollReports();
                }

                function rbAll_OnClientClicking(sender, args) {
                    checkBoxStatus = "All";
                    document.getElementById("<%= tblFontbold.ClientID%>").style.fontWeight = "bold";
                    document.getElementById("<%= tblrcbgroups.ClientID%>").style.display = "";
                    document.getElementById("<%= tdCheckStartdate.ClientID%>").style.display = "";
                    Clearfilter();

                    wsBackStage.GetServerCurrentDate(GetServerCurrentDateSuccess, GetServerCurrentDateFailure);
                    function GetServerCurrentDateSuccess(retDate) {
                        $find("<%= rdpChkStartDt.ClientID %>").set_selectedDate(new Date(retDate.getFullYear(), retDate.getMonth(), 1));
                        $find("<%= rdpChkEndDt.ClientID %>").set_selectedDate(new Date(retDate.getFullYear(), retDate.getMonth() + 1, 0));
                    }
                    function GetServerCurrentDateFailure(retVal) {
                        alert(retVal.get_message());
                    }
                    BindEmptyPayrollTxn();
                    return false;
                }


                function getFilterQuery(fieldName, FieldValue, filterFunction) {
                    var FilterExpressionVal = "";
                    var strExpression;
                    switch (filterFunction) {
                        case "NoFilter":
                            FilterExpressionVal = " 1 = 1";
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
                                FilterExpressionVal = String.format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, new Date(strExpression[0]).format("dd-MMM-yy"), new Date(strExpression[1]).format("dd-MMM-yy"));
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

                function getfilterExpressionQuery() {
                    var FilterExpressionQuery = "";
                    var l_filterExpression = "";

                    var rgPayrollTxns = $find("<%= rgPayrollTxns.ClientID %>");
                    var filterRow = $telerik.$(rgPayrollTxns.get_element()).find(".rgFilterRow");
                    if (filterRow.length >= 1) {
                        var Group = $telerik.findElement(filterRow[0], "grp_num");
                        var checkdate = $telerik.findElement(filterRow[0], "check_date");
                        var rcbtrialpayrollflag = $telerik.findControl(filterRow[0], "rcbtrialpayrollflag");
                        var rcbStatus = $telerik.findControl(filterRow[0], "rcbStatus");
                        var rcbPayrollType = $telerik.findControl(filterRow[0], "rcbPayrollType");
                        var Client = $telerik.findElement(filterRow[0], "legal_name");
                        var payrollname = $telerik.findElement(filterRow[0], "payroll_name");
                        var description = $telerik.findElement(filterRow[0], "description");
                        var payperiodstartdate = $telerik.findElement(filterRow[0], "pay_period_start_date");
                        var payperiodenddate = $telerik.findElement(filterRow[0], "pay_period_end_date");
                        var username = $telerik.findElement(filterRow[0], "username");
                        var payrollmessage = $telerik.findElement(filterRow[0], "payroll_message");
                        var processdate = $telerik.findElement(filterRow[0], "process_date");
                        var payperiodnumber = $telerik.findElement(filterRow[0], "pay_period_number");
                        var payperiodnumbermtd = $telerik.findElement(filterRow[0], "pay_period_number_mtd");
                        var rcbLoadDefRegHours = $telerik.findControl(filterRow[0], "rcbLoadDefRegHours");
                        var rcbBlockDDClientFlag = $telerik.findControl(filterRow[0], "rcbBlockDDClientFlag");
                        var rcbBlockDDPayrollFlag = $telerik.findControl(filterRow[0], "rcbBlockDDPayrollFlag");

                        if (Group.value != "") {
                            FilterExpressionQuery = getFilterQuery("grp_num", Group.value, rgPayrollTxns.get_masterTableView().getColumnByUniqueName("grp_num").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (checkdate.value != "") {
                            FilterExpressionQuery = getFilterQuery("check_date", new Date(checkdate.value).format("dd-MMM-yy"), rgPayrollTxns.get_masterTableView().getColumnByUniqueName("check_date").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (rcbtrialpayrollflag.get_value() != "") {
                            var FilterFunction = "";
                            if (rcbtrialpayrollflag.get_value() == "All") {
                                FilterFunction = "NoFilter";
                            }
                            else {
                                FilterFunction = "EqualTo";
                            }
                            FilterExpressionQuery = getFilterQuery("trial_payroll_flag", rcbtrialpayrollflag.get_value(), FilterFunction);
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (rcbStatus.get_value() != "") {
                            var FilterFunction = "";
                            if (rcbStatus.get_value() == "All") {
                                FilterFunction = "NoFilter";
                            }
                            else {
                                FilterFunction = "EqualTo";
                            }
                            FilterExpressionQuery = getFilterQuery("Status", rcbStatus.get_value(), FilterFunction);
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (rcbPayrollType.get_value() != "") {
                            var FilterFunction = "";
                            if (rcbPayrollType.get_value() == "All") {
                                FilterFunction = "NoFilter";
                            }
                            else {
                                FilterFunction = "EqualTo";
                            }
                            FilterExpressionQuery = getFilterQuery("Payroll_type", rcbPayrollType.get_value(), FilterFunction);
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (Client.value != "") {
                            FilterExpressionQuery = getFilterQuery("legal_name", Client.value, rgPayrollTxns.get_masterTableView().getColumnByUniqueName("legal_name").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (payrollname.value != "") {
                            FilterExpressionQuery = getFilterQuery("payroll_name", payrollname.value, rgPayrollTxns.get_masterTableView().getColumnByUniqueName("payroll_name").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (description.value != "") {
                            FilterExpressionQuery = getFilterQuery("description", description.value, rgPayrollTxns.get_masterTableView().getColumnByUniqueName("description").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (payperiodstartdate.value != "") {
                            FilterExpressionQuery = getFilterQuery("pay_period_start_date", new Date(payperiodstartdate.value).format("dd-MMM-yy"), rgPayrollTxns.get_masterTableView().getColumnByUniqueName("pay_period_start_date").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (payperiodenddate.value != "") {
                            FilterExpressionQuery = getFilterQuery("pay_period_end_date", new Date(payperiodenddate.value).format("dd-MMM-yy"), rgPayrollTxns.get_masterTableView().getColumnByUniqueName("pay_period_end_date").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (username.value != "") {
                            FilterExpressionQuery = getFilterQuery("username", username.value, rgPayrollTxns.get_masterTableView().getColumnByUniqueName("username").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (payrollmessage.value != "") {
                            FilterExpressionQuery = getFilterQuery("payroll_message", payrollmessage.value, rgPayrollTxns.get_masterTableView().getColumnByUniqueName("payroll_message").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (processdate.value != "") {
                            FilterExpressionQuery = getFilterQuery("process_date", new Date(processdate.value).format("dd-MMM-yy"), rgPayrollTxns.get_masterTableView().getColumnByUniqueName("process_date").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (payperiodnumber.value != "") {
                            FilterExpressionQuery = getFilterQuery("pay_period_number", payperiodnumber.value, rgPayrollTxns.get_masterTableView().getColumnByUniqueName("pay_period_number").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (payperiodnumbermtd.value != "") {
                            FilterExpressionQuery = getFilterQuery("pay_period_number_mtd", payperiodnumbermtd.value, rgPayrollTxns.get_masterTableView().getColumnByUniqueName("pay_period_number_mtd").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (rcbLoadDefRegHours.get_value() != "") {
                            var FilterFunction = "";
                            if (rcbLoadDefRegHours.get_value() == "No_Filter") {
                                FilterFunction = "NoFilter";
                            }
                            else {
                                FilterFunction = "EqualTo";
                            }
                            FilterExpressionQuery = getFilterQuery("load_def_reg_hours", rcbLoadDefRegHours.get_value(), FilterFunction);
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (rcbBlockDDClientFlag.get_value() != "") {
                            var FilterFunction = "";
                            if (rcbBlockDDClientFlag.get_value() == "All") {
                                FilterFunction = "NoFilter";
                            }
                            else {
                                FilterFunction = "EqualTo";
                            }
                            FilterExpressionQuery = getFilterQuery("clientddFlag", rcbBlockDDClientFlag.get_value(), FilterFunction);
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }

                        if (rcbBlockDDPayrollFlag.get_value() != "") {
                            var FilterFunction = "";
                            if (rcbBlockDDPayrollFlag.get_value() == "All") {
                                FilterFunction = "NoFilter";
                            }
                            else {
                                FilterFunction = "EqualTo";
                            }
                            FilterExpressionQuery = getFilterQuery("payrollddFlag", rcbBlockDDPayrollFlag.get_value(), FilterFunction);
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        return l_filterExpression;
                    }
                    else
                        return l_filterExpression;
                }


                function rbPendingOnly_OnClientClicking(sender, args) {
                    checkBoxStatus = "PendingOnly";
                    document.getElementById("<%= tblFontbold.ClientID%>").style.fontWeight = "bold";
                    document.getElementById("<%= tblrcbgroups.ClientID%>").style.display = "none";
                    document.getElementById("<%= tdCheckStartdate.ClientID%>").style.display = "none";
                    Clearfilter();
                    BindPayrollTxns();
                    return false;
                }

                function rbNew_OnClientClicking(sender, args) {
                    checkBoxStatus = "New";
                    document.getElementById("<%= tblFontbold.ClientID%>").style.fontWeight = "bold";
                    document.getElementById("<%= tblrcbgroups.ClientID%>").style.display = "none";
                    document.getElementById("<%= tdCheckStartdate.ClientID%>").style.display = "none";
                    Clearfilter();
                    BindPayrollTxns();
                    return false;
                }

                function rbTrial_OnClientClicking(sender, args) {
                    checkBoxStatus = "Trial";
                    document.getElementById("<%= tblFontbold.ClientID%>").style.fontWeight = "bold";
                    document.getElementById("<%= tblrcbgroups.ClientID%>").style.display = "none";
                    document.getElementById("<%= tdCheckStartdate.ClientID%>").style.display = "none";
                    Clearfilter();
                    BindPayrollTxns();
                    return false;
                }

                //------------------------ rcbPayrollName comboBox begin-----------------------------------------

                function rcbPayrollName_ClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcb_OnClientItemsRequested(sender, args) {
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


                function rbGetAllTxn_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("ValPayWork")) {
                        args.set_cancel(true);
                    }
                    else {
                        if (checkBoxStatus == "All") {
                            var rgPayrollTxns = $find("<%= rgPayrollTxns.ClientID %>");
                            var filterRow = $telerik.$(rgPayrollTxns.get_element()).find(".rgFilterRow");
                            var Group = $telerik.findElement(filterRow[0], "grp_num");
                            var rcbtrialpayrollflag = $telerik.findElement(filterRow[0], "rcbtrialpayrollflag");
                            var checkdate = $telerik.findElement(filterRow[0], "check_date");
                            var rcbStatus = $telerik.findControl(filterRow[0], "rcbStatus");
                            var rcbPayrollType = $telerik.findControl(filterRow[0], "rcbPayrollType");
                            var Client = $telerik.findElement(filterRow[0], "legal_name");
                            var payrollname = $telerik.findElement(filterRow[0], "payroll_name");
                            var description = $telerik.findElement(filterRow[0], "description");
                            var payperiodstartdate = $telerik.findElement(filterRow[0], "pay_period_start_date");
                            var payperiodenddate = $telerik.findElement(filterRow[0], "pay_period_end_date");
                            var username = $telerik.findElement(filterRow[0], "username");
                            var payrollmessage = $telerik.findElement(filterRow[0], "payroll_message");
                            var processdate = $telerik.findElement(filterRow[0], "process_date");
                            var payperiodnumber = $telerik.findElement(filterRow[0], "pay_period_number");
                            var payperiodnumbermtd = $telerik.findElement(filterRow[0], "pay_period_number_mtd");
                            var rcbLoadDefRegHours = $telerik.findControl(filterRow[0], "rcbLoadDefRegHours");
                            var rcbBlockDDClientFlag = $telerik.findControl(filterRow[0], "rcbBlockDDClientFlag");
                            var rcbBlockDDPayrollFlag = $telerik.findControl(filterRow[0], "rcbBlockDDPayrollFlag");
                            if (document.getElementById("<%=hfClientGrpId.ClientID %>").value == "" && $find("<%= rdpChkStartDt.ClientID %>").get_selectedDate() == null && $find("<%= rdpChkEndDt.ClientID %>").get_selectedDate() == null
                                && Group.value == "" && checkdate.value == "" && rcbStatus.get_value() == "All" && rcbPayrollType.get_value() == "All" && Client.value == "" && payrollname.value == "" && description.value == "" && payperiodstartdate.value == "" && payperiodenddate.value == "" && username.value == "" && payrollmessage.value == "" && processdate.value == "" && payperiodnumber.value == ""
                                && payperiodnumbermtd.value == "" && rcbLoadDefRegHours.get_value() == "No_Filter" && rcbBlockDDClientFlag.get_value() == "All" && rcbBlockDDPayrollFlag.get_value() == "All" && rcbtrialpayrollflag.get_value == "All") {
                                BindEmptyPayrollTxn();
                                alert("Please select a criteria");
                            }
                            else {
                                BindPayrollTxns();
                            }
                        }
                        else {
                            BindPayrollTxns();
                        }
                    }
                }

                function rbClear_OnClientClicked(sender, args) {
                    if (checkBoxStatus == "PendingOnly" || checkBoxStatus == "New") {
                        Clearfilter();
                        BindPayrollTxns();
                    }
                    else {
                        Clearfilter();
                        document.getElementById("<%=hfClientGrpId.ClientID %>").value = "";
                        BindEmptyPayrollTxn();
                    }
                }

                function Clearfilter() {
                    var rgPayrollTxns = $find("<%= rgPayrollTxns.ClientID %>");
                    var filterRow = $telerik.$(rgPayrollTxns.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "grp_num").value = "";
                    $telerik.findElement(filterRow[0], "check_date").value = "";
                    var rcbtrialpayrollflag = $telerik.findControl(filterRow[0], "rcbtrialpayrollflag");
                    var rcbstatus = $telerik.findControl(filterRow[0], "rcbStatus");
                    var rcbPayrollType = $telerik.findControl(filterRow[0], "rcbPayrollType");
                    $telerik.findElement(filterRow[0], "legal_name").value = "";
                    $telerik.findElement(filterRow[0], "payroll_name").value = "";
                    $telerik.findElement(filterRow[0], "description").value = "";
                    $telerik.findElement(filterRow[0], "pay_period_start_date").value = "";
                    $telerik.findElement(filterRow[0], "pay_period_end_date").value = "";
                    $telerik.findElement(filterRow[0], "username").value = "";
                    $telerik.findElement(filterRow[0], "payroll_message").value = "";
                    $telerik.findElement(filterRow[0], "process_date").value = "";
                    $telerik.findElement(filterRow[0], "pay_period_number").value = "";
                    $telerik.findElement(filterRow[0], "pay_period_number_mtd").value = "";
                    var LoadDefRegHours = $telerik.findControl(filterRow[0], "rcbLoadDefRegHours");
                    var rcbBlockDDClientFlag = $telerik.findControl(filterRow[0], "rcbBlockDDClientFlag");
                    var rcbBlockDDPayrollFlag = $telerik.findControl(filterRow[0], "rcbBlockDDPayrollFlag");
                    $find("<%= rdpChkStartDt.ClientID %>").set_selectedDate(null);
                    $find("<%= rdpChkEndDt.ClientID %>").set_selectedDate(null);
                    $find("<%= rcbPayrollGroups.ClientID%>").set_text("");
                    $find("<%= rcbPayrollGroups.ClientID%>").set_value("");
                    $find("<%= rtbGroupNum.ClientID%>").set_value("");

                    rgPayrollTxns.get_masterTableView().get_filterExpressions().clear();

                    if (rcbstatus.get_value() != "All") {
                        rcbstatus.findItemByText("All").select();
                    }
                    if (rcbPayrollType.get_value() != "All") {
                        rcbPayrollType.findItemByText("All").select();
                    }
                    if (LoadDefRegHours.get_value() != "No Filter") {
                        LoadDefRegHours.findItemByText("No Filter").select();
                    }
                    if (rcbBlockDDClientFlag.get_value() != "All") {
                        rcbBlockDDClientFlag.findItemByText("All").select();
                    }
                    if (rcbBlockDDPayrollFlag.get_value() != "All") {
                        rcbBlockDDPayrollFlag.findItemByText("All").select();
                    }
                    if (rcbtrialpayrollflag.get_value() != "All") {
                        rcbtrialpayrollflag.findItemByText("All").select();
                    }
                }

                function rbSchSave_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valPayrollTxns")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= rwPayrollTxnsSave.ClientID%>");
                        var payroll_sch_id = $find(sender.get_id().replace("rbSchSave", "rcbPayrollName")).get_value();
                        var cliPrcID = document.getElementById("<%=hfClientPrcId.ClientID%>").value;
                        PageMethods.UpdatePayTxns(document.getElementById("<%=hfPaytxnId.ClientID%>").value, $find("<%= rdpCheckDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy"), $find("<%= rcbStatus.ClientID%>").get_text(),
                        $find("<%= rtbDescription.ClientID%>").get_value(), $find("<%= rtbPayrollMessage.ClientID%>").get_value().toUpperCase(), $find("<%= rdpProcessDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy"), $find("<%= rntbPayPrdNumber.ClientID%>").get_value(),
                        $find("<%= rntbPayPrdNumberMtd.ClientID%>").get_value(), $find("<%= rcbLoadDefRegHours.ClientID%>").get_text(), document.getElementById("<%= chkPayrollddflagedit.ClientID%>").checked == true ? "Y" : "N", cliPrcID, payroll_sch_id, UpdatePayTxnsSuccess, UpdatePayTxnsFailure);
                    }
                    return false;
                }


                function UpdatePayTxnsSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwPayrollTxnsSave.ClientID %>").close();
                        document.getElementById("<%=hfPaytxnId.ClientID%>").value = result.split("|")[1];
                        BindPayrollTxns();
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= rwPayrollTxnsSave.ClientID%>");
                    return false;
                }

                function UpdatePayTxnsFailure(result) {
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= rwPayrollTxnsSave.ClientID%>");
                    alert(result.get_message());
                }

                function rbSchCancel_OnClientClicked(sender, args) {
                    $find("<%= rwPayrollTxnsSave.ClientID %>").close();
                }

                function rgPayrollTxns_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%=hfPaytxnId.ClientID%>").value == args.get_item().get_dataItem().pay_txn_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                        document.getElementById("<%=hfPaytxnId.ClientID%>").value = "";
                    }
                    var clientddFlag = args.get_dataItem()["clientddFlag"];
                    var chkBlockDDClient = document.createElement("input");
                    chkBlockDDClient.type = "checkbox";
                    chkBlockDDClient.disabled = true;
                    chkBlockDDClient.style.height = '10px';
                    chkBlockDDClient.style.width = '10px';

                    if (clientddFlag == "Y") {
                        chkBlockDDClient.checked = true;
                    }
                    else {
                        chkBlockDDClient.checked = false;
                    }
                    if (args.get_item().get_cell("clientddFlag").children.length >= 1) {
                        args.get_item().get_cell("clientddFlag").removeChild(args.get_item().get_cell("clientddFlag").childNodes[1]);
                    }
                    args.get_item().get_cell("clientddFlag").appendChild(chkBlockDDClient);


                    var payrollddFlag = args.get_dataItem()["payrollddFlag"];
                    var chkBlockDDPayroll = document.createElement("input");
                    chkBlockDDPayroll.type = "checkbox";
                    chkBlockDDPayroll.disabled = true;
                    chkBlockDDPayroll.style.height = '10px';
                    chkBlockDDPayroll.style.width = '10px';

                    if (payrollddFlag == "Y") {
                        chkBlockDDPayroll.checked = true;
                    }
                    else {
                        chkBlockDDPayroll.checked = false;
                    }
                    if (args.get_item().get_cell("payrollddFlag").children.length >= 1) {
                        args.get_item().get_cell("payrollddFlag").removeChild(args.get_item().get_cell("payrollddFlag").childNodes[1]);
                    }
                    args.get_item().get_cell("payrollddFlag").appendChild(chkBlockDDPayroll);

                    var trialpayrollflag = args.get_dataItem()["trial_payroll_flag"];
                    var chkTrialPayrollFlag = document.createElement("input");
                    chkTrialPayrollFlag.type = "checkbox";
                    chkTrialPayrollFlag.disabled = true;
                    chkTrialPayrollFlag.style.height = '10px';
                    chkTrialPayrollFlag.style.width = '10px';

                    if (trialpayrollflag == "Y") {
                        chkTrialPayrollFlag.checked = true;
                    }
                    else {
                        chkTrialPayrollFlag.checked = false;
                    }
                    if (args.get_item().get_cell("trial_payroll_flag").children.length >= 1) {
                        args.get_item().get_cell("trial_payroll_flag").removeChild(args.get_item().get_cell("trial_payroll_flag").childNodes[1]);
                    }
                    args.get_item().get_cell("trial_payroll_flag").appendChild(chkTrialPayrollFlag);
                }

                //---------------------------rcbPayrollGroups grid - begin------------------------------------------
                var alertFlag = "YES";
                function rcbPayrollGroups_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["Addtional_res"] = "N";
                    args.get_context()["Tax_year"] = "";
                    args.get_context()["PayCliInfo"] = "";
                }


                function rcbPayrollGroups_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%=hfClientGrpId.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("grp_id");
                        $find("<%= rtbGroupNum.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                }

                function rcbPayrollGroups_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rtbGroupNum.ClientID %>").set_value("");
                        document.getElementById("<%=hfClientGrpId.ClientID %>").value = "";
                    }
                }


                function rcbPayrollName_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        var payroll_name = args.get_item().get_attributes().getAttribute("payroll_name");
                        var client_prc_id = args.get_item().get_attributes().getAttribute("client_prc_id");
                        document.getElementById("hfClientPrcId").value = client_prc_id;

                        $find(sender.get_id().replace("rcbPayrollName", "rdpCheckDate")).set_selectedDate(new Date(args.get_item().get_attributes().getAttribute("payroll_check_date")));
                        $find(sender.get_id().replace("rcbPayrollName", "rtbstartdate")).set_value(args.get_item().get_attributes().getAttribute("pay_period_start_date"));
                        $find(sender.get_id().replace("rcbPayrollName", "rntbPayPrdNumberMtd")).set_value(args.get_item().get_attributes().getAttribute("pay_period_number_mtd"));
                        $find(sender.get_id().replace("rcbPayrollName", "rtbenddateperiod")).set_value(args.get_item().get_attributes().getAttribute("pay_period_end_date"));
                        $find(sender.get_id().replace("rcbPayrollName", "rntbPayPrdNumber")).set_value(args.get_item().get_attributes().getAttribute("pay_period_number"));
                        $find(sender.get_id().replace("rcbPayrollName", "rdpProcessDate")).set_selectedDate(new Date(args.get_item().get_attributes().getAttribute("payroll_date")));
                    }
                    Page_ClientValidate("valPayrollTxns");
                }

                //------------------------------ PayrollHeader grid -begin --------------------------------------

                function rgPayrollHdrs_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort") {
                        BindPayrollHeader();
                    }
                    if (args.get_commandName() == "Edit") {
                        sender.clearSelectedItems();
                        sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].set_selected(true);
                        var PAY_HDR_STATUS = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PAY_HDR_STATUS");
                        document.getElementById("<%= hfPayrollhdrEditID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PAY_HDR_ID");
                        var rcbPayHdrStatus = $find("<%= rcbPayHdrStatus.ClientID%>");
                        if (PAY_HDR_STATUS != null) {
                            rcbPayHdrStatus.findItemByText(PAY_HDR_STATUS).select();

                        }
                        else {
                            rcbPayHdrStatus.set_text("");
                            rcbPayHdrStatus.set_value("");
                        }
                        Page_ClientValidate("valPayrollHdrs");
                        $find("<%= rwEditPayrollHdr.ClientID %>").set_title("Edit Payroll Hdrs: " + PAY_HDR_STATUS);
                        $find("<%= rwEditPayrollHdr.ClientID %>").show();
                        $find("<%= rcbPayHdrStatus.ClientID%>").get_inputDomElement().focus();
                    }
                }

                function rbPayrollHdrsave_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valPayrollHdrs")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblpayrollhdr.ClientID%>");
                        PageMethods.UpdatePayrollHdr(document.getElementById("<%= hfPayrollhdrEditID.ClientID%>").value, $find("<%= rcbPayHdrStatus.ClientID%>").get_text(), UpdatePayrollHdrSuccess, UpdatePayrollHdrFailure);
                    }
                    return false;
                }

                function UpdatePayrollHdrSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwEditPayrollHdr.ClientID %>").close();
                        document.getElementById("<%= hfPayrollhdrEditID.ClientID%>").value = result.split("|")[1];
                        BindPayrollHeader();
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblpayrollhdr.ClientID%>");
                    return false;
                }

                function UpdatePayrollHdrFailure(result) {
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblpayrollhdr.ClientID%>");
                    alert(result.get_message());
                }

                function rbcancelPayrollHdr_OnClientClicked(sender, args) {
                    $find("<%= rwEditPayrollHdr.ClientID %>").close();
                }

                function rgPayrollTxns_OnRowSelected(sender, args) {
                    BindPayrollHeader();
                }

                function BindPayrollHeader() {
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                    var rgPayrollHdrs = $find("<%= rgPayrollHdrs.ClientID%>").get_masterTableView();
                    var PaytxnId = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pay_txn_id");
                    PageMethods.GetPayrollHeader(PaytxnId, rgPayrollHdrs.get_sortExpressions().toString(), GetPayrollHeaderSuccess, GetPayrollHeaderFailure);
                    return false;
                }

                function GetPayrollHeaderSuccess(result) {
                    var rgPayrollHdrs = $find("<%= rgPayrollHdrs.ClientID%>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgPayrollHdrs.set_virtualItemCount(result[0].RowCount);
                            rgPayrollHdrs.set_dataSource(result);
                            rgPayrollHdrs.clearSelectedItems();
                            rgPayrollHdrs.dataBind();
                            radGrid_OnGridCreated($find("<%= rgPayrollHdrs.ClientID%>"), '');
                            if (rgPayrollHdrs.get_selectedItems().length == 0)
                                rgPayrollHdrs.selectItem(rgPayrollHdrs.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPayrollHeader();
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    return false;
                }

                function GetPayrollHeaderFailure(result) {
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    alert(result.get_message());
                }

                function BindEmptyPayrollHeader() {
                    var rgPayrollHdrs = $find("<%= rgPayrollHdrs.ClientID%>").get_masterTableView();
                    rgPayrollHdrs.clearSelectedItems();
                    rgPayrollHdrs.set_virtualItemCount(0);
                    rgPayrollHdrs.set_dataSource(new Array());
                    rgPayrollHdrs.dataBind();
                    radGrid_OnGridCreated($find("<%= rgPayrollHdrs.ClientID %>"), '');
                    BindEmptyPayrollReports();
                }

                function gridKeyDown(sender, evt) {
                    if (evt.keyCode == 119) {
                        document.activeElement.blur();
                        setTimeout(function () {
                            rbGetAllTxn.click();
                        }, 50);
                        return false;
                    }
                }

                function rgPayrollHdrs_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfPayrollhdrEditID.ClientID%>").value == args.get_item().get_dataItem().PAY_HDR_ID) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                        document.getElementById("<%= hfPayrollhdrEditID.ClientID%>").value = "";
                    }
                    var lnkKillpayroll = document.createElement("a");
                    lnkKillpayroll.href = "Kill Payroll";
                    lnkKillpayroll.innerHTML = "Kill Payroll";
                    lnkKillpayroll.style.color = "#0000ff";
                    lnkKillpayroll.setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                    lnkKillpayroll.setAttribute("onclick", "lnkKillpayroll_OnClientClick(this); return false;");
                    if (args.get_item().get_cell("Kill_Payroll").children.length >= 1) {
                        args.get_item().get_cell("Kill_Payroll").removeChild(args.get_item().get_cell("Kill_Payroll").childNodes[1]);
                    }
                    args.get_item().get_cell("Kill_Payroll").appendChild(lnkKillpayroll);

                    if (UserName == "ECS" || UserName == "YourRepName" || UserName == "NLCARTER") {
                        var rgPayrollHdrs = $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView();
                        var Kill_Payroll = rgPayrollHdrs.getColumnByUniqueName("Kill_Payroll");
                        rgPayrollHdrs.showColumn(Kill_Payroll.get_element().cellIndex);
                    }
                    else {
                        var rgPayrollHdrs = $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView();
                        var Kill_Payroll = rgPayrollHdrs.getColumnByUniqueName("Kill_Payroll");
                        rgPayrollHdrs.hideColumn(Kill_Payroll.get_element().cellIndex);
                    }
                }


                //----------------------------- Button function - begin  ----------------------------------------

                function rbPrePayroll_OnClientClicked(sender, args) {
                    var pay_txn_id;
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                    if ($find("<%= rgPayrollTxns.ClientID %>").get_selectedItems().length > 0) {
                        pay_txn_id = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pay_txn_id");
                    }
                    else {
                        pay_txn_id = "";
                    }
                    // Added by Divyaeswari R on 01-Oct-2020 for PayrollInputValidationReport
                    var Paramlist = "+P_PAY_TXN_ID=" + pay_txn_id + "+PARAMFORM=NO";
                    var trdxParamList = "+P_PAY_TXN_ID=" + pay_txn_id + "|" + "+P_PAY_TXN_ID=" + pay_txn_id;
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunPayrollWorkQueueReport("PayrollInputValidation|SubPayrollInputValidation", trdxParamList, "PDF", RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("payroll_input_validation", "PDF", Paramlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("payroll_input_validation", "PDF", Paramlist, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunPayrollWorkQueueReport("PayrollInputValidation|SubPayrollInputValidation", trdxParamList, "PDF", RunReportSuccess, RunReportFailure);
                        }
                    }
                    return false;
                }
                    
                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find('<%=rbfile.ClientID %>').click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    return false;
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    alert(retval.get_message());
                }


                function rbProcess_OnClientClicking(sender, args) {
                    if ($find("rgPayrollTxns").get_masterTableView().get_selectedItems().length == 0) {
                        args.set_cancel(true);
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                    var pay_txn_id = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pay_txn_id");
                    document.getElementById("<%=hfPaytxnId.ClientID%>").value = pay_txn_id;
                    PageMethods.GetProcess(pay_txn_id, GetProcessSucess, GetProcessFailure)
                }

                function GetProcessSucess(retval) {
                    if (retval == "SUCCESS") {
                        BindPayrollTxns();
                        alert("Payroll Processed");
                    }
                    else {
                        alert(retval);
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    return false;
                }

                function GetProcessFailure(retval) {
                    alert(retval.get_message());
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                }

                function rbRemove_OnClientClicking(sender, args) {
                    var CheckDate = ""
                    var grpnum = ""
                    if ($find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        args.set_cancel(true);
                    }
                    else {
                        CheckDate = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("check_date");
                        grpnum = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_num");
                        CheckDate = new Date(CheckDate.toString()).format("MM-dd-yyyy");
                        if (!confirm("Are you sure you want to remove the Payroll Txn GROUP: " + grpnum + " -Check Date: " + CheckDate + "?")) {
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                            var pay_txn_id = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pay_txn_id");
                            PageMethods.GetRemoveProcess(pay_txn_id, GetRemoveProcessSucess, GetRemoveProcessFailure);
                        }
                    }
                    return false;
                }


                function GetRemoveProcessSucess(retVal) {
                    if (retVal == "SUCCESS") {
                        BindPayrollTxns();
                        alert("Payroll Hdr Removed");
                    }
                    else {
                        alert(retVal);
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    return false;
                }

                function GetRemoveProcessFailure(retVal) {
                    alert(retVal.get_message());
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                }


                function rbRemoveSubmit_OnClientClicking(sender, args) {
                    var CheckDate = ""
                    var grpnum = ""
                    if ($find("rgPayrollTxns").get_masterTableView().get_selectedItems().length == 0) {
                        args.set_cancel(true);
                    }
                    else {
                        CheckDate = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("check_date");
                        grpnum = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_num");
                        CheckDate = new Date(CheckDate.toString()).format("MM-dd-yyyy");
                        if (!confirm("Are you sure you want to remove the Payroll Txn GROUP: " + grpnum + " -Check Date: " + CheckDate + " and place it back in submitted status" + "?")) {
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                            var pay_txn_id = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pay_txn_id");
                            document.getElementById("hfPaytxnId").value = pay_txn_id;
                            PageMethods.GetRemoveSubmitProcess(pay_txn_id, GetRemoveSubmitProcessSucess, GetRemoveSubmitProcessFailure);
                        }
                    }
                    return false;
                }

                function GetRemoveSubmitProcessSucess(retVal) {
                    if (retVal == "SUCCESS") {
                        BindPayrollTxns();
                        alert("Payroll Hdr Removed and Txn Status changed to Submitted");
                    }
                    else {
                        alert(retVal);
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    return false;
                }

                function GetRemoveSubmitProcessFailure(retVal) {
                    alert(retVal.get_message());
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                }

                function rbFinalProcess_OnClientClicking(sender, args) {
                    if ($find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        var PayStatus = $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PAY_HDR_STATUS");
                        var CheckDate;
                        if ($find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            CheckDate = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("check_date");
                            CheckDate = new Date(CheckDate).format("MM-dd-yyyy");
                        }
                        if (PayStatus != "EXAMINED") {
                            alert("Current Payroll Status should be in EXAMINED for Final Processing");
                            args.set_cancel(true);
                        }
                        else {
                            if (confirm("Are you sure want to process this Payroll Check Date - " + CheckDate + " ?")) {
                                var Pay_Hdr_id = $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PAY_HDR_ID");
                                var Pay_txn_id = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pay_txn_id");
                                PageMethods.GetFinalProcess(Pay_Hdr_id, Pay_txn_id, GetFinalProcessSuccess, GetFinalProcessFailure)
                            }
                            else {
                                return false;
                            }
                        }
                    }
                    else {
                        alert("Please select a Payroll");
                        args.set_cancel(true);
                    }
                    return false;
                }

                function GetFinalProcessSuccess(retVal) {
                    if (retVal == "SUCCESS") {
                        BindPayrollTxns();
                        alert("Final Payroll - Process Request has been submitted");
                    }
                    else {
                        alert(retVal);
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    return false;
                }

                function GetFinalProcessFailure(retVal) {
                    alert(retVal.get_message());
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                }

                function rbChangetoConversion_OnClientClicking(sender, args) {
                    if ($find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        var PayStatus = $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PAY_HDR_STATUS");
                        var CheckDate;
                        if ($find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            CheckDate = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("check_date");
                            CheckDate = new Date(CheckDate).format("MM-dd-yyyy");
                        }
                        if (PayStatus != "EXAMINED") {
                            alert("Current Payroll Status should be in EXAMINED for Conversion");
                            args.set_cancel(true);
                        }
                        else {
                            if (confirm("Are you sure want to Convert this Payroll Check Date - " + CheckDate + " ?")) {
                                var Pay_Hdr_id = $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PAY_HDR_ID");
                                var Pay_txn_id = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pay_txn_id");
                                PageMethods.GetChangetoConversion(Pay_Hdr_id, Pay_txn_id, GetChangetoConversionSuccess, GetChangetoConversionFailure)
                            }
                            else {
                                return false;
                            }
                        }
                    }
                    else {
                        alert("Please select a Payroll");
                        args.set_cancel(true);
                    }
                    return false;
                }

                function GetChangetoConversionSuccess(RetVal) {
                    if (RetVal == "SUCCESS") {
                        BindPayrollTxns();
                        alert("Payroll type changed to CONVERSION");
                    }
                    else {
                        alert(RetVal);
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    return false;
                }

                function GetChangetoConversionFailure(RetVal) {
                    alert(RetVal.get_message());
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                }

                function rbPrintAllChecks_OnClientClicked(sender, args) {                    
                    var pay_txn_id;
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                    if ($find("<%= rgPayrollTxns.ClientID %>").get_selectedItems().length > 0) {
                        pay_txn_id = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pay_txn_id");
                    }
                    else {
                        pay_txn_id = "";
                    }
                    PageMethods.garnishCheckCount(pay_txn_id, garnishCheckCountSuccess, garnishCheckCountFailure)
                    return false;
                    function garnishCheckCountSuccess(result) {                        
                        if (result.split("|")[0] != "SUCCESS") {
                            alert(result);
                        }
                        else {
                            if (result.split("|")[1] > 0) {
                                $find('<%= ralpPayrollWorkQueue.ClientID %>').hide('<%= tblPayrollWorkQueue.ClientID %>');
                                BindPayrollGarnishcheckcodes();
                                $find("<%= rwPrintAllChecks.ClientID %>").show();
                                document.getElementById("<%= lblPrintAllGrp.ClientID%>").innerHTML = "Group: " + $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_num") + " - " + $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("legal_name");
                                document.getElementById("<%= lblPrintAllCheckDate.ClientID%>").innerHTML = "check date: " + $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("check_date");
                            }
                            else {
                                //Report Conversion
                                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                                // If NewTechnolgy and rdf radio buttons are created
                                var paramlist = "+P_PAY_TXN_ID=" + pay_txn_id + "+P_CHECK_PRINT_OPTION=ALL+P_VIEW_ONLY=N";
                                var trdxParam = paramlist + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value + "+P_SHOW_DETAILS=Y";
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                PageMethods.RunPayrollWorkQueueReport("PayrollCheck", trdxParam, "Pdf", RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                wsBackStage.GetReportFileName("payroll_check", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                        }
                                    }
                                }
                                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        wsBackStage.GetReportFileName("payroll_check", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                    }
                                    else {
                                        PageMethods.RunPayrollWorkQueueReport("PayrollCheck", trdxParam, "Pdf", RunReportSuccess, RunReportFailure);
                                    }
                                }
                            }
                        }
                    }
                               
                    function garnishCheckCountFailure(result) {
                        $find('<%= ralpPayrollWorkQueue.ClientID %>').hide('<%= tblPayrollWorkQueue.ClientID %>');
                        alert(result.get_message());
                    }
                }

                function BindPayrollGarnishcheckcodes() {
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                    var rgPrintAllChecks = $find("<%= rgPrintAllChecks.ClientID%>").get_masterTableView();
                    var Pay_txn_id = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pay_txn_id");
                    PageMethods.GetGarnishcheckcodes(Pay_txn_id, GetGarnishcheckcodesSuccess, GetGarnishcheckcodesFailure);
                    return false;
                }

                function GetGarnishcheckcodesSuccess(Result) {
                    var rgPrintAllChecks = $find("<%= rgPrintAllChecks.ClientID%>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgPrintAllChecks.set_dataSource(Result);
                            rgPrintAllChecks.dataBind();
                            radGrid_OnGridCreated($find("<%= rgPrintAllChecks.ClientID%>"), '');
                            if (rgPrintAllChecks.get_selectedItems().length == 0)
                                rgPrintAllChecks.selectItem(rgPrintAllChecks.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPayrollgarnishcheck();
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    return false;
                }

                function GetGarnishcheckcodesFailure(result) {
                    $find('<%= ralpPayrollWorkQueue.ClientID %>').hide('<%= tblPayrollWorkQueue.ClientID %>');
                    alert(result.get_message());
                }

                function BindEmptyPayrollgarnishcheck() {
                    var rgPrintAllChecks = $find("<%= rgPrintAllChecks.ClientID%>").get_masterTableView();
                    rgPrintAllChecks.clearSelectedItems();
                    rgPrintAllChecks.set_virtualItemCount(0);
                    rgPrintAllChecks.set_dataSource(new Array());
                    rgPrintAllChecks.dataBind();
                    radGrid_OnGridCreated($find("<%= rgPrintAllChecks.ClientID %>"), '');
                }

                function rbPrintNetChecks_OnClientClicking(sender, args) {                    
                    var pay_txn_id;
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                    if ($find("<%= rgPayrollTxns.ClientID %>").get_selectedItems().length > 0) {
                        pay_txn_id = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pay_txn_id");
                    }
                    else {
                        pay_txn_id = "";
                    }

                    //Report Conversion
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    var Paramlist = "+P_PAY_TXN_ID=" + pay_txn_id + "+P_CHECK_PRINT_OPTION=CHECK_ONLY+P_VIEW_ONLY=N";
                    var trdxParam = Paramlist + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value + "+P_SHOW_DETAILS=Y";
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunPayrollWorkQueueReport("PayrollCheck", trdxParam, "Pdf", RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("payroll_check", "PDF", Paramlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("payroll_check", "PDF", Paramlist, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunPayrollWorkQueueReport("PayrollCheck", trdxParam, "Pdf", RunReportSuccess, RunReportFailure);
                        }
                    }
                    return false;
                }

                function rbPrintGarnishChecks_OnClientClicked(sender, args) {                   
                    var pay_txn_id;
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                    if ($find("<%= rgPayrollTxns.ClientID %>").get_selectedItems().length > 0) {
                        pay_txn_id = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pay_txn_id");
                    }
                    else {
                        pay_txn_id = "";
                    }
                    
                    var Paramlist = "+P_PAY_TXN_ID=" + pay_txn_id + "+P_VIEW_ONLY=N";
                    var trdxparam = Paramlist + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value + "+P_SHOW_DETAILS=Y";
                    // Added by Azhagu Subramaniyan K R on 06-15-2020
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunPayrollWorkQueueReport("PayrollCheckGarnish", trdxparam, "pdf", RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("payroll_check_garnish", "PDF", Paramlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    // If Show_Report_Button = "N" and Default_to_trdx = "Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("payroll_check_garnish", "PDF", Paramlist, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunPayrollWorkQueueReport("PayrollCheckGarnish", trdxparam, "pdf", RunReportSuccess, RunReportFailure);
                        }
                    }
                    return false;
                }
                   
                function rbPrintEDASTxns_OnClientClicked(sender, args) {                    
                    var pay_hdr_id;
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                    if ($find("<%= rgPayrollHdrs.ClientID %>").get_selectedItems().length > 0) {
                        pay_hdr_id = $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PAY_HDR_ID");
                    }
                    else {
                        pay_hdr_id = "";
                    }
                    //Report Conversion
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    var Paramlist = "+P_PAY_HDR_ID=" + pay_hdr_id;
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunPayrollWorkQueueReport("PayrollBills", Paramlist,"pdf", RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("payroll_bills", "PDF", Paramlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                             wsBackStage.GetReportFileName("payroll_bills", "PDF", Paramlist, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunPayrollWorkQueueReport("PayrollBills", Paramlist,"pdf", RunReportSuccess, RunReportFailure);
                        }
                    }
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

                //-----------------------  rgPortalAttachment grid - begin ------------------------

                function rgPayrollHdrs_OnRowSelected(sender, args) {
                    BindPayrollReports();
                }

                function BindPayrollReports() {
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                    var rgPortalAttachment = $find("<%= rgPortalAttachment.ClientID%>").get_masterTableView();
                    var Pay_hdr_id = $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PAY_HDR_ID");
                    var GrpId = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                    PageMethods.GetPayrollReports(Pay_hdr_id, GrpId, GetPayrollReportsSuccess, GetPayrollReportsFailure);
                    return false;
                }

                function GetPayrollReportsSuccess(Result) {
                    var rgPortalAttachment = $find("<%= rgPortalAttachment.ClientID%>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgPortalAttachment.set_dataSource(Result);
                            rgPortalAttachment.dataBind();
                            radGrid_OnGridCreated($find("<%= rgPortalAttachment.ClientID%>"), '');
                            if (rgPortalAttachment.get_selectedItems().length == 0)
                                rgPortalAttachment.selectItem(rgPortalAttachment.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPayrollReports();
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    return false;
                }

                function GetPayrollReportsFailure(Result) {
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    alert(Result.get_message());
                }

                function BindEmptyPayrollReports() {
                    var rgPortalAttachment = $find("<%= rgPortalAttachment.ClientID%>").get_masterTableView();
                    rgPortalAttachment.clearSelectedItems();
                    rgPortalAttachment.set_virtualItemCount(0);
                    rgPortalAttachment.set_dataSource(new Array());
                    rgPortalAttachment.dataBind();
                    radGrid_OnGridCreated($find("<%= rgPortalAttachment.ClientID %>"), '');
                }

                function rgPortalAttachment_OnCommand(sender, args) {
                    args.set_cancel(true);
                }

                function lnkReportDesc_OnClientClick(sender) {
                    var reportGen = "N";
                    if (sender.getAttribute("enable_link") == "Y")
                        reportGen = "Y";
                    else if ((UserName == "ECS") || (UserName == "YourRepName"))
                        reportGen = "Y";
                    else {
                        reportGen = "N";
                        return false;
                    }

                    if (reportGen == "Y") {
                        $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                        $find("<%= rgPortalAttachment.ClientID %>").clearSelectedItems();
                        $find("<%= rgPortalAttachment.ClientID %>").get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
                        var PortAttID;
                        if ($find("<%= rgPortalAttachment.ClientID %>").get_selectedItems().length > 0) {
                            PortAttID = $find("<%= rgPortalAttachment.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("port_att_id");
                        }
                        else {
                            PortAttID = "";
                        }
                        PageMethods.GetPortAttachment(PortAttID, GetPortAttachmentSuccess, GetPortAttachmentFailure)
                        return false;
                        function GetPortAttachmentSuccess(result) {
                            if (result.split("|")[0] == "SUCCESS") {
                                document.getElementById("<%= hfParam.ClientID %>").value = result.split("|")[1];
                                $find('<%=rbfile.ClientID %>').click();
                            }
                            else {
                                alert(result.split("|")[0]);
                            }
                            $find('<%= ralpPayrollWorkQueue.ClientID %>').hide('<%= tblPayrollWorkQueue.ClientID %>');
                        }

                        function GetPortAttachmentFailure(result) {
                            $find('<%= ralpPayrollWorkQueue.ClientID %>').hide('<%= tblPayrollWorkQueue.ClientID %>');
                            alert(result.get_message());
                        }
                    }
                }

                function rgPortalAttachment_OnRowDataBound(sender, args) {
                    if (args.get_dataItem().description != null) {
                        var lnkReportDesc = document.createElement("a");
                        if ($find("rgPortalAttachment").get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()].getDataKeyValue("enable_link") == "Y" ||
                        (UserName == "ECS") || (UserName == "YourRepName")) {
                            lnkReportDesc.href = args.get_dataItem().description;
                            lnkReportDesc.innerHTML = args.get_dataItem().description;
                            lnkReportDesc.style.color = "#0000ff";
                            lnkReportDesc.setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                            lnkReportDesc.setAttribute("enable_link", $find("rgPortalAttachment").get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()].getDataKeyValue("enable_link"));
                            lnkReportDesc.setAttribute("onclick", "lnkReportDesc_OnClientClick(this); return false;");
                            if (args.get_item().get_cell("description").children.length >= 1) {
                                args.get_item().get_cell("description").removeChild(args.get_item().get_cell("description").childNodes[1]);
                            }
                            args.get_item().get_cell("description").appendChild(lnkReportDesc);
                        }
                        else {
                            lnkReportDesc.innerHTML = args.get_dataItem().description;
                            lnkReportDesc.style.color = "#000000";
                            if (args.get_item().get_cell("description").children.length >= 1) {
                                args.get_item().get_cell("description").removeChild(args.get_item().get_cell("description").childNodes[1]);
                            }
                            args.get_item().get_cell("description").appendChild(lnkReportDesc);
                            return false;
                        }
                    }
                }


                function rgPrintAllChecks_OnRowDataBound(sender, args) {
                    if (args.get_item().findElement("lnkPayrollAllCheck") != null) {
                        args.get_item().findElement("lnkPayrollAllCheck").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                        args.get_item().findElement("lnkPayrollAllCheck").setAttribute("code", $find("<%= rgPrintAllChecks.ClientID %>").get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()].getDataKeyValue("code"));
                    }
                    var lnkPayrollAllCheck = args.get_item().findElement("lnkPayrollAllCheck");

                    if (args.get_dataItem()["description"] != null)
                        lnkPayrollAllCheck.innerHTML = args.get_dataItem()["description"];
                    else
                        lnkPayrollAllCheck.innerHTML = "";
                }

                function imgRefreshhdr_OnClientClick(sender) {
                    BindPayrollHeader();
                    return false;
                }

                //--------------------------------- rgPayAddlCharges Grid - begin ---------------------

                function BindAdditionalcharge() {
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                    AddlChargesRowBound();
                    var rgPayAddlCharges = $find("<%= rgPayAddlCharges.ClientID%>").get_masterTableView();
                    var PAY_HDR_ID = $find("<%= rgPayrollHdrs.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PAY_HDR_ID");
                    PageMethods.GetAdditionalCharges(PAY_HDR_ID, rgPayAddlCharges.get_sortExpressions().toString(), rgPayAddlCharges.get_filterExpressions().toList(), GetAdditionalChargesSuccess, GetAdditionalChargesFailure);
                    return false;
                }

                function GetAdditionalChargesSuccess(Result) {
                    var rgPayAddlCharges = $find("<%= rgPayAddlCharges.ClientID%>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgPayAddlCharges.set_dataSource(Result);
                            rgPayAddlCharges.clearSelectedItems();
                            rgPayAddlCharges.dataBind();
                            radGrid_OnGridCreated($find("<%= rgPayAddlCharges.ClientID%>"), '');
                            if (rgPayAddlCharges.get_selectedItems().length == 0)
                                rgPayAddlCharges.selectItem(rgPayAddlCharges.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyadditionalCharges();
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    return false;
                }

                function GetAdditionalChargesFailure(Result) {
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    alert(Result.get_message());
                }

                function rgPayAddlCharges_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        BindAdditionalcharge();
                    }
                    if (args.get_commandName() == "Edit") {
                        mode = "UPDATE";
                        sender.clearSelectedItems();
                        sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].set_selected(true);
                        document.getElementById("<%= hfPayAddlID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PAY_ADDL_CHG_ID");
                        var Pay_Addl_Chg_Code = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PAY_ADDL_CHG_CODE");
                        var pay_addl_chg_code_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PAY_ADDL_CHG_CODE_ID");
                        var rcbCharge = $find("<%= rcbCharge.ClientID%>");
                        rcbCharge.clearSelection();
                        rcbCharge.set_text(Pay_Addl_Chg_Code);
                        rcbCharge.set_value(pay_addl_chg_code_id);

                        var Amount = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("AMOUNT");
                        $find("<%= rntbAmount.ClientID%>").set_value(Amount);

                        var Comments = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("COMMENTS");
                        if (Comments != null) {
                            $find("<%= rtbComments.ClientID%>").set_value(Comments);
                        }
                        else {
                            $find("<%= rtbComments.ClientID%>").set_value("");
                        }

                        var description = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("DESCRIPTION");
                        if (description != null) {
                            $find("<%= rtbdesccharge.ClientID%>").set_value(description);
                        }
                        else {
                            $find("<%= rtbdesccharge.ClientID%>").set_value("");
                        }
                        $find("<%= rwAdditionalCharges.ClientID %>").set_title("Edit Additional Charges: " + Pay_Addl_Chg_Code);
                        document.getElementById("<%= tblAddlCharges.ClientID %>").style.display = "none";
                        document.getElementById("<%= tbladdChargEdit.ClientID %>").style.display = "inline";
                        $find("<%= rwAdditionalCharges.ClientID%>").show();
                        $find("<%= rwAdditionalCharges.ClientID%>").set_width("650px");
                        $find("<%= rwAdditionalCharges.ClientID%>").set_height("190px");
                        $find("<%= rcbCharge.clientID%>").get_inputDomElement().focus();
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    if (args.get_commandName() == "Delete") {
                        mode = "DELETE";
                        if (confirm("Are you sure you want to delete the Additional Charges - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PAY_ADDL_CHG_CODE") + "?")) {
                            PageMethods.GetAdditionalChargesave(mode, "", "", $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PAY_HDR_ID"), "",
                            "", "", "", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PAY_ADDL_CHG_ID"), GetAdditionalChargesaveSuccess, GetAdditionalChargesaveFailure)
                        }
                    }
                }

                function rbRegenerate_OnClientClicking(sender, args) {
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                    var rgPayAddlCharges = $find("<%= rgPayAddlCharges.ClientID%>").get_masterTableView();
                    if ($find("<%= rgPayrollHdrs.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                        var pay_hdr_id = $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PAY_HDR_ID");
                        var Pay_hdr_status = $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PAY_HDR_STATUS");
                        if ($find("<%= rgPayAddlCharges.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                            var PAY_ADDL_CHG_ID = $find("<%= rgPayAddlCharges.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PAY_ADDL_CHG_ID");
                            document.getElementById("<%= hfPayAddlID.ClientID%>").value = PAY_ADDL_CHG_ID;
                        }
                        PageMethods.Regeneratebtn(pay_hdr_id, Pay_hdr_status, GetRegenerateSuccess, GetRegenerateFailure);
                    }
                    else {
                        alert("Please select a Payroll Hdrs");
                    }
                    return false;
                }

                function GetRegenerateSuccess(result) {
                    if (result == "SUCCESS") {
                        BindAdditionalcharge();
                    }
                    else {
                        alert(result);
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    return false;
                }

                function GetRegenerateFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                }

                function BindEmptyadditionalCharges() {
                    var rgPayAddlCharges = $find("<%= rgPayAddlCharges.ClientID%>").get_masterTableView();
                    rgPayAddlCharges.clearSelectedItems();
                    rgPayAddlCharges.set_virtualItemCount(0);
                    rgPayAddlCharges.set_dataSource(new Array());
                    rgPayAddlCharges.dataBind();
                    radGrid_OnGridCreated($find("<%= rgPayAddlCharges.ClientID %>"), '');
                }

                function rbAddlCharges_OnClientClicking(sender, args) {
                    document.getElementById("<%= tbladdChargEdit.ClientID %>").style.display = "none";
                    document.getElementById("<%= tblAddlCharges.ClientID %>").style.display = "inline";
                    $find("<%= rwAdditionalCharges.ClientID%>").show();
                    $find("<%= rwAdditionalCharges.ClientID%>").set_width("850px");
                    $find("<%= rwAdditionalCharges.ClientID%>").set_height("280px");
                    BindAdditionalcharge();
                }

                function AddlChargesRowBound(sender) {
                    var Pay_hdr_status = $find("<%= rgPayrollHdrs.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PAY_HDR_STATUS");
                    var rgPayAddlChargesEdit = $find("<%= rgPayAddlCharges.ClientID %>").get_masterTableView();
                    if (Pay_hdr_status != "NEW" && Pay_hdr_status != "SUBMITTED") {
                        var rgPayAddlCharges = $find("<%= rgPayAddlCharges.ClientID%>");
                        $telerik.findElement(rgPayAddlCharges.get_element(), "AddNewRecordButton").style.display = "none";
                        $telerik.findElement(rgPayAddlCharges.get_element(), "InitInsertButton").style.display = "none";
                        var EditAdditionalCharges = rgPayAddlChargesEdit.getColumnByUniqueName("EditAdditionalCharges");
                        rgPayAddlChargesEdit.hideColumn(EditAdditionalCharges.get_element().cellIndex);
                        var DeleteAdditionalCharges = rgPayAddlChargesEdit.getColumnByUniqueName("DeleteAdditionalCharges");
                        rgPayAddlChargesEdit.hideColumn(DeleteAdditionalCharges.get_element().cellIndex);
                    }
                    else {
                        var rgPayAddlCharges = $find("<%= rgPayAddlCharges.ClientID%>");
                        $telerik.findElement(rgPayAddlCharges.get_element(), "AddNewRecordButton").style.display = "";
                        $telerik.findElement(rgPayAddlCharges.get_element(), "InitInsertButton").style.display = "";
                        var EditAdditionalCharges = rgPayAddlChargesEdit.getColumnByUniqueName("EditAdditionalCharges");
                        rgPayAddlChargesEdit.showColumn(EditAdditionalCharges.get_element().cellIndex);
                        var DeleteAdditionalCharges = rgPayAddlChargesEdit.getColumnByUniqueName("DeleteAdditionalCharges");
                        rgPayAddlChargesEdit.showColumn(DeleteAdditionalCharges.get_element().cellIndex);
                    }
                }

                function chkBlockDDPayroll_onClick(sender) {
                    if (sender.checked == true) {
                        if (confirm("Are you sure want to Block Direct Deposit for this Payroll?") == true) {
                            if (confirm("Are you sure want to Block Direct Deposit for this Payroll?") == true) {
                            }
                            else {
                                sender.checked = false;
                                return false;
                            }
                        }
                        else {
                            if (confirm("Are you sure want to Allow Direct Deposit for this Payroll?") == true) {
                                sender.checked = true;
                                return false;
                            }
                            else {
                            }
                        }
                    }
                    else {
                        if (confirm("Are you sure want to Allow Direct Deposit for this Payroll?") == true) {
                            if (confirm("Are you sure want to Allow Direct Deposit for this Payroll?") == true) {
                            }
                            else {
                                sender.checked = false;
                                return false;
                            }
                        }
                        else {
                            if (confirm("Are you sure want to Block Direct Deposit for this Payroll?") == true) {
                                sender.checked = true;
                                return false;
                            }
                            else {
                            }

                        }

                    }
                }

                //----------------------    rcbCharge comboBox & additionalcharge Edit begin ----------------
                function rcbCharge_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find(sender.get_id().replace("rcbCharge", "rtbdesccharge")).set_value(args.get_item().get_attributes().getAttribute("DESCRIPTION"));
                    }
                }

                function rcbCharge_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find(sender.get_id().replace("rcbCharge", "rtbdesccharge")).set_value("");
                    }
                }

                function AddNewRecordButtonnew_OnClientClick(sender) {
                    $find("<%= rcbCharge.ClientID%>").set_text("");
                    $find("<%= rcbCharge.ClientID%>").set_value("");
                    $find("<%= rntbAmount.ClientID%>").set_value("0");
                    $find("<%= rtbComments.ClientID%>").set_value("");
                    $find("<%= rtbdesccharge.ClientID%>").set_value("");
                    ValidatorEnable(document.getElementById("<%= rfvChargeCodes.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvAmnt.ClientID %>"), false);
                    document.getElementById("<%= hfPayAddlID.ClientID%>").value = "";
                    mode = "INSERT";
                    $find("<%= rwAdditionalCharges.ClientID %>").set_title("Add Additional Charges");
                    document.getElementById("<%= tbladdChargEdit.ClientID %>").style.display = "inline";
                    document.getElementById("<%= tblAddlCharges.ClientID %>").style.display = "none";
                    $find("<%= rwAdditionalCharges.ClientID%>").show();
                    $find("<%= rwAdditionalCharges.ClientID%>").set_width("650px");
                    $find("<%= rwAdditionalCharges.ClientID%>").set_height("190px");
                    $find("<%= rcbCharge.clientID%>").get_inputDomElement().focus();
                    return false;
                }

                function rcbCharge_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rbchargeSave_OnClientClicked(sender) {
                    ValidatorEnable(document.getElementById("<%= rfvChargeCodes.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvAmnt.ClientID %>"), true);
                    if (!Page_ClientValidate("valCharge")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                        var PAY_HDR_ID = $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PAY_HDR_ID");
                        PageMethods.GetAdditionalChargesave(mode, $find("<%= rntbAmount.ClientID%>").get_value(), $find("<%= rtbComments.ClientID%>").get_value(),
                                                            PAY_HDR_ID, $find("<%= rcbCharge.ClientID%>").get_value(), "THIS_PAY", "NEW",
                                                            $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("client_pay_info_id"),
                                                            document.getElementById("<%= hfPayAddlID.ClientID%>").value,
                                                            GetAdditionalChargesaveSuccess, GetAdditionalChargesaveFailure);
                    }
                }

                function GetAdditionalChargesaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= tbladdChargEdit.ClientID %>").style.display = "none";
                        document.getElementById("<%= tblAddlCharges.ClientID %>").style.display = "inline";
                        $find("<%= rwAdditionalCharges.ClientID%>").set_width("850px");
                        $find("<%= rwAdditionalCharges.ClientID%>").set_height("280px");
                        $find("<%= rwAdditionalCharges.ClientID %>").set_title("Add Additional Charge");
                        $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= rwAdditionalCharges.ClientID%>");
                        document.getElementById("<%= hfPayAddlID.ClientID%>").value = result.split("|")[1];
                        $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    }
                    else {
                        $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                        alert(result.split("|")[1]);
                        return false;
                    }
                    BindAdditionalcharge();
                    return false;
                }


                function GetAdditionalChargesaveFailure(result) {
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    alert(result.get_message());
                }

                function rbchargeCancel_OnClientClicked(sender) {
                    document.getElementById("<%= tbladdChargEdit.ClientID %>").style.display = "none";
                    document.getElementById("<%= tblAddlCharges.ClientID %>").style.display = "inline";
                    $find("<%= rwAdditionalCharges.ClientID%>").set_width("850px");
                    $find("<%= rwAdditionalCharges.ClientID%>").set_height("280px");
                }

                function lnkKillpayroll_OnClientClick(sender) {
                    $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);

                    var payStatus = $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PAY_HDR_STATUS");
                    if (((UserName == "YourRepName") || (UserName == "ECS") || (UserName == "NLCARTER")) && (payStatus == "PROCESSED")) {
                        var PAY_HDR_ID = $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PAY_HDR_ID");

                        radconfirm("Kill Payroll Ref# " + PAY_HDR_ID + " . This is NOT REVERSIBLE.  Discontinue?",
                        function CallBackKillFn(arg) {
                            if (arg) {
                                return false;
                            }
                            else {
                                radconfirm("You have chosen to Kill Payroll Ref#" + PAY_HDR_ID + " . Do you REALLY want to continue?",
                                function CallBackKillPayrollFn(arg) {
                                    if (!arg) {
                                        return false;
                                    }
                                    else {
                                        $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                                        PageMethods.GetKillPayroll(PAY_HDR_ID, GetKillPayrollSuccess, GetKillPayrollFailure);
                                    }
                                }, 450, 100, null, 'Confirm');
                            }
                        }, 500, 100, null, 'Confirm');
                    }
                    else {
                        alert("You cannot kill this payroll");
                        return false;
                    }
                }

                function GetKillPayrollSuccess(retVal) {
                    if (retVal == "SUCCESS") {
                        BindPayrollHeader();
                        var Pay_Hdr_id = $find("<%= rgPayrollHdrs.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PAY_HDR_ID");
                        $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                        alert("Payroll REF# " + Pay_Hdr_id + " deleted");
                    }
                    else {
                        alert(retVal);
                    }
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                    return false;
                }

                function GetKillPayrollFailure(retVal) {
                    alert(retVal.get_message());
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").hide("<%= tblPayrollWorkQueue.ClientID%>");
                }

                function imgRefreshReports_OnClientClick(sender) {
                    BindPayrollReports();
                    return false;
                }

                function LnkAddlShowFilter_OnClientClick(sender) {
                    var rgPayAddlCharges = $find("<%=rgPayAddlCharges.ClientID%>");
                    if (sender.innerHTML == "Show Filter") {
                        rgPayAddlCharges.get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement(rgPayAddlCharges.get_element(), "LnkAddlClearFilter").style.display = "";
                        radGrid_OnGridCreated($find("<%= rgPayAddlCharges.ClientID %>"), '');
                    }
                    else {
                        rgPayAddlCharges.get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement(rgPayAddlCharges.get_element(), "LnkAddlClearFilter").style.display = "none";
                        ClearAddlchargeFilter();
                    }
                    return false;
                }

                function LnkAddlClearFilter_OnClientClick(sender) {
                    ClearAddlchargeFilter();
                    return false;
                }

                function ClearAddlchargeFilter() {
                    var rgPayAddlCharges = $find("<%=rgPayAddlCharges.ClientID%>");
                    var FilterRow = $telerik.$(rgPayAddlCharges.get_element()).find(".rgFilterRow");

                    $telerik.findElement(FilterRow[0], "PAY_ADDL_CHG_CODE").value = "";
                    $telerik.findElement(FilterRow[0], "AMOUNT").value = "";
                    $telerik.findElement(FilterRow[0], "COMMENTS").value = "";
                    $telerik.findElement(FilterRow[0], "DESCRIPTION").value = "";
                    rgPayAddlCharges.get_masterTableView().get_filterExpressions().clear();
                    BindAdditionalcharge();
                }

                function imgRefreshAddchrg_OnClientClick(sender) {
                    BindAdditionalcharge();
                    return false;
                }

                function cvpayrollhdrstatus_ClientValidationFunction(sender, args) {
                    var rcbPayHdrStatus = $find(sender.id.replace("cvpayrollhdrstatus", "rcbPayHdrStatus"));
                    if (rcbPayHdrStatus.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rcbPayHdrStatusEdit_OnClientSelectedIndexChanged(sender, args) {
                    Page_ClientValidate("valPayrollHdrs");
                }

                function rcbPayHdrStatus_OnClientDropDownClosed(sender, args) {
                    Page_ClientValidate("valPayrollHdrs");
                    if (sender.get_value() == "") {
                        sender.set_text("");
                    }
                }

                function rgPrintAllChecks_OnCommand(sender, args) {
                }

                function lnkPayrollAllCheck_OnClientClick(sender) {                   
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= rwAdditionalCharges.ClientID%>");
                    $find("<%= rgPrintAllChecks.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgPrintAllChecks.ClientID %>").get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
                    var code = $find("<%= rgPrintAllChecks.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("code");
                    $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                    if (code == "PAYROLL_CHECK") {
                        if ($find("<%= rgPayrollTxns.ClientID %>").get_selectedItems().length > 0) {
                            pay_txn_id = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pay_txn_id");
                        }
                        else {
                            pay_txn_id = "";
                        }
                        //Report Conversion
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        var Paramlist = "+P_PAY_TXN_ID=" + pay_txn_id + "+P_CHECK_PRINT_OPTION=ALL+P_VIEW_ONLY=N";
                        var trdxParam = Paramlist + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value + "+P_SHOW_DETAILS=Y";
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollWorkQueueReport("PayrollCheck", trdxParam, "Pdf", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("payroll_check", "PDF", Paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("payroll_check", "PDF", Paramlist, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollWorkQueueReport("PayrollCheck", trdxParam, "Pdf", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    else if (code == "PAYROLL_CHECK_GARNISH") {
                        pay_txn_id = $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pay_txn_id");
                        var Paramlist = "+P_PAY_TXN_ID=" + pay_txn_id + "+P_VIEW_ONLY=N";
                        var trdxparam = Paramlist + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value + "+P_SHOW_DETAILS=Y";
                        // Added by Azhagu Subramaniyan K R on 06-15-2020
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunPayrollWorkQueueReport("PayrollCheckGarnish", trdxparam, "pdf", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("payroll_check_garnish", "PDF", Paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        // If Show_Report_Button = "N" and Default_to_trdx = "Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("payroll_check_garnish", "PDF", Paramlist, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunPayrollWorkQueueReport("PayrollCheckGarnish", trdxparam, "pdf", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }

                function cvStatus_ClientValidationFunction(sender, args) {
                    var rcbStatus = $find(sender.id.replace("cvStatus", "rcbStatus"));
                    if (rcbStatus.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rcbStatus_OnClientSelectedIndexChanged(sender, args) {
                    Page_ClientValidate("valPayrollTxns");
                }

                function rcbStatus_OnClientDropDownClosed(sender, args) {
                    Page_ClientValidate("valPayrollTxns");
                    if (sender.get_value() == "") {
                        sender.set_text("");
                    }
                }

                function cvPayName_ClientValidationFunction(sender, args) {
                    var rcbPayrollName = $find(sender.id.replace("cvPayName", "rcbPayrollName"));
                    if (rcbPayrollName.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rcbPayrollName_OnClientDropDownClosed(sender, args) {
                    Page_ClientValidate("valPayrollTxns");
                    if (sender.get_value() == "") {
                        document.getElementById("<%=hfClientPrcId.ClientID%>").value = "";
                    }
                }

                function cvLoadDefRegHours_ClientValidationFunction(sender, args) {
                    var rcbLoadDefRegHours = $find(sender.id.replace("cvLoadDefRegHours", "rcbLoadDefRegHours"));
                    if (rcbLoadDefRegHours.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rcbLoadDefRegHours_OnClientSelectedIndexChanged(sender, args) {
                    Page_ClientValidate("valPayrollTxns");
                }

                function rcbLoadDefRegHours_OnClientDropDownClosed(sender, args) {
                    Page_ClientValidate("valPayrollTxns");
                    if (sender.get_value() == "") {
                        sender.set_text("");
                    }
                }

                function rgPayAddlCharges_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%=hfPayAddlID.ClientID%>").value == args.get_item().get_dataItem().PAY_ADDL_CHG_ID) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                        document.getElementById("<%=hfPayAddlID.ClientID%>").value = "";
                    }
                }

                function lnkPrePayrollReport_OnClientClick(sender) {
                    if ($find("rgPayrollTxns").get_masterTableView().get_selectedItems().length > 0) {
                        $find("<%= ralpPayrollWorkQueue.ClientID%>").show("<%= tblPayrollWorkQueue.ClientID%>");
                        var param = "+P_PAY_TXN_ID=" + $find("<%= rgPayrollTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pay_txn_id");
                       // Added by Azhagu Subramaniyan K R on 06-08-2020 for PrePayrollReport
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunPayrollWorkQueueReport("PrePayrollReportExcel", param, "xlsx", RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {                                          
                                                wsBackStage.GetReportFileName("pre_payroll_report_excel", "EXCEL", param, RunReportSuccess, RunReportFailure);                                         
                                            break;
                                        }
                                    }
                                }
                            }
                            // If Show_Report_Button = "N" and Default_to_trdx = "Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {                             
                                         wsBackStage.GetReportFileName("pre_payroll_report_excel", "EXCEL", param, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                        PageMethods.RunPayrollWorkQueueReport("PrePayrollReportExcel", param, "xlsx", RunReportSuccess, RunReportFailure);
                                }
                            }     
                    }
                return false;
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblPayrollWorkQueue" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table id="tblControls" runat="server" style="width: 100%">
                        <tr>
                            <td style="width: 25%; vertical-align: top;">
                                <table id="tblFontbold" runat="server" style="font-weight: bold; font: Bold;">
                                    <tr>
                                        <td>
                                            <telerik:RadButton ID="rbPendingOnly" runat="server" Text="Pending Only" ButtonType="ToggleButton"
                                                ToggleType="Radio" Checked="true" Font-Bold="true" GroupName="Radio" AutoPostBack="false"
                                                OnClientClicking="rbPendingOnly_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbNew" runat="server" Text="New" ButtonType="ToggleButton"
                                                Font-Bold="true" AutoPostBack="false" ToggleType="Radio" GroupName="Radio" OnClientClicking="rbNew_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbTrial" runat="server" Text="Trial" ButtonType="ToggleButton"
                                                AutoPostBack="false" ToggleType="Radio" GroupName="Radio" Font-Bold="true" OnClientClicking="rbTrial_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbAll" runat="server" Text="All" ButtonType="ToggleButton"
                                                AutoPostBack="false" ToggleType="Radio" GroupName="Radio" Font-Bold="true" OnClientClicking="rbAll_OnClientClicking">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td style="width: 75%; vertical-align: top;">
                                <table id="tblrcbgroups" runat="server">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblGroups" runat="server" Text="Group" Font-Bold="true"></asp:Label>
                                            <telerik:RadComboBox ID="rcbPayrollGroups" AppendDataBoundItems="true" EmptyMessage=""
                                                OnClientSelectedIndexChanged="rcbPayrollGroups_OnClientSelectedIndexChanged"
                                                MarkFirstMatch="true" Width="150px" DropDownWidth="400px" EnableLoadOnDemand="true"
                                                OnClientDropDownClosed="rcbPayrollGroups_OnClientDropDownClosed" Filter="StartsWith"
                                                DataTextField="grp_num" OnClientItemsRequesting="rcbPayrollGroups_OnClientItemsRequesting"
                                                OnClientKeyPressing="PayrollWorkQueue_OnClientKeyPressing" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" runat="server" TabIndex="51">
                                                <WebServiceSettings Path="~/wsPayroll.asmx" Method="GetPayGroups">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 150px;">
                                                                <asp:Label ID="lblHdrGrpNum" runat="server" Text="Group Num"></asp:Label>
                                                            </td>
                                                            <td style="width: 250px;">
                                                                <asp:Label ID="lblHdrGrpName" runat="server" Text="Name"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                              <table>
                                                   <tr>
                                                     <td align="left" style="width: 150px;">
                                                       #= Text #
                                                     </td>
                                                   <td align="left" style="width: 250px;">
                                                       #= Attributes.name # 
                                                   </td>
                                                 </tr>
                                             </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                            <telerik:RadTextBox ID="rtbGroupNum" runat="server" ReadOnly="true" Width="280px"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="52">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td id="tdCheckStartdate" runat="server">
                                <asp:Label ID="lblChkStartDt" runat="server" Text="Check Date From:"></asp:Label>
                                <telerik:RadDatePicker ID="rdpChkStartDt" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                    Width="100px">
                                    <DateInput ID="diChkStartDt" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="53">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblChkEndDt" runat="server" Text="Check Date To:"></asp:Label>
                                <telerik:RadDatePicker ID="rdpChkEndDt" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                    Width="100px">
                                    <DateInput ID="diChkEndDt" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="54">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CompareValidator ID="cvChkDate" runat="server" Type="Date" ControlToValidate="rdpChkEndDt"
                                    ControlToCompare="rdpChkStartDt" ValidationGroup="ValPayWork" Operator="GreaterThanEqual"
                                    ErrorMessage="<br/>Check Date To should be greater than Check Date From" Font-Names="Segoe UI"
                                    Display="Dynamic" Font-Bold="false" Font-Size="10pt" ForeColor="Red">
                                </asp:CompareValidator>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbGetAllTxn" runat="server" Text="Get Txn (F8)" Width="90px"
                                    AutoPostBack="false" OnClientClicking="rbGetAllTxn_OnClientClicking" TabIndex="55">
                                </telerik:RadButton>
                                &nbsp;
                                <telerik:RadButton ID="rbClear" runat="server" Text="Clear" Width="90px" AutoPostBack="false"
                                    OnClientClicked="rbClear_OnClientClicked" TabIndex="56">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="width: 100%;">
                    <table style="table-layout: fixed; width: 100%">
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfPaytxnId" runat="server" />
                                <asp:HiddenField ID="hfClientPrcId" runat="server" />
                                <asp:HiddenField ID="hfClientGrpId" runat="server" />
                                <asp:HiddenField ID="hfPayrollhdrEditID" runat="server" />
                                <telerik:RadGrid ID="rgPayrollTxns" runat="server" Width="100%" GroupPanelPosition="Top"
                                    AllowSorting="True" AllowPaging="true" PagerStyle-AlwaysVisible="true" PageSize="5"
                                    AllowFilteringByColumn="true" onkeydown="gridKeyDown(this,event);">
                                    <ValidationSettings ValidationGroup="valPayrollTxns" />
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <Scrolling FrozenColumnsCount="2" AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="radGrid_OnGridCreated" OnCommand="rgPayrollTxns_OnCommand"
                                            OnRowDataBound="rgPayrollTxns_OnRowDataBound" OnRowSelected="rgPayrollTxns_OnRowSelected" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="client_pay_info_id,payroll_name,payroll_sch_id,pay_txn_id,grp_num,grp_id,check_date,client_prc_id,status,Payroll_type,legal_name,pay_period_number,description,pay_period_start_date,pay_period_end_date,username,payroll_message,process_date,pay_period_number_mtd,load_def_reg_hours,clientddFlag,payrollddFlag,trial_payroll_flag"
                                        AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                        <NoRecordsTemplate>
                                            <div style="text-align: left">
                                                No records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblPayReqHdrTxt" runat="server" Text="Payroll Requests" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" EditText="Edit" UpdateText="Update"
                                                FilterControlAltText="Filter EditPayrollTxns column" UniqueName="EditPayrollTxns">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                                HeaderText="Group" SortExpression="grp_num" UniqueName="grp_num" CurrentFilterFunction="StartsWith"
                                                ReadOnly="true" FilterControlWidth="70%">
                                                <HeaderStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="trial_payroll_flag" FilterControlAltText="Filter trial_payroll_flag column"
                                                HeaderText="Trial?" SortExpression="trial_payroll_flag" UniqueName="trial_payroll_flag"
                                                CurrentFilterFunction="StartsWith" ReadOnly="true" FilterControlWidth="70%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbtrialpayrollflag" Width="90%" MarkFirstMatch="true" runat="server"
                                                        Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Trial_payroll_flag").CurrentFilterValue %>'
                                                        OnClientKeyPressing="PayrollWorkQueue_OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                   <%-- <asp:CheckBox ID="chkTrialPayrollFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />--%></ItemTemplate>
                                                <HeaderStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridDateTimeColumn DataField="check_date" DataType="System.DateTime" FilterControlAltText="Filter check_date column"
                                                HeaderText="Check Date" SortExpression="check_date" UniqueName="check_date" FilterControlWidth="70%"
                                                CurrentFilterFunction="EqualTo" PickerType="None" FilterDateFormat="MM-dd-yyyy"
                                                DataFormatString="{0:MM-dd-yyyy}">
                                                <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                <HeaderStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="status" FilterControlAltText="Filter status column"
                                                HeaderText="Status" SortExpression="status" UniqueName="status" FilterControlWidth="70%"
                                                CurrentFilterFunction="EqualTo">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbStatus" runat="server" MaxLength="10" AutoPostBack="false"
                                                        OnClientKeyPressing="PayrollWorkQueue_OnClientKeyPressing" Filter="StartsWith"
                                                        AutoPostBackOnFilter="false" MarkFirstMatch="true" Width="90%" CurrentFilterFunction="StartsWith">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                            <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" />
                                                            <telerik:RadComboBoxItem runat="server" Text="CANCELLED" Value="CANCELLED" />
                                                            <telerik:RadComboBoxItem runat="server" Text="SUBMITTED" Value="SUBMITTED" />
                                                            <telerik:RadComboBoxItem runat="server" Text="PROCESSED" Value="PROCESSED" />
                                                            <telerik:RadComboBoxItem runat="server" Text="COMPLETED" Value="COMPLETED" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </FilterTemplate>
                                                <ItemStyle Wrap="false" Width="130px" VerticalAlign="Top" HorizontalAlign="Left" />
                                                <HeaderStyle Width="130px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Payroll_type" FilterControlAltText="Filter Payroll_type column"
                                                HeaderText="Payroll Type" SortExpression="Payroll_type" UniqueName="Payroll_type"
                                                FilterControlWidth="70%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbPayrollType" MaxLength="12" runat="server" OnClientKeyPressing="PayrollWorkQueue_OnClientKeyPressing"
                                                        Filter="StartsWith" MarkFirstMatch="true" AutoPostBack="false" Width="90%" AutoPostBackOnFilter="false"
                                                        CurrentFilterFunction="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Payroll_type").CurrentFilterValue %>'>
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="SCHEDULED" Value="SCHEDULED" />
                                                            <telerik:RadComboBoxItem runat="server" Text="UNSCHEDULED" Value="UNSCHEDULED" />
                                                            <telerik:RadComboBoxItem runat="server" Text="MANUAL" Value="MANUAL" />
                                                            <telerik:RadComboBoxItem runat="server" Text="CONVERSION" Value="CONVERSION" />
                                                            <telerik:RadComboBoxItem runat="server" Text="INVADJ" Value="INVADJ" />
                                                            <telerik:RadComboBoxItem runat="server" Text="TRIAL" Value="TRIAL" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </FilterTemplate>
                                                <HeaderStyle Width="130px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="130px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="legal_name" FilterControlAltText="Filter legal_name column"
                                                HeaderText="Client" SortExpression="legal_name" UniqueName="legal_name" ReadOnly="true"
                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                <HeaderStyle Width="300px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn FilterControlAltText="Filter payroll_name column" HeaderText="Payroll Name"
                                                UniqueName="payroll_name" FilterControlWidth="70%" SortExpression="payroll_name"
                                                DataField="payroll_name" CurrentFilterFunction="StartsWith">
                                                <HeaderStyle Width="180px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="180px" VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                HeaderText="Description" SortExpression="description" UniqueName="description"
                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="Top" />
                                                <HeaderStyle Width="300px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridDateTimeColumn DataField="pay_period_start_date" DataType="System.DateTime"
                                                FilterControlAltText="Filter pay_period_start_date column" HeaderText="Pay Period Start Date"
                                                SortExpression="pay_period_start_date" UniqueName="pay_period_start_date" FilterControlWidth="70%"
                                                AndCurrentFilterFunction="EqualTo" CurrentFilterFunction="EqualTo" PickerType="None"
                                                FilterDateFormat="MM-dd-yyyy" DataFormatString="{0:MM-dd-yyyy}">
                                                <ItemStyle Width="145px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                <HeaderStyle Width="145px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridDateTimeColumn DataField="pay_period_end_date" DataType="System.DateTime"
                                                FilterControlAltText="Filter pay_period_end_date column" HeaderText="Pay Period End Date"
                                                SortExpression="pay_period_end_date" UniqueName="pay_period_end_date" FilterControlWidth="70%"
                                                AndCurrentFilterFunction="EqualTo" CurrentFilterFunction="EqualTo" PickerType="None"
                                                FilterDateFormat="MM-dd-yyyy" DataFormatString="{0:MM-dd-yyyy}">
                                                <ItemStyle Width="145px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                <HeaderStyle Width="145px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="username" FilterControlAltText="Filterusername column"
                                                HeaderText="Username" SortExpression="username" UniqueName="username" ReadOnly="true"
                                                FilterControlWidth="70%" AndCurrentFilterFunction="StartsWith" CurrentFilterFunction="StartsWith">
                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                <HeaderStyle Width="150px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="payroll_message" FilterControlAltText="Filter payroll_message column"
                                                HeaderText="Payroll Message" SortExpression="payroll_message" UniqueName="payroll_message"
                                                FilterControlWidth="70%" AndCurrentFilterFunction="StartsWith" CurrentFilterFunction="StartsWith">
                                                <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                <HeaderStyle Width="250px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridDateTimeColumn DataField="process_date" DataType="System.DateTime" FilterControlAltText="Filter process_date column"
                                                HeaderText="Process Date" SortExpression="process_date" UniqueName="process_date"
                                                FilterControlWidth="70%" AndCurrentFilterFunction="EqualTo" CurrentFilterFunction="EqualTo"
                                                PickerType="None" FilterDateFormat="MM-dd-yyyy" DataFormatString="{0:MM-dd-yyyy}">
                                                <HeaderStyle Width="120px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="pay_period_number" DataType="System.Int16" FilterControlAltText="Filter pay_period_number column"
                                                HeaderText="Pay Period Number" SortExpression="pay_period_number" UniqueName="pay_period_number"
                                                FilterControlWidth="70%" AndCurrentFilterFunction="EqualTo" CurrentFilterFunction="EqualTo">
                                                <ItemStyle Width="125px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                <HeaderStyle Width="125px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="pay_period_number_mtd" DataType="System.Int16"
                                                FilterControlAltText="Filter pay_period_number_mtd column" HeaderText="Pay Period Number Mtd"
                                                SortExpression="pay_period_number_mtd" UniqueName="pay_period_number_mtd" FilterControlWidth="70%"
                                                AndCurrentFilterFunction="EqualTo" CurrentFilterFunction="EqualTo">
                                                <ItemStyle Width="150px" HorizontalAlign="Right" VerticalAlign="Top" />
                                                <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="load_def_reg_hours" FilterControlAltText="Filter load_def_reg_hours column"
                                                HeaderText="Load Def Reg Hours" SortExpression="load_def_reg_hours" UniqueName="load_def_reg_hours"
                                                FilterControlWidth="70%" AndCurrentFilterFunction="StartsWith" CurrentFilterFunction="StartsWith">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbLoadDefRegHours" MaxLength="10" TabIndex="9" runat="server"
                                                        AutoPostBack="false" OnClientKeyPressing="PayrollWorkQueue_OnClientKeyPressing"
                                                        Filter="StartsWith" MarkFirstMatch="true" Width="90%" AutoPostBackOnFilter="false"
                                                        CurrentFilterFunction="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("load_def_reg_hours").CurrentFilterValue %>'>
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="No Filter" Value="No_Filter" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="ALL" Value="ALL" />
                                                            <telerik:RadComboBoxItem runat="server" Text="NONE" Value="NONE" />
                                                            <telerik:RadComboBoxItem runat="server" Text="HOURLY" Value="HOURLY" />
                                                            <telerik:RadComboBoxItem runat="server" Text="SALARY" Value="SALARY" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </FilterTemplate>
                                                <ItemStyle Width="125px" HorizontalAlign="Left" VerticalAlign="Top" />
                                                <HeaderStyle Width="125px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="clientddFlag" FilterControlAltText="Filter clientddFlag column"
                                                HeaderText="Block DD Client?" SortExpression="clientddFlag" UniqueName="clientddFlag"
                                                FilterControlWidth="70%" AndCurrentFilterFunction="StartsWith" CurrentFilterFunction="StartsWith">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbBlockDDClientFlag" runat="server" Width="70%" OnClientKeyPressing="PayrollWorkQueue_OnClientKeyPressing"
                                                        Filter="StartsWith" MarkFirstMatch="true" AutoPostBack="false" AutoPostBackOnFilter="false"
                                                        SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("clientddFlag").CurrentFilterValue %>'>
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                </ItemTemplate>
                                                <ItemStyle Width="118px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <HeaderStyle Width="118px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="payrollddFlag" FilterControlAltText="Filter payrollddFlag column"
                                                HeaderText="Block DD Payroll?" SortExpression="payrollddFlag" UniqueName="payrollddFlag"
                                                FilterControlWidth="70%" AndCurrentFilterFunction="StartsWith" CurrentFilterFunction="StartsWith">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbBlockDDPayrollFlag" runat="server" Width="70%" OnClientKeyPressing="PayrollWorkQueue_OnClientKeyPressing"
                                                        Filter="StartsWith" MarkFirstMatch="true" AutoPostBack="false" AutoPostbackOnFilter="false"
                                                        SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("payrollddFlag").CurrentFilterValue %>'>
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                </ItemTemplate>
                                                <ItemStyle Width="115px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <HeaderStyle Width="115px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"></HeaderStyle>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td align="right">
                                <asp:LinkButton ID="lnkPrePayrollReport" runat="server" ForeColor="Blue" Text="Pre-Payroll Report (Excel)"
                                    OnClientClick="return lnkPrePayrollReport_OnClientClick(this);"></asp:LinkButton>
                                <telerik:RadButton ID="rbPrePayroll" runat="server" Text="Pre-Payroll" OnClientClicked="rbPrePayroll_OnClientClicked"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                                &nbsp;
                                <telerik:RadButton ID="rbProcess" runat="server" Text="Process" OnClientClicking="rbProcess_OnClientClicking"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                                &nbsp;
                                <telerik:RadButton ID="rbRemove" runat="server" Text="Remove" AutoPostBack="false"
                                    OnClientClicking="rbRemove_OnClientClicking">
                                </telerik:RadButton>
                                &nbsp;
                                <telerik:RadButton ID="rbRemoveSubmit" runat="server" Text="Remove/Put in Submitted Status"
                                    AutoPostBack="false" OnClientClicking="rbRemoveSubmit_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table style="table-layout: fixed;" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgPayrollHdrs" runat="server" GroupPanelPosition="Top" AllowFilteringByColumn="false"
                                    AllowSorting="true" Width="100%" PageSize="50" PagerStyle-AlwaysVisible="true">
                                    <ValidationSettings ValidationGroup="valPayrollHdrs" />
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="radGrid_OnGridCreated" OnCommand="rgPayrollHdrs_OnCommand"
                                            OnRowSelected="rgPayrollHdrs_OnRowSelected" OnRowDataBound="rgPayrollHdrs_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="PAY_HDR_ID, PAY_HDR_STATUS"
                                        AllowMultiColumnSorting="true" ClientDataKeyNames="payroll_sch_id, PAY_HDR_ID, PAY_HDR_STATUS"
                                        CommandItemDisplay="Top">
                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblPayrollHdr" runat="server" Text="Payroll" />
                                                    </td>
                                                    <td align="right" width="95%" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshhdr_OnClientClick(this)" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditPayrollHdrs">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridBoundColumn DataField="PAYROLL_TYPE" FilterControlAltText="Filter PAYROLL_TYPE column"
                                                HeaderText="Payroll Type" SortExpression="PAYROLL_TYPE" UniqueName="PAYROLL_TYPE"
                                                ReadOnly="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Width="110px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                <ItemStyle Width="110px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                ReadOnly="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Width="210px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle Width="210px" HorizontalAlign="left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn FilterControlAltText="Filter payroll_sch_id column" UniqueName="payroll_sch_id"
                                                FilterControlWidth="70%" SortExpression="payroll_sch_id" DataField="payroll_sch_id"
                                                CurrentFilterFunction="StartsWith">
                                                <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                <ItemStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="PAY_HDR_STATUS" FilterControlAltText="Filter PAY_HDR_STATUS column"
                                                HeaderText="Status" SortExpression="PAY_HDR_STATUS" UniqueName="PAY_HDR_STATUS"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                FilterControlWidth="70%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbPayHdrStatus" MaxLength="10" TabIndex="1" runat="server"
                                                        OnClientKeyPressing="PayrollWorkQueue_OnClientKeyPressing" Filter="StartsWith"
                                                        MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PAY_HDR_STATUS").CurrentFilterValue %>'
                                                        Width="90%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbPayHdrStatus_OnClientSelectedIndexChanged"
                                                        ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" />
                                                            <telerik:RadComboBoxItem runat="server" Text="EXAMINED" Value="EXAMINED" />
                                                            <telerik:RadComboBoxItem runat="server" Text="PROCESSED" Value="PROCESSED" />
                                                            <telerik:RadComboBoxItem runat="server" Text="CANCELLED" Value="CANCELLED" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbHdrStatus" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbPayHdrStatus_OnClientSelectedIndexChanged(sender, args) 
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() != "All")
                                                                    tableView.filter("PAY_HDR_STATUS", args.get_item().get_value(), "EqualTo");
                                                                else
                                                                    tableView.filter("PAY_HDR_STATUS", args.get_item().get_value(), "NoFilter");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemStyle Width="90px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                <HeaderStyle Width="90px" HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="DRAFT_DATE" DataType="System.DateTime" FilterControlAltText="Filter DRAFT_DATE column"
                                                HeaderText="Draft Date" SortExpression="DRAFT_DATE" UniqueName="DRAFT_DATE" DataFormatString="{0:MM-dd-yyyy}"
                                                ReadOnly="true" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo"
                                                FilterControlWidth="70%">
                                                <HeaderStyle Width="85px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle Width="85px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="PAYROLL_DATE" DataType="System.DateTime" FilterControlAltText="Filter PAYROLL_DATE column"
                                                HeaderText="Payroll Date" SortExpression="PAYROLL_DATE" UniqueName="PAYROLL_DATE"
                                                DataFormatString="{0:MM-dd-yyyy}" ReadOnly="true" AutoPostBackOnFilter="true"
                                                CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                                <HeaderStyle Width="90px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                <ItemStyle Width="90px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="PAY_START_DATE" DataType="System.DateTime" FilterControlAltText="Filter PAY_START_DATE column"
                                                HeaderText="Pay Start Date" SortExpression="PAY_START_DATE" UniqueName="PAY_START_DATE"
                                                DataFormatString="{0:MM-dd-yyyy}" ReadOnly="true" AutoPostBackOnFilter="true"
                                                CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                                <HeaderStyle Width="90px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                <ItemStyle Width="90px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="PAY_END_DATE" DataType="System.DateTime" FilterControlAltText="Filter PAY_END_DATE column"
                                                HeaderText="Pay End Date" SortExpression="PAY_END_DATE" UniqueName="PAY_END_DATE"
                                                DataFormatString="{0:MM-dd-yyyy}" ReadOnly="true" AutoPostBackOnFilter="true"
                                                CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                                <HeaderStyle Width="90px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                <ItemStyle Width="90px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="PAY_HDR_ID" DataType="System.Int32" FilterControlAltText="Filter PAY_HDR_ID column"
                                                HeaderText="REF" ReadOnly="True" SortExpression="PAY_HDR_ID" UniqueName="PAY_HDR_ID"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo"
                                                FilterControlWidth="60%">
                                                <HeaderStyle Width="70px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                <ItemStyle Width="70px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn UniqueName="Kill_Payroll" AllowFiltering="false" DataField="Kill_Payroll">
                                                <ItemTemplate>
                                                </ItemTemplate>
                                                <HeaderStyle Width="85px" />
                                                <ItemStyle Width="85px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 100%;">
                                <table style="table-layout: fixed;" width="100%">
                                    <tr>
                                        <td align="left">
                                            <asp:Button ID="rbButton" runat="server" Style="display: none;" />
                                            <telerik:RadButton ID="rbFinalProcess" runat="server" Text="Final Process" Width="110px"
                                                OnClientClicking="rbFinalProcess_OnClientClicking" AutoPostBack="false">
                                            </telerik:RadButton>
                                            &nbsp;
                                            <telerik:RadButton ID="rbChangetoConversion" runat="server" Text="Change to Conversion"
                                                Width="140px" OnClientClicking="rbChangetoConversion_OnClientClicking" AutoPostBack="false">
                                            </telerik:RadButton>
                                            &nbsp;
                                            <telerik:RadButton ID="rbAddlCharges" runat="server" Text="Additional Charges" Width="130px"
                                                AutoPostBack="false" OnClientClicking="rbAddlCharges_OnClientClicking">
                                            </telerik:RadButton>
                                            &nbsp;
                                            <telerik:RadButton ID="rbPrintAllChecks" runat="server" AutoPostBack="false" Text="Print All Checks"
                                                Width="100px" OnClientClicked="rbPrintAllChecks_OnClientClicked">
                                            </telerik:RadButton>
                                            &nbsp;
                                            <telerik:RadButton ID="rbPrintNetChecks" runat="server" Text="Print Net Checks" Width="100px"
                                                OnClientClicked="rbPrintNetChecks_OnClientClicking" AutoPostBack="false">
                                            </telerik:RadButton>
                                            &nbsp;
                                            <telerik:RadButton ID="rbPrintGarnishChecks" runat="server" Text="Print Garnish Check"
                                                Width="115px" OnClientClicked="rbPrintGarnishChecks_OnClientClicked" AutoPostBack="false">
                                            </telerik:RadButton>
                                            &nbsp;
                                            <telerik:RadButton ID="rbPrintEDASTxns" runat="server" Text="Print EDAS Txns" Width="110px"
                                                OnClientClicked="rbPrintEDASTxns_OnClientClicked" AutoPostBack="false">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table style="width: 100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgPortalAttachment" runat="server" Width="50%" AllowSorting="true"
                                    ShowHeader="false" AllowFilteringByColumn="false">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="radGrid_OnGridCreated" OnCommand="rgPortalAttachment_OnCommand"
                                            OnRowDataBound="rgPortalAttachment_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="PAY_HDR_ID,port_att_id,enable_link"
                                        CommandItemDisplay="Top">
                                        <CommandItemTemplate>
                                            <table style="width: 100%">
                                                <tr>
                                                    <td align="left" width="95%" style="white-space: nowrap">
                                                        <asp:Label ID="lblReportsHdr" runat="server" Text="Reports" />
                                                    </td>
                                                    <td align="right" width="95%" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefreshReports" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshReports_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn UniqueName="description" DataField="description">
                                                <ItemTemplate>
                                                </ItemTemplate>
                                                <HeaderStyle Width="300px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="300px" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwPayrollTxnsSave" runat="server" Behaviors="Close,Move,Resize"
                        OnClientClose="rwPayrollTxnsSave_OnClientClose" Modal="true" Width="950px" Height="350px"
                        VisibleStatusbar="false" Title="Edit">
                        <ContentTemplate>
                            <table id="tblEditSchedule" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td valign="top" style="width: 120px;">
                                                    <asp:Label ID="lblGroup" runat="server" Text="Group #:"></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 180px;">
                                                    <telerik:RadTextBox ID="rtbGroupNumedit" runat="server" Style="text-transform: uppercase"
                                                        Width="150px" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="1" >
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" style="width: 142px;">
                                                    <asp:Label ID="lblcheckdate" runat="server" Text="Check Date: "></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 140px;">
                                                    <telerik:RadDatePicker ID="rdpCheckDate" runat="server" Width="110px" MaxDate="01-01-3000"
                                                        MinDate="01-01-1800">
                                                        <DateInput ID="diCheckDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" DateFormat="MM-dd-yyyy" TabIndex="2">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblMandCheckDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvCheckDate" runat="server" ControlToValidate="rdpCheckDate"
                                                        ErrorMessage="<br/>Please enter Check Date" Display="Dynamic" ValidationGroup="valPayrollTxns"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top" style="width: 120px;">
                                                    <asp:Label ID="lblstatus" runat="server" Text="Status: "></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbStatus" runat="server" Width="120px" MarkFirstMatch="true"
                                                        TabIndex="3" Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                        OnClientKeyPressing="PayrollWorkQueue_OnClientKeyPressing" AllowCustomText="true"
                                                        EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbStatus_OnClientSelectedIndexChanged"
                                                        OnClientDropDownClosed="rcbStatus_OnClientDropDownClosed">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="NEW" Value="NEW" />
                                                            <telerik:RadComboBoxItem Text="CANCELLED" Value="CANCELLED" />
                                                            <telerik:RadComboBoxItem Text="SUBMITTED" Value="SUBMITTED" />
                                                            <telerik:RadComboBoxItem Text="PROCESSED" Value="PROCESSED" />
                                                            <telerik:RadComboBoxItem Text="COMPLETED" Value="COMPLETED" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblMandStatus" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:CustomValidator ID="cvStatus" runat="server" ControlToValidate="rcbStatus" ValidateEmptyText="true"
                                                        ErrorMessage="<br/>Please select Status" Display="Dynamic" ValidationGroup="valPayrollTxns"
                                                        ForeColor="Red" ClientValidationFunction="cvStatus_ClientValidationFunction"></asp:CustomValidator>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td valign="top" style="width: 120px;">
                                                    <asp:Label ID="lblPayrolltype" runat="server" Text="Payroll Type: "></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 180px;">
                                                    <telerik:RadTextBox ID="rtbPayrollType" runat="server" Style="text-transform: uppercase"
                                                        Width="150px" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="4">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" style="width: 142px;">
                                                    <asp:Label ID="lbllegalname" runat="server" Text="Client: "></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 140px;">
                                                    <telerik:RadTextBox ID="rtblegalname" runat="server" Style="text-transform: uppercase"
                                                        Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="5">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" style="width: 120px;">
                                                    <asp:Label ID="lblPayrollName" runat="server" Text="Payroll Name: "></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbPayrollName" runat="server" MarkFirstMatch="true" Width="120px"
                                                        TabIndex="6" OnClientSelectedIndexChanged="rcbPayrollName_OnClientSelectedIndexChanged"
                                                        EnableLoadOnDemand="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                        DropDownWidth="750px" AppendDataBoundItems="true" Filter="StartsWith" OnClientItemsRequesting="rcbPayrollName_ClientItemsRequesting"
                                                        OnClientItemsRequested="rcb_OnClientItemsRequested" DataValueField="payroll_sch_id"
                                                        OnClientKeyPressing="PayrollWorkQueue_OnClientKeyPressing" DataTextField="payroll_name"
                                                        OnClientDropDownClosed="rcbPayrollName_OnClientDropDownClosed">
                                                        <HeaderTemplate>
                                                            <table style="table-layout: fixed; width: 100%">
                                                                <tr>
                                                                    <td style="width: 20%">
                                                                        <asp:Label ID="lblLOVPayrollName" runat="server" Text="Payroll Name"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 10%;">
                                                                        <asp:Label ID="lblLOVCheckDate" runat="server" Text="Check Date"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 10%">
                                                                        <asp:Label ID="lblLOVStartDate" runat="server" Text="Start Date"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 10%" align="center">
                                                                        <asp:Label ID="lblLOVEndDate" runat="server" Text="End Date"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 10%" align="center">
                                                                        <asp:Label ID="lblLOVPayPeriod" runat="server" Text="Pay Period"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 10%" align="center">
                                                                        <asp:Label ID="lblLOVPayPeriodNoMtd" runat="server" Text="Pay Period Num Mtd"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 10%" align="center">
                                                                        <asp:Label ID="lblLOVPayrollDate" runat="server" Text="Payroll Date"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 10%" align="center">
                                                                        <asp:Label ID="lblLOVClientPrcId" runat="server" Text="Client Prc Id"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                          <table width="100%" cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                                               <tr>
                                                                   <td align="left" style="width: 20%;" valign="top" >
                                                                           #= Attributes.payroll_name #
                                                                    </td>                                                                   
                                                                    <td style="width: 10%" align="center" valign="top">
                                                                           #= Attributes.payroll_check_date #
                                                                    </td>                                                                    
                                                                    <td style="width: 10%" align="center" valign="top">
                                                                        #= Attributes.pay_period_start_date #
                                                                    </td>                                                                    
                                                                    <td style="width: 10%" align="center" valign="top">
                                                                        #= Attributes.pay_period_end_date #
                                                                    </td>                                                                   
                                                                    <td style="width: 10%" align="center" valign="top">
                                                                        #= Attributes.pay_period_number #
                                                                    </td>                                                                    
                                                                    <td style="width: 10%" align="center" valign="top">
                                                                        #= Attributes.pay_period_number_mtd #
                                                                      </td>                                                                     
                                                                      <td style="width: 10%" align="center" valign="top">
                                                                           #= Attributes.payroll_date # 
                                                                      </td>                                                                      
                                                                      <td style="width: 10%" align="center" valign="top">                                                                 
                                                                           #= Attributes.client_prc_id #                                                                                                                                     
                                                                      </td>
                                                                                                                     
                                                           </tr>
                                                            </table>            
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="PayrollWorkQueue.aspx" Method="BindPayrollName">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblMandPayName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:CustomValidator ID="cvPayName" runat="server" ControlToValidate="rcbPayrollName"
                                                        ClientValidationFunction="cvPayName_ClientValidationFunction" ValidateEmptyText="true"
                                                        ErrorMessage="<br/>Please select Payroll Name" Display="Dynamic" ValidationGroup="valPayrollTxns"
                                                        ForeColor="Red"></asp:CustomValidator>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td style="width: 120px;">
                                                    <asp:Label ID="lbldescription" runat="server" Text="Description: "></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 180px;">
                                                    <telerik:RadTextBox ID="rtbDescription" runat="server" Width="150px" TextMode="MultiLine"
                                                        TabIndex="7" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="60">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblMandDescription" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                        ErrorMessage="<br/>Please enter Description" Display="Dynamic" ValidationGroup="valPayrollTxns"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top" style="width: 142px;">
                                                    <asp:Label ID="lblPayPeriodStartDate" runat="server" Text="Pay Period Start Date: "></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 140px;">
                                                    <telerik:RadTextBox ID="rtbstartdate" runat="server" Width="120px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="8">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" style="width: 120px;">
                                                    <asp:Label ID="lblPayPeriodEndDate" runat="server" Text="Pay Period End Date: "></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbenddateperiod" runat="server" Width="120px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="9">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td valign="top" style="width: 120px;">
                                                    <asp:Label ID="lbluserName" runat="server" Text="Username: "></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 180px;">
                                                    <telerik:RadTextBox ID="rtbusername" runat="server" Width="150px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="10">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" style="width: 142px;">
                                                    <asp:Label ID="lblMessage" runat="server" Text="Payroll Message: "></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 140px;">
                                                    <telerik:RadTextBox ID="rtbPayrollMessage" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" TextMode="MultiLine" Width="120px"
                                                        TabIndex="11" MaxLength="500" Style="text-transform: uppercase;">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" style="width: 120px;">
                                                    <asp:Label ID="lblprocessdate" runat="server" Text="Process Date: "></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadDatePicker ID="rdpProcessDate" runat="server" Width="115px" MaxDate="01-01-3000"
                                                        MinDate="01-01-1800">
                                                        <DateInput ID="diProcessDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" DateFormat="MM-dd-yyyy" TabIndex="12">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblMandProcessDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvProcessDate" runat="server" ControlToValidate="rdpProcessDate"
                                                        ErrorMessage="<br/>Please enter Process Date" Display="Dynamic" ValidationGroup="valPayrollTxns"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td valign="top" style="width: 120px;">
                                                    <asp:Label ID="lblpayperiodnum" runat="server" Text="Pay Period Number: "></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 180px;">
                                                    <telerik:RadNumericTextBox ID="rntbPayPrdNumber" runat="server" NumberFormat-DecimalDigits="0"
                                                        Type="Number" MaxLength="3" ClientEvents-OnKeyPress="RestrictEnterKey" Width="150px"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-GroupSeparator=""
                                                        Style="text-align: right;" TabIndex="13">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblMandPayPrdNumber" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvMandPayPrdNumber" runat="server" ControlToValidate="rntbPayPrdNumber"
                                                        ErrorMessage="<br/>Please enter Pay Period Number" Display="Dynamic" ValidationGroup="valPayrollTxns"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top" style="width: 142px;">
                                                    <asp:Label ID="lblPayPeriodNumberMtd" runat="server" Text="Pay Period Number Mtd: "></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 140px;">
                                                    <telerik:RadNumericTextBox ID="rntbPayPrdNumberMtd" runat="server" NumberFormat-DecimalDigits="0"
                                                        Type="Number" MaxLength="3" ClientEvents-OnKeyPress="RestrictEnterKey" Width="120px"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-GroupSeparator=""
                                                        Style="text-align: right;" TabIndex="14">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblMandPayPrdNumberMtd" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvPayPrdNumberMtd" runat="server" ControlToValidate="rntbPayPrdNumberMtd"
                                                        ErrorMessage="<br/>Please enter <br/>Pay Period Number Mtd" Display="Dynamic"
                                                        ValidationGroup="valPayrollTxns" ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top" style="width: 120px;">
                                                    <asp:Label ID="lblloaddefreghours" runat="server" Text="Load Def Reg Hours: "></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbLoadDefRegHours" runat="server" MarkFirstMatch="true"
                                                        OnClientKeyPressing="PayrollWorkQueue_OnClientKeyPressing" HighlightTemplatedItems="true"
                                                        ChangeTextOnKeyBoardNavigation="true" AllowCustomText="true" Filter="StartsWith"
                                                        Width="120px" OnClientDropDownClosed="rcbLoadDefRegHours_OnClientDropDownClosed"
                                                        OnClientSelectedIndexChanged="rcbLoadDefRegHours_OnClientSelectedIndexChanged"
                                                        TabIndex="15">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="NONE" Value="NONE" />
                                                            <telerik:RadComboBoxItem Text="ALL" Value="ALL" />
                                                            <telerik:RadComboBoxItem Text="HOURLY" Value="HOURLY" />
                                                            <telerik:RadComboBoxItem Text="SALARY" Value="SALARY" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblMandLoadDefRegHours" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:CustomValidator ID="cvLoadDefRegHours" runat="server" ControlToValidate="rcbLoadDefRegHours"
                                                        ClientValidationFunction="cvLoadDefRegHours_ClientValidationFunction" ValidateEmptyText="true"
                                                        ErrorMessage="<br/>Please select Load Def Reg Hours" Display="Dynamic" ValidationGroup="valPayrollTxns"
                                                        ForeColor="Red"></asp:CustomValidator>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td style="width: 130px;">
                                                    <asp:CheckBox ID="chkBlockDDPayrolledit" runat="server" Enabled="false" Text="Block DD Client? " />
                                                </td>
                                                <td style="width: 130px;">
                                                    <asp:CheckBox ID="chkPayrollddflagedit" runat="server" onClick="return chkBlockDDPayroll_onClick(this);"
                                                        TabIndex="16" Text="Block DD Payroll? " />
                                                </td>
                                                <td>
                                                    <asp:CheckBox ID="rwChkTrialPayrollflag" runat="server" Enabled="false"  Text="Trial" />
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr align="center">
                                                <td width="350px">
                                                </td>
                                                <td colspan="7" align="center" valign="top">
                                                    <telerik:RadButton ID="rbSchSave" runat="server" Text="Save" AutoPostBack="false"
                                                        TabIndex="17" Width="100px" ValidationGroup="valPayrollTxns" OnClientClicking="rbSchSave_OnClientClicking">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbSchCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                                        TabIndex="18" Width="100px" CausesValidation="false" OnClientClicked="rbSchCancel_OnClientClicked">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                            </table>
                            </td> </tr> </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwEditPayrollHdr" runat="server" Behaviors="Close,Move,Resize"
                        Modal="true" Width="360px" Height="150px" VisibleStatusbar="false" Title="Edit">
                        <ContentTemplate>
                            <table id="tblpayrollhdr" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td valign="top" style="width: 80px;">
                                                    <asp:Label ID="lbleditPayrollHdr" runat="server" Text="Status :"></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 150px;">
                                                    <telerik:RadComboBox ID="rcbPayHdrStatus" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                        Width="90%" AllowCustomText="true" TabIndex="1" HighlightTemplatedItems="true"
                                                        OnClientSelectedIndexChanged="rcbPayHdrStatusEdit_OnClientSelectedIndexChanged"
                                                        ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="PayrollWorkQueue_OnClientKeyPressing"
                                                        OnClientDropDownClosed="rcbPayHdrStatus_OnClientDropDownClosed" EnableLoadOnDemand="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="NEW" Value="NEW" />
                                                            <telerik:RadComboBoxItem Text="EXAMINED" Value="EXAMINED" />
                                                            <telerik:RadComboBoxItem Text="PROCESSED" Value="PROCESSED" />
                                                            <telerik:RadComboBoxItem Text="CANCELLED" Value="CANCELLED" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblhdrstatus" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:CustomValidator ID="cvpayrollhdrstatus" runat="server" ControlToValidate="rcbPayHdrStatus"
                                                        ClientValidationFunction="cvpayrollhdrstatus_ClientValidationFunction" ValidateEmptyText="true"
                                                        ValidationGroup="valPayrollHdrs" Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Status" />
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr align="center">
                                                <td width="70px">
                                                </td>
                                                <td colspan="7" align="center" valign="top">
                                                    <telerik:RadButton ID="rbPayrollHdrsave" runat="server" Text="Save" AutoPostBack="false"
                                                        TabIndex="2" Width="100px" ValidationGroup="valPayrollHdrs" OnClientClicking="rbPayrollHdrsave_OnClientClicking">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbcancelPayrollHdr" runat="server" Text="Cancel" AutoPostBack="false"
                                                        TabIndex="3" Width="100px" CausesValidation="false" OnClientClicked="rbcancelPayrollHdr_OnClientClicked">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwPrintAllChecks" runat="server" VisibleStatusbar="false"
                        Title="Print All Checks" Behaviors="Close, Move" Width="500px" Height="200px"
                        Modal="true" EnableShadow="true" KeepInScreenBounds="true">
                        <ContentTemplate>
                            <table id="tblPrintAllChecks" runat="server" width="100%">
                                <tr>
                                    <td>
                                        <asp:Label ID="lblPrintAllGrp" runat="server"></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblPrintAllCheckDate" runat="server"></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgPrintAllChecks" runat="server" Width="100%" AllowFilteringByColumn="false">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="true" />
                                                <ClientEvents OnGridCreated="radGrid_OnGridCreated" OnCommand="rgPrintAllChecks_OnCommand"
                                                    OnRowDataBound="rgPrintAllChecks_OnRowDataBound" />
                                            </ClientSettings>
                                            <MasterTableView Width="100%" AutoGenerateColumns="False" ClientDataKeyNames="description, code">
                                                <NoRecordsTemplate>
                                                    <div style="text-align: left">
                                                        There are no records to display
                                                    </div>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridTemplateColumn HeaderText="Description" DataField="description">
                                                        <ItemTemplate>
                                                            <asp:LinkButton ID="lnkPayrollAllCheck" runat="server" Font-Bold="true" ForeColor="Blue"
                                                                OnClientClick="return lnkPayrollAllCheck_OnClientClick(this);"></asp:LinkButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="25%" VerticalAlign="Top" Font-Bold="true"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="left" Width="25%" VerticalAlign="Top" Wrap="false" />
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
            <tr>
                <td>
                    <telerik:RadWindow ID="rwAdditionalCharges" runat="server" Behaviors="Close,Move,Resize"
                        Modal="true" Title="Additional Charges" Width="880px" VisibleStatusbar="false"
                        Height="280px">
                        <ContentTemplate>
                            <table id="tblAddlCharges" runat="server" width="100%" style="table-layout: fixed;">
                                <tr id="trBindPayrolladdchrg" runat="server">
                                    <td>
                                        <tr>
                                            <td style="width: 100%">
                                                <telerik:RadGrid ID="rgPayAddlCharges" runat="server" Width="100%" GroupPanelPosition="Top"
                                                    GridLines="None" AllowSorting="true" AllowFilteringByColumn="true" ResolvedRenderMode="Classic"
                                                    AutoGenerateColumns="False" AllowMultiRowSelection="false">
                                                    <ClientSettings>
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        <ClientEvents OnGridCreated="radGrid_OnGridCreated" OnCommand="rgPayAddlCharges_OnCommand"
                                                            OnRowDataBound="rgPayAddlCharges_OnRowDataBound" />
                                                        <Selecting AllowRowSelect="true" />
                                                    </ClientSettings>
                                                    <ValidationSettings ValidationGroup="valCharge" />
                                                    <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="PAY_ADDL_CHG_CODE_ID,PAY_ADDL_CHG_ID,PAY_ADDL_CHG_CODE,AMOUNT,COMMENTS,DESCRIPTION"
                                                        CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                                                        <CommandItemTemplate>
                                                            <table id="tblAddlCmItmTmplte" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 20px;">
                                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            ToolTip="Add Additional Charge" CommandName="InitInsert" OnClientClick="return AddNewRecordButtonnew_OnClientClick(this);" />
                                                                    </td>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Additional Charge"
                                                                            SkinID="NoBold" OnClientClick="return AddNewRecordButtonnew_OnClientClick(this);"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="LnkAddlClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                            OnClientClick="return LnkAddlClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="LnkAddlShowFilter" runat="server" Text="Show Filter" CommandName="Show Filter"
                                                                            OnClientClick="return LnkAddlShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefreshAddchrg" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshAddchrg_OnClientClick(this);" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <CommandItemSettings AddNewRecordText="Add Additional Charges" RefreshText="" />
                                                        <Columns>
                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter AdditionalCharges column"
                                                                UniqueName="EditAdditionalCharges">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            </telerik:GridEditCommandColumn>
                                                            <telerik:GridBoundColumn DataField="PAY_ADDL_CHG_CODE" DataType="System.String" FilterControlAltText="Filter PAY_ADDL_CHG_CODE column"
                                                                FilterControlWidth="70%" HeaderText="Charge" SortExpression="PAY_ADDL_CHG_CODE"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" UniqueName="PAY_ADDL_CHG_CODE">
                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="100px" />
                                                                <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                    Font-Bold="true" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT column"
                                                                HeaderText="Amount" SortExpression="AMOUNT" UniqueName="AMOUNT" FilterControlWidth="70%"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="right" Width="80px" />
                                                                <HeaderStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                    Font-Bold="true" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="COMMENTS" FilterControlAltText="Filter COMMENTS column"
                                                                AutoPostBackOnFilter="true" HeaderText="Comments" SortExpression="COMMENTS" UniqueName="COMMENTS"
                                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" Width="275px" />
                                                                <HeaderStyle Width="275px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                    Font-Bold="true" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                                                                AutoPostBackOnFilter="true" HeaderText="Status" SortExpression="STATUS" UniqueName="STATUS"
                                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith" DefaultInsertValue="NEW">
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="ADJUST_FOR" FilterControlAltText="Filter ADJUST_FOR column"
                                                                AutoPostBackOnFilter="true" HeaderText="Adjust For" SortExpression="ADJUST_FOR"
                                                                UniqueName="ADJUST_FOR" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                                DefaultInsertValue="THIS_PAY" Visible="false">
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="DESCRIPTION" DataType="System.String" AutoPostBackOnFilter="true"
                                                                FilterControlWidth="80%" FilterControlAltText="Filter DESCRIPTION column" HeaderText="Charge Description"
                                                                SortExpression="DESCRIPTION" CurrentFilterFunction="StartsWith" UniqueName="DESCRIPTION">
                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="200px" />
                                                                <HeaderStyle Width="200px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                    Font-Bold="true" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteAdditionalCharges">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                            </telerik:GridButtonColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td align="right" width="605px">
                                                <telerik:RadButton ID="rbRegenerate" runat="server" Text="Regenerate" Visible="true"
                                                    OnClientClicking="rbRegenerate_OnClientClicking" AutoPostBack="false">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </td>
                                </tr>
                            </table>
                            <table id="tbladdChargEdit" runat="server">
                                <tr id="trEdiAddlcharge" runat="server">
                                    <td>
                                        <table id="tbaddchrg" runat="server" width="100%" style="table-layout: fixed;">
                                            <tr>
                                                <td style="width: 70px; vertical-align: top">
                                                    <asp:Label ID="lblCharge" runat="server" Text="Charge:"></asp:Label>
                                                </td>
                                                <td style="vertical-align: top; width: 230px">
                                                    <telerik:RadComboBox ID="rcbCharge" runat="server" DataTextField="PAY_ADDL_CHG_CODE"
                                                        EnableLoadOnDemand="true" HighlightTemplatedItems="true" Filter="StartsWith"
                                                        ChangeTextOnKeyBoardNavigation="true" AllowCustomText="true" OnClientKeyPressing="PayrollWorkQueue_OnClientKeyPressing"
                                                        OnClientSelectedIndexChanged="rcbCharge_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                                        OnClientDropDownClosed="rcbCharge_OnClientDropDownClosed" OnClientItemsRequesting="rcbCharge_OnClientItemsRequesting"
                                                        DataValueField="PAY_ADDL_CHG_CODE_ID" DropDownWidth="520px" EmptyMessage="Select"
                                                        TabIndex="41" Width="150px" Height="300px" OnClientItemsRequested="rcb_OnClientItemsRequested">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 200px; vertical-align: top; text-align: left;">
                                                                        <asp:Label ID="lblHdrPayAddlChargeCode" runat="server" Text="Pay Addl Charge Code"></asp:Label>
                                                                    </td>
                                                                    <td width="10px">
                                                                    </td>
                                                                    <td align="left">
                                                                        <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                    <table>
                                        <tr>
                                            <td style="width: 200px;">
                                                 #= Text #
                                            </td>
                                            <td width="10px">
                                            </td>
                                            <td>
                                               #= Attributes.DESCRIPTION #
                                            </td>
                                        </tr>
                                    </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="PayrollWorkQueue.aspx" Method="BindPayrollAdditionalChrg">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblrfvrcbCharge" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvChargeCodes" runat="server" ErrorMessage="Please select Charge"
                                                        ValidationGroup="valCharge" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbCharge"></asp:RequiredFieldValidator>
                                                </td>
                                                <td style="width: 70px; vertical-align: top;">
                                                    <asp:Label ID="lblAmount" runat="server" Text="Amount:"></asp:Label>
                                                </td>
                                                <td style="vertical-align: top;">
                                                    <telerik:RadNumericTextBox ID="rntbAmount" runat="server" NumberFormat-DecimalDigits="2"
                                                        TabIndex="42" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        Type="Number" Width="130px" Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfvAmnt" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvAmnt" runat="server" ErrorMessage="Please enter Amount"
                                                        ValidationGroup="valCharge" ForeColor="Red" Display="Dynamic" ControlToValidate="rntbAmount"></asp:RequiredFieldValidator>
                                                    <asp:RangeValidator ID="rvAmount" runat="server" MinimumValue="-999999.99" MaximumValue="999999.99"
                                                        ControlToValidate="rntbAmount" ValidationGroup="valCharge" ForeColor="Red" Type="Currency"
                                                        Text="Field must be of form 999999.99"></asp:RangeValidator>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 70px; vertical-align: top;">
                                                    <asp:Label ID="lblComments" runat="server" Text="Comments:"></asp:Label>
                                                </td>
                                                <td style="width: 230px;">
                                                    <telerik:RadTextBox ID="rtbComments" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        TabIndex="43" Width="225px" MaxLength="128" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        Style="text-transform: uppercase" TextMode="MultiLine" Height="55px">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 70px; vertical-align: top;">
                                                    <asp:Label ID="lbldescriptioncharge" runat="server" Text="Description:"></asp:Label>
                                                </td>
                                                <td style="vertical-align: top;">
                                                    <telerik:RadTextBox ID="rtbdesccharge" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        ReadOnly="true" Width="210px" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                        <table width="100%">
                                            <tr>
                                                <td colspan="11">
                                                    <table width="100%">
                                                        <tr>
                                                            <td align="center">
                                                                <telerik:RadButton ID="rbchargeSave" runat="server" Text="Save" AutoPostBack="false"
                                                                    TabIndex="44" Width="80px" ValidationGroup="valCharge" OnClientClicked="rbchargeSave_OnClientClicked">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbchargeCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                                                    Width="80px" OnClientClicked="rbchargeCancel_OnClientClicked" TabIndex="45">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfPayAddlID" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <asp:HiddenField ID="hfLogoPath" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
