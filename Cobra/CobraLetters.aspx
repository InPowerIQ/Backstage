<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CobraLetters.aspx.vb" Inherits="Cobra_CobraLetters" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<%@ Register Src="~/Tools/ucCobraGroupGrid.ascx" TagName="ucCobraGroupGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucCobraGroup.ascx" TagName="ucCobraGroup" TagPrefix="UC" %>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        div.RadGrid .rgRow > td, div.RadGrid .rgAltRow > td, div.RadGrid .rgEditRow > td, div.RadGrid .rgFooter > td {
            padding-top: 0px;
            padding-bottom: 0px;
        }
    </style>
</head>
<body>
    <form id="frmCobraLetter" runat="server">
        <telerik:RadScriptManager ID="rsmCobraLetters" runat="server" EnablePageMethods="true"
            AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCobraLetters" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCobraLetters" runat="server" />
        <telerik:RadScriptBlock ID="rscCobraLetters" runat="server">
            <script type="text/javascript">
                var alertFlag = "YES", browserWinHeight, modeOutboutLetters = "", modeCoupon = "", selFirstOutboundLetters = "Y", selFirstOfferedPlans = "Y", selFirstRates = "Y", selFirstCoupons = "Y", initialBrowserWinHeight = 0, cbr_out_id_for_plans = 0, print_date_for_coupon = "";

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
                    BindEmptyOutboundLetters();
                    BindOutBoundLetters();

                    $find("<%= rgOfferedPlans.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgOfferedPlans.ClientID %>").get_element(), "lnkOffPlansClearFilter").style.display = "none";
                    $find("<%= rgCoverageRates.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgCoverageRates.ClientID %>").get_element(), "lnkCovandRatesClearFilter").style.display = "none";
                }

                window.onresize = function () {
                    rgOutboundLetters_OnGridCreated($find("<%= rgOutboundLetters.ClientID %>"), "");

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

                function rcbcombobox_OnClientItemsRequested(sender, args) {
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
                }

                // To assign empty Grid
                function BindEmptyOutboundLetters() {
                    var masterTableView = $find("<%= rgOutboundLetters.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        masterTableView.clearSelectedItems();
                        rgOutboundLetters_OnGridCreated($find("<%= rgOutboundLetters.ClientID %>"), "");
                    }
                    BindEmptyOfferedPlans();
                    return false;
                }

                function BindEmptyOfferedPlans() {
                    var masterTableView = $find("<%= rgOfferedPlans.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        masterTableView.clearSelectedItems();
                        rgOutboundLetters_OnGridCreated($find("<%= rgOutboundLetters.ClientID %>"), "");
                    }
                    BindEmptyRates();
                    return false;
                }

                function BindEmptyCoupons() {
                    var masterTableView = $find("<%= rgCoupons.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgCoupons_OnGridCreated($find("<%= rgCoupons.ClientID %>"), "");
                    }
                    return false;
                }

                function BindCobraCoupons() {
                    var rgCoupons = $find("<%= rgCoupons.ClientID %>");
                    var masterTableView = rgCoupons.get_masterTableView();
                    var cbr_ofr_id = $find("<%= rgOfferedPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id");
                    if (masterTableView != null && cbr_ofr_id != "") {
                        $find("<%= ralpCobraLetters.ClientID %>").show("<%= rwCoupons.ClientID %>_C");
                        PageMethods.GetCobraCoupons(cbr_ofr_id, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetCobraCouponsSuccess, GetCobraCouponsFailure);
                    }
                    return false;
                }


                function GetCobraCouponsSuccess(retList) {
                    var masterTableView = $find("<%= rgCoupons.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();

                            if (document.getElementById("<%= hfSelUpdatedCoupons.ClientID %>").value != "")
                            document.getElementById("<%= hfSelUpdatedCoupons.ClientID %>").value = ""

                        if (selFirstCoupons == "Y") {
                            masterTableView.clearSelectedItems();
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                    }
                    else {
                        $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwCoupons.ClientID %>_C");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyCoupons();
                    }
                    selFirstCoupons = "Y";
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwCoupons.ClientID %>_C");
                    rgCoupons_OnGridCreated($find("<%= rgCoupons.ClientID %>"), "");
                    return false;
                }

                function GetCobraCouponsFailure(result) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwCoupons.ClientID %>_C");
                    alert(result.get_message());
                    return false;
                }

                function BindEmptyRates() {
                    var masterTableView = $find("<%= rgCoverageRates.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        masterTableView.clearSelectedItems();
                        rgOutboundLetters_OnGridCreated($find("<%= rgOutboundLetters.ClientID %>"), "");
                    }
                    return false;
                }

                function rgOutboundLetters_OnGridCreated(sender, args) {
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

                    if (browserWinHeight > initialBrowserWinHeight)
                        initialBrowserWinHeight = browserWinHeight;

                    if ($find("<%=rgOutboundLetters.ClientID %>") != null || $find("<%= rgOfferedPlans.ClientID %>") != null || $find("<%= rgCoverageRates.ClientID %>") != null) {
                        var childGridHt = 0;
                        var offPlanGridHt = 0;
                        var ratesGridHt = 0;
                        if ($find("<%= rgOfferedPlans.ClientID %>") != null) {
                            var rgfferedPlan = $find("<%= rgOfferedPlans.ClientID %>").GridDataDiv;
                        var OfferedPlan = $find("<%= rgOfferedPlans.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (80 > OfferedPlan) {
                                rgfferedPlan.style.height = OfferedPlan + "px";
                                offPlanGridHt = OfferedPlan;
                            }
                            else {
                                rgfferedPlan.style.height = 80 + "px";
                                offPlanGridHt = 80;
                            }
                        }

                        if ($find("<%= rgCoverageRates.ClientID %>") != null) {
                            var rgCoverageRate = $find("<%= rgCoverageRates.ClientID %>").GridDataDiv;
                        var CoverageRate = $find("<%= rgCoverageRates.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (80 > CoverageRate) {
                                rgCoverageRate.style.height = CoverageRate + "px";
                                ratesGridHt = CoverageRate;
                            }
                            else {
                                rgCoverageRate.style.height = 80 + "px";
                                ratesGridHt = 80;
                            }
                        }
                        if ($find("<%=rgOutboundLetters.ClientID %>") != null) {

                            if (offPlanGridHt > ratesGridHt)
                                childGridHt = offPlanGridHt;
                            else
                                childGridHt = ratesGridHt;

                            var scrollArea = $find("<%=rgOutboundLetters.ClientID %>").GridDataDiv;
                        var dataHeight = $find("<%=rgOutboundLetters.ClientID %>").get_masterTableView().get_element().clientHeight;
                        var decidedHt = 0;

                        if ($find("<%= rgOfferedPlans.ClientID %>") != null && $find("<%= rgCoverageRates.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgOfferedPlans.ClientID %>").get_element(), "lnkOffPlansShowFilter") != null && $telerik.findElement($find("<%= rgCoverageRates.ClientID %>").get_element(), "lnkCovandRatesShowFilter") != null) {
                                if ($telerik.findElement($find("<%= rgOfferedPlans.ClientID %>").get_element(), "lnkOffPlansShowFilter").innerHTML == "Hide Filter" || $telerik.findElement($find("<%= rgCoverageRates.ClientID %>").get_element(), "lnkCovandRatesShowFilter").innerHTML == "Hide Filter") {
                                        decidedHt = (initialBrowserWinHeight - 370) - childGridHt;
                                    }
                                    else
                                        decidedHt = (initialBrowserWinHeight - 338) - childGridHt;
                                }
                            }

                            if (decidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 10 + "px";
                            }
                            else {
                                scrollArea.style.height = decidedHt + "px";
                            }
                        }
                    }
                }

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["CobraAdmin"] = "T";
                }

                function rcbRateRatesWind_OnClientItemsRequesting(sender, args) {
                    args.get_context()["grp_ins_id"] = document.getElementById("<%= hfGrpInsId.ClientID %>").value;
                    args.get_context()["pln_id"] = document.getElementById("<%= hfPlnId.ClientID %>").value;
                    args.get_context()["cvg_typ_id"] = document.getElementById("<%= hfCvgTypId.ClientID %>").value;
                    args.get_context()["rec_pty_id"] = document.getElementById("<%= hfRecPtyId.ClientID %>").value;
                    args.get_context()["rep_loc_id"] = document.getElementById("<%= hfRepLocId.ClientID %>").value;
                    args.get_context()["gender"] = document.getElementById("<%= hfRecpGender.ClientID %>").value;
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearItems();
                        sender.clearSelection();
                    }
                }

                function rcbInsertAll_OnClientItemsRequested(sender, args) {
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

                    var combo = sender;
                    var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                    comboItem.set_text("All");
                    comboItem.set_value("All");
                    combo.trackChanges();
                    combo.get_items().insert(0, comboItem);
                    combo.commitChanges();
                }

                function BindOutBoundLetters() {
                    var rgOutboundLetters = $find("<%= rgOutboundLetters.ClientID %>");
                    var masterTableView = rgOutboundLetters.get_masterTableView();
                    var filterRow = $telerik.$(rgOutboundLetters.get_element()).find(".rgFilterRow");

                    if (masterTableView != null) {
                        $find("<%= ralpCobraLetters.ClientID %>").show("<%= tblCobraLetters.ClientID %>");
                        PageMethods.GetOutBoundLetters($telerik.findControl(filterRow[0], "rcbPrintStatusType").get_value(), $telerik.findElement(filterRow[0], "fid_ssn").value, $telerik.findElement(filterRow[0], "member_id").value, $telerik.findControl(filterRow[0], "rcbGroup").get_value(), masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetOutBoundLettersSuccess, GetOutBoundLettersFailure);
                    }
                    return false;
                }


                function GetOutBoundLettersSuccess(retList) {
                    var masterTableView = $find("<%= rgOutboundLetters.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(retList[0].outBoundLettersRowCount);
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();

                            if (document.getElementById("<%= hfSelUpdatedOutboundLetters.ClientID %>").value != "")
                            document.getElementById("<%= hfSelUpdatedOutboundLetters.ClientID %>").value = ""

                        if (selFirstOutboundLetters == "Y" && !$telerik.findElement($find("<%= rgOutboundLetters.ClientID %>").get_element(), "SelSelectCheckBox").checked) {
                            masterTableView.clearSelectedItems();
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                    }
                    else {
                        $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyOutboundLetters();
                    }
                    selFirstOutboundLetters = "Y"
                    err_id_in_process = "";
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                    rgOutboundLetters_OnGridCreated($find("<%= rgOutboundLetters.ClientID %>"), "");
                    return false;
                }

                function GetOutBoundLettersFailure(result) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                    alert(result.get_message());
                    return false;
                }
                var editedIndex = "";
                function rgOutboundLetters_OnCommand(sender, args) {
                    args.set_cancel(true);
                    editedIndex = "";
                    editedIndex = args.get_commandArgument();
                    var selectedItemIndex = "";
                    var masterTableView = sender.get_masterTableView();

                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindOutBoundLetters();
                        return false;
                    }
                    if (args.get_commandName() == "Edit") {
                        modeOutboutLetters = "Edit";
                        $telerik.findElement($find("<%= rgOutboundLetters.ClientID %>").get_element(), "SelSelectCheckBox").checked = false;
                        if (masterTableView.get_selectedItems().length > 0) {
                            selectedItemIndex = masterTableView.get_selectedItems()[0].get_itemIndex();
                        }

                        if (selectedItemIndex != editedIndex) {
                            masterTableView.clearSelectedItems();
                            masterTableView.get_dataItems()[editedIndex].set_selected(true);
                        }
                        document.getElementById("<%= lblSSNText.ClientID %>").innerHTML = masterTableView.get_dataItems()[editedIndex].get_dataItem()["fid_ssn"];
                        if (masterTableView.get_dataItems()[editedIndex].get_dataItem()["member_id"] != null) {
                            document.getElementById("<%= lblMemberIdText.ClientID %>").innerHTML = masterTableView.get_dataItems()[editedIndex].get_dataItem()["member_id"];
                    }
                    else {
                        document.getElementById("<%= lblMemberIdText.ClientID %>").innerHTML = "";
                        }
                        document.getElementById("<%= lblNameText.ClientID %>").innerHTML = masterTableView.get_dataItems()[editedIndex].get_dataItem()["empname"];
                        $find("<%= rcbStatus.ClientID %>").findItemByText(masterTableView.get_dataItems()[editedIndex].get_dataItem()["print_status"]).select();
                        var allowStatusChange = masterTableView.get_dataItems()[editedIndex].get_dataItem()["allowStatusChange"];
                        if (allowStatusChange == "N") {
                            $find("<%= rcbStatus.ClientID %>").disable();
                    }
                    else {
                        $find("<%= rcbStatus.ClientID %>").enable();
                        }
                        document.getElementById("<%= lblError.ClientID %>").innerHTML = masterTableView.get_dataItems()[editedIndex].get_dataItem()["error_type"];
                        document.getElementById("<%= lblGroupText.ClientID %>").innerHTML = masterTableView.get_dataItems()[editedIndex].get_dataItem()["grp_num"];
                        $find("<%= rcbEventWindow.ClientID %>").set_text(masterTableView.get_dataItems()[editedIndex].get_dataItem()["event_code"]);
                        $find("<%= rcbEventWindow.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["enr_trm_evt_id"]);
                        document.getElementById("<%= lblRelationshipText.ClientID %>").innerHTML = masterTableView.get_dataItems()[editedIndex].get_dataItem()["rel_code"];
                        $find("<%= rcbLetterWindow.ClientID %>").set_text(masterTableView.get_dataItems()[editedIndex].get_dataItem()["cbr_let_code"]);
                        $find("<%= rcbLetterWindow.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["cbr_let_id"]);
                        $find("<%= rdpEvtDate.ClientID %>").set_selectedDate(new Date(masterTableView.get_dataItems()[editedIndex].get_dataItem()["event_date"]));

                        document.getElementById("<%= lblSchDateWindow.ClientID %>").innerHTML = masterTableView.get_dataItems()[editedIndex].get_dataItem()["scheduled_date"];
                        $find("<%= rdpPrtDate.ClientID %>").set_selectedDate(masterTableView.get_dataItems()[editedIndex].get_dataItem()["printed_date"] == null ? null : new Date(masterTableView.get_dataItems()[editedIndex].get_dataItem()["printed_date"]));
                        $find("<%= rtbAddress1.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["address_1"]);
                        $find("<%= rtbAddress2.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["address_2"]);
                        $find("<%= rtbCity.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["city"]);
                        $find("<%= rcbStateText.ClientID %>").set_text(masterTableView.get_dataItems()[editedIndex].get_dataItem()["state"] == null ? "" : masterTableView.get_dataItems()[editedIndex].get_dataItem()["state"]);
                        $find("<%= rcbStateText.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["state"] == null ? "" : masterTableView.get_dataItems()[editedIndex].get_dataItem()["state"]);
                        $find("<%= rtbZip.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["zip"]);
                        document.getElementById("<%= lblCOBRAText.ClientID %>").innerHTML = masterTableView.get_dataItems()[editedIndex].get_dataItem()["cobra_plan"];
                        Page_ClientValidate("vgOutboundLettersEdit");
                        $find("<%= rwOutboundLettersEdit.ClientID %>").set_title("Edit COBRA Letters");
                        $find("<%= rcbStatus.ClientID %>").get_inputDomElement().focus();
                        $find("<%= rwOutboundLettersEdit.ClientID %>").show();
                    }
                    if (args.get_commandName() == "Delete") {
                        sender.get_masterTableView().clearSelectedItems();
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        if (confirm("Are you sure you want to delete this SSN - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fid_ssn") + "?")) {
                            $telerik.findElement($find("<%= rgOutboundLetters.ClientID %>").get_element(), "SelSelectCheckBox").checked = false;
                            PageMethods.ManageOutBoundLetters("DELETE", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("cbr_out_id"), "", "", "", "", "", "", "", "", "", "", ManageOutBoundLettersSuccess, ManageOutBoundLettersFailure);
                        }
                    }
                    return false;
                }

                function lbGetRecord_OnClientClick(sender) {
                    var rgOutboundLetters = $find("<%= rgOutboundLetters.ClientID %>");
                    var filterRow = $telerik.$(rgOutboundLetters.get_element()).find(".rgFilterRow");
                    var fid_ssn = $telerik.findElement(filterRow[0], "fid_ssn");
                    var rcbPrintStatusType = $telerik.findControl(filterRow[0], "rcbPrintStatusType");
                    var rcbGroup = $telerik.findControl(filterRow[0], "rcbGroup");
                    var PrintedDate = $telerik.findElement(filterRow[0], "printed_date");
                    var member_id = $telerik.findElement(filterRow[0], "member_id");

                    if ((rcbPrintStatusType.get_value() == "All") && (fid_ssn.value == "") && (rcbGroup.get_value() == "") && (member_id.value == "")) {
                        alert("Please select a Group or Enter the SSN or Member ID");
                    }

                    else if ((rcbPrintStatusType.get_value() == "P") && ((rcbGroup.get_value() == "") && (PrintedDate.value == ""))) {
                        alert("Please select a Group or Enter the Printed Date");
                    }

                    else {
                        $telerik.findElement($find("<%= rgOutboundLetters.ClientID %>").get_element(), "SelSelectCheckBox").checked = false;
                        BindOutBoundLetters();
                    }
                    return false;
                }

                function lbOfferedPlans_OnClientClick(sender) {
                    BindOfferedPlans(cbr_out_id_for_plans);
                    return false;
                }

                function lbEmployees_OnClientClick(sender) {
                    avoidRebind = "Y";
                    BindCobraCreateEmployees($find("<%= ucCobraGroup.ClientID %>" + "_rcbGroup").get_value());
                    return false;
                }

                function lbDependents_OnClientClick(sender) {
                    if ($find("<%= rgEmployees.ClientID %>").get_masterTableView().get_dataItems().length != 0)
                        BindCobraCreateDependants($find("<%= rgEmployees.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pty_id"));
                    return false;
                }

                function lbCovandRates_OnClientClick(sender) {
                    if ($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id") != "")
                            BindRates($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id"));
                    }
                    else {
                        BindEmptyRates();
                    }
                    return false;
                }

                function rgOutboundLetters_OnKeyDown(event) {
                    if (event.keyCode == 119) {
                        var rgOutboundLetters = $find("<%= rgOutboundLetters.ClientID %>");
                        var filterRow = $telerik.$(rgOutboundLetters.get_element()).find(".rgFilterRow");
                        var fid_ssn = $telerik.findElement(filterRow[0], "fid_ssn");
                        var rcbPrintStatusType = $telerik.findControl(filterRow[0], "rcbPrintStatusType");
                        var rcbGroup = $telerik.findControl(filterRow[0], "rcbGroup");
                        var PrintedDate = $telerik.findElement(filterRow[0], "printed_date");
                        var member_id = $telerik.findElement(filterRow[0], "member_id");

                        if ((rcbPrintStatusType.get_value() == "All") && (fid_ssn.value == "") && (rcbGroup.get_value() == "") && (member_id.value == "")) {
                            alert("Please select a Group or Enter the SSN or Member ID");
                            return false;
                        }

                        else if ((rcbPrintStatusType.get_value() == "P") && ((rcbGroup.get_value() == "") && (PrintedDate.value == ""))) {
                            alert("Please select a Group or Enter the Printed Date");
                        }

                        else {
                            document.activeElement.blur();
                            setTimeout(function () { BindOutBoundLetters() }, 50);
                        }
                    }
                }

                function rgOfferedPlans_OnKeyDown(event) {
                    if (event.keyCode == 119) {
                        document.activeElement.blur();
                        setTimeout(function () { BindOfferedPlans(cbr_out_id_for_plans); }, 50);
                    }
                }

                function rgEmployees_OnKeyDown(event) {
                    if (event.keyCode == 119) {
                        document.activeElement.blur();
                        avoidRebind = "Y";
                        setTimeout(function () { BindCobraCreateEmployees($find("<%= ucCobraGroup.ClientID %>" + "_rcbGroup").get_value()); }, 50);
                    }
                }

                function rgDependants_OnKeyDown(event) {
                    if (event.keyCode == 119) {
                        document.activeElement.blur();
                        setTimeout(function () {
                            if ($find("<%= rgEmployees.ClientID %>").get_masterTableView().get_dataItems().length != 0)
                                BindCobraCreateDependants($find("<%= rgEmployees.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pty_id"));
                        }, 50);
                    }
                }

                function rgCoverageRates_OnKeyDown(event) {
                    if (event.keyCode == 119) {
                        document.activeElement.blur();
                        setTimeout(function () {
                            if ($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                                if ($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id") != "")
                                    BindRates($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id"));
                                return false;
                            }
                            else {
                                BindEmptyRates();
                            }
                        }, 50);
                    }
                }

                function rgOutboundLetters_OnRowDataBound(sender, args) {
                    var masterTableView = sender.get_masterTableView();
                    if ($telerik.findElement($find("<%= rgOutboundLetters.ClientID %>").get_element(), "SelSelectCheckBox").checked) {
                        masterTableView.selectItem(args.get_item().get_element());
                    }

                    if (args.get_dataItem()["cbr_out_id"] == document.getElementById("<%= hfSelUpdatedOutboundLetters.ClientID %>").value && selFirstOutboundLetters == "Y") {
                        selFirstOutboundLetters = "N";
                        masterTableView.clearSelectedItems();
                        masterTableView.selectItem(args.get_item().get_element());
                    }
                    args.get_item().findControl("rtbItemSSN").set_value(args.get_dataItem()["fid_ssn"]);
                    args.get_item().findControl("rtbItemName").set_value(args.get_dataItem()["empname"]);
                    args.get_item().findControl("rtbItemGroup").set_value(args.get_dataItem()["grp_num"]);
                }

                function rgOfferedPlans_OnRowDataBound(sender, args) {
                    var masterTableView = sender.get_masterTableView();
                    if (args.get_dataItem()["cbr_ofr_id"] == document.getElementById("<%= hfSelUpdatedOfferedPlans.ClientID %>").value && selFirstOfferedPlans == "Y") {
                        selFirstOfferedPlans = "N";
                        masterTableView.clearSelectedItems();
                        masterTableView.selectItem(args.get_item().get_element());
                    }
                }

                function rgCoverageRates_OnRowDataBound(sender, args) {
                    var masterTableView = sender.get_masterTableView();
                    if (args.get_dataItem()["cbr_rte_id"] == document.getElementById("<%= hfSelUpdatedRates.ClientID %>").value && selFirstRates == "Y") {
                        selFirstRates = "N";
                        masterTableView.clearSelectedItems();
                        masterTableView.selectItem(args.get_item().get_element());
                    }
                }

                function lnkCbrClearFilter_OnClientClick(sender) {
                    $telerik.findElement($find("<%= rgOutboundLetters.ClientID %>").get_element(), "SelSelectCheckBox").checked = false;
                    clearFilterOutboundLetters();
                    filterFuncOutboundLetters();
                    BindOutBoundLetters();
                    return false;
                }

                function clearFilterCoupons() {
                    var grid = $find("<%= rgCoupons.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    grid.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "start_date").value = "";
                    $telerik.findElement(filterRow[0], "end_date").value = "";
                    $telerik.findElement(filterRow[0], "period_rate").value = "";
                    $telerik.findElement(filterRow[0], "last_update_date").value = "";
                    $telerik.findElement(filterRow[0], "last_updated_by").value = "";
                    return false;
                }

                function filterFuncCoupons() {
                    var rgCoupons = $find("<%= rgCoupons.ClientID %>");
                    rgCoupons.get_masterTableView().getColumnByUniqueName("start_date").set_filterFunction("EqualTo");
                    rgCoupons.get_masterTableView().getColumnByUniqueName("end_date").set_filterFunction("EqualTo");
                    rgCoupons.get_masterTableView().getColumnByUniqueName("period_rate").set_filterFunction("EqualTo");
                    rgCoupons.get_masterTableView().getColumnByUniqueName("last_update_date").set_filterFunction("EqualTo");
                    rgCoupons.get_masterTableView().getColumnByUniqueName("last_updated_by").set_filterFunction("EqualTo");
                    return false;
                }

                function clearFilterOutboundLetters() {
                    var grid = $find("<%= rgOutboundLetters.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    grid.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "fid_ssn").value = "";
                    $telerik.findElement(filterRow[0], "empname").value = "";

                    var rcbPrintStatusType = $telerik.findControl(filterRow[0], "rcbPrintStatusType");
                    if (rcbPrintStatusType.get_text() != "INCOMPLETE")
                        rcbPrintStatusType.findItemByText("INCOMPLETE").select();

                    var rcbGroup = $telerik.findControl(filterRow[0], "rcbGroup");
                    rcbGroup.clearItems();
                    rcbGroup.clearSelection();

                    var rcbEvents = $telerik.findControl(filterRow[0], "rcbEvents");
                    rcbEvents.clearItems();
                    rcbEvents.clearSelection();

                    var rcbLetter = $telerik.findControl(filterRow[0], "rcbLetter");
                    rcbLetter.clearItems();
                    rcbLetter.clearSelection();

                    $telerik.findElement(filterRow[0], "member_id").value = "";
                    $telerik.findElement(filterRow[0], "event_date").value = "";
                    $telerik.findElement(filterRow[0], "scheduled_date").value = "";
                    $telerik.findElement(filterRow[0], "printed_date").value = "";
                    $telerik.findElement(filterRow[0], "address_1").value = "";
                    $telerik.findElement(filterRow[0], "address_2").value = "";
                    $telerik.findElement(filterRow[0], "city").value = "";
                    $telerik.findElement(filterRow[0], "state").value = "";
                    $telerik.findElement(filterRow[0], "zip").value = "";

                    var rcbcobra_plan = $telerik.findControl(filterRow[0], "rcbCobraPlan");
                    if (rcbcobra_plan.get_text() != "All")
                        rcbcobra_plan.findItemByText("All").select();

                    return false;
                }

                function filterFuncOutboundLetters() {
                    var rgOutboundLetters = $find("<%= rgOutboundLetters.ClientID %>");
                    rgOutboundLetters.get_masterTableView().getColumnByUniqueName("fid_ssn").set_filterFunction("StartsWith");
                    rgOutboundLetters.get_masterTableView().getColumnByUniqueName("member_id").set_filterFunction("StartsWith");
                    rgOutboundLetters.get_masterTableView().getColumnByUniqueName("empname").set_filterFunction("StartsWith");
                    rgOutboundLetters.get_masterTableView().getColumnByUniqueName("event_date").set_filterFunction("EqualTo");
                    rgOutboundLetters.get_masterTableView().getColumnByUniqueName("scheduled_date").set_filterFunction("EqualTo");
                    rgOutboundLetters.get_masterTableView().getColumnByUniqueName("printed_date").set_filterFunction("EqualTo");
                    rgOutboundLetters.get_masterTableView().getColumnByUniqueName("address_1").set_filterFunction("StartsWith");
                    rgOutboundLetters.get_masterTableView().getColumnByUniqueName("address_2").set_filterFunction("StartsWith");
                    rgOutboundLetters.get_masterTableView().getColumnByUniqueName("city").set_filterFunction("StartsWith");
                    rgOutboundLetters.get_masterTableView().getColumnByUniqueName("state").set_filterFunction("StartsWith");
                    rgOutboundLetters.get_masterTableView().getColumnByUniqueName("zip").set_filterFunction("StartsWith");
                    rgOutboundLetters.get_masterTableView().getColumnByUniqueName("cobra_plan").set_filterFunction("StartsWith");
                    return false;
                }

                function imgRefresh_OnClientClick(sender) {
                    $telerik.findElement($find("<%= rgOutboundLetters.ClientID %>").get_element(), "SelSelectCheckBox").checked = false;
                    BindOutBoundLetters();
                    return false;
                }

                function rbSaveOutboundLetters_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgOutboundLettersEdit")) {
                        args.set_cancel(true);
                        return false;
                    }
                    if (modeOutboutLetters == "Edit") {
                        selFirstOutboundLetters = "Y";
                        document.getElementById("<%= hfSelUpdatedOutboundLetters.ClientID %>").value = $find("<%= rgOutboundLetters.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_out_id");
                        $find("<%= ralpCobraLetters.ClientID %>").show("<%= rwOutboundLettersEdit.ClientID %>_C");
                        PageMethods.ManageOutBoundLetters("UPDATE", $find("<%= rgOutboundLetters.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_out_id"), $find("<%= rcbStatus.ClientID %>").get_value(), $find("<%= rcbEventWindow.ClientID %>").get_value(), $find("<%= rcbLetterWindow.ClientID %>").get_value(), $find("<%= rdpEvtDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy"), $find("<%= rdpPrtDate.ClientID %>").get_selectedDate() != null ? $find("<%= rdpPrtDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") : "", $find("<%= rtbAddress1.ClientID %>").get_value(), $find("<%= rtbAddress2.ClientID %>").get_value(), $find("<%= rtbCity.ClientID %>").get_value(), $find("<%= rcbStateText.ClientID %>").get_value(), $find("<%= rtbZip.ClientID %>").get_value(), ManageOutBoundLettersSuccess, ManageOutBoundLettersFailure);
                    }
                    return false;
                }

                function ManageOutBoundLettersSuccess(retList) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwOutboundLettersEdit.ClientID %>_C");
                    if (retList.split("|")[0] == "SUCCESS") {
                        $find("<%= rwOutboundLettersEdit.ClientID %>").close();
                    document.getElementById("<%= hfSelUpdatedOutboundLetters.ClientID %>").value = retList.split("|")[1];
                        BindOutBoundLetters();
                    }
                    else {
                        alert(retList.split("|")[1]);
                    }
                    return false;
                }

                function ManageOutBoundLettersFailure(result) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwOutboundLettersEdit.ClientID %>_C");
                    alert(result.get_message());
                    return false;
                }

                function rbCancelOutboundLetters_OnClientClicked(sender, args) {

                    var rcbEventWindow = $find("<%= rcbEventWindow.ClientID %>");
                    var rcbLetterWindow = $find("<%= rcbLetterWindow.ClientID %>");
                    var rcbStateText = $find("<%= rcbStateText.ClientID %>");

                    rcbEventWindow.clearSelection();
                    rcbEventWindow.clearItems();
                    rcbLetterWindow.clearSelection();
                    rcbLetterWindow.clearItems();
                    rcbStateText.clearSelection();
                    rcbStateText.clearItems();
                    $find("<%= rwOutboundLettersEdit.ClientID %>").close();
                    return false;
                }

                function rcbEventWindowOnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearItems;
                        sender.clearSelection();
                    }
                    return false;
                }

                function rwOutboundLettersEdit_OnClientClose(sender, args) {
                    var rcbEventWindow = $find("<%= rcbEventWindow.ClientID %>");
                    var rcbLetterWindow = $find("<%= rcbLetterWindow.ClientID %>");
                    var rcbStateText = $find("<%= rcbStateText.ClientID %>");
                    rcbEventWindow.clearSelection();
                    rcbEventWindow.clearItems();
                    rcbLetterWindow.clearSelection();
                    rcbLetterWindow.clearItems();
                    rcbStateText.clearSelection();
                    rcbStateText.clearItems();
                    $find("<%= rwOutboundLettersEdit.ClientID %>").close();
                }

                function rwOutboundLettersEdit_OnClientShow(sender, args) {
                    $find("<%= rcbStatus.ClientID %>").get_inputDomElement().focus();
                }

                function rwOfferedPlansEdit_OnClientShow(sender, args) {
                    $find("<%= rdpEffDateOffPlanWind.ClientID%>").get_dateInput().focus();
                }

                function rwRatesEdit_OnClientShow(sender, args) {
                    $find("<%= rcbRateRatesWind.ClientID %>").get_inputDomElement().focus();
                }

                function rwCouponEdit_OnClientShow(sender, args) {
                    $find("<%= rdpStartDateCouponEdit.ClientID%>").get_dateInput().focus();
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

                function rcbStatus_OnClientDropDownClosed(sender, args) {
                    Page_ClientValidate("vgOutboundLettersEdit");
                }

                function rcbStatus_OnclientSelectedIndexChanged(sender, args) {
                    Page_ClientValidate("vgOutboundLettersEdit");
                    if (document.getElementById("<%= lblError.ClientID %>").innerHTML == "WARN") {
                        var status = $find("<%= rgOutboundLetters.ClientID %>").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["print_status"];
                        if (status != sender.get_text()) {
                            if (confirm("Warning(s) exist. Are you sure you want to continue?")) {
                            }
                            else {
                                $find("<%= rcbStatus.ClientID %>").set_text(status);
                                return false;
                            }
                        }
                    }
                }

                function cvLetterWindow_ClientValidationFunction(sender, args) {
                    var rcbLetterWindow = $find(sender.id.replace("cvLetterWindow", "rcbLetterWindow"));
                    if (rcbLetterWindow.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rcbLetterWindow_OnClientDropDownClosed(sender, args) {
                    Page_ClientValidate("vgOutboundLettersEdit");
                }

                function rcbLetterWindow_OnclientSelectedIndexChanged(sender, args) {
                    Page_ClientValidate("vgOutboundLettersEdit");
                }


                function cvEventWindow_ClientValidationFunction(sender, args) {
                    var rcbEventWindow = $find(sender.id.replace("cvEventWindow", "rcbEventWindow"));
                    if (rcbEventWindow.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rcbEventWindow_OnClientDropDownClosed(sender, args) {
                    Page_ClientValidate("vgOutboundLettersEdit");
                }

                function rcbEventWindow_OnClientSelectedIndexChanged(sender, args) {
                    Page_ClientValidate("vgOutboundLettersEdit");
                }

                function BindRates(cbr_ofr_id) {
                    var rgCoverageRates = $find("<%= rgCoverageRates.ClientID %>");
                    var masterTableView = rgCoverageRates.get_masterTableView();
                    var filterRow = $telerik.$(rgCoverageRates.get_element()).find(".rgFilterRow");
                    if (masterTableView != null && cbr_ofr_id != "") {
                        $find("<%= ralpCobraLetters.ClientID %>").show("<%= tblCobraLetters.ClientID %>");
                        PageMethods.GetRates(cbr_ofr_id, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetRatesSuccess, GetRatesFailure);
                    }
                    return false;
                }

                function GetRatesSuccess(retList) {
                    var masterTableView = $find("<%= rgCoverageRates.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();

                            if (document.getElementById("<%= hfSelUpdatedRates.ClientID %>").value != "")
                            document.getElementById("<%= hfSelUpdatedRates.ClientID %>").value = ""

                        if (selFirstRates == "Y") {
                            masterTableView.clearSelectedItems();
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                    }

                    else {
                        $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyRates();
                    }
                    selFirstRates = "Y";
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                    rgOutboundLetters_OnGridCreated($find("<%= rgOutboundLetters.ClientID %>"), "");
                    return false;
                }

                function GetRatesFailure(result) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                    alert(result.get_message());
                    return false;
                }



                function rgOfferedPlans_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var editedIndex = args.get_commandArgument();
                    var selectedItemIndex = "";
                    var masterTableView = sender.get_masterTableView();
                    if (args.get_commandName() == "Sort") {
                        BindOfferedPlans(cbr_out_id_for_plans);
                        return false;
                    }
                    if (args.get_commandName() == "Edit") {
                        if (masterTableView.get_selectedItems().length > 0) {
                            selectedItemIndex = masterTableView.get_selectedItems()[0].get_itemIndex();
                        }

                        if (selectedItemIndex != editedIndex) {
                            masterTableView.clearSelectedItems();
                            masterTableView.get_dataItems()[editedIndex].set_selected(true);
                        }
                        document.getElementById("<%= lblPlanOffPlanWindText.ClientID %>").innerHTML = masterTableView.get_dataItems()[editedIndex].get_dataItem()["plan_num"];
                        document.getElementById("<%= lblCoverageOffPlanWindText.ClientID %>").innerHTML = masterTableView.get_dataItems()[editedIndex].get_dataItem()["cvg_typ_code"];
                        $find("<%= rdpEffDateOffPlanWind.ClientID %>").set_selectedDate(new Date(masterTableView.get_dataItems()[editedIndex].get_dataItem()["eff_date"]));
                        $find("<%= rdpTermDateOffPlanWind.ClientID %>").set_selectedDate(new Date(masterTableView.get_dataItems()[editedIndex].get_dataItem()["term_date"]));
                        document.getElementById("<%= cbCobraFlagOffPlanWind.ClientID %>").checked = masterTableView.get_dataItems()[editedIndex].get_dataItem()["cobra_flag"];
                        document.getElementById("<%= lblLocationOffPlanWindText.ClientID %>").innerHTML = masterTableView.get_dataItems()[editedIndex].get_dataItem()["rep_loc_code"];
                        document.getElementById("<%= cbCobraFlagOffPlanWind.ClientID %>").disabled = true;
                        $find("<%= rwOfferedPlansEdit.ClientID %>").set_title("Edit Offered Plans");
                        $find("<%= rwOfferedPlansEdit.ClientID %>").show();
                    }
                    if (args.get_commandName() == "Delete") {
                        sender.get_masterTableView().clearSelectedItems();
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        if (confirm("Are you sure you want to delete this Plan - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("plan_num") + "?")) {
                            PageMethods.ManageOfferedPlans("DELETE", $find("<%= rgOfferedPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id"), "", "", ManageOfferedPlansSuccess, ManageOfferedPlansFailure);
                        }
                    }
                }

                function rbSaveOfferedPlans_OnClientClicking(sender, args) {

                    if (!Page_ClientValidate("vgOfferedPlansEdit")) {
                        args.set_cancel(true);
                        return false;
                    }
                    else {
                        selFirstOfferedPlans = "Y";
                        document.getElementById("<%= hfSelUpdatedOfferedPlans.ClientID %>").value = $find("<%= rgOfferedPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id");
                        var effDate = ($find("<%= rdpEffDateOffPlanWind.ClientID %>").get_selectedDate() != null ? $find("<%= rdpEffDateOffPlanWind.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") : "");
                        var termDate = ($find("<%= rdpTermDateOffPlanWind.ClientID %>").get_selectedDate() != null ? $find("<%= rdpTermDateOffPlanWind.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") : "");
                        $find("<%= ralpCobraLetters.ClientID %>").show("<%= rwOfferedPlansEdit.ClientID %>_C");
                        PageMethods.ManageOfferedPlans("UPDATE", $find("<%= rgOfferedPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id"), effDate, termDate, ManageOfferedPlansSuccess, ManageOfferedPlansFailure);
                    }
                    return false;
                }

                function rbSaveCouponEdit_OnClientClicking(sender, args) {

                    if (!Page_ClientValidate("vgCouponEdit")) {
                        args.set_cancel(true);
                        return false;
                    }
                    else {
                        if (modeCoupon == "Edit") {
                            selFirstCoupons = "Y";
                            document.getElementById("<%= hfSelUpdatedCoupons.ClientID %>").value = $find("<%= rgCoupons.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_cpn_id");
                            $find("<%= ralpCobraLetters.ClientID %>").show("<%= rwCouponEdit.ClientID %>_C");
                            PageMethods.ManageCoupons("UPDATE", $find("<%= rgCoupons.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_cpn_id"), $find("<%= rgOfferedPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id"), $find("<%= rdpStartDateCouponEdit.ClientID %>").get_selectedDate().format("dd-MMM-yyyy"), $find("<%= rdpEndDateCouponEdit.ClientID %>").get_selectedDate().format("dd-MMM-yyyy"), $find("<%= rntbRateCouponEdit.ClientID %>").get_value(), ManageCouponsSuccess, ManageCouponsFailure);
                        }
                        else {
                            selFirstCoupons = "Y";
                            document.getElementById("<%= hfSelUpdatedCoupons.ClientID %>").value = "";
                            $find("<%= ralpCobraLetters.ClientID %>").show("<%= rwCouponEdit.ClientID %>_C");
                            PageMethods.ManageCoupons("INSERT", "", $find("<%= rgOfferedPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id"), $find("<%= rdpStartDateCouponEdit.ClientID %>").get_selectedDate().format("dd-MMM-yyyy"), $find("<%= rdpEndDateCouponEdit.ClientID %>").get_selectedDate().format("dd-MMM-yyyy"), $find("<%= rntbRateCouponEdit.ClientID %>").get_value(), ManageCouponsSuccess, ManageCouponsFailure);
                        }
                    }
                    return false;
                }

                function ManageCouponsSuccess(retList) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwCouponEdit.ClientID %>_C");
                    if (retList.split("|")[0] == "SUCCESS") {
                        $find("<%= rwCouponEdit.ClientID %>").close();
                    document.getElementById("<%= hfSelUpdatedCoupons.ClientID %>").value = retList.split("|")[1];
                        BindCobraCoupons();
                    }
                    else {
                        alert(retList.split("|")[1]);
                    }
                    return false;
                }

                function ManageCouponsFailure(result) {
                    find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwCouponEdit.ClientID %>_C");
                    alert(result.get_message());
                    return false;
                }

                function ManageOfferedPlansSuccess(retList) {
                    if (retList.split("|")[0] == "SUCCESS") {
                        $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwOfferedPlansEdit.ClientID %>_C");
                        $find("<%= rwOfferedPlansEdit.ClientID %>").close();
                        document.getElementById("<%= hfSelUpdatedOfferedPlans.ClientID %>").value = retList.split("|")[1];
                        BindOfferedPlans(cbr_out_id_for_plans);
                    }
                    else {
                        $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwOfferedPlansEdit.ClientID %>_C");
                        alert(retList.split("|")[1]);
                    }
                    return false;
                }

                function ManageOfferedPlansFailure(result) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwOfferedPlansEdit.ClientID %>_C");
                    alert(result.get_message());
                    return false;
                }

                function rbCancelOfferedPlans_OnClientClicked(sender, args) {
                    $find("<%= rwOfferedPlansEdit.ClientID %>").close();
                    return false;
                }

                function rbCancelCouponEdit_OnClientClicked(sender, args) {
                    $find("<%= rwCouponEdit.ClientID %>").close();
                    return false;
                }


                function rbSaveRatesWind_OnClientClicking(sender, args) {

                    if (!Page_ClientValidate("vgRatesEdit")) {
                        args.set_cancel(true);
                        return false;
                    }
                    else {
                        selFirstRates = "Y";
                        document.getElementById("<%= hfSelUpdatedRates.ClientID %>").value = $find("<%= rgCoverageRates.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_rte_id");
                        var rate = $find("<%= rcbRateRatesWind.ClientID %>").get_text();
                        var disp_order = $find("<%= rntbOrderRatesWind.ClientID %>").get_value();
                        if (rate != "" && disp_order != "") {
                            $find("<%= ralpCobraLetters.ClientID %>").show("<%= rwRatesEdit.ClientID %>_C");
                        PageMethods.ManageRates("UPDATE", $find("<%= rgCoverageRates.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_rte_id"), rate, disp_order, ManageRatesSuccess, ManageRatesFailure);
                        }
                    }
                    return false;
                }

                function ManageRatesSuccess(retList) {
                    if (retList.split("|")[0] == "SUCCESS") {
                        $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwRatesEdit.ClientID %>_C");
                        $find("<%= rwRatesEdit.ClientID %>").close();
                        document.getElementById("<%= hfSelUpdatedRates.ClientID %>").value = retList.split("|")[1];
                        BindRates($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id"));
                    }
                    else {
                        $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwRatesEdit.ClientID %>_C");
                        alert(retList.split("|")[1]);
                    }
                    return false;
                }

                function ManageRatesFailure(result) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwRatesEdit.ClientID %>_C");
                    alert(result.get_message());
                    return false;
                }

                function rbCancelRatesWind_OnClientClicked(sender, args) {
                    $find("<%= rwRatesEdit.ClientID %>").close();
                    return false;
                }


                function rgCoverageRates_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var editedIndex = args.get_commandArgument();
                    var selectedItemIndex = "";
                    var masterTableView = sender.get_masterTableView();
                    if (args.get_commandName() == "Sort") {
                        if ($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id") != "")
                                BindRates($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id"));
                            return false;
                        }
                        else {
                            BindEmptyRates();
                        }
                    }
                    if (args.get_commandName() == "Edit") {
                        if (masterTableView.get_selectedItems().length > 0) {
                            selectedItemIndex = masterTableView.get_selectedItems()[0].get_itemIndex();
                        }

                        if (selectedItemIndex != editedIndex) {
                            masterTableView.clearSelectedItems();
                            masterTableView.get_dataItems()[editedIndex].set_selected(true);
                        }
                        document.getElementById("<%= lblCoverageRatesWindText.ClientID %>").innerHTML = masterTableView.get_dataItems()[editedIndex].get_dataItem()["cvg_typ_code"];
                    $find("<%= rcbRateRatesWind.ClientID %>").set_text(masterTableView.get_dataItems()[editedIndex].get_dataItem()["rate"]);
                    $find("<%= rcbRateRatesWind.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["rate"]);
                    $find("<%= rntbOrderRatesWind.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["disp_order"]);
                    document.getElementById("<%= hfCvgTypId.ClientID %>").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("cvg_typ_id");


                    $find("<%= rwRatesEdit.ClientID %>").set_title("Edit Coverages and Rates");
                    Page_ClientValidate("vgRatesEdit");
                    $find("<%= rwRatesEdit.ClientID %>").show();
                    }
                    if (args.get_commandName() == "Delete") {
                        sender.get_masterTableView().clearSelectedItems();
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        if (confirm("Are you sure you want to delete this Coverage - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("cvg_typ_code") + "?")) {
                            PageMethods.ManageRates("DELETE", $find("<%= rgCoverageRates.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_rte_id"), "", "", ManageRatesSuccess, ManageRatesFailure);
                        }
                    }
                    return false;
                }

                function BindOfferedPlans(cbr_out_id) {
                    var rgOfferedPlans = $find("<%= rgOfferedPlans.ClientID %>");
                    var masterTableView = rgOfferedPlans.get_masterTableView();
                    var filterRow = $telerik.$(rgOfferedPlans.get_element()).find(".rgFilterRow");
                    if (masterTableView != null) {
                        $find("<%= ralpCobraLetters.ClientID %>").show("<%= tblCobraLetters.ClientID %>");
                        PageMethods.GetOfferedPlans(cbr_out_id, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetOfferedPlansSuccess, GetOfferedPlansFailure);
                    }
                    return false;
                }

                function GetOfferedPlansSuccess(retList) {
                    var masterTableView = $find("<%= rgOfferedPlans.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();

                            if (document.getElementById("<%= hfSelUpdatedOfferedPlans.ClientID %>").value != "")
                            document.getElementById("<%= hfSelUpdatedOfferedPlans.ClientID %>").value = ""

                        if (selFirstOfferedPlans == "Y") {
                            masterTableView.clearSelectedItems();
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                    }

                    else {
                        $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyOfferedPlans();
                    }
                    selFirstOfferedPlans = "Y"
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                    rgOutboundLetters_OnGridCreated($find("<%= rgOutboundLetters.ClientID %>"), "");
                    return false;
                }

                function GetOfferedPlansFailure(result) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function lnkOffPlansShowFilter_OnClientClick(sender, args) {
                    var rgOfferedPlans = $find("<%= rgOfferedPlans.ClientID %>");
                    if (sender.innerHTML == "Show Filter") {
                        sender.innerHTML = "Hide Filter";
                        rgOfferedPlans.get_masterTableView().showFilterItem();
                        $telerik.findElement(rgOfferedPlans.get_element(), "lnkOffPlansClearFilter").style.display = "";
                        rgOutboundLetters_OnGridCreated($find("<%= rgOutboundLetters.ClientID %>"), "");
                    }
                    else {
                        sender.innerHTML = "Show Filter";
                        rgOfferedPlans.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgOfferedPlans.get_element(), "lnkOffPlansClearFilter").style.display = "none";
                        clearFilterOfferedPlan();
                        filterFunctionOfferedPlan();
                        BindOfferedPlans(cbr_out_id_for_plans);
                    }
                    return false;
                }

                function imgRefreshOfferedPlans_OnClientClick(sender, args) {
                    BindOfferedPlans(cbr_out_id_for_plans);
                    return false;
                }


                function lnkCovandRatesShowFilter_OnClientClick(sender, args) {
                    var rgCoverageRates = $find("<%= rgCoverageRates.ClientID %>");
                    if (sender.innerHTML == "Show Filter") {
                        sender.innerHTML = "Hide Filter";
                        rgCoverageRates.get_masterTableView().showFilterItem();
                        $telerik.findElement(rgCoverageRates.get_element(), "lnkCovandRatesClearFilter").style.display = "";
                        rgOutboundLetters_OnGridCreated($find("<%= rgOutboundLetters.ClientID %>"), "");
                }
                else {
                    sender.innerHTML = "Show Filter";
                    rgCoverageRates.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgCoverageRates.get_element(), "lnkCovandRatesClearFilter").style.display = "none";
                    clearFilterRates();
                    filterFunctionRates();
                    if ($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id") != "")
                            BindRates($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id"));
                        }
                        else {
                            BindEmptyRates();
                        }
                    }
                    return false;
                }

                function lnkCovandRatesClearFilter_OnClientClick(sender, args) {
                    clearFilterRates();
                    filterFunctionRates();
                    if ($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id") != "") {
                            BindRates($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id"));
                        }
                    }
                    else {
                        BindEmptyRates();
                    }
                    return false;
                }

                function imgRefreshCoupon_OnClientClick(sender) {
                    BindCobraCoupons();
                    return false;
                }

                function lnkCoupShowFilter_lnkCoupShowFilter(sender) {
                    var rgCoupons = $find("<%= rgCoupons.ClientID %>");
                    if (sender.innerHTML == "Show Filter") {
                        sender.innerHTML = "Hide Filter";
                        rgCoupons.get_masterTableView().showFilterItem();
                        $telerik.findElement(rgCoupons.get_element(), "lnkCoupClearFilter").style.display = "";
                    }
                    else {
                        sender.innerHTML = "Show Filter";
                        rgCoupons.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgCoupons.get_element(), "lnkCoupClearFilter").style.display = "none";
                        clearFilterCoupons();
                        filterFuncCoupons();
                        BindCobraCoupons();
                    }
                    rgCoupons_OnGridCreated($find("<%= rgCoupons.ClientID %>"), "");
                    return false;
                }

                function rgCoupons_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var editedIndex = args.get_commandArgument();
                    var selectedItemIndex = "";
                    var masterTableView = sender.get_masterTableView();

                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        BindCobraCoupons();
                    }

                    if (args.get_commandName() == "Edit") {
                        modeCoupon = "Edit";
                        if (masterTableView.get_selectedItems().length > 0) {
                            selectedItemIndex = masterTableView.get_selectedItems()[0].get_itemIndex();
                        }

                        if (selectedItemIndex != editedIndex) {
                            masterTableView.clearSelectedItems();
                            masterTableView.get_dataItems()[editedIndex].set_selected(true);
                        }
                        $find("<%= rdpStartDateCouponEdit.ClientID %>").set_selectedDate(masterTableView.get_dataItems()[editedIndex].get_dataItem()["start_date"] == null ? null : new Date(masterTableView.get_dataItems()[editedIndex].get_dataItem()["start_date"]));
                        $find("<%= rdpEndDateCouponEdit.ClientID %>").set_selectedDate(masterTableView.get_dataItems()[editedIndex].get_dataItem()["end_date"] == null ? null : new Date(masterTableView.get_dataItems()[editedIndex].get_dataItem()["end_date"]));
                        $find("<%= rntbRateCouponEdit.ClientID %>").set_value(masterTableView.get_dataItems()[editedIndex].get_dataItem()["period_rate"]);
                        document.getElementById("<%= lblPrintedDateCouponEditValue.ClientID %>").innerHTML = print_date_for_coupon != null ? print_date_for_coupon : "";
                        document.getElementById("<%= lblUpdatedDateCouponEditValue.ClientID %>").innerHTML = masterTableView.get_dataItems()[editedIndex].get_dataItem()["last_update_date"];
                        document.getElementById("<%= lblUpdatedByCouponEditValue.ClientID %>").innerHTML = masterTableView.get_dataItems()[editedIndex].get_dataItem()["last_updated_by"];
                        $find("<%= rwCouponEdit.ClientID %>").set_title("Edit Coupon");
                        Page_ClientValidate("vgCouponEdit");
                        $find("<%= rwCouponEdit.ClientID %>").show();
                    }
                    if (args.get_commandName() == "Delete") {
                        sender.get_masterTableView().clearSelectedItems();
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        if (confirm("Are you sure you want to delete this Coupon Updated by the user - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("last_updated_by") + "?")) {
                            $find("<%= ralpCobraLetters.ClientID %>").show("<%= rwCouponEdit.ClientID %>_C");
                        PageMethods.ManageCoupons("DELETE", $find("<%= rgCoupons.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_cpn_id"), "", "", "", "", ManageCouponsSuccess, ManageCouponsFailure);
                        }
                    }
                    return false;
                }

                function rgCoupons_OnRowDataBound(sender, args) {
                    if (print_date_for_coupon != null)
                        $telerik.findElement(document, "lblPrintedDateCoupon").innerHTML = print_date_for_coupon;
                    else
                        $telerik.findElement(document, "lblPrintedDateCoupon").innerHTML = "";

                    if (document.getElementById("<%= hfCouponAccressCount.ClientID %>").value > 0)
                        sender.get_masterTableView().getColumnByUniqueName("CouponsEditCmdClmn").Display = true;
                    else
                        sender.get_masterTableView().getColumnByUniqueName("CouponsEditCmdClmn").Display = false;

                    if ($find("<%= rgOutboundLetters.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("print_status") == "INCOMPLETE")
                        sender.get_masterTableView().getColumnByUniqueName("CouponDelcmdClmn").Display = true;
                    else
                        sender.get_masterTableView().getColumnByUniqueName("CouponDelcmdClmn").Display = false;

                    var masterTableView = sender.get_masterTableView();
                    if (args.get_dataItem()["pln_cpn_id"] == document.getElementById("<%= hfSelUpdatedCoupons.ClientID %>").value && selFirstCoupons == "Y") {
                        selFirstCoupons = "N";
                        masterTableView.clearSelectedItems();
                        masterTableView.selectItem(args.get_item().get_element());
                    }

                }

                function lnkCoupClearFilter_lnkCoupClearFilter(sender) {
                    clearFilterCoupons();
                    filterFuncCoupons();
                    BindCobraCoupons();
                    return false;
                }

                function lnkAddCoupCmdItmTxt_OnClientClick(sender) {
                    modeCoupon = "Insert";
                    $find("<%= rdpStartDateCouponEdit.ClientID %>").set_selectedDate(null);
                    $find("<%= rdpEndDateCouponEdit.ClientID %>").set_selectedDate(null);
                    $find("<%= rntbRateCouponEdit.ClientID %>").set_value(0.00);
                    document.getElementById("<%= lblPrintedDateCouponEditValue.ClientID %>").innerHTML = print_date_for_coupon != null ? print_date_for_coupon : "";
                    document.getElementById("<%= lblUpdatedDateCouponEditValue.ClientID %>").innerHTML = "";
                    document.getElementById("<%= lblUpdatedByCouponEditValue.ClientID %>").innerHTML = "";
                    $find("<%= rwCouponEdit.ClientID %>").set_title("Add Coupon");
                    Page_ClientValidate("vgCouponEdit");
                    $find("<%= rwCouponEdit.ClientID %>").show();
                    return false;
                }

                function lnkOffPlansClearFilter_OnClientClick(sender, args) {
                    clearFilterOfferedPlan();
                    filterFunctionOfferedPlan();
                    BindOfferedPlans(cbr_out_id_for_plans);
                    return false;
                }

                function imgRefreshCovandRates_lnkCovandRatesClearFilter(sender, args) {
                    if ($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id") != "") {
                            BindRates($find("<%=  rgOfferedPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id"));
                            return false;
                        }
                    }
                    else {
                        BindEmptyRates();
                    }
                    return false;
                }

                function clearFilterOfferedPlan() {
                    var rgOfferedPlans = $find("<%= rgOfferedPlans.ClientID %>");
                    var filterRow = $telerik.$(rgOfferedPlans.get_element()).find(".rgFilterRow");
                    rgOfferedPlans.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "plan_num").value = "";
                    $telerik.findElement(filterRow[0], "eff_date").value = "";
                    $telerik.findElement(filterRow[0], "term_date").value = "";
                    var rcbCobra = $telerik.findControl(filterRow[0], "rcbCobra")
                    if (rcbCobra.get_value() != "All") {
                        rcbCobra.findItemByText("All").select();
                    }
                    $telerik.findElement(filterRow[0], "rep_loc_code").value = "";
                    return false;
                }

                function filterFunctionOfferedPlan() {
                    var rgOfferedPlans = $find("<%= rgOfferedPlans.ClientID %>");
                    rgOfferedPlans.get_masterTableView().getColumnByUniqueName("plan_num").set_filterFunction("StartsWith");
                    rgOfferedPlans.get_masterTableView().getColumnByUniqueName("eff_date").set_filterFunction("EqualTo");
                    rgOfferedPlans.get_masterTableView().getColumnByUniqueName("term_date").set_filterFunction("EqualTo");
                    rgOfferedPlans.get_masterTableView().getColumnByUniqueName("rep_loc_code").set_filterFunction("StartsWith");
                    return false;
                }

                function rgOfferedPlans_OnRowSelected(sender, args) {
                    if (args.get_itemIndexHierarchical() > -1) {
                        if (sender.get_masterTableView().get_dataItems().length != 0) {
                            if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id") != "") {
                                document.getElementById("<%= hfPlnId.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("pln_id");
                                document.getElementById("<%= hfRepLocId.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("rep_loc_id");
                                BindRates(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("cbr_ofr_id"));
                            }
                        }
                        else
                            BindEmptyRates()
                    }
                    return false;
                }

                function clearFilterRates() {
                    var rgCoverageRates = $find("<%= rgCoverageRates.ClientID %>");
                    var filterRow = $telerik.$(rgCoverageRates.get_element()).find(".rgFilterRow");
                    rgCoverageRates.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "cvg_typ_code").value = "";
                    $telerik.findElement(filterRow[0], "rate").value = "";
                    $telerik.findElement(filterRow[0], "disp_order").value = "";
                    return false;
                }

                function filterFunctionRates() {
                    var rgCoverageRates = $find("<%= rgCoverageRates.ClientID %>");
                    rgCoverageRates.get_masterTableView().getColumnByUniqueName("cvg_typ_code").set_filterFunction("StartsWith");
                    rgCoverageRates.get_masterTableView().getColumnByUniqueName("rate").set_filterFunction("EqualTo");
                    rgCoverageRates.get_masterTableView().getColumnByUniqueName("disp_order").set_filterFunction("EqualTo");
                    return false;
                }

                function rbPrint_OnClientClicking(sender, args) {
                    var cbr_out_id_list_print = "";
                    var rgOutboundLetters = $find("<%= rgOutboundLetters.ClientID %>");
                    var masterTableView = $find("<%= rgOutboundLetters.ClientID %>").get_masterTableView();
                    var filterRow = $telerik.$(rgOutboundLetters.get_element()).find(".rgFilterRow");
                    if ($find("<%=rgOutboundLetters.clientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a letter");
                        args.set_cancel(true);
                        return false;
                    }
                    if (!$telerik.findElement($find("rgOutboundLetters").get_element(), "SelSelectCheckBox").checked) {
                        for (i = 0; i < masterTableView.get_selectedItems().length; i++) {
                            if (cbr_out_id_list_print == "")
                                cbr_out_id_list_print = masterTableView.get_selectedItems()[i].getDataKeyValue("cbr_out_id");
                            else
                                cbr_out_id_list_print = cbr_out_id_list_print + "," + masterTableView.get_selectedItems()[i].getDataKeyValue("cbr_out_id");
                        }
                        $find("<%= ralpCobraLetters.ClientID %>").show("<%= tblCobraLetters.ClientID %>");
                    PageMethods.PrintOutBoundLetters(cbr_out_id_list_print, $telerik.findControl(filterRow[0], "rcbPrintStatusType").get_value(), $telerik.findControl(filterRow[0], "rcbGroup").get_value(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), PrintOutBoundLettersSuccess, PrintOutBoundLettersFailure);
                }
                else {
                    $find("<%= ralpCobraLetters.ClientID %>").show("<%= tblCobraLetters.ClientID %>");
                        PageMethods.GetOutBoundLettersAll($telerik.findControl(filterRow[0], "rcbPrintStatusType").get_value(), $telerik.findControl(filterRow[0], "rcbGroup").get_value(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), PrintOutBoundLettersAllSuccess, PrintOutBoundLettersAllFailure);
                    }

                    return false;
                }

                function PrintOutBoundLettersAllSuccess(retList) {
                    var rgOutboundLetters = $find("<%= rgOutboundLetters.ClientID %>");
                    var masterTableView = $find("<%= rgOutboundLetters.ClientID %>").get_masterTableView();
                    var filterRow = $telerik.$(rgOutboundLetters.get_element()).find(".rgFilterRow");
                    var cbr_out_id_list_print = "";
                    for (i = 0; i < retList.length; i++) {
                        if (cbr_out_id_list_print == "")
                            cbr_out_id_list_print = retList[i].cbr_out_id;
                        else
                            cbr_out_id_list_print = cbr_out_id_list_print + "," + retList[i].cbr_out_id;
                    }
                    PageMethods.PrintOutBoundLetters(cbr_out_id_list_print, $telerik.findControl(filterRow[0], "rcbPrintStatusType").get_value(), $telerik.findControl(filterRow[0], "rcbGroup").get_value(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), PrintOutBoundLettersSuccess, PrintOutBoundLettersFailure);
                    return false;
                }

                function PrintOutBoundLettersAllFailure(result) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function PrintOutBoundLettersSuccess(retList) {
                    var masterTableView = $find("<%= rgPrintWindow.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                            $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                        alert("Click on Ok to proceed");
                        $find("<%= rwPrint.ClientID %>").show();
                    }
                    else {
                        $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                        alert(retList[0].ErrMsg);
                        return false;
                    }
                }
                else {
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                    alert("Click on Ok to proceed");
                    $find("<%= rwPrint.ClientID %>").show();
                        return false;
                    }
                    return false;
                }

                function PrintOutBoundLettersFailure(result) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function rwPrint_OnClientClose() {
                    $telerik.findElement($find("<%= rgOutboundLetters.ClientID %>").get_element(), "SelSelectCheckBox").checked = false;
                    BindOutBoundLetters();
                    return false;
                }

                function rgPrintWindow_OnCommand(sender, args) {
                    args.set_cancel(true);
                    return false;
                }

                function rgPrintWindow_OnRowDataBound(sender, args) {
                    if (args.get_item().findElement("lnkEventCobra") != null) {
                        args.get_item().findElement("lnkEventCobra").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                        args.get_item().findElement("lnkEventCobra").setAttribute("rdf_name", args.get_dataItem()["rdf_name"]);
                        args.get_item().findElement("lnkEventCobra").setAttribute("batchname", args.get_dataItem()["batchname"]);
                        args.get_item().findElement("lnkEventCobra").setAttribute("BatchID", args.get_dataItem()["BatchID"]);
                        args.get_item().findElement("lnkEventCobra").setAttribute("CallingType", args.get_dataItem()["CallingType"]);
                        args.get_item().findElement("lnkEventCobra").setAttribute("TrdxName", args.get_dataItem()["TrdxName"]);
                    }

                    return false;
                }

                function lnkEventCobra_OnClientClick(sender) {
                    $find("<%= ralpCobraLetters.ClientID %>").show("<%= tblCobraLetters.ClientID %>");
                    call_cobra_report(sender.getAttribute("rdf_name").toLowerCase(), "", sender.getAttribute("BatchID"), sender.getAttribute("batchname")
                        , sender.getAttribute("CallingType"), sender.getAttribute("TrdxName"));
                }

                function call_cobra_report(rdf_name, cbr_out_ID, rep_bat_prn_id, rep_bat_name,calling_type,trdx_name) {                    
                    var paramList = "+P_CBR_OUT_ID=" + cbr_out_ID +
                                    "+P_REP_BAT_PRN_ID=" + rep_bat_prn_id +
                                    "+P_REP_BAT_NAME=" + rep_bat_name;
                    if (calling_type == "RDF") {
                        wsBackStage.GetReportFileName(rdf_name, "PDF", paramList, RunReportSuccess, RunReportFailure);
                    } else if (calling_type == "TRDX") {
                        PageMethods.RunCobraReport(trdx_name, paramList, RunReportSuccess, RunReportFailure);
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
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                    return false;
                }

                function RunReportFailure(retval) {
                    alert(retval.get_message());
                    return false;
                }


                function rbView_OnClientClicking(sender, args) {
                    if ($find("<%=rgOutboundLetters.clientID %>").get_masterTableView().get_selectedItems().length > 1) {
                        alert("Please select only one letter to View");
                        args.set_cancel(true);
                    }
                    else if ($find("<%=rgOutboundLetters.clientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a letter");
                        args.set_cancel(true);
                    }
                }

                function rbView_OnClientClicked(sender, args) {
                    var masterTableView = $find("<%=rgOutboundLetters.clientID %>").get_masterTableView();
                    if (masterTableView.get_selectedItems().length > 0) {
                        var cbr_out_ID = masterTableView.get_selectedItems()[0].getDataKeyValue("cbr_out_id");
                        var cobra_plan = masterTableView.get_selectedItems()[0].getDataKeyValue("cobra_plan");

                        if (cbr_out_ID == "") {
                            alert("Please select a letter");
                            return false;
                        }
                        else if (cobra_plan == "NO") {
                            alert("Letter does not have a COBRA Plan ");
                            return false;
                        }
                        else {
                            $find("<%= ralpCobraLetters.ClientID %>").show("<%= tblCobraLetters.ClientID %>");
                            PageMethods.GetLetterCount(cbr_out_ID, GetLetterCountSuccess, GetLetterCountFailure);
                        }
                    }
                    return false;
                }

                function GetLetterCountSuccess(result) {
                    var masterTableView = $find("<%=rgOutboundLetters.clientID %>").get_masterTableView();
                    if (masterTableView.get_selectedItems().length > 0) {
                        var cbr_out_ID = masterTableView.get_selectedItems()[0].getDataKeyValue("cbr_out_id");
                        var cobra_plan = masterTableView.get_selectedItems()[0].getDataKeyValue("cobra_plan");
                        var printorcreation_date = masterTableView.get_selectedItems()[0].getDataKeyValue("printorcreation_date");
                        var defaultdate = "01-01-2015";
                        var printed_date = new Date(printorcreation_date);
                        defaultdate = new Date(defaultdate);

                        if (result.split("|")[0] == "SUCCESS") {
                            if (result.split("|")[1] == 0) {
                                if (defaultdate <= printed_date) {
                                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                                alert("This report is available in the member’s attachments");
                            }
                            else if (defaultdate >= printed_date) {
                                $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                                alert("Old letters. Cannot be viewed.");
                            }
                        }
                        else {
                            PageMethods.GetReportParam(cbr_out_ID, cobra_plan, GetReportParamSuccess, GetReportParamFailure);
                        }
                    }
                    else {
                        $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                            alert(result.split("|")[1]);
                        }
                    }
                }

                function GetLetterCountFailure(result) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                    alert(result.get_message());
                }

                function GetReportParamSuccess(returnList) {
                    if (returnList.split("|")[1] == "") {
                        $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                        alert("COBRA Letter format not setup.  Please contact Administrator");
                        return false;
                    }
                    else {
                        if (returnList.split("|")[0] == "SUCCESS") {
                            call_cobra_report(returnList.split("|")[1], returnList.split("|")[2], "", "",returnList.split("|")[3],returnList.split("|")[4]);
                        }
                        else {
                            $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                            alert(returnList.split("|")[0]);
                        }
                    }
                }

                function GetReportParamFailure(result) {
                    alert(result.get_message());
                }

                function rbProcess_OnClientClicking(sender, args) {
                   if ($find("<%=rgOutboundLetters.clientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a letter");
                        args.set_cancel(true);
                    }
                    else {
                        var cbr_out_id_list_process = "";
                        var rgOutboundLetters = $find("<%= rgOutboundLetters.ClientID %>");
                        var masterTableView = $find("<%= rgOutboundLetters.ClientID %>").get_masterTableView();
                        var filterRow = $telerik.$(rgOutboundLetters.get_element()).find(".rgFilterRow");

                        if (!$telerik.findElement($find("rgOutboundLetters").get_element(), "SelSelectCheckBox").checked) {
                            for (i = 0; i < masterTableView.get_selectedItems().length; i++) {
                                if (cbr_out_id_list_process == "")
                                    cbr_out_id_list_process = masterTableView.get_selectedItems()[i].getDataKeyValue("cbr_out_id");
                                else
                                    cbr_out_id_list_process = cbr_out_id_list_process + "," + masterTableView.get_selectedItems()[i].getDataKeyValue("cbr_out_id");
                            }
                            $find("<%= ralpCobraLetters.ClientID %>").show("<%= tblCobraLetters.ClientID %>");
                        PageMethods.ProcessOutboundLetters("N", cbr_out_id_list_process, $telerik.findControl(filterRow[0], "rcbPrintStatusType").get_value(), $telerik.findControl(filterRow[0], "rcbGroup").get_value(), masterTableView.get_filterExpressions().toList(), ProcessOutboundLettersSuccess, ProcessOutboundLettersFailure);
                    }
                    else {
                        $find("<%= ralpCobraLetters.ClientID %>").show("<%= tblCobraLetters.ClientID %>");
                            PageMethods.ProcessOutboundLetters("Y", cbr_out_id_list_process, $telerik.findControl(filterRow[0], "rcbPrintStatusType").get_value(), $telerik.findControl(filterRow[0], "rcbGroup").get_value(), masterTableView.get_filterExpressions().toList(), ProcessOutboundLettersSuccess, ProcessOutboundLettersFailure);
                        }
                    }
                    return false;
                }

                function ProcessOutboundLettersSuccess(retList) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                    if (retList.split("|")[0] == "SUCCESS") {
                        alert(retList.split("|")[1]);
                        $telerik.findElement($find("<%= rgOutboundLetters.ClientID %>").get_element(), "SelSelectCheckBox").checked = false;
                    }
                    else {
                        alert(retList.split("|")[1]);
                        return false;
                    }
                    BindOutBoundLetters();
                    return false;
                }


                function ProcessOutboundLettersFailure(result) {
                    alert(result.get_message());
                    return false;
                }

                function ProcessOutBoundLettersAllFailure(result) {
                    alert(result.get_message());
                    return false;
                }


                function rwManualCobra_OnClientShow(sender, args) {
                    $find("<%= ralpCobraLetters.ClientID %>").show("<%= tblCobraLetters.ClientID %>");
                    $find("<%= rgEmployees.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgEmployees.ClientID %>").get_element(), "lnkCobraEmpClearFilter").style.display = "none";
                    $telerik.findElement($find("<%= rgEmployees.ClientID %>").get_element(), "lnkCobraEmpShowFilter").innerHTML = "Show Filter";
                    $find("<%= rgDependants.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgDependants.ClientID %>").get_element(), "lnkCobraDepClearFilter").style.display = "none";
                    $telerik.findElement($find("<%= rgDependants.ClientID %>").get_element(), "lnkCobraDepShowFilter").innerHTML = "Show Filter";
                    BindEmptyEmployeesDependants($find("<%= rgEmployees.ClientID %>"));
                    BindEmptyEmployeesDependants($find("<%= rgDependants.ClientID %>"));
                    clearFilterCobraCreateEmployees();
                    filterFunctionCobraCreateEmployees();
                    clearFilterCobraCreateDependants();
                    filterFunctionCobraCreateDependants();
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= tblCobraLetters.ClientID %>");
                    return false;
                }

                function rwManualCobra_OnClientClose(sender, args) {
                    $find("<%= ucCobraGroup.ClientID %>" + "_rcbGroup").clearSelection();
                    $find("<%= ucCobraGroup.ClientID %>" + "_rcbGroup").clearItems();
                    $find("<%= rtbGrpsName.ClientID %>").set_value("");
                    $find("<%= rcbEventsWindow.ClientID %>").clearSelection();
                    $find("<%= rcbEventsWindow.ClientID %>").clearItems();
                    $find("<%= rdpDate.ClientID %>").clear();
                    return false;
                }

                function rbCreate_OnClientClicking(sender, args) {
                    $find("<%= rwManualCobra.ClientID %>").show();
                    return false;
                }

                function rbCoupons_OnClientClicking(sender, args) {
                    if ($find("<%=rgOfferedPlans.clientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Cobra Plan Coupons must be in context of Cobra Plan Offers");
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= rwCoupons.ClientID %>").set_title("Coupons For (" + $find("<%= rgOutboundLetters.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("empname") + ") - Plan (" + $find("<%= rgOfferedPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("plan_num") + ")");
                        $find("<%= rwCoupons.ClientID %>").show();
                    }
                    return false;
                }


                function rgEmployees_OnGridCreated(sender, args) {
                    var scrollarea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (120 > dataHeight) {
                        scrollarea.style.height = dataHeight + 17 + "px";

                    }
                    else {
                        scrollarea.style.height = "120px";
                    }
                }

                function rgDependants_OnGridCreated(sender, args) {
                    var scrollarea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (75 > dataHeight) {
                        scrollarea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollarea.style.height = "75px";
                    }
                }

                function imgCobraGrpnum_OnClientClicked(sender, args) {
                    ucCobraGroupResult();
                    return false;
                }

                function ucCobraGroupReturn(GrpID, GrpNum, GrpName) {
                    $find("<%= ucCobraGroup.ClientID %>" + "_rcbGroup").set_text(GrpNum);
                    $find("<%= ucCobraGroup.ClientID %>" + "_rcbGroup").set_value(GrpID);
                    $find("<%= rtbGrpsName.ClientID %>").set_value(GrpName);
                    BindCobraCreateEmployees(GrpID);
                    return false;
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_highlightedItem() != "") {
                        $find("<%= rtbGrpsName.ClientID %>").set_value(sender.get_highlightedItem().get_attributes().getAttribute("name"));
                        BindCobraCreateEmployees(sender.get_value());
                    }
                    return false;
                }

                function BindCobraCreateEmployees(grp_id) {
                    if (grp_id != "") {
                        var rgEmployees = $find("<%= rgEmployees.ClientID %>");
                        var masterTableView = rgEmployees.get_masterTableView();
                        if (masterTableView != null) {
                            $find("<%= ralpCobraLetters.ClientID %>").show("<%= rwManualCobra.ClientID %>_C");
                            PageMethods.GetCobraCreateEmployees(grp_id, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetCobraCreateEmployeesSuccess, GetCobraCreateEmployeesFailure);
                        }
                    }
                }

                function GetCobraCreateEmployeesSuccess(retList) {
                    var masterTableViewEmployee = $find("<%= rgEmployees.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableViewEmployee.set_dataSource(retList);
                            masterTableViewEmployee.dataBind();
                            masterTableViewEmployee.clearSelectedItems();
                            masterTableViewEmployee.selectItem(masterTableViewEmployee.get_dataItems()[0].get_element());
                            rgEmployees_OnGridCreated($find("<%= rgEmployees.ClientID %>"), "");
                    }
                    else {
                        $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwManualCobra.ClientID %>_C");
                        alert(retList[0].ErrMsg);
                        return false;
                    }
                }
                else {
                    BindEmptyEmployeesDependants($find("<%= rgEmployees.ClientID %>"), "");
                    }
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwManualCobra.ClientID %>_C");
                    return false;
                }

                function GetCobraCreateEmployeesFailure(result) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwManualCobra.ClientID %>_C");
                    alert(result.get_message());
                    return false;
                }

                function GetCobraCreateDependantSuccess(retList) {
                    var masterTableView = $find("<%= rgDependants.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                            masterTableView.clearSelectedItems();
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                            rgDependants_OnGridCreated($find("<%= rgDependants.ClientID %>"), "");
                    }
                    else {
                        $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwManualCobra.ClientID %>_C");
                        alert(retList[0].ErrMsg);
                        return false;
                    }
                }
                else {
                    BindEmptyEmployeesDependants($find("<%= rgDependants.ClientID %>"), "");
                    }
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwManualCobra.ClientID %>_C");
                    return false;
                }

                function GetCobraCreateDependantsFailure(result) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwManualCobra.ClientID %>_C");
                    alert(result.get_message());
                    return false;
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpsName.ClientID %>").set_value("");
                        BindEmptyEmployeesDependants($find("<%= rgEmployees.ClientID %>"));
                        BindEmptyEmployeesDependants($find("<%= rgDependants.ClientID %>"));
                        clearFilterCobraCreateEmployees();
                        filterFunctionCobraCreateEmployees();
                        clearFilterCobraCreateDependants();
                        filterFunctionCobraCreateDependants();
                    }
                    return false;
                }

                function lnkCobraEmpClearFilter_OnClientClick(sender) {
                    clearFilterCobraCreateEmployees();
                    filterFunctionCobraCreateEmployees();
                    avoidRebind = "Y";
                    BindCobraCreateEmployees($find("<%= ucCobraGroup.ClientID %>" + "_rcbGroup").get_value());
                    return false;
                }

                function lnkCobraEmpShowFilter_OnClientClick(sender) {
                    var rgEmployees = $find("<%= rgEmployees.ClientID %>");
                    if (sender.innerHTML === "Show Filter") {
                        sender.innerHTML = "Hide Filter";
                        rgEmployees.get_masterTableView().showFilterItem();
                        $telerik.findElement(rgEmployees.get_element(), "lnkCobraEmpClearFilter").style.display = "";
                    }
                    else {
                        sender.innerHTML = "Show Filter";
                        rgEmployees.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgEmployees.get_element(), "lnkCobraEmpClearFilter").style.display = "none";
                        clearFilterCobraCreateEmployees();
                        filterFunctionCobraCreateEmployees();
                        avoidRebind = "Y";
                        BindCobraCreateEmployees($find("<%= ucCobraGroup.ClientID %>" + "_rcbGroup").get_value());
                    }
                    return false;
                }

                function imgRefreshEmployee_OnClientClick(sender) {
                    avoidRebind = "Y";
                    BindCobraCreateEmployees($find("<%= ucCobraGroup.ClientID %>" + "_rcbGroup").get_value());
                    return false;
                }

                function lnkCobraDepClearFilter_OnClientClick(sender) {
                    clearFilterCobraCreateDependants();
                    filterFunctionCobraCreateDependants();
                    if ($find("<%= rgEmployees.ClientID %>").get_masterTableView().get_dataItems().length != 0)
                        BindCobraCreateDependants($find("<%= rgEmployees.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pty_id"));
                    return false;
                }

                function lnkCobraDepShowFilter_OnClientClick(sender) {
                    var rgDependants = $find("<%= rgDependants.ClientID %>");
                    if (sender.innerHTML === "Show Filter") {
                        sender.innerHTML = "Hide Filter";
                        rgDependants.get_masterTableView().showFilterItem();
                        $telerik.findElement(rgDependants.get_element(), "lnkCobraDepClearFilter").style.display = "";
                    }
                    else {
                        sender.innerHTML = "Show Filter";
                        rgDependants.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgDependants.get_element(), "lnkCobraDepClearFilter").style.display = "none";
                        clearFilterCobraCreateDependants();
                        filterFunctionCobraCreateDependants();
                        if ($find("<%= rgEmployees.ClientID %>").get_masterTableView().get_dataItems().length != 0)
                        BindCobraCreateDependants($find("<%= rgEmployees.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pty_id"));
                    }
                    return false;
                }

                function imgRefreshDependants_OnClientClick(sender) {
                    if ($find("<%= rgEmployees.ClientID %>").get_masterTableView().get_dataItems().length != 0)
                        BindCobraCreateDependants($find("<%= rgEmployees.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pty_id"));
                    return false;
                }

                function BindEmptyEmployeesDependants(sender) {
                    var masterTableView = sender.get_masterTableView();
                    if (masterTableView != null) {
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        masterTableView.clearSelectedItems();
                        rgEmployees_OnGridCreated($find("<%= rgEmployees.ClientID %>"), "");
                        rgDependants_OnGridCreated($find("<%= rgDependants.ClientID %>"), "");
                    }
                    return false;
                }
                var selAllRow = "", avoidRebind = "N", restrictFirstRowSel = "N";
                function rgEmployees_OnRowSelected(sender, args) {
                    if (args.getDataKeyValue("pty_id") != "" && !$telerik.findElement(sender.get_element(), "columnSelectCheckBox").checked) {
                        BindCobraCreateDependants(args.getDataKeyValue("pty_id"));
                    }
                    if ($telerik.findElement(sender.get_element(), "columnSelectCheckBox").checked)
                        selAllRow = "Y";
                    else
                        selAllRow = "N";
                }

                function rgEmployees_OnRowClick(sender, args) {
                    avoidRebind = "Y";
                    restrictFirstRowSel = "Y";
                }

                function rgEmployees_OnRowDeselected(sender, args) {
                    if ($telerik.findElement(sender.get_element(), "columnSelectCheckBox").checked == true) {
                        $telerik.findElement(sender.get_element(), "columnSelectCheckBox").checked = false;
                        selAllRow = "N";
                    }
                    if (selAllRow != "Y" && avoidRebind == "N") {
                        if (sender.get_masterTableView().get_dataItems().length > 0 && !$telerik.findElement(sender.get_element(), "columnSelectCheckBox").checked) {
                            if (sender.get_masterTableView().get_selectedItems().length > 0)
                                BindCobraCreateDependants(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("pty_id"));
                            else
                                sender.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                    }
                    if (sender.get_masterTableView().get_dataItems().length > 0) {
                        if (sender.get_masterTableView().get_selectedItems().length == 0) {
                            if (restrictFirstRowSel == "N") {
                                sender.get_masterTableView().get_dataItems()[0].set_selected(true);
                            }
                            else
                                restrictFirstRowSel = "N";
                            avoidRebind = "N";
                        }
                    }
                }

                function rgEmployees_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort") {
                        var grp_id = $find("<%= ucCobraGroup.ClientID %>" + "_rcbGroup").get_value();
                        if (grp_id != "")
                            BindCobraCreateEmployees(grp_id);
                    }
                    return false;
                }

                function BindCobraCreateDependants(pty_id) {
                    if (pty_id != "") {
                        var rgDependants = $find("<%= rgDependants.ClientID %>");
                        var masterTableView = rgDependants.get_masterTableView();
                        var filterRow = $telerik.$(rgDependants.get_element()).find(".rgFilterRow");
                        if (masterTableView != null) {
                            $find("<%= ralpCobraLetters.ClientID %>").show("<%= rwManualCobra.ClientID %>_C");
                            PageMethods.GetCobraCreateDependants(pty_id, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetCobraCreateDependantSuccess, GetCobraCreateDependantsFailure);
                        }
                    }
                }

                function clearFilterCobraCreateEmployees() {
                    var rgEmployees = $find("<%= rgEmployees.ClientID %>");
                    var filterRow = $telerik.$(rgEmployees.get_element()).find(".rgFilterRow");
                    rgEmployees.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "fid_ssn").value = "";
                    $telerik.findElement(filterRow[0], "member_id").value = "";
                    $telerik.findElement(filterRow[0], "name").value = "";
                    $telerik.findElement(filterRow[0], "first_name").value = "";
                    $telerik.findElement(filterRow[0], "birth_date").value = "";
                    var rcbCobraFlg = $telerik.findControl(filterRow[0], "rcbCobraFlg")
                    if (rcbCobraFlg.get_value() != "All") {
                        rcbCobraFlg.findItemByText("All").select();
                    }
                    $telerik.findElement(filterRow[0], "hire_date").value = "";
                    $telerik.findElement(filterRow[0], "termination_date").value = "";
                    $telerik.findElement(filterRow[0], "event_code").value = "";

                    return false;
                }

                function filterFunctionCobraCreateEmployees() {
                    var rgEmployees = $find("<%= rgEmployees.ClientID %>");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("fid_ssn").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("member_id").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("name").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("first_name").set_filterFunction("StartsWith");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("birth_date").set_filterFunction("EqualTo");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("hire_date").set_filterFunction("EqualTo");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("termination_date").set_filterFunction("EqualTo");
                    rgEmployees.get_masterTableView().getColumnByUniqueName("event_code").set_filterFunction("StartsWith");
                    return false;
                }

                function rgDependants_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort") {
                        if ($find("<%= rgEmployees.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            var pty_id = $find("<%= rgEmployees.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pty_id");
                            if (pty_id != "")
                                BindCobraCreateDependants(pty_id);
                        }
                    }
                    return false;
                }

                function clearFilterCobraCreateDependants() {
                    var rgDependants = $find("<%= rgDependants.ClientID %>");
                    var filterRow = $telerik.$(rgDependants.get_element()).find(".rgFilterRow");
                    rgDependants.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "fid_ssn").value = "";
                    $telerik.findElement(filterRow[0], "member_id").value = "";
                    $telerik.findElement(filterRow[0], "name").value = "";
                    $telerik.findElement(filterRow[0], "first_name").value = "";
                    $telerik.findElement(filterRow[0], "birth_date").value = "";
                    $telerik.findElement(filterRow[0], "rel_code").value = "";
                    return false;
                }

                function filterFunctionCobraCreateDependants() {
                    var rgDependants = $find("<%= rgDependants.ClientID %>");
                    rgDependants.get_masterTableView().getColumnByUniqueName("fid_ssn").set_filterFunction("StartsWith");
                    rgDependants.get_masterTableView().getColumnByUniqueName("member_id").set_filterFunction("StartsWith");
                    rgDependants.get_masterTableView().getColumnByUniqueName("name").set_filterFunction("StartsWith");
                    rgDependants.get_masterTableView().getColumnByUniqueName("first_name").set_filterFunction("StartsWith");
                    rgDependants.get_masterTableView().getColumnByUniqueName("birth_date").set_filterFunction("EqualTo");
                    rgDependants.get_masterTableView().getColumnByUniqueName("rel_code").set_filterFunction("StartsWith");
                    return false;
                }

                function rgDependants_OnRowDataBound(sender, args) {
                    var cbDepCobra = args.get_item().findElement("cbDepCobra");
                    if (cbDepCobra != null) {
                        if ($find("<%= rgEmployees.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cobra_flag").toString() == "true")
                            cbDepCobra.checked = true;
                        else
                            cbDepCobra.checked = false;
                    }
                }

                function rgOutboundLetters_OnRowSelected(sender, args) {
                    if (args.get_itemIndexHierarchical() > -1) {
                        if (sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("cbr_out_id") != "") {
                            if (!$telerik.findElement($find("rgOutboundLetters").get_element(), "SelSelectCheckBox").checked) {
                                cbr_out_id_for_plans = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("cbr_out_id");
                                print_date_for_coupon = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("printed_date");
                                BindOfferedPlans(sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("cbr_out_id"));
                                document.getElementById("<%= hfGrpInsId.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("grp_ins_id");
                                document.getElementById("<%= hfRecPtyId.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("receipient_pty_id");
                                document.getElementById("<%= hfRecpGender.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("gender");
                            }

                        }
                    }
                    return false;
                }

                function rbCreateLetter_OnClientClicking(sender, args) {
                    if ($find("<%= ucCobraGroup.ClientID %>" + "_rcbGroup").get_value() == "") {
                        alert("Please select a Group");
                        args.set_cancel(true);
                        return false;
                    }
                    else {
                        var length = $find("<%= rgEmployees.ClientID %>").get_masterTableView().get_selectedItems().length;
                        var grid = $find("<%= rgEmployees.ClientID %>");
                        var grp_ins_id_list = "";
                        var pty_rel_id_list = "0";
                        var rcbLetterCreation = $find("<%= rcbLetterCreation.ClientID %>").get_value();
                        var eventDate = "";
                        var eventCode = "NULL";
                        var EMP_PTY_ID = "";
                        var EMP_GRP_INS_ID = "";
                        if ($find("<%= rdpDate.ClientID %>").get_selectedDate() != null) {
                            eventDate = $find("<%= rdpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        }
                        if ($find("<%= rcbEventsWindow.ClientID %>").get_value() != "") {
                            eventCode = $find("<%= rcbEventsWindow.ClientID %>").get_text();
                        }


                        for (var i = 0; i < length; i++) {
                            if (grp_ins_id_list == "") {
                                grp_ins_id_list = grid.get_masterTableView().get_selectedItems()[i].getDataKeyValue("grp_ins_id");
                                EMP_PTY_ID = grid.get_masterTableView().get_selectedItems()[i].getDataKeyValue("pty_id");
                                EMP_GRP_INS_ID = grid.get_masterTableView().get_selectedItems()[i].getDataKeyValue("grp_ins_id");
                            }
                            else {
                                grp_ins_id_list = grp_ins_id_list + "," + grid.get_masterTableView().get_selectedItems()[i].getDataKeyValue("grp_ins_id");
                            }
                        }
                        length = $find("<%= rgDependants.ClientID %>").get_masterTableView().get_selectedItems().length;
                        grid = $find("<%= rgDependants.ClientID %>");
                        for (var i = 0; i < length; i++) {
                            if (pty_rel_id_list == "") {
                                pty_rel_id_list = grid.get_masterTableView().get_selectedItems()[i].getDataKeyValue("pty_rel_id");
                            }
                            else {
                                pty_rel_id_list = pty_rel_id_list + "," + grid.get_masterTableView().get_selectedItems()[i].getDataKeyValue("pty_rel_id");
                            }
                        }
                        $find("<%= ralpCobraLetters.ClientID %>").show("<%= rwOutboundLettersEdit.ClientID %>_C");
                        PageMethods.CreateCobraLetter(grp_ins_id_list, pty_rel_id_list, EMP_GRP_INS_ID, EMP_PTY_ID, eventDate, eventCode, rcbLetterCreation, CreateCobraLetterSuccess, CreateCobraLetterFailure);
                    }
                    return false;
                }

                function CreateCobraLetterSuccess(retList) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwOutboundLettersEdit.ClientID %>_C");
                    if (retList.split("|")[0] == "SUCCESS") {
                        alert(retList.split("|")[1]);
                    }
                    else {
                        alert(retList.split("|")[1]);
                    }
                    return false;
                }

                function CreateCobraLetterFailure(result) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwOutboundLettersEdit.ClientID %>_C");
                    alert(result.get_message());
                    return false;
                }

                function rcbRateRatesWind_OnClientSelectedIndexChanged(sender, args) {
                    Page_ClientValidate("vgRatesEdit");
                }

                function rcbRateRatesWind_OnClientDropDownClosed(sender, args) {
                    Page_ClientValidate("vgRatesEdit");
                }

                function rgCoupons_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var gridMaxHt = 200;
                    var rwCoupons = $find("<%= rwCoupons.ClientID %>");
                    var dataHeight;

                    if (sender.get_masterTableView() != null) {
                        dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    }
                    if (scrollArea != null && dataHeight != null) {
                        if (gridMaxHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 5 + "px";
                        }
                        else {
                            scrollArea.style.height = gridMaxHt + "px";
                        }
                    }
                    if ($find("<%= rgCoupons.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgCoupons.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }

                    if (rwCoupons != null) {
                        rwCoupons.set_height(document.getElementById("<%= tbCoupons.ClientID %>").clientHeight + 40 + "px");
                    }
                }

                function rwCoupons_OnClientShow(sender, args) {
                    $find("<%= rgCoupons.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgCoupons.ClientID %>").get_element(), "lnkCoupClearFilter").style.display = "none";
                    $telerik.findElement($find("<%= rgCoupons.ClientID %>").get_element(), "lnkCoupShowFilter").innerHTML = "Show Filter";
                    clearFilterCoupons();
                    filterFuncCoupons();
                    BindCobraCoupons();
                    return false;
                }

                function rgCoupons_onkeydown(sender, args) {
                    if (args.keyCode == 115) {
                        var masterTableView = sender.control.get_masterTableView();
                        args.preventDefault();
                        if (masterTableView.get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                        }
                        else {
                            modeCoupon = "Insert";
                            $find("<%= rdpStartDateCouponEdit.ClientID %>").set_selectedDate(masterTableView.get_selectedItems()[0].getDataKeyValue("start_date") == null ? null : new Date(masterTableView.get_selectedItems()[0].getDataKeyValue("start_date")));
                            $find("<%= rdpEndDateCouponEdit.ClientID %>").set_selectedDate(masterTableView.get_selectedItems()[0].getDataKeyValue("end_date") == null ? null : new Date(masterTableView.get_selectedItems()[0].getDataKeyValue("end_date")));
                            $find("<%= rntbRateCouponEdit.ClientID %>").set_value(masterTableView.get_selectedItems()[0].getDataKeyValue("period_rate"));
                            document.getElementById("<%= lblPrintedDateCouponEditValue.ClientID %>").innerHTML = print_date_for_coupon != null ? print_date_for_coupon : "";
                            document.getElementById("<%= lblUpdatedDateCouponEditValue.ClientID %>").innerHTML = masterTableView.get_selectedItems()[0].getDataKeyValue("last_update_date");
                            document.getElementById("<%= lblUpdatedByCouponEditValue.ClientID %>").innerHTML = masterTableView.get_selectedItems()[0].getDataKeyValue("last_updated_by");
                            $find("<%= rwCouponEdit.ClientID %>").set_title("Add Coupon");
                            Page_ClientValidate("vgCouponEdit");
                            $find("<%= rwCouponEdit.ClientID %>").show();
                        }
                    }
                    return false;
                }

                function diStartDateCouponEdit_onkeyDown(sender, args) {
                    if (args.keyCode == 114) {
                        var masterTableView = $find("<%= rgCoupons.ClientID %>").get_masterTableView();
                        if (masterTableView.get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                        }
                        else {
                            sender.control.set_selectedDate(new Date(masterTableView.get_selectedItems()[0].getDataKeyValue("start_date")));
                        }
                        args.preventDefault();
                    }
                }

                function diEndDateCouponEdit_onkeyDown(sender, args) {
                    if (args.keyCode == 114) {
                        var masterTableView = $find("<%= rgCoupons.ClientID %>").get_masterTableView();
                        if (masterTableView.get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                        }
                        else {
                            sender.control.set_selectedDate(new Date(masterTableView.get_selectedItems()[0].getDataKeyValue("end_date")));
                        }
                        args.preventDefault();
                    }
                }

                function rntbRateCouponEdit_onkeyDown(sender, args) {
                    if (args.keyCode == 114) {
                        var masterTableView = $find("<%= rgCoupons.ClientID %>").get_masterTableView();
                        if (masterTableView.get_selectedItems().length == 0) {
                            alert("Please select a record to copy");
                        }
                        else {
                            sender.control.set_value(masterTableView.get_selectedItems()[0].getDataKeyValue("period_rate"));
                        }
                        args.preventDefault();
                    }
                }

                var CbrOutIDs = "";
                //Added by Saranya. A on 11-Jul-2018 - To show error and warning while processing cobra
                function rgError_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var gridMaxHt = 300;
                    var rwError = $find("<%= rwError.ClientID %>");
                    var dataHeight;

                    if (sender.get_masterTableView() != null) {
                        dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    }
                    if (scrollArea != null && dataHeight != null) {
                        if (gridMaxHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 5 + "px";
                        }
                        else {
                            scrollArea.style.height = gridMaxHt + "px";
                        }
                    }
                    if ($find("<%= rgError.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgError.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }

                    if (rwError != null) {
                        rwError.set_height(document.getElementById("<%= tbError.ClientID %>").clientHeight + 80 + "px");
                    }
                }

                function formData() {
                    CbrOutIDs = "";
                    if ($find("<%= rgOutboundLetters.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        for (var i = 0; i < $find("<%= rgOutboundLetters.ClientID %>").get_masterTableView().get_selectedItems().length; i++) {
                            var cbr_out_id = $find("<%= rgOutboundLetters.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("cbr_out_id");
                            if (CbrOutIDs == "")
                                CbrOutIDs = cbr_out_id;
                            else
                                CbrOutIDs = CbrOutIDs + ',' + cbr_out_id;
                        }
                    }
                }

                function rbError_OnClientClicking(sender, args) {
                    $find("<%= rwError.ClientID %>").show();
                    formData();
                    var rgError = $find("<%= rgError.ClientID %>");
                    var masterTableView = rgError.get_masterTableView();
                    if (masterTableView != null && CbrOutIDs != "") {
                        $find("<%= ralpCobraLetters.ClientID %>").show("<%= rwError.ClientID %>_C");
                    document.getElementById("<%= hfCbrOutID.ClientID %>").value = CbrOutIDs;
                        PageMethods.GetErrors(CbrOutIDs, GetErrorsSuccess, GetErrorsFailure);
                    }
                    return false;
                }

                function rgError_OnCommand(sender, args) {

                }

                function GetErrorsSuccess(retList) {
                    var masterTableView = $find("<%= rgError.ClientID %>").get_masterTableView();
                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                        }
                        else {
                            $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwError.ClientID %>_C");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyError();
                    }
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwError.ClientID %>_C");
                    rgError_OnGridCreated($find("<%= rgError.ClientID %>"), "");
                    return false;
                }

                function GetErrorsFailure(result) {
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwError.ClientID %>_C");
                    alert(result.get_message());
                    return false;
                }

                function BindEmptyError() {
                    var masterTableView = $find("<%= rgError.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgError_OnGridCreated($find("<%= rgError.ClientID %>"), "");
                    }
                    $find("<%= ralpCobraLetters.ClientID %>").hide("<%= rwError.ClientID %>_C");
                    return false;
                }              


            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblCobraLetters" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td colspan="2" valign="top">
                        <table width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgOutboundLetters" runat="server" AutoGenerateColumns="False"
                                        AllowMultiRowSelection="true" Width="100%" AllowPaging="true" AllowMultiColumnSorting="true"
                                        AllowFilteringByColumn="true" AlternatingItemStyle-VerticalAlign="Top" AllowSorting="true"
                                        GroupPanelPosition="Top" OnKeyDown="rgOutboundLetters_OnKeyDown(event);">
                                        <PagerStyle AlwaysVisible="true" PageSizeLabelText="Page Size: "
                                            Mode="NextPrevAndNumeric" />
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="false" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                            <ClientEvents OnGridCreated="rgOutboundLetters_OnGridCreated" OnCommand="rgOutboundLetters_OnCommand"
                                                OnRowSelected="rgOutboundLetters_OnRowSelected" OnRowDataBound="rgOutboundLetters_OnRowDataBound" />
                                        </ClientSettings>
                                        <GroupingSettings CaseSensitive="false" />
                                        <ValidationSettings ValidationGroup="vgCobraLetters" />
                                        <MasterTableView AllowMultiColumnSorting="true" Width="100%" TableLayout="Fixed"
                                            AutoGenerateColumns="false" CommandItemDisplay="Top" AllowFilteringByColumn="true"
                                            ClientDataKeyNames="gender,receipient_pty_id,grp_ins_id,cbr_out_id,cbr_let_id,enr_trm_evt_id,fid_ssn,empname,print_status,grp_num,event_code,rel_code,cbr_let_code,event_date,scheduled_date,printed_date,address_1,address_2,city,state,zip,cobra_plan,error_flag,offer_plan_count,member_id,printorcreation_date">
                                            <CommandItemTemplate>
                                                <table width="100%">
                                                    <tr>
                                                        <td align="left">
                                                            <asp:LinkButton ID="lbGetRecord" runat="server" Text="Get Cobra Letter (F8)" AutoPostBack="false"
                                                                OnClientClick="return lbGetRecord_OnClientClick(this)" ToolTip="Get Cobra Letter (F8)">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                            <asp:LinkButton ID="lnkCbrClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkCbrClearFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Save" UniqueName="CobraOutEditCmdClmn">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridClientSelectColumn UniqueName="Sel">
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                </telerik:GridClientSelectColumn>
                                                <telerik:GridTemplateColumn DataField="fid_ssn" HeaderText="SSN" FilterControlAltText="Filter fid_ssn column"
                                                    SortExpression="fid_ssn" UniqueName="fid_ssn" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="72%">
                                                    <ItemTemplate>
                                                        <telerik:RadTextBox ID="rtbItemSSN" runat="server" Width="100px" ReadOnly="true"
                                                            Height="19px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="member_id" HeaderText="Member ID" FilterControlAltText="Filter member_id column"
                                                    SortExpression="member_id" UniqueName="member_id" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn HeaderText="Name" DataField="empname" FilterControlAltText="Filter empname column"
                                                    SortExpression="empname" AutoPostBackOnFilter="true" UniqueName="empname" CurrentFilterFunction="StartsWith"
                                                    FilterControlWidth="70%">
                                                    <ItemTemplate>
                                                        <telerik:RadTextBox ID="rtbItemName" runat="server" ReadOnly="true" Width="175px"
                                                            Height="19px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="195px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="195px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="print_status" FilterControlAltText="Filter print_status column"
                                                    HeaderText="Status" SortExpression="print_status" UniqueName="print_status" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="67%">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbPrintStatusType" runat="server" Width="100px" ChangeTextOnKeyBoardNavigation="true"
                                                            AutoPostBack="false" HighlightTemplatedItems="true" MarkFirstMatch="true" Filter="StartsWith"
                                                            OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                                <telerik:RadComboBoxItem runat="server" Text="SCHEDULED" Value="S" />
                                                                <telerik:RadComboBoxItem runat="server" Text="PRINTED" Value="P" />
                                                                <telerik:RadComboBoxItem runat="server" Text="INCOMPLETE" Value="I" Selected="true" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </FilterTemplate>
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Font-Bold="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="error_type" HeaderText="Error/Warn" FilterControlAltText="Filter error_type column"
                                                    SortExpression="error_type" AutoPostBackOnFilter="true" UniqueName="error_type"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="67%" AllowFiltering="True"
                                                    AllowSorting="false">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbErrorWarn" runat="server" Width="80px" ChangeTextOnKeyBoardNavigation="true"
                                                            AutoPostBack="false" HighlightTemplatedItems="true" MarkFirstMatch="true" Filter="StartsWith"
                                                            OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbErrorWarn_OnClientSelectedIndexChanged">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                                <telerik:RadComboBoxItem runat="server" Text="ERROR" Value="ERROR" />
                                                                <telerik:RadComboBoxItem runat="server" Text="WARN" Value="WARN" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbErrorWarn" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbErrorWarn_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("error_type", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("error_type", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn HeaderText="Group" FilterControlAltText="Filter grp_num column"
                                                    SortExpression="grp_num" UniqueName="grp_num" CurrentFilterFunction="StartsWith"
                                                    DataField="grp_num" AutoPostBackOnFilter="true" FilterControlWidth="78%">
                                                    <ItemTemplate>
                                                        <telerik:RadTextBox ID="rtbItemGroup" runat="server" Width="100%" Height="19px" ReadOnly="true"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </ItemTemplate>
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbGroup" runat="server" TabIndex="2" ChangeTextOnKeyBoardNavigation="true"
                                                            OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" Width="150px" DropDownWidth="400px"
                                                            HighlightTemplatedItems="true" AppendDataBoundItems="true" EnableTextSelection="true"
                                                            EnableLoadOnDemand="true" OnClientItemsRequested="rcbcombobox_OnClientItemsRequested"
                                                            OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" Filter="StartsWith"
                                                            MarkFirstMatch="true" DataTextField="grp_num" DataValueField="grp_id" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 80px;">
                                                                            <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                        </td>
                                                                        <td align="left">
                                                                            <asp:Label ID="lblGroupName" runat="server" Text="Name">
                                                                            </asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 80px;">
                                                            #= Text #
                                                        </td>
                                                        <td align="left">
                                                            #= Attributes.name #
                                                        </td>
                                                    </tr>
                                                </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="../wsCobra.asmx" Method="GetCobraGroups">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </FilterTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="170px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="event_code" HeaderText="Event" SortExpression="event_code"
                                                    UniqueName="event_code" FilterControlWidth="70%">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbEvents" runat="server" Width="110px" DropDownWidth="150px"
                                                            DataTextField="event_code" ChangeTextOnKeyBoardNavigation="true" DataValueField="event_code"
                                                            MarkFirstMatch="true" OnClientItemsRequested="rcbInsertAll_OnClientItemsRequested"
                                                            Filter="StartsWith" OnClientSelectedIndexChanged="rcbEvents_OnClientSelectedIndexChanged"
                                                            EmptyMessage="" EnableLoadOnDemand="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                            AppendDataBoundItems="true">
                                                            <WebServiceSettings Path="CobraLetters.aspx" Method="GetCobraEvents" />
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbEvents" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbEvents_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (sender.get_value() == "") {
                                                                        sender.set_text("All");
                                                                        sender.set_value("All");
                                                                    }
                                                                    if (args.get_item() != null) {
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("event_code", args.get_item().get_text(), "NoFilter");
                                                                        else
                                                                            tableView.filter("event_code", args.get_item().get_text(), "EqualTo");
                                                                    }
                                                                    else
                                                                        tableView.filter("event_code", "", "NoFilter");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="rel_code" HeaderText="Relationship" FilterControlAltText="Filter rel_code column"
                                                    SortExpression="rel_code" AutoPostBackOnFilter="true" UniqueName="rel_code" CurrentFilterFunction="StartsWith"
                                                    FilterControlWidth="78%" AllowFiltering="false" AllowSorting="false">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="cbr_let_code" HeaderText="Letter" SortExpression="cbr_let_code"
                                                    UniqueName="cbr_let_code" FilterControlWidth="67%">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbLetter" runat="server" Width="110px" MarkFirstMatch="true"
                                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="" HighlightTemplatedItems="true"
                                                            OnClientSelectedIndexChanged="rcbLetter_OnClientSelectedIndexChanged" OnClientItemsRequested="rcbInsertAll_OnClientItemsRequested"
                                                            OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" DataValueField="cbr_let_code"
                                                            DataTextField="cbr_let_code" EnableLoadOnDemand="true" AppendDataBoundItems="true">
                                                            <WebServiceSettings Path="CobraLetters.aspx" Method="GetCobraLetters" />
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbLetter" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbLetter_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (sender.get_value() == "") {
                                                                        sender.set_text("All");
                                                                        sender.set_value("All");
                                                                    }
                                                                    if (args.get_item() != null) {
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("cbr_let_code", args.get_item().get_text(), "NoFilter");
                                                                        else
                                                                            tableView.filter("cbr_let_code", args.get_item().get_text(), "EqualTo");
                                                                    }
                                                                    else
                                                                        tableView.filter("cbr_let_code", "", "NoFilter");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridDateTimeColumn DataField="event_date" FilterControlAltText="Filter event_date column"
                                                    ShowFilterIcon="true" DataType="System.DateTime" HeaderText="Evt Date" DataFormatString="{0:MM-dd-yyyy}"
                                                    FilterDateFormat="MM-dd-yyyy" SortExpression="event_date" UniqueName="event_date"
                                                    PickerType="None" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                    FilterControlWidth="70%">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridDateTimeColumn DataField="scheduled_date" DataType="System.DateTime"
                                                    DataFormatString="{0:MM-dd-yyyy}" FilterDateFormat="MM-dd-yyyy" FilterControlAltText="Filter scheduled_date  column"
                                                    HeaderText="Sch Date" SortExpression="scheduled_date" UniqueName="scheduled_date"
                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" ShowFilterIcon="true"
                                                    PickerType="None" FilterControlWidth="70%">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridDateTimeColumn DataField="printed_date" DataType="System.DateTime" FilterControlAltText="Filter printed_date column"
                                                    HeaderText="Prt Date" SortExpression="printed_date" UniqueName="printed_date"
                                                    ShowFilterIcon="true" PickerType="None" DataFormatString="{0:MM-dd-yyyy}" FilterDateFormat="MM-dd-yyyy"
                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridBoundColumn DataField="address_1" FilterControlAltText="Filter address_1 column"
                                                    HeaderText="Address 1" SortExpression="address_1" UniqueName="address_1" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="62%">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="address_2" FilterControlAltText="Filter address_2 column"
                                                    HeaderText="Address 2" SortExpression="address_2" UniqueName="address_2" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="city" FilterControlAltText="Filter city column"
                                                    HeaderText="City" SortExpression="city" UniqueName="city" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="state" FilterControlAltText="Filter state column"
                                                    HeaderText="State" SortExpression="state" UniqueName="state" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="zip" FilterControlAltText="Filter zip column"
                                                    HeaderText="Zip" SortExpression="zip" UniqueName="zip" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="57%">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn FilterControlAltText="Filter cobra_plan column" HeaderText="COBRA?"
                                                    SortExpression="cobra_plan" UniqueName="cobra_plan" DataField="cobra_plan" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="57%">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbCobraPlan" runat="server" Width="80%" MarkFirstMatch="true"
                                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                            OnClientSelectedIndexChanged="rcbCobraPlan_OnClientSelectedIndexChanged">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="YES" Value="YES" />
                                                                <telerik:RadComboBoxItem Text="NO" Value="NO" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbCobraPlan" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbCobraPlan_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("cobra_plan", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("cobra_plan", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="CobraOutDelcmdClmn">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="True"></HeaderStyle>
                                        <ItemStyle VerticalAlign="Top" CssClass="gridStyle"></ItemStyle>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td colspan="2" align="center">
                        <table>
                            <tr>
                                <td valign="top">
                                    <telerik:RadButton ID="rbCreate" Width="100px" Text="Create" runat="server" AutoPostBack="false"
                                        OnClientClicking="rbCreate_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                                <td valign="top" style="padding-left: 50px">
                                    <telerik:RadButton ID="rbProcess" Width="90px" Text="Process" runat="server" AutoPostBack="false"
                                        OnClientClicking="rbProcess_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                                <td valign="top" style="padding-left: 50px">
                                    <telerik:RadButton ID="rbView" Width="80px" Text="View" runat="server" AutoPostBack="false"
                                        OnClientClicking="rbView_OnClientClicking" OnClientClicked="rbView_OnClientClicked">
                                    </telerik:RadButton>
                                </td>
                                <td valign="top" style="padding-left: 50px">
                                    <telerik:RadButton ID="rbCoupons" Width="100px" Text="Coupons" runat="server" AutoPostBack="false"
                                        OnClientClicking="rbCoupons_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                                <td valign="top" style="padding-left: 50px">
                                    <telerik:RadButton ID="rbPrint" Width="80px" Text="Print" runat="server" AutoPostBack="false"
                                        OnClientClicking="rbPrint_OnClientClicking">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbBindrgOutboundLetters" runat="server" UseSubmitBehavior="false"
                                        Style="display: none;">
                                    </telerik:RadButton>
                                </td>
                                <td valign="top" style="padding-left: 50px">
                                    <telerik:RadButton ID="rbError" Width="150px" Text="Error and Warning" runat="server"
                                        AutoPostBack="false" OnClientClicking="rbError_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td valign="top" colspan="2" style="width: 100%;">
                        <table width="100%;" style="table-layout: fixed;">
                            <tr>
                                <td valign="top" style="width: 65%;">
                                    <telerik:RadGrid ID="rgOfferedPlans" runat="server" AllowSorting="true" GridLines="None"
                                        OnKeyDown="rgOfferedPlans_OnKeyDown(event);" GroupPanelPosition="Top" HeaderStyle-HorizontalAlign="Center"
                                        AutoGenerateColumns="False" HeaderStyle-Font-Bold="true" AllowFilteringByColumn="true">
                                        <ValidationSettings ValidationGroup="VgOfferedPlans" />
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="True" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" ScrollHeight="65.2px" />
                                            <ClientEvents OnGridCreated="rgOutboundLetters_OnGridCreated" OnCommand="rgOfferedPlans_OnCommand"
                                                OnRowSelected="rgOfferedPlans_OnRowSelected" OnRowDataBound="rgOfferedPlans_OnRowDataBound" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" Width="100%" CommandItemDisplay="Top"
                                            ClientDataKeyNames="pln_id,cbr_ofr_id,plan_num,rep_loc_id,plan_num" AllowMultiColumnSorting="true">
                                            <CommandItemTemplate>
                                                <table id="tblOfferedPlans" runat="server" width="100%">
                                                    <tr>
                                                        <td>
                                                            <asp:LinkButton ID="lbOfferedPlans" runat="server" Text="Get Offered Plans (F8)"
                                                                AutoPostBack="false" OnClientClick="return lbOfferedPlans_OnClientClick(this)"
                                                                ToolTip="Get Offered Plans (F8)">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                            <asp:LinkButton ID="lnkOffPlansClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkOffPlansClearFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                            <asp:LinkButton ID="lnkOffPlansShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkOffPlansShowFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefreshOfferedPlans" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshOfferedPlans_OnClientClick(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Save" UniqueName="CobraPlanEditCmdClmn">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridBoundColumn DataField="plan_num" FilterControlAltText="Filter plan_num column"
                                                    HeaderText="Plan" SortExpression="plan_num" UniqueName="plan_num" CurrentFilterFunction="StartsWith"
                                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                    <HeaderStyle HorizontalAlign="Center" Width="20%" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="left" Width="20%" VerticalAlign="Top" Wrap="True" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="cvg_typ_code" AllowFiltering="false" FilterControlAltText="Filter cvg_typ_code column"
                                                    HeaderText="Coverage" SortExpression="cvg_typ_code" UniqueName="cvg_typ_code"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="60%" AutoPostBackOnFilter="true"
                                                    AllowSorting="false">
                                                    <HeaderStyle HorizontalAlign="Center" Width="16%" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="left" Width="16%" VerticalAlign="Top" Wrap="True" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridDateTimeColumn DataField="eff_date" FilterControlAltText="Filter eff_date column"
                                                    FilterDateFormat="MM-dd-yyyy" HeaderText="Eff Date" SortExpression="eff_date"
                                                    FilterControlWidth="80%" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                    ShowFilterIcon="true" DataType="System.DateTime" CurrentFilterFunction="EqualTo"
                                                    UniqueName="eff_date" AutoPostBackOnFilter="true">
                                                    <HeaderStyle HorizontalAlign="Center" Width="20%" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" Width="20%" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridDateTimeColumn DataField="term_date" FilterControlAltText="Filter term_date column"
                                                    FilterDateFormat="MM-dd-yyyy" DataFormatString="{0:MM-dd-yyyy}" HeaderText="Term Date"
                                                    SortExpression="term_date" FilterControlWidth="80%" PickerType="None" ShowFilterIcon="true"
                                                    DataType="System.DateTime" CurrentFilterFunction="EqualTo" UniqueName="term_date"
                                                    AutoPostBackOnFilter="true">
                                                    <HeaderStyle HorizontalAlign="Center" Width="20%" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" Width="20%" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridCheckBoxColumn DataField="cobra_flag" FilterControlAltText="Filter cobra_flag column"
                                                    HeaderText="COBRA?" SortExpression="cobra_flag" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                    FilterControlWidth="50%" UniqueName="cobra_flag">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbCobra" runat="server" OnClientSelectedIndexChanged="rcbCobra_OnClientSelectedIndexChanged"
                                                            MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                            Width="100%">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbUserActiveFlag" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbCobra_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("cobra_flag", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("cobra_flag", args.get_item().get_value(), "EqualTo");

                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Width="12%" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Height="1px"
                                                        Width="1px" />
                                                </telerik:GridCheckBoxColumn>
                                                <telerik:GridBoundColumn DataField="rep_loc_code" FilterControlAltText="Filter rep_loc_code column"
                                                    HeaderText="Location" SortExpression="rep_loc_code" UniqueName="rep_loc_code"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                    <HeaderStyle HorizontalAlign="Center" Width="18%" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="left" Width="18%" VerticalAlign="Top" Wrap="True" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="OffPlnDelcmdClmn">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                                <td valign="top" style="width: 35%">
                                    <telerik:RadGrid ID="rgCoverageRates" runat="server" AllowSorting="true" GridLines="None"
                                        OnKeyDown="rgCoverageRates_OnKeyDown(event);" GroupPanelPosition="Top" HeaderStyle-HorizontalAlign="Center"
                                        AutoGenerateColumns="False" HeaderStyle-Font-Bold="true" AllowFilteringByColumn="true">
                                        <ValidationSettings ValidationGroup="VgCoverageRates" />
                                        <ClientSettings EnablePostBackOnRowClick="false">
                                            <ClientEvents OnGridCreated="rgOutboundLetters_OnGridCreated" OnCommand="rgCoverageRates_OnCommand"
                                                OnRowDataBound="rgCoverageRates_OnRowDataBound" />
                                            <Selecting AllowRowSelect="True" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" ScrollHeight="114.1px" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" Width="100%" CommandItemDisplay="Top"
                                            ClientDataKeyNames="cvg_typ_id,cbr_rte_id,cvg_typ_code" AllowMultiColumnSorting="true">
                                            <CommandItemTemplate>
                                                <table id="tblCovandRates" runat="server" width="100%">
                                                    <tr>
                                                        <td>
                                                            <asp:LinkButton ID="lbCovandRates" runat="server" Text="Get Offered Coverages and Rates (F8)"
                                                                AutoPostBack="false" OnClientClick="return lbCovandRates_OnClientClick(this)"
                                                                ToolTip="Get Offered Coverages and Rates (F8)">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                            <asp:LinkButton ID="lnkCovandRatesClearFilter" runat="server" Text="Clear Filter"
                                                                OnClientClick="return lnkCovandRatesClearFilter_OnClientClick(this);" CommandName="ClearFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                            <asp:LinkButton ID="lnkCovandRatesShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkCovandRatesShowFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefreshCovandRates" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshCovandRates_lnkCovandRatesClearFilter(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Save" UniqueName="CobraRateEditCmdClmn">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridBoundColumn DataField="cvg_typ_code" FilterControlAltText="Filter cvg_typ_code column"
                                                    HeaderText="Coverage" SortExpression="cvg_typ_code" UniqueName="cvg_typ_code"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                    <HeaderStyle HorizontalAlign="Center" Width="30%" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="left" Width="40%" VerticalAlign="Top" Wrap="True" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="rate" FilterControlAltText="Filter rate column"
                                                    HeaderText="Rate" SortExpression="rate" UniqueName="rate" FilterControlWidth="60%"
                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                    <HeaderStyle HorizontalAlign="Center" Width="40%" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="right" Width="40%" VerticalAlign="Top" Wrap="True" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="disp_order" FilterControlAltText="Filter disp_order column"
                                                    HeaderText="Order" SortExpression="disp_order" UniqueName="disp_order" FilterControlWidth="50%"
                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                    <HeaderStyle HorizontalAlign="Center" Width="20%" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="right" Width="20%" VerticalAlign="Top" Wrap="True" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="OffCvgDelcmdClmn">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                </telerik:GridButtonColumn>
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
                        <asp:HiddenField ID="hfSelUpdatedOutboundLetters" runat="server" />
                        <asp:HiddenField ID="hfSelUpdatedOfferedPlans" runat="server" />
                        <asp:HiddenField ID="hfSelUpdatedRates" runat="server" />
                        <asp:HiddenField ID="hfSelUpdatedCoupons" runat="server" />
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <asp:HiddenField ID="hfGrpInsId" runat="server" />
                        <asp:HiddenField ID="hfPlnId" runat="server" />
                        <asp:HiddenField ID="hfCvgTypId" runat="server" />
                        <asp:HiddenField ID="hfRecPtyId" runat="server" />
                        <asp:HiddenField ID="hfRepLocId" runat="server" />
                        <asp:HiddenField ID="hfRecpGender" runat="server" />
                        <asp:HiddenField ID="hfCouponAccressCount" runat="server" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <table id="tblWindows" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <table id="tblOutbountLettersEditWind" runat="server" width="100%" style="display: none;">
                            <tr>
                                <td>
                                    <telerik:RadWindow ID="rwOutboundLettersEdit" runat="server" Modal="true" VisibleStatusbar="false"
                                        Behaviors="Move, Close" Width="650px" Height="300px" OnClientClose="rwOutboundLettersEdit_OnClientClose"
                                        OnClientShow="rwOutboundLettersEdit_OnClientShow">
                                        <ContentTemplate>
                                            <validationsummary id="vgOutboundLettersEdit" showsummary="true" runat="server" />
                                            <table width="100%" id="tblOutboundLettersEdit">
                                                <tr>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblSSN" runat="server" Text="SSN :" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblSSNText" runat="server" SkinID="NoBold" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblMemberId" runat="server" Text="Member ID :"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblMemberIdText" runat="server" SkinID="NoBold"></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblName" runat="server" Text="Name :" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblNameText" runat="server" SkinID="NoBold" />
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblStatus" runat="server" Text="Status :" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbStatus" runat="server" ChangeTextOnKeyBoardNavigation="true"
                                                            OnClientSelectedIndexChanged="rcbStatus_OnclientSelectedIndexChanged" OnClientDropDownClosed="rcbStatus_OnClientDropDownClosed"
                                                            HighlightTemplatedItems="true" MarkFirstMatch="true" Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                            TabIndex="1">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="SCHEDULED" Value="S" />
                                                                <telerik:RadComboBoxItem runat="server" Text="PRINTED" Value="P" />
                                                                <telerik:RadComboBoxItem runat="server" Text="INCOMPLETE" Value="I" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblRfStatus" runat="server" Text="*" ForeColor="Red" />
                                                        </br>
                                                    <asp:CustomValidator ID="cvStatus" runat="server" ControlToValidate="rcbStatus" ClientValidationFunction="cvStatus_ClientValidationFunction"
                                                        ValidateEmptyText="true" ValidationGroup="vgOutboundLettersEdit" Display="Dynamic"
                                                        ErrorMessage="Please Select Status" ForeColor="Red" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblGroup" runat="server" Text="Group :" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblGroupText" runat="server" SkinID="NoBold" />
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblEvent" runat="server" Text="Event :" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbEventWindow" runat="server" DataTextField="event_code"
                                                            DropDownWidth="500px" Height="300px" ChangeTextOnKeyBoardNavigation="true" DataValueField="enr_trm_evt_id"
                                                            MarkFirstMatch="true" TabIndex="2" OnClientDropDownClosed="rcbEventWindow_OnClientDropDownClosed"
                                                            OnClientItemsRequested="rcbcombobox_OnClientItemsRequested" Filter="StartsWith"
                                                            OnClientSelectedIndexChanged="rcbEventWindow_OnClientSelectedIndexChanged" EmptyMessage=""
                                                            EnableLoadOnDemand="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                            AppendDataBoundItems="true">
                                                            <HeaderTemplate>
                                                                <table id="tblHdrEnrollTrm" runat="server" width="470px">
                                                                    <tr>
                                                                        <td style="width: 170px">
                                                                            <asp:Label ID="lblhdrEvent" runat="server" Text="Event"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 300px">
                                                                            <asp:Label ID="lblHdrEventDesc" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                            <table id="tblItemEnrollTrm" runat="server" width="470px">
                                                                <tr>
                                                                    <td style="width: 170px">
                                                                      #= Text #
                                                                    </td>
                                                                    <td style="width: 300px">
                                                                       #= Attributes.Description #
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="CobraLetters.aspx" Method="GetCobraEvents" />
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblRfEventWindow" runat="server" Text="*" ForeColor="Red" />
                                                        </br>
                                                    <asp:CustomValidator ID="cvEventWindow" runat="server" ControlToValidate="rcbEventWindow"
                                                        ClientValidationFunction="cvEventWindow_ClientValidationFunction" ValidateEmptyText="true"
                                                        ValidationGroup="vgOutboundLettersEdit" Display="Dynamic" ErrorMessage="Please Select Event"
                                                        ForeColor="Red" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblRelationship" runat="server" Text="Relationship :" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblRelationshipText" runat="server" SkinID="NoBold" />
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblLetter" runat="server" Text="Letter :" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbLetterWindow" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                            DropDownWidth="500px" Height="300px" ChangeTextOnKeyBoardNavigation="true" EmptyMessage=""
                                                            HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbLetterWindow_OnclientSelectedIndexChanged"
                                                            OnClientDropDownClosed="rcbLetterWindow_OnClientDropDownClosed" OnClientItemsRequested="rcbcombobox_OnClientItemsRequested"
                                                            OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" DataValueField="cbr_let_id"
                                                            DataTextField="cbr_let_code" EnableLoadOnDemand="true" TabIndex="3" AppendDataBoundItems="true">
                                                            <HeaderTemplate>
                                                                <table id="tblHdrLetterTypes" runat="server" width="470px">
                                                                    <tr>
                                                                        <td style="width: 170px">
                                                                            <asp:Label ID="lblhdrLetter" runat="server" Text="Cbr Let Code"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 300px">
                                                                            <asp:Label ID="lblHdrLetterDesc" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                            <table id="tblItemLetterTypes" runat="server" width="470px">
                                                                <tr>
                                                                    <td style="width: 170px">
                                                                        #= Text #
                                                                    </td>
                                                                    <td style="width: 300px">
                                                                        #= Attributes.Description #
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="CobraLetters.aspx" Method="GetCobraLetters" />
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblRfLetterWindow" runat="server" Text="*" ForeColor="Red" />
                                                        </br>
                                                    <asp:CustomValidator ID="cvLetterWindow" runat="server" ControlToValidate="rcbLetterWindow"
                                                        ClientValidationFunction="cvLetterWindow_ClientValidationFunction" ValidateEmptyText="true"
                                                        ValidationGroup="vgOutboundLettersEdit" Display="Dynamic" ErrorMessage="Please Select Letter"
                                                        ForeColor="Red" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblEvtDate" runat="server" Text="Evt Date :" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadDatePicker ID="rdpEvtDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                            Width="100px">
                                                            <DateInput ID="diEvtDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                TabIndex="4">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblrfEvtDate" runat="server" Text="*" ForeColor="Red" />
                                                        </br>
                                                    <asp:RequiredFieldValidator ID="rfvEvtDate" runat="server" ControlToValidate="rdpEvtDate"
                                                        ValidationGroup="vgOutboundLettersEdit" Display="Dynamic" ErrorMessage="Please Enter Evt Date"
                                                        ForeColor="Red" />
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblSchDate" runat="server" Text="Sch Date :" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblSchDateWindow" runat="server" SkinID="NoBold" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblPrtDate" runat="server" Text="Prt Date :" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadDatePicker ID="rdpPrtDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                            Width="100px">
                                                            <DateInput ID="diPrtDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                TabIndex="5">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblAddress1" runat="server" Text="Address 1 :" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadTextBox ID="rtbAddress1" runat="server" MaxLength="60" Style="text-transform: uppercase"
                                                            TabIndex="6" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblAddress2" runat="server" Text="Address 2 :" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadTextBox ID="rtbAddress2" runat="server" MaxLength="60" Style="text-transform: uppercase"
                                                            TabIndex="7" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" />
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblCity" runat="server" Text="City :" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadTextBox ID="rtbCity" runat="server" MaxLength="30" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            Style="text-transform: uppercase" TabIndex="8" ClientEvents-OnKeyPress="RestrictEnterKey" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblState" runat="server" Text="State :" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbStateText" runat="server" DataTextField="STATE_CODE"
                                                            EmptyMessage="Select" TabIndex="9" OnClientItemsRequested="rcbcombobox_OnClientItemsRequested"
                                                            AppendDataBoundItems="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                                                            EnableLoadOnDemand="true" MarkFirstMatch="true" DataValueField="STATE_CODE" Filter="StartsWith"
                                                            OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                            <WebServiceSettings Path="CobraLetters.aspx" Method="GetCobraStates" />
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblZip" runat="server" Text="Zip :" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadTextBox ID="rtbZip" runat="server" MaxLength="10" TabIndex="10" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblCOBRA" runat="server" Text="COBRA? :" />
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <asp:Label ID="lblCOBRAText" runat="server" SkinID="NoBold" />
                                                        <asp:Label ID="lblError" runat="server" SkinID="NoBold" ForeColor="White" Style="display: none;"></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr align="center">
                                                    <td colspan="4" align="center" valign="top">
                                                        <telerik:RadButton ID="rbSaveOutboundLetters" runat="server" Text="Save" TabIndex="11"
                                                            Width="100px" ToolTip="Save" AutoPostBack="false" OnClientClicking="rbSaveOutboundLetters_OnClientClicking">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbCancelOutboundLetters" runat="server" TabIndex="12" Text="Cancel"
                                                            ToolTip="Cancel" Width="100px" AutoPostBack="false" OnClientClicked="rbCancelOutboundLetters_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ContentTemplate>
                                    </telerik:RadWindow>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwPrint" runat="server" Title="Print" VisibleStatusbar="false"
                            Behaviors="Close, Move" Width="500px" Height="400px" Modal="true" EnableShadow="true"
                            KeepInScreenBounds="true" OnClientClose="rwPrint_OnClientClose">
                            <ContentTemplate>
                                <table id="tblPrintWindow" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgPrintWindow" runat="server" Width="100%">
                                                <ClientSettings>
                                                    <ClientEvents OnCommand="rgPrintWindow_OnCommand" OnRowDataBound="rgPrintWindow_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="rdf_name,batchname,BatchID,description,CallingType,TrdxName"
                                                    Width="100%">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: left">
                                                            There are no records to display.
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="description" UniqueName="description" HeaderText="Report Name"
                                                            AllowSorting="false" AllowFiltering="false">
                                                            <HeaderStyle HorizontalAlign="Center" Width="25%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="left" Width="25%" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Print" AllowFiltering="false" AllowSorting="false">
                                                            <ItemTemplate>
                                                                <asp:LinkButton ID="lnkEventCobra" runat="server" Font-Bold="true" Text="Print" OnClientClick="return lnkEventCobra_OnClientClick(this);"></asp:LinkButton>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="15%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="center" Width="15%" VerticalAlign="Top" Wrap="false" />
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
                        <telerik:RadWindow ID="rwManualCobra" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move, Close, Resize" Title="COBRA Letters" Width="950px" Height="500px"
                            OnClientShow="rwManualCobra_OnClientShow" OnClientClose="rwManualCobra_OnClientClose">
                            <ContentTemplate>
                                <table id="tblManualLetter" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <table id="tblManualCobra" runat="server" width="100%">
                                                <tr>
                                                    <td>
                                                        <fieldset>
                                                            <table width="100%">
                                                                <tr>
                                                                    <td colspan="6">
                                                                        <UC:ucCobraGroupGrid ID="ucCobraGroupGrid" runat="server" />
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td>
                                                                        <asp:ImageButton ID="imgCobraGrpnum" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                                            ToolTip="Search Groups" Width="18px" OnClientClick="return imgCobraGrpnum_OnClientClicked(this);" />
                                                                    </td>
                                                                    <td>
                                                                        <asp:Label ID="lblGroups" runat="server" Text="Group"></asp:Label>
                                                                    </td>
                                                                    <td>
                                                                        <UC:ucCobraGroup ID="ucCobraGroup" runat="server" />
                                                                    </td>
                                                                    <td>
                                                                        <telerik:RadTextBox ID="rtbGrpsName" ReadOnly="true" runat="server" Width="350px"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td colspan="6">
                                                                        <telerik:RadGrid ID="rgEmployees" runat="server" Width="100%" AllowMultiRowSelection="true"
                                                                            AutoGenerateColumns="false" AllowSorting="true" AllowFilteringByColumn="true"
                                                                            OnKeyDown="rgEmployees_OnKeyDown(event);">
                                                                            <GroupingSettings CaseSensitive="false" />
                                                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                                                <Selecting AllowRowSelect="true" />
                                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                                                                                <ClientEvents OnGridCreated="rgEmployees_OnGridCreated" OnCommand="rgEmployees_OnCommand"
                                                                                    OnRowSelected="rgEmployees_OnRowSelected" OnRowDeselected="rgEmployees_OnRowDeselected"
                                                                                    OnRowClick="rgEmployees_OnRowClick" />
                                                                            </ClientSettings>
                                                                            <MasterTableView AutoGenerateColumns="false" Width="100%" CommandItemDisplay="Top"
                                                                                ClientDataKeyNames="pty_id,grp_ins_id,fid_ssn,name,first_name,birth_date,cobra_flag,hire_date,termination_date,event_code,member_id"
                                                                                AllowMultiColumnSorting="true">
                                                                                <NoRecordsTemplate>
                                                                                    <div style="text-align: center">
                                                                                        There are no records to display
                                                                                    </div>
                                                                                </NoRecordsTemplate>
                                                                                <CommandItemSettings ShowAddNewRecordButton="false" />
                                                                                <CommandItemTemplate>
                                                                                    <table id="tblEmpCmItmTmplte" runat="server" width="100%">
                                                                                        <tr>
                                                                                            <td>
                                                                                                <asp:LinkButton ID="lbEmployees" runat="server" Text="Get Employees (F8)" AutoPostBack="false"
                                                                                                    OnClientClick="return lbEmployees_OnClientClick(this)" ToolTip="Get Employees (F8)">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                                <asp:LinkButton ID="lnkCobraEmpClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                                    OnClientClick="return lnkCobraEmpClearFilter_OnClientClick(this);">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                                <asp:LinkButton ID="lnkCobraEmpShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                                    OnClientClick="return lnkCobraEmpShowFilter_OnClientClick(this);">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                                <asp:ImageButton ID="imgRefreshEmployee" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                                    OnClientClick="return imgRefreshEmployee_OnClientClick(this);" Width="18px" Height="18px"
                                                                                                    ToolTip="Refresh" CommandName="RebindGrid" />
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </CommandItemTemplate>
                                                                                <Columns>
                                                                                    <telerik:GridClientSelectColumn HeaderText="Sel?" HeaderStyle-Width="35px" ItemStyle-Width="35px"
                                                                                        HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false">
                                                                                    </telerik:GridClientSelectColumn>
                                                                                    <telerik:GridBoundColumn DataField="fid_ssn" HeaderText="SSN" FilterControlAltText="Filter fid_ssn column"
                                                                                        SortExpression="fid_ssn" UniqueName="fid_ssn" HeaderStyle-HorizontalAlign="Center"
                                                                                        ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="15%"
                                                                                        ItemStyle-Width="15%" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                                                        AutoPostBackOnFilter="true">
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="member_id" HeaderText="Member ID" FilterControlAltText="Filter member_id column"
                                                                                        SortExpression="member_id" UniqueName="member_id" HeaderStyle-HorizontalAlign="Center"
                                                                                        ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="18%"
                                                                                        ItemStyle-Width="18%" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                                                        AutoPostBackOnFilter="true">
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="Last Name" DataField="name" FilterControlAltText="Filter name column"
                                                                                        SortExpression="name" UniqueName="name" HeaderStyle-HorizontalAlign="Center"
                                                                                        CurrentFilterFunction="StartsWith" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                                                                        HeaderStyle-Wrap="false" ItemStyle-Wrap="true" HeaderStyle-Width="15%" ItemStyle-Width="15%"
                                                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="First Name" DataField="first_name" FilterControlAltText="Filter first_name column"
                                                                                        SortExpression="first_name" UniqueName="first_name" HeaderStyle-HorizontalAlign="Center"
                                                                                        HeaderStyle-Wrap="false" ItemStyle-Wrap="true" CurrentFilterFunction="StartsWith"
                                                                                        ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="15%"
                                                                                        ItemStyle-Width="15%" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridDateTimeColumn HeaderText="DOB" DataField="birth_date" FilterControlAltText="Filter birth_date column"
                                                                                        CurrentFilterFunction="EqualTo" SortExpression="birth_date" UniqueName="birth_date"
                                                                                        PickerType="None" FilterDateFormat="MM-dd-yyyy" DataFormatString="{0:MM-dd-yyyy}"
                                                                                        HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                                                        HeaderStyle-Width="20%" ItemStyle-Width="20%" FilterControlWidth="80px" AutoPostBackOnFilter="true">
                                                                                    </telerik:GridDateTimeColumn>
                                                                                    <telerik:GridCheckBoxColumn HeaderText="COBRA?" DataField="cobra_flag" FilterControlAltText="Filter cobra_flag column"
                                                                                        SortExpression="cobra_flag" UniqueName="cobra_flag">
                                                                                        <FilterTemplate>
                                                                                            <telerik:RadComboBox ID="rcbCobraFlg" runat="server" OnClientSelectedIndexChanged="rcbCobraFlg_OnClientSelectedIndexChanged"
                                                                                                Width="50px" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" Filter="StartsWith"
                                                                                                MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                                                <Items>
                                                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                                                </Items>
                                                                                            </telerik:RadComboBox>
                                                                                            <telerik:RadScriptBlock ID="rsbCobraFlg" runat="server">
                                                                                                <script type="text/javascript">
                                                                                                    function rcbCobraFlg_OnClientSelectedIndexChanged(sender, args) {
                                                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                                        if (args.get_item().get_value() == "All")
                                                                                                            tableView.filter("cobra_flag", args.get_item().get_value(), "NoFilter");
                                                                                                        else
                                                                                                            tableView.filter("cobra_flag", args.get_item().get_value(), "EqualTo");

                                                                                                    }
                                                                                                </script>
                                                                                            </telerik:RadScriptBlock>
                                                                                        </FilterTemplate>
                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                                                                            Width="10%" />
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                                                    </telerik:GridCheckBoxColumn>
                                                                                    <telerik:GridDateTimeColumn HeaderText="Hire Date" DataField="hire_date" FilterControlAltText="Filter hire_date column"
                                                                                        SortExpression="hire_date" UniqueName="hire_date" DataFormatString="{0:MM-dd-yyyy}"
                                                                                        PickerType="none" FilterDateFormat="MM-dd-yyyy" HeaderStyle-HorizontalAlign="Center"
                                                                                        ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="20%"
                                                                                        ItemStyle-Width="20%" FilterControlWidth="80px" CurrentFilterFunction="EqualTo"
                                                                                        AutoPostBackOnFilter="true">
                                                                                    </telerik:GridDateTimeColumn>
                                                                                    <telerik:GridDateTimeColumn HeaderText="Term Date" DataField="termination_date" FilterControlAltText="Filter termination_date column"
                                                                                        SortExpression="termination_date" UniqueName="termination_date" FilterDateFormat="MM-dd-yyyy"
                                                                                        PickerType="none" DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-HorizontalAlign="Center"
                                                                                        ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="20%"
                                                                                        ItemStyle-Width="20%" FilterControlWidth="80px" CurrentFilterFunction="EqualTo"
                                                                                        AutoPostBackOnFilter="true">
                                                                                    </telerik:GridDateTimeColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="Event" DataField="event_code" FilterControlAltText="Filter event_code column"
                                                                                        SortExpression="event_code" UniqueName="event_code" HeaderStyle-HorizontalAlign="Center"
                                                                                        CurrentFilterFunction="StartsWith" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                                                                        HeaderStyle-Width="15%" ItemStyle-Width="15%" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                                    </telerik:GridBoundColumn>
                                                                                </Columns>
                                                                            </MasterTableView>
                                                                        </telerik:RadGrid>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td colspan="6">
                                                                        <telerik:RadGrid ID="rgDependants" runat="server" Width="100%" AllowSorting="true"
                                                                            AllowMultiRowSelection="true" AllowFilteringByColumn="true" OnKeyDown="rgDependants_OnKeyDown(event);">
                                                                            <GroupingSettings CaseSensitive="false" />
                                                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                                                <Selecting AllowRowSelect="true" />
                                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                                                                                <ClientEvents OnGridCreated="rgDependants_OnGridCreated" OnCommand="rgDependants_OnCommand"
                                                                                    OnRowDataBound="rgDependants_OnRowDataBound" />
                                                                            </ClientSettings>
                                                                            <MasterTableView AutoGenerateColumns="false" Width="100%" CommandItemDisplay="Top"
                                                                                AllowMultiColumnSorting="true" ClientDataKeyNames="pty_rel_id,fid_ssn,name,first_name,birth_date,rel_code,member_id">
                                                                                <NoRecordsTemplate>
                                                                                    <div style="text-align: center">
                                                                                        There are no records to display
                                                                                    </div>
                                                                                </NoRecordsTemplate>
                                                                                <CommandItemSettings ShowAddNewRecordButton="false" />
                                                                                <CommandItemTemplate>
                                                                                    <table id="tblEmpCmItmTmplte" runat="server" width="100%">
                                                                                        <tr>
                                                                                            <td>
                                                                                                <asp:LinkButton ID="lbDependents" runat="server" Text="Get Dependents (F8)" AutoPostBack="false"
                                                                                                    OnClientClick="return lbDependents_OnClientClick(this)" ToolTip="Get Dependents (F8)">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                                <asp:LinkButton ID="lnkCobraDepClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                                    OnClientClick="return lnkCobraDepClearFilter_OnClientClick(this);">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                                <asp:LinkButton ID="lnkCobraDepShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                                    OnClientClick="return lnkCobraDepShowFilter_OnClientClick(this);">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                                <asp:ImageButton ID="imgRefreshDependants" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                                    OnClientClick="return imgRefreshDependants_OnClientClick(this);" Width="18px"
                                                                                                    Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </CommandItemTemplate>
                                                                                <Columns>
                                                                                    <telerik:GridClientSelectColumn HeaderText="Sel?" HeaderStyle-Width="35px" ItemStyle-Width="35px"
                                                                                        HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false">
                                                                                    </telerik:GridClientSelectColumn>
                                                                                    <telerik:GridBoundColumn DataField="fid_ssn" HeaderText="SSN" FilterControlAltText="Filter fid_ssn column"
                                                                                        SortExpression="fid_ssn" UniqueName="fid_ssn" HeaderStyle-HorizontalAlign="Center"
                                                                                        ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="20%"
                                                                                        ItemStyle-Width="20%" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                                                                        AutoPostBackOnFilter="true">
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="member_id" HeaderText="Member ID" FilterControlAltText="Filter member_id column"
                                                                                        SortExpression="member_id" UniqueName="member_id" HeaderStyle-HorizontalAlign="Center"
                                                                                        ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="20%"
                                                                                        ItemStyle-Width="20%" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                                                                        AutoPostBackOnFilter="true">
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="name" HeaderText="Last Name" FilterControlAltText="Filter name column"
                                                                                        SortExpression="name" UniqueName="name" HeaderStyle-HorizontalAlign="Center"
                                                                                        CurrentFilterFunction="StartsWith" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                                                                        HeaderStyle-Width="20%" ItemStyle-Width="20%" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="first_name" HeaderText="First Name" FilterControlAltText="Filter first_name column"
                                                                                        SortExpression="first_name" UniqueName="first_name" HeaderStyle-HorizontalAlign="Center"
                                                                                        CurrentFilterFunction="StartsWith" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                                                                        HeaderStyle-Width="20%" ItemStyle-Width="20%" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridDateTimeColumn DataField="birth_date" HeaderText="DOB" FilterControlAltText="Filter birth_date column"
                                                                                        SortExpression="birth_date" UniqueName="birth_date" DataFormatString="{0:MM-dd-yyyy}"
                                                                                        PickerType="none" FilterDateFormat="MM-dd-yyyy" HeaderStyle-HorizontalAlign="Center"
                                                                                        ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="15%"
                                                                                        ItemStyle-Width="15%" FilterControlWidth="80px" CurrentFilterFunction="EqualTo"
                                                                                        AutoPostBackOnFilter="true">
                                                                                    </telerik:GridDateTimeColumn>
                                                                                    <telerik:GridBoundColumn DataField="rel_code" HeaderText="Relationship" FilterControlAltText="Filter rel_code column"
                                                                                        SortExpression="rel_code" UniqueName="rel_code" HeaderStyle-HorizontalAlign="Center"
                                                                                        ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="15%" ItemStyle-Width="15%"
                                                                                        CurrentFilterFunction="StartsWith" HeaderStyle-Font-Bold="true" FilterControlWidth="70%"
                                                                                        AutoPostBackOnFilter="true">
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridTemplateColumn HeaderText="COBRA?" FilterControlAltText="Filter cobraFlag column"
                                                                                        SortExpression="cobraFlag" UniqueName="cobraFlag" AllowFiltering="false" AllowSorting="false">
                                                                                        <ItemTemplate>
                                                                                            <asp:CheckBox ID="cbDepCobra" runat="server" Enabled="False" />
                                                                                        </ItemTemplate>
                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                                                                            Width="10%" />
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                                                    </telerik:GridTemplateColumn>
                                                                                </Columns>
                                                                            </MasterTableView>
                                                                        </telerik:RadGrid>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td colspan="6">
                                                                        <table width="100%">
                                                                            <tr>
                                                                                <td>
                                                                                    <asp:Label ID="Label1" runat="server" Text="Event"></asp:Label>
                                                                                </td>
                                                                                <td>
                                                                                    <telerik:RadComboBox ID="rcbEventsWindow" runat="server" DataValueField="event_code"
                                                                                        AppendDataBoundItems="true" DataTextField="event_code" MarkFirstMatch="true"
                                                                                        ChangeTextOnKeyBoardNavigation="true" AllowCustomText="true" HighlightTemplatedItems="true"
                                                                                        OnClientItemsRequested="rcbcombobox_OnClientItemsRequested" Filter="StartsWith"
                                                                                        EmptyMessage="Select" EnableLoadOnDemand="true" TabIndex="1" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                                                        DropDownWidth="650px">
                                                                                        <HeaderTemplate>
                                                                                            <table>
                                                                                                <tr>
                                                                                                    <td style="width: 170px">
                                                                                                        <asp:Label ID="lblEvent" runat="server" Text="Event"></asp:Label>
                                                                                                    </td>
                                                                                                    <td style="width: 400px">
                                                                                                        <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                                                                    </td>
                                                                                                </tr>
                                                                                            </table>
                                                                                        </HeaderTemplate>
                                                                                        <ClientItemTemplate>
                                                                                        <table>
                                                                                            <tr>
                                                                                                <td style="width: 170px">
                                                                                                    #= Text #
                                                                                                </td>
                                                                                                <td style="width: 400px">
                                                                                                    #= Attributes.Description #
                                                                                                </td>
                                                                                            </tr>
                                                                                        </table>
                                                                                        </ClientItemTemplate>
                                                                                        <WebServiceSettings Path="CobraLetters.aspx" Method="GetCobraEvents" />
                                                                                    </telerik:RadComboBox>
                                                                                </td>
                                                                                <td>
                                                                                    <asp:Label ID="lblDate" runat="server" Text="Date"></asp:Label>
                                                                                </td>
                                                                                <td>
                                                                                    <telerik:RadDatePicker ID="rdpDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                                        Width="100px">
                                                                                        <DateInput ID="diDate" runat="server" TabIndex="2" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                                                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                                        </DateInput>
                                                                                    </telerik:RadDatePicker>
                                                                                </td>
                                                                                <td style="width: 110px">
                                                                                    <asp:Label ID="lblLetterCreation" runat="server" Text="Letter Creation For"></asp:Label>
                                                                                </td>
                                                                                <td>
                                                                                    <telerik:RadComboBox ID="rcbLetterCreation" runat="server" Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                                                        DropDownWidth="200px" MarkFirstMatch="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                                                        Width="200px" AutoPostBack="false" TabIndex="3">
                                                                                        <Items>
                                                                                            <telerik:RadComboBoxItem Value="EE" Text="Either Employee or Dependent" />
                                                                                            <telerik:RadComboBoxItem Value="EF" Text="Both Employee and Dependent" />
                                                                                        </Items>
                                                                                    </telerik:RadComboBox>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td colspan="6" align="center">
                                                                        <telerik:RadButton ID="rbCreateLetter" runat="server" Text="Create Letter" TabIndex="4"
                                                                            AutoPostBack="false" OnClientClicking="rbCreateLetter_OnClientClicking">
                                                                        </telerik:RadButton>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </fieldset>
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
                        <telerik:RadWindow ID="rwOfferedPlansEdit" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move, Close, Resize" Width="500px" Height="160px" OnClientShow="rwOfferedPlansEdit_OnClientShow">
                            <ContentTemplate>
                                <validationsummary id="vgOfferedPlansEdit" showsummary="true" runat="server" />
                                <table width="100%" id="tblOfferedPlansEdit">
                                    <tr>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblPlanOffPlanWind" runat="server" Text="Plan :" />
                                        </td>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblPlanOffPlanWindText" runat="server" SkinID="NoBold" />
                                        </td>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblCoverageOffPlanWind" runat="server" Text="Coverage :" />
                                        </td>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblCoverageOffPlanWindText" runat="server" SkinID="NoBold" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblEffDateOffPlanWind" runat="server" Text="Eff Date :" />
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadDatePicker ID="rdpEffDateOffPlanWind" runat="server" MaxDate="01-01-3000"
                                                MinDate="01-01-1800" Width="100px">
                                                <DateInput ID="diEffDateOffPlanWind" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblrfEffDateOffPlanWind" runat="server" Text="*" ForeColor="Red" />
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvEffDateOffPlanWind" runat="server" ControlToValidate="rdpEffDateOffPlanWind"
                                            ValidationGroup="vgOfferedPlansEdit" Display="Dynamic" ErrorMessage="Please Enter Eff Date"
                                            ForeColor="Red" />
                                        </td>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblTermDateOffPlanWind" runat="server" Text="Term Date :" />
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadDatePicker ID="rdpTermDateOffPlanWind" runat="server" MaxDate="01-01-3000"
                                                MinDate="01-01-1800" Width="100px">
                                                <DateInput ID="diTermDateOffPlanWind" runat="server" TabIndex="2" DateFormat="MM-dd-yyyy"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblrfTermDateOffPlanWind" runat="server" Text="*" ForeColor="Red" />
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvTermDateOffPlanWind" runat="server" ControlToValidate="rdpTermDateOffPlanWind"
                                            ValidationGroup="vgOfferedPlansEdit" Display="Dynamic" ErrorMessage="Please Enter Term Date"
                                            ForeColor="Red" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" align="left"></td>
                                        <td valign="top" align="left"></td>
                                        <td colspan="2" align="left">
                                            <asp:CompareValidator ID="cvTermDate" runat="server" ControlToCompare="rdpEffDateOffPlanWind"
                                                ForeColor="Red" ControlToValidate="rdpTermDateOffPlanWind" Display="Dynamic"
                                                ErrorMessage="Term Date should be greater than Eff Date " Operator="GreaterThanEqual"
                                                Type="Date" ValidationGroup="vgOfferedPlansEdit">
                                            </asp:CompareValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblCobraFlagOffPlanWind" runat="server" Text="COBRA :" />
                                        </td>
                                        <td>
                                            <asp:CheckBox ID="cbCobraFlagOffPlanWind" runat="server" />
                                        </td>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblLocationOffPlanWind" runat="server" Text="Location :" />
                                        </td>
                                        <td>
                                            <asp:Label ID="lblLocationOffPlanWindText" runat="server" SkinID="NoBold" />
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td colspan="4" align="center" valign="top">
                                            <telerik:RadButton ID="rbSaveOfferedPlans" runat="server" Text="Save" TabIndex="3"
                                                Width="80px" ToolTip="Save" AutoPostBack="false" OnClientClicking="rbSaveOfferedPlans_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCancelOfferedPlans" runat="server" TabIndex="4" Text="Cancel"
                                                ToolTip="Cancel" Width="80px" AutoPostBack="false" OnClientClicked="rbCancelOfferedPlans_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwRatesEdit" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move, Close, Resize" Width="350px" Height="150px" OnClientShow="rwRatesEdit_OnClientShow">
                            <ContentTemplate>
                                <validationsummary id="vgRatesEdit" showsummary="true" runat="server" />
                                <table width="100%" id="tblRatesWind">
                                    <tr>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblCoverageRatesWind" runat="server" Text="Coverage :" />
                                        </td>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblCoverageRatesWindText" runat="server" SkinID="NoBold" />&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp
                                        <asp:Label ID="lblRateRatesWind" runat="server" Text="Rate :" />&nbsp&nbsp&nbsp&nbsp&nbsp
                                        <telerik:RadComboBox ID="rcbRateRatesWind" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                            DataValueField="rates" DataTextField="rates" Width="65px" DropDownWidth="800px"
                                            OnClientItemsRequested="rcbcombobox_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbRateRatesWind_OnClientSelectedIndexChanged"
                                            OnClientDropDownClosed="rcbRateRatesWind_OnClientDropDownClosed" TabIndex="1"
                                            OnClientItemsRequesting="rcbRateRatesWind_OnClientItemsRequesting" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                            HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false"
                                            EnableLoadOnDemand="true" AppendDataBoundItems="true">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px">
                                                            <asp:Label ID="lblHdrPlnNum" runat="server" Text="Plan Num"></asp:Label>
                                                        </td>
                                                        <td style="width: 300px">
                                                            <asp:Label ID="lblHdrPlnDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                        <td style="width: 100px">
                                                            <asp:Label ID="lblHdrPlnEffDt" runat="server" Text="Effective"></asp:Label>
                                                        </td>
                                                        <td style="width: 100px">
                                                            <asp:Label ID="lblHdrPlnTermDt" runat="server" Text="Termination"></asp:Label>
                                                        </td>
                                                        <td style="width: 100px">
                                                            <asp:Label ID="lblHdrCoverage" runat="server" Text="Coverage"></asp:Label>
                                                        </td>
                                                        <td style="width: 100px">
                                                            <asp:Label ID="lblHdrRates" runat="server" Text="Rates"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 100px">
                                                                        #= pln_num #
                                                                    </td>
                                                                    <td style="width: 300px">
                                                                        #= description #
                                                                    </td>
                                                                    <td style="width: 100px">
                                                                        #= effective_date #
                                                                    </td>
                                                                    <td style="width: 100px">
                                                                        #= termination_date #
                                                                    </td>
                                                                    <td style="width: 100px">
                                                                        #= coverage #
                                                                    </td>
                                                                    <td style="width: 100px">
                                                                        #= rates #
                                                                    </td>
                                                                </tr>
                                                            </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="CobraLetters.aspx" Method="GetCobraRatesCombo" />
                                        </telerik:RadComboBox>
                                            <asp:Label ID="lblrfateRatesWind" runat="server" Text="*" ForeColor="Red" />
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvRateRatesWind" runat="server" ControlToValidate="rcbRateRatesWind"
                                            ValidateEmptyText="true" ValidationGroup="vgRatesEdit" Display="Dynamic" ErrorMessage="Please Select Rate"
                                            ForeColor="Red" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblOrderRatesWind" runat="server" Text="Order :" />
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadNumericTextBox ID="rntbOrderRatesWind" runat="server" TabIndex="2" MaxLength="10"
                                                NumberFormat-DecimalDigits="0" MinValue="0" />
                                            <asp:Label ID="lblrfOrderRatesWind" runat="server" Text="*" ForeColor="Red" />
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvOrderRatesWind" runat="server" ControlToValidate="rntbOrderRatesWind"
                                            ValidationGroup="vgRatesEdit" Display="Dynamic" ErrorMessage="Please Enter Order"
                                            ForeColor="Red" />
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td colspan="4" align="center" valign="top">
                                            <telerik:RadButton ID="rbSaveRatesWind" runat="server" Text="Save" TabIndex="3" Width="80px"
                                                ToolTip="Save" AutoPostBack="false" OnClientClicking="rbSaveRatesWind_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCancelRatesWind" runat="server" TabIndex="4" Text="Cancel"
                                                ToolTip="Cancel" Width="80px" AutoPostBack="false" OnClientClicked="rbCancelRatesWind_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow runat="server" ID="rwCoupons" VisibleStatusbar="false" Width="840px"
                            Behaviors="Close, Move" Modal="true" OnClientShow="rwCoupons_OnClientShow">
                            <ContentTemplate>
                                <table runat="server" id="tbCoupons" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgCoupons" Width="100%" runat="server" GroupPanelPosition="Top"
                                                ResolvedRenderMode="Classisc" AllowSorting="true" AllowFilteringByColumn="true"
                                                GridLines="None" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                onkeydown="rgCoupons_onkeydown(this,event)">
                                                <ValidationSettings ValidationGroup="VgCoupons" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgCoupons_OnGridCreated" OnCommand="rgCoupons_OnCommand"
                                                        OnRowDataBound="rgCoupons_OnRowDataBound" />
                                                    <Selecting AllowRowSelect="True" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" EditMode="InPlace"
                                                    AllowMultiColumnSorting="true" ClientDataKeyNames="pln_cpn_id,last_updated_by,start_date,end_date,period_rate,last_update_date">
                                                    <CommandItemSettings AddNewRecordText="Add Coupon" />
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add Coupon" CommandName="InitInsert" OnClientClick="return lnkAddCoupCmdItmTxt_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkAddCoupCmdItmTxt" CommandName="InitInsert" runat="server"
                                                                        OnClientClick="return lnkAddCoupCmdItmTxt_OnClientClick(this);" Text="Add Coupon"
                                                                        SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkCoupClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkCoupClearFilter_lnkCoupClearFilter(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkCoupShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkCoupShowFilter_lnkCoupShowFilter(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefreshCoupon" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshCoupon_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="CouponsEditCmdClmn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridDateTimeColumn DataField="start_date" FilterControlAltText="Filter start_date column"
                                                            HeaderText="Start Date" SortExpression="start_date" FilterControlWidth="75%"
                                                            PickerType="None" DataFormatString="{0:MM-dd-yyyy}" FilterDateFormat="MM-dd-yyyy"
                                                            DataType="System.DateTime" CurrentFilterFunction="EqualTo" UniqueName="start_date"
                                                            AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" Width="110px" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" Width="110px" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridDateTimeColumn DataField="end_date" FilterControlAltText="Filter end_date column"
                                                            HeaderText="End Date" SortExpression="end_date" FilterControlWidth="75%" DataFormatString="{0:MM-dd-yyyy}"
                                                            FilterDateFormat="MM-dd-yyyy" DataType="System.DateTime" PickerType="None" CurrentFilterFunction="EqualTo"
                                                            UniqueName="end_date" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" Width="110px" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" Width="110px" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="period_rate" FilterControlAltText="Filter period_rate column"
                                                            HeaderText="Rate" SortExpression="period_rate" FilterControlWidth="74%" CurrentFilterFunction="EqualTo"
                                                            UniqueName="period_rate" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" Width="90px" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="right" Width="90px" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataType="System.DateTime" HeaderText="Printed Dt" UniqueName="printed_date"
                                                            AllowFiltering="false" AllowSorting="false">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPrintedDateCoupon" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="110px" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" Width="110px" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridDateTimeColumn DataField="last_update_date" FilterControlAltText="Filter last_update_date column"
                                                            HeaderText="Updated Dt" PickerType="None" DataFormatString="{0:MM-dd-yyyy}" FilterDateFormat="MM-dd-yyyy"
                                                            SortExpression="last_update_date" FilterControlWidth="75%" DataType="System.DateTime"
                                                            CurrentFilterFunction="EqualTo" UniqueName="last_update_date" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" Width="110px" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" Width="110px" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="last_updated_by" FilterControlAltText="Filter last_updated_by column"
                                                            HeaderText="Updated By" SortExpression="last_updated_by" FilterControlWidth="75%"
                                                            CurrentFilterFunction="EqualTo" UniqueName="last_updated_by" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" Width="110px" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="left" Width="110px" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="CouponDelcmdClmn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                        </telerik:GridButtonColumn>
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
                        <telerik:RadWindow ID="rwCouponEdit" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move, Close, Resize" Width="500px" Height="180px" OnClientShow="rwCouponEdit_OnClientShow">
                            <ContentTemplate>
                                <validationsummary id="vgCouponEdit" showsummary="true" runat="server" />
                                <table width="100%" id="tblCouponEditWindow">
                                    <tr>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblStartDateCouponEdit" runat="server" Text="Start Date :" />
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadDatePicker ID="rdpStartDateCouponEdit" runat="server" MaxDate="01-01-3000"
                                                MinDate="01-01-1800" Width="100px">
                                                <DateInput ID="diStartDateCouponEdit" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1"
                                                    onkeydown="return diStartDateCouponEdit_onkeyDown(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblrfStartDateCouponEdit" runat="server" Text="*" ForeColor="Red" />
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvStartDateCouponEdit" runat="server" ControlToValidate="rdpStartDateCouponEdit"
                                            ValidationGroup="vgCouponEdit" Display="Dynamic" ErrorMessage="Please Enter Start Date"
                                            ForeColor="Red" />
                                        </td>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblEndDateCouponEdit" runat="server" Text="End Date :" />
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadDatePicker ID="rdpEndDateCouponEdit" runat="server" MaxDate="01-01-3000"
                                                MinDate="01-01-1800" Width="100px">
                                                <DateInput ID="diEndDateCouponEdit" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2"
                                                    onkeydown="return diEndDateCouponEdit_onkeyDown(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="rfEndDateCouponEdit" runat="server" Text="*" ForeColor="Red" />
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvEndDateCouponEdit" runat="server" ControlToValidate="rdpEndDateCouponEdit"
                                            ValidationGroup="vgCouponEdit" Display="Dynamic" ErrorMessage="Please Enter End Date"
                                            ForeColor="Red" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" align="left"></td>
                                        <td valign="top" align="left"></td>
                                        <td colspan="2" align="left">
                                            <asp:CompareValidator ID="cvEndDateCouponEdit" runat="server" ControlToCompare="rdpStartDateCouponEdit"
                                                ForeColor="Red" ControlToValidate="rdpEndDateCouponEdit" Display="Dynamic" ErrorMessage="End Date should be greater than Start Date"
                                                Operator="GreaterThanEqual" Type="Date" ValidationGroup="vgCouponEdit">
                                            </asp:CompareValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblRateCouponEdit" runat="server" Text="Rate :" />
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadNumericTextBox ID="rntbRateCouponEdit" runat="server" TabIndex="3" Width="100px"
                                                MaxLength="13" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="2"
                                                onkeydown="return rntbRateCouponEdit_onkeyDown(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey" />
                                            <asp:Label ID="lblrfRateCouponEdit" runat="server" Text="*" ForeColor="Red" />
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvRateCouponEdit" runat="server" ControlToValidate="rntbRateCouponEdit"
                                            ValidationGroup="vgCouponEdit" Display="Dynamic" ErrorMessage="Please Enter Rate"
                                            ForeColor="Red" />
                                        </td>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblPrintedDateCouponEdit" runat="server" Text="Printed Date :" />
                                        </td>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblPrintedDateCouponEditValue" runat="server" SkinID="NoBold" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblUpdatedDateCouponEdit" runat="server" Text="Updated Date :" />
                                        </td>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblUpdatedDateCouponEditValue" runat="server" SkinID="NoBold">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblUpdatedByCouponEdit" runat="server" Text="Updated By :" />
                                        </td>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblUpdatedByCouponEditValue" runat="server" SkinID="NoBold" />
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td colspan="4" align="center" valign="top">
                                            <telerik:RadButton ID="rbSaveCouponEdit" runat="server" Text="Save" TabIndex="4"
                                                Width="100px" ToolTip="Save" AutoPostBack="false" OnClientClicking="rbSaveCouponEdit_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCancelCouponEdit" runat="server" TabIndex="5" Text="Cancel"
                                                ToolTip="Cancel" Width="100px" AutoPostBack="false" OnClientClicked="rbCancelCouponEdit_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwError" runat="server" Title="Error(s) and Warning(s)" VisibleStatusbar="false"
                            Behaviors="Close, Move" Width="1050px" Modal="true" EnableShadow="true" KeepInScreenBounds="true">
                            <ContentTemplate>
                                <table id="tbError" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgError" runat="server" Width="99%" ResolvedRenderMode="Classisc"
                                                AllowSorting="true">
                                                <ClientSettings>
                                                    <ClientEvents OnCommand="rgError_OnCommand" OnGridCreated="rgError_OnGridCreated" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="fid_ssn,empname,error_description,error_type,cbr_out_let_err_id,member_id"
                                                    Width="99%" CommandItemDisplay="Top">
                                                    <CommandItemTemplate>
                                                        <table id="tblErrCmdItemTemp" width="100%" runat="server">
                                                            <tr>
                                                                <td></td>
                                                                <td style="width: 20px" align="right">
                                                                    <asp:ImageButton ID="imgExportToExcel" runat="server" ToolTip="Export To Excel" ImageUrl="~/Picture/ExportToExcel.gif"
                                                                        CommandName="ErrorDetails" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <ItemStyle CssClass="item-style" />
                                                    <AlternatingItemStyle CssClass="item-style" />
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: left">
                                                            There are no records to display.
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="fid_ssn" UniqueName="fid_ssn" HeaderText="SSN"
                                                            AllowSorting="false">
                                                            <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="left" Width="100px" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="member_id" UniqueName="member_id" HeaderText="Member ID"
                                                            AllowSorting="false">
                                                            <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="empname" UniqueName="empname" HeaderText="Name"
                                                            AllowSorting="false">
                                                            <HeaderStyle HorizontalAlign="Center" Width="150px" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="left" Width="150px" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="error_type" UniqueName="error_type" HeaderText="Type"
                                                            AllowSorting="false">
                                                            <HeaderStyle HorizontalAlign="Center" Width="80px" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="left" Width="80px" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="error_description" UniqueName="error_description"
                                                            HeaderText="Description" AllowSorting="false">
                                                            <HeaderStyle HorizontalAlign="Center" Width="480px" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="left" Width="480px" VerticalAlign="Top" Wrap="false" />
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
                        <asp:HiddenField ID="hfCbrOutID" runat="server" />
                        <asp:HiddenField ID="hfExcelParam" runat="server" />
                        <telerik:RadGrid ID="rgErrorDtls" runat="server" AutoGenerateColumns="true" ShowFooter="true"
                            Style="display: none;">
                            <ExportSettings OpenInNewWindow="true" FileName="Summary" ExportOnlyData="true">
                                <Excel Format="Xlsx" />
                            </ExportSettings>
                            <MasterTableView CommandItemDisplay="None" ShowGroupFooter="true" ShowHeader="true">
                                <CommandItemSettings ShowExportToExcelButton="true" />
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
