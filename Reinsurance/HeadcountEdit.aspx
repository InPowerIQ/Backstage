<%@ Page Language="VB" AutoEventWireup="false" CodeFile="HeadcountEdit.aspx.vb" Inherits="Reinsurance_HeadcountEdit" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .SmallCheckbox input
        {
            width: 18px;
            height: 10px;
        }
        div.RadGrid .rgRow > td, div.RadGrid .rgAltRow > td, div.RadGrid .rgEditRow > td, div.RadGrid .rgFooter > td
        {
            padding-top: 2px;
            padding-bottom: 2px;
        }
    </style>
</head>
<body>
    <form id="frmHeadcountedit" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCardReprintTxn" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpReinsHeadCount" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramClientHRinfo" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblHeadCount">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblHeadCount" LoadingPanelID="ralpReinsHeadCount" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rscCardReprint" runat="server">
            <script type="text/javascript" language="javascript">

                function pageLoad() {
                    if (document.getElementById("<%=hfGrpId.ClientID %>").value == "") {
                        BindrgAggreegateEmptyGrid();
                        BindReportingPeriodEmptyGrid();
                        BindHeadCountListEmptyGrid();
                    }
                    if ($telerik.findElement($find("<%= rgAggreegateAgree.ClientID %>").get_element(), "lnkAggShowHideFilter").innerHTML == "Hide Filter")
                        $telerik.findElement($find("<%= rgAggreegateAgree.ClientID %>").get_element(), "lnkAggShowHideFilter").click();

                    if ($telerik.findElement($find("<%= rgReportPeriods.ClientID %>").get_element(), "lnkPeriodsShowFilter").innerHTML == "Hide Filter")
                        $telerik.findElement($find("<%= rgReportPeriods.ClientID %>").get_element(), "lnkPeriodsShowFilter").click();

                    if ($telerik.findElement($find("<%= rgHeadCount.ClientID %>").get_element(), "lnkHCShowFilter").innerHTML == "Hide Filter")
                        $telerik.findElement($find("<%= rgHeadCount.ClientID %>").get_element(), "lnkHCShowFilter").click();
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

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function PreventBackSpaceTemp(sender, e) {                   
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charcode || evt.keyCode;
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

                function HeadCount_OnGridCreated(sender, args) {
                    var rgAggreegateAgree = $find("<%= rgAggreegateAgree.ClientID%>");
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (sender.get_id() == "rgAggreegateAgree") {
                        if (110 > dataHeight) {
                            scrollArea.style.height = dataHeight + 2 + "px";
                        }
                        else {
                            scrollArea.style.height = "95px";
                        }
                        if ($find("rgAggreegateAgree").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgAggreegateAgree").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    if (sender.get_id() == "rgReportPeriods") {
                        if (110 > dataHeight) {
                            scrollArea.style.height = dataHeight + 2 + "px";
                        }
                        else {
                            scrollArea.style.height = "95px";
                        }
                        if ($find("rgReportPeriods").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgReportPeriods").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    if (sender.get_id() == "rgHeadCount") {
                        if (110 > dataHeight) {
                            scrollArea.style.height = dataHeight + 2 + "px";
                        }
                        else {
                            scrollArea.style.height = "90px";
                        }
                        if ($find("rgHeadCount").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgHeadCount").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rbFind_OnClientClicked(sender, args) {
                    ucSearchGroup("", "N");
                    return false;
                }

                function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                    document.getElementById("<%= hfGrpId.ClientID %>").value = GrpID;
                    $find("<%= ucGroupForGrid1.clientID %>" + "_rcbGroup").set_text(GrpNum);
                    $find("<%= ucGroupForGrid1.clientID %>" + "_rcbGroup").set_value(GrpID);
                    $find("<%= ucGroupForGrid1.clientID %>" + "_rcbGroup").clearItems();
                    $find("<%= rtbName.ClientID %>").set_value(grpname);
                    GetAggregate();
                }

                function Group_SelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpId.ClientID %>").value = sender.get_selectedItem().get_value();
                        GetAggregate();
                    }
                }

                function rcbGroup_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfGrpId.ClientID %>").value = "";
                        $find("<%= rtbName.ClientID %>").set_value("");
                        GetAggregate();
                    }
                }

                // Starting of Aggregate Agreement
                function rgAggreegateAgree_OnComand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        GetAggregate();
                    }
                }

                function BindrgAggreegateEmptyGrid() {
                    $find("<%= rgAggreegateAgree.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                    $find("<%= rgAggreegateAgree.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgAggreegateAgree.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rgAggreegateAgree.ClientID %>").GridDataDiv.style.height = "25px"
                    BindReportingPeriodEmptyGrid();
                    BindHeadCountListEmptyGrid();
                }

                var CurrentAjaxControl = "";
                function GetAggregate() {
                    if (document.getElementById("<%= hfGrpId.ClientID %>").value != "") {
                        var rgAggreegateAgree = $find("<%= rgAggreegateAgree.ClientID %>").get_masterTableView();
                        rgAggreegateAgree.clearSelectedItems();
                        if (CurrentAjaxControl == "") {
                            $find("<%=ralpReinsHeadCount.ClientID %>").show("<%=tblHeadCount.ClientID %>");
                            CurrentAjaxControl = "tblHeadCount";
                        }
                        PageMethods.BindAggreegate(document.getElementById("<%= hfGrpId.ClientID %>").value, rgAggreegateAgree.get_sortExpressions().toString(), rgAggreegateAgree.get_filterExpressions().toList(), GetAggregateSuccess, GetAggregateFailure);
                        return false;
                    }
                    else {
                        BindrgAggreegateEmptyGrid();
                    }
                }

                function GetAggregateSuccess(AggreegateList) {
                    var rgAggreegateAgree = $find("<%= rgAggreegateAgree.ClientID%>").get_masterTableView();
                    if (AggreegateList.length > 0) {
                        if (AggreegateList[0].ErrMsg == "SUCCESS") {
                            rgAggreegateAgree.set_dataSource(AggreegateList);
                            rgAggreegateAgree.dataBind();
                            if (rgAggreegateAgree.get_selectedItems().length == 0)
                                rgAggreegateAgree.selectItem(rgAggreegateAgree.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(AggreegateList[0].ErrMsg);
                        }
                    }
                    else {
                        BindrgAggreegateEmptyGrid();
                        BindReportingPeriodEmptyGrid();
                        BindHeadCountListEmptyGrid();
                    }
                    HeadCount_OnGridCreated($find("<%= rgAggreegateAgree.ClientID %>"), '');
                    $find("<%=ralpReinsHeadCount.ClientID %>").hide("<%=tblHeadCount.ClientID %>");
                    CurrentAjaxControl = "";
                }

                function GetAggregateFailure(AggreegateList) {
                    $find("<%=ralpReinsHeadCount.ClientID %>").hide("<%=tblHeadCount.ClientID %>");
                    CurrentAjaxControl = "";
                    alert(AggreegateList.get_message());
                }

                function lnkAggShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if (document.getElementById("<%= hfGrpId.ClientID %>").value == "") {
                            alert("Please select Group");
                            return false;
                        }
                        else {
                            $find("<%= rgAggreegateAgree.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgAggreegateAgree.ClientID %>").get_element(), "lnkAggClearFilter").style.display = "";
                        }
                    }
                    else {
                        $find("<%= rgAggreegateAgree.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAggreegateAgree.ClientID %>").get_element(), "lnkAggClearFilter").style.display = "none";
                    }
                    HeadCount_OnGridCreated($find("<%= rgAggreegateAgree.ClientID %>"), '');
                    return false;
                }

                function lnkAggClearFilter_OnClientClick(sender) {
                    var rgAggreegateAgree = $find("<%= rgAggreegateAgree.ClientID %>");
                    var filterRow = $telerik.$(rgAggreegateAgree.get_element()).find(".rgFilterRow");
                    var try_desc = $telerik.findElement(filterRow[0], "try_desc");
                    var carrier_name = $telerik.findElement(filterRow[0], "carrier_name");
                    var effective_date = $telerik.findElement(filterRow[0], "effective_date");
                    var termination_date = $telerik.findElement(filterRow[0], "termination_date");
                    var policy_num = $telerik.findElement(filterRow[0], "policy_num");
                    var incurred_effective_date = $telerik.findElement(filterRow[0], "incurred_effective_date");
                    var incurred_term_date = $telerik.findElement(filterRow[0], "incurred_term_date");
                    var paid_effective_date = $telerik.findElement(filterRow[0], "paid_effective_date");
                    var paid_term_date = $telerik.findElement(filterRow[0], "paid_term_date");

                    rgAggreegateAgree.get_masterTableView().get_filterExpressions().clear();

                    if (try_desc.value != "" || carrier_name.value != "" || effective_date.value != "" || termination_date.value != "" || policy_num.value != "" || incurred_effective_date.value != "" || incurred_term_date.value != "" || paid_effective_date.value != "" || paid_term_date.value != "") {
                        GetAggregate();
                    }

                    try_desc.value = "";
                    carrier_name.value = "";
                    effective_date.value = "";
                    termination_date.value = "";
                    policy_num.value = "";
                    incurred_effective_date.value = "";
                    incurred_term_date.value = "";
                    paid_effective_date.value = "";
                    paid_term_date.value = "";
                    return false;
                }

                function imgPayRefresh_OnClientClick(sender) {
                    if (document.getElementById("<%= hfGrpId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else {
                        GetAggregate();
                    }
                    return false;
                }

                function rgAggreegateAgree_OnRowSelected(sender, args) {
                    if (CurrentAjaxControl == "") {
                        $find("<%=ralpReinsHeadCount.ClientID %>").show("<%=tblHeadCount.ClientID %>");
                        CurrentAjaxControl = "tblHeadCount";
                    }
                    GetReportingPeriod();
                    return false;
                }

                function cbRepbyLoc_OnChange(sender) {               
                    if (event.target.checked == true) {
                        document.getElementById("<%= hfRepByLoc.ClientID %>").value = "Y"
                    }
                    else {
                        document.getElementById("<%= hfRepByLoc.ClientID %>").value = "N"
                    }
                    $find("<%= rgAggreegateAgree.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgAggreegateAgree.ClientID %>").get_masterTableView().selectItem(sender.parentNode.parentNode.rowIndex - 1);
                }

                function lnkAgreeReport_OnClientClick(sender) {                          
                    $find("<%= rgAggreegateAgree.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgAggreegateAgree.ClientID %>").get_masterTableView().selectItem(sender.parentNode.parentNode.rowIndex - 1);
                    var rag_id = $find("rgAggreegateAgree").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                    var grp_id = document.getElementById("<%= hfGrpId.ClientID %>").value;
                    var cbRepbyLoc = "N";
                    if (document.getElementById(sender.id.replace("lnkAggRepokrt", "cbRepbyLoc")).checked == true) {
                        cbRepbyLoc = "Y";
                    }
                    var param = "+cg$p_P_GRP_ID=" + grp_id + "+P_SUMMARY_ONLY=" + cbRepbyLoc + "+cg$p_P_RAG_ID=" + rag_id + "+cg$p_P_RRP_ID=" + "";
                    var trdxParam="+P_SUMMARY_ONLY=" + cbRepbyLoc + "+P_RAG_ID=" + rag_id + "+P_RRP_ID=" + "";
                    $find('<%= ralpReinsHeadCount.ClientID %>').show('<%= tblHeadCount.ClientID %>');                   
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunHeadcountEditReport(trdxParam, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("reins_headcount_rpt", "PDF", param, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("reins_headcount_rpt", "PDF", param, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunHeadcountEditReport(trdxParam, RunReportSuccess, RunReportFailure);
                        }
                    }
                    return false;
                }

                function RunReportSuccess(retval) {                  
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    $find('<%= ralpReinsHeadCount.ClientID %>').hide('<%= tblHeadCount.ClientID %>');                   
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpReinsHeadCount.ClientID %>').hide('<%= tblHeadCount.ClientID %>');
                    alert(retval.get_message());
                }
                // End of Aggregate Agreement

                // Starting of Reporting Period
                function rgReportPeriods_OnComand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        GetReportingPeriod();
                    }
                }

                function BindReportingPeriodEmptyGrid() {
                    $find("<%= rgReportPeriods.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                    $find("<%= rgReportPeriods.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgReportPeriods.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rgReportPeriods.ClientID %>").GridDataDiv.style.height = "25px"
                }

                function GetReportingPeriod() {                  
                    if ($find("rgAggreegateAgree").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id") != "") {
                        var rgReportPeriods = $find("<%= rgReportPeriods.ClientID %>").get_masterTableView();
                        rgReportPeriods.clearSelectedItems();
                        var P_RAG_ID = $find("rgAggreegateAgree").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                        if (CurrentAjaxControl == "") {
                            $find("<%=ralpReinsHeadCount.ClientID %>").show("<%=tblHeadCount.ClientID %>");
                            CurrentAjaxControl = "tblHeadCount";
                        }
                        PageMethods.BindReportPeriod(P_RAG_ID, rgReportPeriods.get_sortExpressions().toString(), rgReportPeriods.get_filterExpressions().toList(), ReportingPeriodSuccess, ReportingPeriodFailure)
                        return false;
                    }
                    else {
                        BindReportingPeriodEmptyGrid();
                        $find("<%=ralpReinsHeadCount.ClientID %>").hide("<%=tblHeadCount.ClientID %>");
                    }
                }

                function ReportingPeriodSuccess(ReportingPeriodList) {
                    var rgReportPeriods = $find("<%= rgReportPeriods.ClientID%>").get_masterTableView();
                    if (ReportingPeriodList.length > 0) {
                        if (ReportingPeriodList[0].ErrMsg == "SUCCESS") {
                            rgReportPeriods.set_virtualItemCount(ReportingPeriodList[0].RowCount);
                            rgReportPeriods.set_dataSource(ReportingPeriodList);
                            rgReportPeriods.dataBind();
                            if (rgReportPeriods.get_selectedItems().length == 0)
                                rgReportPeriods.selectItem(rgReportPeriods.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(ReportingPeriodList[0].ErrMsg);
                        }
                    }
                    else {
                        BindReportingPeriodEmptyGrid();
                        BindHeadCountListEmptyGrid();
                    }
                    HeadCount_OnGridCreated($find("<%= rgReportPeriods.ClientID %>"), '');
                    $find("<%=ralpReinsHeadCount.ClientID %>").hide("<%=tblHeadCount.ClientID %>");
                    CurrentAjaxControl = "";
                }

                function ReportingPeriodFailure(ReportingPeriodList) {
                    $find("<%=ralpReinsHeadCount.ClientID %>").hide("<%=tblHeadCount.ClientID %>");
                    CurrentAjaxControl = "";
                    alert(ReportingPeriodList.get_message());
                }

                function lnkPeriodsShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if ($find("rgAggreegateAgree").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Reisurance Aggregate Agreement");
                            return false;
                        }
                        else {
                            $find("<%= rgReportPeriods.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgReportPeriods.ClientID %>").get_element(), "lnkPeriodsClearFilter").style.display = "";
                        }
                    }
                    else {
                        $find("<%= rgReportPeriods.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgReportPeriods.ClientID %>").get_element(), "lnkPeriodsClearFilter").style.display = "none";
                    }
                    HeadCount_OnGridCreated($find("<%= rgReportPeriods.ClientID %>"), '');
                    return false;
                }

                function lnkPeriodsClearFilter_OnClientClick(sender) {
                    var rgReportPeriods = $find("<%= rgReportPeriods.ClientID %>");
                    var filterRow = $telerik.$(rgReportPeriods.get_element()).find(".rgFilterRow");
                    var display_order = $telerik.findElement(filterRow[0], "display_order");
                    var start_date = $telerik.findElement(filterRow[0], "start_date");
                    var end_date = $telerik.findElement(filterRow[0], "end_date");
                    var description = $telerik.findElement(filterRow[0], "description");

                    rgReportPeriods.get_masterTableView().get_filterExpressions().clear();

                    if (display_order.value != "" || start_date.value != "" || end_date.value != "" || description.value != "") {
                        GetReportingPeriod();
                    }

                    display_order.value = "";
                    start_date.value = "";
                    end_date.value = "";
                    description.value = "";
                    return false;
                }

                function imgPeriodsRefresh_OnClientClick(sender) {
                    if ($find("rgAggreegateAgree").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select Reisurance Aggregate Agreement");
                        return false;
                    }
                    else {
                        GetReportingPeriod();
                        return false;
                    }
                }

                function lnkReportPeriods_OnClientClick(sender) {                        
                    $find("<%= rgReportPeriods.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgReportPeriods.ClientID %>").get_masterTableView().selectItem(sender.parentNode.parentNode.rowIndex - 1);
                    var grp_id = document.getElementById("<%= hfGrpId.ClientID %>").value;
                    var rag_id = $find("rgAggreegateAgree").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                    var rrp_id = $find("rgReportPeriods").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rrp_id");
                    var cbRepbyLoc = document.getElementById("<%= hfRepByLoc.ClientID %>").value
                    if (cbRepbyLoc != "Y")
                        cbRepbyLoc = "N"
                    var param = "+cg$p_P_GRP_ID=" + grp_id + "+P_SUMMARY_ONLY=" + cbRepbyLoc + "+cg$p_P_RAG_ID=" + rag_id + "+cg$p_P_RRP_ID=" + rrp_id;
                    var trdxParam="+P_SUMMARY_ONLY=" + cbRepbyLoc + "+P_RAG_ID=" + rag_id + "+P_RRP_ID=" + rrp_id;
                    $find('<%= ralpReinsHeadCount.ClientID %>').show('<%= tblHeadCount.ClientID %>'); 
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunHeadcountEditReport(trdxParam, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                   wsBackStage.GetReportFileName("reins_headcount_rpt", "PDF", param, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("reins_headcount_rpt", "PDF", param, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunHeadcountEditReport(trdxParam, RunReportSuccess, RunReportFailure);
                        }
                    }
                    return false;
                }


                function rgReportPeriods_OnRowSelected(sender, args) {
                    if (CurrentAjaxControl == "") {
                        $find("<%=ralpReinsHeadCount.ClientID %>").show("<%=tblHeadCount.ClientID %>");
                        CurrentAjaxControl = "tblHeadCount";
                    }                    
                    GetHeadCount();
                    return false;
                }

                // End of Reporting Period

                // Starting of Headcount
                function rgHeadCount_OnComand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        GetHeadCount();
                    }
                    if (args.get_commandName() == "Edit") {
                        Page_ClientValidate("vgHeadcount");
                        $telerik.findControl(document, "rntHeadcount").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("cnt"));
                        document.getElementById("<%=hfrhcID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("rhc_id");

                        $find("<%= rwHeadCountEdit.ClientID%>").set_title("Headcount");
                        $find("<%=rwHeadCountEdit.ClientID%>").show();
                    }
                }

                function BindHeadCountListEmptyGrid() {
                    $find("<%= rgHeadCount.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                    $find("<%= rgHeadCount.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgHeadCount.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rgHeadCount.ClientID %>").GridDataDiv.style.height = "25px"
                }

                function GetHeadCount() {
                    var filterExpressions = $find("<%= rgHeadCount.ClientID %>").get_masterTableView().get_filterExpressions();
                    var sortExpressions = $find("<%= rgHeadCount.ClientID %>").get_masterTableView().get_sortExpressions();
                    if ($find("rgReportPeriods").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rrp_id") != "") {
                        $find("<%= rgHeadCount.ClientID %>").get_masterTableView().clearSelectedItems();
                        var P_RRP_ID = $find("rgReportPeriods").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rrp_id");
                        if (CurrentAjaxControl == "") {
                            $find("<%=ralpReinsHeadCount.ClientID %>").show("<%=tblHeadCount.ClientID %>");
                            CurrentAjaxControl = "tblHeadCount";
                        }
                        PageMethods.BindHeadCount(P_RRP_ID, sortExpressions.toString(), filterExpressions.toList(), HeadCountSuccess, HeadCountFailure);
                    }
                    else {
                        BindHeadCountListEmptyGrid();
                        $find("<%=ralpReinsHeadCount.ClientID %>").hide("<%=tblHeadCount.ClientID %>");
                        CurrentAjaxControl = "";
                    }
                }

                function HeadCountSuccess(HeadCountList) {
                    var rgHeadCount = $find("<%= rgHeadCount.ClientID%>").get_masterTableView();
                    if (HeadCountList.length > 0) {
                        if (HeadCountList[0].ErrMsg == "SUCCESS") {
                            rgHeadCount.set_dataSource(HeadCountList);
                            rgHeadCount.dataBind();
                            if (rgHeadCount.get_selectedItems().length == 0)
                                rgHeadCount.selectItem(rgHeadCount.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(HeadCountList[0].ErrMsg);
                        }
                    }
                    else {
                        BindHeadCountListEmptyGrid();
                    }
                    HeadCount_OnGridCreated($find("<%= rgHeadCount.ClientID %>"), '');
                    $find("<%=ralpReinsHeadCount.ClientID %>").hide("<%=tblHeadCount.ClientID %>");
                    CurrentAjaxControl = "";
                }

                function HeadCountFailure(HeadCountList) {
                    $find("<%=ralpReinsHeadCount.ClientID %>").hide("<%=tblHeadCount.ClientID %>");
                    CurrentAjaxControl = "";
                    alert(HeadCountList.get_message());
                }

                function lnkHCShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if ($find("rgReportPeriods").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Reporting Periods");
                            return false;
                        }
                        else {
                            $find("<%= rgHeadCount.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgHeadCount.ClientID %>").get_element(), "lnkHCClearFilter").style.display = "";
                        }
                    }
                    else {
                        $find("<%= rgHeadCount.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgHeadCount.ClientID %>").get_element(), "lnkHCClearFilter").style.display = "none";
                    }
                    HeadCount_OnGridCreated($find("<%= rgHeadCount.ClientID %>"), '');
                    return false;
                }

                function lnkHCClearFilter_OnClientClick(sender) {
                    var rgHeadCount = $find("<%= rgHeadCount.ClientID %>");
                    var filterRow = $telerik.$(rgHeadCount.get_element()).find(".rgFilterRow");
                    var rep_loc_code = $telerik.findElement(filterRow[0], "rep_loc_code");
                    var pln_typ_code = $telerik.findElement(filterRow[0], "pln_typ_code");
                    var pln_num = $telerik.findElement(filterRow[0], "pln_num");
                    var cvg_typ_code = $telerik.findElement(filterRow[0], "cvg_typ_code");
                    var cnt = $telerik.findElement(filterRow[0], "cnt");
                    var amount = $telerik.findElement(filterRow[0], "amount");
                    var PlanDescription = $telerik.findElement(filterRow[0], "PlanDescription");
                    var effective_date = $telerik.findElement(filterRow[0], "effective_date");
                    var termination_date = $telerik.findElement(filterRow[0], "termination_date");
                    var reploc_description = $telerik.findElement(filterRow[0], "reploc_description");
                    var covtyp_description = $telerik.findElement(filterRow[0], "covtyp_description");

                    rgHeadCount.get_masterTableView().get_filterExpressions().clear();

                    if (rep_loc_code.value != "" || pln_typ_code.value != "" || pln_num.value != "" || cvg_typ_code.value != ""
                    || cnt.value != "" || amount.value != "" || PlanDescription.value != ""
                    || effective_date.value != "" || termination_date.value != "" || reploc_description.value != "" || covtyp_description.value != "") {
                        GetHeadCount();
                    }

                    rep_loc_code.value = "";
                    pln_typ_code.value = "";
                    pln_num.value = "";
                    cvg_typ_code.value = "";
                    cnt.value = "";
                    amount.value = "";
                    PlanDescription.value = "";
                    effective_date.value = "";
                    termination_date.value = "";
                    reploc_description.value = "";
                    covtyp_description.value = "";
                    return false;
                }

                function imgHeadCountRefresh_OnClientClick(sender) {
                    if ($find("rgReportPeriods").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select Reporting Periods");
                        return false;
                    }
                    else {
                        GetHeadCount();
                    }
                    return false;
                }

                function rbSave_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgHeadcount")) {
                        return false;
                    }
                    else {
                        PageMethods.ManageHeadCount($telerik.findControl(document, "rntHeadcount").get_value(), document.getElementById("<%=hfrhcID.ClientID %>").value, ManageHeadCountSuccess, ManageHeadCountFailure);
                    }
                }

                function ManageHeadCountSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%=ralpReinsHeadCount.ClientID %>").hide("<%=tblHeadCount.ClientID %>");
                        $find("<%= rwHeadCountEdit.ClientID%>").close();
                        GetHeadCount();
                        return false;
                    }
                    else {
                        $find("<%=ralpReinsHeadCount.ClientID %>").hide("<%=tblHeadCount.ClientID %>");
                        alert(result.split("|")[1]);
                    }
                }

                function ManageHeadCountFailure(result) {
                    $find("<%=ralpReinsHeadCount.ClientID %>").hide("<%=tblHeadCount.ClientID %>");
                    alert(result.split("|")[1]);
                }

                function rbCancel_OnClientClicking(sender, args) {
                    $find("<%=rwHeadCountEdit.ClientID%>").close();
                }
                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }
                // End of Headcount
                             
            </script>
        </telerik:RadScriptBlock>
        <table id="tblHeadCount" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Groups" OnClientClick="return rbFind_OnClientClicked(this);" />
                            </td>
                            <td>
                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                            </td>
                            <td>
                                <UC:ucGroupForGrid ID="ucGroupForGrid1" runat="server" />
                            </td>
                            <td>
                                <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgAggreegateAgree" runat="server" Width="100%" AllowFilteringByColumn="true"
                        AllowSorting="true" ResolvedRenderMode="Classic" PageSize="100">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings EnablePostBackOnRowClick="false">
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                            <ClientEvents OnGridCreated="HeadCount_OnGridCreated" OnCommand="rgAggreegateAgree_OnComand"
                                OnRowSelected="rgAggreegateAgree_OnRowSelected" />
                        </ClientSettings>
                        <MasterTableView Width="100%" AutoGenerateColumns="false" CommandItemDisplay="Top"
                            DataKeyNames="rag_id" ClientDataKeyNames="rag_id, rag_type,try_desc,carrier_name,effective_date,termination_date,policy_num,incurred_effective_date,incurred_term_date,paid_effective_date,paid_term_date"
                            AllowMultiColumnSorting="true">
                            <CommandItemSettings RefreshText="" ShowAddNewRecordButton="false" />
                            <CommandItemTemplate>
                                <table id="tblAggreegate" runat="server" width="100%">
                                    <tr>
                                        <td style="white-space: nowrap">
                                            <asp:Label ID="lblReinsAggree" runat="server" Text="Reinsurance Aggregate Agreement"
                                                SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkAggClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkAggClearFilter_OnClientClick(this);"
                                                CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkAggShowHideFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkAggShowHideFilter_OnClientClick(this);"
                                                CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                OnClientClick="return imgPayRefresh_OnClientClick(this);" Width="18px" Height="18px"
                                                ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="try_desc" FilterControlAltText="Filter try_desc column"
                                    SortExpression="try_desc" HeaderText="Treaty Description" HeaderStyle-Width="250px"
                                    UniqueName="try_desc" ItemStyle-Width="250px" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="carrier_name" FilterControlAltText="Filter carrier_name column"
                                    SortExpression="carrier_name" HeaderText="Carrier Name" HeaderStyle-Width="250px"
                                    UniqueName="carrier_name" ItemStyle-Width="250px" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="85%">
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField="effective_date" FilterControlAltText="Filter effective_date column"
                                    SortExpression="effective_date" HeaderText="Eff Date" HeaderStyle-Width="100px"
                                    PickerType="None" FilterDateFormat="MM-dd-yyyy" UniqueName="effective_date" ItemStyle-Width="100px"
                                    HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                    DataFormatString="{0:MM-dd-yyyy}" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                    FilterControlWidth="70%">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="termination_date" FilterControlAltText="Filter termination_date column"
                                    SortExpression="termination_date" HeaderText="Term Date" HeaderStyle-Width="100px"
                                    PickerType="None" FilterDateFormat="MM-dd-yyyy" UniqueName="termination_date"
                                    ItemStyle-Width="100px" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center"
                                    HeaderStyle-Font-Bold="true" DataFormatString="{0:MM-dd-yyyy}" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="incurred_effective_date" FilterControlAltText="Filter incurred_effective_date column"
                                    SortExpression="incurred_effective_date" HeaderText="Incurred Eff" UniqueName="incurred_effective_date"
                                    HeaderStyle-Width="100px" ItemStyle-Width="100px" HeaderStyle-HorizontalAlign="Center"
                                    PickerType="None" FilterDateFormat="MM-dd-yyyy" ItemStyle-HorizontalAlign="Center"
                                    HeaderStyle-Font-Bold="true" DataFormatString="{0:MM-dd-yyyy}" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="incurred_term_date" FilterControlAltText="Filter incurred_term_date column"
                                    SortExpression="incurred_term_date" HeaderText="Incurred Term" UniqueName="incurred_term_date"
                                    PickerType="None" FilterDateFormat="MM-dd-yyyy" HeaderStyle-Width="100px" ItemStyle-Width="100px"
                                    HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                    DataFormatString="{0:MM-dd-yyyy}" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                    FilterControlWidth="70%">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="paid_effective_date" FilterControlAltText="Filter paid_effective_date column"
                                    SortExpression="paid_effective_date" HeaderText="Paid Eff" HeaderStyle-Width="100px"
                                    PickerType="None" FilterDateFormat="MM-dd-yyyy" UniqueName="paid_effective_date"
                                    ItemStyle-Width="100px" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center"
                                    HeaderStyle-Font-Bold="true" DataFormatString="{0:MM-dd-yyyy}" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="paid_term_date" FilterControlAltText="Filter paid_term_date column"
                                    SortExpression="paid_term_date" HeaderText="Paid Term" HeaderStyle-Width="80px"
                                    PickerType="None" FilterDateFormat="MM-dd-yyyy" UniqueName="paid_term_date" ItemStyle-Width="80px"
                                    HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                    DataFormatString="{0:MM-dd-yyyy}" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                    FilterControlWidth="70%">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridTemplateColumn HeaderText="Report by Loc" HeaderStyle-Width="100px"
                                    ItemStyle-Width="100px" AllowFiltering="false" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Center">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbRepbyLoc" runat="server" CssClass="SmallCheckbox" OnChange="return cbRepbyLoc_OnChange(this);" />
                                    </ItemTemplate>
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AllowFiltering="false">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkAggRepokrt" ForeColor="Blue" ToolTip="Agreement Report" runat="server"
                                            OnClientClick="return lnkAgreeReport_OnClientClick(this);" Text="Agreement"></asp:LinkButton>
                                    </ItemTemplate>
                                    <HeaderStyle Width="80px" />
                                    <ItemStyle Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="policy_num" FilterControlAltText="Filter policy_num column"
                                    SortExpression="policy_num" HeaderText="Policy Num" HeaderStyle-Width="120px"
                                    UniqueName="policy_num" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Right" HeaderStyle-Font-Bold="true" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgReportPeriods" runat="server" Width="50%" AllowFilteringByColumn="true"
                        AllowSorting="true" ResolvedRenderMode="Classic" PageSize="100">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings EnablePostBackOnRowClick="false">
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="HeadCount_OnGridCreated" OnCommand="rgReportPeriods_OnComand"
                                OnRowSelected="rgReportPeriods_OnRowSelected" />
                        </ClientSettings>
                        <MasterTableView DataKeyNames="rrp_id" Width="100%" ClientDataKeyNames="rrp_id,display_order,start_date,end_date,description"
                            CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                            <CommandItemSettings ShowAddNewRecordButton="false" RefreshText="" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="white-space: nowrap">
                                            <asp:Label ID="lblRepPeriods" runat="server" Text="Reporting Periods" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkPeriodsClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkPeriodsClearFilter_OnClientClick(this);"
                                                CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkPeriodsShowFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkPeriodsShowHideFilter_OnClientClick(this);"
                                                CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                OnClientClick="return imgPeriodsRefresh_OnClientClick(this);" Width="18px" Height="18px"
                                                ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="display_order" HeaderText="Display Order" FilterControlAltText="Filter display_order column"
                                    SortExpression="display_order" HeaderStyle-Width="120px" ItemStyle-Width="120px"
                                    HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Right" UniqueName="display_order"
                                    HeaderStyle-Font-Bold="true" AutoPostBackOnFilter="true" FilterControlWidth="80%"
                                    CurrentFilterFunction="EqualTo">
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField="start_date" HeaderText="Start Date" PickerType="None"
                                    FilterDateFormat="MM-dd-yyyy" FilterControlAltText="Filter start_date column"
                                    SortExpression="start_date" HeaderStyle-Width="120px" UniqueName="start_date"
                                    ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center"
                                    HeaderStyle-Font-Bold="true" AutoPostBackOnFilter="true" FilterControlWidth="80%"
                                    CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy}">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="end_date" HeaderText="End Date" PickerType="None"
                                    FilterControlAltText="Filter end_date column" SortExpression="end_date" FilterDateFormat="MM-dd-yyyy"
                                    HeaderStyle-Width="120px" UniqueName="end_date" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%" CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy}">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridBoundColumn DataField="description" HeaderText="Description" HeaderStyle-Width="150px"
                                    FilterControlAltText="Filter description column" SortExpression="description"
                                    UniqueName="description" ItemStyle-Width="150px" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn AllowFiltering="false">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkReportPeriods" ForeColor="Blue" runat="server" OnClientClick="return lnkReportPeriods_OnClientClick(this);"
                                            Text="Period Report"></asp:LinkButton>
                                    </ItemTemplate>
                                    <HeaderStyle Width="100px" />
                                    <ItemStyle Width="100px" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgHeadCount" runat="server" Width="100%" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic" AllowFilteringByColumn="true" AllowSorting="true"
                        AllowAutomaticUpdates="true">
                        <ValidationSettings ValidationGroup="vgHeadcount" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                            <ClientEvents OnGridCreated="HeadCount_OnGridCreated" OnCommand="rgHeadCount_OnComand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="rhc_id" ClientDataKeyNames="rhc_id,rep_loc_code,pln_typ_code,pln_num,cvg_typ_code,cnt,amount,reploc_description,description,effective_date,termination_date,covtyp_description"
                            CommandItemDisplay="Top" AllowMultiColumnSorting="true" EditMode="InPlace">
                            <CommandItemSettings ShowAddNewRecordButton="false" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblcmdHC" runat="server" width="100%">
                                    <tr>
                                        <td style="white-space: nowrap">
                                            <asp:Label ID="lblHeadCounts" runat="server" Text="Headcount" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkHCClearFilter" runat="server" OnClientClick="return lnkHCClearFilter_OnClientClick(this);"
                                                Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkHCShowFilter" runat="server" OnClientClick="return lnkHCShowFilter_OnClientClick(this);"
                                                Text="Hide Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" OnClientClick="return imgHeadCountRefresh_OnClientClick(this);"
                                                ImageUrl="~/Picture/Refresh.png" Width="18px" Height="18px" ToolTip="Refresh"
                                                CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridBoundColumn DataField="rhc_id" DataType="System.Int32" FilterControlAltText="Filter rhc_id column"
                                    HeaderText="rhc_id" SortExpression="rhc_id" UniqueName="rhc_id" Visible="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Location" DataField="rep_loc_code" DataType="System.String"
                                    FilterControlAltText="Filter rep_loc_code column" SortExpression="rep_loc_code"
                                    UniqueName="rep_loc_code" FilterControlWidth="68%" CurrentFilterFunction="EqualTo"
                                    AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Font-Bold="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Plan Type" DataField="pln_typ_code" DataType="System.String"
                                    FilterControlAltText="Filter pln_typ_code column" SortExpression="pln_typ_code"
                                    UniqueName="pln_typ_code" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="pln_num" HeaderText="Plan Num" DataType="System.String"
                                    FilterControlAltText="Filter pln_num column" SortExpression="pln_num" UniqueName="pln_num"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle Width="80px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="cvg_typ_code" HeaderText="Cov" DataType="System.String"
                                    FilterControlAltText="Filter cvg_typ_code column" SortExpression="cvg_typ_code"
                                    UniqueName="cvg_typ_code" FilterControlWidth="65%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                    <HeaderStyle Width="60px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle Width="60px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="cnt" DataType="System.Decimal" FilterControlAltText="Filter cnt column"
                                    HeaderText="Headcount" SortExpression="cnt" UniqueName="cnt" FilterControlWidth="70%"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" Font-Bold="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="amount" HeaderText="Attach Point" DataType="System.Decimal"
                                    FilterControlAltText="Filter amount column" UniqueName="amount" SortExpression="amount"
                                    FooterAggregateFormatString="{0:n2}" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                    AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Font-Bold="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="reploc_description" HeaderText="Location Description"
                                    DataType="System.String" FilterControlAltText="Filter reploc_description column"
                                    UniqueName="reploc_description" SortExpression="reploc_description" FilterControlWidth="80%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Font-Bold="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PlanDescription" HeaderText="Plan Description"
                                    DataType="System.String" FilterControlAltText="Filter PlanDescription column"
                                    UniqueName="PlanDescription" SortExpression="PlanDescription" FilterControlWidth="80%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Font-Bold="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField="effective_date" HeaderText="Plan Eff" DataType="System.DateTime"
                                    FilterControlAltText="Filter effective_date column" UniqueName="effective_date"
                                    PickerType="None" FilterDateFormat="MM-dd-yyyy" SortExpression="effective_date"
                                    FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Font-Bold="false" />
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="termination_date" HeaderText="Plan Term" DataType="System.DateTime"
                                    FilterControlAltText="Filter termination_date column" UniqueName="termination_date"
                                    PickerType="None" FilterDateFormat="MM-dd-yyyy" SortExpression="termination_date"
                                    FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Font-Bold="false" />
                                </telerik:GridDateTimeColumn>
                                <telerik:GridBoundColumn DataField="covtyp_description" HeaderText="Cov Description"
                                    DataType="System.String" FilterControlAltText="Filter covtyp_description column"
                                    SortExpression="covtyp_description" UniqueName="covtyp_description" FilterControlWidth="80%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <HeaderStyle Width="350px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle Width="350px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwHeadCountEdit" runat="server" Modal="true" VisibleStatusbar="false"
                        CenterIfModal="true" Behaviors="Resize,move,Close" Width="300px" Height="130px"
                        KeepInScreenBounds="true">
                        <ContentTemplate>
                            <table width="250px" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td valign="top" width="80px">
                                                    <asp:Label ID="lblCNT" runat="server" Text="Headcount"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadNumericTextBox ID="rntHeadcount" runat="server" Text='<%# Bind("CNT") %>'
                                                        Style="text-align: right" NumberFormat-DecimalDigits="0" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="14" ClientEvents-OnKeyPress="RestrictEnterKey" Width="120px" TabIndex="1">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblManHC" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvHC" runat="server" ControlToValidate="rntHeadcount"
                                                        ErrorMessage="Please enter Headcount" ForeColor="Red" Display="Dynamic" ValidationGroup="vgHeadcount"
                                                        Font-Bold="false"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                        </table>
                                        <table width="100%">
                                            <tr align="center">
                                                <td valign="top">
                                                    <telerik:RadButton ID="rbSave" runat="server" Text="Save" AutoPostBack="false" TabIndex="3"
                                                        OnClientClicking="rbSave_OnClientClicking" UseSubmitBehavior="false" ValidationGroup="vgDiagnosis"
                                                        Width="70px">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                                        TabIndex="4" OnClientClicking="rbCancel_OnClientClicking" UseSubmitBehavior="false"
                                                        Width="70px">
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
                    <asp:HiddenField ID="hfGrpId" runat="server" />
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfRepByLoc" runat="server" />
        <asp:HiddenField ID="hfrhcID" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </div>
    </form>
</body>
</html>
