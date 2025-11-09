<%@ Page Language="VB" AutoEventWireup="false" CodeFile="MergeGroupsAndPlansNew.aspx.vb"
    Inherits="Commission_MergeGroupsAndPlansNew" %>

<%@ Register Src="~/Tools/ucSearchCommGroups.ascx" TagName="ucSearchCommGroups" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucCommGroupForGrid.ascx" TagName="ucCommGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmMerge" runat="server">
    <div id="divMerge" runat="server">
        <telerik:RadScriptManager ID="rsmMergeGroupsAndPlansNew" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpMergeGroupsAndPlansNew" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbMergeGroupsAndPlansNew" runat="server">
            <script type="text/javascript">
                var browserWinHeight;
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                var MergeFromGroupID = "";

                function pageLoad() {
                    BindEmptyMergeThisPlan();
                    BindEmptyFundAllocationFrom();
                    BindEmptyMergeTo();
                    BindEmptyFundAllocationTo();

                    var rgMergeThisPlan = $find("<%= rgMergeThisPlan.ClientID %>");
                    rgMergeThisPlan.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgMergeThisPlan.get_element(), "lnkClearFilter").style.display = "none";

                    var rgFundAllocationFrom = $find("<%= rgFundAllocationFrom.ClientID %>");
                    rgFundAllocationFrom.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgFundAllocationFrom.get_element(), "lnkClearFilter").style.display = "none";

                    var rgMergeTo = $find("<%= rgMergeTo.ClientID %>");
                    rgMergeTo.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgMergeTo.get_element(), "lnkClearFilter").style.display = "none";

                    var rgFundAllocationTo = $find("<%= rgFundAllocationTo.ClientID %>");
                    rgFundAllocationTo.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgFundAllocationTo.get_element(), "lnkClearFilter").style.display = "none";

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

                    var tabStrip = $find("<%= rtsMergeGroupsAndPlansNew.ClientID %>");
                    if (tabStrip != null) {
                        if (tabStrip.get_selectedTab().get_text() == "Merge Plans") {
                            rgMergeThisPlan_OnGridCreated($find("<%= rgMergeThisPlan.ClientID %>"), '');
                            rgFundAllocationFrom_OnGridCreated();
                            rgMergeTo_OnGridCreated();
                            rgFundAllocationTo_OnGridCreated();
                        }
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

                function rcbCommGroups_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById("<%=hfCommGroupID.ClientID %>").value = sender.get_value();
                    }
                    BindrgMergeThisPlan();
                    BindrgMergeTo();
                }

                function rcbCommGroups_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%=hfCommGroupID.ClientID %>").value = "";
                    }
                }

                function rcbCommGroups_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        document.getElementById("<%=hfCommGroupID.ClientID %>").value = "";
                        BindEmptyMergeThisPlan();
                        BindEmptyMergeTo();
                        return false;
                    }
                }

                // To Bind rgMergeThisPlan grid
                function BindrgMergeThisPlan() {
                    $find("<%= ralpMergeGroupsAndPlansNew.ClientID %>").show("<%= tblMergeGroupsAndPlansNew.ClientID %>");
                    var masterTableView = $find("<%=rgMergeThisPlan.ClientID %>").get_masterTableView();
                    PageMethods.GetMergeThisPlan(document.getElementById("<%= hfCommGroupID.ClientID %>").value, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetMergeThisPlanSuccess, GetMergeThisPlanFailure);
                    return false;
                }

                function GetMergeThisPlanSuccess(Result) {
                    var masterTableView = $find("<%= rgMergeThisPlan.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(Result);
                            masterTableView.clearSelectedItems();
                            masterTableView.dataBind();
                            rgMergeThisPlan_OnGridCreated($find("<%= rgMergeThisPlan.ClientID %>"), '');
                            if (masterTableView.get_selectedItems().length == 0)
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyMergeThisPlan();
                    }
                    rgMergeThisPlan_OnGridCreated($find("<%= rgMergeThisPlan.ClientID %>"), '');
                    $find("<%= ralpMergeGroupsAndPlansNew.ClientID %>").hide("<%= tblMergeGroupsAndPlansNew.ClientID %>");
                    return false;
                }

                function GetMergeThisPlanFailure(result) {
                    $find("<%= ralpMergeGroupsAndPlansNew.ClientID %>").hide("<%= tblMergeGroupsAndPlansNew.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                // To MergeThisPlan
                function rgMergeThisPlan_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if (args.get_commandName() == "Sort") {
                        BindrgMergeThisPlan();
                    } return false;
                }

                function rgMergeThisPlan_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgMergeThisPlan.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.09;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgMergeThisPlan.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgMergeThisPlan.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgMergeThisPlan.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgMergeThisPlan.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgMergeThisPlan.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        if ($find("<%= rgMergeThisPlan.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgMergeThisPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }


                function BindEmptyMergeThisPlan() {
                    var masterTableView = $find("<%= rgMergeThisPlan.ClientID %>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgMergeThisPlan_OnGridCreated($find("<%= rgMergeThisPlan.ClientID %>"), '');
                    BindEmptyFundAllocationFrom();
                    return false;
                }

                // To refresh MergeThisPlanFrom
                function ImgRefreshMergeThisPlanFrom_OnClientClick(sender) {
                    if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                        alert("Please select a group");
                        return false;
                    }
                    else {
                        BindrgMergeThisPlan();
                    }
                    return false;
                }

                //To refresh FundAllocationFrom 
                function ImgRefreshFundAllocationFrom_OnClientClick(sender) {
                    if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if ($find("<%= rgMergeThisPlan.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        BindrgFundAllocationFrom();
                    }
                    else {
                        BindEmptyFundAllocationFrom();
                    }
                    return false;
                }

                // OnRowSelected-rgMergeThisPlan
                function rgMergeThisPlan_OnRowSelected(sender, args) {
                    BindrgFundAllocationFrom();
                    return false;

                }

                //To Bind rgFundAllocationFrom Grid
                function BindrgFundAllocationFrom() {
                    $find("<%= ralpMergeGroupsAndPlansNew.ClientID %>").show("<%= tblMergeGroupsAndPlansNew.ClientID %>");
                    var masterTableView = $find("<%=rgFundAllocationFrom.ClientID %>").get_masterTableView();
                    PageMethods.GetFundAllocationFrom($find("<%= rgMergeThisPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("comm_pln_id"), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetFundAllocationFromSuccess, GetFundAllocationFromFailure);
                    return false;
                }

                function GetFundAllocationFromSuccess(Result) {
                    var masterTableView = $find("<%= rgFundAllocationFrom.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(Result);
                            masterTableView.clearSelectedItems();
                            masterTableView.dataBind();
                            rgFundAllocationFrom_OnGridCreated($find("<%= rgFundAllocationFrom.ClientID %>"), '');
                            if (masterTableView.get_selectedItems().length == 0)
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyFundAllocationFrom();
                    }
                    rgFundAllocationFrom_OnGridCreated($find("<%= rgFundAllocationFrom.ClientID %>"), '');
                    $find("<%= ralpMergeGroupsAndPlansNew.ClientID %>").hide("<%= tblMergeGroupsAndPlansNew.ClientID %>");
                    return false;
                }
                function GetFundAllocationFromFailure(result) {
                    $find("<%= ralpMergeGroupsAndPlansNew.ClientID %>").hide("<%= tblMergeGroupsAndPlansNew.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                //To FundAllocationFrom
                function rgFundAllocationFrom_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if (args.get_commandName() == "Sort") {
                        BindrgFundAllocationFrom();
                    } return false;
                }

                function rgFundAllocationFrom_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgFundAllocationFrom.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.132;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgFundAllocationFrom.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgFundAllocationFrom.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgFundAllocationFrom.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgFundAllocationFrom.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgFundAllocationFrom.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function BindEmptyFundAllocationFrom() {
                    var masterTableView = $find("<%= rgFundAllocationFrom.ClientID %>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgFundAllocationFrom_OnGridCreated($find("<%= rgFundAllocationFrom.ClientID %>"), '');
                    return false;
                }

                //To Bind rgMergeTo Grid
                function BindrgMergeTo() {
                    $find("<%= ralpMergeGroupsAndPlansNew.ClientID %>").show("<%= tblMergeGroupsAndPlansNew.ClientID %>");
                    var masterTableView = $find("<%=rgMergeTo.ClientID %>").get_masterTableView();
                    PageMethods.GetMergeThisPlan(document.getElementById("<%= hfCommGroupID.ClientID %>").value, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetMergeToSuccess, GetMergeToFailure);
                    return false;
                }

                function GetMergeToSuccess(Result) {
                    var masterTableView = $find("<%= rgMergeTo.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(Result);
                            masterTableView.clearSelectedItems();
                            masterTableView.dataBind();
                            rgMergeTo_OnGridCreated($find("<%= rgMergeTo.ClientID %>"), '');
                            if (masterTableView.get_selectedItems().length == 0)
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyMergeTo();
                    }
                    rgMergeTo_OnGridCreated($find("<%= rgMergeTo.ClientID %>"), '');
                    $find("<%= ralpMergeGroupsAndPlansNew.ClientID %>").hide("<%= tblMergeGroupsAndPlansNew.ClientID %>");
                    return false;
                }

                function GetMergeToFailure(result) {
                    $find("<%= ralpMergeGroupsAndPlansNew.ClientID %>").hide("<%= tblMergeGroupsAndPlansNew.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                // To MergeTO
                function rgMergeTo_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if (args.get_commandName() == "Sort") {
                        BindrgMergeTo();
                    } return false;
                }

                function rgMergeTo_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgMergeTo.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.09;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgMergeTo.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgMergeTo.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgMergeTo.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgMergeTo.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgMergeTo.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        if ($find("<%= rgMergeTo.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgMergeTo.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function BindEmptyMergeTo() {
                    var masterTableView = $find("<%= rgMergeTo.ClientID %>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgMergeTo_OnGridCreated($find("<%= rgMergeTo.ClientID %>"), '');
                    BindEmptyFundAllocationTo();
                    return false;
                }

                //to refresh MergeThisPlanTo 
                function ImgRefreshMergeThisPlanTo_OnClientClick(sender) {
                    if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                        alert("Please select a group");
                        return false;
                    }
                    else {
                        BindrgMergeTo();
                    }
                    return false;
                }


                // OnRowSelected-rgMergeTo
                function rgMergeTo_OnRowSelected(sender, args) {
                    BindrgFundAllocationTo();
                    return false;

                }

                //To Bind rgFundAllocationTo Grid

                function BindrgFundAllocationTo() {
                    $find("<%= ralpMergeGroupsAndPlansNew.ClientID %>").show("<%= tblMergeGroupsAndPlansNew.ClientID %>");
                    var masterTableView = $find("<%=rgFundAllocationTo.ClientID %>").get_masterTableView()
                    masterTableView.clearSelectedItems();
                    PageMethods.GetFundAllocationFrom($find("<%= rgMergeTo.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("comm_pln_id"), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetFundAllocationToSuccess, GetFundAllocationToFailure);
                    return false;
                }

                function GetFundAllocationToSuccess(Result) {
                    var masterTableView = $find("<%= rgFundAllocationTo.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(Result);
                            masterTableView.clearSelectedItems();
                            masterTableView.dataBind();
                            rgFundAllocationTo_OnGridCreated($find("<%= rgFundAllocationTo.ClientID %>"), '');
                            if (masterTableView.get_selectedItems().length == 0)
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyFundAllocationTo();
                    }
                    rgFundAllocationTo_OnGridCreated($find("<%= rgFundAllocationTo.ClientID %>"), '');
                    $find("<%= ralpMergeGroupsAndPlansNew.ClientID %>").hide("<%= tblMergeGroupsAndPlansNew.ClientID %>");
                    return false;
                }
                function GetFundAllocationToFailure(Result) {
                    $find("<%= ralpMergeGroupsAndPlansNew.ClientID %>").hide("<%= tblMergeGroupsAndPlansNew.ClientID %>");
                    alert(Result.get_message());
                    return false;
                }

                // To FundAllocationTo
                function rgFundAllocationTo_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if (args.get_commandName() == "Sort") {
                        BindrgFundAllocationTo();
                    }
                    return false;
                }

                function rgFundAllocationTo_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgFundAllocationTo.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.132;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgFundAllocationTo.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgFundAllocationTo.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgFundAllocationTo.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgFundAllocationTo.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgFundAllocationTo.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function BindEmptyFundAllocationTo() {
                    var masterTableView = $find("<%= rgFundAllocationTo.ClientID %>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgFundAllocationTo_OnGridCreated($find("<%= rgFundAllocationTo.ClientID %>"), '');
                    return false;
                }

                //to refresh FundAllocationTo 
                function ImgRefreshFundAllocationTo_OnClientClick(sender) {
                    if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                        alert("Please select a group");
                        return false;
                    } if ($find("<%= rgMergeTo.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        BindrgFundAllocationTo();
                    }
                    else {
                        BindEmptyFundAllocationTo();
                    }
                    return false;
                }

                // clear filter for MergeThisPlan
                function MergeThisPlanFrom_clearFilter() {
                    var rgMergeThisPlan = $find("<%= rgMergeThisPlan.ClientID %>");
                    var filterRow = $telerik.$(rgMergeThisPlan.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "Policy").value = ""
                    $telerik.findElement(filterRow[0], "comm_pln_id").value = ""
                    $telerik.findElement(filterRow[0], "Type").value = ""
                    $telerik.findElement(filterRow[0], "Name").value = ""
                    $telerik.findElement(filterRow[0], "Agent").value = ""
                    $telerik.findElement(filterRow[0], "EFFECTIVE_DATE").value = ""
                    $telerik.findControl(filterRow[0], "EFFECTIVE_DATE").clear();
                    $telerik.findElement(filterRow[0], "CreatedBy").value = ""
                    rgMergeThisPlan.get_masterTableView().get_filterExpressions().clear();
                    BindrgMergeThisPlan();
                    return false;
                }

                // OnClientClick - Show Filter for MergeThisPlan
                function MergeThisPlanFrom_lnkShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgMergeThisPlan.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgMergeThisPlan.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgMergeThisPlan.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgMergeThisPlan.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                        MergeThisPlanFrom_clearFilter();
                    }
                    rgMergeThisPlan_OnGridCreated($find("<%= rgMergeThisPlan.ClientID%>"), '');
                    return false;
                }

                function MergeThisPlanFrom_lnkClearFilter_OnClientClick(Sender) {
                    MergeThisPlanFrom_clearFilter();
                    return false;
                }

                // clear filter for FundAllocationFrom
                function FundAllocationFrom_clearFilter() {
                    var rgFundAllocationFrom = $find("<%= rgFundAllocationFrom.ClientID %>");
                    var filterRow = $telerik.$(rgFundAllocationFrom.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "agent_rep_recd_percent").value = ""
                    $telerik.findElement(filterRow[0], "agent_rep_comm_percent").value = ""
                    $telerik.findElement(filterRow[0], "pty_num").value = ""
                    $telerik.findElement(filterRow[0], "comm_gl_number").value = ""
                    $telerik.findElement(filterRow[0], "percentage").value = ""
                    $telerik.findElement(filterRow[0], "effective_date").value = ""
                    $telerik.findControl(filterRow[0], "effective_date").clear();
                    $telerik.findElement(filterRow[0], "termination_date").value = ""
                    rgFundAllocationFrom.get_masterTableView().get_filterExpressions().clear();
                    if ($find("<%= rgMergeThisPlan.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        BindrgFundAllocationFrom();
                    }
                    else
                        BindEmptyFundAllocationFrom();
                    return false;
                }

                // OnClientClick - Show Filter for FundAllocationFrom
                function FundAllocationFrom_lnkShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgFundAllocationFrom.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgFundAllocationFrom.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                        rgFundAllocationFrom_OnGridCreated($find("<%= rgFundAllocationFrom.ClientID%>"), '');

                    }
                    else {
                        $find("<%= rgFundAllocationFrom.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgFundAllocationFrom.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                        FundAllocationFrom_clearFilter();
                    }
                    return false;
                }

                function FundAllocationFrom_lnkClearFilter_OnClientClick(Sender) {
                    FundAllocationFrom_clearFilter();
                    return false;
                }

                // clear filter for MergeTo
                function MergeTo_clearFilter() {
                    var rgMergeTo = $find("<%= rgMergeTo.ClientID %>");
                    var filterRow = $telerik.$(rgMergeTo.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "Policy").value = ""
                    $telerik.findElement(filterRow[0], "comm_pln_id").value = ""
                    $telerik.findElement(filterRow[0], "Type").value = ""
                    $telerik.findElement(filterRow[0], "Name").value = ""
                    $telerik.findElement(filterRow[0], "Agent").value = ""
                    $telerik.findElement(filterRow[0], "EFFECTIVE_DATE").value = ""
                    $telerik.findControl(filterRow[0], "EFFECTIVE_DATE").clear();
                    $telerik.findElement(filterRow[0], "CreatedBy").value = ""
                    rgMergeTo.get_masterTableView().get_filterExpressions().clear();
                    BindrgMergeTo();
                    return false;
                }

                // OnClientClick - Show Filter for MergeTo
                function MergeTo_lnkShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgMergeTo.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgMergeTo.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                        rgMergeTo_OnGridCreated($find("<%= rgMergeTo.ClientID%>"), '');
                    }
                    else {
                        $find("<%= rgMergeTo.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgMergeTo.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                        MergeTo_clearFilter();
                    }
                    return false;
                }

                function MergeTo_lnkClearFilter_OnClientClick(Sender) {
                    MergeTo_clearFilter();
                    return false;
                }

                // clear filter for FundAllocationTo
                function FundAllocationTo_clearFilter() {
                    var rgFundAllocationTo = $find("<%= rgFundAllocationTo.ClientID %>");
                    var filterRow = $telerik.$(rgFundAllocationTo.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "agent_rep_recd_percent").value = ""
                    $telerik.findElement(filterRow[0], "agent_rep_comm_percent").value = ""
                    $telerik.findElement(filterRow[0], "pty_num").value = ""
                    $telerik.findElement(filterRow[0], "comm_gl_number").value = ""
                    $telerik.findElement(filterRow[0], "percentage").value = ""
                    $telerik.findElement(filterRow[0], "effective_date").value = ""
                    $telerik.findControl(filterRow[0], "effective_date").clear();
                    $telerik.findElement(filterRow[0], "termination_date").value = ""
                    rgFundAllocationTo.get_masterTableView().get_filterExpressions().clear();
                    if ($find("<%= rgMergeThisPlan.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        BindrgFundAllocationTo();
                    }
                    else
                        BindEmptyFundAllocationTo();
                    return false;
                }

                // OnClientClick - Show Filter for FundAllocationTo
                function FundAllocationTo_lnkShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgFundAllocationTo.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgFundAllocationTo.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                        rgFundAllocationTo_OnGridCreated($find("<%= rgFundAllocationTo.ClientID%>"), '');

                    }
                    else {
                        $find("<%= rgFundAllocationTo.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgFundAllocationTo.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                        FundAllocationTo_clearFilter();
                    }
                    return false;
                }

                function FundAllocationTo_lnkClearFilter_OnClientClick(Sender) {
                    FundAllocationTo_clearFilter();
                    return false;
                }

                // To find Group using imagefind 
                function imgFind_OnClientClicked(sender, args) {
                    ucSearchCommGroup();
                    return false;
                }

                function ucSearchCommGroupResult(CommGrpID, Name, ReceivableType, GrpID) {
                    document.getElementById("<%= hfCommGroupID.ClientID %>").value = CommGrpID;
                    $find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").set_text(Name);
                    $find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").commitChanges();
                    BindrgMergeThisPlan();
                    BindrgMergeTo();
                    return false;
                }

                // OnClientClicking-To MergePlans
                function rbMergePlans_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                        alert("Please select a Group");
                        return false;
                    }
                    if (($find("<%= rgMergeThisPlan.ClientID %>").get_selectedItems().length == 0) && ($find("<%= rgMergeTo.ClientID %>").get_selectedItems().length == 0)) {
                        alert("Please select Plans");
                        return false;
                    }
                    var mergeFromPlanID = $find("<%=rgMergeThisPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("comm_pln_id");
                    var mergeToPlanID = $find("<%=rgMergeTo.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("comm_pln_id");
                    var MergefromPlanTypeId = $find("<%=rgMergeThisPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("comm_pln_typ_id");
                    var MergeToPlanTypeID = $find("<%=rgMergeTo.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("comm_pln_typ_id");

                    if (mergeToPlanID == mergeFromPlanID) {
                        alert("Please select different plans");
                        return false;
                    }
                    else if (MergefromPlanTypeId != MergeToPlanTypeID) {
                        alert("WARNING!!! The plan types do not match");
                        return false;
                    }

                    if (!confirm("This operation can not be reversed.  Are you sure you want to continue?")) {
                        return false;
                    }
                    else {
                        PageMethods.MergeThisPlan(mergeFromPlanID, mergeToPlanID, MergeThisPlanSuccess, MergeThisPlanFailure);
                        return false;
                    }
                }

                function MergeThisPlanSuccess(Result) {
                    alert(Result);
                    BindrgMergeThisPlan();
                    BindrgMergeTo();
                    return false;
                }

                function MergeThisPlanFailure(Result) {
                    $find("<%= ralpMergeGroupsAndPlansNew.ClientID %>").hide("<%= tblMergeGroupsAndPlansNew.ClientID %>");
                    alert(Result.get_message());
                    return false;
                }

                // OnClientClicking-To MergeGroups
                function rbMergeGroup_OnClientClicking(sender, args) {
                    var MergeFromGroupID = $find("<%= ucCommGroupForGridMergeFrom.ClientID %>" + "_rcbCommGroups").get_value();
                    var MergeToGroupID = $find("<%= ucCommGroupForGridMergeTo.ClientID %>" + "_rcbCommGroups").get_value();
                    if (MergeFromGroupID == "") {
                        alert("Please select From Group");
                        return false;
                    }

                    if (MergeToGroupID == "") {
                        alert("Please select To Group");
                        return false;
                    }

                    if (MergeFromGroupID == MergeToGroupID) {
                        alert("Please select different groups");
                        return false;
                    }
                    else {
                        if (!confirm("This can not be reversed.  Are you sure you want to continue?")) {
                            return false;
                        }
                        else {
                            PageMethods.MergeThisGroup(MergeFromGroupID, MergeToGroupID, MergeThisGroupSuccess, MergeThisGroupFailure);
                            return false;
                        }
                    }
                }

                function MergeThisGroupSuccess(Result) {
                    alert(Result);
                    $find("<%= ucCommGroupForGridMergeFrom.ClientID %>" + "_rcbCommGroups").set_text("");
                    $find("<%= ucCommGroupForGridMergeTo.ClientID %>" + "_rcbCommGroups").set_text("");
                    return false;
                }

                function MergeThisGroupFailure(Result) {
                    $find("<%= ralpMergeGroupsAndPlansNew.ClientID %>").hide("<%= tblMergeGroupsAndPlansNew.ClientID %>");
                    alert(Result.get_message());
                    return false;
                }

                //To Get MergeThisPlan Record
                function lnkGetRecord_OnClientClicking(sender, args) {
                    if ($find("<%= rgMergeThisPlan.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                        alert("Please enter some filter criteria");
                    }
                    else {
                        BindrgMergeThisPlan();
                    }
                    return false;
                }

                //To F8Key For Get MergeThisPlan Record
                function rgMergeThisPlan_OnKeyDown(sender, event) {
                    var masterTableView = $find("<%=rgMergeThisPlan.ClientID %>").get_masterTableView();
                    if (event.keyCode == 119) {
                        event.preventDefault();
                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();
                        setTimeout(function () {
                            if ($find("<%= rgMergeThisPlan.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "")
                                alert("Please enter some filter criteria");

                            else {
                                BindrgMergeThisPlan();

                            }

                        }, 50);
                    }
                }

                //To Get FundAllocationFrom Record
                function lnkGetFundAllocationFromRecord_OnClientClicking(sender, args) {
                    if ($find("<%= rgFundAllocationFrom.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                        alert("Please enter some filter criteria");
                    }
                    else {
                        BindrgFundAllocationFrom();
                    }
                    return false;
                }

                //To F8Key For Get FundAllocationFrom Record 
                function rgFundAllocationFrom_OnKeyDown(sender, event) {
                    var masterTableView = $find("<%=rgFundAllocationFrom.ClientID %>").get_masterTableView();
                    if (event.keyCode == 119) {
                        event.preventDefault();

                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        setTimeout(function () {
                            if ($find("<%= rgFundAllocationFrom.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "")
                                alert("Please enter some filter criteria");

                            else {
                                BindrgFundAllocationFrom();

                            }

                        }, 50);
                    }
                }

                //To Get MergeToPlan Record
                function lnkGetMergeToRecord_OnClientClicking(sender, args) {
                    if ($find("<%= rgMergeTo.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                        alert("Please enter some filter criteria");
                    }
                    else {
                        BindrgMergeTo();
                    }
                    return false;
                }

                //To F8Key For Get MergeToPlan Record
                function rgMergeTo_OnKeyDown(sender, event) {
                    var masterTableView = $find("<%=rgMergeTo.ClientID %>").get_masterTableView();
                    if (event.keyCode == 119) {
                        event.preventDefault();

                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        setTimeout(function () {
                            if ($find("<%= rgMergeTo.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "")
                                alert("Please enter some filter criteria");

                            else {
                                BindrgMergeTo();

                            }

                        }, 50);
                    }
                }


                //To Get FundAllocationTo Record
                function lnkFundAllocationToRecord_OnClientClicking(sender, args) {
                    if ($find("<%= rgFundAllocationTo.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                        alert("Please enter some filter criteria");
                    }
                    else {
                        BindrgFundAllocationTo();
                    }
                    return false;
                }

                //To F8Key For Get FundAllocationTo Record
                function rgFundAllocationTo_OnKeyDown(sender, event) {
                    var masterTableView = $find("<%=rgFundAllocationTo.ClientID %>").get_masterTableView();
                    if (event.keyCode == 119) {
                        event.preventDefault();

                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.control.get_element().blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.blur();

                        setTimeout(function () {
                            if ($find("<%= rgFundAllocationTo.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "")
                                alert("Please enter some filter criteria");

                            else {
                                BindrgFundAllocationTo();

                            }

                        }, 50);
                    }
                }

                //OnClient-TabSelected
                function rtsMergeGroupsAndPlansNew_OnClientTabSelected(sender, args) {
                    var SelTab = sender.get_selectedTab().get_value();
                    if (SelTab == "MergePlan") {
                        $find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").set_text("");
                        $find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").commitChanges();
                        document.getElementById("<%=hfCommGroupID.ClientID %>").value = "";
                        BindEmptyMergeThisPlan();
                        BindEmptyMergeTo();
                        return false;
                    }
                    if (SelTab == "MergeGroup") {
                        $find("<%= ucCommGroupForGridMergeFrom.ClientID %>" + "_rcbCommGroups").set_value("");
                        $find("<%= ucCommGroupForGridMergeFrom.ClientID %>" + "_rcbCommGroups").set_text("");
                        $find("<%= ucCommGroupForGridMergeTo.ClientID %>" + "_rcbCommGroups").set_value("");
                        $find("<%= ucCommGroupForGridMergeTo.ClientID %>" + "_rcbCommGroups").set_text("");
                        return false;
                    }
                    return flase;
                } 
                  
            </script>
        </telerik:RadScriptBlock>
        <table id="tblMergeGroupsAndPlansNew" runat="server">
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsMergeGroupsAndPlansNew" runat="server" resolvedrendermode="Classic"
                        MultiPageID="rmpMergeGroupsAndPlansNew" Width="100%" SelectedIndex="0" OnClientTabSelected="rtsMergeGroupsAndPlansNew_OnClientTabSelected">
                        <Tabs>
                            <telerik:RadTab Text="Merge Plans" Selected="True" PageViewID="rpvMergePlans" Value="MergePlan">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Merge Groups" PageViewID="rpvMergeGroups" Value="MergeGroup">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadMultiPage ID="rmpMergeGroupsAndPlansNew" runat="server" SelectedIndex="0">
                        <telerik:RadPageView ID="rpvMergePlans" runat="server">
                            <table id="tblPlans" runat="server">
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                                        ToolTip="Search Commission Groups" OnClientClick="return imgFind_OnClientClicked(this);" />
                                                </td>
                                                <td width="5px">
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblMergeGroups" Text="Name" runat="server"></asp:Label>
                                                </td>
                                                <td width="5px">
                                                </td>
                                                <td>
                                                    <UC:ucCommGroupForGrid ID="ucCommGroupForGrid" runat="server" />
                                                </td>
                                                <td width="10px">
                                                </td>
                                                <td align="left">
                                                    <telerik:RadButton ID="rbMergePlans" runat="server" Text="Merge" Wrap="false" OnClientClicking="rbMergePlans_OnClientClicking"
                                                        AutoPostBack="false">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                            <table id="tblMergeThisPlanFrom" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgMergeThisPlan" runat="server" CellSpacing="-1" AllowMultiColumnSorting="true"
                                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowSorting="True" AllowFilteringByColumn="true"
                                            OnKeyDown="rgMergeThisPlan_OnKeyDown(this,event);">
                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                <ClientEvents OnGridCreated="rgMergeThisPlan_OnGridCreated" OnCommand="rgMergeThisPlan_OnCommand"
                                                    OnRowSelected="rgMergeThisPlan_OnRowSelected" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" ClientDataKeyNames="comm_pln_typ_id,comm_pln_id,Policy,Name,EFFECTIVE_DATE,CreatedBy,carrier_pty_id,agent_pty_id,Type,Agent"
                                                AllowMultiColumnSorting="true">
                                                <CommandItemSettings ShowAddNewRecordButton="false" />
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No Records to display.</center>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="white-space: nowrap; width: 220px">
                                                                <asp:Label ID="lblMergeFrom" runat="server" Text="Merge This Plan" />
                                                            </td>
                                                            <td align="left" style="text-align: center; white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkGetMergeThisPlanRecord" runat="server" Text="Get Record(F8)"
                                                                    CommandName="Rebind" OnClientClick="return lnkGetRecord_OnClientClicking(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return MergeThisPlanFrom_lnkClearFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                    OnClientClick="return MergeThisPlanFrom_lnkShowHideFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return ImgRefreshMergeThisPlanFrom_OnClientClick(this)" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridTemplateColumn DataField="Policy" FilterControlAltText="Filter Policy column"
                                                        HeaderText="Policy" SortExpression="Policy" UniqueName="Policy" AllowFiltering="True"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="StartsWith">
                                                        <ClientItemTemplate>
                                                        #= Policy #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="120px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="comm_pln_id" FilterControlAltText="Filter comm_pln_id column"
                                                        AllowFiltering="True" HeaderText="Plan ID" SortExpression="comm_pln_id" UniqueName="comm_pln_id"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="EqualTo">
                                                        <ClientItemTemplate>
                                                        #= comm_pln_id #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="90px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="Type" FilterControlAltText="Filter Type column"
                                                        HeaderText="Type" SortExpression="Type" UniqueName="Type" AllowFiltering="True"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <ClientItemTemplate>
                                                        #= Type #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="90px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="Name" FilterControlAltText="Filter Name column"
                                                        AllowFiltering="True" HeaderText="Name" SortExpression="Name" UniqueName="Name"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="StartsWith">
                                                        <ClientItemTemplate>
                                                        #= Name #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="180px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="Agent" FilterControlAltText="Filter Agent column"
                                                        HeaderText="Agent" SortExpression="Agent" UniqueName="Agent" AllowFiltering="True"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="StartsWith">
                                                        <ClientItemTemplate>
                                                        #= Agent #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="120px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridDateTimeColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                        FilterDateFormat="MM-dd-yyyy" HeaderText="Effective Date " SortExpression="EFFECTIVE_DATE"
                                                        UniqueName="EFFECTIVE_DATE" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                        CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                        DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="120px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridTemplateColumn DataField="CreatedBy" FilterControlAltText="Filter CreatedBy column"
                                                        HeaderText="Created By" SortExpression="CreatedBy" UniqueName="CreatedBy" AllowFiltering="True"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="StartsWith">
                                                        <ClientItemTemplate>
                                                        #= CreatedBy #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="130px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                    </telerik:GridTemplateColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                            <table id="tblFundAllocationFrom" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgFundAllocationFrom" runat="server" CellSpacing="-1" AllowMultiColumnSorting="true"
                                            AllowFilteringByColumn="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                            GridLines="None" AllowSorting="True" OnKeyDown="rgFundAllocationFrom_OnKeyDown(this,event);">
                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                <ClientEvents OnGridCreated="rgFundAllocationFrom_OnGridCreated" OnCommand="rgFundAllocationFrom_OnCommand" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="agent_rep_recd_percent,agent_rep_comm_percent,pty_num,comm_gl_number,percentage,effective_date,termination_date"
                                                CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                <CommandItemSettings ShowAddNewRecordButton="false" />
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No Records to display.</center>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="white-space: nowrap; width: 220px">
                                                                <asp:Label ID="lblFundFrom" runat="server" Text="Fund Allocation" />
                                                            </td>
                                                            <td align="left" style="text-align: center; white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkGetFundAllocationFromRecord" runat="server" Text="Get Record(F8)"
                                                                    CommandName="Rebind" OnClientClick="return lnkGetFundAllocationFromRecord_OnClientClicking(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return FundAllocationFrom_lnkClearFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                    OnClientClick="return FundAllocationFrom_lnkShowHideFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return ImgRefreshFundAllocationFrom_OnClientClick(this)" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridTemplateColumn DataField="agent_rep_recd_percent" DataType="System.Decimal"
                                                        FilterControlAltText="Filter agent_rep_recd_percent column" HeaderText="Agent Rep %"
                                                        AllowFiltering="True" SortExpression="agent_rep_recd_percent" UniqueName="agent_rep_recd_percent"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="EqualTo">
                                                        <ClientItemTemplate>
                                                        #= agent_rep_recd_percent #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="90px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="agent_rep_comm_percent" DataType="System.Decimal"
                                                        AllowFiltering="True" FilterControlAltText="Filter agent_rep_comm_percent column"
                                                        HeaderText="Agent Comm %" SortExpression="agent_rep_comm_percent" UniqueName="agent_rep_comm_percent"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="EqualTo">
                                                        <ClientItemTemplate>
                                                        #= agent_rep_comm_percent #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="90px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="pty_num" FilterControlAltText="Filter pty_num column"
                                                        HeaderText="Recipient" SortExpression="pty_num" UniqueName="pty_num" AllowFiltering="True"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <ClientItemTemplate>
                                                        #= pty_num #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="150px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="comm_gl_number" FilterControlAltText="Filter comm_gl_number column"
                                                        HeaderText="GL" SortExpression="comm_gl_number" UniqueName="comm_gl_number" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" AllowFiltering="True" CurrentFilterFunction="StartsWith">
                                                        <ClientItemTemplate>
                                                        #= comm_gl_number #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="80px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="percentage" DataType="System.Decimal" FilterControlAltText="Filter percentage column"
                                                        HeaderText="ECS %" SortExpression="percentage" UniqueName="percentage" FilterControlWidth="70%"
                                                        AllowFiltering="True" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="EqualTo">
                                                        <ClientItemTemplate>
                                                        #= percentage #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="60px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="60px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridDateTimeColumn DataField="effective_date" FilterControlAltText="Filter effective_date column"
                                                        FilterDateFormat="MM-dd-yyyy" HeaderText="Eff Date " SortExpression="effective_date"
                                                        UniqueName="effective_date" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                        CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                        DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="120px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridDateTimeColumn DataField="termination_date" FilterControlAltText="Filter termination_date column"
                                                        FilterDateFormat="MM-dd-yyyy" HeaderText="Term Date " SortExpression="termination_date"
                                                        UniqueName="termination_date" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                        CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                        DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="120px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                    </telerik:GridDateTimeColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                            <table id="tblMergeThisPlanTo" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgMergeTo" runat="server" CellSpacing="-1" AllowMultiColumnSorting="true"
                                            AllowFilteringByColumn="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                            AllowSorting="True" OnKeyDown="rgMergeTo_OnKeyDown(this,event);">
                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                <ClientEvents OnGridCreated="rgMergeTo_OnGridCreated" OnCommand="rgMergeTo_OnCommand"
                                                    OnRowSelected="rgMergeTo_OnRowSelected" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="COMM_PLN_ID" CommandItemDisplay="Top"
                                                ClientDataKeyNames="comm_pln_typ_id,comm_pln_id,Name,EFFECTIVE_DATE,CreatedBy,carrier_pty_id,agent_pty_id,comm_pln_typ_code,Agent,Policy"
                                                AllowMultiColumnSorting="true">
                                                <CommandItemSettings ShowAddNewRecordButton="false" />
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No Records to display.</center>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="white-space: nowrap; width: 220px">
                                                                <asp:Label ID="lblMergeTo" runat="server" Text="Merge To" />
                                                            </td>
                                                            <td align="left" style="text-align: center; white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkGetMergeToRecord" runat="server" Text="Get Record(F8)" CommandName="Rebind"
                                                                    OnClientClick="return lnkGetMergeToRecord_OnClientClicking(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return MergeTo_lnkClearFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                    OnClientClick="return MergeTo_lnkShowHideFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return ImgRefreshMergeThisPlanTo_OnClientClick(this)" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridTemplateColumn DataField="Policy" FilterControlAltText="Filter Policy column"
                                                        HeaderText="Policy" SortExpression="Policy" UniqueName="Policy" AllowFiltering="true"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="StartsWith">
                                                        <ClientItemTemplate>
                                                        #= Policy #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="120px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="comm_pln_id" FilterControlAltText="Filter comm_pln_id column"
                                                        AllowFiltering="true" HeaderText="Plan ID" SortExpression="comm_pln_id" UniqueName="comm_pln_id"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="EqualTo">
                                                        <ClientItemTemplate>
                                                        #= comm_pln_id #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="90px" />
                                                        <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="90px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="Type" FilterControlAltText="Filter Type column"
                                                        HeaderText="Type" SortExpression="Type" UniqueName="Type" AllowFiltering="true"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <ClientItemTemplate>
                                                        #= Type #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="90px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="Name" FilterControlAltText="Filter Name column"
                                                        AllowFiltering="True" HeaderText="Name" SortExpression="Name" UniqueName="Name"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="StartsWith">
                                                        <ClientItemTemplate>
                                                        #= Name #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="180px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="Agent" FilterControlAltText="Filter Agent column"
                                                        HeaderText="Agent" SortExpression="Agent" UniqueName="Agent" AllowFiltering="True"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="StartsWith">
                                                        <ClientItemTemplate>
                                                        #= Agent #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="120px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridDateTimeColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                        FilterDateFormat="MM-dd-yyyy" HeaderText="Effective Date " SortExpression="EFFECTIVE_DATE"
                                                        UniqueName="EFFECTIVE_DATE" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                        CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                        DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="120px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridTemplateColumn DataField="CreatedBy" FilterControlAltText="Filter CreatedBy column"
                                                        HeaderText="Created By" SortExpression="CreatedBy" UniqueName="CreatedBy" AllowFiltering="true"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true
                                                        " AllowSorting="true" CurrentFilterFunction="StartsWith">
                                                        <ClientItemTemplate>
                                                        #= CreatedBy #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="130px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                    </telerik:GridTemplateColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                            <table id="tblFundAllocationTo" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgFundAllocationTo" runat="server" CellSpacing="-1" AllowMultiColumnSorting="true"
                                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowSorting="True" AllowFilteringByColumn="true"
                                            OnKeyDown="rgFundAllocationTo_OnKeyDown(this,event);">
                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                <ClientEvents OnGridCreated="rgFundAllocationTo_OnGridCreated" OnCommand="rgFundAllocationTo_OnCommand" />
                                                <Selecting AllowRowSelect="True" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="agent_rep_recd_percent,agent_rep_comm_percent,pty_num,comm_gl_number,percentage,effective_date,termination_date"
                                                CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                <CommandItemSettings ShowAddNewRecordButton="false" />
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No Records to display.</center>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="white-space: nowrap; width: 220px">
                                                                <asp:Label ID="lblFundFrom" runat="server" Text="Fund Allocation" />
                                                            </td>
                                                            <td align="left" style="text-align: center; white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkFundAllocationToRecord" runat="server" Text="Get Record(F8)"
                                                                    CommandName="Rebind" OnClientClick="return lnkFundAllocationToRecord_OnClientClicking(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return FundAllocationTo_lnkClearFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                    OnClientClick="return FundAllocationTo_lnkShowHideFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return ImgRefreshFundAllocationTo_OnClientClick(this)" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridTemplateColumn DataField="agent_rep_recd_percent" DataType="System.Decimal"
                                                        FilterControlAltText="Filter agent_rep_recd_percent column" HeaderText="Agent Rep %"
                                                        AllowFiltering="true" SortExpression="agent_rep_recd_percent" UniqueName="agent_rep_recd_percent"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="EqualTo">
                                                        <ClientItemTemplate>
                                                        #= agent_rep_recd_percent #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="90px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="agent_rep_comm_percent" DataType="System.Decimal"
                                                        FilterControlAltText="Filter agent_rep_comm_percent column" HeaderText="Agent Comm %"
                                                        AllowFiltering="true" SortExpression="agent_rep_comm_percent" UniqueName="agent_rep_comm_percent"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="EqualTo">
                                                        <ClientItemTemplate>
                                                        #= agent_rep_comm_percent #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="90px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="pty_num" FilterControlAltText="Filter pty_num column"
                                                        HeaderText="Recipient" SortExpression="pty_num" UniqueName="pty_num" AllowFiltering="true"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <ClientItemTemplate>
                                                        #= pty_num #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="150px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="comm_gl_number" FilterControlAltText="Filter comm_gl_number column"
                                                        HeaderText="GL" SortExpression="comm_gl_number" UniqueName="comm_gl_number" AllowFiltering="true"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <ClientItemTemplate>
                                                        #= comm_gl_number #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="90px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="percentage" DataType="System.Decimal" FilterControlAltText="Filter percentage column"
                                                        HeaderText="ECS %" SortExpression="percentage" UniqueName="percentage" FilterControlWidth="70%"
                                                        AllowFiltering="true" AutoPostBackOnFilter="true" AllowSorting="true" CurrentFilterFunction="EqualTo">
                                                        <ClientItemTemplate>
                                                        #= percentage #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="60px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="60px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridDateTimeColumn DataField="effective_date" FilterControlAltText="Filter effective_date column"
                                                        FilterDateFormat="MM-dd-yyyy" HeaderText="Eff Date " SortExpression="effective_date"
                                                        UniqueName="effective_date" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                        CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                        DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="120px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridDateTimeColumn DataField="termination_date" FilterControlAltText="Filter termination_date column"
                                                        FilterDateFormat="MM-dd-yyyy" HeaderText="Term Date " SortExpression="termination_date"
                                                        UniqueName="termination_date" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                        CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                        DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="120px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                    </telerik:GridDateTimeColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                    <td>
                                        <UC:ucSearchCommGroups ID="ucSearchCommGroups" runat="server" />
                                        <asp:HiddenField ID="hfCommGroupID" runat="server" />
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvMergeGroups" runat="server">
                            <table id="tblGroups" runat="server">
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblMergeThis" Text="Merge This" runat="server"></asp:Label>
                                                </td>
                                                <td width="5px">
                                                </td>
                                                <td>
                                                    <UC:ucCommGroupForGrid ID="ucCommGroupForGridMergeFrom" runat="server" TabIndex="1" />
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblMergeTo" Text="To" runat="server"></asp:Label>
                                                </td>
                                                <td width="5px">
                                                </td>
                                                <td>
                                                    <UC:ucCommGroupForGrid ID="ucCommGroupForGridMergeTo" runat="server" TabIndex="2" />
                                                </td>
                                            </tr>
                                            <tr>
                                                <td align="left">
                                                    <telerik:RadButton ID="rbMergeGroup" runat="server" Text="Merge" Wrap="false" OnClientClicking="rbMergeGroup_OnClientClicking"
                                                        AutoPostBack="false">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
