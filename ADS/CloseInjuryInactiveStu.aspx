<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CloseInjuryInactiveStu.aspx.vb"
    Inherits="ADS_CloseInjuryInactiveStu" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCloseInjury" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCloseInjury" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCloseInjury" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbCloseInjury" runat="server">
            <script type="text/javascript" language="javascript">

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
                    var rgCloseInjuryInacStu = $find("<%= rgCloseInjuryInacStu.ClientID  %>");
                    rgCloseInjuryInacStu.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgCloseInjuryInacStu.get_element(), "lnkClearFilter").style.display = "none";
                    $telerik.findElement(rgCloseInjuryInacStu.get_element(), "lnkShowHideFilter").style.display = "none";
                    BindEmptyCloseInjury();
                }

                function rgCloseInjuryInacStu_OnGridCreated(sender, args) {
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
                    var providecideHt = browserWinHeight - 110;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (providecideHt > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else
                            scrollArea.style.height = providecideHt + "px";
                    }
                }

                // To assign empty grid
                function BindEmptyCloseInjury() {
                    var rgCloseInjuryInacStu = $find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView();
                    rgCloseInjuryInacStu.set_virtualItemCount(0);
                    rgCloseInjuryInacStu.set_dataSource(new Array());
                    rgCloseInjuryInacStu.dataBind();
                    rgCloseInjuryInacStu_OnGridCreated($find("<%= rgCloseInjuryInacStu.ClientID %>"), "");
                    return false;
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

                function BindrgCloseInjuryInacStu() {
                    var masterTableView = $find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        $find("<%= ralpCloseInjury.ClientID %>").show("<%= tblCloseInjGroup.ClientID %>");
                        PageMethods.GetOpenInjury(document.getElementById("<%= hfGroupId.ClientID %>").value, masterTableView.get_sortExpressions().toString(), masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(),
                        masterTableView.get_filterExpressions().toList(), GetOpenInjurySuccess, GetOpenInjuryFailure);
                    }
                    return false;
                }

                function GetOpenInjurySuccess(result) {
                    var rgCloseInjuryInacStu = $find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgCloseInjuryInacStu.set_virtualItemCount(result[0].CloseInjuryInacStuRowCount);
                            rgCloseInjuryInacStu.set_dataSource(result);
                            rgCloseInjuryInacStu.clearSelectedItems();
                            rgCloseInjuryInacStu.dataBind();
                        }
                        else {
                            $find("<%= ralpCloseInjury.ClientID%>").hide("<%= tblCloseInjGroup.ClientID %>");
                            alert(result[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyCloseInjury();
                    }
                    $telerik.findElement($find("<%=  rgCloseInjuryInacStu.ClientID %>").get_element(), "lnkShowHideFilter").style.display = "";
                    rgCloseInjuryInacStu_OnGridCreated($find("<%= rgCloseInjuryInacStu.ClientID %>"), '');
                    $find("<%= ralpCloseInjury.ClientID %>").hide("<%= tblCloseInjGroup.ClientID %>");
                    return false;
                }

                function GetOpenInjuryFailure(result) {
                    $find("<%= ralpCloseInjury.ClientID %>").hide("<%= tblCloseInjGroup.ClientID %>");
                    alert(result.get_message());
                }

                function rgCloseInjuryInacStu_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (($find("<%=rgCloseInjuryInacStu.ClientID%>").get_masterTableView().get_dataItems().length > 0) || (document.getElementById("<%= hfGroupId.ClientID %>").value != "")) {
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            $find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView().clearSelectedItems();
                            BindrgCloseInjuryInacStu();
                        }
                    }
                    else {
                        alert("Please select a Group");
                    }
                }

                function rbFind_OnClientClicked(sender, args) {
                    ucSearchGroup("g.school_flag = 'Y' ", "N");
                    return false;
                }

                function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                    document.getElementById("<%= hfGroupId.ClientID %>").value = GrpID;
                    $find("<%= ucGroupForGridgrp.ClientID %>_rcbGroup").set_text(GrpNum);
                    $find("<%= rtbGroupName.ClientID %>").set_value(grpname);
                    return false;
                }

                function rcbGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_value();
                        $find("<%= rtbGroupName.ClientID %>").set_value(sender.get_highlightedItem().get_attributes().getAttribute("name"));
                        return false;
                    }
                }

                function rcbGroup_ClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                        $find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView().clearSelectedItems();
                        return false;
                    }
                }

                function rbGetRecords_OnClientClicking(sender, args) {
                    BindrgCloseInjuryInacStu();
                    return false;
                }

                function tblCloseInjGroup_onkeydown(sender, event) {
                    if (event.keyCode == 119) {
                        BindrgCloseInjuryInacStu();
                        return false;
                    }
                }

                function lnkShowHideFilter_OnClientClick(sender) {
                    if (($find("<%=rgCloseInjuryInacStu.ClientID%>").get_masterTableView().get_dataItems().length > 0) || (document.getElementById("<%= hfGroupId.ClientID %>").value != "")) {
                        if (sender.innerHTML == "Show Filter") {
                            sender.innerHTML = "Hide Filter";
                            $find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView().showFilterItem();
                            $telerik.findElement($find("<%= rgCloseInjuryInacStu.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                        }
                        else {
                            sender.innerHTML = "Show Filter";
                            $find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView().hideFilterItem();
                            $telerik.findElement($find("<%= rgCloseInjuryInacStu.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                            clearFilter();
                        }
                    }

                    else if (($find("<%=rgCloseInjuryInacStu.ClientID%>").get_masterTableView().get_dataItems().length < 0) || (document.getElementById("<%= hfGroupId.ClientID %>").value == "")) {
                        if (sender.innerHTML == "Show Filter") {
                            sender.innerHTML = "Hide Filter";
                            $find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView().showFilterItem();
                            $telerik.findElement($find("<%= rgCloseInjuryInacStu.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                        }
                        else {
                            sender.innerHTML = "Show Filter";
                            $find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView().hideFilterItem();
                            $telerik.findElement($find("<%= rgCloseInjuryInacStu.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                            clearFilter();
                        }
                    }
                    else {
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }
                    return false;
                }

                function lnkClearFilter_OnClientClick(sender) {
                    if (($find("<%=rgCloseInjuryInacStu.ClientID%>").get_masterTableView().get_dataItems().length > 0) || (document.getElementById("<%= hfGroupId.ClientID %>").value != "")) {
                        clearFilter();

                    }
                    else if (($find("<%=rgCloseInjuryInacStu.ClientID%>").get_masterTableView().get_dataItems().length < 0) || (document.getElementById("<%= hfGroupId.ClientID %>").value == "")) {
                        clearFilter();
                    }
                    else {
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }
                    return false;
                }

                function imgRefresh_OnClientClick(sender) {
                    if ($find("<%=rgCloseInjuryInacStu.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                        BindrgCloseInjuryInacStu();
                    }
                    else if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select a Group");
                    }
                    else {
                        BindrgCloseInjuryInacStu();
                    }
                    return false;
                }

                function clearFilter() {
                    var rgCloseInjuryInacStu = $find("<%= rgCloseInjuryInacStu.ClientID %>");
                    var filterRow = $telerik.$(rgCloseInjuryInacStu.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "GrpNum").value = "";
                    $telerik.findElement(filterRow[0], "GrpName").value = "";
                    $telerik.findElement(filterRow[0], "InjCount").value = "";
                    rgCloseInjuryInacStu.get_masterTableView().get_filterExpressions().clear();
                    BindrgCloseInjuryInacStu();
                }

                function rbCloseInj_OnClientClicking(sender, args) {
                    if ($find("<%=  rgCloseInjuryInacStu.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select atleast one Group");
                        args.set_cancel(true);
                    }
                    else if (!confirm("This process is not reversible. Are you sure you want to continue?")) {
                        args.set_cancel(true);
                    }
                    else {
                        var SelItems = $find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView().get_selectedItems();
                        var GrpID = "";
                        var l_grpvalue = "";
                        for (var Item = 0; Item < SelItems.length; Item++) {
                            l_grpvalue = $find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("GrpID");
                            if (GrpID == "") {
                                GrpID = SelItems[0].getDataKeyValue("GrpID");
                            }
                            else {
                                GrpID += ",";
                                GrpID += l_grpvalue;
                            }
                        }
                        PageMethods.GetCloseInj(GrpID, GetCloseInjSuccess, GetCloseInjFailure);
                        args.set_cancel(true);
                    }

                }

                function GetCloseInjSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        BindrgCloseInjuryInacStu();
                    }
                    else {
                        alert(result.split("|")[0]);
                    }
                    $find("<%= ralpCloseInjury.ClientID%>").hide("<%= tblInjuryDetails.ClientID %>");
                }

                function GetCloseInjFailure(result) {
                    $find("<%= ralpCloseInjury.ClientID%>").hide("<%= tblInjuryDetails.ClientID %>");
                    alert(result.get_message());
                }

                function lnkExportExcel_OnClientClick(sender, args) {
                    $find("<%= ralpCloseInjury.ClientID %>").show("<%= tblCloseInjGroup.ClientID %>");
                    PageMethods.ExportInjuryCount(document.getElementById("<%= hfGroupId.ClientID %>").value, ExportSuccess, ExportFailure);
                }

                function ExportSuccess(result) {
                    $find("<%= ralpCloseInjury.ClientID %>").hide("<%= tblCloseInjGroup.ClientID %>");
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfFileName.ClientID %>").value = result.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        $find("<%= ralpCloseInjury.ClientID %>").hide("<%= tblCloseInjGroup.ClientID %>");
                        alert(result.split("|")[0]);
                    }
                }

                function ExportFailure(result) {
                    $find("<%= ralpCloseInjury.ClientID %>").hide("<%= tblCloseInjGroup.ClientID %>");
                    alert(result.get_message());

                }

                //     Rad Window Scripts    // 
                function lnkInjCount_OnClientClick(sender) {
                    $find("<%= ralpCloseInjury.ClientID %>").show("<%= tblCloseInjGroup.ClientID %>");
                    $find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
                    BindrgInjuryDetails();
                    $find("<%= ralpCloseInjury.ClientID %>").hide("<%= tblCloseInjGroup.ClientID %>");
                    return false;
                }

                function rgCloseInjuryInacStu_OnRowDataBound(sender, args) {
                    var lnkInjCount = args.get_item().findElement("lnkInjCount");
                    lnkInjCount.setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                    if (args.get_dataItem()["InjCount"] != null)
                        lnkInjCount.innerHTML = args.get_dataItem()["InjCount"];
                    else
                        lnkInjCount.innerHTML = "";
                }

                function rgInjuryDetails_OnGridCreated(sender, args) {
                    var browserWinHeight = window.innerHeight;
                    var scrollArea = $find("<%= rgInjuryDetails.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.5;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgInjuryDetails.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }
                    }
                    var rwInjuryDetails = $find("<%= rwInjuryDetails.ClientID%>");
                    if (rwInjuryDetails != null) {
                        $find("rwInjuryDetails").set_height(document.getElementById("<%= tblInjuryDetails.ClientID %>").clientHeight + 45 + "px");
                    }
                }

                function rgInjuryDetails_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort") {
                        $find("<%= rgInjuryDetails.ClientID %>").get_masterTableView().clearSelectedItems();
                        BindrgInjuryDetails();
                    }
                }

                function rwInjuryDetails_OnClientShow(sender, args) {
                    rgInjuryDetails_OnGridCreated($find("<%= rgInjuryDetails.ClientID %>"), '');
                }

                function BindEmptyrgInjuryDetails() {
                    var rgInjuryDetails = $find("<%= rgInjuryDetails.ClientID %>").get_masterTableView();
                    rgInjuryDetails.set_virtualItemCount(0);
                    rgInjuryDetails.set_dataSource(new Array());
                    rgInjuryDetails.dataBind();
                    rgInjuryDetails_OnGridCreated($find("<%= rgInjuryDetails.ClientID%>"), "");
                    return false;
                }

                function BindrgInjuryDetails() {
                    var masterTableView = $find("<%= rgInjuryDetails.ClientID %>").get_masterTableView();
                    if (masterTableView != null && ($find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView().get_selectedItems().length > 0)) {
                        $find("<%= ralpCloseInjury.ClientID%>").show("<%= tblInjuryDetails.ClientID %>");
                        PageMethods.GetInjuryDetails($find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpID"), masterTableView.get_sortExpressions().toString(), GetInjuryDetailsSuccess, GetInjuryDetailsFailure);
                    }
                    else {
                        alert("Please select a Group");
                    }
                    return false;
                }

                function GetInjuryDetailsSuccess(result) {
                    var rgInjuryDetails = $find("<%= rgInjuryDetails.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgInjuryDetails.set_virtualItemCount(result[0].InjuryDetailsRowCount);
                            rgInjuryDetails.set_dataSource(result);
                            rgInjuryDetails.clearSelectedItems();
                            rgInjuryDetails.dataBind();
                            $find("<%= ralpCloseInjury.ClientID%>").hide("<%= tblInjuryDetails.ClientID %>");
                        }
                        else {
                            alert(result[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyrgInjuryDetails();
                    }
                    $find("<%= ralpCloseInjury.ClientID %>").hide("<%= tblInjuryDetails.ClientID %>");
                    rgInjuryDetails_OnGridCreated($find("<%= rgInjuryDetails.ClientID%>"), '');
                    $find("<%= rwInjuryDetails.ClientID %>").show();
                    var title = "Injury Details - " + $find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpName") + " - Total Count: " + $find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("InjCount");
                    $find("<%= rwInjuryDetails.ClientID %>").set_title(title);
                }

                function GetInjuryDetailsFailure(GetInjuryDetails) {
                    $find("<%= ralpCloseInjury.ClientID%>").hide("<%= tblInjuryDetails.ClientID %>");
                    alert(GetInjuryDetails.get_message());
                }

                function imgExcel_OnClientClick(sender, args) {
                    $find("<%= ralpCloseInjury.ClientID %>").show("<%= tblInjuryDetails.ClientID %>");
                    PageMethods.ExportWindow($find("<%= rgCloseInjuryInacStu.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpID"), ExportWindowSuccess, ExportWindowFailure);
                }

                function ExportWindowSuccess(result) {
                    $find("<%= ralpCloseInjury.ClientID %>").hide("<%= tblInjuryDetails.ClientID %>");
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfFileName.ClientID %>").value = result.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        $find("<%= ralpCloseInjury.ClientID %>").hide("<%= tblInjuryDetails.ClientID %>");
                        alert(result.split("|")[0]);
                    }
                }

                function ExportWindowFailure(result) {
                    $find("<%= ralpCloseInjury.ClientID %>").hide("<%= tblInjuryDetails.ClientID %>");
                    alert(result.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCloseInjGroup" runat="server" width="100%" onkeydown="return tblCloseInjGroup_onkeydown(this,event);">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="padding-left: 10px">
                                <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Groups" OnClientClick="return rbFind_OnClientClicked(this);"
                                    TabIndex="1" />
                                <UC:ucSearchGroup ID="ucSearchGroup" runat="server"></UC:ucSearchGroup>
                            </td>
                            <td style="padding-left: 12px">
                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num" />
                            </td>
                            <td style="padding-left: 12px;">
                                <UC:ucGroupForGrid ID="ucGroupForGridgrp" runat="server" />
                            </td>
                            <td style="padding-left: 12px">
                                <asp:Label ID="lblName" runat="server" Text="Name" />
                            </td>
                            <td style="padding: 5px">
                                <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="320px" TabIndex="2">
                                </telerik:RadTextBox>
                            </td>
                            <td style="padding: 5px;">
                                <telerik:RadButton ID="rbGetRecords" runat="server" Text="Get Open Injury(F8)" ToolTip="Get Open Injuries"
                                    OnClientClicking="rbGetRecords_OnClientClicking" AutoPostBack="false" TabIndex="3">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblCloseInjList" runat="server" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgCloseInjuryInacStu" runat="server" AutoGenerateColumns="false"
                                    AllowMultiRowSelection="true" AllowSorting="true" Width="80%" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-Font-Bold="true" AllowFilteringByColumn="true" GroupPanelPosition="Top"
                                    ResolvedRenderMode="Classic" PagerStyle-AlwaysVisible="true" PageSize="50">
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgCloseInjuryInacStu_OnGridCreated" OnCommand="rgCloseInjuryInacStu_OnCommand"
                                            OnRowDataBound="rgCloseInjuryInacStu_OnRowDataBound" />
                                        <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <ExportSettings OpenInNewWindow="true" ExportOnlyData="true">
                                    </ExportSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                        ClientDataKeyNames="GrpID,GrpNum, GrpName, InjCount" AllowPaging="true">
                                        <NoRecordsTemplate>
                                            No records to display
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table id="tblCloseInjInacStu" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblCloseInj" runat="server" Text="Open Injuries for Inactive Students"></asp:Label>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkClearFilter_OnClientClick(this);" TabIndex="4">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkShowHideFilter_OnClientClick(this);" TabIndex="5"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);"
                                                            TabIndex="6" />
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                            CommandName="ExportToExcelCommandName" ToolTip="Export To Excel" OnClientClick="return lnkExportExcel_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn Text="Sel?" UniqueName="SelectColumn">
                                                <ItemStyle Width="10%" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <HeaderStyle Width="10%" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="GrpNum" FilterControlAltText="Filter GrpNum column"
                                                HeaderText="School#" SortExpression="GrpNum" FilterControlWidth="80%" UniqueName="GrpNum"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Font-Bold="true"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="GrpName" FilterControlAltText="Filter GrpName column"
                                                HeaderText="School Name" SortExpression="GrpName" FilterControlWidth="90%" UniqueName="GrpName"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60%" Font-Bold="true"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="InjCount" HeaderText="Injury Count" FilterControlAltText="Filter InjCount column"
                                                FilterControlWidth="80%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                UniqueName="InjCount" AllowFiltering="true" SortExpression="InjCount">
                                                <ItemTemplate>
                                                    <asp:LinkButton ID="lnkInjCount" runat="server" ForeColor="Blue" CommandName="InjCount"
                                                        OnClientClick="return lnkInjCount_OnClientClick(this);">
                                                    </asp:LinkButton></ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" Font-Bold="true"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="InjCount" HeaderText="Injury Count" UniqueName="InjCountLbl">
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
                <td>
                    <telerik:RadButton ID="rbCloseInj" runat="server" Text="Close Injuries" OnClientClicking="rbCloseInj_OnClientClicking"
                        ToolTip="Close Injuries" TabIndex="7" AutoPostBack="false">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfGroupId" runat="server" />
                    <asp:HiddenField ID="hfFileName" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwInjuryDetails" runat="server" MaxHeight="650px" VisibleOnPageLoad="false"
                        Behaviors="Close, Move" Modal="true" Width="700px" VisibleStatusbar="false" DestroyOnClose="true"
                        OnClientShow="rwInjuryDetails_OnClientShow" KeepInScreenBounds="true">
                        <ContentTemplate>
                            <table id="tblInjuryDetails" runat="server" width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgInjuryDetails" runat="server" AutoGenerateColumns="false"
                                            AllowSorting="true" HeaderStyle-HorizontalAlign="Center" Width="100%" GroupPanelPosition="Top"
                                            GridLines="None" HeaderStyle-Font-Bold="true">
                                            <ClientSettings>
                                                <Scrolling AllowScroll="true" SaveScrollPosition="true" UseStaticHeaders="true" />
                                                <Selecting AllowRowSelect="true" />
                                                <ClientEvents OnGridCreated="rgInjuryDetails_OnGridCreated" OnCommand="rgInjuryDetails_OnCommand" />
                                            </ClientSettings>
                                            <GroupingSettings CaseSensitive="false" />
                                            <MasterTableView AutoGenerateColumns="false" AllowSorting="true" AllowMultiColumnSorting="true"
                                                ClientDataKeyNames="StuID,StudentID,StuName,TermDate,InjCount" CommandItemDisplay="Top">
                                                <CommandItemTemplate>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                            CommandName="ExportToExcelWindow" ToolTip="Export To Excel" OnClientClick="return imgExcel_OnClientClick(this);" />
                                                    </td>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="StudentID" FilterControlAltText="Filter StudentID column"
                                                        HeaderText="Student ID" SortExpression="StudentID" FilterControlWidth="80%" UniqueName="StudentID"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Font-Bold="true"
                                                            Wrap="true" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="StuName" FilterControlAltText="Filter StuName column"
                                                        HeaderText="Student Name" SortExpression="StuName" FilterControlWidth="80%" UniqueName="StuName"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Font-Bold="true"
                                                            Wrap="true" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="TermDate" FilterControlAltText="Filter TermDate column"
                                                        HeaderText="Termination Date" SortExpression="TermDate" FilterControlWidth="80%"
                                                        UniqueName="TermDate" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Font-Bold="true"
                                                            Wrap="true" />
                                                        <ItemStyle HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="InjCount" FilterControlAltText="Filter InjCount column"
                                                        FilterControlWidth="80%" HeaderText="Injury Count" SortExpression="InjCount"
                                                        UniqueName="InjCount" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Font-Bold="true"
                                                            Wrap="true" />
                                                        <ItemStyle HorizontalAlign="Center" />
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
        </table>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none" />
    </div>
    </form>
</body>
</html>
