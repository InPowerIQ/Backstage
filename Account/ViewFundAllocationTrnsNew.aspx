<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ViewFundAllocationTrnsNew.aspx.vb"
    Inherits="Account_ViewFundAllocationTrnsNew" %>

<%@ Register Src="~/Tools/ucBillHeadersView.ascx" TagName="ucBillHeadersView" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>

<body>

    <form id="frmViewFundAllocTrn" runat="server">
    <telerik:RadScriptManager ID="rsmViewFundAllocTrn" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpViewFundAllocTrn" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <div>
        <telerik:RadScriptBlock ID="rsbViewFundAllocTrn" runat="server">
            <script type="text/javascript">
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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
                    BindEmptyBills();
                    BindEmptyBillDetails();
                    var rgBillDetails = $find("<%= rgBillDetails.ClientID %>");
                    rgBillDetails.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgBillDetails.get_element(), "lbClearFilterBilDet").style.display = "none";
                    var rgFndAllocTrns = $find("<%= rgFndAllocTrns.ClientID %>");
                    rgFndAllocTrns.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgFndAllocTrns.get_element(), "lbClearFilterFundAlloc").style.display = "none";
                    BindEmptyFndAllocTrns();
                }

                function rgBillDetails_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHeight = (browserWinHeight - 200) / 2;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";

                    if (sender.get_id().indexOf("rgBillDetails") != -1) {
                        if ($find("<%= rgBillDetails.ClientID %>").get_masterTableView() != null) {
                            if ($find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                                $find("<%= rgBillDetails.ClientID %>").GridDataDiv.scrollTop = $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                            }
                        }
                    }
                }

                function BillHdrsViewReturn(bil_hdr_id) {
                    document.getElementById("<%= hfQryBilHdrID.ClientID %>").value = bil_hdr_id;
                    BindQryBillsGrid();
                    BindBillDetails();
                    return false;
                }

                function rbReport_OnClientClicking(sender, args) {                    
                    if (document.getElementById("<%= hfQryBilHdrID.ClientID %>").value == 0) {
                        alert("Please select a Bill");
                        return false;
                    }
                    $find("<%= ralpViewFundAllocTrn.ClientID %>").show("<%= tblViewFundAlloc.ClientID %>");
                    var p_bil_hdr_id = document.getElementById("<%= hfQryBilHdrID.ClientID %>").value;
                    var param = "+p_bil_hdr_id= " + p_bil_hdr_id;
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunViewFundAllocationTrnsNewReport(param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("bill_fund_allocations", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                           wsBackStage.GetReportFileName("bill_fund_allocations", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                        else {
                            PageMethods.RunViewFundAllocationTrnsNewReport(param, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                    }
                    
                }

                function GetReportFileNameSuccess(retVal) {
                    retVal = retVal.split("|");
                    if (retVal[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal[1]);
                    }
                    $find("<%= ralpViewFundAllocTrn.ClientID %>").hide("<%= tblViewFundAlloc.ClientID %>");
                }

                function GetReportFileNameFailure(result) {
                    $find("<%= ralpViewFundAllocTrn.ClientID %>").hide("<%= tblViewFundAlloc.ClientID %>");
                    alert(result.get_message());
                }

                //------------------------------------------------------- Bill Details Tab Begin-----------------------------------------------------------------------------//

                function rgBillDetails_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (document.getElementById("<%= hfQryBilHdrID.ClientID %>").value == "") {
                        alert("Please select a Bill");
                        return false;
                    }
                    if (args.get_commandName() == "Sort") {
                        BindBillDetails();
                    }
                    return false;
                }

                function BindEmptyBillDetails() {
                    var masterTableView = $find("<%= rgBillDetails.ClientID %>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgBillDetails_OnGridCreated($find("<%= rgBillDetails.ClientID %>"), "");
                    BindEmptyFndAllocTrns();
                    return false;
                }

                function BindBillDetails() {
                    $find("<%= ralpViewFundAllocTrn.ClientID %>").show("<%= tblViewFundAlloc.ClientID %>");
                    var masterTableView = $find("<%= rgBillDetails.ClientID %>").get_masterTableView();
                    if (document.getElementById("<%= hfQryBilHdrID.ClientID %>").value != "") {
                        PageMethods.GetBillDetails(document.getElementById("<%= hfQryBilHdrID.ClientID %>").value, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetBillDetailsSuccess, GetBillDetailsFailure);
                    }
                    return false;
                }

                function GetBillDetailsSuccess(BillDetailsList) {
                    var masterTableView = $find("<%= rgBillDetails.ClientID %>").get_masterTableView();
                    if (BillDetailsList.length > 0) {
                        if (BillDetailsList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(BillDetailsList);
                            masterTableView.clearSelectedItems();
                            masterTableView.dataBind();
                            rgBillDetails_OnGridCreated($find("<%= rgBillDetails.ClientID %>"), '');
                            if (masterTableView.get_selectedItems().length == 0)
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(BillDetailsList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyBillDetails();
                    }
                    rgBillDetails_OnGridCreated($find("<%= rgBillDetails.ClientID %>"), '');
                    $find("<%= ralpViewFundAllocTrn.ClientID %>").hide("<%= tblViewFundAlloc.ClientID %>");
                    return false;
                }

                function GetBillDetailsFailure(result) {
                    $find("<%= ralpViewFundAllocTrn.ClientID %>").hide("<%= tblViewFundAlloc.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function imgRefresh_OnClientClick(sender) {
                    if (document.getElementById("<%= hfQryBilHdrID.ClientID %>").value == "")
                        BindEmptyBillDetails();
                    else
                        BindBillDetails();
                    return false;
                }

                function lbShowFilterBilDet_OnClientClick(sender) {
                    if (document.getElementById("<%= hfQryBilHdrID.ClientID %>").value == "") {
                        alert("Please select a Bill");
                        return false;
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgBillDetails.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgBillDetails.ClientID %>").get_element(), "lbClearFilterBilDet").style.display = "";
                        
                    }
                    else {
                        $find("<%= rgBillDetails.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgBillDetails.ClientID %>").get_element(), "lbClearFilterBilDet").style.display = "none";
                        ClearFilter();
                    }
                    rgBillDetails_OnGridCreated($find("<%= rgBillDetails.ClientID %>"), '');
                    return false;
                }

                function lbClearFilterBilDet_OnClientClick(sender) {
                    ClearFilter();
                    return false;
                }

                function ClearFilter() {
                    var rgBillDetails = $find("<%= rgBillDetails.ClientID %>");
                    var filterRow = $telerik.$(rgBillDetails.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "PLN_NUM").value = "";
                    $telerik.findElement(filterRow[0], "FEE_CODE").value = "";
                    $telerik.findElement(filterRow[0], "NAME").value = "";
                    $telerik.findElement(filterRow[0], "FIRST_NAME").value = "";
                    $telerik.findElement(filterRow[0], "BIL_AMT").value = "";
                    rgBillDetails.get_masterTableView().get_filterExpressions().clear();
                    BindBillDetails();
                    return false;
                }

                function rgBillDetails_OnKeyDown(sender, event) {
                    // F8 Shortcut
                    var masterTableView = $find("<%=rgBillDetails.ClientID %>").get_masterTableView();
                    if (event.keyCode == 119) {
                        event.preventDefault();
                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                        document.activeElement.blur();
                        setTimeout(function () {
                            if ($find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "")
                                alert("Please enter some filter criteria");

                            else {
                                BindBillDetails();
                            }
                          }, 50);
                    }
                }

                function lnkGetBillDet_OnClientClick(sender, args) {
                    if ($find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                        alert("Please enter any one filter criteria.");
                    }
                    else {
                        BindBillDetails();
                    }
                    return false;
                }

                function rgBillDetails_OnRowSelecting(sender, args) {
                    $find("<%= ralpViewFundAllocTrn.ClientID %>").show("<%= tblViewFundAlloc.ClientID %>");
                    l_bil_dtl_id = args.getDataKeyValue("bil_dtl_id");
                    BindFndAllocTrns();
                }

                //------------------------------------------------------- Bill Details Tab End-----------------------------------------------------------------------------//

                //------------------------------------------------------- Fund Allocation Tab Begin-----------------------------------------------------------------------------//

                function rgFndAllocTrns_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (document.getElementById("<%= hfQryBilHdrID.ClientID %>").value == "") {
                        alert("Please select a Bill");
                        return false;
                    }
                    
                    if (args.get_commandName() == "Sort") {
                        $find("<%= ralpViewFundAllocTrn.ClientID %>").show("<%= tblViewFundAlloc.ClientID %>");
                        BindFndAllocTrns();
                    }
                    return false;
                }

                function BindEmptyFndAllocTrns() {
                    var masterTableView = $find("<%= rgFndAllocTrns.ClientID %>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgBillDetails_OnGridCreated($find("<%= rgFndAllocTrns.ClientID %>"), "");
                    $find("<%= ralpViewFundAllocTrn.ClientID %>").hide("<%= tblViewFundAlloc.ClientID %>");
                    return false;
                }

                function BindFndAllocTrns() {

                    
                    var masterTableView = $find("<%= rgFndAllocTrns.ClientID %>").get_masterTableView();
                    PageMethods.GetFundAlloc(l_bil_dtl_id, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetFundAllocSuccess, GetFundAllocFailure);
                    return false;
                }

                function GetFundAllocSuccess(FundAllocList) {
                    var masterTableView = $find("<%= rgFndAllocTrns.ClientID %>").get_masterTableView();
                    if (FundAllocList.length > 0) {
                        if (FundAllocList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(FundAllocList);
                            masterTableView.clearSelectedItems();
                            masterTableView.dataBind();
                            rgBillDetails_OnGridCreated($find("<%= rgFndAllocTrns.ClientID %>"), '');

                            if (masterTableView.get_selectedItems().length == 0)
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(FundAllocList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyFndAllocTrns();
                    }
                    rgBillDetails_OnGridCreated($find("<%= rgFndAllocTrns.ClientID %>"), '');
                    $find("<%= ralpViewFundAllocTrn.ClientID %>").hide("<%= tblViewFundAlloc.ClientID %>");
                    return false;
                }

                function GetFundAllocFailure(result) {
                    $find("<%= ralpViewFundAllocTrn.ClientID %>").hide("<%= tblViewFundAlloc.ClientID %>");
                    alert(result.get_message());
                    return false;
                }
               
                function imgrefrsh_OnClientClick(sender) {
                    $find("<%= ralpViewFundAllocTrn.ClientID%>").show("<%= tblViewFundAlloc.ClientID%>");
                    if (document.getElementById("<%= hfQryBilHdrID.ClientID %>").value == "")
                        BindEmptyFndAllocTrns();
                    else
                        BindFndAllocTrns();
                    return false;
                }

                function lbClearFilterFundAlloc_OnClientClick(sender) {
                    ClearFundAllocFilter();
                    return false;
                }

                function lbShowFilterFundAlloc_OnClientClick(sender) {
                    if (document.getElementById("<%= hfQryBilHdrID.ClientID %>").value == "") {
                        alert("Please select a Bill");
                        return false;
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgFndAllocTrns.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgFndAllocTrns.ClientID %>").get_element(), "lbClearFilterFundAlloc").style.display = "";
                    }
                    else {
                        $find("<%= rgFndAllocTrns.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgFndAllocTrns.ClientID %>").get_element(), "lbClearFilterFundAlloc").style.display = "none";
                        ClearFundAllocFilter();
                    }
                    rgBillDetails_OnGridCreated($find("<%= rgFndAllocTrns.ClientID %>"), '');
                    return false;
                }

                function ClearFundAllocFilter() {
                    $find("<%= ralpViewFundAllocTrn.ClientID%>").show("<%= tblViewFundAlloc.ClientID%>");
                    var rgFndAllocTrns = $find("<%= rgFndAllocTrns.ClientID %>");
                    var filterRow = $telerik.$(rgFndAllocTrns.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "PTY_NUM").value = "";
                    $telerik.findElement(filterRow[0], "GL_ACCOUNT").value = "";
                    $telerik.findElement(filterRow[0], "FND_TRN_AMT").value = "";
                    $telerik.findElement(filterRow[0], "PERCENTAGE").value = "";
                    rgFndAllocTrns.get_masterTableView().get_filterExpressions().clear();
                    BindFndAllocTrns();
                    return false;
                }

                function rgFndAllocTrns_OnKeyDown(sender, event) {
                    // F8 Shortcut
                    var masterTableView = $find("<%=rgFndAllocTrns.ClientID %>").get_masterTableView();
                    if (event.keyCode == 119) {
                        event.preventDefault();
                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                        document.activeElement.blur();
                        setTimeout(function () {
                            if ($find("<%= rgFndAllocTrns.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "")
                                alert("Please enter some filter criteria");

                            else {
                                $find("<%= ralpViewFundAllocTrn.ClientID %>").show("<%= tblViewFundAlloc.ClientID %>");
                                BindFndAllocTrns();
                            }
                        }, 50);
                    }
                }

                function lnkGetFundAlloc_OnClientClick(sender) {
                    if ($find("<%= rgFndAllocTrns.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                        alert("Please enter any one filter criteria.");
                    }
                    else {
                        $find("<%= ralpViewFundAllocTrn.ClientID %>").show("<%= tblViewFundAlloc.ClientID %>");
                        BindFndAllocTrns();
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
                //------------------------------------------------------- Fund Allocation Tab End-----------------------------------------------------------------------------//

            </script>
        </telerik:RadScriptBlock>
        <table id="tblViewFundAlloc" runat="server">
            <tr>
                <td style="width: 930px;">
                    <UC:ucBillHeadersView ID="ucBillHeadersView" runat="server" />
                    <asp:HiddenField ID="hfQryBilHdrID" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgBillDetails" runat="server" Width="640px" AutoGenerateColumns="False"
                        AllowSorting="true" GroupPanelPosition="Top" AllowFilteringByColumn="true" OnkeyDown="rgBillDetails_OnKeyDown(this,event);">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgBillDetails_OnGridCreated" OnCommand="rgBillDetails_OnCommand"
                                OnRowSelecting="rgBillDetails_OnRowSelecting" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView ClientDataKeyNames="bil_dtl_id, bil_hdr_id, PLN_NUM, FEE_CODE, NAME, FIRST_NAME, BIL_AMT"
                            TableLayout="Fixed" AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 250px" >
                                            <asp:Label ID="lblBillDetail" Text="Bill Detail" SkinID="NoBold" runat="server"></asp:Label>
                                        </td>
                                        <td>
                                             <asp:LinkButton ID="lnkGetBillDet" runat="server" Text="Get Record(F8)" OnClientClick="return lnkGetBillDet_OnClientClick(this);"
                                                AutoPostBack="false">
                                            </asp:LinkButton>
                                        </td>
                                        <td style="width: 70px" align="right">
                                            <asp:LinkButton ID="lbClearFilterBilDet" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lbClearFilterBilDet_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td style="width: 63px" align="right">
                                            <asp:LinkButton ID="lbShowBilDetFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                OnClientClick="return lbShowFilterBilDet_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td style="width: 20px" align="right">
                                            <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="PLN_NUM" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="Plan Num" UniqueName="PLN_NUM" FilterControlWidth="60px"
                                    CurrentFilterFunction="StartsWith" AllowFiltering="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="FEE_CODE" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="Fee Type" UniqueName="FEE_CODE" FilterControlWidth="60px"
                                    CurrentFilterFunction="StartsWith" AllowFiltering="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="NAME" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="Name" UniqueName="NAME" FilterControlWidth="100px"
                                    CurrentFilterFunction="StartsWith" AllowFiltering="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="140px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="FIRST_NAME" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="First Name" UniqueName="FIRST_NAME"
                                    FilterControlWidth="100px" CurrentFilterFunction="StartsWith" AllowFiltering="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="140px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="BIL_AMT" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="Bill Amt" UniqueName="BIL_AMT" DataFormatString="{0:N}"
                                    FilterControlWidth="80px" CurrentFilterFunction="EqualTo" AllowFiltering="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgFndAllocTrns" runat="server" Width="500px" AutoGenerateColumns="False"
                        AllowSorting="true" GroupPanelPosition="Top" OnkeyDown="rgFndAllocTrns_OnKeyDown(this,event);"
                        AllowFilteringByColumn="true" >
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgBillDetails_OnGridCreated" OnCommand="rgFndAllocTrns_OnCommand" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView TableLayout="Fixed" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                            ClientDataKeyNames="fnd_trn_id, PTY_NUM, GL_ACCOUNT, FND_TRN_AMT, PERCENTAGE">
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 200px">
                                            <asp:Label ID="lblFundAlloc" Text="Fund Allocation" SkinID="NoBold" runat="server"></asp:Label>
                                        </td>
                                        <td>
                                            <asp:LinkButton ID="lnkGetFundAlloc" runat="server" Text="Get Record(F8)" OnClientClick="return lnkGetFundAlloc_OnClientClick(this);"
                                                AutoPostBack="false">
                                            </asp:LinkButton>
                                        </td>
                                        <td style="width: 70px" align="right">
                                            <asp:LinkButton ID="lbClearFilterFundAlloc" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lbClearFilterFundAlloc_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td style="width: 63px" align="right">
                                            <asp:LinkButton ID="lbShowFilterFundAlloc" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                OnClientClick="return lbShowFilterFundAlloc_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td style="width: 20px" align="right">
                                            <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                CommandName="RebindGrid" OnClientClick="return imgrefrsh_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="PTY_NUM" FilterControlAltText="Filter PTY_NUM column"
                                    HeaderText="Party Num" UniqueName="PTY_NUM" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    AllowFiltering="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="GL_ACCOUNT" FilterControlAltText="Filter GL_ACCOUNT column"
                                    HeaderText="Gl Account" UniqueName="GL_ACCOUNT" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" AllowFiltering="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="FND_TRN_AMT" FilterControlAltText="Filter FND_TRN_AMT column"
                                    HeaderText="Amount" UniqueName="FND_TRN_AMT" AutoPostBackOnFilter="true" SortExpression="FND_TRN_AMT"
                                    DataType="System.Decimal" CurrentFilterFunction="EqualTo" AllowFiltering="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PERCENTAGE" FilterControlAltText="Filter PERCENTAGE column"
                                    FilterControlWidth="70px" HeaderText="Percentage" UniqueName="PERCENTAGE" SortExpression="PERCENTAGE"
                                    DataType="System.Decimal" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                    AllowFiltering="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </div>
    </form>

</body>
</html>
