<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ChargePostingQuery.aspx.vb"
    Inherits="PM_ChargePostingQuery" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmChargePostingQuery" runat="server">   
    <telerik:RadScriptManager ID="rsmChargePostingQuery" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpChargePostingQuery" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramChargePostingQuery" runat="server">
        <ClientEvents OnRequestStart="onRequestStart" />
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblChrgPstgQuery">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblChrgPstgQuery" LoadingPanelID="ralpChargePostingQuery" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbChargePostingQuery" runat="server">
        <script type="text/javascript">
            var alertFlag = "YES", browserWinHeight;

            function pageLoad() {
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
                wsBackStage.GetServerCurrentDate(GetServerCurrentDateSuccess, GetServerCurrentDateFailure);
                function GetServerCurrentDateSuccess(retDate) {
                    $find("<%= rdpToDate.ClientID %>").set_selectedDate(retDate);
                    $find("<%= rdpFromDate.ClientID %>").set_selectedDate(new Date(retDate.getFullYear(), retDate.getMonth(), 1));
                }
                function GetServerCurrentDateFailure(retVal) {
                    alert(retVal.get_message());
                }
                BindEmptyGrid();
            }

            function onRequestStart(sender, args) {
                if ((args.get_eventTarget().indexOf("rbHiddenExportExcel") >= 0))
                    args.set_enableAjax(false);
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

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }
           function rcbComboBox_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "10" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= ralpChargePostingQuery.ClientID %>").show("<%= tblChrgPstgQuery.ClientID %>");
                    var rcbHealthCenter = $find("<%= rcbHealthCenter.ClientID %>");
                    $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    document.getElementById("<%= hfGrPID.ClientID %>").value = sender.get_value();
                    rcbHealthCenter.clearItems();
                    rcbHealthCenter.clearSelection();
                    rcbHealthCenter.set_text("");
                    rcbHealthCenter.requestItems();
                    BindEmptyGrid();
                    clearFilter();
                    filterFunctionDefault();
                }
            }

            function rcbHealthCenter_OnClientItemsRequesting(sender, args) {
                args.get_context()["GrpID"] = document.getElementById("<%= hfGrPID.ClientID %>").value;
            }

            function rcbHealthCenter_OnClientItemsRequested(sender, args) {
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
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                sender.get_items().clear();
                                sender.hideDropDown();
                                return false;
                            }
                        }
                    }
                }
                checkboxAllchecked();
            }

            function rcbGroup_DropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    var rcbHealthCenter = $find("<%= rcbHealthCenter.ClientID %>");
                    $find("<%= rtbGrpName.ClientID %>").set_value("");
                    document.getElementById("<%= hfGrPID.ClientID %>").value = "";
                    document.getElementById("<%= hfhealthCenterIDList.ClientID %>").value = "";
                    sender.clearItems();
                    sender.clearSelection();
                    rcbHealthCenter.clearItems();
                    rcbHealthCenter.clearSelection();
                    rcbHealthCenter.set_text("");
                    BindEmptyGrid();
                    clearFilter();
                    filterFunctionDefault();
                }
            }

            function rbGetClaimPosting_OnClientClicking(sender, args) {
                var grp_id = $find("<%= ucGroupForGrid.ClientID %>_rcbGroup").get_value();
                var hc_id = $find("<%= rcbHealthCenter.ClientID %>").get_checkedItems();
                var fromDate = $find("<%= rdpFromDate.ClientID %>").get_selectedDate();
                var toDate = $find("<%= rdpToDate.ClientID %>").get_selectedDate();
                if (grp_id == "") {
                    alert("Please select Group.");
                    args.set_cancel(true);
                }
                else if (hc_id == "") {
                    alert("Please select Health Center.");
                    args.set_cancel(true);
                }
                else if (fromDate == null) {
                    alert("Please select From Date.");
                    args.set_cancel(true);
                }
                else if (toDate == null) {
                    alert("Please select To Date.");
                    args.set_cancel(true);
                }
                else if (fromDate > toDate) {
                    alert("To Date should be greater than From Date.");
                    args.set_cancel(true);
                }
                else {
                    iterateThroughCheckBoxes($find("<%= rcbHealthCenter.ClientID %>"));
                    $find('<%= rgChargePostingQuery.ClientID%>').get_masterTableView().showFilterItem();
                    BindCharPostQueryGrid();
                }
                return false;
            }

            function iterateThroughCheckBoxes(combobox) {
                var items = combobox.get_checkedItems();
                var itemsCount = items.length;
                var item;
                document.getElementById("<%= hfhealthCenterIDList.ClientID %>").value = "";
                for (var itemIndex = 0; itemIndex < itemsCount; itemIndex++) {
                    item = items[itemIndex];
                    if (document.getElementById("<%= hfhealthCenterIDList.ClientID %>").value != "")
                        document.getElementById("<%= hfhealthCenterIDList.ClientID %>").value = document.getElementById("<%= hfhealthCenterIDList.ClientID %>").value + "," + item.get_value();
                    else
                        document.getElementById("<%= hfhealthCenterIDList.ClientID %>").value = item.get_value();
                }
            }

            function checkboxAllchecked() {
                var items = $find("rcbHealthCenter").get_items();
                for (i = 0; i < items.get_count(); i++) {
                    items.getItem(i).check(true);
                }
                $find("<%= ralpChargePostingQuery.ClientID %>").hide("<%= tblChrgPstgQuery.ClientID %>");
            }

            function rgChargePostingQuery_OnKeyDown(e) {
                if (e.keyCode == 119) {
                    e.preventDefault();
                    document.activeElement.blur();
                    setTimeout(function () { rbGetClaimPosting.click(); }, 50);
                }
            }

            function rgChargePostingQuery_OnGridCreated(sender, args) {
                if (sender != null) {
                    var scrollArea = sender.GridDataDiv;
                    var providecideHt = browserWinHeight - 316;
                    if (scrollArea != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (providecideHt > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else
                            scrollArea.style.height = providecideHt + "px";
                    }
                }
            }

            function lnkRepLocClearFilter_OnClientClick(sender) {
                clearFilter();
                filterFunctionDefault();
                BindCharPostQueryGrid();
                return false;
            }

            function clearFilter() {
                var rgChargePostingQuery = $find("<%= rgChargePostingQuery.ClientID %>");
                var filterRow = $telerik.$(rgChargePostingQuery.get_element()).find(".rgFilterRow");
                rgChargePostingQuery.get_masterTableView().get_filterExpressions().clear();
                $telerik.findElement(filterRow[0], "payment_type").value = "";
                $telerik.findElement(filterRow[0], "AMD_CLM_HDR_ID").value = "";
                $telerik.findElement(filterRow[0], "ENTERED_PRC_CODE").value = "";
                $telerik.findElement(filterRow[0], "AMOUNT_CHARGED").value = "";
                $telerik.findElement(filterRow[0], "ALLOCATION_CODE").value = "";
                $telerik.findElement(filterRow[0], "AMOUNT").value = "";
                $telerik.findElement(filterRow[0], "ALLOCATION_DATE").value = "";
                $telerik.findElement(filterRow[0], "DOS").value = "";
                $telerik.findElement(filterRow[0], "STUDENT_NAME").value = "";
                $telerik.findElement(filterRow[0], "CARRIER_NAME").value = "";
                $telerik.findElement(filterRow[0], "HC_NAME").value = "";
                $telerik.findElement(filterRow[0], "PROVIDER_NAME").value = "";
                $telerik.findElement(filterRow[0], "Address_1").value = "";
                $telerik.findElement(filterRow[0], "Address_2").value = "";
                $telerik.findElement(filterRow[0], "City").value = "";
                $telerik.findElement(filterRow[0], "CarState").value = "";
                $telerik.findElement(filterRow[0], "Zip").value = "";
                if ($telerik.findControl(filterRow[0], "rcbPaymentType").get_value != "All") {
                    $telerik.findControl(filterRow[0], "rcbPaymentType").findItemByText("All").select();
                }
            }

            function filterFunctionDefault() {
                var rgChargePostingQuery = $find("<%= rgChargePostingQuery.ClientID %>");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("payment_type").set_filterFunction("StartsWith");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("AMD_CLM_HDR_ID").set_filterFunction("EqualTo");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("ENTERED_PRC_CODE").set_filterFunction("StartsWith");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("AMOUNT_CHARGED").set_filterFunction("EqualTo");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("ALLOCATION_CODE").set_filterFunction("StartsWith");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("AMOUNT").set_filterFunction("EqualTo");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("ALLOCATION_DATE").set_filterFunction("EqualTo");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("DOS").set_filterFunction("EqualTo");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("STUDENT_NAME").set_filterFunction("StartsWith");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("CARRIER_NAME").set_filterFunction("StartsWith");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("HC_NAME").set_filterFunction("StartsWith");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("PROVIDER_NAME").set_filterFunction("StartsWith");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("Address_1").set_filterFunction("StartsWith");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("Address_2").set_filterFunction("StartsWith");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("City").set_filterFunction("StartsWith");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("CarState").set_filterFunction("StartsWith");
                rgChargePostingQuery.get_masterTableView().getColumnByUniqueName("Zip").set_filterFunction("StartsWith");
            }

            function imgRefresh_OnClientClick(sender) {
                BindCharPostQueryGrid();
                return false;
            }

            // To assign empty Grid
            function BindEmptyGrid() {
                var masterTableView = $find("<%= rgChargePostingQuery.ClientID %>").get_masterTableView();
                if (masterTableView != null) {
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    $telerik.findElement(document, "lblTotalAmt").innerHTML = "";
                    rgChargePostingQuery_OnGridCreated($find("<%= rgChargePostingQuery.ClientID %>"), "");
                }
                return false;
            }

            function rgChargePostingQuery_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    BindCharPostQueryGrid();
                    return false;
                }
                return false;
            }

            function rgChargePostingQuery_OnRowDataBound(sender, args) {
                var lblTotalAmt = $telerik.findElement(document, "lblTotalAmt");
                if (lblTotalAmt.innerHTML != args.get_dataItem()["total_amt"]) {
                    lblTotalAmt.innerHTML = args.get_dataItem()["total_amt"];
                }
            }

            function BindCharPostQueryGrid() {
                if (document.getElementById("<%= hfhealthCenterIDList.ClientID %>").value != "") {
                    $find("<%= ralpChargePostingQuery.ClientID %>").show("<%= tblChrgPstgQuery.ClientID %>");
                    var masterTableView = $find("<%= rgChargePostingQuery.ClientID %>").get_masterTableView();
                    document.getElementById("<%= hfOrderByExcel.ClientID %>").value = masterTableView.get_sortExpressions().toString();
                    PageMethods.BindCharPostQryGrid(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), document.getElementById("<%= hfhealthCenterIDList.ClientID %>").value, $find("<%= rdpFromDate.ClientID %>").get_selectedDate(), $find("<%= rdpToDate.ClientID %>").get_selectedDate(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), BindCharPostQryGridSuccess, BindCharPostQryGridFailure);
                }
            }

            function BindCharPostQryGridSuccess(retList) {
                var masterTableView = $find("<%= rgChargePostingQuery.ClientID %>").get_masterTableView();
                if (retList.length > 0) {
                    if (retList[0].ErrMsg == "SUCCESS") {
                        masterTableView.set_virtualItemCount(retList[0].chargePostingQueryRowCount);
                        masterTableView.set_dataSource(retList);
                        masterTableView.dataBind();
                    }
                    else {
                        $find("<%= ralpChargePostingQuery.ClientID %>").hide("<%= tblChrgPstgQuery.ClientID %>");
                        alert(retList[0].ErrMsg);
                        return false;
                    }
                }
                else {
                    BindEmptyGrid();
                }
                rgChargePostingQuery_OnGridCreated($find("<%= rgChargePostingQuery.ClientID %>"), "");
                $find("<%= ralpChargePostingQuery.ClientID %>").hide("<%= tblChrgPstgQuery.ClientID %>");
                return false;
            }

            function BindCharPostQryGridFailure(result) {
                $find("<%= ralpChargePostingQuery.ClientID %>").hide("<%= tblChrgPstgQuery.ClientID %>");
                alert(result.get_message());
                return false;
            }

            function imgExporttoExcel_OnClientClick(sender) {

                var grp_id = $find("<%= ucGroupForGrid.ClientID%>_rcbGroup").get_value();
                var hc_id = $find("<%= rcbHealthCenter.ClientID%>").get_checkedItems();
                var fromDate = $find("<%=rdpFromDate.ClientID%>").get_selectedDate();
                var toDate = $find("<%=rdpToDate.ClientID%>").get_selectedDate();

                if (grp_id == "") {
                    alert("Please select Group.");
                    return false;
                }
                else if (hc_id == "") {
                    alert("Please select Health Center.");
                    return false;
                }
                else if (fromDate == null) {
                    alert("Please select From Date.");
                    return false;
                }
                else if (toDate == null) {
                    alert("Please select To Date.");
                    return false;
                }
                else if (fromDate > toDate) {
                    alert("To Date should be greater than From Date.");
                    return false;
                }
                else {
                    var grp_hdr = $find("<%= rtbGrpName.ClientID%>").get_value() + "-" + $find("<%= rcbHealthCenter.ClientID%>").get_text() + " PERIOD: " + $find("<%= rdpFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") + " To " + $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    var health_center_id = "";

                    $find("<%= ralpChargePostingQuery.ClientID %>").show("<%=tblChrgPstgQuery.ClientID %>");
                    if ($find("<%= rcbHealthCenter.ClientID%>").get_text() == "All Health Centers") {
                        health_center_id = "ALL";
                    }
                    else {
                        health_center_id = document.getElementById("<% = hfhealthCenterIDList.ClientID%>").value;
                    }
                    var param = "+P_GRP_HDR=" + grp_hdr + "+P_HC_ID=" + health_center_id +
                        "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") +
                        "+P_TO_DATE=" + $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") + "+P_GRP_ID=" + grp_id;

                    PageMethods.RunChargePostingQueryReport(param, RunReportSuccess, RunReportFailure);
                    return false;
                }
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%=rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[1]);
                }
                $find('<%= ralpChargePostingQuery.ClientID %>').hide('<%= tblChrgPstgQuery.ClientID %>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpChargePostingQuery.ClientID %>').hide('<%= tblChrgPstgQuery.ClientID %>');
                alert(retval.get_message());
            }
            
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblChrgPstgQuery" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td style="width: 35px;" valign="top">
                    <asp:Label ID="lblGrpName" runat="server" Text="Group"></asp:Label>
                </td>
                <td valign="top" style="width: 160px;">
                  <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                </td>
                <td style="width: 15%;">
                    <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="100%" onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="2">
                    </telerik:RadTextBox>
                </td>
                <td style="width: 80px;">
                    <asp:Label ID="lblHealthCenter" runat="server" Text="Health Center"></asp:Label>
                </td>
                <td style="width: 17%;">
                    <telerik:RadComboBox ID="rcbHealthCenter" runat="server" TabIndex="3" OnClientItemsRequesting="rcbHealthCenter_OnClientItemsRequesting"
                        AutoPostBack="false" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" CheckBoxes="true"
                        Localization-AllItemsCheckedString="All Health Centers" DropDownWidth="300px"
                        OnClientItemsRequested="rcbHealthCenter_OnClientItemsRequested" Width="100%"
                        DataTextField="hc_name" EnableCheckAllItemsCheckBox="true" Localization-CheckAllString="All Health Centers"
                        DataValueField="hc_id">
                        <WebServiceSettings Path="ChargePostingQuery.aspx" Method="GetHealthCenter" />
                    </telerik:RadComboBox>
                </td>
                <td style="width: 30px;">
                    <asp:Label ID="lblFromDate" runat="server" Text="From"></asp:Label>
                </td>
                <td style="width: 100px;">
                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px">
                        <DateInput ID="diFromDate" DateFormat="MM-dd-yyyy" runat="server" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td style="width: 15px;">
                    <asp:Label ID="lblToDate" runat="server" Text="To"></asp:Label>
                </td>
                <td style="width: 100px;">
                    <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px">
                        <DateInput ID="diToDate" DateFormat="MM-dd-yyyy" runat="server" TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td>
                    <telerik:RadButton ID="rbGetClaimPosting" Text="Get Posted Claims/F8" runat="server"
                        AutoPostBack="false" TabIndex="6" OnClientClicking="rbGetClaimPosting_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="11">
                    <telerik:RadGrid ID="rgChargePostingQuery" runat="server" AutoGenerateColumns="False"
                        PageSize="200" AllowPaging="true" AllowMultiColumnSorting="true" AllowFilteringByColumn="true"
                        AllowSorting="true" ShowFooter="true" GroupPanelPosition="Top" OnKeyDown="rgChargePostingQuery_OnKeyDown(event);">
                        <PagerStyle AlwaysVisible="true" PageSizes="20,50,100,150,200" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                            <ClientEvents OnGridCreated="rgChargePostingQuery_OnGridCreated" OnCommand="rgChargePostingQuery_OnCommand"
                                OnRowDataBound="rgChargePostingQuery_OnRowDataBound" />
                        </ClientSettings>
                        <GroupingSettings CaseSensitive="false" />
                        <MasterTableView AllowMultiColumnSorting="true" Width="100%" TableLayout="Fixed"
                            AllowFilteringByColumn="true" CommandItemDisplay="Top" ClientDataKeyNames="payment_type,AMD_CLM_HDR_ID,ENTERED_PRC_CODE,AMOUNT_CHARGED,ALLOCATION_CODE,AMOUNT,ALLOCATION_DATE,DOS,STUDENT_NAME,CARRIER_NAME,HC_NAME,PROVIDER_NAME,Address_1,Address_2,City,CarState,Zip">
                            <CommandItemTemplate>
                                <table id="tblchargeposting" runat="server" width="100%">
                                    <tr>
                                        <td align="right">
                                            <asp:LinkButton ID="lnkRepLocClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lnkRepLocClearFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 20px">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 20px">
                                            <asp:ImageButton ID="imgExporttoExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                Width="18px" Height="18px" ToolTip="ExportToExcel" OnClientClick="return imgExporttoExcel_OnClientClick(this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="payment_type" FilterControlAltText="Filter payment_type column"
                                    HeaderText="Type" SortExpression="payment_type" UniqueName="payment_type" FilterControlWidth="70%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="90px" />
                                </telerik:GridBoundColumn>
                                 <telerik:GridBoundColumn DataField="Type" FilterControlAltText="Filter Type column"
                                 HeaderText="Payment Type" SortExpression="Type" UniqueName="Type" FilterControlWidth="70%"
                                 AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="105px" />
                                     <ItemStyle HorizontalAlign="Left" />
                                     <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbPaymentType" runat="server" Width="108%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("TYPE").CurrentFilterValue %>'
                                         OnClientSelectedIndexChanged="rcbPaymentType_OnClientSelectedIndexChanged"
                                                                    OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                                    ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="LOCKBOX" Value="LOCKBOX" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="FORWARDED" Value="FORWARDED" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="RETURNED" Value="RETURNED" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="REFUND" Value="REFUND" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="TRANSFER" Value="TRANSFER" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="PATIENT" Value="PATIENT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="DOCTOR" Value="DOCTOR" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="TRAINER" Value="TRAINER" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="HEALTH" Value="HEALTH" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="COUNSEL" Value="COUNSEL" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="SCHOOL" Value="SCHOOL" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="CREDITCARD" Value="CREDITCARD" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbPaymentType" runat="server">
                                                                    <script type="text/javascript">
                                                                                function rcbPaymentType_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("Type", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("Type", args.get_item().get_value(), "EqualTo");
                                                                                 }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="AMD_CLM_HDR_ID" FilterControlAltText="Filter AMD_CLM_HDR_ID column"
                                    CurrentFilterFunction="EqualTo" HeaderText="Claim #" SortExpression="AMD_CLM_HDR_ID"
                                    AllowFiltering="true" UniqueName="AMD_CLM_HDR_ID" FilterControlWidth="70px" AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="110px" />
                                    <ItemStyle HorizontalAlign="Right" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ENTERED_PRC_CODE" FilterControlAltText="Filter ENTERED_PRC_CODE column"
                                    AutoPostBackOnFilter="true" HeaderText="Procedure" SortExpression="ENTERED_PRC_CODE"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="50px" UniqueName="ENTERED_PRC_CODE">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="90px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="AMOUNT_CHARGED" FilterControlAltText="Filter AMOUNT_CHARGED column"
                                    CurrentFilterFunction="EqualTo" FilterControlWidth="65px" AutoPostBackOnFilter="true"
                                    HeaderText="Charged" SortExpression="AMOUNT_CHARGED" UniqueName="AMOUNT_CHARGED"
                                    DataFormatString="{0:F2}">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="105px" />
                                    <ItemStyle HorizontalAlign="Right" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ALLOCATION_CODE" FilterControlAltText="Filter ALLOCATION_CODE column"
                                    AutoPostBackOnFilter="true" HeaderText="Allocation" SortExpression="ALLOCATION_CODE"
                                    FooterText="Total" CurrentFilterFunction="StartsWith" FilterControlWidth="50px"
                                    UniqueName="ALLOCATION_CODE">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="90px" />
                                    <FooterStyle Font-Bold="true" HorizontalAlign="Right" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="AMOUNT" FilterControlAltText="Filter AMOUNT column"
                                    FilterControlWidth="65px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                    Aggregate="Sum" HeaderText="Posted" SortExpression="AMOUNT" UniqueName="AMOUNT">
                                    <ClientItemTemplate>
                                           #=AMOUNT #
                                    </ClientItemTemplate>
                                    <FooterTemplate>
                                        <asp:Label ID="lblTotalAmt" runat="server"></asp:Label>
                                    </FooterTemplate>
                                    <FooterStyle HorizontalAlign="Right" Font-Bold="true" />
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="105px" />
                                    <ItemStyle HorizontalAlign="Right" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridDateTimeColumn DataField="ALLOCATION_DATE" FilterControlAltText="Filter ALLOCATION_DATE column"
                                    FilterControlWidth="75px" AutoPostBackOnFilter="true" HeaderText="Posted Date"
                                    FilterDateFormat="MM-dd-yyyy" PickerType="none" CurrentFilterFunction="EqualTo"
                                    DataFormatString="{0:MM-dd-yyyy}" SortExpression="ALLOCATION_DATE" UniqueName="ALLOCATION_DATE">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="115px" />
                                    <ItemStyle HorizontalAlign="Center" />
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="DOS" FilterControlAltText="Filter DOS column"
                                    PickerType="none" CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy}"
                                    FilterDateFormat="MM-dd-yyyy" FilterControlWidth="75px" AutoPostBackOnFilter="true"
                                    HeaderText="DOS" SortExpression="DOS" UniqueName="DOS">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="115px" />
                                    <ItemStyle HorizontalAlign="Center" />
                                </telerik:GridDateTimeColumn>
                                <telerik:GridBoundColumn DataField="STUDENT_NAME" FilterControlAltText="Filter STUDENT_NAME column"
                                    AutoPostBackOnFilter="true" HeaderText="Student Name" SortExpression="STUDENT_NAME"
                                    CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false" UniqueName="STUDENT_NAME"
                                    FilterControlWidth="200px">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="250px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CARRIER_NAME" FilterControlAltText="Filter CARRIER_NAME column"
                                    AutoPostBackOnFilter="true" HeaderText="Carrier Name" SortExpression="CARRIER_NAME"
                                    CurrentFilterFunction="StartsWith" ItemStyle-Wrap="true" UniqueName="CARRIER_NAME"
                                    FilterControlWidth="300px">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="350px" />
                                    <ItemStyle Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="HC_NAME" FilterControlAltText="Filter column3 column"
                                    AutoPostBackOnFilter="true" HeaderText="Health Center Name" SortExpression="HC_NAME"
                                    CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false" UniqueName="HC_NAME"
                                    FilterControlWidth="200px">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="250px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PROVIDER_NAME" FilterControlAltText="Filter column3 column"
                                    AutoPostBackOnFilter="true" HeaderText="Provider Name" SortExpression="PROVIDER_NAME"
                                    CurrentFilterFunction="StartsWith" ItemStyle-Wrap="false" UniqueName="PROVIDER_NAME"
                                    FilterControlWidth="160px">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="200px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Address_1" FilterControlAltText="Filter Address_1 column"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="80%" HeaderStyle-HorizontalAlign="Center"
                                    AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true" HeaderStyle-Width="250px"
                                    HeaderText="Carrier  Address 1" ItemStyle-HorizontalAlign="Left" ItemStyle-Wrap="true"
                                    SortExpression="Address_1" UniqueName="Address_1">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Address_2" FilterControlAltText="Filter Address_2 column"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="80%" HeaderStyle-HorizontalAlign="Center"
                                    AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true" HeaderStyle-Width="250px"
                                    HeaderText="Carrier Address 2" ItemStyle-HorizontalAlign="Left" ItemStyle-Wrap="true"
                                    SortExpression="Address_2" UniqueName="Address_2">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="City" FilterControlAltText="Filter City column"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%" HeaderStyle-HorizontalAlign="Center"
                                    AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true" HeaderStyle-Width="180px"
                                    HeaderText="Carrier City" ItemStyle-HorizontalAlign="Left" ItemStyle-Wrap="false"
                                    SortExpression="City" UniqueName="City">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CarState" FilterControlAltText="Filter CarState column"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="50%" HeaderStyle-HorizontalAlign="Center"
                                    AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true" HeaderStyle-Width="60px"
                                    HeaderText="Carrier State" ItemStyle-HorizontalAlign="Left" ItemStyle-Wrap="false"
                                    SortExpression="CarState" UniqueName="CarState">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Zip" FilterControlAltText="Filter Zip column"
                                    CurrentFilterFunction="StartsWith" ItemStyle-HorizontalAlign="Left" FilterControlWidth="65%"
                                    HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true"
                                    HeaderStyle-Width="80px" HeaderText="Carrier Zip" ItemStyle-Wrap="false" SortExpression="Zip"
                                    UniqueName="Zip">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <telerik:RadButton ID="rbHiddenExportExcel" runat="server" Style="display: none;">
                    </telerik:RadButton>                    
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfGrPID" runat="server" />
                    <asp:HiddenField ID="hfhealthCenterIDList" runat="server" />
                    <asp:HiddenField ID="hfOrderByExcel" runat="server" />
                    <asp:HiddenField ID="hfParam" runat="server" />
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
