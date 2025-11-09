<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PrintAutoBill.aspx.vb" Inherits="Bill_PrintAutoBill" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="hdPrintAutoBill" runat="server">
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
    <form id="frmPrintAutoBill" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPrintAutoBill" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPrintAutoBill" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampGeneralLists" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tbTabControl">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tbTabControl" LoadingPanelID="ralpPrintAutoBill" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPayroll" runat="server">
            <script language="javascript" type="text/javascript">
                var browserWinHeight = "";

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    if ($telerik.findElement($find("<%= rgAutoPrintBill.ClientID%>").get_element(), "lnkShowHideFilter").innerHTML = "Hide Filter");
                    $telerik.findElement($find("<%= rgAutoPrintBill.ClientID%>").get_element(), "lnkShowHideFilter").click();
                    BindGeneratePrintBillEmpty();
                }

                function rgAutoPrintBill_OnGridCreated(sender, args) {
                    if (typeof (window.innerWidth) == 'number') {
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        browserWinHeight = document.body.clientHeight;
                    }
                    var scrollArea = sender.GridDataDiv;
                    var OtherCtrlHT = 140;
                    var GenerateBillHeight = (browserWinHeight - OtherCtrlHT) * 0.7;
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
                    rgAutoPrintBill_OnGridCreated($find("<%= rgAutoPrintBill.ClientID %>"), '');
                }

                function rgBillBatchFind_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort") {
                        BindBatchGrid();
                    }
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

                // To bind record for RadGrid inside the RadWindow
                function BindBatchGrid() {
                    $find("<%= ralpPrintAutoBill.ClientID %>").show("<%= rgBillBatchFind.ClientID %>");
                    var BillHdrID = "";
                    var desc = "";
                    var BatchDate = "";
                    var Status = "";
                    if ($find("<%= rtbCode.ClientID %>").get_value() != "") {
                        BillHdrID = $find("<%= rtbCode.ClientID %>").get_value();
                    }
                    if ($find("<%= rtbDesc.ClientID %>").get_value() != "") {
                        desc = $find("<%= rtbDesc.ClientID %>").get_value();
                    }
                    if ($find("<%= rdpFindDate.ClientID %>").get_selectedDate() != null) {
                        BatchDate = $find("<%= rdpFindDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                    }
                    PageMethods.GetBatchBill($find("<%= rgBillBatchFind.ClientID %>").get_masterTableView().get_sortExpressions().toString(), BillHdrID, desc, BatchDate, GetBatchBillSuccess, GetBatchBillFailure);
                }

               function GetBatchBillSuccess(result) {
                    var rgBillBatchFind = $find("<%= rgBillBatchFind.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgBillBatchFind.set_virtualItemCount(result[0].RowCount);
                            rgBillBatchFind.clearSelectedItems();
                            rgBillBatchFind.set_dataSource(result);
                            rgBillBatchFind.dataBind();

                            var grid = $find("<%= rgBillBatchFind.ClientID %>");

                            if (rgBillBatchFind.get_element().clientHeight < 100) {
                                grid.get_element().style.height = "85" + "px";
                                grid.repaint();
                            }
                            else if (rgBillBatchFind.get_element().clientHeight > 400) {
                                grid.get_element().style.height = "400" + "px";
                                grid.repaint();
                            }
                            else if (rgBillBatchFind.get_element().clientHeight < 400) {
                                grid.get_element().style.height = rgBillBatchFind.get_element().clientHeight + 70 + "px";
                                grid.repaint();
                            }
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindBatchEmptyGrid();
                    }
                    $find("<%= rwBillsFind.ClientID %>").set_height(document.getElementById("<%= tblViewStudents.ClientID %>").clientHeight + 50 + "px");
                    $find("<%= rwBillsFind.ClientID %>").set_width(document.getElementById("<%= rgBillBatchFind.ClientID %>").clientWidth + 50 + "px");
                    $find("<%= ralpPrintAutoBill.ClientID %>").hide("<%= rgBillBatchFind.ClientID %>");
                    $find("<%= rtbCode.ClientID %>").focus();
                    return false;
                }

                function GetBatchBillFailure(result) {
                    $find("<%= ralpPrintAutoBill.ClientID %>").hide("<%= rgBillBatchFind.ClientID %>");
                     alert(result.get_message());
                 }

               function BindBatchEmptyGrid() {
                    var rgBillBatch = $find("<%= rgBillBatchFind.ClientID %>").get_masterTableView();
                    rgBillBatch.set_virtualItemCount(0);
                    rgBillBatch.set_dataSource(new Array());
                    rgBillBatch.dataBind();
                    rgBillBatch.clearSelectedItems();
                    $find("<%= rgBillBatchFind.ClientID %>").get_element().style.height = "80" + "px";
                    $find("<%= rgBillBatchFind.ClientID %>").repaint();
                    $find("<%= rwBillsFind.ClientID %>").set_height(document.getElementById("<%= tblViewStudents.ClientID %>").clientHeight + 50 + "px");
                    return false;
                }

                //Show Filter
                function lnkShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgAutoPrintBill.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgAutoPrintBill.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgAutoPrintBill.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAutoPrintBill.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                        lnkClearFilter_OnClientClick();
                    }
                    return false;
                }

                //Clear Filter
                function lnkClearFilter_OnClientClick(sender, args) {
                    var rgAutoPrintBill = $find("<%= rgAutoPrintBill.ClientID %>");
                    var filterRow = $telerik.$(rgAutoPrintBill.get_element()).find(".rgFilterRow");
                    var bil_hdr_id = $telerik.findElement(filterRow[0], "bil_hdr_id");
                    var bill_date = $telerik.findElement(filterRow[0], "bill_date");
                    var grp_num = $telerik.findElement(filterRow[0], "grp_num");
                    var rcbBilRateBreak = $telerik.findControl(filterRow[0], "rcbBilRateBreak");
                    var rcbSummaryFlag = $telerik.findControl(filterRow[0], "rcbSummaryFlag");
                    var name = $telerik.findElement(filterRow[0], "name");
                    var bil_period_start_date = $telerik.findElement(filterRow[0], "bil_period_start_date");
                    var bil_period_end_date = $telerik.findElement(filterRow[0], "bil_period_end_date");
                    var rep_loc_code = $telerik.findElement(filterRow[0], "rep_loc_code");
                    rgAutoPrintBill.get_masterTableView().get_filterExpressions().clear();

                    if (bil_hdr_id.value != "" || bill_date.value != "" || grp_num.value != "" || rcbBilRateBreak.get_value() != "All" || rcbSummaryFlag.get_value() != "All" ||
                        name.value != "" || bil_period_start_date.value != "" || bil_period_end_date.value != "" || rep_loc_code.value != "") {
                        BindGeneratePrintBill();
                    }

                    bil_hdr_id.value = "";
                    bill_date.value = "";
                    grp_num.value = "";
                    rcbBilRateBreak.set_text("All");
                    rcbSummaryFlag.set_text("All");
                    name.value = "";
                    bil_period_start_date.value = "";
                    bil_period_end_date.value = "";
                    rep_loc_code.value = "";
                    return false;
                }

                function rbFind_OnClientClicked(sender) {
                    $find("<%= rtbCode.ClientID %>").set_value("");
                    $find("<%= rtbDesc.ClientID %>").set_value("");
                    $find("<%= rdpFindDate.ClientID %>").set_selectedDate(null);
                    $find("<%= rwBillsFind.ClientID %>").show();
                    BindBatchGrid();
                    return false;
                }

                function imgRefresh_OnClientClick(sender, args) {
                    if ($find("<%=rgAutoPrintBill.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        $find("<%= ralpPrintAutoBill.ClientID %>").show("<%= tbTabControl.ClientID %>");
                        BindGeneratePrintBill();
                    }
                    else {
                        BindGeneratePrintBillEmpty();
                    }
                    $find("<%= ralpPrintAutoBill.ClientID %>").hide("<%= tbTabControl.ClientID %>");
                    return false;
                }

                function BindBillBatchFind() {
                    PageMethods.GetBill(document.getElementById("<%=hfBillHdrFind.ClientID %>").value, GetBillSuccess, GetBillFaliure);
                    return false;
                }

                function GetBillSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rtbDataCode.ClientID%>").set_value(result.split("|")[1]);
                        $find("<%= rtbName.ClientID %>").set_value(result.split("|")[2]);
                        $find("<%= rtbStatus.ClientID %>").set_value(result.split("|")[3]);
                        $find("<%= rtbDate.ClientID %>").set_selectedDate(result.split("|")[4] != "" ? new Date(result.split("|")[4]) : null);
                    }
                    else {
                        alert(result.split("|")[1]);
                        return false;
                    }
                }

                function GetBillFaliure(result) {
                    alert(result.get_message());
                    return false;
                }

                function BindGeneratePrintBill() {
                    var rgAutoPrintBill = $find("<%=rgAutoPrintBill.ClientID %>").get_masterTableView();
                    if (document.getElementById("<%= hfBillHdrFind.ClientID %>").value != "") {
                        $find("<%= ralpPrintAutoBill.ClientID %>").show("<%= tbTabControl.ClientID %>");
                        PageMethods.GeneratePrintBill(document.getElementById("<%= hfBillHdrFind.ClientID %>").value,
                                                                               rgAutoPrintBill.get_currentPageIndex(),
                                                                              rgAutoPrintBill.get_pageSize(),
                                                                               rgAutoPrintBill.get_sortExpressions().toString(),
                                                                             rgAutoPrintBill.get_filterExpressions().toList(),
                                                       GeneratePrintBillSuccess, GeneratePrintBillFailure);
                    }
                    else {
                        BindGeneratePrintBillEmpty();
                        $find("<%= ralpPrintAutoBill.ClientID %>").hide("<%= tbTabControl.ClientID %>");
                    }
                }


                function GeneratePrintBillSuccess(result) {
                    var masterTableView = $find("<%=rgAutoPrintBill.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(result[0].RowCount);
                            masterTableView.set_dataSource(result);
                            masterTableView.clearSelectedItems();
                            masterTableView.dataBind();
                            if (masterTableView.get_selectedItems().length == 0)
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindGeneratePrintBillEmpty();
                    }
                    rgAutoPrintBill_OnGridCreated($find("<%= rgAutoPrintBill.ClientID %>"), "");
                    $find("<%= ralpPrintAutoBill.ClientID %>").hide("<%= tbTabControl.ClientID %>");
                    return false;
                }

                function GeneratePrintBillFailure(result) {
                    $find("<%= ralpPrintAutoBill.ClientID %>").hide("<%= tbTabControl.ClientID %>");
                    alert(result.get_message());
                }

                function rgAutoPrintBill_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "PageSize" || args.get_commandName() == "Page" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        BindGeneratePrintBill();
                    }
                }

                function BindGeneratePrintBillEmpty() {
                    var masterTableView = $find("<%=rgAutoPrintBill.ClientID %>").get_masterTableView();
                    masterTableView.set_dataSource(new Array());
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.dataBind();
                    rgAutoPrintBill_OnGridCreated($find("<%= rgAutoPrintBill.ClientID %>"), '');
                    $find("<%= ralpPrintAutoBill.ClientID %>").hide("<%= tbTabControl.ClientID %>");
                    return false;
                }

                function rgBillBatchFind_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfBillHdrFind.ClientID %>").value = args.getDataKeyValue("BillbchID");
                    $find("<%= rwBillsFind.ClientID %>").close();
                    BindBillBatchFind();
                    BindGeneratePrintBill();
                }

                function rgAutoPrintBill_OnRowDataBound(sender, args) {
                   if (document.getElementById("<%= hfBillHdrFind.ClientID %>").value == args.get_dataItem()["BillbchID"]) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                    var cbRateFlag = args.get_item().findElement("cbRateFlag");
                    if (cbRateFlag != null) {
                        if (args.get_dataItem()["bil_rate_break"] == "Y")
                            cbRateFlag.checked = true;
                        else
                            cbRateFlag.checked = false;
                    }
                    var cbSummaryFlag = args.get_item().findElement("cbSummaryFlag");
                    if (cbSummaryFlag != null) {
                        if (args.get_dataItem()["rep_loc_summary_flag  "] == "Y")
                            cbSummaryFlag.checked = true;
                        else
                            cbSummaryFlag.checked = false;
                    }
                }

                function rbRwFind_OnClientClicked(sender, args) {
                    BindBatchGrid();
                }

                // When click Print button 
                function rbPrint_OnClientClicking(sender, args) {
                    if ($find("<%= rgAutoPrintBill.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select Bill");
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpPrintAutoBill.ClientID %>").show("<%= tbTabControl.ClientID %>");
                        if (document.getElementById("<%= hfBillHdrFind.ClientID %>").value != null) {
                            var hfBillHdrFind = document.getElementById("<%= hfBillHdrFind.ClientID %>").value;
                            var paramlist = "+P_BIL_BCH_ID=" + hfBillHdrFind;
                            hfBillHdrFind = "";
                            
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.GetAttFile(document.getElementById("<%= hfBillHdrFind.ClientID %>").value, GetAttFileSuccess, RunReportFailure);
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("employee_census_barcode", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                        }
                                    }
                                }
                            }
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("employee_census_barcode", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                }
                                else {                                    
                                    PageMethods.GetAttFile(document.getElementById("<%= hfBillHdrFind.ClientID %>").value, GetAttFileSuccess, RunReportFailure);

                                }
                            }
                        }
                    }
                }

                function GetAttFileSuccess(result) {
                    var paramlist = "";
                    if (result.split("~")[0] == "SUCCESS") {
                        paramlist = result.split("~")[1];
                        PageMethods.RunBillReports(paramlist, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        $find("<%= ralpPrintAutoBill.ClientID %>").hide("<%= rgBillBatchFind.ClientID %>");
                        alert(result.split("~")[1]);
                    }
                }              

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%=hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                    }
                    $find("<%= ralpPrintAutoBill.ClientID %>").hide("<%= tbTabControl.ClientID %>");
                }

                function RunReportFailure(retval) {
                    alert(retval.get_message());
                    $find("<%= ralpPrintAutoBill.ClientID %>").hide("<%= tbTabControl.ClientID %>");
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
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
        <table id="tbTabControl" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadPanelBar ID="rpbGroups" runat="server" Width="100%">
                        <Items>
                            <telerik:RadPanelItem runat="server" Text="Auto Generated Bills" Font-Bold="true"
                                ChildGroupCssClass="splitterItem" PostBack="false" Expanded="true" Value="rpiBills">
                                <ContentTemplate>
                                    <table>
                                        <tr>
                                            <td style="padding-left: 12px">
                                                <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                                    ToolTip="Search Batch" OnClientClick="return rbFind_OnClientClicked(this);" />
                                            </td>
                                            <td style="padding-left: 60px">
                                                <asp:Label ID="lblDataCode" runat="server" Text="Batch"></asp:Label>
                                            </td>
                                            <td style="padding: 5px">
                                                <telerik:RadTextBox ID="rtbDataCode" runat="server" ReadOnly="true" Width="80px"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="padding-left: 10px">
                                                <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                            </td>
                                            <td style="padding: 5px">
                                                <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="280px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="padding-left: 10px">
                                                <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                                            </td>
                                            <td style="padding: 5px">
                                                <telerik:RadTextBox ID="rtbStatus" runat="server" ReadOnly="true" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="padding-left: 10px">
                                                <asp:Label ID="lblDate" runat="server" Text="Batch Dt"></asp:Label>
                                            </td>
                                            <td style="padding: 5px">
                                                <telerik:RadDateInput ID="rtbDate" runat="server" ReadOnly="true" Width="100px" DateFormat="MM-dd-yyyy"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadDateInput>
                                            </td>
                                        </tr>
                                    </table>
                                </ContentTemplate>
                            </telerik:RadPanelItem>
                        </Items>
                    </telerik:RadPanelBar>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow runat="server" ID="rwBillsFind" Title="Auto Bill Batch" VisibleStatusbar="false"
                        Height="220px" Width="690px" Modal="true" EnableShadow="true" Opacity="100" DestroyOnClose="true"
                        Behaviors="Move,Close" KeepInScreenBounds="true" AutoSize="true">
                        <ContentTemplate>
                            <table id="tblViewStudents" runat="server" width="550px">
                                <tr>
                                    <td>
                                        <asp:Label ID="lblCode" runat="server" Text="Batch: "></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbCode" runat="server" Width="100px" TabIndex="1">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblDesc" runat="server" Text="Description : "></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbDesc" runat="server" Width="205px" TabIndex="2">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblFindDate" runat="server" Text="Date : "></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadDatePicker ID="rdpFindDate" runat="server" Width="110px">
                                            <DateInput ID="diFindDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="4" align="center">
                                        <telerik:RadButton ID="rbRwFind" runat="server" Text="Find" AutoPostBack="false"
                                            TabIndex="4" OnClientClicked="rbRwFind_OnClientClicked">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="4">
                                        <telerik:RadGrid ID="rgBillBatchFind" runat="server" EnableViewState="true" Width="100%"
                                            AllowSorting="true" GridLines="None">
                                            <ClientSettings>
                                                <ClientEvents OnCommand="rgBillBatchFind_OnCommand" OnRowSelected="rgBillBatchFind_OnRowSelected" />
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            </ClientSettings>
                                            <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                AllowMultiColumnSorting="true" CommandItemDisplay="None" ClientDataKeyNames="BillbchID">
                                                <NoRecordsTemplate>
                                                    No records to display
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="Center"
                                                        ItemStyle-VerticalAlign="Top">
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn HeaderText="Batch#" DataField="BillbchID" SortExpression="BillbchID"
                                                        DataType="System.Int32" FilterControlAltText="Filter BillbchID column" ReadOnly="true"
                                                        CurrentFilterFunction="EqualTo" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                        ItemStyle-Wrap="false" ItemStyle-Width="85px" HeaderStyle-Width="85px" ItemStyle-HorizontalAlign="Right">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Description" DataField="DataDesc" SortExpression="DataDesc"
                                                        FilterControlAltText="Filter DataDesc column" CurrentFilterFunction="StartsWith"
                                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                        ItemStyle-Width="150px" HeaderStyle-Width="150px" ItemStyle-HorizontalAlign="Left">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Batch Date" DataField="BatchDate" SortExpression="BatchDate"
                                                        FilterControlAltText="Filter BatchDate column" CurrentFilterFunction="EqualTo"
                                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                        ItemStyle-Width="80px" HeaderStyle-Width="80px" ItemStyle-HorizontalAlign="Center">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Status" DataField="Status" SortExpression="Status"
                                                        FilterControlAltText="Filter Status column" CurrentFilterFunction="StartsWith"
                                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                        ItemStyle-Width="80px" HeaderStyle-Width="80px" ItemStyle-HorizontalAlign="Left">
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
                    <telerik:RadGrid ID="rgAutoPrintBill" runat="server" AutoGenerateColumns="False"
                        AllowSorting="true" AllowFilteringByColumn="true" AllowAutomaticInserts="True"
                        PagerStyle-AlwaysVisible="true" onkeydown="PreventBackSpaceTemp(this, event);"
                        AllowAutomaticUpdates="True" AllowAutomaticDeletes="True" Width="100%" GridLines="None"
                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" AllowPaging="true"
                        PageSize="50">
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgAutoPrintBill_OnGridCreated" OnCommand="rgAutoPrintBill_OnCommand"
                                OnRowDataBound="rgAutoPrintBill_OnRowDataBound" />
                            <Selecting AllowRowSelect="True" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="1" />
                        </ClientSettings>
                        <GroupingSettings CaseSensitive="false" />
                        <MasterTableView AutoGenerateColumns="False" Width="100%" CommandItemDisplay="Top"
                            AllowMultiColumnSorting="true" DataKeyNames="bil_hdr_id,grp_num,name,rep_loc_code,bill_date,bil_rate_break,rep_loc_summary_flag,bil_period_start_date,bil_period_end_date"
                            EditMode="InPlace" AllowPaging="true">
                            <CommandItemTemplate>
                                <table width="100%" runat="server" id="tblCmdItemTemplate">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblprintbill" runat="server" Text="Bills Need to Print" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td align="right">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="Clear Filter"
                                                OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 5%; padding-right: 12px">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Hide Filter" ToolTip="Show Filter"
                                                OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="width: 1%">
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
                                <telerik:GridTemplateColumn DataField="bil_hdr_id" FilterControlAltText="Filter bil_hdr_id"
                                    HeaderText="Bill Num" SortExpression="bil_hdr_id" FilterControlWidth="70%" UniqueName="bil_hdr_id"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <ClientItemTemplate>
                                    #=bil_hdr_id#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="12%" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                    HeaderText="Group" SortExpression="grp_num" FilterControlWidth="70%" UniqueName="grp_num"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <ClientItemTemplate>
                                    #=grp_num#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="name" FilterControlAltText="Filter name column"
                                    HeaderText="Name" SortExpression="name" FilterControlWidth="70%" UniqueName="name"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <ClientItemTemplate>
                                    #=name#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="rep_loc_code" FilterControlAltText="Filter rep_loc_code column"
                                    CurrentFilterFunction="StartsWith" HeaderText="Location" SortExpression="rep_loc_code"
                                    FilterControlWidth="70%" UniqueName="rep_loc_code" AutoPostBackOnFilter="true">
                                    <ClientItemTemplate>
                                    #=rep_loc_code#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridDateTimeColumn DataField="bill_date" HeaderText="Bill Date" FilterDateFormat="MM-dd-yyyy"
                                    FilterControlAltText="Filter bill_date column" DataFormatString="{0:MM-dd-yyyy}"
                                    FilterControlWidth="70%" HeaderStyle-Width="120px" DataType="System.DateTime"
                                    PickerType="None" SortExpression="bill_date" AutoPostBackOnFilter="true" UniqueName="bill_date"
                                    ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                    ReadOnly="true" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                    HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false" CurrentFilterFunction="EqualTo">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridTemplateColumn DataField="bil_rate_break" FilterControlAltText="Filter bil_rate_break column"
                                    UniqueName="bil_rate_break" CurrentFilterFunction="StartsWith" HeaderText="Rate Break?"
                                    SortExpression="bil_rate_break" AutoPostBackOnFilter="true" FilterControlWidth="56%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbBilRateBreak" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("bil_rate_break").CurrentFilterValue %>'
                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" OnClientKeyPressing="OnClientKeyPressing"
                                            OnClientSelectedIndexChanged="rcbBilRateBreak_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbBilRateBreak" runat="server">
                                            <script type="text/javascript">
                                                function rcbBilRateBreak_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("bil_rate_break", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("bil_rate_break", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbRateFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="rep_loc_summary_flag" HeaderText="Dept Summary?"
                                    UniqueName="rep_loc_summary_flag" FilterControlAltText="Filter rep_loc_summary_flag column"
                                    CurrentFilterFunction="StartsWith" SortExpression="rep_loc_summary_flag" FilterControlWidth="56%"
                                    AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbSummaryFlag" runat="server" Width="60%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("rep_loc_summary_flag").CurrentFilterValue %>'
                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" OnClientKeyPressing="OnClientKeyPressing"
                                            OnClientSelectedIndexChanged="rcbSummaryFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbSummaryFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbSummaryFlag_OnClientSelectedIndexChanged(sender, args) {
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
                                        <asp:CheckBox ID="cbSummaryFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridDateTimeColumn DataField="bil_period_start_date" HeaderText="Period Start Date"
                                    FilterDateFormat="MM-dd-yyyy" FilterControlAltText="Filter bil_period_start_date column"
                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="70%" HeaderStyle-Width="130px"
                                    DataType="System.DateTime" PickerType="None" SortExpression="bil_period_start_date"
                                    AutoPostBackOnFilter="true" UniqueName="bil_period_start_date" ItemStyle-HorizontalAlign="Center"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Width="130px" ReadOnly="true" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false"
                                    CurrentFilterFunction="EqualTo">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="bil_period_end_date" HeaderText="Period End Date"
                                    FilterControlAltText="Filter bil_period_end_date column" DataFormatString="{0:MM-dd-yyyy}"
                                    FilterControlWidth="70%" HeaderStyle-Width="130px" DataType="System.DateTime"
                                    PickerType="None" SortExpression="bil_period_end_date" AutoPostBackOnFilter="true"
                                    FilterDateFormat="MM-dd-yyyy" UniqueName="bil_period_end_date" ItemStyle-HorizontalAlign="Center"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Width="130px" ReadOnly="true" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false"
                                    CurrentFilterFunction="EqualTo">
                                </telerik:GridDateTimeColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <telerik:RadButton ID="rbPrint" Width="100px" Text="Print" runat="server" ToolTip="Print Bills"
                        OnClientClicking="rbPrint_OnClientClicking" AutoPostBack="false">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfBillHdrFind" runat="server" />
        <asp:HiddenField ID="hfParam" runat="server" />
         <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
