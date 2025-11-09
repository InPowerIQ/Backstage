<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupFundAllocationNew.aspx.vb"
    Inherits="Account_SetupFundAllocationNew" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="uc" %>

<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
    <style type="text/css">
        .RadGrid .rgBatchChanged {
            text-transform: uppercase !important;
        }
    </style>
</head>
<body>
    <form id="fmSetupFundAllocationNew" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmSetupFundAllocation" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpSetupFundAllocation" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbChargePostingQuery" runat="server">
                <script type="text/javascript">
                    var populateRecFlag = "N";
                    var editflag = true;
                    var flag = true;
                    var RowSelect = false;
                    var CallFeeCount = "Y";
                    var DeleteFeeAlloc = "";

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
                        var rgPlans = $find("<%= rgPlans.ClientID %>");
                        rgPlans.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgPlans.get_element(), "lnkPlanClearFilter").style.display = "none";

                        var tabStrip = $find("<%= rtsSetupFundAlloc.ClientID %>");
                        if (tabStrip != null) {
                            if (tabStrip.get_selectedTab().get_text() == "FT") {
                                var rgFeeAllocation = $find("<%= rgFeeAllocation.ClientID %>");
                                rgFeeAllocation.get_masterTableView().hideFilterItem();
                                $telerik.findElement(rgFeeAllocation.get_element(), "lnkClearFilterFeeAll").style.display = "none";
                            }
                            var rgPercentages = $find("<%= rgPercentages.ClientID %>");
                            rgPercentages.get_masterTableView().hideFilterItem();
                            $telerik.findElement(rgPercentages.get_element(), "lbPercentageClearFilter").style.display = "none";
                        }
                        BindEmptyPlans();
                        return false;
                    }

                    function BindEmptyPlans() {
                        var rgPlans = $find("<%= rgPlans.ClientID%>").get_masterTableView();
                        rgPlans.clearSelectedItems();
                        rgPlans.set_virtualItemCount(0);
                        rgPlans.set_dataSource(new Array());
                        rgPlans.dataBind();
                        rgPlans_OnGridCreated($find("<%= rgPlans.ClientID %>"), '');
                        var tabStrip = $find("<%= rtsSetupFundAlloc.ClientID %>");
                        if (tabStrip != null) {
                            if (tabStrip.get_selectedTab().get_value() == "FT") {
                                BindEmptyFeeTypes();
                                BindEmptyFeeAllocation();
                            }
                            else {
                                BindEmptyTreaties();
                                BindEmptyPercentages();
                            }
                        }
                    }

                    function rgPlans_OnGridCreated(sender, args) {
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
                        var otherCtrlHt = 200;
                        var usableHt = browserWinHeight - otherCtrlHt;
                        if ($find("<%= rgPlans.ClientID %>") != null) {
                            var rgPlans = $find("<%= rgPlans.ClientID %>").GridDataDiv;
                            var dhPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_element().clientHeight;

                            var lnkPlanShowFilter = $telerik.findElement($find("<% =rgPlans.ClientID %>").get_element(), "lnkPlanShowFilter")

                            var PlansDecidedHt = usableHt * 0.40;

                            if (PlansDecidedHt > dhPlans) {
                                rgPlans.style.height = dhPlans + 17 + "px";

                            }
                            else {
                                if (lnkPlanShowFilter.innerHTML == "Hide Filter") {
                                    rgPlans.style.height = (PlansDecidedHt - 34) + "px";
                                }
                                else {
                                    rgPlans.style.height = PlansDecidedHt + "px";
                                }
                            }
                        }
                        if ($find("<%= rgTreaties.ClientID %>") != null) {
                            var rgTreaties = $find("<%= rgTreaties.ClientID %>").GridDataDiv;
                            var dhTreaties = $find("<%= rgTreaties.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var TreatyDecidedHt = usableHt * 0.40;

                            if (TreatyDecidedHt > dhTreaties) {
                                rgTreaties.style.height = dhTreaties + 15 + "px";
                                $find("<%= rgTreaties.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgTreaties.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                rgTreaties.style.height = TreatyDecidedHt + "px";
                                $find("<%= rgTreaties.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                $find("<%= rgTreaties.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                        if ($find("<%= rgPercentages.ClientID %>") != null) {
                            var rgPercentages = $find("<%= rgPercentages.ClientID %>").GridDataDiv;
                            var dhPercentages = $find("<%= rgPercentages.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var PerDecidedHt = usableHt * 0.40;

                            if (PerDecidedHt > dhPercentages) {
                                rgPercentages.style.height = dhPercentages + 17 + "px";
                                $find("<%= rgPercentages.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgPercentages.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                rgPercentages.style.height = PerDecidedHt + "px";
                                $find("<%= rgPercentages.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                $find("<%= rgPercentages.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                        if ($find("<%= rgFeetypes.ClientID %>") != null) {
                            var rgFee = $find("<%= rgFeetypes.ClientID %>").GridDataDiv;
                            var dhFee = $find("<%= rgFeetypes.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var FeeDecidedHt = usableHt * 0.40;

                            if (FeeDecidedHt > dhFee) {
                                rgFee.style.height = dhFee + 17 + "px";
                                $find("<%= rgFeetypes.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgFeetypes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            rgFee.style.height = FeeDecidedHt + "px";
                            $find("<%= rgFeetypes.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgFeetypes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                    if ($find("<%= rgFeeAllocation.ClientID %>") != null) {
                            var rgFeeAll = $find("<%= rgFeeAllocation.ClientID %>").GridDataDiv;
                            var dhFeeAll = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var FeeAllDecidedHt = usableHt * 0.60;

                            if (FeeAllDecidedHt > dhFeeAll) {
                                rgFeeAll.style.height = dhFeeAll + 17 + "px";
                                $find("<%= rgFeeAllocation.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgFeeAllocation.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            rgFeeAll.style.height = FeeAllDecidedHt + "px";
                            $find("<%= rgFeeAllocation.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgFeeAllocation.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function BindRecordPlans() {
                    var masterTableView = $find("<%=rgPlans.ClientID %>").get_masterTableView();
                    var grpId = document.getElementById("<%= hfGrpID.ClientID %>").value
                    if (masterTableView != null) {
                        $find("<%= ralpSetupFundAllocation.ClientID %>").show("<%= tblFundAllocation.ClientID %>");
                        if (grpId != null) {
                            PageMethods.GetRecordPlans(grpId, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetRecordPlansEditsSuccess, GetRecordPlansEditsFailure);
                        }
                    }
                    return false;
                }

                function GetRecordPlansEditsSuccess(Result) {
                    var rgPlans = $find("<%= rgPlans.ClientID%>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgPlans.set_virtualItemCount(Result[0].RowCount);
                            rgPlans.set_dataSource(Result);
                            rgPlans.dataBind();
                            rgPlans_OnGridCreated($find("<%= rgPlans.ClientID%>"), '');
                            rgPlans.selectItem(rgPlans.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPlans();
                    }
                    $find("<%= ralpSetupFundAllocation.ClientID %>").hide("<%= tblFundAllocation.ClientID %>");
                    return false;
                }

                function GetRecordPlansEditsFailure(result) {
                    $find("<%= ralpSetupFundAllocation.ClientID %>").hide("<%= tblFundAllocation.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                    function rgPlans_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if ($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if (($find("<%= rgTreaties.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTreaties.ClientID %>").get_masterTableView()) == true) || ($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else if ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if (($find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView()) == true) || ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                            }
                    }
                    BindRecordPlans();
                    return false;
                }
            }

            function lnkPlanShowFilter_OnClientClick(sender) {
                var rgPlans = $find("<%= rgPlans.ClientID%>").get_masterTableView();
                if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length > 0) {

                    if ($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgTreaties.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTreaties.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgPlans.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgPlans.ClientID %>").get_element(), "lnkPlanClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgPlans.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPlans.ClientID %>").get_element(), "lnkPlanClearFilter").style.display = "none";
                        BindRecordPlans();
                    }
                }
                else {
                    alert("Please select a plan");
                    return false;
                }
                rgPlans_OnGridCreated($find("<%= rgPlans.ClientID %>"), "");
                return false;
            }

            function clearFilterPlans() {
                var rgPlans = $find("<%= rgPlans.ClientID %>");
                var filterRow = $telerik.$(rgPlans.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "PLN_NUM").value = ""
                $telerik.findElement(filterRow[0], "DESCRIPTION").value = ""
                $telerik.findElement(filterRow[0], "EFF_DATE").value = ""
                $telerik.findControl(filterRow[0], "EFF_DATE").clear();
                $telerik.findElement(filterRow[0], "TERM_DATE").value = ""
                $telerik.findControl(filterRow[0], "TERM_DATE").clear();
                $telerik.findElement(filterRow[0], "PLN_FND_TYP_CODE").value = ""
                $telerik.findElement(filterRow[0], "PLN_TYP_CODE").value = ""
                rgPlans.get_masterTableView().get_filterExpressions().clear();
                BindRecordPlans();
                return false;
            }

            function lnkPlanClearFilter_OnClientClick(sender) {
                clearFilterPlans();
                return false;
            }

            function imgRefresh_OnClientClick(sender) {
                if (document.getElementById("<%= hfGrpID.ClientID %>").value == 0 || $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                    alert("Please select a plan");
                    return false;
                }
                if ($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if (($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgTreaties.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTreaties.ClientID %>").get_masterTableView()) == true)) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }
                if ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if (($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView()) == true)) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }
                BindRecordPlans();
                return false;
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

                    function lnkGetRecord_OnClientClicking(sender, args) {
                        if (($find("<%= rcbGrp.ClientID%>").get_value() == "")) {
                            alert("Please select a group");
                            return false;
                        }
                        else {
                            if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                                alert("Please enter some filter criteria");
                            }
                            else {
                                BindRecordPlans();
                            }
                            return false;
                        }
                    }

                    function rgPlans_OnRowDeselecting(sender, args) {
                        if ($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgTreaties.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTreaties.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                                return false;
                            }
                        }
                        if ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                                return false;
                            }
                        }
                    }

                    function rgPlans_OnRowSelected(sender, args) {
                        var tabStrip = $find("<%= rtsSetupFundAlloc.ClientID %>");
                        if (tabStrip != null) {
                            if (tabStrip.get_selectedTab().get_value() == "FT") {
                                BindFeeTypes();
                            }
                            else {
                                BindTreaties();
                            }
                        }
                        return false;
                    }

                    function rbGetPlans_OnClientClicking(sender, args) {
                        if (($find("<%= rcbGrp.ClientID%>").get_value() == "")) {
                            alert("Please select a plan");
                        }
                        else {
                            BindRecordPlans();
                            return false;
                        }
                    }

                    function rgPlans_gridKeyDown(sender, event) {
                        if (event.keyCode == 119) {
                            event.preventDefault();

                            if (document.activeElement.className == "riTextBox riFocused riHover")
                                document.activeElement.control.get_element().blur();
                            if (document.activeElement.className == "rgFilterBox")
                                document.activeElement.blur();

                            setTimeout(function () {
                                if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                                    alert("Please enter some filter criteria");
                                }
                                else {

                                    BindRecordPlans();
                                }
                            }, 50);
                        }
                        return false;
                    }

            //----------------------------------rgTreaties--------------------------------------//
                    function BindTreaties() {
                        $find("<%= ralpSetupFundAllocation.ClientID %>").show("<%= tblFundAllocation.ClientID %>");
                        var masterTableView = $find("<%= rgTreaties.ClientID %>").get_masterTableView();
                        var rgTreaties_HasChanges = $find("<%=rgTreaties.ClientID %>").get_batchEditingManager().hasChanges(masterTableView);
                        if (rgTreaties_HasChanges == true) {
                            ClearBatchEditingChanges($find("<%= rgTreaties.ClientID %>"));
                            DeleteNegativeIndexItem($find("<%= rgTreaties.ClientID%>"));
                        }
                        var pln_id = $find("<%=rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PLN_ID");
                        PageMethods.GetTreaties(pln_id, masterTableView.get_sortExpressions().toString(), GetTreatiesSuccess, GetTreatiesFailure);
                        return false;
                    }

                    function GetTreatiesSuccess(result) {
                        var masterTableView = $find("<%= rgTreaties.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_dataSource(result);
                            masterTableView.clearSelectedItems();
                            masterTableView.dataBind();
                            rgPlans_OnGridCreated($find("<%= rgTreaties.ClientID %>"), '');
                                if (masterTableView.get_selectedItems().length == 0)
                                    masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyTreaties();
                        }
                        $find("<%= ralpSetupFundAllocation.ClientID %>").hide("<%= tblFundAllocation.ClientID %>");
                    rgPlans_OnGridCreated($find("<%= rgPlans.ClientID %>"), '');
                    return false;
                }

                function GetTreatiesFailure(result) {
                    $find("<%= ralpSetupFundAllocation.ClientID %>").hide("<%= tblFundAllocation.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function BindEmptyTreaties() {
                        var masterTableView = $find("<%= rgTreaties.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgPlans_OnGridCreated($find("<%= rgPlans.ClientID %>"), '');
                        BindEmptyPercentages();
                        return false;
                    }

                    function rcbTreaties_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["effDate"] = new Date($find("<%=rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("EFF_DATE")).format("dd-MMM-yyyy");
                    args.get_context()["termDate"] = new Date($find("<%=rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("TERM_DATE")).format("dd-MMM-yyyy");
                }

                function rcbTreaties_OnClientItemsRequested(sender, args) {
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

                function ibAddTreaty_OnClientClick(sender) {
                    if (document.getElementById("<%= hfGrpID.ClientID %>").value == 0 || $find("<%=rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a plan");
                        return false;
                    }
                    var rgTreaties = $find("<%=rgTreaties.ClientID %>");
                    rgTreaties.clearSelectedItems();
                    rgTreaties.ClientSettings.AllowSelect = false;
                    if (rgTreaties.ClientSettings.AllowSelect == false) {
                        BindEmptyPercentages();
                    }

                    rgTreaties.get_batchEditingManager().addNewRecord(rgTreaties.get_masterTableView());

                    var Itemlength = $find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems().length;
                    var rgTreaties = $find("<%=rgTreaties.ClientID %>").get_masterTableView();
                    for (var i = 0; i < Itemlength; i++) {
                        var Delrow = $find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems()[i];
                        if (Delrow.get_itemIndexHierarchical().indexOf("-") != -1) {
                            rgTreaties.getCellByColumnUniqueName(Delrow, "DeleteTreaty").style.display = "";
                            rgTreaties.getCellByColumnUniqueName(Delrow, "DeleteTreaty").style.width = "15px";
                        }
                        else {
                            break;
                        }
                    }
                    rgPlans_OnGridCreated($find("<%= rgTreaties.ClientID %>"), '');
                    $telerik.findControl(document, "rcbTreaties").get_inputDomElement().focus();
                    return false;
                }

                    function rgTreaties_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort") {
                        if ($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if (($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || $find("<%= rgTreaties.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTreaties.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }

                            else {
                                BindTreaties();
                            }
                        }
                    }
                    return false;
                }

                function SaveTreaty_OnClientClick(sender) {
                    if (document.getElementById("<%= hfGrpID.ClientID %>").value == 0 || $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a plan");
                        return false;
                    }
                    var currEditRow;
                    currEditRow = $find("<%= rgTreaties.ClientID %>").get_batchEditingManager().get_currentlyEditedRow();
                    if (currEditRow == null) {
                        var rgTreaties = $find("<%= rgTreaties.ClientID %>");
                        var masterTableView = $find("<%= rgTreaties.ClientID %>").get_masterTableView();
                        var result;
                        var GridHasChanges = rgTreaties.get_batchEditingManager().hasChanges(masterTableView);
                        if (GridHasChanges == true) {
                            $find("<%= ralpSetupFundAllocation.ClientID %>").show("<%= tblFundAllocation.ClientID %>");
                            result = FormTreatiesXML();
                            PageMethods.ManageTreatiesXML("<FUND_ALLOC>" + TreatiesXML + "</FUND_ALLOC>", ManageTreatiesXMLSuccess, ManageTreatiesXMLFailure);
                        }
                        else {
                            alert("No Changes to Save");
                        }
                        return false;
                    }
                    else {
                        return false;
                    }
                }

                function ibRefreshTreaty_OnClientClick(sender) {
                    if (document.getElementById("<%= hfGrpID.ClientID %>").value == 0 || $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a plan");
                        return false;
                    }
                    if ($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgTreaties.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTreaties.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        var rgTreaties = $find("<%=rgTreaties.ClientID %>");
                        var masterTableView = $find("<%=rgTreaties.ClientID %>").get_masterTableView();
                        var GridHasChanges = rgTreaties.get_batchEditingManager().hasChanges(masterTableView);
                        if (GridHasChanges == false) {
                            BindTreaties();
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                        return false;
                    }
                    else {
                        BindEmptyTreaties();
                        return false;
                    }
                }

                function ManageTreatiesXMLSuccess(result) {
                    if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    else {
                        BindTreaties();
                    }
                    $find("<%= ralpSetupFundAllocation.ClientID%>").hide("<%= tblFundAllocation.ClientID%>");
                }

                function ManageTreatiesXMLFailure(result) {
                    $find("<%= ralpSetupFundAllocation.ClientID%>").hide("<%= tblFundAllocation.ClientID%>");
                    alert(result.get_message());
                }

                function rgTreaties_OnRowDataBound(sender, args) {
                    if (args.get_item().findElement("DeleteTreaty") != null) {
                        document.getElementById(args.get_item().findElement("DeleteTreaty").id).setAttribute("FND_ALL_ID", args.get_dataItem()["FND_ALL_ID"]);
                        document.getElementById(args.get_item().findElement("DeleteTreaty").id).setAttribute("DESCRIPTION", args.get_dataItem()["DESCRIPTION"]);
                        document.getElementById(args.get_item().findElement("DeleteTreaty").id).setAttribute("INDEX", args.get_item().get_itemIndexHierarchical());
                        if (document.getElementById("<%= hfSuperUserFlag.ClientID %>").value == 'Y') {
                            document.getElementById(args.get_item().findElement("DeleteTreaty").id).setAttribute("onclick", "javascript:return DeleteTreaties(this);");
                        }
                        else {
                            var rgTreaties = $find("<%=rgTreaties.ClientID %>").get_masterTableView();
                            var DeleteTreaty = rgTreaties.getColumnByUniqueName("DeleteTreaty");
                            rgTreaties.hideColumn(DeleteTreaty.get_element().cellIndex);
                        }
                    }
                }

                    function DeleteTreaties(sender) {
                        var masterTableView = $find("<%=rgTreaties.ClientID %>").get_masterTableView();
                        var FND_ALL_ID = sender.getAttribute("FND_ALL_ID");
                        var DESCRIPTION = sender.getAttribute("DESCRIPTION");
                        var rgTreaties = $find("<%= rgTreaties.ClientID%>");
                        masterTableView.selectItem(masterTableView.get_dataItems()[sender.getAttribute("INDEX")].get_element());
                        if (confirm("Are you sure you want to delete - " + DESCRIPTION + " ?")) {
                            if (rgTreaties.get_batchEditingManager().hasChanges(rgTreaties.get_masterTableView()) == false) {
                                TreatiesXML = "";
                                Treaties_XMLForm(FND_ALL_ID, '', '', 'DELETE');
                                PageMethods.ManageTreatiesXML("<FUND_ALLOC>" + TreatiesXML + "</FUND_ALLOC>", ManageTreatiesXMLSuccess, ManageTreatiesXMLFailure);
                            }
                            else {
                                alert("Please save or cancel the changes");
                            }
                        }
                        BindTreaties();
                        return false;
                    }

                    function DeleteNegativeIndexItem(sender) {      
                        var masterTableView = sender.get_masterTableView();
                        var itemCount = masterTableView.get_dataItems().length;
                        if (itemCount > 0) {
                            for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                                if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                                }
                                else
                                    break;
                            }
                        }
                    }

                function FormTreatiesXML() {
                    TreatiesXML = "";
                    var masterTableView = $find("<%=rgTreaties.ClientID %>").get_masterTableView();
                    var rgTreaties = $find("<%=rgTreaties.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var TRY_ID = rgTreaties.get_batchEditingManager().getCellValue(dataItem.get_cell("TRY_ID"));
                            var FND_ALL_ID = rgTreaties.get_batchEditingManager().getCellValue(dataItem.get_cell("FND_ALL_ID"));
                            var PLN_ID = $find("<%=rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PLN_ID");
                            Treaties_XMLForm("", PLN_ID, TRY_ID);
                        }
                        else {
                            break;
                        }
                    }
                }

                function Treaties_XMLForm(FND_ALL_ID, PLN_ID, TRY_ID) {
                    TreatiesXML = TreatiesXML + "<FND_ALL_REC><PLN_ID>" + PLN_ID + "</PLN_ID>";
                    TreatiesXML = TreatiesXML + "<TRY_ID>" + TRY_ID + "</TRY_ID>";
                    TreatiesXML = TreatiesXML + "<FND_ALL_ID>" + FND_ALL_ID + "</FND_ALL_ID></FND_ALL_REC>";
                }

                function CancelTreaty_OnClientClick() {
                    if (document.getElementById("<%= hfGrpID.ClientID %>").value == 0 || $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a plan");
                        return false;
                    }
                    var rgTreaties = $find("<%= rgTreaties.ClientID %>");
                    if (rgTreaties.get_batchEditingManager().hasChanges(rgTreaties.get_masterTableView()) == true) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    DeleteNegativeIndexItem(rgTreaties);
                    BindTreaties();
                    return false;
                }

                function rgTreaties_OnBatchEditOpening(sender, args) {
                    if (args.get_row().id.split("__")[1] >= 0) {
                        if (args.get_columnUniqueName() == "DESCRIPTION") {
                            args.set_cancel(true);
                        }
                    }
                }

                function rgTreaties_OnBatchEditOpened(sender, args) {
                    if (args.get_columnUniqueName() == "DESCRIPTION") {
                        var rcbTreaties = $telerik.findControl(args.get_cell(), "rcbTreaties");
                        if (rcbTreaties != null) {
                            rcbTreaties.clearItems();
                        }
                    }
                }

                function rgTreaties_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "DESCRIPTION") {
                        rgPlans_OnGridCreated($find("<%= rgTreaties.ClientID%>"), '');
                    }
                    return false;
                }

                //--------------------------------------rgPercentages-------------------------------//

                function BindEmptyPercentages() {
                    var rgPercentages = $find("<%= rgPercentages.ClientID%>").get_masterTableView();
                    rgPercentages.clearSelectedItems();
                    rgPercentages.set_virtualItemCount(0);
                    rgPercentages.set_dataSource(new Array());
                    rgPercentages.dataBind();
                    rgPlans_OnGridCreated($find("<%= rgPlans.ClientID %>"), '');
                }

                function BindRecordPercentage() {
                    var masterTableView = $find("<%=rgPercentages.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        $find("<%=ralpSetupFundAllocation.ClientID%>").show("<%= tblFundAllocation.ClientID %>");
                        var TRY_ID = $find("<%=rgTreaties.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("TRY_ID");
                        if (TRY_ID == null) {
                            BindEmptyPercentages();
                            $find("<%=ralpSetupFundAllocation.ClientID%>").hide("<%= tblFundAllocation.ClientID %>");
                            return false;
                        }
                        else {
                            PageMethods.GetRecordPercentage(TRY_ID, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetRecordPercentageSuccess, GetRecordPercentageFailure);
                        }
                    }
                    return false;
                }

                function GetRecordPercentageSuccess(Result) {
                    var rgPercentages = $find("<%= rgPercentages.ClientID%>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgPercentages.set_virtualItemCount(Result[0].RowCount);
                            rgPercentages.set_dataSource(Result);
                            rgPercentages.dataBind();
                            rgPlans_OnGridCreated($find("<%= rgPercentages.ClientID%>"), '');
                            if (rgPercentages.get_selectedItems().length == 0)
                                rgPercentages.selectItem(rgPercentages.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPercentages();
                    }
                    $find('<%= ralpSetupFundAllocation.ClientID %>').hide('<%= tblFundAllocation.ClientID %>');
                    return false;
                }

                function GetRecordPercentageFailure(result) {
                    $find("<%=ralpSetupFundAllocation.ClientID%>").hide("<%= tblFundAllocation.ClientID%>");
                    alert(result.get_message());
                    return false;
                }

                function rgPercentages_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        if ($find("<%= rgPercentages.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            BindRecordPercentage();
                        }
                    }
                    return false;
                }

                function rgTreaties_OnRowSelected(sender, args) {
                    if (RowSelect == false) {
                        BindRecordPercentage();
                        return false;
                    }
                }

                function clearFilterPercentage() {
                    var rgPercentages = $find("<%= rgPercentages.ClientID %>");
                    var filterRow = $telerik.$(rgPercentages.get_element()).find(".rgFilterRow");
                    var PTY_NUM = $telerik.findElement(filterRow[0], "PTY_NUM");
                    var PERCENTAGE = $telerik.findElement(filterRow[0], "PERCENTAGE");
                    var GL_ACCOUNT = $telerik.findElement(filterRow[0], "GL_ACCOUNT");
                    var EFFECTIVE_DATE = $telerik.findElement(filterRow[0], "EFFECTIVE_DATE");
                    var TERMINATION_DATE = $telerik.findElement(filterRow[0], "TERMINATION_DATE");
                    rgPercentages.get_masterTableView().get_filterExpressions().clear();
                    if (PTY_NUM.value != "" || PERCENTAGE.value != "" || GL_ACCOUNT.value != "" || EFFECTIVE_DATE.value != "" || TERMINATION_DATE.value != "") {
                        BindRecordPercentage();
                    }
                    PTY_NUM.value = "";
                    PERCENTAGE.value = "";
                    GL_ACCOUNT.value = "";
                    EFFECTIVE_DATE.value = "";
                    TERMINATION_DATE.value = "";
                    return false;
                }

                function lbPercentageClearFilter_OnClientClick(sender) {
                    clearFilterPercentage();
                    return false;
                }

                function lbPercentageShowFilter_OnClientClick(sender) {
                    var rgPlans = $find("<%= rgPlans.ClientID%>").get_masterTableView();
                    if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        if ($find("<%=rgTreaties.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%=rgTreaties.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%=rgTreaties.ClientID%>").get_batchEditingManager().hasChanges($find("<%=rgTreaties.ClientID%>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%=rgPercentages.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%=rgPercentages.ClientID%>").get_element(), "lbPercentageClearFilter").style.display = "";
                        }
                        else {
                            $find("<%=rgPercentages.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%=rgPercentages.ClientID%>").get_element(), "lbPercentageClearFilter").style.display = "none";
                        }
                    }
                    else {
                        alert("Please select a plan");
                        return false;
                    }
                    rgPlans_OnGridCreated($find("<%=rgPercentages.ClientID%>"), '');
                    return false;
                }

                function ibRefreshPercentage_OnClientClick(sender) {
                    if (document.getElementById("<%= hfGrpID.ClientID %>").value == 0 || $find("<%=rgPlans.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a plan");
                        return false;
                    }
                    if ($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgTreaties.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTreaties.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if ($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        BindRecordPercentage();
                        return false;
                    }
                    else {
                        BindEmptyPercentages();
                        return false;
                    }
                }

                function rcbTreaties_OnClientDropDownClosed(sender, args) {
                    var TRY_ID = $find(sender.get_id().replace("DESCRIPTION_rcbTreaties", "TRY_ID_rtbTreatiesId"));
                    if (sender.get_value() != "") {

                        if (sender.get_highlightedItem() != null) {
                            TRY_ID.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                    else {
                        TRY_ID.set_value("");
                    }
                    return false;
                }
                //--------------------------------- rgSourcePlans -----------------------------------//

                function rbCopyFrom_OnClientClicking(sender, args) {
                    if ($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgTreaties.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTreaties.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (document.getElementById("<%= hfGrpID.ClientID %>").value != 0 && $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        $find("<%= rtbPlnNum.ClientID %>").set_value("");
                        $find("<%= rdpPlnEffDate.ClientID %>").set_selectedDate("");
                        $find("<%= rdpTermDate.ClientID %>").set_selectedDate("");
                        $find("<%= rtbDesc.ClientID %>").set_value("");
                        $find("<%= rwSourcePlan.ClientID %>").show();
                        BindSourcePlan();
                    }
                    else {
                        alert("Please select a Plan");
                        args.set_cancel(true);
                    }
                }

                function BindSourcePlan() {
                    var SortExp;
                    $find("<%=ralpSetupFundAllocation.ClientID %>").show("<%=rgSourcePlans.ClientID %>");
                    var filterCond = "";
                    var masterTableView = $find("<%=rgSourcePlans.ClientID %>").get_masterTableView();

                    if ($find("<%= rtbPlnNum.ClientID %>").get_value() != "")
                        filterCond = filterCond + " AND Pln_num like '" + $find("<%= rtbPlnNum.ClientID %>").get_value() + "%'";
                    if ($find("<%= rdpPlnEffDate.ClientID %>").get_selectedDate() != null)
                        filterCond = filterCond + " AND Effective_date = '" + $find("<%= rdpPlnEffDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + "'";
                    if ($find("<%= rdpTermDate.ClientID %>").get_selectedDate() != null)
                        filterCond = filterCond + " AND Termination_date = '" + $find("<%= rdpTermDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + "'";
                    if ($find("<%= rtbDesc.ClientID %>").get_value() != "")
                        filterCond = filterCond + " AND Description like '" + $find("<%= rtbDesc.ClientID %>").get_value() + "%'";
                    if (masterTableView.get_sortExpressions().toString() == "")
                        SortExp = "effective_date desc, termination_date desc, pln_num";
                    else
                        SortExp = masterTableView.get_sortExpressions().toString();
                    wsBackStage.GetPlans(document.getElementById("<%= hfGrpID.ClientID %>").value, SortExp, filterCond, GetPlansSuccess, GetPlansFailure);
                }
                function GetPlansSuccess(PlanList) {
                    var rgSourcePlans = $find("<%=rgSourcePlans.ClientID %>").get_masterTableView();
                    if (PlanList.length > 0) {
                        if (PlanList[0].ErrMsg == "SUCCESS") {
                            rgSourcePlans.set_dataSource(PlanList);
                            rgSourcePlans.dataBind();
                            rgSourcePlans.clearSelectedItems();
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindSourcePlanEmptyGrid();
                    }
                    rgPlans_OnGridCreated($find('<%= rgSourcePlans.ClientID %>'), '');
                    $find("<%= rwSourcePlan.ClientID %>").set_height(document.getElementById("<%= tblSourcePlan.ClientID %>").clientHeight + 50);
                    $find("<%=ralpSetupFundAllocation.ClientID %>").hide("<%=rgSourcePlans.ClientID %>");
                }

                function GetPlansFailure(result) {
                    alert(result.get_message());
                    $find("<%=ralpSetupFundAllocation.ClientID %>").hide("<%=rgSourcePlans.ClientID %>");
                }
                function BindSourcePlanEmptyGrid() {
                    $find("<%=rgSourcePlans.ClientID %>").get_masterTableView().set_dataSource(new Array);
                    $find("<%=rgSourcePlans.ClientID %>").get_masterTableView().dataBind();
                }

                    function rgSourcePlans_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfSourcePlnId.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("PLN_ID");
                    $find("<%= rwSourcePlan.ClientID %>").close();
                    $find("<%= rbHidden.ClientID %>").click();
                }

                function rgSourcePlans_OnCommand(sender, args) {
                    BindSourcePlan();
                    args.set_cancel(true);
                }

                function rbSourcePlanFind_OnClientClicked(sender, args) {
                    BindSourcePlan();
                }

                function rbHidden_OnClientClicked(sender, args) {
                    var pln_id = $find("<%=rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PLN_ID");
                    PageMethods.Copyfrom(document.getElementById("<%= hfSourcePlnId.ClientID %>").value, pln_id, GetCopySuccess, GetCopyFailure);
                }

                function GetCopyFailure(result) {
                    alert(result.get_message());
                    return false;
                }

                function GetCopySuccess(result) {
                    if (result == "SUCCESS") {
                        $find("<%=rwSourcePlan.ClientID %>").close();
                        BindRecordPlans();
                        alert("Copying Completed...");
                    }
                    else {
                        alert(result);
                    }
                    $find("<%= ralpSetupFundAllocation.ClientID %>").hide("<%= tblFundAllocation.ClientID %>");
                    return false;
                }
                //-----------------------------------rgFeetypes-------------------------------------//               

                    function BindFeeTypes() {
                    $find("<%= ralpSetupFundAllocation.ClientID %>").show("<%= tblFundAllocation.ClientID %>");
                    var masterTableView = $find("<%= rgFeetypes.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        var pln_id = $find("<%=rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PLN_ID");
                        PageMethods.GetFeeTypes(pln_id, masterTableView.get_sortExpressions().toString(), GetFeeTypesSuccess, GetFeeTypesFailure);
                    }
                    return false;
                }

                function GetFeeTypesSuccess(result) {
                    var masterTableView = $find("<%= rgFeetypes.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(result[0].FeeTypesClientRowCount);
                            masterTableView.set_dataSource(result);
                            masterTableView.dataBind();
                            rgPlans_OnGridCreated($find("<%= rgFeetypes.ClientID %>"), '');
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyFeeTypes();
                    }
                    rgPlans_OnGridCreated($find("<%= rgFeetypes.ClientID %>"), '');
                    $find("<%= ralpSetupFundAllocation.ClientID %>").hide("<%= tblFundAllocation.ClientID %>");
                    return false;
                }

                function GetFeeTypesFailure(result) {
                    $find("<%= ralpSetupFundAllocation.ClientID %>").hide("<%= tblFundAllocation.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function rgFeeTypes_OnRowSelected(sender, args) {
                    if ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else {
                            BindFeeAllocation();
                        }
                    }
                    else {
                        BindFeeAllocation();
                    }
                }

                function rgFeetypes_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort") {
                        if ($find("<%= rgFeetypes.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if (($find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView()) == true) || (($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) || ($find("<%= rgTreaties.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTreaties.ClientID %>").get_masterTableView()) == true) || (($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0))) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else {
                                BindFeeTypes();
                            }
                        }
                    }
                }

                function BindEmptyFeeTypes() {
                    var masterTableView = $find("<%= rgFeetypes.ClientID %>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgPlans_OnGridCreated($find("<%= rgFeetypes.ClientID %>"), '');
                    BindEmptyFeeAllocation();
                    return false;
                }

                function rtsSetupFun_OnClientTabSelecting(sender, args) {

                    if (($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems().length > 0)) {
                        if ($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else if (($find("<%= rgTreaties.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTreaties.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }

                    if (($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems().length > 0)) {
                        if ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else if (($find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                }



                function rtsSetupFun_OnClientTabSelected(sender, args) {
                    var SelTab = sender.get_selectedTab().get_value();
                    if (SelTab == "FT") {
                        if (document.getElementById("<%= hfGrpID.ClientID %>").value != 0) {
                            BindFeeTypes();
                            var rgFeeAllocation = $find("<%= rgFeeAllocation.ClientID %>");
                            rgFeeAllocation.get_masterTableView().hideFilterItem();
                            $telerik.findElement(rgFeeAllocation.get_element(), "lnkClearFilterFeeAll").style.display = "none";
                        }
                        else {
                            BindEmptyFeeTypes();
                            var rgFeeAllocation = $find("<%= rgFeeAllocation.ClientID %>");
                            rgFeeAllocation.get_masterTableView().hideFilterItem();
                            $telerik.findElement(rgFeeAllocation.get_element(), "lnkClearFilterFeeAll").style.display = "none";
                        }
                    }
                    else {
                        if (document.getElementById("<%= hfGrpID.ClientID %>").value != 0) {
                            BindTreaties();
                        }
                        else {
                            BindEmptyTreaties();
                        }
                    }
                    return false;
                }

                    function imgRefreshFeetype_OnClientClick(sender) {
                        if (document.getElementById("<%= hfGrpID.ClientID %>").value == 0) {
                            alert("Please select a plan");
                            return false;
                        }
                        if ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            BindFeeTypes();
                            return false;
                        }
                        else {
                            BindEmptyFeeTypes();
                            return false;
                        }
                    }

                //----------------------------------rgFeeAllocation----------------------------------------------//

                    function rntbPercentage_OnBlur(sender, args) {
                        var perctge = parseFloat(sender.get_value());
                        if (perctge != "") {
                            if (perctge < -999.999 || perctge > 999.999) {
                                alert("Field must be of form 999D999%");
                                sender.set_value("");
                                sender.focus();
                            }
                        }
                    }


                    function rcbParties_OnClientItemsRequested(sender, args) {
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

                    function rcbParties_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                    }


                    function rcbGlAcc_OnClientItemsRequested(sender, args) {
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

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbGlAcc_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function BindFeeAllocation() {
                        $find("<%= ralpSetupFundAllocation.ClientID %>").show("<%= tblFundAllocation.ClientID %>");
                        var masterTableView = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView();                     
                        if (masterTableView != null) {
                            var pln_id = $find("<%=rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PLN_ID");
                            var fee_typ_id = $find("<%=rgFeetypes.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("fee_typ_id");
                            if (fee_typ_id == null) {
                                BindEmptyAllocation();
                            }
                            PageMethods.GetFeeAllocation(pln_id, fee_typ_id, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetFeeAllocationSuccess, GetFeeAllocationFailure);
                        }
                        return false;
                    }

                    function GetFeeAllocationSuccess(result) {
                        var masterTableView = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView();
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                            ClearBatchEditingChanges($find("<%= rgFeeAllocation.ClientID%>"));
                            DeleteNegativeIndexItem($find("<%= rgFeeAllocation.ClientID%>"));
                        }
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_virtualItemCount(result[0].FeeAllocationRowCount);
                                masterTableView.set_dataSource(result);
                                masterTableView.dataBind();
                                rgPlans_OnGridCreated($find("<%= rgFeeAllocation.ClientID %>"), '');
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                                CallFeeCount = "Y";
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyFeeAllocation();
                        }
                        rgPlans_OnGridCreated($find("<%= rgFeeAllocation.ClientID %>"), '');
                        $find("<%= ralpSetupFundAllocation.ClientID %>").hide("<%= tblFundAllocation.ClientID %>");
                        return false;
                    }

                function GetFeeAllocationFailure(result) {
                    $find("<%= ralpSetupFundAllocation.ClientID %>").hide("<%= tblFundAllocation.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function BindEmptyFeeAllocation() {
                    var masterTableView = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgPlans_OnGridCreated($find("<%= rgFeeAllocation.ClientID %>"), '');
                    return false;
                }

                function rgFeeAllocation_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        if ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if (($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || $find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }

                            else {
                                BindFeeAllocation();
                            }
                        }
                    }
                    return false;
                }

                function lnkShowFilterFeeAll_OnClientClick(sender) {
                    if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        if ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("rgFeeAllocation").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgFeeAllocation.ClientID %>").get_element(), "lnkClearFilterFeeAll").style.display = "";
                        }
                        else {
                            $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgFeeAllocation.ClientID %>").get_element(), "lnkClearFilterFeeAll").style.display = "none";
                        }
                        rgPlans_OnGridCreated($find("<%= rgFeeAllocation.ClientID %>"), '');
                        return false;
                    }
                    else {
                        alert("Please select a plan");
                        return false;
                    }
                }

                    function lnkAddRecFeeAll_OnClientClick(sender) {
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ((sender.id.toString().indexOf("lnkAddRec") != -1 || sender.id.toString().indexOf("inkAddRec") != -1) && $find("<%= rgFeeTypes.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a Fee Type");
                                return false;
                            }
                            var rgFeeAllocation = $find("<%= rgFeeAllocation.ClientID %>");
                            var lnkShowFilterFeeAll = $telerik.findElement($find("<%= rgFeeAllocation.ClientID %>").get_element(), "lnkShowFilterFeeAll");
                            if (lnkShowFilterFeeAll.innerHTML == "Hide Filter") {
                                alert("Please hide filter");
                                return false;
                            }
                            else {
                                var TransCount = $find("<%=rgFeetypes.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("TransCount");
                                if (TransCount > 0 && document.getElementById("<%= hfSuperUserFlag.ClientID %>").value == 'Y') {
                                    alert("There are transactions on this record. Please verify before OVERRIDE");
                                }
                                var rgFeeAllocation = $find("<%=rgFeeAllocation.ClientID %>");
                                rgFeeAllocation.clearSelectedItems();
                                rgFeeAllocation.ClientSettings.AllowSelect = false;
                                CallFeeCount = "N";
                                rgFeeAllocation.get_batchEditingManager().addNewRecord(rgFeeAllocation.get_masterTableView());
                            }
                            rgPlans_OnGridCreated($find("<%= rgFeeAllocation.ClientID %>"), '');
                            return false;
                        }
                        else {
                            alert("Please select a plan");
                            return false;
                        }
                    }

                    function ibFeeAllCancelChanges_OnClientClick() {
                        var rgFeeAllocation = $find("<%= rgFeeAllocation.ClientID %>");
                        $find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager()._tryCloseEdits($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView());
                        if (($find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView()) == true) || ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                                return false;
                            }
                            ClearBatchEditingChanges(rgFeeAllocation);
                            DeleteNegativeIndexItem(rgFeeAllocation);
                        }
                        BindFeeAllocation();
                        return false;
                    }

                    function imgHotKeys_OnMouseOver(sender, args) {
                        var grid = sender.id.split("_")[0];
                        var radToolTip = $find("<%= ucHotKeys.ClientID %>" + "_rtHotKey");
                        radToolTip.show();
                        $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                        if (grid == "rgFeeAllocation") {
                            ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N');
                        }
                    }

                    function rgFeeAllocation_onKeyDown(sender, event) {
                        //F6
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                            if (event.keyCode == '<%= Resources.ShortCutKeys.AddNewRecord %>') {
                                event.preventDefault();
                                var lnkShowFilterFeeAll = $telerik.findElement($find("<%= rgFeeAllocation.ClientID %>").get_element(), "lnkShowFilterFeeAll");
                                if (lnkShowFilterFeeAll.innerHTML == "Hide Filter") {
                                    alert("Please hide filter");
                                    return false;
                                }
                                else {
                                    var TransCount = $find("<%=rgFeetypes.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("TransCount");
                                    if (TransCount > 0 && document.getElementById("<%= hfSuperUserFlag.ClientID %>").value == 'Y') {
                                        alert("There are transactions on this record. Please verify before OVERRIDE");

                                    }
                                    var rgFeeAllocation = $find("<%=rgFeeAllocation.ClientID %>");
                                    rgFeeAllocation.clearSelectedItems();
                                    rgFeeAllocation.ClientSettings.AllowSelect = false;
                                    CallFeeCount = "N";
                                    rgFeeAllocation.get_batchEditingManager().addNewRecord(rgFeeAllocation.get_masterTableView());
                                }
                            }
                            //F4
                            else if (event.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                                event.preventDefault();
                                var rgFeeAllocation = $find("<%= rgFeeAllocation.ClientID %>");
                                rgFeeAllocation.get_batchEditingManager()._tryClosedEdits;
                                if (rgFeeAllocation.get_masterTableView().get_selectedItems().length == 0) {
                                    alert("Please select a record to copy");
                                    return false;
                                }
                                populateRecFlag = "Y";
                                var TransCount = $find("<%=rgFeetypes.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("TransCount");
                                if (TransCount > 0 && document.getElementById("<%= hfSuperUserFlag.ClientID %>").value == 'Y') {
                                    alert("There are transactions on this record. Please verify before OVERRIDE");
                                }
                                rgFeeAllocation.get_masterTableView().fireCommand("InitInsert", "");
                                populateRecFlag = "N";
                            }
                            rgPlans_OnGridCreated($find("<%= rgFeeAllocation.ClientID%>"), '');
                        }
                    }
                    function imgRefreshFeeAll_OnClientClick(sender) {
                        if (document.getElementById("<%= hfGrpID.ClientID %>").value == 0) {
                            alert("Please select a plan");
                            return false;
                        }
                        if ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        if ($find("<%= rgFeeTypes.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            var rgFeeAllocation = $find("<%=rgFeeAllocation.ClientID%>");
                            var masterTableView = $find("<%=rgFeeAllocation.ClientID %>").get_masterTableView();
                            var GridHasChanges = rgFeeAllocation.get_batchEditingManager().hasChanges(masterTableView);
                            if (GridHasChanges == false) {
                                BindFeeAllocation();
                            }
                            else {
                                alert("Please save or cancel the changes");
                            }
                            return false;
                        }
                        else {
                            BindEmptyFeeAllocation();
                            return false;
                        }
                    }

                    function FundFeeAll_XMLForm(fnd_all_id, fee_typ_id, pty_id, percentage, int_acc_id, pln_id, mode) {
                        FundFeeAllXML = FundFeeAllXML + "<fund_rec><fnd_all_id>" + fnd_all_id + "</fnd_all_id>";
                        FundFeeAllXML = FundFeeAllXML + "<fee_typ_id>" + fee_typ_id + "</fee_typ_id>";
                        FundFeeAllXML = FundFeeAllXML + "<pty_id>" + pty_id + "</pty_id>";
                        FundFeeAllXML = FundFeeAllXML + "<percentage>" + percentage + "</percentage>";
                        FundFeeAllXML = FundFeeAllXML + "<int_acc_id>" + int_acc_id + "</int_acc_id>";
                        FundFeeAllXML = FundFeeAllXML + "<pln_id>" + pln_id + "</pln_id>";
                        FundFeeAllXML = FundFeeAllXML + "<opmode>" + mode + "</opmode></fund_rec>";
                    }

                    function FormFundFeeAllXML() {
                        FundFeeAllXML = "";
                        var ReplaceSpecialChars = { "%": "" };
                        var masterTableView = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView();
                        var rgFeeAllocation = $find("<%= rgFeeAllocation.ClientID %>");
                        var dataItemCount = masterTableView.get_dataItems().length;
                        for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                            var dataItem = masterTableView.get_dataItems()[itemIndex];
                            if (dataItem.get_itemIndexHierarchical() < 0) {
                                var pty_id = rgFeeAllocation.get_batchEditingManager().getCellValue(dataItem.get_cell("pty_id"));
                                var int_acc_id = rgFeeAllocation.get_batchEditingManager().getCellValue(dataItem.get_cell("int_acc_id"));
                                var percentage = rgFeeAllocation.get_batchEditingManager().getCellValue(dataItem.get_cell("percentage"));
                                if (percentage != null) {
                                    percentage = percentage.replace(/%/g, function (match) { return ReplaceSpecialChars[match] });
                                }
                                var pln_id = $find("<%=rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PLN_ID");
                                var fee_typ_id = $find("<%=rgFeetypes.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("fee_typ_id");
                                FundFeeAll_XMLForm("", fee_typ_id, pty_id, percentage, int_acc_id, pln_id, "INSERT");
                            }
                            else {
                                break;
                            }
                        }
                        var rlbFeeAllClient = $find("<%= rlbFeeAllClient.ClientID %>");
                        var listBoxItemCount = rlbFeeAllClient.get_items().get_count();
                        var pln_id = $find("<%=rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PLN_ID");
                        var fee_typ_id = $find("<%=rgFeetypes.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("fee_typ_id");
                        for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                            var item = rlbFeeAllClient.getItem(listItemIndex);
                            var percentage = item.get_text().split("|")[2].replace(/%/g, function (match) { return ReplaceSpecialChars[match] });
                            FundFeeAll_XMLForm(item.get_value(), fee_typ_id, item.get_text().split("|")[0], percentage, item.get_text().split("|")[1], pln_id, "UPDATE");
                        }
                    }

                    function ibFeeAllSaveChanges_OnClientClick(sender) {
                        var currEditRow;
                        currEditRow = $find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().get_currentlyEditedRow();
                        if (currEditRow == null) {
                            var rgFeeAllocation = $find("<%= rgFeeAllocation.ClientID %>");
                            var masterTableView = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView();
                            var result;
                            var GridHasChanges = rgFeeAllocation.get_batchEditingManager().hasChanges(masterTableView);
                            if (GridHasChanges == true) {
                                $find("<%= ralpSetupFundAllocation.ClientID %>").show("<%= tblFundAllocation.ClientID %>");
                                result = FormFundFeeAllXML();
                                if (result == false) {
                                    return false;
                                }
                                PageMethods.ManageFundFeeAllXML("<pln_fnd_alloc>" + FundFeeAllXML + "</pln_fnd_alloc>", ManageFundFeeAllXMLSuccess, ManageFundFeeAllXMLFailure);
                            }
                            else {
                                alert("No changes to save");
                            }
                            return false;
                        }
                        else {
                            return false;
                        }
                    }

                    function ManageFundFeeAllXMLSuccess(result) {
                        if (result.split("|")[0] == "ERROR") {
                            alert(result.split("|")[1]);
                        }
                        else {
                            BindFeeAllocation();
                        }
                        $find("<%= ralpSetupFundAllocation.ClientID %>").hide("<%= tblFundAllocation.ClientID %>");
                    }

                    function ManageFundFeeAllXMLFailure(result) {
                        $find("<%= ralpSetupFundAllocation.ClientID %>").hide("<%= tblFundAllocation.ClientID %>");
                        alert(result.get_message());
                    }

                    function rcbParties_OnClientDropDownClosed(sender, args) {
                        var rtbptyid = $find(sender.get_id().replace("PTY_NUM_rcbParties", "pty_id_rtbptyid"));
                        if (sender.get_value() != "") {
                            rtbptyid.set_value(sender.get_value());
                        }
                        else {
                            sender.set_text("");
                        }
                        return false;
                    }

                    function rcbGlAcc_OnClientDropDownClosed(sender, args) {
                        var rtbintaccid = $find(sender.get_id().replace("gl_account_rcbGlAcc", "int_acc_id_rtbintaccid"));
                        if (sender.get_value() != "") {
                            rtbintaccid.set_value(sender.get_value());
                        }
                        else {
                            sender.set_text("");
                            
                        }
                        return false;
                    }

                    function ClearBatchEditingChanges(sender) {
                        $find("<%= rlbFeeAllClient.ClientID %>").get_items().clear();
                        sender.get_batchEditingManager()._changes = {};
                        $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                        sender.repaint();
                        return false;
                    }

                    function rgFeeAllocation_OnBatchEditCellValueChanged(sender, args) {
                        if (args.get_row().id.toString().indexOf("-") == -1) {
                            if (args.get_columnUniqueName() == "pty_id" || args.get_columnUniqueName() == "int_acc_id" || args.get_columnUniqueName() == "percentage") {
                                var dataItem = args.get_row().control;
                                var old_percentage = dataItem.getDataKeyValue("percentage");
                                var old_pty_id = dataItem.getDataKeyValue("pty_id");
                                var old_int_acc_id = dataItem.getDataKeyValue("int_acc_id");
                                var fnd_all_id = dataItem.getDataKeyValue("fnd_all_id");

                                if (args.get_columnUniqueName() == "int_acc_id") {
                                    var int_acc_id = args.get_editorValue();
                                    var percentage = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "percentage"));
                                    var pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pty_id"));
                                    var int_acc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "int_acc_id"));
                                }

                                if (args.get_columnUniqueName() == "pty_id") {
                                    var pty_id = args.get_editorValue();
                                    var percentage = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "percentage"));
                                    var int_acc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "int_acc_id"));
                                    var pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pty_id"));
                                }
                                if (args.get_columnUniqueName() == "percentage") {
                                    var percentage = args.get_editorValue();
                                    var int_acc_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "int_acc_id"));
                                    var pty_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pty_id"));
                                    var percentage = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "percentage"));
                                }

                                var rlbFeeAllClient = $find("<%= rlbFeeAllClient.ClientID %>");
                                var matchItem = rlbFeeAllClient.findItemByValue(fnd_all_id);
                                if (matchItem == null) {
                                    var item = new Telerik.Web.UI.RadListBoxItem();
                                    item.set_text(pty_id + "|" + int_acc_id + "|" + percentage);
                                    item.set_value(fnd_all_id);
                                    rlbFeeAllClient.trackChanges();
                                    rlbFeeAllClient.get_items().add(item);
                                    rlbFeeAllClient.commitChanges();
                                }
                                else {
                                    if (old_pty_id != pty_id || old_int_acc_id != int_acc_id || old_percentage != percentage) {
                                        matchItem.set_text(pty_id + "|" + int_acc_id + "|" + percentage);
                                    }
                                    else {
                                        rlbFeeAllClient.trackChanges();
                                        rlbFeeAllClient.get_items().remove(matchItem);;
                                        rlbFeeAllClient.commitChanges();
                                    }
                                }
                            }
                        }
                    }

                    function rgFeeAllocation_OnRowDataBound(sender, args) {         
                        var lblPercentage = args.get_item().findElement("lblPercentage");
                        if (args.get_item().get_dataItem().percentage != null)
                            lblPercentage.innerHTML = args.get_dataItem()["percentage"];
                        else
                            lblPercentage.innerHTML = "";

                        if (args.get_item().findElement("DelCmdClmn") != null) {
                            document.getElementById(args.get_item().findElement("DelCmdClmn").id).setAttribute("fnd_all_id", args.get_dataItem()["fnd_all_id"]);
                            document.getElementById(args.get_item().findElement("DelCmdClmn").id).setAttribute("pty_num", args.get_dataItem()["pty_num"]);
                            document.getElementById(args.get_item().findElement("DelCmdClmn").id).setAttribute("INDEX", args.get_item().get_itemIndexHierarchical());
                            document.getElementById(args.get_item().findElement("DelCmdClmn").id).setAttribute("onclick", "javascript:return DeletePtyNum(this);");
                        }
                    }

                    function DeletePtyNum(sender) {
                        var rgFeeAllocation = $find("<%= rgFeeAllocation.ClientID%>").get_masterTableView();
                         $find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager()._tryCloseEdits($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView());
                        if (($find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView()) == true) || ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        rgFeeAllocation.selectItem(rgFeeAllocation.get_dataItems()[sender.getAttribute("INDEX")].get_element());
                        rgFeeAllocation.selectItem(rgFeeAllocation.get_dataItems()[sender.getAttribute("INDEX")].get_element());
                        document.getElementById("<%= hfFndAllId.ClientID %>").value = sender.getAttribute("fnd_all_id");
                        PageMethods.GetFeeTransCount(document.getElementById("<%= hfFndAllId.ClientID %>").value, GetFeeTransCountSuccess, GetFeeTransCountFailure);
                        document.getElementById("<%= hfPartyNum.ClientID %>").value = sender.getAttribute("pty_num");                       
                        DeleteFeeAlloc = "DELETE";
                        return false;
                    }

                    function GetFeeTransCountSuccess(FeeCount) {
                        if (FeeCount.split("|")[0] == "SUCCESS") {
                            if (FeeCount.split("|")[1] >= 0) {
                                document.getElementById("<%= hfFeeCount.ClientID %>").value = FeeCount.split("|")[1];
                                var TransCount = document.getElementById("<%= hfFeeCount.ClientID %>").value;
                                if (DeleteFeeAlloc == "DELETE") {
                                    var fnd_all_id = document.getElementById("<%= hfFndAllId.ClientID %>").value;
                                    var pty_num = document.getElementById("<%= hfPartyNum.ClientID %>").value;
                                    if (confirm("Are you sure you want to delete - " + pty_num + "?")) {

                                        if (TransCount > 0 && document.getElementById("<%= hfSuperUserFlag.ClientID %>").value == 'N') {
                                            alert("Transactions exists. Delete not allowed");
                                            return false;
                                        }
                                        else if (TransCount == 0 && document.getElementById("<%= hfSuperUserFlag.ClientID %>").value == 'Y') {
                                            FundFeeAllXML = "";
                                            FundFeeAll_XMLForm(fnd_all_id, '', '', '', '', '', 'DELETE');
                                            $find("<%= ralpSetupFundAllocation.ClientID %>").show("<%= tblFundAllocation.ClientID %>");
                                            PageMethods.ManageFundFeeAllXML("<pln_fnd_alloc>" + FundFeeAllXML + "</pln_fnd_alloc>", ManageFundFeeAllXMLSuccess, ManageFundFeeAllXMLFailure);
                                        }
                                        else if ($find("<%= rgFeeAllocation.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID%>").get_masterTableView()) == false) {
                                            if (confirm("There are transactions on this record. Please verify before OVERRIDE") == false) {
                                                return false;
                                            }
                                            else {
                                                FundFeeAllXML = "";
                                                FundFeeAll_XMLForm(fnd_all_id, '', '', '', '', '', 'DELETE');
                                                $find("<%= ralpSetupFundAllocation.ClientID %>").show("<%= tblFundAllocation.ClientID %>");
                                                PageMethods.ManageFundFeeAllXML("<pln_fnd_alloc>" + FundFeeAllXML + "</pln_fnd_alloc>", ManageFundFeeAllXMLSuccess, ManageFundFeeAllXMLFailure);
                                            }
                                        }
                                        else {
                                            alert("Please save or cancel the changes");
                                        }
                                    }
                                    DeleteFeeAlloc = "";
                                    return false;
                                }
                                else if (TransCount > 0 && CallFeeCount == "N") {
                                    if (document.getElementById("<%= hfSuperUserFlag.ClientID %>").value == 'Y') {
                                        if (flag == true) {
                                            flag = false;
                                            alert("There are transactions on this record. Please verify before OVERRIDE");
                                            CallFeeCount = "Y";
                                            return false;
                                        }
                                    }
                                    else {
                                        if (document.getElementById("<%= hfSuperUserFlag.ClientID %>").value == 'N') {
                                            $find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager()._tryCloseEdits($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView());
                                        }
                                        if (editflag == true)
                                            alert("Transactions exists. Edit not allowed"); {
                                            editflag = false;
                                            CallFeeCount = "Y";
                                            return false;
                                        }
                                    }
                                }
                            }
                        }
                        else if (FeeCount.split("|")[0] == "ERROR") {
                            alert(FeeCount.split("|")[1]);
                        }
                        else if (FeeCount == "Session Expired") {
                            alert("Session Expired");
                        }
                        CallFeeCount = "Y";
                    }

                    function GetFeeTransCountFailure(FeeCount) {
                        alert(result.get_message());
                    }     

                    function rgFeeAllocation_OnRowSelected(sender, args) {
                        CallFeeCount = "Y";
                    }
                        
                    function rgFeeAllocation_OnBatchEditOpening(sender, args) {
                        if (CallFeeCount == "Y") {
                            document.getElementById("<%= hfFeeCount.ClientID %>").value = ""
                            if ($find("rgFeeAllocation").get_masterTableView().get_selectedItems()[0].getDataKeyValue("fnd_all_id") != null) {
                                PageMethods.GetFeeTransCount($find("<%=rgFeeAllocation.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("fnd_all_id"), GetFeeTransCountSuccess, GetFeeTransCountFailure);
                                CallFeeCount = "N";
                            }
                        }
                        if (args.get_columnUniqueName() == "fnd_all_id") {
                            editflag = true;
                            flag = true;
                        }
                    }

                    function rgFeeAllocation_OnBatchEditOpened(sender, args) {
                        if (args.get_columnUniqueName() == "gl_account") {
                            var rcbGlAcc = $telerik.findControl(args.get_cell(), "rcbGlAcc");
                            if (rcbGlAcc != null) {
                                rcbGlAcc.clearItems();
                            }
                        }
                        if (args.get_columnUniqueName() == "PTY_NUM") {
                            var rcbParties = $telerik.findControl(args.get_cell(), "rcbParties");
                            if (rcbParties != null) {
                                rcbParties.clearItems();
                            }
                        }
                        if (populateRecFlag == "Y") {
                            var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                            var masterTableView = sender.get_masterTableView();

                            if (args.get_columnUniqueName() == "pty_id") {
                                var pty_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "pty_id").children[0].innerHTML;
                                $telerik.findControl(args.get_cell(), "rtbptyid").set_value(pty_id.trim());
                            }
                            if (args.get_columnUniqueName() == "int_acc_id") {
                                var int_acc_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "int_acc_id").children[0].innerHTML;
                                $telerik.findControl(args.get_cell(), "rtbintaccid").set_value(int_acc_id.trim());
                            }

                            if (args.get_columnUniqueName() == "PTY_NUM") {
                                var PTY_NUM = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "PTY_NUM").children[0].innerHTML;
                                $telerik.findControl(args.get_cell(), "rcbParties").get_items().clear();
                                $telerik.findControl(args.get_cell(), "rcbParties").clearSelection();
                                $telerik.findControl(args.get_cell(), "rcbParties").set_text(PTY_NUM.trim());
                                $telerik.findControl(args.get_cell(), "rcbParties").set_value(masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "pty_id").children[0].innerHTML.trim());
                            }
                            if (args.get_columnUniqueName() == "gl_account") {
                                var gl_account = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "gl_account").children[0].innerHTML;
                                $telerik.findControl(args.get_cell(), "rcbGlAcc").get_items().clear();
                                $telerik.findControl(args.get_cell(), "rcbGlAcc").clearSelection();
                                $telerik.findControl(args.get_cell(), "rcbGlAcc").set_text(gl_account.trim());
                                $telerik.findControl(args.get_cell(), "rcbGlAcc").set_value(masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "int_acc_id").children[0].innerHTML.trim());
                            }
                            if (args.get_columnUniqueName() == "percentage") {
                                var percentage = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "percentage").children[0].innerText.trim();
                                $telerik.findControl(args.get_cell(), "rntbPercentage").set_value(percentage.trim());
                            }
                        }
                    }

        function GetSelectedItem() {
            var masterTableView = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView();
            var currentRecIndex = $find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
            if (currentRecIndex < 0) {
                if (masterTableView.get_selectedItems().length == 0) {
                    alert("Please select a record");
                    return false;
                }
                selectedItem = masterTableView.get_selectedItems()[0];
                if (currentRecIndex == selectedItem.get_itemIndexHierarchical())
                    return false;
            }
            else if (currentRecIndex == 0) {
                alert("No record to copy.");
                return false;
            }
            else {
                selectedItem = masterTableView.get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
            }
        }

        function GetAddedRecordCount() {
            var count = 0;
            var totItemCount = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems().length;
            for (itemIndex = 0; itemIndex < totItemCount; itemIndex++) {
                if ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0)
                    count++;
                else
                    break;
            }
            return count;
        }

        function rcbParties_OnKeyDown(sender, event) {
            if (event.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                event.preventDefault();
                var masterTableView = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView();
                var rtbptyid = "";
                if (GetSelectedItem() == false)
                    return false;
                rtbptyid = masterTableView.getCellByColumnUniqueName(selectedItem, "pty_id").children[0].innerHTML.trim();
                sender.control.get_items().clear();
                sender.control.clearSelection();
                sender.control.set_text(masterTableView.getCellByColumnUniqueName(selectedItem, "PTY_NUM").children[0].innerHTML.trim());
                sender.control.set_value(rtbptyid.trim());
                $find(sender.control.get_id().replace("PTY_NUM_rcbParties", "pty_id_rtbptyid")).set_value(rtbptyid.trim());
            }
        }

        function rcbGlAcc_OnKeyDown(sender, event) {
            if (event.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                event.preventDefault();
                var masterTableView = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView();
                var rtbintaccid = "";
                if (GetSelectedItem() == false)
                    return false;
                rtbintaccid = masterTableView.getCellByColumnUniqueName(selectedItem, "int_acc_id").children[0].innerHTML.trim();
                sender.control.get_items().clear();
                sender.control.clearSelection();
                sender.control.set_text(masterTableView.getCellByColumnUniqueName(selectedItem, "gl_account").children[0].innerHTML.trim());
                sender.control.set_value(rtbintaccid.trim());
                $find(sender.control.get_id().replace("gl_account_rcbGlAcc", "int_acc_id_rtbintaccid")).set_value(rtbintaccid.trim());
            }
        }

        function rntbPercentage_OnKeyDown(sender, event) {
            if (event.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                event.preventDefault();
                var masterTableView = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView();
                var percentage = "";
                if (GetSelectedItem() == false)
                    return false;
                percentage = masterTableView.getCellByColumnUniqueName(selectedItem, "percentage").children[0].innerText.trim();
                sender.control.set_value(percentage.trim());
            }
        }

        function lnkClearFilterFeeAll_OnClientClick(sender) {
            clearFilter();
            return false;
        }

        function clearFilter() {
            var rgFeeAllocation = $find("<%= rgFeeAllocation.ClientID %>");
            var filterRow = $telerik.$(rgFeeAllocation.get_element()).find(".rgFilterRow");
            var PTY_NUM = $telerik.findElement(filterRow[0], "PTY_NUM");
            var gl_account = $telerik.findElement(filterRow[0], "gl_account");
            var percentage = $telerik.findElement(filterRow[0], "percentage");
            var description = $telerik.findElement(filterRow[0], "description");

            rgFeeAllocation.get_masterTableView().get_filterExpressions().clear();

            if (PTY_NUM.value != "" || gl_account.value != "" || percentage.value != "" || description.value != "") {
                BindFeeAllocation();
            }
            PTY_NUM.value = "";
            gl_account.value = "";
            percentage.value = "";
            description.value = "";
        }

        //=================Find Button To search group============//
        function imgSearchGrpnum_OnClientClicked(sender) {
            if ($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                if (($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgTreaties.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTreaties.ClientID %>").get_masterTableView()) == true)) {
                    alert("Please save or cancel the changes");
                    return false;
                }
            }
            if ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
            }
             ucSearchGroup("", "N");
             return false;
        }

                function ucSearchGroupResult(grpNum, grpID, ACA_REPORT_BASIS, grpname, context) {
                    document.getElementById("<%= hfGrpID.ClientID%>").value = grpID;
                    $find("<%= rcbGrp.ClientID %>").set_text(grpNum);
                    $find("<%= rtbGrpName.ClientID %>").set_value(grpname);
                    BindRecordPlans();
                }

                function rcbGrp_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grpUniversity"] = "N";
                    args.get_context()["Corporate"] = "N";
                }


                function rcbGrp_OnClientItemsRequested(sender, args) {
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

                function rcbGrp_OnClientSelectedIndexChanged(sender, args) {
                    if (($find("<%=rcbGrp.ClientID%>").get_value() != "")) {
                        $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                        BindRecordPlans();
                    }
                    else {
                        BindEmptyPlans();
                    }
                    return false;
                }

                    function rcbGrp_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                            document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                            sender.clearSelection();
                            BindEmptyPlans();
                        }
                    }

                    function rcbGrp_OnClientDropDownOpening(sender, args) {
                        if ($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgTreaties.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgTreaties.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTreaties.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);                               
                            }
                        }
                        if ($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgFeeAllocation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgFeeAllocation.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                        }
                        return false;
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function rcbGrp_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                </script>
            </telerik:RadScriptBlock>
            <UC:ucHotKeys ID="ucHotKeys" runat="server" />
            <table id="tblFundAllocation" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td style="padding-left: 12px" valign="top" width="23px">
                        <asp:ImageButton ID="imgSearchGrpnum" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                            ToolTip="Search Groups" OnClientClick="return imgSearchGrpnum_OnClientClicked(this)" />
                    </td>
                    <td valign="top" width="45px">
                        <asp:Label ID="lblGroupNum" runat="server" Text="Group :"></asp:Label>
                    </td>
                    <td valign="top" width="160px">
                        <telerik:RadComboBox ID="rcbGrp" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                            TabIndex="1" Width="150px" DropDownWidth="400px" OnClientItemsRequesting="rcbGrp_OnClientItemsRequesting"
                            EnableTextSelection="true" OnClientItemsRequested="rcbGrp_OnClientItemsRequested" OnClientDropDownOpening="rcbGrp_OnClientDropDownOpening"
                            AutoPostBack="false" OnClientSelectedIndexChanged="rcbGrp_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbGrp_OnClientDropDownClosed"
                            EnableLoadOnDemand="true" HighlightTemplatedItems="true" MarkFirstMatch="true" OnClientKeyPressing="rcbGrp_OnClientKeyPressing"
                            Filter="StartsWith">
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
                                                                           <table >
                                                                            <tr>
                                                                                <td align="left" style="width: 80px;">
                                                                                   #= Text #
                                                                                </td>
                                                                                <td align="left" >
                                                                                    #= Attributes.name #     
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                            </ClientItemTemplate>
                            <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                    <td valign="top">
                        <telerik:RadTextBox ID="rtbGrpName" runat="server" Width="350px" ReadOnly="true"
                            onkeydown="PreventBackSpaceTemp(this, event);"  ClientEvents-OnKeyPress="RestrictEnterKey" AutoPostBack="false">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td colspan="3">
                        <telerik:RadGrid ID="rgPlans" runat="server" AutoGenerateColumns="False" Width="990px"
                            AllowFilteringByColumn="true" AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                            onkeydown="rgPlans_gridKeyDown(this,event);">
                            <GroupingSettings CaseSensitive="false" />
                            <ClientSettings>
                                <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                                <ClientEvents OnGridCreated="rgPlans_OnGridCreated" OnCommand="rgPlans_OnCommand"
                                    OnRowSelected="rgPlans_OnRowSelected" OnRowDeselecting="rgPlans_OnRowDeselecting" />
                                <Selecting AllowRowSelect="true" />
                            </ClientSettings>
                            <MasterTableView DataKeyNames="PLN_ID" ClientDataKeyNames="PLN_ID,PLN_NUM,DESCRIPTION,EFF_DATE,TERM_DATE,PLN_FND_TYP_CODE,PLN_TYP_CODE"
                                CommandItemDisplay="Top" PageSize="50" AllowPaging="true" AllowMultiColumnSorting="true"
                                TableLayout="Fixed" PagerStyle-AlwaysVisible="true">
                                <NoRecordsTemplate>
                                    No records to display.
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table width="100%">
                                        <tr>
                                            <td>
                                                <asp:Label ID="lblPlans" runat="server" Text="Plans" SkinID="NoBold"></asp:Label>
                                            </td>
                                            <td align="center" style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkGetRecord" runat="server" Text="Get Plans(F8)" CommandName="Rebind"
                                                    OnClientClick="return lnkGetRecord_OnClientClicking(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td style="width: 70px" align="right">
                                                <asp:LinkButton ID="lnkPlanClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkPlanClearFilter_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td style="width: 63px" align="right">
                                                <asp:LinkButton ID="lnkPlanShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                    OnClientClick="return lnkPlanShowFilter_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridBoundColumn DataField="PLN_NUM" FilterControlAltText="Filter PLN_NUM column"
                                        AutoPostBackOnFilter="true" HeaderText="Plan Num" UniqueName="PLN_NUM" FilterControlWidth="110px"
                                        CurrentFilterFunction="StartsWith">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="140px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                        AutoPostBackOnFilter="true" HeaderText="Description" UniqueName="DESCRIPTION"
                                        FilterControlWidth="210px" CurrentFilterFunction="StartsWith">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="240px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridDateTimeColumn DataField="EFF_DATE" FilterControlAltText="Filter EFF_DATE column"
                                        FilterDateFormat="MM-dd-yyyy" HeaderText="Eff Date" SortExpression="EFF_DATE"
                                        UniqueName="EFF_DATE" AutoPostBackOnFilter="true" FilterControlWidth="70px" CurrentFilterFunction="EqualTo"
                                        PickerType="None" DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime"
                                        AndCurrentFilterFunction="EqualTo">
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="100px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridDateTimeColumn DataField="TERM_DATE" FilterControlAltText="Filter TERM_DATE column"
                                        FilterDateFormat="MM-dd-yyyy" HeaderText="Term Date" SortExpression="TERM_DATE"
                                        UniqueName="TERM_DATE" AutoPostBackOnFilter="true" FilterControlWidth="70px"
                                        CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                        DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="100px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridBoundColumn DataField="PLN_FND_TYP_CODE" FilterControlAltText="Filter PLN_FND_TYP_CODE column"
                                        AutoPostBackOnFilter="true" HeaderText="Funding" UniqueName="PLN_FND_TYP_CODE"
                                        FilterControlWidth="110px" CurrentFilterFunction="StartsWith">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="140px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="PLN_TYP_CODE" FilterControlAltText="Filter PLN_TYP_CODE column"
                                        AutoPostBackOnFilter="true" HeaderText="Type" UniqueName="PLN_TYP_CODE" FilterControlWidth="110px"
                                        CurrentFilterFunction="StartsWith">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="140px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="PLN_ID" FilterControlAltText="Filter column column"
                                        Display="false" AutoPostBackOnFilter="true" HeaderText="PLN_ID" UniqueName="PLN_ID">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                         <asp:HiddenField ID="hfReqContext" runat="server" />
                        <asp:HiddenField ID="hfGrpID" runat="server" Value="0" />
                        <asp:HiddenField ID="hfSourcePlnId" runat="server" Value="0" />
                        <asp:HiddenField ID="hfSuperUserFlag" runat="server" />
                        <asp:HiddenField ID="hfFeeCount" runat="server" />
                        <asp:HiddenField ID="hfFndAllId" runat="server" />
                        <asp:HiddenField ID="hfPartyNum" runat="server" />
                        <asp:HiddenField ID="hfComboBoxName" runat="server" Value="" />
                        <asp:HiddenField ID="hfComboNameTreaty" runat="server" Value="" />
                        <UC:ucSearchGroup ID="ucSearchGroup" runat="server">
                        </UC:ucSearchGroup>
                        <telerik:RadButton ID="rbHidden" runat="server" Style="display: none;" OnClientClicked="rbHidden_OnClientClicked"
                            AutoPostBack="false">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr id="trCopyFrom" runat="server">
                    <td>
                        <telerik:RadButton ID="rbCopyFrom" runat="server" Text="Copy from" AutoPostBack="false"
                            OnClientClicking="rbCopyFrom_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td colspan="3">
                        <telerik:RadTabStrip ID="rtsSetupFundAlloc" runat="server" MultiPageID="rmSetupFundAlloc"
                            ResolvedRenderMode="Classic" SelectedIndex="0" OnClientTabSelected="rtsSetupFun_OnClientTabSelected"
                            OnClientTabSelecting="rtsSetupFun_OnClientTabSelecting">
                            <Tabs>
                                <telerik:RadTab Text="Treaties" Value="T" PageViewID="rpvtreaties" Selected="true">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Fee Types" Value="FT" PageViewID="rpvFeeTypes">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                        <telerik:RadMultiPage ID="rmSetupFundAlloc" runat="server" Width="100%" SelectedIndex="0">
                            <telerik:RadPageView ID="rpvTreaties" runat="server" Width="100%">
                                <table>
                                    <tr>
                                        <td style="vertical-align: top;">
                                            <telerik:RadGrid ID="rgTreaties" runat="server" Width="350px" AutoGenerateColumns="False"
                                                ValidationSettings-ValidationGroup="vgTreaties" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                                AllowAutomaticInserts="true" AllowSorting="true" AllowAutomaticDeletes="true">
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgPlans_OnGridCreated" OnCommand="rgTreaties_OnCommand"
                                                        OnRowSelected="rgTreaties_OnRowSelected" OnBatchEditOpening="rgTreaties_OnBatchEditOpening"
                                                        OnBatchEditOpened="rgTreaties_OnBatchEditOpened" OnBatchEditClosed="rgTreaties_OnBatchEditClosed"
                                                        OnRowDataBound="rgTreaties_OnRowDataBound"  />
                                                    <Selecting AllowRowSelect="true" />
                                                </ClientSettings>
                                                <MasterTableView DataKeyNames="FND_ALL_ID" ClientDataKeyNames="FND_ALL_ID, TRY_ID"
                                                    TableLayout="Fixed" CommandItemDisplay="Top" EditMode="Batch" BatchEditingSettings-OpenEditingEvent="Click"
                                                    BatchEditingSettings-EditType="Row">
                                                    <NoRecordsTemplate>
                                                        <left>
                                                        No records to display.
                                                     </left>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="Table1" width="100%" runat="server">
                                                            <tr>
                                                                <td id="tdAddTreaty" runat="server" style="width: 20px">
                                                                    <asp:ImageButton ID="ibAddTreaty" runat="server" OnClientClick="return ibAddTreaty_OnClientClick(this)"
                                                                        CommandName="InitInsert" ImageUrl="~\Picture\AddRecord.gif" ToolTip="Add Treaty" />
                                                                </td>
                                                                <td>
                                                                    <asp:LinkButton ID="lbAddTreaty" runat="server" OnClientClick="return ibAddTreaty_OnClientClick(this)"
                                                                        Text="Add Treaty" CommandName="InitInsert"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 10px">
                                                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                                        OnClientClick="return SaveTreaty_OnClientClick(this);" TabIndex="14" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return SaveTreaty_OnClientClick(this);"
                                                                        TabIndex="15"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 10px">
                                                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                        TabIndex="16" OnClientClick="return CancelTreaty_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return CancelTreaty_OnClientClick(this);"
                                                                        TabIndex="17"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px" align="right">
                                                                    <asp:ImageButton ID="ibRefreshTreaty" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                                        CommandName="RebindGrid" OnClientClick="return ibRefreshTreaty_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="TreatiesCommandColumn"
                                                            ItemStyle-Wrap="false" InsertText="Save" UpdateText="Save" Visible="false">
                                                            <HeaderStyle VerticalAlign="Top" Width="0px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="TRY_ID" UniqueName="TRY_ID">
                                                            <HeaderStyle VerticalAlign="Top" Width="0px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="0px" />
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbTreatiesId" runat="server" Width="0px" Enabled="false">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                          #= TRY_ID #
                                                            </ClientItemTemplate>
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="FND_ALL_ID" UniqueName="FND_ALL_ID">
                                                            <HeaderStyle VerticalAlign="Top" Width="0px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="0px" />
                                                            <ClientItemTemplate>
                                                          #= FND_ALL_ID #
                                                            </ClientItemTemplate>
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            AutoPostBackOnFilter="true" HeaderText="Treaty" UniqueName="DESCRIPTION" FilterControlWidth="80px"
                                                            SortExpression="DESCRIPTION">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbTreaties" runat="server" EmptyMessage="Select" ChangeTextOnKeyBoardNavigation="true"
                                                                    Height="300px" Width="260px" MarkFirstMatch="true" OnClientItemsRequested="rcbTreaties_OnClientItemsRequested"
                                                                    AppendDataBoundItems="true" OnClientItemsRequesting="rcbTreaties_OnClientItemsRequesting"
                                                                    EnableLoadOnDemand="true" DropDownWidth="400px" Filter="StartsWith" TabIndex="61"
                                                                    DataValueField="try_id" DataTextField="description" OnClientDropDownClosed="rcbTreaties_OnClientDropDownClosed">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 190px">
                                                                                    <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 80px">
                                                                                    <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                                                </td>
                                                                                <td align="left">
                                                                                    <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ClientItemTemplate>
                                                                                       <table>
                                                                                           <tr>
                                                                                             <td align="left" style="width: 180px; vertical-align:top">
                                                                                               #= Text #
                                                                                               </td>
                                                                                            <td align="left" style="width: 90px; vertical-align:top" >
                                                                                                #= Attributes.effDate #     
                                                                                             </td>
                                                                                              <td align="left" style="vertical-align:top">
                                                                                                #= Attributes.termDate #     
                                                                                             </td>                                                                                              
                                                                                            </tr>
                                                                                        </table>
                                                                    </ClientItemTemplate>
                                                                    <WebServiceSettings Path="../wsAccount.asmx" Method="GetTreaties">
                                                                    </WebServiceSettings>
                                                                </telerik:RadComboBox>
                                                                <asp:RequiredFieldValidator ID="rfvTreaties" runat="server" ControlToValidate="rcbTreaties"
                                                                    Display="Dynamic" ForeColor="Red" ValidationGroup="vgTreaties"><br />Please select Treaty</asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                        #= DESCRIPTION #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="160px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="160px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteTreaty">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td style="vertical-align: top;">
                                            <telerik:RadGrid ID="rgPercentages" runat="server" Width="700px" AutoGenerateColumns="False"
                                                ValidationSettings-ValidationGroup="vgPerc" AllowSorting="true" GroupPanelPosition="Top"
                                                ResolvedRenderMode="Classic" AllowFilteringByColumn="true">
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgPlans_OnGridCreated" OnCommand="rgPercentages_OnCommand" />
                                                    <Selecting AllowRowSelect="true" />
                                                </ClientSettings>
                                                <MasterTableView TableLayout="Fixed" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                    ClientDataKeyNames="TRY_ID,PTY_NUM,PERCENTAGE,GL_ACCOUNT,EFFECTIVE_DATE,TERMINATION_DATE">
                                                    <NoRecordsTemplate>
                                                        <left>
                                                        No records to display.
                                                     </left>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td>
                                                                    <asp:Label ID="lblPerc" Text="Percentages" runat="server" SkinID="NoBold"></asp:Label>
                                                                </td>
                                                                <td style="width: 70px" align="right">
                                                                    <asp:LinkButton ID="lbPercentageClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lbPercentageClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 63px" align="right">
                                                                    <asp:LinkButton ID="lbPercentageFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lbPercentageShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px" align="right">
                                                                    <asp:ImageButton ID="ibRefreshPercentage" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                                        CommandName="RebindGrid" OnClientClick="return ibRefreshPercentage_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="PTY_NUM" FilterControlAltText="Filter PTY_NUM column"
                                                            HeaderText="Party Num" UniqueName="PTY_NUM" AutoPostBackOnFilter="true" FilterControlWidth="160px"
                                                            CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="PERCENTAGE" FilterControlAltText="Filter PERCENTAGE column"
                                                            AutoPostBackOnFilter="true" HeaderText="Percentage" UniqueName="PERCENTAGE" FilterControlWidth="60px"
                                                            SortExpression="PERCENTAGE" CurrentFilterFunction="EqualTo">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="GL_ACCOUNT" FilterControlAltText="Filter GL_ACCOUNT column"
                                                            HeaderText="GL Account" UniqueName="GL_ACCOUNT" FilterControlWidth="60px" AutoPostBackOnFilter="true"
                                                            CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                            DataFormatString="{0:MM-dd-yyyy}" HeaderText="Eff Date" UniqueName="EFFECTIVE_DATE"
                                                            FilterControlWidth="60px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                                            DataFormatString="{0:MM-dd-yyyy}" HeaderText="Term Date" UniqueName="TERMINATION_DATE"
                                                            FilterControlWidth="60px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="TRY_ID" UniqueName="TRY_ID">
                                                            <HeaderStyle VerticalAlign="Top" Width="0px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                                            <ClientItemTemplate>
                                                          #= TRY_ID #
                                                            </ClientItemTemplate>
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <telerik:RadListBox ID="rlbTreaties" runat="server" Style="display: none;">
                                            </telerik:RadListBox>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvFeeTypes" runat="server" Width="100%">
                                <table>
                                    <tr>
                                        <td style="vertical-align: top;">
                                            <telerik:RadGrid ID="rgFeetypes" runat="server" Width="225px" AutoGenerateColumns="false"
                                                AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgPlans_OnGridCreated" OnRowSelected="rgFeeTypes_OnRowSelected"
                                                        OnCommand="rgFeetypes_OnCommand" />
                                                    <Selecting AllowRowSelect="true" />
                                                </ClientSettings>
                                                <MasterTableView ClientDataKeyNames="fee_typ_id,fee_code,TransCount" TableLayout="Fixed" CommandItemDisplay="Top"
                                                    AutoGenerateColumns="false">
                                                    <NoRecordsTemplate>
                                                        <left>
                                                        No records to display.
                                                     </left>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td>
                                                                    <asp:Label ID="lblFeeTypes" Text="Fee Types" runat="server" SkinID="NoBold"></asp:Label>
                                                                </td>
                                                                <td style="width: 20px" align="right">
                                                                    <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                                        OnClientClick="return imgRefreshFeetype_OnClientClick(this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridTemplateColumn DataField="fee_code" FilterControlAltText="Filter fee_code column"
                                                            HeaderText="Fee Type" SortExpression="fee_code" UniqueName="fee_code" AutoPostBackOnFilter="true"
                                                            FilterControlWidth="220px" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblfeecode" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                                #= fee_code #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="150px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="fee_typ_id" FilterControlAltText="Filter fee_typ_id column"
                                                            HeaderText="" UniqueName="fee_typ_id">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbfeetypid" runat="server" Width="0px">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                                #= fee_typ_id #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td style="vertical-align: top;">
                                            <telerik:RadGrid ID="rgFeeAllocation" runat="server" Width="750px" AutoGenerateColumns="false"
                                                AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowMultiColumnSorting="true"
                                                AllowFilteringByColumn="true" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                OnKeyDown="return rgFeeAllocation_onKeyDown(this,event);">
                                                <ValidationSettings ValidationGroup="vgFeeAlloc" CommandsToValidate="InitInsert,Update"
                                                    EnableValidation="true" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgPlans_OnGridCreated" OnCommand="rgFeeAllocation_OnCommand"
                                                        OnBatchEditCellValueChanged="rgFeeAllocation_OnBatchEditCellValueChanged" OnRowDataBound="rgFeeAllocation_OnRowDataBound"
                                                        OnBatchEditOpening="rgFeeAllocation_OnBatchEditOpening" OnBatchEditOpened="rgFeeAllocation_OnBatchEditOpened" 
                                                        OnRowSelected="rgFeeAllocation_OnRowSelected" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                    InsertItemDisplay="Top" EditMode="Batch" Width="100%" ClientDataKeyNames="PTY_NUM,gl_account,percentage,description,int_acc_id,pty_id,fnd_all_id">
                                                    <BatchEditingSettings EditType="Row"  />
                                                    <NoRecordsTemplate>
                                                        <left>
                                                        No records to display.
                                                     </left>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table width="100%" runat="server">
                                                            <tr>
                                                                <td style="white-space: nowrap; width: 10px">
                                                                    <asp:ImageButton ID="inkAddRec" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add Fee Allocation" OnClientClick="return lnkAddRecFeeAll_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap; width: 90px">
                                                                    <asp:LinkButton ID="lnkAddRec" runat="server" Text="Add Fee Allocation" CommandName="InitInsert"
                                                                        SkinID="NoBold" OnClientClick="return lnkAddRecFeeAll_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 10px; white-space: nowrap;">
                                                                    <asp:ImageButton ID="ibSaveChanges" runat="server" CausesValidation="true" ImageUrl="~\Picture\Save.gif"
                                                                        ToolTip="Save changes" OnClientClick="return ibFeeAllSaveChanges_OnClientClick(this)" />
                                                                </td>
                                                                <td style="white-space: nowrap; width: 75px;">
                                                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibFeeAllSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 10px; white-space: nowrap;">
                                                                    <asp:ImageButton ID="ibFeeAllCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                        ToolTip="Cancel changes" OnClientClick="return ibFeeAllCancelChanges_OnClientClick(this);" />
                                                                </td>
                                                                <td align="left" style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lbFeeAllCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibFeeAllCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="width: 70px; white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkClearFilterFeeAll" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        Visible="true" OnClientClick="return lnkClearFilterFeeAll_OnClientClick(this)">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="width: 63px; white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkShowFilterFeeAll" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        Visible="true" OnClientClick="return lnkShowFilterFeeAll_OnClientClick(this)">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 25px">
                                                                    <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                                        ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefreshFeeAll" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshFeeAll_OnClientClick(this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridTemplateColumn DataField="PTY_NUM" FilterControlAltText="Filter PTY_NUM column"
                                                            AutoPostBackOnFilter="true" HeaderText="Party Num" UniqueName="PTY_NUM" FilterControlWidth="110px"
                                                            SortExpression="PTY_NUM">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbParties" runat="server" EmptyMessage="Select" ChangeTextOnKeyBoardNavigation="true"
                                                                    EnableVirtualScrolling="true" Height="300px" Width="120px" MarkFirstMatch="true"
                                                                    DataValueField="pty_id" OnClientKeyPressing="OnClientKeyPressing" AppendDataBoundItems="true"
                                                                    EnableLoadOnDemand="true" OnClientItemsRequesting="rcbParties_OnClientItemsRequesting"
                                                                    OnClientItemsRequested="rcbParties_OnClientItemsRequested" DropDownWidth="580px"
                                                                    OnClientDropDownClosed="rcbParties_OnClientDropDownClosed" Filter="StartsWith"
                                                                    OnKeyDown="return rcbParties_OnKeyDown(this,event);">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 110px">
                                                                                    <asp:Label ID="lblPartyNum" runat="server" Text="Party Num"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 240px">
                                                                                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 180px">
                                                                                    <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 0px; display: none" valign="top">
                                                                                    <asp:Label ID="lblptyid" runat="server" Text="">
                                                                                    </asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ClientItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td align="left" style="width: 110px; vertical-align:top">
                                                                            #= Text #
                                                                            </td>
                                                                            <td align="left" style="width: 240px; vertical-align:top" >
                                                                            #= Attributes.name #     
                                                                            </td>
                                                                            <td align="left" style="vertical-align:top">
                                                                            #= Attributes.firstName #     
                                                                            </td>
                                                                            <td align="center" style="width: 0px; display:none" valign="top" >
                                                                            #= Attributes.pty_id #     
                                                                            </td>                                                                                              
                                                                        </tr>
                                                                    </table>
                                                                    </ClientItemTemplate>
                                                                    <WebServiceSettings Path="../wsAccount.asmx" Method="GetParties">
                                                                    </WebServiceSettings>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblParties" runat="server" Text="*" ForeColor="Red"> </asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvParties" runat="server" ControlToValidate="rcbParties"
                                                                    Display="Dynamic" ForeColor="Red" ValidationGroup="vgFeeAlloc"><br/>Please select Party</asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= pty_num #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="pty_id" FilterControlAltText="Filter pty_id column"
                                                            HeaderText="" UniqueName="pty_id">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbptyid" runat="server" Width="0px" Enabled="false">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                                #= pty_id #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="gl_account" FilterControlAltText="Filter gl_account column"
                                                            AutoPostBackOnFilter="true" HeaderText="Gl Account" UniqueName="gl_account" FilterControlWidth="80px"
                                                            SortExpression="gl_account">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbGlAcc" runat="server" EmptyMessage="Select" ChangeTextOnKeyBoardNavigation="true"
                                                                    Height="300px" Width="90px" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                                    AppendDataBoundItems="true" EnableLoadOnDemand="true" DataValueField="int_acc_id"
                                                                    OnClientItemsRequesting="rcbGlAcc_OnClientItemsRequesting" OnClientDropDownClosed="rcbGlAcc_OnClientDropDownClosed"
                                                                    OnClientItemsRequested="rcbGlAcc_OnClientItemsRequested" DropDownWidth="150px"
                                                                    Filter="StartsWith" OnKeyDown="return rcbGlAcc_OnKeyDown(this,event);">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 140px">
                                                                                    <asp:Label ID="lblGLAcc" runat="server" Text="Gl Account"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 0px; display: none" valign="top">
                                                                                    <asp:Label ID="lblintaccid" runat="server" Text="">
                                                                                    </asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ClientItemTemplate>
                                                                                       <table>
                                                                                           <tr>
                                                                                             <td align="left" style="width: 140px; vertical-align:top">
                                                                                               #= Text #
                                                                                               </td> 
                                                                                               <td align="center" style="width: 0px; display:none" valign="top" >
                                                                                                    #= Attributes.int_acc_id #     
                                                                                               </td>                                                                                                                                                                                    
                                                                                            </tr>
                                                                                        </table>
                                                                    </ClientItemTemplate>
                                                                    <WebServiceSettings Path="../wsAccount.asmx" Method="GetGlAccounts">
                                                                    </WebServiceSettings>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblGlAcc" runat="server" Text="*" ForeColor="Red"> </asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvGlAcc" runat="server" ControlToValidate="rcbGlAcc"
                                                                    Display="Dynamic" ForeColor="Red" ValidationGroup="vgFeeAlloc"><br/>Please select<br/>GL Account</asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= gl_account #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="int_acc_id" FilterControlAltText="Filter int_acc_id column"
                                                            HeaderText="" UniqueName="int_acc_id">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbintaccid" runat="server" Width="0px" Enabled="false">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                               #= int_acc_id #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="percentage" FilterControlAltText="Filter percentage column"
                                                            HeaderText="Percentage" SortExpression="percentage" UniqueName="percentage" AutoPostBackOnFilter="true"
                                                            FilterControlWidth="60px" CurrentFilterFunction="EqualTo">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbPercentage" runat="server" Width="70px" Type="Percent"
                                                                    OnKeyDown="return rntbPercentage_OnKeyDown(this,event);" Style="text-align: right">
                                                                    <NumberFormat DecimalDigits="3" />
                                                                    <ClientEvents OnBlur="rntbPercentage_OnBlur" />
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblPercentage" runat="server" Text="*" ForeColor="Red"> </asp:Label>                                                                
                                                            <asp:RequiredFieldValidator ID="rfvPercentage" runat="server" ControlToValidate="rntbPercentage"
                                                                ValidationGroup="vgFeeAlloc" ValidateEmptyText="true" ErrorMessage="<br/>Please Enter<br/>Percentage"
                                                                ForeColor="Red" Display="Dynamic">
                                                            </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPercentage" runat="server" SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="Right" Width="70px" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="description" FilterControlAltText="Filter description column"
                                                            HeaderText="Description" SortExpression="description" UniqueName="description"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="220px" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lbldescription" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                                #= description #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="220px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="fnd_all_id" HeaderText="fnd_all_id" UniqueName="fnd_all_id"
                                                            FilterControlAltText="Filter fnd_all_id column" FilterControlWidth="305px" AutoPostBackOnFilter="true"
                                                            SortExpression="fnd_all_id" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbfndallid" runat="server" SkinID="NoBold" Width="0px" Enabled="false">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= fnd_all_id #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DelCmdClmn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <telerik:RadListBox ID="rlbFeeAllClient" runat="server" Style="display: none;">
                                            </telerik:RadListBox>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                        </telerik:RadMultiPage>
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwSourcePlan" runat="server" Title="Plans" Width="680px" Height="400px"
                Behaviors="Move,close" Opacity="100" VisibleStatusbar="false">
                <ContentTemplate>
                    <table id="tblSourcePlan" runat="server" width="100%">
                        <tr>
                            <td style="padding-left: 25px; width: 50px;">
                                <asp:Label ID="lblPlnNum" runat="server" Text="Plan Num:"></asp:Label>
                            </td>
                            <td style="width: 180px;">
                                <telerik:RadTextBox ID="rtbPlnNum" runat="server" TabIndex="101" Style="text-transform: uppercase"
                                    AutoPostBack="false">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 70px;">
                                <asp:Label ID="lblEffDate" runat="server" Text="Eff Date:"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpPlnEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                    Width="100px" AutoPostBack="false">
                                    <DateInput ID="diPlnEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="102">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                        </tr>
                        <tr>
                            <td style="padding-left: 25px; width: 50px;">
                                <asp:Label ID="lblDesc" runat="server" Text="Desc:"></asp:Label>
                            </td>
                            <td style="width: 200px;">
                                <telerik:RadTextBox ID="rtbDesc" runat="server" TabIndex="103" Style="text-transform: uppercase"
                                    AutoPostBack="false">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 70px;">
                                <asp:Label ID="lblTermDate" runat="server" Text="Term Date:"></asp:Label>
                            </td>
                            <td style="width: 200px;">
                                <telerik:RadDatePicker ID="rdpTermDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                    Width="100px" AutoPostBack="false">
                                    <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="104">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4" align="center">
                                <telerik:RadButton ID="rbSourcePlanFind" runat="server" Text=" Find " AutoPostBack="false"
                                    OnClientClicked="rbSourcePlanFind_OnClientClicked" TabIndex="105">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4" align="center">
                                <telerik:RadGrid ID="rgSourcePlans" runat="server" CellSpacing="0" GridLines="None"
                                    AllowSorting="true" Width="650px">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnRowSelected="rgSourcePlans_OnRowSelected" OnCommand="rgSourcePlans_OnCommand"
                                            OnGridCreated="rgPlans_OnGridCreated" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="false" DataKeyNames="PLN_ID" ClientDataKeyNames="PLN_ID"
                                        AllowMultiColumnSorting="true">
                                        <NoRecordsTemplate>
                                            <left>
                                           No records to display.
                                         </left>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn FilterControlAltText="Filter column column" UniqueName="column">
                                                <HeaderStyle Width="50px" />
                                                <ItemStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn HeaderText="Plan Num" DataField="Pln_Num">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Effective_Date" HeaderText="Eff Date" UniqueName="EFFECTIVE_DATE">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Termination_date" DataType="System.DateTime"
                                                HeaderText="Term Date" UniqueName="TERMINATION_DATE">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Description" HeaderText="Description" UniqueName="DESCRIPTION">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="220px" />
                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="220px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </div>
    </form>
</body>
</html>
