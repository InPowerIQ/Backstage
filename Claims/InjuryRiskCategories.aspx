<%@ Page Language="VB" AutoEventWireup="false" CodeFile="InjuryRiskCategories.aspx.vb"
    Inherits="Claims_InjuryRiskCategories" %>
<%@ Register Src="~/Tools/ucInsuranceInfoClient.ascx" TagName="ucInsuranceInfoClient" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmADSRiskCategories" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpADSRiskCategories" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramADSRiskCategories" runat="server" >
        <ClientEvents OnRequestStart="onRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblRiskCategories">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblRiskCategories" LoadingPanelID="ralpADSRiskCategories" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblrgRisk">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblrgRisk" LoadingPanelID="ralpADSRiskCategories" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsADSRiskCategories" runat="server">
            <script type="text/javascript" language="javascript">
                var RiskCategoriesXML = "";
                var InsFlag = "N";

                function pageLoad() {

                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                
                        BindEmptyRiskCategories();
                   
                    $telerik.findElement($find("<%= rgRiskCategories.ClientID %>").get_element(), "lnkRisKClrFilter").style.display = "none";
                    $find("<%= rgRiskCategories.ClientID %>").get_masterTableView().hideFilterItem();
                }
                function onRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("lnkFrontImg") >= 0)
                        || (args.get_eventTarget().indexOf("lnkBackImg") >= 0)
                        || (args.get_eventTarget().indexOf("lnkViewImage") >= 0)
                        || (args.get_eventTarget().indexOf("btnViewAtt") >= 0)  
                        || (args.get_eventTarget().indexOf("btnVwAttach") >= 0)) {  
                        args.set_enableAjax(false);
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
                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charCode || evt.keyCode;
                            if (keyCode === 8 || keyCode === 13) {
                                if (evt.preventDefault) {
                                    evt.preventDefault();
                                } else {
                                    evt.returnValue = false;
                                }
                            }
                        }
                    }
                }

                // Group - Start
                function imgbtnFind_OnClientClick(sender, args) {
                    if ($find("<%= rgRiskCategories.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskCategories.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes");
                        return false;
                    }
                    ucSearchGroup(" g.school_flag='Y' ", "N");
                    return false;
                }

                function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                    document.getElementById("<%= hfGroupId.ClientID %>").value = GrpID;
                    $find("<%= ucGroupForGridgrp.clientID %>" + "_rcbGroup").clearSelection();
                    $find("<%= ucGroupForGridgrp.clientID %>" + "_rcbGroup").clearItems();
                    $find("<%= ucGroupForGridgrp.clientID %>" + "_rcbGroup").set_text(GrpNum);
                    $find("<%= rtbName.ClientID %>").set_value(grpname);
                    $find("<%= rcbSports.ClientID%>").clearSelection();
                    $find("<%= rcbSports.ClientID%>").clearItems();
                    document.getElementById("<%= hfSport.ClientID %>").value = "";
                    $find("<%= rcbAthleteName.ClientID%>").clearSelection();
                    $find("<%= rcbAthleteName.ClientID%>").clearItems();
                    document.getElementById("<%= hfStud.ClientID %>").value = "";
                    $find("<%= rtbInjury.ClientID%>").set_value("");
                    BindEmptyRiskCategories();
                }

                function rcbGrp_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_selectedItem().get_value();

                    }
                }

                function rcbGrp_DropDownOpening(sender, args) {
                    if ($find("<%= rgRiskCategories.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskCategories.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes");
                        args.set_cancel(true);
                    }
                }

                function rcbGrp_DropDownClosed(sender) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                        sender.set_text("");
                        BindEmptyRiskCategories();
                    }
                    $find("<%= rcbSports.ClientID%>").clearSelection();
                    $find("<%= rcbSports.ClientID%>").clearItems();
                    document.getElementById("<%= hfSport.ClientID %>").value = "";
                    $find("<%= rcbAthleteName.ClientID%>").clearSelection();
                    $find("<%= rcbAthleteName.ClientID%>").clearItems();
                    document.getElementById("<%= hfStud.ClientID %>").value = "";
                    $find("<%= rtbInjury.ClientID%>").set_value("");
                    BindEmptyRiskCategories();
                }
                // Group - End



                // rcbSports_OnClientDropDownClosed
                function rcbSports_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfSport.ClientID%>").value = "";
                        sender.set_text("");
                        BindEmptyRiskCategories();
                    }
                    $find("<%= rcbAthleteName.ClientID%>").clearSelection();
                    $find("<%= rcbAthleteName.ClientID%>").clearItems();
                    document.getElementById("<%= hfStud.ClientID %>").value = "";
                    $find("<%= rtbInjury.ClientID%>").set_value("");
                }

                //rcbSports_OnClientItemsRequesting
                function rcbSports_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value != "") {
                        args.get_context()["grp_id"] = document.getElementById("<%= hfGroupId.ClientID %>").value;
                    }
                    else {
                        args.get_context()["grp_id"] = "0";

                    }
                }
                function rcbSports_OnclientSelectedIndexChanged(sender, args) {

                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfSport.ClientID %>").value = sender.get_value();

                    }

                }
                //rcbSports_OnClientItemsRequested
                function rcbSports_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                        comboItem.set_text("All Sports");
                        comboItem.set_value("0");
                        sender.get_items().insert(0, comboItem);
                        sender.commitChanges();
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
                function rcb_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }
                function rcbSports_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rgRiskCategories.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskCategories.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes");
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select group");
                        args.set_cancel(true);
                    }
                }



                function rcbAthleteName_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rgRiskCategories.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskCategories.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes");
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select group");
                        args.set_cancel(true);
                    }

                    if (document.getElementById("<%= hfSport.ClientID %>").value == "") {
                        alert("Please select sport");
                        args.set_cancel(true);
                    }

                }


                function rcbAthleteName_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfStud.ClientID %>").value = "";
                        sender.set_text("");
                        BindEmptyRiskCategories();
                    }
                }


                //Athlete
                function rcbAthleteName_OnClientItemsRequesting(sender, args) {

                    if (document.getElementById("<%= hfGroupId.ClientID %>").value != "") {
                        args.get_context()["grp_id"] = document.getElementById("<%= hfGroupId.ClientID %>").value;
                    }

                    else {
                        args.get_context()["grp_id"] = "0";

                    }
                    if (document.getElementById("<%= hfSport.ClientID %>").value != "") {
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["sport_id"] = document.getElementById("<%= hfSport.ClientID %>").value;
                    }
                    else {
                        args.get_context()["sport_id"] = "0";

                    }



                }

                function rcbAthleteName_OnclientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfStud.ClientID %>").value = sender.get_value();
                    }
                }
                //Empty Grid
                function BindEmptyRiskCategories() {
                    var masterTableView = $find("<%= rgRiskCategories.ClientID%>").get_masterTableView();
                    DeleteNegativeIndexItem($find("<%= rgRiskCategories.ClientID%>"));
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgRiskCategories_OnGridCreated($find("<%= rgRiskCategories.ClientID%>"), '');
                }

                //Grid Created
                function rgRiskCategories_OnGridCreated(sender, args) {
                      var browserWinHeight, decidedHt;
                    if (typeof (window.innerWidth) == 'number') {
                        browserWinHeight = window.innerHeight;
                    }
                    else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        browserWinHeight = document.documentElement.clientHeight;
                    }
                    else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        browserWinHeight = document.body.clientHeight;
                    }

                    if ($telerik.findElement($find("<%= rgRiskCategories.ClientID%>").get_element(), "lnkRiskShowFilter").innerHTML == "Show Filter") {
                        decidedHt = browserWinHeight * 0.72;
                    }
                    else {
                        decidedHt = browserWinHeight - 36;
                        decidedHt = decidedHt * 0.69;
                    }

                    if (decidedHt < 50)
                        decidedHt = 50;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }
                }

                function rgRiskCategories_OnCommand(sender, args) {
                    args.set_cancel(true);

                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        if ($find("<%= rgRiskCategories.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgRiskCategories.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgRiskCategories.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskCategories.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                            BindrgRiskCategories();
                        }

                        return false;
                    }
                }

                //Bind RiskCategories
                function BindrgRiskCategories() {
                    var masterTableView = $find("<%= rgRiskCategories.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        $find("<%= ralpADSRiskCategories.ClientID%>").show("<%= tblRiskCategories.ClientID %>");
                        PageMethods.GetInjuryDetails(masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), document.getElementById("<%= hfGroupId.ClientID %>").value, document.getElementById("<%= hfSport.ClientID %>").value, document.getElementById("<%= hfStud.ClientID %>").value, $find("<%= rtbInjury.ClientID %>").get_value(),
                                                     GetInjuryDetailsSuccess, GetInjuryDetailsFailure);

                    }
                    else {
                        BindEmptyRiskCategories();
                    }
                    return false;

                }

                // Success Event
                function GetInjuryDetailsSuccess(GetInjuryDetails) {
                    var rgRiskCategories = $find("<%= rgRiskCategories.ClientID%>").get_masterTableView();
                    ClearBatchEditingChanges($find("<%= rgRiskCategories.ClientID%>"));
                    DeleteNegativeIndexItem($find("<%= rgRiskCategories.ClientID%>"));
                    if (GetInjuryDetails.length > 0) {
                        if (GetInjuryDetails[0].ErrMsg == "SUCCESS") {
                            rgRiskCategories.set_virtualItemCount(GetInjuryDetails[0].RowCount);
                            rgRiskCategories.set_dataSource(GetInjuryDetails);
                            rgRiskCategories.clearSelectedItems();
                            rgRiskCategories.dataBind();
                            rgRiskCategories_OnGridCreated($find("<%= rgRiskCategories.ClientID%>"), '');
                            if (rgRiskCategories.get_selectedItems().length == 0)
                                rgRiskCategories.selectItem(rgRiskCategories.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(GetInjuryDetails[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyRiskCategories();
                    }
                    $find("<%= ralpADSRiskCategories.ClientID%>").hide("<%= tblRiskCategories.ClientID%>");
                }

                // Failure Event
                function GetInjuryDetailsFailure(result) {
                    $find("<%= ralpADSRiskCategories.ClientID%>").hide("<%= tblRiskCategories.ClientID%>");
                    alert(result.get_message());
                }


                function rbGetInjuryDetails_OnClientClicking() {
                    if ($find("<%= rgRiskCategories.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskCategories.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes");
                        return false;
                    }
                    if ($find("<%= rtbInjury.ClientId %>").get_value() != "") {
                        BindrgRiskCategories();
                        return false;
                    }
                    if ((document.getElementById("<%=hfSport.ClientID %>").value != "") && (document.getElementById("<%=hfStud.ClientID %>").value != "")) {
                        BindrgRiskCategories(); 
                        return false;
                    }
                    else {
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select group or injury");
                            BindEmptyRiskCategories();
                            return false;
                        }
                        if ((document.getElementById("<%=hfSport.ClientID %>").value == "") && ($find("<%=rtbInjury.ClientId %>").get_value() == "")) {
                            alert("Please select athlete or injury");
                            BindEmptyRiskCategories();
                            return false;
                        }
                        if ((document.getElementById("<%=hfSport.ClientID %>").value != "") && (document.getElementById("<%=hfStud.ClientID %>").value == "")) {
                            alert("Please select athlete");
                            BindEmptyRiskCategories();
                            return false;
                        }
                        BindrgRiskCategories();
                    }

                }

                //ClearFilter
                function lnkRisKClrFilter_OnClientClick(sender, args) {

                    if ($find("<%= rgRiskCategories.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskCategories.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes");
                        return false;
                    }
                    clearFilter();

                    return false;
                }


                // OnclientClick - Refresh
                function imgRiskRefresh_OnClientClick(sender, args) {
                    if ((document.getElementById("<%= hfStud.ClientID%>").value == "") && (document.getElementById("<%= rtbInjury.ClientID%>").value == "")) {
                        alert("Please select athlete or injury");
                        BindEmptyRiskCategories();
                        return false;
                    }
                    if ((document.getElementById("<%= hfSport.ClientID%>").value == "") && (document.getElementById("<%= rtbInjury.ClientID%>").value == "")) {
                        alert("Please select sport or injury");
                        BindEmptyRiskCategories();
                        return false;
                    }
                    if ((document.getElementById("<%= hfGroupId.ClientID%>").value == "") && (document.getElementById("<%= rtbInjury.ClientID%>").value == "")) {
                        alert("Please select Group or injury");
                        BindEmptyRiskCategories();
                        return false;
                    }

                    if ($find("<%= rgRiskCategories.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgRiskCategories.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgRiskCategories.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskCategories.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel changes.");
                            return false;
                        }
                        BindrgRiskCategories();
                    }

                    return false;

                }

                // Function- Clear Filter
                function clearFilter() {
                    var rgRiskCategories = $find("<%= rgRiskCategories.ClientID%>");
                    var filterRow = $telerik.$(rgRiskCategories.get_element()).find(".rgFilterRow");


                    var date = $telerik.findElement(filterRow[0], "injury_date");
                    var inj_inc_id = $telerik.findElement(filterRow[0], "inj_inc_id");
                    var body_area = $telerik.findElement(filterRow[0], "body_area");

                    var body_part = $telerik.findElement(filterRow[0], "body_part");
                    var Injury_side = $telerik.findElement(filterRow[0], "Injury_side");
                    var risk_desc = $telerik.findElement(filterRow[0], "risk_code");
                    var status = $telerik.findElement(filterRow[0], "status");
                    rgRiskCategories.get_masterTableView().get_filterExpressions().clear();
                    if (date.value != "" || inj_inc_id.value != "" || body_area.value != "" || body_part.value != "" || Injury_side.value != "" ||
                        risk_desc.value != "" || status.value != "") {
                        BindrgRiskCategories();
                    }

                    date.value = "";
                    inj_inc_id.value = "";
                    body_area.value = "";
                    body_part.value = "";
                    Injury_side.value = "";
                    risk_desc.value = "";
                    status.value = "";
                    return false;
                }

                // OnClientClick - Show Filter
                function lnkRiskShowFilter_OnClientClick(sender, args) {
                    if ($find("<%= rgRiskCategories.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgRiskCategories.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgRiskCategories.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskCategories.ClientID %>").get_masterTableView())) == true) {
                            alert("Please save or cancel changes.");
                            return false;
                        }

                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgRiskCategories.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgRiskCategories.ClientID%>").get_element(), "lnkRisKClrFilter").style.display = "";
                            rgRiskCategories_OnGridCreated($find("<%= rgRiskCategories.ClientID%>"), '');
                        }
                        else {

                            $find("<%= rgRiskCategories.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgRiskCategories.ClientID%>").get_element(), "lnkRisKClrFilter").style.display = "none";
                            clearFilter();
                        }
                    }
                    return false;
                }

                function ClearBatchEditingChanges(sender) {
                    $find("<%= rlbRiskCategories.ClientID %>").get_items().clear();
                    RiskCategoriesXML = "";
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                    sender.repaint();
                    return false;
                }

                // Fucntion - DeleteNegativeIndexItem
                function DeleteNegativeIndexItem(sender) {
                    var masterTableView = sender.get_masterTableView();
                    var itemCount = masterTableView.get_dataItems().length;
                    if (itemCount > 0) {
                        for (var itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                            if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                            }
                            else
                                break;
                        }
                    }
                }


                function rgRiskCategories_OnRowDataBound(sender, args) {
                    var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                    var cells = Row.get_element().cells

                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "InjuryDtl").onclick = function () {lnkInjuryDtl_OnClientClick(args.get_item().get_itemIndexHierarchical()) };
                     
                    var high_risk_flag = args.get_dataItem()["high_risk_flag"];
                    var cbHighRisk = args.get_item().findElement("cbHighRisk");
                    if (cbHighRisk != null) {
                                if (high_risk_flag == "Y")
                                {
                                    
                            cbHighRisk.checked = true;
                                }
                        else
                                {
                            cbHighRisk.checked = false;
                                }
                    }
                   
                }

                function rgRiskCategories_OnBatchEditOpening(sender, args) {
                  
                    if ((args.get_columnUniqueName() == "injury_date") || (args.get_columnUniqueName() == "inj_inc_id") || (args.get_columnUniqueName() == "body_area") || (args.get_columnUniqueName() == "body_part") || (args.get_columnUniqueName() == "Injury_side") || (args.get_columnUniqueName() == "status") || (args.get_columnUniqueName() == "InjuryDtl")) {
                        if (args.get_row().control.get_itemIndexHierarchical() >= 0) {
                            args.set_cancel(true);
                        }
                    }
                    else {
                        args.set_cancel(false);
                    }

                }
                function rgRiskCategories_OnBatchEditOpened(sender, args) {
                   if (args.get_columnUniqueName() == "risk_code") {
                        var rcbRiskCategories = $telerik.findControl(args.get_cell(), "rcbRiskCategories");
                        if (rcbRiskCategories != null) {
                            rcbRiskCategories.clearItems();
                        }
                        rgRiskCategories_OnGridCreated($find("<%= rgRiskCategories.ClientID%>"), '');
                    }
   
                }

                function RiskCategoriesSaveChanges_OnClientClick() {
                    
                    var rgRiskCategories = $find("<%= rgRiskCategories.ClientID %>");
                    if (!rgRiskCategories.get_batchEditingManager().hasChanges(rgRiskCategories.get_masterTableView())) {
                        alert("No Changes to save.");
                    }
                    else {
                        var result;
                        if (rgRiskCategories.get_batchEditingManager().hasChanges(rgRiskCategories.get_masterTableView())) {
                            result = FormRiskCategoriesXML();
                            if (result == false) {
                                return false;
                            }
                            $find("<%= ralpADSRiskCategories.ClientID %>").show("<%= tblRiskCategories.ClientID %>");
                            PageMethods.RiskCategoriesUpdate("<injury>" + RiskCategoriesXML + "</injury>", RiskCategoriesUpdateSuccess, RiskCategoriesUpdateFailure);
                        }
                    }
                    return false;
                }

                function RiskCategoriesUpdateSuccess(result) {
                    if (result == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgRiskCategories.ClientID %>"));
                        BindrgRiskCategories();
                    }
                    else {
                        alert(result);
                    }
                    $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblRiskCategories.ClientID %>");
                }

                function RiskCategoriesUpdateFailure(result) {
                    $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblRiskCategories.ClientID %>");
                    alert(result.get_message());
                }

                function ibRiskCategoriesCancelChanges_OnClientClick() {
                    var rgRiskCategories = $find("<%= rgRiskCategories.ClientID %>");
                    if ($find("<%= rgRiskCategories.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                        if (rgRiskCategories.get_batchEditingManager().hasChanges(rgRiskCategories.get_masterTableView()) == true) {
                            if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                                return false;

                            }
                            ClearBatchEditingChanges(rgRiskCategories);
                            DeleteNegativeIndexItem(rgRiskCategories);
                        }
                        BindrgRiskCategories();
                    }
                    return false;
                }


                function FormRiskCategoriesXML() {
                    
                    RiskCategoriesXML = "";
                    var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                    var rlbRiskCategories = $find("<%= rlbRiskCategories.ClientID %>");
                    var listBoxItemCount = rlbRiskCategories.get_items().get_count();
                    for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlbRiskCategories.getItem(listItemIndex);
                        AppendRiskCategoriesXML(item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_value());
                    }
                }

                function AppendRiskCategoriesXML(InjRiscCatId, HighRisk, InjIncId) {
                   
                    RiskCategoriesXML = RiskCategoriesXML + "<risk><inj_inc_id>" + InjIncId + "</inj_inc_id>";
                    RiskCategoriesXML = RiskCategoriesXML + "<inj_ris_cat_id>" + InjRiscCatId + "</inj_ris_cat_id>";
                    RiskCategoriesXML = RiskCategoriesXML + "<high_risk_flag>" + HighRisk + "</high_risk_flag></risk>";
                    
                    
                }


                function rgRiskCategories_OnBatchEditCellValueChanged(sender, args) {
                    
                    
                        if (args.get_columnUniqueName() == "risk_code" || args.get_columnUniqueName() == "inj_ris_cat_id" || args.get_columnUniqueName() == "high_risk_flag") {
                            var dataItem = args.get_row().control;
                            var inj_inc_id = dataItem.getDataKeyValue("inj_inc_id");
                            var OldRiskCategory = dataItem.getDataKeyValue("inj_ris_cat_id");
                            var OldHighRisk = dataItem.getDataKeyValue("high_risk_flag");

                            if (args.get_columnUniqueName() == "inj_ris_cat_id") {
                                var NewRiskCategory = args.get_editorValue().toUpperCase();
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "high_risk_flag")) == true) {
                                    NewHighRisk = "Y";
                                }
                                else {
                                    NewHighRisk = "N";
                                }
                            }

                            if (args.get_columnUniqueName() == "high_risk_flag") {
                               
                                var NewHighRisk = args.get_editorValue()
                                if (args.get_editorValue() == true) {
                                    NewHighRisk = "Y";
                                }

                                else {
                                    NewHighRisk = "N";
                                }
                                var NewRiskCategory = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "inj_ris_cat_id"));
                            }
                        }


                        var rlbRiskCategories = $find("<%= rlbRiskCategories.ClientID %>");
                        var matchItem = rlbRiskCategories.findItemByValue(inj_inc_id);
                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(NewRiskCategory + "|" + NewHighRisk);
                            item.set_value(inj_inc_id);
                            rlbRiskCategories.trackChanges();
                            rlbRiskCategories.get_items().add(item);
                            rlbRiskCategories.commitChanges();
                        }
                        else {
                            if (NewRiskCategory != OldRiskCategory || NewHighRisk != OldHighRisk) {
                                matchItem.set_text(NewRiskCategory + "|" + NewHighRisk);
                            }
                            else {
                                rlbRiskCategories.trackChanges();
                                rlbRiskCategories.get_items().remove(matchItem);
                                rlbRiskCategories.commitChanges();
                            }
                        }
               }
               


                function rcbRiskCategories_OnClientDropDownClosed(sender, args) {
                  
                    if (sender.get_value() != "") {
                        if (sender.get_highlightedItem() != null) {
                            $find(sender.get_id().replace("risk_code_rcbRiskCategories", "inj_ris_cat_id_rtbInj")).set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                    else {
                        sender.set_text("");
                        $find(sender.get_id().replace("risk_code_rcbRiskCategories", "inj_ris_cat_id_rtbInj")).set_value("");
                    }
                }


                // BatchEditClosed
                function rgRiskCategories_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "risk_code") {
                        rgRiskCategories_OnGridCreated($find("<%= rgRiskCategories.ClientID%>"), '');
                    }
                }

                function lnkInjuryDtl_OnClientClick(Index) {
                   
                    var masterTableView = $find("<%= rgRiskCategories.ClientID %>").get_masterTableView();
                    document.getElementById("<%= hfInjID.ClientID %>").value = $find("<%= rgRiskCategories.ClientID %>").get_masterTableView().get_dataItems()[Index].getDataKeyValue("inj_inc_id");
                    $find("<%= rwInjury.ClientID%>").show();
                    $find("<%= rwInjury.ClientID%>").set_height("575px");
                    $find("<%= rtsInjuryInfo.ClientID %>").findTabByValue("InjuryDetails").select();
                    rtsInjuryInfo_OnClientTabSelected($find("<%= rtsInjuryInfo.ClientID %>"), '');
                    return false;
                }

                function rwInjury_OnClientShow(sender, args) {
                    rgInj_OnGridCreated($find("<%= rgInjDet.ClientID %>"), '');
                    rgInj_OnGridCreated($find("<%= rgReferral.ClientID %>"), '');
                    rgInj_OnGridCreated($find("<%= rgAttachments.ClientID %>"), '');
                    rgInj_OnGridCreated($find("<%= rgInjNotes.ClientID %>"), '');
                }

               
                //-----Radwindow containing Injury Details, Referral and Attachment tabs----Begin //
             
                function rtsInjuryInfo_OnClientTabSelected(sender, args) {
                    if (sender.get_selectedTab().get_value() == "InjuryDetails") {
                        BindInjDetEmptyGrid();
                        BindInjDetGrid();
                    }
                    else if (sender.get_selectedTab().get_value() == "Referrals") {
                        BindReferral();
                    }
                    else if (sender.get_selectedTab().get_value() == "Notes") {
                        BindInjNotes();
                    }
                    else if (sender.get_selectedTab().get_value() == "Attachments") {
                        BindAttachments();
                    }
                }

                // Injury Details tab - Begin //
                function BindInjDetEmptyGrid() {
                    var rgInjDet = $find("<%= rgInjDet.ClientID %>").get_masterTableView();
                    rgInjDet.set_virtualItemCount(0);
                    rgInjDet.set_dataSource(new Array());
                    rgInjDet.dataBind();
                    rgInjDet.get_element().style.height = "17" + "px";
                }

                function BindInjDetGrid() {
                   
                    $find("<%= ralpADSRiskCategories.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
                    var inj_inc_id = document.getElementById("<%=hfInjID.ClientID %>").value;
                    wsClaims.GetInjDet(inj_inc_id, GetInjDetSuccess, GetInjDetFailure);
                    wsClaims.GetIncidentInfo(inj_inc_id, GetIncidentInfoSuccess, GetIncidentInfoFailure);
                }

                function GetInjDetSuccess(Result) {
                    var rgInjDet = $find("<%= rgInjDet.ClientID %>").get_masterTableView();

                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgInjDet.set_dataSource(Result)
                            rgInjDet.dataBind();
                            rgInj_OnGridCreated($find("<%= rgInjDet.ClientID %>"), '');
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindInjDetEmptyGrid();
                    }
                    $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                }

                function GetInjDetFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                }

                // Common Grid Created for Injury Details, Referrals, Attachments girds
                function rgInj_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var rwInjury = $find("<%= rwInjury.ClientID%>");
                    var gridMaxHt = 150;
                    var SelectedTable;
                    if (sender == $find("<%= rgInjDet.ClientID %>")) {
                        gridMaxHt = 100;
                    }
                    else {
                        gridMaxHt = 250;
                    }

                    if (sender.get_masterTableView() != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    }

                    if (scrollArea != null && dataHeight != null) {
                        if (gridMaxHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = gridMaxHt + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                    if (sender == $find("<%= rgInjDet.ClientID %>")) {
                        SelectedTable = document.getElementById("<%= tblInjuryDetail.ClientID %>");
                    } else if (sender == $find("<%= rgReferral.ClientID %>")) {
                        SelectedTable = document.getElementById("<%= tblReferral.ClientID %>");
                    }
                    else if (sender == $find("<%= rgInjNotes.ClientID %>")) {
                        SelectedTable = document.getElementById("<%= tblInjNotes.ClientID %>");
                    }
                    else if (sender == $find("<%= rgAttachments.ClientID %>")) {
                        SelectedTable = document.getElementById("<%= tblAttachments.ClientID %>");
                    }
                    if (rwInjury != null) {
                        rwInjury.set_height(SelectedTable.clientHeight + 90 + "px");
                    }
                }

                function GetIncidentInfoSuccess(result) {
                       if (result.split("|")[0] == "SUCCESS") {
                        if (document.getElementById("<%= hfStud.ClientID %>").value != "") {
                            $find("<%= rwInjury.ClientID %>").set_title("Injury ID: " + document.getElementById("<%= hfInjID.ClientID %>").value + "/" + " " + "Student: " + $find("<%= rcbAthleteName.ClientID %>").get_text() + "Injury Date: " + result.split("|")[1]);
                        }
                        else {
                            $find("<%= rwInjury.ClientID %>").set_title("Injury ID: " + $find("<%= rgRiskCategories.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("inj_inc_id") + "/" + " " + "Injury Date: " + result.split("|")[1]);
                        }
                        $find("<%= rtbInjuryDate.ClientID %>").set_value(result.split("|")[1]);
                $find("<%= rtbSport.ClientID %>").set_value(result.split("|")[2]);
                $find("<%= rtbAthTrainer.ClientID %>").set_value(result.split("|")[3]);
                $find("<%= rtbSuperPhys.ClientID %>").set_value(result.split("|")[4]);
                $find("<%= rtbBodyArea.ClientID %>").set_value(result.split("|")[5]);
                $find("<%= rtbBodyPart.ClientID %>").set_value(result.split("|")[6]);
                $find("<%= rtbSide.ClientID %>").set_value(result.split("|")[7]);
                $find("<%= rtbStatus.ClientID %>").set_value(result.split("|")[8]);
                $find("<%= rtbPlayStatus.ClientID %>").set_value(result.split("|")[9]);

                if (result.split("|")[8] == "CLOSED") {
                    document.getElementById("<%= lblClosedDate.ClientID %>").style.color = "#000000";
                    document.getElementById("<%= rtbClosedDate.ClientID %>").disabled = false;
                    $find("<%= rtbClosedDate.ClientID %>").set_value(result.split("|")[10]);
                }
                else {
                    document.getElementById("<%= rtbClosedDate.ClientID %>").disabled = true;
                    document.getElementById("<%= lblClosedDate.ClientID %>").style.color = "#D3D3D3";
                    $find("<%= rtbClosedDate.ClientID %>").set_value("");
                }

                $find("<%= rtbEnteredBy.ClientID %>").set_value(result.split("|")[11]);
                if (result.split("|")[12] == "Y")
                    document.getElementById("<%= cbMaintenance.ClientID %>").checked = true;
                else
                    document.getElementById("<%= cbMaintenance.ClientID %>").checked = false;

                $find("<%= rtbIntATEval.ClientID %>").set_value(result.split("|")[13]);

                if (result.split("|")[14] == "Y")
                    document.getElementById("<%= cbAthletRelatInjFlag.ClientID %>").checked = true;
                else
                    document.getElementById("<%= cbAthletRelatInjFlag.ClientID %>").checked = false;

                $find("<%= rtbNotes.ClientID %>").set_value(result.split("|")[15]);


                 if (result.split("|")[16] == "Y")
                    document.getElementById("<%= cbHighRiskView.ClientID %>").checked = true;
                else
                    document.getElementById("<%= cbHighRiskView.ClientID %>").checked = false;


            }
            else {
                alert(result.split("|")[1]);
            }
            $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
        }

                function GetIncidentInfoFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                }

                function rgInjDet_OnRowDataBound(sender, args) {
                    args.get_item().get_cell("injury").title = args.get_dataItem()["injury"];
                    args.get_item().get_cell("severity").title = args.get_dataItem()["sev_long_desc"];
                }
                // Injury Details tab - End //

                // Referral tab - Begin //
                function BindReferral() {
                    $find("<%= ralpADSRiskCategories.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
                    wsClaims.GetReferral(document.getElementById("<%=hfInjID.ClientID %>").value, GetReferralSuccess, GetReferralFailure);
                }

                function BindReferralEmptyGrid() {
                    var rgReferral = $find("<%= rgReferral.ClientID%>").get_masterTableView();
                    rgReferral.set_virtualItemCount(0);
                    rgReferral.set_dataSource(new Array());
                    rgReferral.dataBind();
                    rgInj_OnGridCreated($find("<%= rgReferral.ClientID %>"), '');
                }

                function GetReferralSuccess(Result) {
                    var rgReferral = $find("<%= rgReferral.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgReferral.set_dataSource(Result)
                            rgReferral.dataBind();
                            rgInj_OnGridCreated($find("<%= rgReferral.ClientID %>"), '');
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindReferralEmptyGrid();
                    }
                    $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                }

                function GetReferralFailure(result) {
                    $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                    alert(result.get_message());
                }

                function rgReferral_OnRowDataBound(sender, args) {
                    var imgRefView = document.createElement("input");
                    imgRefView.src = "../Picture/ViewIcon.png";
                    imgRefView.type = "image";
                    imgRefView.style.height = '18px';
                    imgRefView.style.width = '18px';
                    imgRefView.title = "View";
                    imgRefView.setAttribute("onclick", "return imgRefView_OnClientClick(this); return false;");
                    if (args.get_item().get_cell("ReferralView").children.length >= 1) {
                        args.get_item().get_cell("ReferralView").removeChild(args.get_item().get_cell("ReferralView").childNodes[1]);
                    }
                    args.get_item().get_cell("ReferralView").appendChild(imgRefView);
                }

                function imgRefView_OnClientClick(sender) {
                    $find("<%= ralpADSRiskCategories.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
                    var ItemIndex = sender.parentElement.parentElement.rowIndex - 1;
                    var rgReferral = $find("<%= rgReferral.ClientID%>");
                    rgReferral.get_masterTableView().clearSelectedItems();
                    rgReferral.get_masterTableView().get_dataItems()[ItemIndex].set_selected(true);
                    var paramlist = "+P_IRI_ID=" + rgReferral.get_masterTableView().get_dataItems()[ItemIndex].getDataKeyValue("iri_id") + "+P_ADD_PATH=Y";
                    PageMethods.RunTelerikReport(paramlist, RunTelerikReportSuccess, RunTelerikReportFailure)
                    return false;
                }

                function RunTelerikReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                        $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                        alert(retval.split("|")[0]);
                    }
                }

                function RunTelerikReportFailure(retval) {
                    $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                    alert(retval.get_message());
                }

                // Referral tab - End //

                // Notes tab - Begin //
                function BindInjNotes() {
                    $find("<%= ralpADSRiskCategories.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
                    wsClaims.GetInjuryNote(document.getElementById("<%=hfInjID.ClientID %>").value, GetInjuryNoteSuccess, GetInjuryNoteFailure);
                }

                function BindNotesEmptyGrid() {
                    var rgInjNotes = $find("<%= rgInjNotes.ClientID%>").get_masterTableView();
                    rgInjNotes.set_virtualItemCount(0);
                    rgInjNotes.set_dataSource(new Array());
                    rgInjNotes.dataBind();
                    rgInj_OnGridCreated($find("<%= rgInjNotes.ClientID %>"), '');
                }

                function GetInjuryNoteSuccess(Result) {
                    var rgInjNotes = $find("<%= rgInjNotes.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgInjNotes.set_dataSource(Result)
                            rgInjNotes.dataBind();
                            rgInj_OnGridCreated($find("<%= rgInjNotes.ClientID %>"), '');
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindNotesEmptyGrid();
                    }
                    $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                }

                function GetInjuryNoteFailure(result) {
                    $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                    alert(result.get_message());
                }


                // Attachment tab- Begin //

                function rgAttachments_OnRowDataBound(sender, args) {
                    var imgAttchView = document.createElement("input");
                    imgAttchView.src = "../Picture/ViewIcon.png";
                    imgAttchView.type = "image";
                    imgAttchView.style.height = '18px';
                    imgAttchView.style.width = '18px';
                    imgAttchView.title = "View";
                    imgAttchView.setAttribute("onclick", "return imgAttchView_OnClientClick(this); return false;");
                    if (args.get_item().get_cell("ViewAttach").children.length >= 1) {
                        args.get_item().get_cell("ViewAttach").removeChild(args.get_item().get_cell("ViewAttach").childNodes[1]);
                    }
                    args.get_item().get_cell("ViewAttach").appendChild(imgAttchView);
                }

                function BindAttachments() {
                    $find("<%= ralpADSRiskCategories.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
                    wsClaims.GetAttachments(document.getElementById("<%=hfInjID.ClientID %>").value, GetAttachmentsSuccess, GetAttachmentsFailure);
                }

                function BindAttachmentsEmptyGrid() {
                    var rgAttachments = $find("<%= rgAttachments.ClientID%>").get_masterTableView();
                    rgAttachments.set_virtualItemCount(0);
                    rgAttachments.set_dataSource(new Array());
                    rgAttachments.dataBind();
                    rgInj_OnGridCreated($find("<%= rgAttachments.ClientID %>"), '');
                }

                function GetAttachmentsSuccess(Result) {
                    var rgAttachments = $find("<%= rgAttachments.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgAttachments.set_dataSource(Result)
                            rgAttachments.dataBind();
                            rgInj_OnGridCreated($find("<%= rgAttachments.ClientID %>"), '');
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindAttachmentsEmptyGrid();
                    }
                    $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                }

                function GetAttachmentsFailure(result) {
                    $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                    alert(result.get_message());
                }
                // Showing Attachment file //
                function imgAttchView_OnClientClick(sender) {
                    $find("<%= ralpADSRiskCategories.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
                    var rgAttachments = $find("<%= rgAttachments.ClientID %>");
                    var ItemIndex = sender.parentElement.parentElement.rowIndex - 1;
                    rgAttachments.get_masterTableView().clearSelectedItems();
                    rgAttachments.get_masterTableView().get_dataItems()[ItemIndex].set_selected(true);
                    wsClaims.GetAttachmentImage(rgAttachments.get_masterTableView().get_dataItems()[ItemIndex].getDataKeyValue("att_id"), RunInjAttachmentSuccess, RunInjAttachmentFailure);
                    return false;
                }

                function RunInjAttachmentSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        document.getElementById("<%= btnRMI.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                    }
                    $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                    return false;
                }

                function RunInjAttachmentFailure(retval) {
                    $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                    alert(retval.get_message());
                }

                // Added by Dhivyalakshmi S on 01-29-2019 - For Insurance Button - For Insurance Button
                function imgStuInsurance_OnClientClick(sender, args) {
                     InsFlag = "Y";
                    if ($find("<%= rgRiskCategories.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskCategories.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes");
                        return false;
                    }
                 
                    if ($find("<%= rtbInjury.ClientId %>").get_value() == "") {    
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select group or injury");                          
                            return false;
                        }
                        if ((document.getElementById("<%=hfSport.ClientID %>").value == "") && ($find("<%=rtbInjury.ClientId %>").get_value() == "")) {
                            alert("Please select athlete or injury");
                            return false;
                        }
                        if ((document.getElementById("<%=hfSport.ClientID %>").value != "") && (document.getElementById("<%=hfStud.ClientID %>").value == "")) {
                            alert("Please select athlete");
                            return false;
                        }
                    }
                    if (document.getElementById("<%=hfStud.ClientID %>").value == "") {
                        PageMethods.StudentInsurance($find("<%= rtbInjury.ClientID %>").get_value(), function StudentInsuranceSuccess(result) {
                            if (result.split("|")[0] == "SUCCESS") {
                                if (result.split("|")[1] == "") {
                                    alert("Please enter valid Injury ID");
                                }
                                else {
                                    studentInsurance(result.split("|")[1], result.split("|")[2]);
                                }                              
                            }
                            else {
                                alert(result.split("|")[1]);
                            }

                        }, function StudentInsuranceFailure(result) {
                            alert(result.get_message());
                            $find("<%= ralpADSRiskCategories.ClientID %>").hide("<%= tblucIns.ClientID %>");
                            });
                        return false;
                    }
                    else {
                        studentInsurance(document.getElementById("<%= hfStud.ClientID %>").value, document.getElementById("<%= hfGroupId.ClientID %>").value);
                    }
                    return false;
                }

                 function rwInsurance_OnClientShow(sender, args) {
                     rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceInfoClient.ClientID %>" + "_rgInsurance"), '');                   
                    ucInsuranceInfoClient_ClientLoad();

                }
               
                function rwInsurance_OnClientClose(sender, args) {
                    document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfStudentid").value = "";
                    InsFlag = "N";                   
                }
                   
                function studentInsurance(StuId, GroupId) {
                    document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfStudentid").value = StuId;
                    document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfSelectedGrpID").value = GroupId;
                    document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfClaimSource").value = "ALL";
                    document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfAddInsurance").value = "No";

                    $find("rwInsurance").set_title("Student Insurance Info");
                    $find("rwInsurance").show();
                    return false;
                }

               

           
           </script>
        </telerik:RadScriptBlock>
        <table id="tblRiskCategories" runat="server" width="100%">
            <tr>
                <td>
                    <table width="100%">
                        <tr>
                            <td width="70px">
                                <asp:ImageButton ID="imgbtnFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Groups" OnClientClick="return imgbtnFind_OnClientClick(this);" />
                            </td>
                            <td style="width: 100px">
                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num:"></asp:Label>
                            </td>
                            <td style="width: 175px">
                                <UC:ucGroupForGrid ID="ucGroupForGridgrp" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" />
                            </td>
                            <td>
                                <asp:Label ID="lblGrpName" runat="server" ForeColor="Red" Text=""></asp:Label>
                            </td>
                            <td style="width: 90px">
                                <asp:Label ID="lblName" runat="server" Text="Name:"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="320PX">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="6">
                                <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                            </td>
                        </tr>
                    </table>
                    <table width="100%">
                        <tr>
                            <td style="width: 73px;">
                                <asp:ImageButton ID="imgStuInsurance" runat="server" ImageUrl="~/Picture/InsuranceIcon.png"
                                    OnClientClick="return imgStuInsurance_OnClientClick(this);" Width="20px" ToolTip="Insurance"
                                    Height="20px" />
                            </td>
                            <td style="width: 98px;">
                                <asp:Label ID="lblSport" runat="server" Text="Sport:"></asp:Label>
                            </td>
                            <td style="width: 180px">
                                <telerik:RadComboBox ID="rcbSports" runat="server" Filter="StartsWith" AppendDataBoundItems="true"
                                    EmptyMessage="All Sports" DataTextField="description" DataValueField="sport_id"
                                    TabIndex="2" OnClientKeyPressing="rcb_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbSports_OnclientSelectedIndexChanged"
                                    AutoPostBack="false" DropDownWidth="200px" EnableLoadOnDemand="true" OnClientDropDownOpening="rcbSports_OnClientDropDownOpening"
                                    OnClientItemsRequesting="rcbSports_OnClientItemsRequesting" OnClientItemsRequested="rcbSports_OnClientItemsRequested"
                                    Width="170px" ClientEvents-OnKeyPress="RestrictEnterKey" OnClientDropDownClosed="rcbSports_OnClientDropDownClosed">
                                    <WebServiceSettings Path="InjuryRiskCategories.aspx" Method="GetSports">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblErrSport" runat="server" ForeColor="Red" Text=""></asp:Label><br />
                            </td>
                            <td style="width: 90px">
                                <asp:Label ID="lblAthleteName" runat="server" Text="Athlete Name:"></asp:Label>
                            </td>
                            <td style="width: 180px">
                                <telerik:RadComboBox ID="rcbAthleteName" MarkFirstMatch="true" runat="server" Filter="StartsWith"
                                    DropDownWidth="200px" OnClientKeyPressing="rcb_OnClientKeyPressing" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                    OnClientItemsRequesting="rcbAthleteName_OnClientItemsRequesting" AppendDataBoundItems="true"
                                    TabIndex="3" OnClientSelectedIndexChanged="rcbAthleteName_OnclientSelectedIndexChanged"
                                    EnableLoadOnDemand="true" DataTextField="name" DataValueField="stu_id" OnClientDropDownOpening="rcbAthleteName_OnClientDropDownOpening"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" OnClientDropDownClosed="rcbAthleteName_OnClientDropDownClosed">
                                    <WebServiceSettings Path="InjuryRiskCategories.aspx" Method="GetAthleteName">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td style="width: 60px">
                                <asp:Label ID="lblInjury" runat="server" Text="Injury Id:"></asp:Label>
                            </td>
                            <td style="width: 200px">
                                <telerik:RadTextBox ID="rtbInjury" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbGetInjuryDetails" runat="server" AutoPostBack="false" Text="Get Injury Details"
                                    OnClientClicking="rbGetInjuryDetails_OnClientClicking" TabIndex="5">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                    
                    <table id="tblrgRisk" runat="server" cellpadding="0" cellspacing="0" style="width: 100%;
                        margin-left: 2px;">
                        <tr>
                            <td align="center">
                                <telerik:RadGrid ID="rgRiskCategories" runat="server" GridLines="None" AutoGenerateColumns="false"
                                    Width="100%" AllowFilteringByColumn="true" ResolvedRenderMode="Classic" AllowSorting="true"
                                     PageSize="1000" >
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgRiskCategories_OnGridCreated" OnBatchEditOpening="rgRiskCategories_OnBatchEditOpening"
                                            OnBatchEditOpened="rgRiskCategories_OnBatchEditOpened" OnCommand="rgRiskCategories_OnCommand"
                                            OnBatchEditClosed="rgRiskCategories_OnBatchEditClosed" OnRowDataBound="rgRiskCategories_OnRowDataBound"
                                            OnBatchEditCellValueChanged="rgRiskCategories_OnBatchEditCellValueChanged" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="Top" HeaderStyle-Font-Bold="true"
                                        ClientDataKeyNames="inj_inc_id,inj_ris_cat_id,high_risk_flag" TableLayout="Fixed" EditMode="Batch">
                                        <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                        <CommandItemSettings AddNewRecordText="Injury Details" ShowAddNewRecordButton="false"
                                            ShowRefreshButton="true" />
                                        <NoRecordsTemplate>
                                            <div align="center">
                                                There are no records to display</div>
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table id="tblRiskCat" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px; white-space: nowrap;">
                                                        <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                            ToolTip="Save changes" OnClientClick="return RiskCategoriesSaveChanges_OnClientClick(this)" />
                                                    </td>
                                                    <td style="width: 75px; white-space: nowrap;">
                                                        <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return RiskCategoriesSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 20px; white-space: nowrap;">
                                                        <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                            ToolTip="Cancel changes" OnClientClick="return ibRiskCategoriesCancelChanges_OnClientClick(this)" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibRiskCategoriesCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap; width: 70px;" align="right">
                                                        <asp:LinkButton ID="lnkRisKClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkRisKClrFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap; width: 63px;" align="right">
                                                        <asp:LinkButton ID="lnkRiskShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkRiskShowFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap;" width="20px;" align="right">
                                                        <asp:ImageButton ID="imgRiskRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRiskRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridDateTimeColumn DataField="injury_date" HeaderText="Injury Date" DataFormatString="{0:MM-dd-yyyy}"
                                                FilterControlWidth="70%" HeaderStyle-Width="90px" DataType="System.DateTime"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                SortExpression="injury_date" FilterDateFormat="MM-dd-yyyy" UniqueName="injury_date">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Font-Bold="true"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridTemplateColumn DataField="high_risk_flag" FilterControlAltText="Filter inj_inc_id column"
                                    AllowFiltering="false" HeaderText="High Risk?" SortExpression="inj_inc_id" UniqueName="high_risk_flag"
                                    AutoPostBackOnFilter="True"  CurrentFilterFunction="StartsWith" 
                                    FilterControlWidth="100%">                                                
                                                <EditItemTemplate>
                                                     <asp:CheckBox ID="cbHighRisk" runat="server"/>
                                           </EditItemTemplate>
                                                <ItemTemplate>
                                        <asp:CheckBox ID="cbHighRisk" runat="server"  Enabled="false"/>
                                    </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Width="70px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" Width="70px" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn HeaderText="Injury Id" DataField="inj_inc_id" FilterControlWidth="70%"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlAltText="Filter inj_inc_id column"
                                                SortExpression="inj_inc_id">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="100px" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Body Area" DataField="body_area" FilterControlWidth="70%"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlAltText="Filter body_area column"
                                                SortExpression="body_area">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Body Part" DataField="body_part" FilterControlWidth="70%"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlAltText="Filter body_part column"
                                                SortExpression="body_part">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Side" DataField="Injury_side" FilterControlWidth="70%"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlAltText="Filter Injury_side column"
                                                SortExpression="Injury_side">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn HeaderText="Risk Category" DataField="risk_code" UniqueName="risk_code"
                                                SortExpression="risk_code" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" FilterControlAltText="Filter risk_code column">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbRiskCategories" runat="server" AutoPostBack="false" AppendDataBoundItems="true"
                                                        OnClientDropDownClosed="rcbRiskCategories_OnClientDropDownClosed" EnableLoadOnDemand="true"
                                                        DropDownWidth="250px" DataValueField="inj_ris_cat_id" SelectedValue='<%# Bind("inj_ris_cat_id") %>'
                                                        DataTextField="risk_code" Width="185px" Filter="StartsWith" MarkFirstMatch="true"
                                                        OnClientKeyPressing="rcb_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        <WebServiceSettings Path="InjuryRiskCategories.aspx" Method="GetRiskDescription">
                                                        </WebServiceSettings>
                                                        <HeaderTemplate>
                                                            <table id="tblCampInfoHeader" runat="server" width="240px">
                                                                <tr>
                                                                    <td style="width: 100px; white-space: nowrap" align="left" valign="top">
                                                                        <asp:Label ID="lblHeadCode" runat="server" Text="Code"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 160px; white-space: nowrap" align="left" valign="top">
                                                                        <asp:Label ID="lblHeadDesc" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                    <table>
                                                          <tr>
                                                                <td align="left" style="width: 100px;">
                                                                    #= Text #
                                                                  </td>
                                                                  <td align="left" style="width: 150px;" >
                                                                        #= Attributes.description #     
                                                                   </td>
                                                           </tr>
                                                    </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                        #=risk_code#
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="true"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="200px" Wrap="true" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="inj_ris_cat_id" FilterControlAltText="Filter inj_ris_cat_id column"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText=""
                                                SortExpression="inj_ris_cat_id" UniqueName="inj_ris_cat_id" FilterControlWidth="80%">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbInj" runat="server" Width="80%" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                        #=inj_ris_cat_id#
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="0px" />
                                                <ItemStyle HorizontalAlign="Left" Width="0px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn HeaderText="Status" DataField="status" FilterControlWidth="70%"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlAltText="Filter status column"
                                                SortExpression="Status">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn HeaderText="" UniqueName="InjuryDtl" AllowFiltering="false">
                                                <ClientItemTemplate>
                                                <div style="text-align:center;">
                                                      <a href="javascript:void(0);" title="InjuryDtl" style="color: Blue;">View Injury</a>
                                                </div>
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" Wrap="true" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <telerik:RadListBox ID="rlbRiskCategories" runat="server" Style="display: none;">
                                </telerik:RadListBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <table id="tblInsurance" runat="server" width="100%" style ="table-layout :fixed;">
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwInsurance" runat="server" Modal="true" AutoSize ="true"  KeepInScreenBounds="true" OnClientClose="rwInsurance_OnClientClose"
                                    Behaviors="Close, Move" VisibleStatusbar="false" OnClientShow="rwInsurance_OnClientShow">
                                    <ContentTemplate>
                                        <table id="tblucIns" runat="server">
                                            <tr>
                                                <td>
                                                    <UC:ucInsuranceInfoClient ID="ucInsuranceInfoClient" runat="server" />
                                                </td>
                                            </tr>
                                        </table>
                                    </ContentTemplate>
                                </telerik:RadWindow>
                            </td>
                        </tr>
                    </table>
        <telerik:RadWindow ID="rwInjury" EnableShadow="true" Behaviors="Move,Close" OnClientShow="rwInjury_OnClientShow"
            Width="700px" Height="575px" Top="20" Title="Injury Details" Modal="true" Opacity="100"
            VisibleStatusbar="false" KeepInScreenBounds="true" runat="server">
            <ContentTemplate>
                <table id="tblInjuryRefAttach" runat="server" width="100%">
                    <tr>
                        <td>
                            <telerik:RadTabStrip ID="rtsInjuryInfo" runat="server" MultiPageID="InjuryInfo" AutoPostBack="false"
                                SelectedIndex="0" Width="100%" OnClientTabSelected="rtsInjuryInfo_OnClientTabSelected">
                                <Tabs>
                                    <telerik:RadTab Text="Injury Details" Value="InjuryDetails" runat="server" PageViewID="rpvInjuryDetails"
                                        Selected="true">
                                    </telerik:RadTab>
                                    <telerik:RadTab Text="Referrals" Value="Referrals" runat="server" PageViewID="rpvReferrals">
                                    </telerik:RadTab>
                                    <telerik:RadTab Text="Notes" Value="Notes" runat="server" PageViewID="rpvNotes">
                                    </telerik:RadTab>
                                    <telerik:RadTab Text="Attachments" Value="Attachments" runat="server" PageViewID="rpvAttachments">
                                    </telerik:RadTab>
                                </Tabs>
                            </telerik:RadTabStrip>
                            <telerik:RadMultiPage ID="InjuryInfo" runat="server" SelectedIndex="0" Width="100%">
                                <telerik:RadPageView ID="rpvInjuryDetails" runat="server">
                                    <table runat="server" width="100%" id="tblInjuryDetail" style="table-layout: fixed;">
                                        <tr>
                                            <td align="left" style="padding-left: 2px; width: 50%">
                                                <asp:Label ID="lblInjuryDate" runat="server" Text="Injury Date:"></asp:Label>
                                            </td>
                                            <td align="left" style="padding-left: 2px; width: 50%">
                                                <telerik:RadTextBox ID="rtbInjuryDate" runat="server" Width="150px" ReadOnly="true"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td align="left" style="padding-left: 2px; width: 50%">
                                                <asp:Label ID="lblSports" runat="server" Text="Sport:"></asp:Label>
                                            </td>
                                            <td align="left" style="padding-left: 2px; width: 50%;">
                                                <telerik:RadTextBox ID="rtbSport" runat="server" Width="150px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                       <tr>
                                    <td>
                                        <asp:Label ID="lblAthTrainer" runat="server" Text="Athletic Trainer:" EnableViewState="False"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbAthTrainer" runat="server" Width="150px" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblSupervising" runat="server" Text="Supervising Provider:"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbSuperPhys" runat="server" Width="150px" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblBodyArea" runat="server" Text="Body Area:"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbBodyArea" runat="server" Width="150px" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblBodyPart" runat="server" Text="Body Part:"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbBodyPart" runat="server" Width="150px" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblSide" runat="server" Text="Side:" EnableViewState="False"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbSide" runat="server" Width="150px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblStatus" runat="server" Text="Status:"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbStatus" runat="server" Width="150px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblPlayStatus" runat="server" Text="Play Status:"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbPlayStatus" runat="server" Width="150px" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td id="tdClosedDate" align="left" style="padding-left: 2px; width: 50%">
                                        <asp:Label ID="lblClosedDate" runat="server" Text="Closed Date:"></asp:Label>
                                    </td>
                                    <td id="tdClosedDateText" align="left" style="padding-left: 2px; width: 50%">
                                        <telerik:RadTextBox ID="rtbClosedDate" runat="server" Width="150px" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblEnteredBy" runat="server" Text=" Entered By:"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbEnteredBy" runat="server" Width="150px" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblMaintenance" runat="server" Text="Maintenance Only?"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:CheckBox ID="cbMaintenance" runat="server" Style="text-align: left; height: 14px;"
                                            Enabled="false" />
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblInitATEval" runat="server" Text="Initial AT Evaluation:"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbIntATEval" runat="server" Width="150px" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblAthleticRelatedInjuryFlag" runat="server" Text="Athletic Related Injury?"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:CheckBox ID="cbAthletRelatInjFlag" runat="server" Style="text-align: left; height: 14px;"
                                            Enabled="false" />
                                    </td>
                                </tr>
                                        <tr>
                                            <td></td>
                                            <td>
                                                <td>
                                        <asp:Label ID="lblHighRisk" runat="server" Text="High Risk?"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:CheckBox ID="cbHighRiskView" runat="server" Style="text-align: left; height: 14px;"
                                            Enabled="false" />
                                    </td>
                                            </td>
                                        </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblNotes" runat="server" Text=" Initial Trainer Note:"></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="center" colspan="5">
                                        <telerik:RadTextBox ID="rtbNotes" runat="server" Width="99%" Height="60px" TextMode="MultiLine"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            EnableViewState="true" MaxLength="4000">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                        <tr>
                                                <td colspan="4">
                                                    <asp:Label ID="lblInjDet" runat="server" Text="Injury Details">
                                                       <asp:HiddenField ID="hfInjID" runat="server" />
                                                    </asp:Label>
                                                </td>
                                        </tr>
                                        <tr>
                                            <td colspan="4">
                                                <telerik:RadGrid ID="rgInjDet" runat="server" Width="650px" GridLines="None">
                                                    <ClientSettings Selecting-AllowRowSelect="true" ClientEvents-OnCommand="function(){}"
                                                        ClientEvents-OnGridCreated="rgInj_OnGridCreated" ClientEvents-OnRowDataBound="rgInjDet_OnRowDataBound">
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="100px" />
                                                    </ClientSettings>
                                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                        AllowMultiColumnSorting="true">
                                                        <NoRecordsTemplate>
                                                            <center>
                                                                No records to display.</center>
                                                        </NoRecordsTemplate>
                                                        <Columns>
                                                            <telerik:GridBoundColumn HeaderText="Injury" DataField="injury" HeaderStyle-HorizontalAlign="Center"
                                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                                HeaderStyle-Width="150px" ItemStyle-Width="150px">
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn HeaderText="Site" DataField="site" HeaderStyle-HorizontalAlign="Center"
                                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                                HeaderStyle-Width="120px" ItemStyle-Width="120px">
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn HeaderText="Severity" DataField="severity" HeaderStyle-HorizontalAlign="Center"
                                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                                HeaderStyle-Width="90px" ItemStyle-Width="90px">
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn HeaderText="ICD-10 Initial" DataField="enc_initial_def"
                                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px">
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn HeaderText="ICD10 Subsequent" DataField="enc_subsequent_def"
                                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                ItemStyle-Wrap="false" HeaderStyle-Width="90px" ItemStyle-Width="90px">
                                                            </telerik:GridBoundColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                            </td>
                                        </tr>
                                    </table>
                                </telerik:RadPageView>
                                <telerik:RadPageView ID="rpvReferrals" runat="server" Width="100%" Style="table-layout: fixed;">
                                    <table id="tblReferral" runat="server" width="100%">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgReferral" runat="server" Width="100%" AutoGenerateColumns="false">
                                                    <ClientSettings Selecting-AllowRowSelect="true" ClientEvents-OnCommand="function(){}"
                                                        ClientEvents-OnGridCreated="rgInj_OnGridCreated" ClientEvents-OnRowDataBound="rgReferral_OnRowDataBound">
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    </ClientSettings>
                                                    <MasterTableView Width="100%" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                        ClientDataKeyNames="iri_id">
                                                        <NoRecordsTemplate>
                                                            <div style="text-align: center">
                                                                There are no records to display
                                                            </div>
                                                        </NoRecordsTemplate>
                                                        <Columns>
                                                            <telerik:GridBoundColumn DataField="ref_date" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                HeaderText="Referral Date" ItemStyle-HorizontalAlign="Center" ReadOnly="true"
                                                                DataFormatString="{0:MM-dd-yyyy}" ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Top"
                                                                SortExpression="ref_date" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="ref_time" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                HeaderText="Referral Time" ItemStyle-HorizontalAlign="Center" ReadOnly="true"
                                                                ItemStyle-Width="100px" ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Top"
                                                                SortExpression="ref_time_24h" HeaderStyle-Width="100px">
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="ReferredTo" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                HeaderText="Referred To" ItemStyle-HorizontalAlign="Left" ReadOnly="true" ItemStyle-Wrap="false"
                                                                ItemStyle-VerticalAlign="Top" SortExpression="ReferredTo">
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridTemplateColumn HeaderStyle-HorizontalAlign="Center" UniqueName="ReferralView"
                                                                HeaderStyle-VerticalAlign="Top" HeaderStyle-Wrap="false" HeaderStyle-Font-Bold="true"
                                                                AllowFiltering="false" HeaderStyle-Width="40px" ItemStyle-HorizontalAlign="Center"
                                                                ItemStyle-VerticalAlign="Top" ItemStyle-Width="40px" ItemStyle-Wrap="false" />
                                                            <telerik:GridBoundColumn DataField="ref_reason" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                HeaderText="Reason for" ItemStyle-HorizontalAlign="Left" ReadOnly="true" ItemStyle-Wrap="true"
                                                                ItemStyle-VerticalAlign="Top" SortExpression="ref_reason">
                                                            </telerik:GridBoundColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                            </td>
                                        </tr>
                                    </table>
                                </telerik:RadPageView>
                                <telerik:RadPageView ID="rpvNotes" runat="server" Width="100%" Style="table-layout: fixed;">
                                    <table id="tblInjNotes" runat="server" width="100%">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgInjNotes" runat="server" Width="100%" AutoGenerateColumns="false">
                                                    <ClientSettings Selecting-AllowRowSelect="true" ClientEvents-OnCommand="function(){}"
                                                        ClientEvents-OnGridCreated="rgInj_OnGridCreated">
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    </ClientSettings>
                                                    <MasterTableView Width="100%" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                        ClientDataKeyNames="iri_id">
                                                        <NoRecordsTemplate>
                                                            <div style="text-align: center">
                                                                There are no records to display
                                                            </div>
                                                        </NoRecordsTemplate>
                                                        <Columns>
                                                            <telerik:GridBoundColumn DataField="description" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                HeaderText="Type" ItemStyle-HorizontalAlign="Left" ReadOnly="true" ItemStyle-Wrap="false"
                                                                HeaderStyle-Width="150px" ItemStyle-VerticalAlign="Top" SortExpression="description">
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="MedNotesDate" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                HeaderText="Date" ItemStyle-HorizontalAlign="Center" ReadOnly="true" DataFormatString="{0:MM-dd-yyyy}"
                                                                ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Top" SortExpression="MedNotesDate"
                                                                HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="MedNotes" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                HeaderText="Notes" ItemStyle-HorizontalAlign="Left" ReadOnly="true" ItemStyle-Wrap="true"
                                                                ItemStyle-VerticalAlign="Top" SortExpression="MedNotes">
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="TrainerName" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                HeaderText="Trainer" ItemStyle-HorizontalAlign="Left" ReadOnly="true" ItemStyle-Wrap="true"
                                                                HeaderStyle-Width="150px" ItemStyle-VerticalAlign="Top" SortExpression="TrainerName">
                                                            </telerik:GridBoundColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                            </td>
                                        </tr>
                                    </table>
                                </telerik:RadPageView>
                                <telerik:RadPageView ID="rpvAttachments" runat="server" Width="100%" Style="table-layout: fixed;">
                                    <table id="tblAttachments" runat="server" width="100%">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgAttachments" runat="server" Width="100%" AutoGenerateColumns="False">
                                                    <ClientSettings Selecting-AllowRowSelect="true" ClientEvents-OnCommand="function(){}"
                                                        ClientEvents-OnGridCreated="rgInj_OnGridCreated" ClientEvents-OnRowDataBound="rgAttachments_OnRowDataBound">
                                                        <Selecting AllowRowSelect="true" />
                                                    </ClientSettings>
                                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                        ClientDataKeyNames="att_id,file_name">
                                                        <NoRecordsTemplate>
                                                            <center>
                                                                No Attachments available
                                                            </center>
                                                        </NoRecordsTemplate>
                                                        <Columns>
                                                            <telerik:GridBoundColumn DataField="type_code" UniqueName="type_code" SortExpression="type_code"
                                                                HeaderText="Type" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" ItemStyle-HorizontalAlign="Left"
                                                                ReadOnly="true" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="description" UniqueName="description" SortExpression="description"
                                                                HeaderText="Attachments" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                                ItemStyle-HorizontalAlign="Left" ReadOnly="true">
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="creation_date" UniqueName="creation_date" SortExpression="creation_date"
                                                                HeaderText="Attached Date" ReadOnly="true" ItemStyle-HorizontalAlign="Center">
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridTemplateColumn UniqueName="ViewAttach" HeaderStyle-HorizontalAlign="Center"
                                                                HeaderStyle-VerticalAlign="Top" HeaderStyle-Wrap="false" HeaderStyle-Font-Bold="true"
                                                                AllowFiltering="false" HeaderStyle-Width="40px" ItemStyle-HorizontalAlign="Center"
                                                                ItemStyle-VerticalAlign="Top" ItemStyle-Width="40px" ItemStyle-Wrap="false" />
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                            </td>
                                        </tr>
                                    </table>
                                </telerik:RadPageView>
                            </telerik:RadMultiPage>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <asp:HiddenField ID="hfGroupId" runat="server" />
        <asp:HiddenField ID="hfSport" runat="server" />
        <asp:HiddenField ID="hfStud" runat="server" />      
        <asp:HiddenField ID="hfReportName" runat="server" />
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:Button ID="btnRMI" runat="server" Style="display: none" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
