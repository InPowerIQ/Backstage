<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupBilling.aspx.vb" Inherits="Bill_SetupBilling" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucCopyBillingRate.ascx" TagName="CopyBillingRate" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .rpRootGroup
        {
            border: none !important;
        }
        
        .rpTemplate
        {
            background-color: #BFBFBF !important;
        }
        
        .SmallCheckbox input
        {
            width: 18px;
            height: 10px;
        }
    </style>
</head>
<body>
    <form id="frmSetupBilling" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmSetupBilling" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpSetupBill" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramSetupBill" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblSetupBilling">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblSetupBilling" LoadingPanelID="ralpSetupBill" />
                        <telerik:AjaxUpdatedControl ControlID="rtHotKey" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbSetupBilling" runat="server">
            <script type="text/javascript" language="javascript">
                var CurrentAjaxControl = "", alertFlag = "YES";
                var IsInsert = false;
                var populateAllRec = "N";
                var IsEdit = "N";
                var browserWinHeight;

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


                function imgHotKeys_OnMouseOver(sender, args) {
                    var grid = sender.id.split("_")[0];
                    var radToolTip = $find("<%=ucHotKeys.ClientID %>" + "_rtHotKey");
                    radToolTip.show();
                    $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                    if (grid == "rgPlanFeeTypes" || grid == "rgPlnFeeCaption") {
                        ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N' ,'N');
                    }
                    if (grid == "rgPlanRates") {
                        ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N', 'Y', 'Y', 'Y', 'Y', 'Y');
                    }
                    if (grid == "rgPlanRateSummation") {
                        ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'Y');
                    }
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        BindEmptyPlansGrid();
                    }
                    if ($telerik.findElement($find("<%= rgPlan.ClientID%>").get_element(), "lnkShowHideFilter").innerHTML = "Hide Filter")
                        $telerik.findElement($find("<%= rgPlan.ClientID%>").get_element(), "lnkShowHideFilter").click();
                }

                function rbFind_OnClientClicked(sender) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        return false;
                    }
                    ucSearchGroup("", "N");
                    return false;
                }

                function BatchEditChanges() {
                    GridHasChanges = ($find("<%=rgPlanRates.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgPlanRates.ClientID %>").get_masterTableView())) ||
                                  ($find("<%=rgPlanRateSummation.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgPlanRateSummation.ClientID %>").get_masterTableView())) ||
                                  ($find("<%=rgPlanFeeTypes.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgPlanFeeTypes.ClientID %>").get_masterTableView()))
                    if (GridHasChanges == true) {
                        alert("Please save or cancel the changes");
                        IsEdit = "Y";
                    }
                }

                function OnRowSelecting(sender, args) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        args.set_cancel(true);
                    }

                }

                function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                    document.getElementById("<%= hfGroupId.ClientID %>").value = GrpID;
                    $find("<%= rcbGroup.ClientID%>").set_text(GrpNum);
                    $find("<%= rtbGrpName.ClientID%>").set_value(grpname);
                    $find("<%= rcbGroup.ClientID%>").clearItems();
                    BindPlansGrid();
                    if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "RATES") {
                        if ($telerik.findElement($find("<%= rgRepLoc.ClientID%>").get_element(), "lnkRepShowHideFilter").innerHTML = "Hide Filter")
                            $telerik.findElement($find("<%= rgRepLoc.ClientID%>").get_element(), "lnkRepShowHideFilter").click();
                        BindRepLoc();
                    }
                }

                function rcbGroup_OnClientDropDownOpening(sender, args) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        args.set_cancel(true);
                    }
                }

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grpUniversity"] = "N";
                    args.get_context()["Corporate"] = "N";
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGrpName.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_value();
                        BindPlansGrid();
                        if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "RATES") {
                            if ($telerik.findElement($find("<%= rgRepLoc.ClientID%>").get_element(), "lnkRepShowHideFilter").innerHTML = "Hide Filter")
                                $telerik.findElement($find("<%= rgRepLoc.ClientID%>").get_element(), "lnkRepShowHideFilter").click();
                            BindRepLoc();
                        }
                    }
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpName.ClientID%>").set_value("");
                        document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                        BindPlansGrid();
                        if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "RATES") {
                            BindEmptyRepLoc();
                        }
                    }

                }

                function rbCopyPlan_OnClientClicking(sender, args) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        args.set_cancel(true);
                    }

                }

                function rbCopyPlan_OnClientClicked(sender, args) {
                    document.getElementById("<%= ucCopyBillingRate.ClientID %>" + "_hfSourceGrpId").value = "";
                    document.getElementById("<%= ucCopyBillingRate.ClientID %>" + "_hfDestGrpId").value = "";
                    $find("<%= ucCopyBillingRate.ClientID %>" + "_rcbSourceGroup").clearItems();
                    $find("<%= ucCopyBillingRate.ClientID %>" + "_rcbSourceGroup").set_value("");
                    $find("<%= ucCopyBillingRate.ClientID %>" + "_rcbSourceGroup").set_text("");
                    $find("<%= ucCopyBillingRate.ClientID %>" + "_rtbName").set_value("");
                    $find("<%= ucCopyBillingRate.ClientID %>" + "_rdpRateAsOn").set_selectedDate(null);

                    $find("<%= ucCopyBillingRate.ClientID %>" + "_rcbDestDetail").clearItems();
                    $find("<%= ucCopyBillingRate.ClientID %>" + "_rcbDestDetail").set_value("");
                    $find("<%= ucCopyBillingRate.ClientID %>" + "_rcbDestDetail").set_text("");
                    $find("<%= ucCopyBillingRate.ClientID %>" + "_rtbGrpDesc").set_value("");
                    $find("<%= ucCopyBillingRate.ClientID %>" + "_rtbDestPlanNum").set_value("");
                    $find("<%= ucCopyBillingRate.ClientID %>" + "_rtbDestPlanDesc").set_value("");
                    $find("<%= ucCopyBillingRate.ClientID %>" + "_rdpEffective").set_selectedDate(null);
                    $find("<%= ucCopyBillingRate.ClientID %>" + "_rdpTermDate").set_selectedDate(null);

                    var masterTableView = $find("<%= ucCopyBillingRate.ClientID %>" + "_rgCopyRates").get_masterTableView();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    $find("<%= rwCpyBill.ClientID %>").show();
                    return false;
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

                function ResizeWindow() {
                    browserWinHeight;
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
                }

                function rgPlan_OnGridCreated(sender, args) {
                    ResizeWindow();
                    var otherCtrlHt = 180;
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 0.3;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 0 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgPlan_OnCommand(sender, args) {
                    args.set_cancel(true);
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        return false;
                    }

                    if (args.get_commandName() == "Page" || args.get_commandName() == "PageSize" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        if (document.getElementById("<%= hfGroupId.ClientID%>").value == "") {
                            alert("Please select Group");
                        }
                        else {
                            BindPlansGrid();
                        }
                    }
                }

                function BindEmptyPlansGrid() {
                    var rgPlan = $find("<%= rgPlan.ClientID %>").get_masterTableView();
                    rgPlan.set_virtualItemCount(0);
                    rgPlan.set_dataSource(new Array());
                    rgPlan.dataBind();
                    rgPlan_OnGridCreated($find("<%= rgPlan.ClientID %>"), '');
                    if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "FEETYPE") {
                        BindPlanFeeTypes();
                    }
                    else if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "RATES") {
                        BindRteFeeGrid();
                    }
                    else if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "COVERAGE") {
                        BindPlnCvg();
                    }
                    else if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "PLANFEECAPTIONS") {
                        BindPlanFeeCaption();
                    }
                    else if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "COVERAGEFEECAPTIONS") {
                        BindPlanCvgCaption();
                    }
                }

                function BindPlansGrid() {
                    var masterTableView = $find("<%= rgPlan.ClientID%>").get_masterTableView();
                    CurrentAjaxControl = "tblSetupBilling";
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value != "") {
                        $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                        PageMethods.GetPlans(document.getElementById("<%= hfGroupId.ClientID %>").value, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetPlansSuccess, GetPlansFailure);
                    }
                    else {
                        BindEmptyPlansGrid();
                    }
                    return false;
                }

                function GetPlansSuccess(PlanList) {
                    var rgPlan = $find("<%= rgPlan.ClientID%>").get_masterTableView();
                    if (PlanList.length > 0) {
                        if (PlanList[0].ErrMsg == "SUCCESS") {
                            rgPlan.set_virtualItemCount(PlanList[0].rows_count);
                            rgPlan.set_dataSource(PlanList);
                            rgPlan.dataBind();
                            rgPlan_OnGridCreated($find("<%= rgPlan.ClientID %>"), '');
                            rgPlan.selectItem(rgPlan.get_dataItems()[0].get_element());
                        }
                        else {
                            $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                            CurrentAjaxControl = "";
                            alert(PlanList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPlansGrid();
                        $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "";
                    }
                    BindPlanBillInfo();
                }

                function GetPlansFailure(result) {
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                    alert(result.get_message());
                }

                function lnkShowHideFilter_OnClientClick(sender) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        return false;
                    }
                    if (sender.innerHTML == "Show Filter") {
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select Group");
                            return false;
                        }
                        else {
                            $find('<%= rgPlan.ClientID%>').get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgPlan.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                        }
                    }
                    else {
                        $find('<%= rgPlan.ClientID%>').get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPlan.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                        ClearPlanFilter();
                    }
                    return false;
                }

                function lnkClearFilter_OnClientClick(sender) {
                    ClearPlanFilter();
                    return false;
                }

                function imgPlnRefresh_OnClientClick(sender) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        return false;
                    }
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                    }
                    else {
                        BindPlansGrid();
                    }
                    return false;
                }

                function ClearPlanFilter() {
                    var rgPlan = $find("<%= rgPlan.ClientID%>");
                    var filterRow = $telerik.$(rgPlan.get_element()).find(".rgFilterRow");
                    var PlnTypCode = $telerik.findElement(filterRow[0], "pln_typ_code");
                    var PlnNum = $telerik.findElement(filterRow[0], "pln_num");
                    var PlnFndTypCode = $telerik.findElement(filterRow[0], "pln_fnd_typ_code");
                    var Description = $telerik.findElement(filterRow[0], "description");
                    var EffDate = $telerik.findElement(filterRow[0], "effective_date");
                    var TermDate = $telerik.findElement(filterRow[0], "termination_date");

                    rgPlan.get_masterTableView().get_filterExpressions().clear();

                    if (PlnTypCode.value != "" || PlnNum.value != "" || PlnFndTypCode.value != "" || Description.value != "" || EffDate.value != "" || TermDate.value != "") {
                        if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_selectedItems().length > 0)
                            BindPlansGrid();
                    }

                    PlnTypCode.value = "";
                    PlnNum.value = "";
                    PlnFndTypCode.value = "";
                    Description.value = "";
                    EffDate.value = "";
                    TermDate.value = "";
                }

                function rcbCombo_OnClientKeyPressing(sender, args) {
                    if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                        sender.showDropDown();
                    }
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }


                function rgPlan_OnRowSelected(sender, args) {
                    if (CurrentAjaxControl == "") {
                        $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "tblSetupBilling";
                    }
                    BindPlanBillInfo();
                    if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "FEETYPE") {
                        if ($telerik.findElement($find("<%= rgPlanFeeTypes.ClientID%>").get_element(), "lnkFeeShowHideFilter").innerHTML = "Hide Filter")
                            $telerik.findElement($find("<%= rgPlanFeeTypes.ClientID%>").get_element(), "lnkFeeShowHideFilter").click();
                        BindPlanFeeTypes();
                    }
                    else if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "RATES") {
                        if ($telerik.findElement($find("<%= rgFeeTypes.ClientID%>").get_element(), "lnkRteFeeShowHideFilter").innerHTML = "Hide Filter")
                            $telerik.findElement($find("<%= rgFeeTypes.ClientID%>").get_element(), "lnkRteFeeShowHideFilter").click();
                        BindRteFeeGrid();
                    }
                    else if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "COVERAGE") {
                        if ($telerik.findElement($find("<%= rgPlanCvg.ClientID%>").get_element(), "lnkCvgShowHideFilter").innerHTML = "Hide Filter")
                            $telerik.findElement($find("<%= rgPlanCvg.ClientID%>").get_element(), "lnkCvgShowHideFilter").click();
                        if ($telerik.findElement($find("<%= rgPlanRateSummation.ClientID%>").get_element(), "lnkRateShowHideFilter").innerHTML = "Hide Filter")
                            $telerik.findElement($find("<%= rgPlanRateSummation.ClientID%>").get_element(), "lnkRateShowHideFilter").click();
                        BindPlnCvg();
                    }
                    else if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "PLANFEECAPTIONS") {
                        if ($telerik.findElement($find("<%= rgPlnFeeCaption.ClientID%>").get_element(), "lnkPlnCapShowHideFilter").innerHTML = "Hide Filter")
                            $telerik.findElement($find("<%= rgPlnFeeCaption.ClientID%>").get_element(), "lnkPlnCapShowHideFilter").click();
                        BindPlanFeeCaption();
                    }
                    else if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "COVERAGEFEECAPTIONS") {
                        if ($telerik.findElement($find("<%= rgPlnCvgCaptions.ClientID%>").get_element(), "lnkCvgCapShowHideFilter").innerHTML = "Hide Filter")
                            $telerik.findElement($find("<%= rgPlnCvgCaptions.ClientID%>").get_element(), "lnkCvgCapShowHideFilter").click();
                        BindPlanCvgCaption();
                    }
                }

                function rtsSetupBill_OnClientTabSelecting(sender, args) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        args.set_cancel(true);
                    }
                }

                function rtsSetupBill_OnClientTabSelected(sender, args) {
                    if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "BILLINGINFO") {
                        $find("rpbPlan").get_items().getItem(0).expand();
                        BindPlanBillInfo();
                    }
                    else if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "FEETYPE") {
                        if ($telerik.findElement($find("<%= rgPlanFeeTypes.ClientID%>").get_element(), "lnkFeeShowHideFilter").innerHTML = "Hide Filter")
                            $telerik.findElement($find("<%= rgPlanFeeTypes.ClientID%>").get_element(), "lnkFeeShowHideFilter").click();
                        $find("rpbPlan").get_items().getItem(0).expand();
                        BindPlanFeeTypes();
                    }
                    else if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "RATES") {
                        if ($telerik.findElement($find("<%= rgRepLoc.ClientID%>").get_element(), "lnkRepShowHideFilter").innerHTML = "Hide Filter")
                            $telerik.findElement($find("<%= rgRepLoc.ClientID%>").get_element(), "lnkRepShowHideFilter").click();
                        if ($telerik.findElement($find("<%= rgFeeTypes.ClientID%>").get_element(), "lnkRteFeeShowHideFilter").innerHTML = "Hide Filter")
                            $telerik.findElement($find("<%= rgFeeTypes.ClientID%>").get_element(), "lnkRteFeeShowHideFilter").click();
                        if ($telerik.findElement($find("<%= rgPlanRates.ClientID%>").get_element(), "lnkPlanRateShowHideFilter").innerHTML = "Hide Filter")
                            $telerik.findElement($find("<%= rgPlanRates.ClientID%>").get_element(), "lnkPlanRateShowHideFilter").click();
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            BindEmptyRepLoc();
                        }
                        else {
                            BindRepLoc();
                        }                        
                        BindRteFeeGrid();
                        
                        
                    }
                    else if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "COVERAGE") {
                        if ($telerik.findElement($find("<%= rgPlanCvg.ClientID%>").get_element(), "lnkCvgShowHideFilter").innerHTML = "Hide Filter")
                            $telerik.findElement($find("<%= rgPlanCvg.ClientID%>").get_element(), "lnkCvgShowHideFilter").click();
                        if ($telerik.findElement($find("<%= rgPlanRateSummation.ClientID%>").get_element(), "lnkRateShowHideFilter").innerHTML = "Hide Filter")
                            $telerik.findElement($find("<%= rgPlanRateSummation.ClientID%>").get_element(), "lnkRateShowHideFilter").click();
                        $find("rpbPlan").get_items().getItem(0).expand();
                        BindPlnCvg();
                    }
                    else if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "PLANFEECAPTIONS") {
                        if ($telerik.findElement($find("<%= rgPlnFeeCaption.ClientID%>").get_element(), "lnkPlnCapShowHideFilter").innerHTML = "Hide Filter")
                            $telerik.findElement($find("<%= rgPlnFeeCaption.ClientID%>").get_element(), "lnkPlnCapShowHideFilter").click();
                        $find("rpbPlan").get_items().getItem(0).expand();
                        BindPlanFeeCaption();
                    }
                    else if ($find("<%= rtsSetupBill.ClientID%>").get_selectedTab().get_value() == "COVERAGEFEECAPTIONS") {
                        if ($telerik.findElement($find("<%= rgPlnCvgCaptions.ClientID%>").get_element(), "lnkCvgCapShowHideFilter").innerHTML = "Hide Filter")
                            $telerik.findElement($find("<%= rgPlnCvgCaptions.ClientID%>").get_element(), "lnkCvgCapShowHideFilter").click();
                        $find("rpbPlan").get_items().getItem(0).expand();
                        BindPlanCvgCaption();
                    }
                    return false;
                }

                function BindEmptyPlanBillInfo() {
                    document.getElementById("<%= hfPlnBillID.ClientID%>").value = "";
                    $find("<%= rntbDOBilling.ClientID%>").set_value("1");
                    $find("<%= rtbInvoiceDay.ClientID%>").set_value("15");
                    $find("<%= rcbAgeDetAt.ClientID%>").findItemByValue("P").select();
                    $find("<%= rdpOrigRenDate.ClientID%>").set_selectedDate(null);
                    document.getElementById("<%= cbProrate.ClientID%>").checked = false;
                    $find("<%= rcbBillCyle.ClientID%>").requestItems();
                    $find("<%= rcbPayTerm.ClientID%>").requestItems();
                }

                function BindPlanBillInfo() {
                    if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                        PageMethods.GetPlanBillingInfo($find("<%= rgPlan.clientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_id"), GetPlanBillingInfoSuccess, GetPlanBillingInfoFailure);
                    }
                    else {
                        BindEmptyPlanBillInfo();
                    }
                    return false;
                }

                function GetPlanBillingInfoSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[2] != undefined) {
                            document.getElementById("<%= hfPlnBillID.ClientID%>").value = result.split("|")[2];
                            $find("<%= rntbDOBilling.ClientID%>").set_value(result.split("|")[5]);
                            $find("<%= rtbInvoiceDay.ClientID%>").set_value(result.split("|")[6]);
                            $find("<%= rcbBillCyle.ClientID%>").set_text(result.split("|")[10]);
                            $find("<%= rcbBillCyle.ClientID%>").set_value(result.split("|")[4]);
                            $find("<%= rcbAgeDetAt.ClientID%>").set_value(result.split("|")[7]);
                            if (result.split("|")[7] == "P") {
                                $find("<%= rcbAgeDetAt.ClientID%>").set_text("Plan Renewal Date");
                            }
                            else if (result.split("|")[7] == "B") {
                                $find("<%= rcbAgeDetAt.ClientID%>").set_text("Billing Date");
                            }
                            else if (result.split("|")[7] == "Y") {
                                $find("<%= rcbAgeDetAt.ClientID%>").set_text("Age During Plan Year");
                            }
                            if (result.split("|")[8] == "") {
                                $find("<%= rdpOrigRenDate.ClientID%>").set_selectedDate(null);
                            }
                            else {
                                $find("<%= rdpOrigRenDate.ClientID%>").set_selectedDate(new Date(result.split("|")[8]));
                            }
                            $find("<%= rcbPayTerm.ClientID%>").set_text(result.split("|")[11]);
                            $find("<%= rcbPayTerm.ClientID%>").set_value(result.split("|")[3]);
                            if (result.split("|")[12] == "Y") {
                                document.getElementById("<%= cbProrate.ClientID%>").checked = true;
                            }
                            else {
                                document.getElementById("<%= cbProrate.ClientID%>").checked = false;
                            }
                        }
                        else {
                            BindEmptyPlanBillInfo();
                        }
                    }
                    else {
                        alert(result[0].ErrMsg);
                        BindEmptyPlanBillInfo();
                    }
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                }

                function GetPlanBillingInfoFailure(result) {
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                    alert(result.get_message());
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
                        if (sender.get_id() == "rcbBillCyle") {
                            sender.findItemByText("MONTHLY").select();
                        }
                        if (sender.get_id() == "rcbPayTerm") {
                            sender.findItemByText("NET-30").select();
                        }
                    }
                }

                function imgBtnSave_OnClientClick(sender) {
                    if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                        $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "tblSetupBilling";
                        var Pro_new_emp, age_det_date;
                        var DOB = $telerik.findControl(document, "rntbDOBilling").get_value();
                        var inv_day = $telerik.findControl(document, "rtbInvoiceDay").get_value();
                        if ($telerik.findControl(document, "rcbAgeDetAt").get_text() == "Plan Renewal Date")
                            age_det_date = "P";
                        else if ($telerik.findControl(document, "rcbAgeDetAt").get_text() == "Billing Date")
                            age_det_date = "B";
                        else if ($telerik.findControl(document, "rcbAgeDetAt").get_text() == "Age During Plan Year")
                            age_det_date = "Y";

                        if ($telerik.findElement(document, "cbProrate").checked == true) {
                            Pro_new_emp = "Y";
                        }
                        else {
                            Pro_new_emp = "N";
                        }
                        var pln_id = $find("<%= rgPlan.clientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_id");
                        var pay_trm_id = $telerik.findControl(document, "rcbPayTerm").get_value();
                        var bil_cyl_id = $telerik.findControl(document, "rcbBillCyle").get_value();
                        if ($telerik.findControl(document, "rdpOrigRenDate").get_selectedDate() == null)
                            var Orig_Eff_date = "";
                        else
                            Orig_Eff_date = new Date($telerik.findControl(document, "rdpOrigRenDate").get_selectedDate()).format("dd-MMM-yyyy");
                        if (document.getElementById("<%= hfPlnBillID.ClientID%>").value == "") {
                            PageMethods.ManagePlanBillingInfo("", DOB, inv_day, age_det_date, Pro_new_emp, pln_id, pay_trm_id, bil_cyl_id, Orig_Eff_date, "INSERT", ManagePlanBillingInfoSuccess, ManagePlanBillingInfoFailure);
                        }
                        else {
                            var pln_bil_id = document.getElementById("<%= hfPlnBillID.ClientID%>").value;
                            PageMethods.ManagePlanBillingInfo(pln_bil_id, DOB, inv_day, age_det_date, Pro_new_emp, pln_id, pay_trm_id, bil_cyl_id, Orig_Eff_date, "UPDATE", ManagePlanBillingInfoSuccess, ManagePlanBillingInfoFailure);
                        }
                    }
                    else {
                        alert("Please select Plan");
                    }
                    return false;
                }

                function ManagePlanBillingInfoSuccess(result) {
                    if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                        $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "";
                    }
                    else if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfPlnBillID.ClientID%>").value = result.split("|")[1];
                        BindPlanBillInfo();
                    }
                }

                function ManagePlanBillingInfoFailure(result) {
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                    alert(result.get_message());
                }

                function imgBtnCancel_OnClientClick(sender) {
                    if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                        $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "tblSetupBilling";
                        BindPlanBillInfo();
                    }
                    else {
                        alert("Please select Plan");
                    }
                    return false;
                }

                function rgPlanFeeTypes_OnGridCreated(sender, args) {
                    ResizeWindow();
                    var otherCtrlHt = 150;
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 0.32;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 0 + "px";
                        else
                            scrollArea.style.height = decideHeight + "px";
                    }
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgPlanFeeTypes_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var HasChanges = $find("<%= rgPlanFeeTypes.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanFeeTypes.ClientID %>").get_masterTableView());
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                       if (HasChanges == true ) {
                            alert("Please save or cancel the changes");
                            return false;
                       }
                        else if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Plan");
                        }
                        else {
                            BindPlanFeeTypes();
                        }
                    }
                }

                function rgPlanFeeTypes_OnRowDataBound(sender, args) {
                    var cbReceivable = args.get_item().findElement("cbReceivable");
                    var cbCollectDep = args.get_item().findElement("cbCollectDep");
                    var cbClaimReserve = args.get_item().findElement("cbClaimReserve");
                    var cbPayToCarrier = args.get_item().findElement("cbPayToCarrier");
                    var cbExcCobra = args.get_item().findElement("cbExcCobra");
                    var lblfeecode = args.get_item().findElement("lblfeecode");
                    var lblFeeTypeDesc = args.get_item().findElement("lblFeeTypeDesc");
                    var lblfeetypID = args.get_item().findElement("lblfeetypID");

                    if (args.get_dataItem()["fee_typ_id"] != null)
                        lblfeetypID.innerHTML = args.get_dataItem()["fee_typ_id"];
                    else
                        lblfeetypID.innerHTML = "";

                    if (args.get_dataItem()["fee_code"] != null)
                        lblfeecode.innerHTML = args.get_dataItem()["fee_code"];
                    else
                        lblfeecode.innerHTML = "";

                    if (args.get_dataItem()["description"] != null)
                        lblFeeTypeDesc.innerHTML = args.get_dataItem()["description"];
                    else
                        lblFeeTypeDesc.innerHTML = "";

                    if (cbReceivable != null) {
                        if (args.get_dataItem()["receivable_flag"] == "Y")
                            cbReceivable.checked = true;
                        else
                            cbReceivable.checked = false;
                    }

                    if (cbCollectDep != null) {
                        if (args.get_dataItem()["collect_clm_rsv_flag"] == "Y")
                            cbCollectDep.checked = true;
                        else
                            cbCollectDep.checked = false;
                    }

                    if (cbClaimReserve != null) {
                        if (args.get_dataItem()["claim_reserve_flag"] == "Y")
                            cbClaimReserve.checked = true;
                        else
                            cbClaimReserve.checked = false;
                    }

                    if (cbPayToCarrier != null) {
                        if (args.get_dataItem()["payable_to_carrier_flag"] == "Y")
                            cbPayToCarrier.checked = true;
                        else
                            cbPayToCarrier.checked = false;
                    }

                    if (cbExcCobra != null) {
                        if (args.get_dataItem()["exclude_cobra_participant_flag"] == "Y")
                            cbExcCobra.checked = true;
                        else
                            cbExcCobra.checked = false;
                    }
                    if (args.get_item().findElement("DeleteColumn") != null) {
                        args.get_item().findElement("DeleteColumn").setAttribute("fee_code", args.get_dataItem()["fee_code"]);
                        args.get_item().findElement("DeleteColumn").setAttribute("pln_fee_id", args.get_dataItem()["pln_fee_id"]);
                        args.get_item().findElement("DeleteColumn").setAttribute("fee_typ_id", args.get_dataItem()["fee_typ_id"]);
                        args.get_item().findElement("DeleteColumn").setAttribute("onclick", "javascript:return DeletePlanFeeType(this)");
                    }
                }

                function DeletePlanFeeType(sender, args) {
                    var pln_fee_id = sender.getAttribute("pln_fee_id");
                    document.getElementById("<%= hfplnfeeIdDEL.ClientID%>").value = pln_fee_id;
                    var fee_code = sender.getAttribute("fee_code");
                    var fee_typ_id = sender.getAttribute("fee_typ_id");
                    rgPlanFeeTypes = $find("<%= rgPlanFeeTypes.ClientID%>");
                    if (confirm("Are you sure you want to delete the Code - " + fee_code + "?")) {
                        if (rgPlanFeeTypes.get_batchEditingManager().hasChanges(rgPlanFeeTypes.get_masterTableView()) == false) {
                            PageMethods.DeleteFeeTypes($find("<%= rgPlan.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_id"), fee_typ_id, document.getElementById("<%= hfPlnBillID.ClientID%>").value, pln_fee_id, DeleteFeeTypesSuccess, DeleteFeeTypesFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }


                function DeleteFeeTypesSuccess(result) {
                    if (result.split("|")[0] == "ERROR") {
                        $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "";
                        alert(result.split("|")[1]);
                        BindPlanFeeTypes();
                    }
                    else if (result.split("|")[0] == "SUCCESS") {
                        PlanFeeTypeXML = "";
                        PlanFeeType_XMLForm(document.getElementById("<%= hfplnfeeIdDEL.ClientID%>").value, '', '', '', '', '', '', '', 'DELETE');
                        PageMethods.ManagePlanFeeTypeXML("<pft_recs>" + PlanFeeTypeXML + "</pft_recs>", ManagePlanFeeTypeXMLSuccess, ManagePlanFeeTypeXMLFailure);
                        BindPlanFeeTypes();
                    }
                }

                function DeleteFeeTypesFailure(result) {
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                    alert(result.get_message());
                }


                function rgPlanFeeTypes_OnBatchEditOpening(sender, args) {
                    if (args.get_row().id.split("__")[1] >= 0) {
                        IsInsert = false;
                    }
                    if (args.get_row().id.split("__")[1] >= 0) {
                        if (args.get_columnUniqueName() == "fee_code") {
                            args.set_cancel(true);
                        }
                    }
                }

                function rgPlanFeeTypes_OnBatchEditOpened(sender, args) {
                    if (args.get_row().id.split("__")[1] <= -1) {
                        IsInsert = true;
                    }
                    if (args.get_row().id.split("__")[1] < 0) {
                        if (args.get_columnUniqueName() == "receivable_flag") {
                            $telerik.findElement(args.get_cell(), "cbReceivable").checked = true;
                        }
                        if (args.get_columnUniqueName() == "collect_clm_rsv_flag") {
                            $telerik.findElement(args.get_cell(), "cbCollectDep").checked = false;
                        }
                        if (args.get_columnUniqueName() == "claim_reserve_flag") {
                            $telerik.findElement(args.get_cell(), "cbClaimReserve").checked = false;
                        }
                        if (args.get_columnUniqueName() == "payable_to_carrier_flag") {
                            $telerik.findElement(args.get_cell(), "cbPayToCarrier").checked = true;
                        }
                        if (args.get_columnUniqueName() == "exclude_cobra_participant_flag") {
                            $telerik.findElement(args.get_cell(), "cbExcCobra").checked = false;
                        }

                        if (args.get_columnUniqueName() == "collect_clm_rsv_flag" || args.get_columnUniqueName() == "receivable_flag" || args.get_columnUniqueName() == "claim_reserve_flag" || args.get_columnUniqueName() == "payable_to_carrier_flag" || args.get_columnUniqueName() == "exclude_cobra_participant_flag") {
                            if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                                var element = document.createElement("input");
                                element.setAttribute("type", "checkbox");
                                element.setAttribute("disabled", "true");
                                element.style.textAlign = "center";
                                args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                                args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                            }
                        }
                        if (args.get_columnUniqueName() == "fee_code") {
                            var rcbFeeTypes = $telerik.findControl(args.get_cell(), "rcbFeeTypes");
                            if (rcbFeeTypes != null) {
                                rcbFeeTypes.clearItems();
                            }
                        }
                    }

                    if (populateAllRec == "Y") {
                        var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                        var masterTableView = sender.get_masterTableView();
                        if (args.get_columnUniqueName() == "fee_code") {
                            var fee_code, fee_typ_id;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0) {
                                fee_code = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fee_code").children[0].innerText.trim(); //Update
                                fee_typ_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fee_typ_id").children[0].innerText.trim();
                            }
                            else {
                                fee_code = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fee_code").children[0].innerText.trim();  //Insert
                                fee_typ_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fee_typ_id").children[0].innerText.trim();
                            }
                            $telerik.findControl(args.get_cell(), "rcbFeeTypes").set_text(fee_code);
                            $telerik.findControl(args.get_cell(), "rcbFeeTypes").set_value(fee_typ_id);

                        }

                        if (args.get_columnUniqueName() == "fee_typ_id") {
                            var fee_typ_id;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                fee_typ_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fee_typ_id").children[0].innerText.trim();

                            else
                                fee_typ_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fee_typ_id").children[0].innerText.trim();
                            $telerik.findElement(args.get_cell(), "hfFeeTypID").value = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fee_typ_id").children[0].innerText.trim();
                        }

                        if (args.get_columnUniqueName() == "receivable_flag") {
                            if (selectedItemToCopy.getDataKeyValue("receivable_flag") == "Y") {
                                $telerik.findElement(args.get_cell(), "cbReceivable").checked = true;
                            }
                            else {
                                $telerik.findElement(args.get_cell(), "cbReceivable").checked = false;
                            }
                        }

                        if (args.get_columnUniqueName() == "collect_clm_rsv_flag") {
                            if (selectedItemToCopy.getDataKeyValue("collect_clm_rsv_flag") == "Y") {
                                $telerik.findElement(args.get_cell(), "cbCollectDep").checked = true;
                            }
                            else {
                                $telerik.findElement(args.get_cell(), "cbCollectDep").checked = false;
                            }
                        }

                        if (args.get_columnUniqueName() == "claim_reserve_flag") {
                            if (selectedItemToCopy.getDataKeyValue("claim_reserve_flag") == "Y") {
                                $telerik.findElement(args.get_cell(), "cbClaimReserve").checked = true;
                            }
                            else {
                                $telerik.findElement(args.get_cell(), "cbClaimReserve").checked = false;
                            }
                        }

                        if (args.get_columnUniqueName() == "payable_to_carrier_flag") {
                            if (selectedItemToCopy.getDataKeyValue("payable_to_carrier_flag") == "Y") {
                                $telerik.findElement(args.get_cell(), "cbPayToCarrier").checked = true;
                            }
                            else {
                                $telerik.findElement(args.get_cell(), "cbPayToCarrier").checked = false;
                            }
                        }

                        if (args.get_columnUniqueName() == "exclude_cobra_participant_flag") {
                            if (selectedItemToCopy.getDataKeyValue("exclude_cobra_participant_flag") == "Y") {
                                $telerik.findElement(args.get_cell(), "cbExcCobra").checked = true;
                            }
                            else {
                                $telerik.findElement(args.get_cell(), "cbExcCobra").checked = false;
                            }
                        }

                        if (args.get_columnUniqueName() == "description") {
                            var description;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                description = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "description").children[0].innerText; //Update
                            else
                                description = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "description").children[0].innerText;  //Insert
                            $telerik.findElement(args.get_cell(), "lblFeeTypeDesc").innerHTML = description.trim();
                        }
                    }

                    rgPlanFeeTypes_OnGridCreated($find("<%= rgPlanFeeTypes.ClientID %>"), '');
                }

                function rgPlanFeeTypes_OnBatchEditClosed(sender, args) {
                    rgPlanFeeTypes_OnGridCreated($find("<%= rgPlanFeeTypes.ClientID%>"), '');
                }

                function BindEmptyPlanFeeTypes() {
                    var rgPlanFeeTypes = $find("<%= rgPlanFeeTypes.ClientID %>").get_masterTableView();
                    rgPlanFeeTypes.set_virtualItemCount(0);
                    rgPlanFeeTypes.set_dataSource(new Array());
                    rgPlanFeeTypes.dataBind();
                    rgPlanFeeTypes_OnGridCreated($find("<%= rgPlanFeeTypes.ClientID %>"), '');
                }

                function BindPlanFeeTypes() {
                    if (CurrentAjaxControl == "") {
                        $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "tblSetupBilling";
                    }
                    var masterTableView = $find("<%= rgPlan.ClientID%>").get_masterTableView();
                    var rgPlanFeeTypes = $find("<%= rgPlanFeeTypes.ClientID%>").get_masterTableView();
                    var PlanFeeType_HasChanges = $find("<%=rgPlanFeeTypes.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgPlanFeeTypes.ClientID %>").get_masterTableView());
                    if (masterTableView.get_dataItems().length > 0) {
                        if (PlanFeeType_HasChanges == true) {
                            ClearBatchEditingChanges($find("<%= rgPlanFeeTypes.ClientID%>"));
                            DeleteNegativeIndexItem($find("<%= rgPlanFeeTypes.ClientID%>"));
                        }
                        PageMethods.GetPlanFeeTypes(masterTableView.get_selectedItems()[0].getDataKeyValue("pln_id"), rgPlanFeeTypes.get_sortExpressions().toString(), rgPlanFeeTypes.get_filterExpressions().toList(), GetPlanFeeTypesSuccess, GetPlanFeeTypesFailure);
                    }
                    else {
                        BindEmptyPlanFeeTypes();
                        $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "";
                    }
                    return false;
                }

                function GetPlanFeeTypesSuccess(PlnFeeTypeList) {
                    var rgPlanFeeTypes = $find("<%= rgPlanFeeTypes.ClientID%>").get_masterTableView();
                    if (PlnFeeTypeList.length > 0) {
                        if (PlnFeeTypeList[0].ErrMsg == "SUCCESS") {
                            rgPlanFeeTypes.set_virtualItemCount(PlnFeeTypeList[0].rows_count);
                            rgPlanFeeTypes.set_dataSource(PlnFeeTypeList);
                            rgPlanFeeTypes.dataBind();
                            rgPlanFeeTypes_OnGridCreated($find("<%= rgPlanFeeTypes.ClientID %>"), '');
                            rgPlanFeeTypes.selectItem(rgPlanFeeTypes.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(PlnFeeTypeList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPlanFeeTypes();
                    }
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                }

                function GetPlanFeeTypesFailure(result) {
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                    alert(result.get_message());
                }

                function imgRefresh_OnClientClick(sender) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        return false;
                    }
                    BindPlanFeeTypes();
                    return false;
                }

                function lnkFeeClearFilter_OnClientClick(sender) {
                    ClearPlanFeeFilter();
                    return false;
                }

                function lnkFeeShowHideFilter_OnClientClick(sender) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        return false;
                    }

                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Plan");
                            return false;
                        }
                        else {
                            $find('<%= rgPlanFeeTypes.ClientID%>').get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgPlanFeeTypes.ClientID%>").get_element(), "lnkFeeClearFilter").style.display = "";
                        }
                    }
                    else {
                        $find('<%= rgPlanFeeTypes.ClientID%>').get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPlanFeeTypes.ClientID%>").get_element(), "lnkFeeClearFilter").style.display = "none";
                        ClearPlanFeeFilter();
                    }
                    return false;
                }

                function ClearPlanFeeFilter() {
                    var grid = $find("<%= rgPlanFeeTypes.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var fee_code = $telerik.findElement(filterRow[0], "fee_code");
                    var description = $telerik.findElement(filterRow[0], "description");
                    var rcbReceFlag = $telerik.findControl(filterRow[0], "rcbReceFlag");
                    var rcbCollDepFlag = $telerik.findControl(filterRow[0], "rcbCollDepFlag");
                    var rcbClmResFlag = $telerik.findControl(filterRow[0], "rcbClmResFlag");
                    var rcbPayCarFlag = $telerik.findControl(filterRow[0], "rcbPayCarFlag");
                    var rcbExcCobraFlag = $telerik.findControl(filterRow[0], "rcbExcCobraFlag");

                    grid.get_masterTableView().get_filterExpressions().clear();

                    if (fee_code.value != "" || description.value != "" || rcbReceFlag.get_value() != "All" || rcbCollDepFlag.get_value() != "All" || rcbClmResFlag.get_value() != "All" || rcbPayCarFlag.get_value() != "All" || rcbExcCobraFlag.get_value() != "All") {
                        if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_selectedItems().length > 0)
                            BindPlanFeeTypes();
                    }

                    fee_code.value = "";
                    description.value = "";
                    if (rcbReceFlag.get_value() != "All")
                        rcbReceFlag.findItemByText("All").select();
                    if (rcbCollDepFlag.get_value() != "All")
                        rcbCollDepFlag.findItemByText("All").select();
                    if (rcbClmResFlag.get_value() != "All")
                        rcbClmResFlag.findItemByText("All").select();
                    if (rcbPayCarFlag.get_value() != "All")
                        rcbPayCarFlag.findItemByText("All").select();
                    if (rcbExcCobraFlag.get_value() != "All")
                        rcbExcCobraFlag.findItemByText("All").select();
                }

                function rcbFeeTypes_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbFeeTypes_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById(sender.get_id().replace("fee_code_rcbFeeTypes", "description_lblFeeTypeDesc")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("description");
                        document.getElementById(sender.get_id().replace("fee_code_rcbFeeTypes", "fee_typ_id_hfFeeTypID")).value = sender.get_value();

                    }
                    else {
                        document.getElementById(sender.get_id().replace("fee_code_rcbFeeTypes", "description_lblFeeTypeDesc")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("fee_code_rcbFeeTypes", "fee_typ_id_hfFeeTypID")).value = "";
                    }
                }

                // --------- F3 Option - Begin --------------//
                function rcbFeeTypes_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanFeeTypes")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanFeeTypes.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanFeeTypes.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanFeeTypes.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) {
                                sender.control.get_items().clear();
                                sender.control.showDropDown();
                                sender.control.set_text($find("rgPlanFeeTypes").get_masterTableView().get_selectedItems()[0].getDataKeyValue("fee_code"));
                                $find(sender.id.replace("fee_code_rcbFeeTypes", "fee_code_rcbFeeTypes")).set_text($find("rgPlanFeeTypes").get_masterTableView().get_selectedItems()[0].getDataKeyValue("fee_code"));
                                $find(sender.id.replace("fee_code_Insert_rcbFeeTypes", "fee_code_Insert_rcbFeeTypes")).set_value($find("rgPlanFeeTypes").get_masterTableView().get_selectedItems()[0].getDataKeyValue("fee_typ_id"));
                                $find(sender.id.replace("fee_code_Insert_rcbFeeTypes", "fee_typ_id_Insert_hfFeeTypID")).set_value($find("rgPlanFeeTypes").get_masterTableView().get_selectedItems()[0].getDataKeyValue("fee_typ_id"));
                                document.getElementById(sender.id.replace("fee_code_rcbFeeTypes", "description_lblFeeTypeDesc")).innerHTML = $find("rgPlanFeeTypes").get_masterTableView().get_selectedItems()[0].getDataKeyValue("description");
                                sender.control.showDropDown();
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanFeeTypes").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = $find("rgPlanFeeTypes").get_masterTableView().get_selectedItems()[0]._itemIndexHierarchical;
                                var fee_code = $find("rgPlanFeeTypes").get_masterTableView().get_dataItems()[rowIndex].findElement("lblfeecode");
                                var fee_typ_id = $find("rgPlanFeeTypes").get_masterTableView().get_dataItems()[rowIndex].findElement("lblfeetypID");
                                var description = $find("rgPlanFeeTypes").get_masterTableView().get_dataItems()[rowIndex].findElement("lblFeeTypeDesc");
                                sender.control.get_items().clear(); ;
                                sender.control.hideDropDown();
                                $find(sender.id.replace("fee_code_Insert_rcbFeeTypes", "fee_typ_id_Insert_hfFeeTypID")).set_value(fee_typ_id.innerHTML.trim());
                                $find(sender.id.replace("rcbFeeTypes", "rcbFeeTypes")).set_text(fee_code.innerText.trim());

                                document.getElementById(sender.id.replace("fee_code_rcbFeeTypes", "description_lblFeeTypeDesc")).innerHTML = description.innerHTML.trim();

                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }
                // --------- F3 Option - End --------------//

                function cvFeeType_ClientValidationFunction(sender, args) {
                    var rcbFeeTypes = $find(sender.id.replace("cvFeeType", "rcbFeeTypes"));
                    if (rcbFeeTypes.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function NewFeeType_OnClientClick(sender) {
                    if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                        var rgPlanFeeTypes = $find("<%= rgPlanFeeTypes.ClientID%>");
                        if ($telerik.findElement(rgPlanFeeTypes.get_element(), "lnkFeeShowHideFilter").innerHTML.trim() == "Hide Filter") {
                            alert("Please hide filter");
                            return false;
                        }
                        else {
                            rgPlanFeeTypes.get_batchEditingManager().addNewRecord(rgPlanFeeTypes.get_masterTableView());
                            document.getElementById("<%= hfPlnFeeID.ClientID%>").value = "";
                            IsInsert = true;
                        }
                    }
                    else {
                        alert("Please select Plan");
                    }
                    return false;
                }

                function FormPlanFeeTypeXML() {
                    var result;
                    PlanFeeTypeXML = "";
                    // Insert Items
                    var masterTableView = $find("<%= rgPlanFeeTypes.ClientID %>").get_masterTableView();
                    var pln_id = $find("<%= rgPlan.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_id");
                    var rgPlanRateSummation = $find("<%= rgPlanFeeTypes.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var receivable_flag, collect_clm_rsv_flag, claim_reserve_flag, payable_to_carrier_flag, exclude_cobra_participant_flag, fee_typ_id;
                            fee_typ_id = rgPlanRateSummation.get_batchEditingManager().getCellValue(dataItem.get_cell("fee_typ_id"));
                            receivable_flag = rgPlanRateSummation.get_batchEditingManager().getCellValue(dataItem.get_cell("receivable_flag"));
                            collect_clm_rsv_flag = rgPlanRateSummation.get_batchEditingManager().getCellValue(dataItem.get_cell("collect_clm_rsv_flag"));
                            claim_reserve_flag = rgPlanRateSummation.get_batchEditingManager().getCellValue(dataItem.get_cell("claim_reserve_flag"));
                            payable_to_carrier_flag = rgPlanRateSummation.get_batchEditingManager().getCellValue(dataItem.get_cell("payable_to_carrier_flag"));
                            exclude_cobra_participant_flag = rgPlanRateSummation.get_batchEditingManager().getCellValue(dataItem.get_cell("exclude_cobra_participant_flag"));
                            if (receivable_flag == true)
                                receivable_flag = "Y";
                            else
                                receivable_flag = "N";

                            if (collect_clm_rsv_flag == true)
                                collect_clm_rsv_flag = "Y";
                            else
                                collect_clm_rsv_flag = "N";

                            if (claim_reserve_flag == true)
                                claim_reserve_flag = "Y";
                            else
                                claim_reserve_flag = "N";

                            if (payable_to_carrier_flag == true)
                                payable_to_carrier_flag = "Y";
                            else
                                payable_to_carrier_flag = "N";

                            if (exclude_cobra_participant_flag == true)
                                exclude_cobra_participant_flag = "Y";
                            else
                                exclude_cobra_participant_flag = "N";

                            PlanFeeType_XMLForm("", fee_typ_id, receivable_flag, collect_clm_rsv_flag, claim_reserve_flag, payable_to_carrier_flag, exclude_cobra_participant_flag, pln_id, "INSERT");
                        }
                        else
                            break;
                    }
                    // Update Items
                    var rlbPlanFeeTypes = $find("<%= rlbPlanFeeTypes .ClientID %>");
                    var listBoxItemCnt = rlbPlanFeeTypes.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                        var item = rlbPlanFeeTypes.getItem(listItemIndex);
                        PlanFeeType_XMLForm(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[3], item.get_text().split("|")[4], item.get_text().split("|")[5], pln_id, "UPDATE");
                    }

                }

                function PlanFeeType_XMLForm(pln_fee_id, fee_typ_id, receivable_flag, coll_clm_rev_flag, clm_revs_flag, pay_to_car_flag, exclude_cobra_participant_flag, pln_id, Mode) {
                    PlanFeeTypeXML = PlanFeeTypeXML + "<pft_rec><pln_fee_id>" + pln_fee_id + "</pln_fee_id>";
                    PlanFeeTypeXML = PlanFeeTypeXML + "<fee_typ_id>" + fee_typ_id + "</fee_typ_id>";
                    PlanFeeTypeXML = PlanFeeTypeXML + "<pln_id>" + pln_id + "</pln_id>";
                    PlanFeeTypeXML = PlanFeeTypeXML + "<recv_flag>" + receivable_flag + "</recv_flag>";
                    PlanFeeTypeXML = PlanFeeTypeXML + "<coll_clm_rev_flag>" + coll_clm_rev_flag + "</coll_clm_rev_flag>";
                    PlanFeeTypeXML = PlanFeeTypeXML + "<clm_revs_flag>" + clm_revs_flag + "</clm_revs_flag>";
                    PlanFeeTypeXML = PlanFeeTypeXML + "<pay_to_car_flag>" + pay_to_car_flag + "</pay_to_car_flag>";
                    PlanFeeTypeXML = PlanFeeTypeXML + "<exclude_cobra_participant_flag>" + exclude_cobra_participant_flag + "</exclude_cobra_participant_flag>";
                    PlanFeeTypeXML = PlanFeeTypeXML + "<mode>" + Mode + "</mode></pft_rec>";
                }

                function ibFeeTypeSaveChanges_OnClientClick(sender) {
                    $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                    var rgPlanFeeTypes = $find("<%=rgPlanFeeTypes.ClientID %>");
                    var masterTableView = $find("<%=rgPlanFeeTypes.ClientID %>").get_masterTableView();
                    var result;
                    var GridHasChanges = rgPlanFeeTypes.get_batchEditingManager().hasChanges(masterTableView);
                    if (GridHasChanges == true) {
                        result = FormPlanFeeTypeXML();
                        if (result == false) {
                            return false;
                        }
                        PageMethods.ManagePlanFeeTypeXML("<pft_recs>" + PlanFeeTypeXML + "</pft_recs>", ManagePlanFeeTypeXMLSuccess, ManagePlanFeeTypeXMLFailure);
                    }
                    else {
                        alert("No changes to save");
                        $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    }
                    return false;
                }

                function ManagePlanFeeTypeXMLSuccess(result) {
                    PlanFeeTypeXML = "";
                    if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    else {
                        var rlbPlanFeeTypes = $find("<%=rlbPlanFeeTypes.ClientID %>").get_items();
                        rlbPlanFeeTypes.clear();
                        BindPlanFeeTypes();
                    }
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                }

                function ManagePlanFeeTypeXMLFailure(result) {
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    alert(result.get_message());
                }


                //F6 annd F4 Option 
                function rgPlanFeeTypes_onkeydown(sender, eve) {
                    if (document.getElementById("<%= hfBillView.ClientID%>").value != "View") {
                        //F6 Option 
                        if (eve.keyCode == '<%=Resources.ShortCutKeys.AddNewRecord %>') {
                            eve.preventDefault();
                            $find("<%=rgPlanFeeTypes.ClientID %>").get_batchEditingManager().addNewRecord($find("<%=rgPlanFeeTypes.ClientID %>").get_masterTableView());
                            eve.preventDefault();
                        }
                        // F4 Option 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                            if ($find("<%=rgPlanFeeTypes.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                                alert("No record to copy");
                                return false;
                            }
                            populateAllRec = "Y";
                            var rgPlanFeeTypes = $find("<%= rgPlanFeeTypes.ClientID %>");
                            $find("<%=rgPlanFeeTypes.ClientID %>").get_batchEditingManager().addNewRecord($find("<%=rgPlanFeeTypes.ClientID %>").get_masterTableView());
                            populateAllRec = "N";
                        }
                    }
                    // return false;
                }

                function rgPlanFeeTypes_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "fee_code" || args.get_columnUniqueName() == "description" || args.get_columnUniqueName() == "receivable_flag" || args.get_columnUniqueName() == "collect_clm_rsv_flag" || args.get_columnUniqueName() == "claim_reserve_flag" || args.get_columnUniqueName() == "payable_to_carrier_flag" || args.get_columnUniqueName() == "exclude_cobra_participant_flag") {
                            var dataItem = args.get_row().control;
                            var pln_fee_id = dataItem.getDataKeyValue("pln_fee_id");
                            var old_fee_typ_id = dataItem.getDataKeyValue("fee_typ_id");
                            var old_fee_code = dataItem.getDataKeyValue("fee_code");
                            var old_description = dataItem.getDataKeyValue("description");
                            var old_receivable_flag = dataItem.getDataKeyValue("receivable_flag");
                            var old_collect_clm_rsv_flag = dataItem.getDataKeyValue("collect_clm_rsv_flag");
                            var old_claim_reserve_flag = dataItem.getDataKeyValue("claim_reserve_flag");
                            var old_payable_to_carrier_flag = dataItem.getDataKeyValue("payable_to_carrier_flag");
                            var old_exclude_cobra_participant_flag = dataItem.getDataKeyValue("exclude_cobra_participant_flag");
                            var receivable_flag, collect_clm_rsv_flag, claim_reserve_flag, payable_to_carrier_flag, exclude_cobra_participant_flag;
                            //fee_code 
                            if (args.get_columnUniqueName() == "fee_code") {
                                var fee_code = args.get_editorValue();
                                var description = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "description"));
                                var fee_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_typ_id"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "receivable_flag")) == true) {
                                    receivable_flag = "Y";
                                }
                                else {
                                    receivable_flag = "N";
                                }

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "collect_clm_rsv_flag")) == true) {
                                    collect_clm_rsv_flag = "Y";
                                }
                                else {
                                    collect_clm_rsv_flag = "N";
                                }

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "claim_reserve_flag")) == true) {
                                    claim_reserve_flag = "Y";
                                }
                                else {
                                    claim_reserve_flag = "N";
                                }
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "payable_to_carrier_flag")) == true) {
                                    payable_to_carrier_flag = "Y";
                                }
                                else {
                                    payable_to_carrier_flag = "N";
                                }

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "exclude_cobra_participant_flag")) == true) {
                                    exclude_cobra_participant_flag = "Y"
                                }
                                else {
                                    exclude_cobra_participant_flag = "N";
                                }
                            }

                            //description
                            else if (args.get_columnUniqueName() == "description") {
                                var description = args.get_editorValue();
                                var fee_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_typ_id"));
                                var fee_code = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_code"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "receivable_flag")) == true) {
                                    receivable_flag = "Y";
                                }
                                else {
                                    receivable_flag = "N";
                                }

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "collect_clm_rsv_flag")) == true) {
                                    collect_clm_rsv_flag = "Y";
                                }
                                else {
                                    collect_clm_rsv_flag = "N";
                                }

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "claim_reserve_flag")) == true) {
                                    claim_reserve_flag = "Y";
                                }
                                else {
                                    claim_reserve_flag = "N";
                                }
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "payable_to_carrier_flag")) == true) {
                                    payable_to_carrier_flag = "Y";
                                }
                                else {
                                    payable_to_carrier_flag = "N";
                                }

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "exclude_cobra_participant_flag")) == true) {
                                    exclude_cobra_participant_flag = "Y"
                                }
                                else {
                                    exclude_cobra_participant_flag = "N";
                                }
                            }

                            //receivable_flag
                            else if (args.get_columnUniqueName() == "receivable_flag") {
                                var receivable_flag;
                                if (args.get_editorValue() == true)
                                    receivable_flag = "Y";
                                else
                                    receivable_flag = "N";
                                var fee_code = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_code"));
                                var fee_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_typ_id"));
                                var description = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "description"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "collect_clm_rsv_flag")) == true) {
                                    collect_clm_rsv_flag = "Y";
                                }
                                else {
                                    collect_clm_rsv_flag = "N";
                                }

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "claim_reserve_flag")) == true) {
                                    claim_reserve_flag = "Y";
                                }
                                else {
                                    claim_reserve_flag = "N";
                                }
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "payable_to_carrier_flag")) == true) {
                                    payable_to_carrier_flag = "Y";
                                }
                                else {
                                    payable_to_carrier_flag = "N";
                                }

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "exclude_cobra_participant_flag")) == true) {
                                    exclude_cobra_participant_flag = "Y"
                                }
                                else {
                                    exclude_cobra_participant_flag = "N";
                                }
                            }
                            //collect_clm_rsv_flag
                            else if (args.get_columnUniqueName() == "collect_clm_rsv_flag") {
                                var collect_clm_rsv_flag;
                                if (args.get_editorValue() == true)
                                    collect_clm_rsv_flag = "Y";
                                else
                                    collect_clm_rsv_flag = "N";
                                var fee_code = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_code"));
                                var fee_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_typ_id"));
                                var description = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "description"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "receivable_flag")) == true) {
                                    receivable_flag = "Y";
                                }
                                else {
                                    receivable_flag = "N";
                                }

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "claim_reserve_flag")) == true) {
                                    claim_reserve_flag = "Y";
                                }
                                else {
                                    claim_reserve_flag = "N";
                                }
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "payable_to_carrier_flag")) == true) {
                                    payable_to_carrier_flag = "Y";
                                }
                                else {
                                    payable_to_carrier_flag = "N";
                                }

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "exclude_cobra_participant_flag")) == true) {
                                    exclude_cobra_participant_flag = "Y"
                                }
                                else {
                                    exclude_cobra_participant_flag = "N";
                                }
                            }

                            //claim_reserve_flag
                            else if (args.get_columnUniqueName() == "claim_reserve_flag") {
                                var claim_reserve_flag;
                                if (args.get_editorValue() == true)
                                    claim_reserve_flag = "Y";
                                else
                                    claim_reserve_flag = "N";
                                var fee_code = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_code"));
                                var fee_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_typ_id"));
                                var description = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "description"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "receivable_flag")) == true) {
                                    receivable_flag = "Y";
                                }
                                else {
                                    receivable_flag = "N";
                                }

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "collect_clm_rsv_flag")) == true) {
                                    collect_clm_rsv_flag = "Y";
                                }
                                else {
                                    collect_clm_rsv_flag = "N";
                                }
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "payable_to_carrier_flag")) == true) {
                                    payable_to_carrier_flag = "Y";
                                }
                                else {
                                    payable_to_carrier_flag = "N";
                                }

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "exclude_cobra_participant_flag")) == true) {
                                    exclude_cobra_participant_flag = "Y"
                                }
                                else {
                                    exclude_cobra_participant_flag = "N";
                                }
                            }

                            // payable_to_carrier_flag
                            else if (args.get_columnUniqueName() == "payable_to_carrier_flag") {
                                var payable_to_carrier_flag;
                                if (args.get_editorValue() == true)
                                    payable_to_carrier_flag = "Y";
                                else
                                    payable_to_carrier_flag = "N";
                                var fee_code = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_code"));
                                var fee_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_typ_id"));
                                var description = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "description"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "receivable_flag")) == true) {
                                    receivable_flag = "Y";
                                }
                                else {
                                    receivable_flag = "N";
                                }

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "collect_clm_rsv_flag")) == true) {
                                    collect_clm_rsv_flag = "Y";
                                }
                                else {
                                    collect_clm_rsv_flag = "N";
                                }
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "claim_reserve_flag")) == true) {
                                    claim_reserve_flag = "Y";
                                }
                                else {
                                    claim_reserve_flag = "N";
                                }

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "exclude_cobra_participant_flag")) == true) {
                                    exclude_cobra_participant_flag = "Y"
                                }
                                else {
                                    exclude_cobra_participant_flag = "N";
                                }
                            }

                            //exclude_cobra_participant_flag
                            else if (args.get_columnUniqueName() == "exclude_cobra_participant_flag") {
                                var exclude_cobra_participant_flag;
                                if (args.get_editorValue() == true)
                                    exclude_cobra_participant_flag = "Y";
                                else
                                    exclude_cobra_participant_flag = "N";
                                var fee_code = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_code"));
                                var fee_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_typ_id"));
                                var description = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "description"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "receivable_flag")) == true) {
                                    receivable_flag = "Y";
                                }
                                else {
                                    receivable_flag = "N";
                                }

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "collect_clm_rsv_flag")) == true) {
                                    collect_clm_rsv_flag = "Y";
                                }
                                else {
                                    collect_clm_rsv_flag = "N";
                                }
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "claim_reserve_flag")) == true) {
                                    claim_reserve_flag = "Y";
                                }
                                else {
                                    claim_reserve_flag = "N";
                                }

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "payable_to_carrier_flag")) == true) {
                                    payable_to_carrier_flag = "Y"
                                }
                                else {
                                    payable_to_carrier_flag = "N";
                                }
                            }


                            var rlbPlanFeeTypes = $find("<%=rlbPlanFeeTypes.ClientID %>");
                            var matchItem = rlbPlanFeeTypes.findItemByValue(pln_fee_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(fee_typ_id + "|" + receivable_flag + "|" + collect_clm_rsv_flag + "|" + claim_reserve_flag + "|" + payable_to_carrier_flag + "|" + exclude_cobra_participant_flag);
                                item.set_value(pln_fee_id);
                                rlbPlanFeeTypes.trackChanges();
                                rlbPlanFeeTypes.get_items().add(item);
                                rlbPlanFeeTypes.commitChanges();

                            }
                            else {
                                if (fee_typ_id != old_fee_typ_id || receivable_flag != old_receivable_flag || collect_clm_rsv_flag != old_collect_clm_rsv_flag ||
                                    claim_reserve_flag != old_claim_reserve_flag || payable_to_carrier_flag != old_payable_to_carrier_flag ||
                                    exclude_cobra_participant_flag != old_exclude_cobra_participant_flag) {
                                    matchItem.set_text(fee_typ_id + "|" + receivable_flag + "|" + collect_clm_rsv_flag + "|" + claim_reserve_flag + "|" + payable_to_carrier_flag + "|" + exclude_cobra_participant_flag);
                                }
                                else {
                                    rlbPlanFeeTypes.trackChanges();
                                    rlbPlanFeeTypes.get_items().remove(matchItem);
                                    rlbPlanFeeTypes.commitChanges();
                                }
                            }
                        }
                    }
                }

                function ibFeeTypeCancelChanges_OnClientClick(sender) {
                    var rgPlanFeeTypes = $find("<%=rgPlanFeeTypes.ClientID %>");
                    var GridHasChanges = rgPlanFeeTypes.get_batchEditingManager().hasChanges(rgPlanFeeTypes.get_masterTableView());
                    if (GridHasChanges == true) {
                        if (confirm("There are unsaved changes.Are you sure you want to continue?") == false) {
                            IsInsert = false;
                            return false;
                        }
                        else {
                            BindPlanFeeTypes();
                            return false;
                        }
                    }
                    else {
                        DeleteNegativeIndexItem(rgPlanFeeTypes);
                        BindPlanFeeTypes();
                        return false;
                    }
                }


                function rgPlnFeeCaption_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgPlnFeeCaption.ClientID %>").GridDataDiv;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgPlnFeeCaption.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (100 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = "100px";
                        }
                    }
                }

                function rgPlnFeeCaption_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Plan");
                        }
                        else {
                            BindPlanFeeCaption();
                        }
                    }

                    if (args.get_commandName() == "Edit") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfPlnFeeCapID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fee_cap_id");
                        $telerik.findControl(document, "rcbFeeCaption").disable();
                        ValidatorEnable(document.getElementById("<%= rfvPlnFeeCap.ClientID %>"), false);
                        $telerik.findControl(document, "rcbFeeCaption").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fee_code"));
                        $telerik.findControl(document, "rcbFeeCaption").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fee_typ_id"));
                        $telerik.findControl(document, "rtbSummCap").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("summary_caption"));
                        $telerik.findControl(document, "rtbSummOrder").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("summary_order"));
                        $telerik.findControl(document, "rtbBreakCaption").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("breakup_caption"));
                        $telerik.findControl(document, "rtbBreakupOrder").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("breakup_order"));
                        $telerik.findControl(document, "rtbVolumeCaption").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("volume_caption"));
                        $telerik.findControl(document, "rtbVolumeOrder").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("volume_order"));
                        $find("<%= rwPlnFeeCap.ClientID%>").set_title("Edit Plan Fee Caption : " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fee_code"));
                        $find("<%= rwPlnFeeCap.ClientID%>").show();
                    }

                    if (args.get_commandName() == "Delete") {
                        if (confirm("Are you sure you want to delete the Plan Fee Caption - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fee_code") + "?")) {
                            if (CurrentAjaxControl == "") {
                                $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                                CurrentAjaxControl = "tblSetupBilling";
                            }
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                            document.getElementById("<%= hfPlnFeeCapID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fee_cap_id");
                            PageMethods.ManagePlanFeeCaption(document.getElementById("<%= hfPlnFeeCapID.ClientID%>").value, "", "", "", "", "", "", "", "", "", "DELETE", ManagePlanFeeCaptionSuccess, ManagePlanFeeCaptionFailure);
                            return false;
                        }
                    }
                }

                function AddPlanFeeRecordButton_OnClientClick(sender) {
                    if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                        document.getElementById("<%= hfPlnFeeCapID.ClientID%>").value = "";
                        ValidatorEnable(document.getElementById("<%= rfvPlnFeeCap.ClientID %>"), true);
                        $telerik.findControl(document, "rcbFeeCaption").enable();
                        $telerik.findControl(document, "rcbFeeCaption").set_text("");
                        $telerik.findControl(document, "rcbFeeCaption").set_value("");
                        $telerik.findControl(document, "rcbFeeCaption").clearItems();
                        $telerik.findControl(document, "rtbSummCap").set_value("");
                        $telerik.findControl(document, "rtbSummOrder").set_value("0");
                        $telerik.findControl(document, "rtbBreakCaption").set_value("");
                        $telerik.findControl(document, "rtbBreakupOrder").set_value("0");
                        $telerik.findControl(document, "rtbVolumeCaption").set_value("");
                        $telerik.findControl(document, "rtbVolumeOrder").set_value("0");
                        $find("<%= rwPlnFeeCap.ClientID%>").set_title("Add Plan Fee Caption");
                        $find("<%= rwPlnFeeCap.ClientID%>").show();
                        $find("<%= rcbFeeCaption.ClientID %>").get_inputDomElement().focus();
                    }
                    else {
                        alert("Please select Plan");
                    }
                    return false;
                }

                function rbPlnFeeSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("ValidatePlanFeeCaption")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        var summary_caption = $telerik.findControl(document, "rtbSummCap").get_value();
                        var summary_order = $telerik.findControl(document, "rtbSummOrder").get_value();
                        var breakup_caption = $telerik.findControl(document, "rtbBreakCaption").get_value();
                        var breakup_order = $telerik.findControl(document, "rtbBreakupOrder").get_value();
                        var fee_typ_id = $telerik.findControl(document, "rcbFeeCaption").get_value();
                        var pln_id = $find("<%= rgPlan.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_id");
                        var volume_caption = $telerik.findControl(document, "rtbVolumeCaption").get_value();
                        var volume_order = $telerik.findControl(document, "rtbVolumeOrder").get_value();
                        if (document.getElementById("<%= hfPlnFeeCapID.ClientID%>").value == "") {
                            PageMethods.ManagePlanFeeCaption("", summary_caption, summary_order, breakup_caption, breakup_order, fee_typ_id, pln_id, "", volume_caption, volume_order, "INSERT", ManagePlanFeeCaptionSuccess, ManagePlanFeeCaptionFailure);
                        }
                        else {
                            PageMethods.ManagePlanFeeCaption(document.getElementById("<%= hfPlnFeeCapID.ClientID%>").value, summary_caption, summary_order, breakup_caption, breakup_order, fee_typ_id, pln_id, "", volume_caption, volume_order, "UPDATE", ManagePlanFeeCaptionSuccess, ManagePlanFeeCaptionFailure);
                        }
                    }
                    return false;
                }

                function ManagePlanFeeCaptionSuccess(result) {
                    if (result.split("|")[0] == "ERROR") {
                        $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "";
                        $find("<%= rwPlnFeeCap.ClientID%>").close();
                        alert(result.split("|")[1]);
                        BindPlanFeeCaption();
                    }
                    else if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfPlnFeeCapID.ClientID%>").value = result.split("|")[1];
                        $find("<%= rwPlnFeeCap.ClientID%>").close();
                        BindPlanFeeCaption();
                    }
                }

                function ManagePlanFeeCaptionFailure(result) {
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                    alert(result.get_message());
                }

                function rbPlnFeeCancel_OnClientClicked(sender, args) {
                    $find("<%= rwPlnFeeCap.ClientID%>").close();
                }

                function BindEmptyPlanFeeCaption() {
                    var rgPlnFeeCaption = $find("<%= rgPlnFeeCaption.ClientID %>").get_masterTableView();
                    rgPlnFeeCaption.set_virtualItemCount(0);
                    rgPlnFeeCaption.set_dataSource(new Array());
                    rgPlnFeeCaption.dataBind();
                    rgPlnFeeCaption_OnGridCreated($find("<%= rgPlnFeeCaption.ClientID %>"), '');
                }

                function BindPlanFeeCaption() {
                    if (CurrentAjaxControl == "") {
                        $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "tblSetupBilling";
                    }
                    var masterTableView = $find("<%= rgPlan.ClientID%>").get_masterTableView();
                    var rgPlnFeeCaption = $find("<%= rgPlnFeeCaption.ClientID%>").get_masterTableView();
                    if (masterTableView.get_dataItems().length > 0) {
                        PageMethods.GetPlanFeeCaptions(masterTableView.get_selectedItems()[0].getDataKeyValue("pln_id"), rgPlnFeeCaption.get_sortExpressions().toString(), rgPlnFeeCaption.get_filterExpressions().toList(), GetPlanFeeCaptionsSuccess, GetPlanFeeCaptionsFailure);
                    }
                    else {
                        BindEmptyPlanFeeCaption();
                        $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "";
                    }
                    return false;
                }

                function GetPlanFeeCaptionsSuccess(PlnFeeCapList) {
                    var rgPlnFeeCaption = $find("<%= rgPlnFeeCaption.ClientID%>").get_masterTableView();
                    if (PlnFeeCapList.length > 0) {
                        if (PlnFeeCapList[0].ErrMsg == "SUCCESS") {
                            rgPlnFeeCaption.set_virtualItemCount(PlnFeeCapList[0].rows_count);
                            rgPlnFeeCaption.set_dataSource(PlnFeeCapList);
                            rgPlnFeeCaption.dataBind();
                            rgPlnFeeCaption_OnGridCreated($find("<%= rgPlnFeeCaption.ClientID %>"), '');
                            rgPlnFeeCaption.selectItem(rgPlnFeeCaption.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(PlnFeeCapList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPlanFeeCaption();
                    }
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                }

                function GetPlanFeeCaptionsFailure(result) {
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                    alert(result.get_message());
                }

                function lnkPlnCapClearFilter_OnClientClick(sender) {
                    ClearPlnFeeCapFilter();
                    return false;
                }

                function imgPlnCapRefresh_OnClientClick(sender) {
                    BindPlanFeeCaption();
                    return false;
                }

                function lnkPlnCapShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Plan");
                            return false;
                        }
                        else {
                            $find('<%= rgPlnFeeCaption.ClientID%>').get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgPlnFeeCaption.ClientID%>").get_element(), "lnkPlnCapClearFilter").style.display = "";
                        }
                    }
                    else {
                        $find('<%= rgPlnFeeCaption.ClientID%>').get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPlnFeeCaption.ClientID%>").get_element(), "lnkPlnCapClearFilter").style.display = "none";
                        ClearPlnFeeCapFilter();
                    }
                    return false;
                }

                function ClearPlnFeeCapFilter() {
                    var grid = $find("<%= rgPlnFeeCaption.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var fee_code = $telerik.findElement(filterRow[0], "fee_code");
                    var summary_caption = $telerik.findElement(filterRow[0], "summary_caption");
                    var summary_order = $telerik.findElement(filterRow[0], "summary_order");
                    var breakup_caption = $telerik.findElement(filterRow[0], "breakup_caption");
                    var breakup_order = $telerik.findElement(filterRow[0], "breakup_order");
                    var volume_caption = $telerik.findElement(filterRow[0], "volume_caption");
                    var volume_order = $telerik.findElement(filterRow[0], "volume_order");

                    grid.get_masterTableView().get_filterExpressions().clear();

                    if (fee_code.value != "" || summary_caption.value != "" || summary_order.value != "" || breakup_caption.value != "" || breakup_order.value != "" || volume_caption.value != "" || volume_order.value != "") {
                        if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_selectedItems().length > 0)
                            BindPlanFeeCaption();
                    }
                    fee_code.value = "";
                    summary_caption.value = "";
                    summary_order.value = "";
                    breakup_caption.value = "";
                    breakup_order.value = "";
                    volume_caption.value = "";
                    volume_order.value = "";
                }

                function rgPlnCvgCaptions_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgPlnCvgCaptions.ClientID %>").GridDataDiv;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgPlnCvgCaptions.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (100 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = "100px";
                        }
                    }
                    if ($find("rgPlnCvgCaptions").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgPlnCvgCaptions").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgPlnCvgCaptions_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Plan");
                        }
                        else {
                            BindPlanCvgCaption();
                        }
                    }

                    if (args.get_commandName() == "Edit") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfPlnFeeCapID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fee_cap_id");
                        $telerik.findControl(document, "rcbCvgCaption").disable();
                        ValidatorEnable(document.getElementById("<%= rfvCvgType.ClientID %>"), false);
                        $telerik.findControl(document, "rcbCvgCaption").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("cvg_typ_code"));
                        $telerik.findControl(document, "rcbCvgCaption").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("cvg_typ_id"));
                        $telerik.findControl(document, "rcbCvgFeeCaption").disable();
                        ValidatorEnable(document.getElementById("<%= rfvCvgFeeType.ClientID %>"), false);
                        $telerik.findControl(document, "rcbCvgFeeCaption").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fee_code"));
                        $telerik.findControl(document, "rcbCvgFeeCaption").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fee_typ_id"));
                        $telerik.findControl(document, "rtbCvgSumCap").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("summary_caption"));
                        $telerik.findControl(document, "rtbCvgSumOrd").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("summary_order"));
                        $telerik.findControl(document, "rtbCvgBrkCap").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("breakup_caption"));
                        $telerik.findControl(document, "rtbCvgBrkOrd").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("breakup_order"));
                        $telerik.findControl(document, "rtbCvgVolCap").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("volume_caption"));
                        $telerik.findControl(document, "rtbCvgVolOrd").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("volume_order"));
                        $find("<%= rwCvgCap.ClientID%>").set_title("Edit Coverage Fee Caption : " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("cvg_typ_code"));
                        $find("<%= rwCvgCap.ClientID%>").show();
                    }

                    if (args.get_commandName() == "Delete") {
                        if (confirm("Are you sure you want to delete the Coverage Fee Caption - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("cvg_typ_code") + "?")) {
                            if (CurrentAjaxControl == "") {
                                $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                                CurrentAjaxControl = "tblSetupBilling";
                            }
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                            document.getElementById("<%= hfPlnFeeCapID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fee_cap_id");
                            PageMethods.ManagePlanFeeCaption(document.getElementById("<%= hfPlnFeeCapID.ClientID%>").value, "", "", "", "", "", "", "", "", "", "DELETE", ManagePlanCvgCaptionSuccess, ManagePlanFeeCaptionFailure);
                            return false;
                        }
                    }
                }

                function BindEmptyPlanCvgCaption() {
                    var rgPlnCvgCaptions = $find("<%= rgPlnCvgCaptions.ClientID %>").get_masterTableView();
                    rgPlnCvgCaptions.set_virtualItemCount(0);
                    rgPlnCvgCaptions.set_dataSource(new Array());
                    rgPlnCvgCaptions.dataBind();
                    rgPlnCvgCaptions_OnGridCreated($find("<%= rgPlnCvgCaptions.ClientID %>"), '');
                }

                function BindPlanCvgCaption() {
                    if (CurrentAjaxControl == "") {
                        $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "tblSetupBilling";
                    }
                    var masterTableView = $find("<%= rgPlan.ClientID%>").get_masterTableView();
                    var rgPlnCvgCaptions = $find("<%= rgPlnCvgCaptions.ClientID%>").get_masterTableView();
                    if (masterTableView.get_dataItems().length > 0) {
                        PageMethods.GetPlnCvgCaptions(masterTableView.get_selectedItems()[0].getDataKeyValue("pln_id"), rgPlnCvgCaptions.get_sortExpressions().toString(), rgPlnCvgCaptions.get_filterExpressions().toList(), GetPlnCvgCaptionsSuccess, GetPlnCvgCaptionsFailure);
                    }
                    else {

                        BindEmptyPlanCvgCaption();
                        $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "";
                    }
                    return false;
                }

                function GetPlnCvgCaptionsSuccess(PlnCvgCapList) {
                    var rgPlnCvgCaptions = $find("<%= rgPlnCvgCaptions.ClientID%>").get_masterTableView();
                    if (PlnCvgCapList.length > 0) {
                        if (PlnCvgCapList[0].ErrMsg == "SUCCESS") {
                            rgPlnCvgCaptions.set_virtualItemCount(PlnCvgCapList[0].rows_count);
                            rgPlnCvgCaptions.set_dataSource(PlnCvgCapList);
                            rgPlnCvgCaptions.dataBind();
                            rgPlnCvgCaptions_OnGridCreated($find("<%= rgPlnCvgCaptions.ClientID %>"), '');
                            rgPlnCvgCaptions.selectItem(rgPlnCvgCaptions.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(PlnCvgCapList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPlanCvgCaption();
                    }
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                }

                function GetPlnCvgCaptionsFailure(result) {
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                    alert(result.get_message());
                }

                function imgCvgCapRefresh_OnClientClick(sender) {
                    BindPlanCvgCaption();
                    return false;
                }

                function lnkCvgCapClearFilter_OnClientClick(sender) {
                    ClearCvgCapFilter();
                    return false;
                }

                function lnkCvgCapShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Plan");
                            return false;
                        }
                        else {
                            $find('<%= rgPlnCvgCaptions.ClientID%>').get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgPlnCvgCaptions.ClientID%>").get_element(), "lnkCvgCapClearFilter").style.display = "";
                        }
                    }
                    else {
                        $find('<%= rgPlnCvgCaptions.ClientID%>').get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPlnCvgCaptions.ClientID%>").get_element(), "lnkCvgCapClearFilter").style.display = "none";
                        ClearCvgCapFilter();
                    }
                    return false;
                }

                function ClearCvgCapFilter() {
                    var grid = $find("<%= rgPlnCvgCaptions.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var cvg_typ_code = $telerik.findElement(filterRow[0], "cvg_typ_code");
                    var fee_code = $telerik.findElement(filterRow[0], "fee_code");
                    var summary_caption = $telerik.findElement(filterRow[0], "summary_caption");
                    var summary_order = $telerik.findElement(filterRow[0], "summary_order");
                    var breakup_caption = $telerik.findElement(filterRow[0], "breakup_caption");
                    var breakup_order = $telerik.findElement(filterRow[0], "breakup_order");
                    var volume_caption = $telerik.findElement(filterRow[0], "volume_caption");
                    var volume_order = $telerik.findElement(filterRow[0], "volume_order");

                    grid.get_masterTableView().get_filterExpressions().clear();

                    if (cvg_typ_code.value != "" || fee_code.value != "" || summary_caption.value != "" || summary_order.value != "" || breakup_caption.value != "" || breakup_order.value != "" || volume_caption.value != "" || volume_order.value != "") {
                        if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_selectedItems().length > 0)
                            BindPlanCvgCaption();
                    }
                    cvg_typ_code.value = "";
                    fee_code.value = "";
                    summary_caption.value = "";
                    summary_order.value = "";
                    breakup_caption.value = "";
                    breakup_order.value = "";
                    volume_caption.value = "";
                    volume_order.value = "";
                }

                function BindEmptyPlanCvg() {
                    var rgPlanCvg = $find("<%= rgPlanCvg.ClientID %>").get_masterTableView();
                    rgPlanCvg.set_virtualItemCount(0);
                    rgPlanCvg.set_dataSource(new Array());
                    rgPlanCvg.dataBind();
                    rgPlanCvg_OnGridCreated($find("<%= rgPlanCvg.ClientID %>"), '');
                }

                function BindPlnCvg() {
                    if (CurrentAjaxControl == "") {
                        $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "tblSetupBilling";
                    }
                    var masterTableView = $find("<%= rgPlan.ClientID%>").get_masterTableView();
                    var rgPlanCvg = $find("<%= rgPlanCvg.ClientID%>").get_masterTableView();
                    if (masterTableView.get_dataItems().length > 0) {
                        PageMethods.GetPlanCoverageTypes(masterTableView.get_selectedItems()[0].getDataKeyValue("pln_id"), rgPlanCvg.get_sortExpressions().toString(), rgPlanCvg.get_filterExpressions().toList(), GetPlanCoverageTypesSuccess, GetPlanCoverageTypesFailure);
                    }
                    else {
                        BindEmptyPlanCvg();
                        BindEmptyPlnRateSum();
                        $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "";
                    }
                    return false;
                }

                function GetPlanCoverageTypesSuccess(PlnCvgList) {
                    var rgPlanCvg = $find("<%= rgPlanCvg.ClientID%>").get_masterTableView();
                    if (PlnCvgList.length > 0) {
                        if (PlnCvgList[0].ErrMsg == "SUCCESS") {
                            rgPlanCvg.set_virtualItemCount(PlnCvgList[0].rows_count);
                            rgPlanCvg.set_dataSource(PlnCvgList);
                            rgPlanCvg.dataBind();
                            rgPlanCvg_OnGridCreated($find("<%= rgPlanCvg.ClientID %>"), '');
                            rgPlanCvg.selectItem(rgPlanCvg.get_dataItems()[0].get_element());
                            BindPlnRateSum();
                        }
                        else {
                            alert(PlnCvgList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPlanCvg();
                        BindEmptyPlnRateSum();
                    }
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                }

                function GetPlanCoverageTypesFailure(result) {
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                    alert(result.get_message());
                }

                function rgPlanCvg_OnGridCreated(sender, args) {
                    ResizeWindow();
                    var otherCtrlHt = 200;
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 0.4;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 0 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgPlanCvg_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var HasChanges = $find("<%= rgPlanRateSummation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanRateSummation.ClientID %>").get_masterTableView());
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        if (HasChanges == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Plan");
                        }
                        else {
                            BindPlnCvg();
                        }
                    }
                }

                function rgPlanCvg_OnRowSelected(sender, args) {
                    if (CurrentAjaxControl == "") {
                        $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "tblSetupBilling";
                    }
                    BindPlnRateSum();
                }

                function imgCvgRefresh_OnClientClick(sender) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        return false;
                    }

                    BindPlnCvg();
                    return false;
                }

                function lnkCvgClearFilter_OnClientClick(sender) {
                    ClearCvgFilter();
                    return false;
                }

                function lnkCvgShowHideFilter_OnClientClick(sender) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        return false;
                    }

                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Plan");
                            return false;
                        }
                        else {
                            $find('<%= rgPlanCvg.ClientID%>').get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgPlanCvg.ClientID%>").get_element(), "lnkCvgClearFilter").style.display = "";
                        }
                    }
                    else {
                        $find('<%= rgPlanCvg.ClientID%>').get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPlanCvg.ClientID%>").get_element(), "lnkCvgClearFilter").style.display = "none";
                        ClearCvgFilter();
                    }
                    return false;
                }

                function ClearCvgFilter() {
                    var grid = $find("<%= rgPlanCvg.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var cvg_typ_code = $telerik.findElement(filterRow[0], "cvg_typ_code");
                    var description = $telerik.findElement(filterRow[0], "description");

                    grid.get_masterTableView().get_filterExpressions().clear();

                    if (cvg_typ_code.value != "" || description.value != "") {
                        if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_selectedItems().length > 0)
                            BindPlnCvg();
                   }
                    cvg_typ_code.value = "";
                    description.value = "";
                }

                function BindEmptyPlnRateSum() {
                    var rgPlanRateSummation = $find("<%= rgPlanRateSummation.ClientID %>").get_masterTableView();
                    rgPlanRateSummation.set_virtualItemCount(0);
                    rgPlanRateSummation.set_dataSource(new Array());
                    rgPlanRateSummation.dataBind();
                    rgPlanRateSummation_OnGridCreated($find("<%= rgPlanRateSummation.ClientID %>"), '');
                }

                function BindPlnRateSum() {
                    if (CurrentAjaxControl == "") {
                        $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "tblSetupBilling";
                    }
                    var masterTableView = $find("<%= rgPlanCvg.ClientID%>").get_masterTableView();
                    var rgPlanRateSumm = $find("<%= rgPlanRateSummation.ClientID%>");
                    var rgPlanRateSummation = $find("<%= rgPlanRateSummation.ClientID%>").get_masterTableView();
                    var PlanRateSummGrid_HasChanges = rgPlanRateSumm.get_batchEditingManager().hasChanges(rgPlanRateSumm.get_masterTableView());
                    if (masterTableView.get_dataItems().length > 0) {
                        if (PlanRateSummGrid_HasChanges == true) {
                            ClearBatchEditingChanges(rgPlanRateSumm);
                            DeleteNegativeIndexItem(rgPlanRateSumm);
                        }
                        PageMethods.GetPlanRateSummations(masterTableView.get_selectedItems()[0].getDataKeyValue("pln_cvg_id"), rgPlanRateSummation.get_sortExpressions().toString(), rgPlanRateSummation.get_filterExpressions().toList(), GetPlanRateSummationsSuccess, GetPlanRateSummationsFailure);

                    }
                    else {
                        $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "";
                        BindEmptyPlnRateSum();
                    }
                    return false;
                }

                function GetPlanRateSummationsSuccess(PlnSumList) {
                    var rgPlanRateSummation = $find("<%= rgPlanRateSummation.ClientID%>").get_masterTableView();
                    if (PlnSumList.length > 0) {
                        if (PlnSumList[0].ErrMsg == "SUCCESS") {
                            rgPlanRateSummation.set_virtualItemCount(PlnSumList[0].rows_count);
                            rgPlanRateSummation.set_dataSource(PlnSumList);
                            rgPlanRateSummation.dataBind();
                            rgPlanRateSummation_OnGridCreated($find("<%= rgPlanRateSummation.ClientID %>"), '');
                            rgPlanRateSummation.selectItem(rgPlanRateSummation.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(PlnSumList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPlnRateSum();
                    }
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                }

                function GetPlanRateSummationsFailure(result) {
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                    alert(result.get_message());
                }

                function rgPlanRateSummation_OnGridCreated(sender, args) {
                    ResizeWindow();
                    var otherCtrlHt = 200;
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 0.38;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 0 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgPlanRateSummation_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var HasChanges = $find("<%= rgPlanRateSummation.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanRateSummation.ClientID %>").get_masterTableView());
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        if (HasChanges == true || $find("rgPlanRateSummation").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgPlanCvg.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Coverages");
                        }
                        else {
                            BindPlnRateSum();
                        }
                    }
                }


                function rgPlanRateSummation_OnRowDataBound(sender, args) {
                    var lblPlnRteFeeTyp = args.get_item().findElement("lblPlnRteFeeTyp");
                    var lblfeetypID = args.get_item().findElement("lblfeetypID");
                    var lblPlnRteDesc = args.get_item().findElement("lblPlnRteDesc");


                    if (args.get_dataItem()["fee_code"] != null)
                        lblPlnRteFeeTyp.innerHTML = args.get_dataItem()["fee_code"];
                    else
                        lblPlnRteFeeTyp.innerHTML = "";

                    if (args.get_dataItem()["fee_typ_id"] != null)
                        lblfeetypID.innerHTML = args.get_dataItem()["fee_typ_id"];
                    else
                        lblfeetypID.innerHTML = "";

                    if (args.get_dataItem()["description"] != null)
                        lblPlnRteDesc.innerHTML = args.get_dataItem()["description"];
                    else
                        lblPlnRteDesc.innerHTML = "";

                    if (args.get_item().findElement("DeleteCommandColumn") != null) {
                        args.get_item().findElement("DeleteCommandColumn").setAttribute("rte_sum_id", args.get_dataItem()["rte_sum_id"]);
                        args.get_item().findElement("DeleteCommandColumn").setAttribute("fee_code", args.get_dataItem()["fee_code"]);
                        args.get_item().findElement("DeleteCommandColumn").setAttribute("onclick", "javascript:return DeletePlanRateSummation(this);");
                    }
                }

                function DeletePlanRateSummation(sender, args) {
                    var rte_sum_id = sender.getAttribute("rte_sum_id");
                    var fee_typ_id = sender.getAttribute("fee_code");
                    rgPlanRateSummation = $find("<%= rgPlanRateSummation.ClientID%>");
                    if (confirm("Are you sure you want to delete the Code - " + fee_typ_id + "?")) {
                        if (rgPlanRateSummation.get_batchEditingManager().hasChanges(rgPlanRateSummation.get_masterTableView()) == false) {
                            PlanRateSummationXML = "";
                            PlanRateSummation_XMLForm(rte_sum_id, '', '', 'DELETE');
                            PageMethods.ManagePlanRateSummationXML("<plan_rate_summ>" + PlanRateSummationXML + "</plan_rate_summ>", document.getElementById("<%=hfPlnCvgID.ClientID %>").value, ManagePlanRateSummationXMLSuccess, ManagePlanRateSummationXMLFailure);
                        }
                        else {
                            alert("Please save or cancel the Changes");
                        }
                    }
                    return false;
                }

                function rgPlanRateSummation_OnBatchEditOpened(sender, args) {
                    if (args.get_row().id.split("__")[1] <= -1) {
                        IsInsert = true;
                    }

                    if (args.get_columnUniqueName() == "fee_code") {
                        rgPlanRateSummation_OnGridCreated($find("<%= rgPlanRateSummation.ClientID %>"), '');
                        var rcbPlnRteFeeTyp = $telerik.findControl(args.get_cell(), "rcbPlnRteFeeTyp");
                        rcbPlnRteFeeTyp.get_items().clear();
                    }
                    if (populateAllRec == "Y") {
                        var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                        var masterTableView = sender.get_masterTableView();
                        if (args.get_columnUniqueName() == "fee_code") {
                            var fee_code, fee_typ_id;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0) {
                                fee_code = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fee_code").children[0].children[0].innerText.trim(); //Update
                                fee_typ_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fee_typ_id").children[0].children[0].innerText.trim();
                            }
                            else {
                                fee_code = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fee_code").children[0].innerText.trim();  //Insert
                                fee_typ_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fee_typ_id").children[0].innerText.trim();
                            }
                            $telerik.findControl(args.get_cell(), "rcbPlnRteFeeTyp").set_text(fee_code);
                            $telerik.findControl(args.get_cell(), "rcbPlnRteFeeTyp").set_value(fee_typ_id);
                        }
                        if (args.get_columnUniqueName() == "fee_typ_id") {
                            var fee_typ_id;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                fee_typ_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fee_typ_id").children[0].children[0].innerText.trim();
                            else
                                fee_typ_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fee_typ_id").children[0].innerText.trim();
                            $telerik.findControl(args.get_cell(), "rtbfeetypd").set_value(fee_typ_id);
                        }

                        if (args.get_columnUniqueName() == "description") {
                            var description;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                description = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "description").children[0].children[0].innerText.trim();
                            else
                                description = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "description").children[0].innerText.trim();
                            $telerik.findElement(args.get_cell(), "lblPlnRteDesc").innerHTML = description.trim();
                        }
                    }
                }

                function rgPlanRateSummation_OnBatchEditOpening(sender, args) {
                    if (args.get_row().id.split("__")[1] >= 0) {
                        IsInsert = false;
                    }
                }

                function rgPlanRateSummation_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "fee_typ_id") {
                            var dataItem = args.get_row().control;
                            var rte_sum_id = dataItem.getDataKeyValue("rte_sum_id");
                            var old_PlanRateSummCode = dataItem.getDataKeyValue("fee_typ_id");
                            if (args.get_columnUniqueName() == "fee_typ_id") {
                                var PlanRateSummCode = args.get_editorValue();
                            }
                            var rlbPlanRateSummation = $find("<%=rlbPlanRateSummation.ClientID %>");
                            var matchItem = rlbPlanRateSummation.findItemByValue(rte_sum_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(PlanRateSummCode);
                                item.set_value(rte_sum_id);
                                rlbPlanRateSummation.trackChanges();
                                rlbPlanRateSummation.get_items().add(item);
                                rlbPlanRateSummation.commitChanges();

                            }
                            else {
                                if (PlanRateSummCode != old_PlanRateSummCode) {
                                    matchItem.set_text(PlanRateSummCode);
                                }
                                else {
                                    rlbPlanRateSummation.trackChanges();
                                    rlbPlanRateSummation.get_items().remove(matchItem);
                                    rlbPlanRateSummation.commitChanges();
                                }
                            }
                        }
                    }
                }

                function rgPlanRateSummation_OnBatchEditClosed(sender, args) {
                    //  IsInsert = false;     // restrict using F6 and F4 at same time
                   if (args.get_columnUniqueName() == "fee_code") {
                        rgPlanRateSummation_OnGridCreated($find("<%= rgPlanRateSummation.ClientID%>"), '');
                  }
                }

                function LnkCollapse_OnClientClick(sender) {
                    $find("<%= rpbPlan.ClientID %>").get_items().getItem(0).collapse();
                    return false;
                }

                function ibRateSaveChanges_OnClientClick(sender) {
                     if (CurrentAjaxControl == "") {
                        $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "tblSetupBilling";
                    }
                    var result;
                    var l_count = 0;
                    var rgPlanRateSummation = $find("<%=rgPlanRateSummation.ClientID %>");
                    var rgPlanRateSummation_HasChanges = rgPlanRateSummation.get_batchEditingManager().hasChanges(rgPlanRateSummation.get_masterTableView());
                    if (rgPlanRateSummation_HasChanges == true) {
                        result = FormPlanRateSummationXML();
                        if (result == false) {
                            return false;
                        }
                        PageMethods.ManagePlanRateSummationXML("<plan_rate_summ>" + PlanRateSummationXML + "</plan_rate_summ>", document.getElementById("<%=hfPlnCvgID.ClientID %>").value, ManagePlanRateSummationXMLSuccess, ManagePlanRateSummationXMLFailure);
                    }

                    else {
                        $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "";
                        alert("No changes to save");
                    }
                    return false;

                }

                function ibRateCancelChanges_OnClientClick(sender) {
                    var rgPlanRateSummation = $find("<%=rgPlanRateSummation.ClientID %>");
                    var GridHasChanges = rgPlanRateSummation.get_batchEditingManager().hasChanges(rgPlanRateSummation.get_masterTableView());
                    if (GridHasChanges == true) {
                        if (confirm("There are unsaved changes.Are you sure you want to continue?") == false) {
                            IsInsert = false;
                            return false;
                        }
                        else {
                            BindPlnRateSum();
                            return false;
                        }
                    }
                    else {
                        DeleteNegativeIndexItem(rgPlanRateSummation);
                        BindPlnRateSum();
                        return false;
                    }

                }
                function FormPlanRateSummationXML() {
                    var result;
                    PlanRateSummationXML = "";
                    // Insert Items
                    var masterTableView = $find("<%= rgPlanRateSummation.ClientID %>").get_masterTableView();
                    document.getElementById("<%=hfPlnCvgID.ClientID %>").value = $find("<%= rgPlanCvg.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_cvg_id");
                    var rgPlanRateSummation = $find("<%= rgPlanRateSummation.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var fee_typ_id, fee_typ_id_cell;
                            fee_typ_id_cell = dataItem.get_cell("fee_typ_id");
                            fee_typ_id = rgPlanRateSummation.get_batchEditingManager().getCellValue(fee_typ_id_cell);
                            PlanRateSummation_XMLForm("", fee_typ_id, document.getElementById("<%=hfPlnCvgID.ClientID %>").value, "INSERT");
                        }
                        else
                            break;
                    }
                    // Update Items
                    var rlbPlanRateSummation = $find("<%= rlbPlanRateSummation .ClientID %>");
                    var listBoxItemCnt = rlbPlanRateSummation.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                        var item = rlbPlanRateSummation.getItem(listItemIndex);
                        PlanRateSummation_XMLForm(item.get_value(), item.get_text().split("|")[0], document.getElementById("<%=hfPlnCvgID.ClientID %>").value, "UPDATE");
                    }

                }



                function PlanRateSummation_XMLForm(rte_sum_id, fee_typ_id, pln_cvg_id, Mode) {
                    PlanRateSummationXML = PlanRateSummationXML + "<prs_rec><rte_sum_id>" + rte_sum_id + "</rte_sum_id>";
                    PlanRateSummationXML = PlanRateSummationXML + "<fee_typ_id>" + fee_typ_id + "</fee_typ_id>";
                    PlanRateSummationXML = PlanRateSummationXML + "<pln_cvg_id>" + pln_cvg_id + "</pln_cvg_id>";
                    PlanRateSummationXML = PlanRateSummationXML + "<p_mode>" + Mode + "</p_mode></prs_rec>";

                }

                function ManagePlanRateSummationXMLSuccess(result) {                    
                  $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                  CurrentAjaxControl = "";                    
                    PlanRateSummationXML = ""
                    if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    else {
                        BindPlnRateSum();
                    }
                }


                function ManagePlanRateSummationXMLFailure(result) {
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    alert(result.get_message());
                }

                function cvPlnFeeTypes_ClientValidationFunction(sender, args) {

                    var rtbfeetypd = $find(sender.id.replace("fee_code_cvPlnFeeTypes", "fee_typ_id_rtbfeetypd"));
                    if (rtbfeetypd.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rgPlanRateSummation_onkeydown(sender, eve) {
                    //F6 Option
                    if (document.getElementById("<%= hfBillView.ClientID%>").value != "View") {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.AddNewRecord %>') {
                            eve.preventDefault();
                            var rgPlanRateSummation = $find("<%= rgPlanRateSummation.ClientID %>");
                            $find(sender.control.get_id().replace("fee_code_rcbPlnRteFeeTyp", "fee_typ_id_rtbfeetypd"));
                            rgPlanRateSummation.get_batchEditingManager().addNewRecord(rgPlanRateSummation.get_masterTableView());
                            rgPlanRateSummation_OnGridCreated($find("<%= rgPlanRateSummation.ClientID%>"), '');
                        }
                        // For F4 ShortCut
                        else if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                            eve.preventDefault();
                            var rgPlanRateSummation = $find("<%= rgPlanRateSummation.ClientID %>");
                            rgPlanRateSummation.get_batchEditingManager()._tryClosedEdits;
                            if (rgPlanRateSummation.get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            populateAllRec = "Y";
                            rgPlanRateSummation.get_batchEditingManager().addNewRecord(rgPlanRateSummation.get_masterTableView());
                            populateAllRec = "N";
                        }
                    }

                    // For f10 SaveChanges ShortCut
                    if (eve.keyCode == 121) {

                        $find("<%= rgPlanRateSummation.ClientID%>").get_batchEditingManager()._tryCloseEdits(document.body);
                        ibRateSaveChanges_OnClientClick();
                        return false;
                    }
                }

                function rcbPlnRteFeeTyp_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRateSummation")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRateSummation.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRateSummation.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRateSummation.ClientID%>").get_masterTableView().get_dataItems().length == 1) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called 
                                sender.control.get_items().clear();
                                sender.control.showDropDown();
                                var selectedItem = $find("<%= rgPlanRateSummation.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var fee_code = $find("rgPlanRateSummation").get_masterTableView().getCellByColumnUniqueName(selectedItem, "fee_code").children[0].innerText.trim();
                                var fee_typ_id = $find("rgPlanRateSummation").get_masterTableView().getCellByColumnUniqueName(selectedItem, "fee_typ_id").children[0].innerText.trim();
                                var description = $find("rgPlanRateSummation").get_masterTableView().getCellByColumnUniqueName(selectedItem, "description").children[0].innerText.trim();
                                sender.control.set_text(fee_code);
                                $find(sender.control.get_id().replace("fee_code_rcbPlnRteFeeTyp", "fee_typ_id_rtbfeetypd")).set_value(fee_typ_id);
                                document.getElementById(sender.control.get_id().replace("fee_code_rcbPlnRteFeeTyp", "description_lblPlnRteDesc")).innerHTML = description;
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRateSummation").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var fee_code = $find("rgPlanRateSummation").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblPlnRteFeeTyp");
                                var fee_typ_id = $find("rgPlanRateSummation").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblfeetypID")
                                var description = $find("rgPlanRateSummation").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblPlnRteDesc")
                                sender.control.get_items().clear();
                                sender.control.hideDropDown();
                                $find(sender.id.replace("fee_code_rcbPlnRteFeeTyp", "fee_typ_id_rtbfeetypd")).set_value(fee_typ_id.innerHTML.trim());
                                $find(sender.id.replace("rcbPlnRteFeeTyp", "rcbPlnRteFeeTyp")).set_text(fee_code.innerText.trim());
                                document.getElementById(sender.id.replace("fee_code_rcbPlnRteFeeTyp", "description_lblPlnRteDesc")).innerHTML = description.innerHTML.trim();
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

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

                function ClearBatchEditingChanges(sender) {
                    $find("<%=rlbPlanRateSummation .ClientID%>").get_items().clear();
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                    sender.repaint();
                    return false;
                }

                function lnkAddBtn_OnClientClick(sender) {
                    if ($find("<%= rgPlanCvg.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                        var rgPlanRateSummation = $find("<%= rgPlanRateSummation.ClientID%>");
                        if ($telerik.findElement(rgPlanRateSummation.get_element(), "lnkRateShowHideFilter").innerHTML.trim() == "Hide Filter") {
                            alert("Please hide filter");
                            return false;
                        } else {
                            rgPlanRateSummation.get_batchEditingManager().addNewRecord(rgPlanRateSummation.get_masterTableView());
                            document.getElementById("<%= hfPlnRteID.ClientID%>").value = "";
                            IsInsert = true;
                        }
                    }
                    else {
                        alert("Please select Coverage");
                    }

                    return false;
                }

                function imgSumRefresh_OnClientClick(sender) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        return false;
                    }

                    BindPlnRateSum();
                    return false;
                }

                function lnkRateClearFilter_OnClientClick(sender) {
                    ClearPlnRateFilter();
                    return false;
                }

                function lnkRateShowHideFilter_OnClientClick(sender) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        return false;
                    }

                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%= rgPlanCvg.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Coverage");
                            return false;
                        }
                        else {
                            $find('<%= rgPlanRateSummation.ClientID%>').get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgPlanRateSummation.ClientID%>").get_element(), "lnkRateClearFilter").style.display = "";
                        }
                    }
                    else {
                        $find('<%= rgPlanRateSummation.ClientID%>').get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPlanRateSummation.ClientID%>").get_element(), "lnkRateClearFilter").style.display = "none";
                        // ClearCvgFilter();
                        ClearPlnRateFilter();
                    }
                    return false;
                }

                function ClearPlnRateFilter() {
                    var grid = $find("<%= rgPlanRateSummation.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var fee_code = $telerik.findElement(filterRow[0], "fee_code");
                    var description = $telerik.findElement(filterRow[0], "description");

                    grid.get_masterTableView().get_filterExpressions().clear();

                    if (fee_code.value != "" || description.value != "") {
                        if ($find("<%= rgPlanCvg.ClientID%>").get_masterTableView().get_selectedItems().length > 0)
                            BindPlnCvg();
                    }
                    fee_code.value = "";
                    description.value = "";
                }

                function rcbPlnRteFeeTyp_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["pln_id"] = $find("<%= rgPlan.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_id");
                }



                function rcbPlnRteFeeTyp_OnClientDropDownClosed(sender, args) {
                    var lblPlnRteDesc = document.getElementById(sender.get_id().replace("fee_code_rcbPlnRteFeeTyp", "description_lblPlnRteDesc"));
                    var rtbfeetypd = $find(sender.get_id().replace("fee_code_rcbPlnRteFeeTyp", "fee_typ_id_rtbfeetypd"));
                    if (sender.get_value() != "") {
                        lblPlnRteDesc.innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("description");
                        rtbfeetypd.set_value(sender.get_value());
                    }
                    else {
                        lblPlnRteDesc.innerHTML = "";
                        sender.set_text("");
                        rtbfeetypd.set_value("");
                    }
                }

                function rcbFeeCaption_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["pln_id"] = $find("<%= rgPlan.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_id");
                }

                function rcbFeeCaption_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbSummCap.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("SummCapt"));
                        $find("<%= rtbBreakCaption.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("BrkCapt"));
                        $find("<%= rtbVolumeCaption.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("VolCapt"));
                    }
                }

                function rcbCvgCaption_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["pln_id"] = $find("<%= rgPlan.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_id");
                }

                function rcbCvgFeeCaption_OnClientItemsRequesting(sender, args) {
                    if ($find(sender.get_id().replace("rcbCvgFeeCaption", "rcbCvgCaption")).get_value() != "") {
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["pln_id"] = $find("<%= rgPlan.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_id");
                        args.get_context()["pln_cvg_id"] = $find(sender.get_id().replace("rcbCvgFeeCaption", "rcbCvgCaption")).get_value();
                    }
                    else {
                        args.set_cancel(true);
                    }
                }

                function rcbCvgFeeCaption_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbCvgSumCap.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("SummCapt"));
                        $find("<%= rtbCvgBrkCap.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("BrkCapt"));
                        $find("<%= rtbCvgVolCap.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("VolCapt"));
                    }
                }

                function AddPlnCvgCaptionsRecordButton_OnClientClick(sender) {
                    if ($find("<%= rgPlan.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                        document.getElementById("<%= hfPlnFeeCapID.ClientID%>").value = "";
                        ValidatorEnable(document.getElementById("<%= rfvCvgType.ClientID %>"), true);
                        $telerik.findControl(document, "rcbCvgCaption").enable();
                        $telerik.findControl(document, "rcbCvgCaption").set_text("");
                        $telerik.findControl(document, "rcbCvgCaption").set_value("");
                        ValidatorEnable(document.getElementById("<%= rfvCvgFeeType.ClientID %>"), true);
                        $telerik.findControl(document, "rcbCvgFeeCaption").enable();
                        $telerik.findControl(document, "rcbCvgFeeCaption").set_text("");
                        $telerik.findControl(document, "rcbCvgFeeCaption").set_value("");
                        $telerik.findControl(document, "rtbCvgSumCap").set_value("");
                        $telerik.findControl(document, "rtbCvgSumOrd").set_value("0");
                        $telerik.findControl(document, "rtbCvgBrkCap").set_value("");
                        $telerik.findControl(document, "rtbCvgBrkOrd").set_value("0");
                        $telerik.findControl(document, "rtbCvgVolCap").set_value("");
                        $telerik.findControl(document, "rtbCvgVolOrd").set_value("0");
                        $find("<%= rwCvgCap.ClientID%>").set_title("Add Coverage Fee Caption");
                        $find("<%= rwCvgCap.ClientID%>").show();
                    }
                    else {
                        alert("Please select Plan");
                    }
                    return false;
                }

                function rbCvgCapSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("ValidatePlanCvgCaption")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        var summary_caption = $telerik.findControl(document, "rtbCvgSumCap").get_value();
                        var summary_order = $telerik.findControl(document, "rtbCvgSumOrd").get_value();
                        var breakup_caption = $telerik.findControl(document, "rtbCvgBrkCap").get_value();
                        var breakup_order = $telerik.findControl(document, "rtbCvgBrkOrd").get_value();
                        var fee_typ_id = $telerik.findControl(document, "rcbCvgFeeCaption").get_value();
                        var pln_cvg_id = $telerik.findControl(document, "rcbCvgCaption").get_value();
                        var pln_id = $find("<%= rgPlan.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_id");
                        var volume_caption = $telerik.findControl(document, "rtbCvgVolCap").get_value();
                        var volume_order = $telerik.findControl(document, "rtbCvgVolOrd").get_value();
                        if (document.getElementById("<%= hfPlnFeeCapID.ClientID%>").value == "") {
                            PageMethods.ManagePlanFeeCaption("", summary_caption, summary_order, breakup_caption, breakup_order, fee_typ_id, pln_id, pln_cvg_id, volume_caption, volume_order, "INSERT", ManagePlanCvgCaptionSuccess, ManagePlanFeeCaptionFailure);
                        }
                        else {
                            PageMethods.ManagePlanFeeCaption(document.getElementById("<%= hfPlnFeeCapID.ClientID%>").value, summary_caption, summary_order, breakup_caption, breakup_order, fee_typ_id, pln_id, pln_cvg_id, volume_caption, volume_order, "UPDATE", ManagePlanCvgCaptionSuccess, ManagePlanFeeCaptionFailure);
                        }
                    }
                    return false;
                }

                function ManagePlanCvgCaptionSuccess(result) {
                    if (result.split("|")[0] == "ERROR") {
                        $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "";
                        $find("<%= rwCvgCap.ClientID%>").close();
                        alert(result.split("|")[1]);
                        BindPlanCvgCaption();
                    }
                    else if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfPlnFeeCapID.ClientID%>").value = result.split("|")[1];
                        $find("<%= rwCvgCap.ClientID%>").close();
                        BindPlanCvgCaption();
                    }
                }

                function rbCvgCapCancel_OnClientClicked(sender, args) {
                    $find("<%= rwCvgCap.ClientID%>").close();
                }

                function rgRepLoc_OnGridCreated(sender, args) {
                    ResizeWindow();
                    var otherCtrlHt = 200;
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 0.32;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 0 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function BindEmptyRepLoc() {
                    var rgRepLoc = $find("<%= rgRepLoc.ClientID %>").get_masterTableView();
                    rgRepLoc.set_virtualItemCount(0);
                    rgRepLoc.set_dataSource(new Array());
                    rgRepLoc.dataBind();
                    rgRepLoc_OnGridCreated($find("<%= rgRepLoc.ClientID %>"), '');
                }

                function BindRepLoc() {
                    if (CurrentAjaxControl == "") {
                        $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "tblSetupBilling";
                    }
                    var masterTableView = $find("<%= rgRepLoc.ClientID%>").get_masterTableView();
                    PageMethods.GetRepLocations(document.getElementById("<%= hfGroupId.ClientID %>").value, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetRepLocationsSuccess, GetRepLocationsFailure);
                    return false;
                }

                function GetRepLocationsSuccess(RepLocList) {
                    var rgRepLoc = $find("<%= rgRepLoc.ClientID%>").get_masterTableView();
                    if (RepLocList.length > 0) {
                        if (RepLocList[0].ErrMsg == "SUCCESS") {
                            rgRepLoc.set_virtualItemCount(RepLocList[0].rows_count);
                            rgRepLoc.set_dataSource(RepLocList);
                            rgRepLoc.dataBind();
                            rgRepLoc_OnGridCreated($find("<%= rgRepLoc.ClientID %>"), '');
                            rgRepLoc.selectItem(rgRepLoc.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(RepLocList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyRepLoc();
                    }
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                }

                function GetRepLocationsFailure(result) {
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                    alert(result.get_message());
                }

                function rgRepLoc_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var HasChanges = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanRates.ClientID %>").get_masterTableView());
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        if (HasChanges == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        if (document.getElementById("<%= hfGroupId.ClientID%>").value == "") {
                            alert("Please select Group");
                        }
                        else {
                            BindRepLoc();
                        }
                    }
                }

                function lnkRepClearFilter_OnClientClick(sender) {
                    ClearRepFilter();
                    return false;
                }

                function ClearRepFilter() {
                    var rgRepLoc = $find("<%= rgRepLoc.ClientID%>");
                    var filterRow = $telerik.$(rgRepLoc.get_element()).find(".rgFilterRow");
                    var rep_loc_code = $telerik.findElement(filterRow[0], "rep_loc_code");
                    var description = $telerik.findElement(filterRow[0], "description");

                    rgRepLoc.get_masterTableView().get_filterExpressions().clear();

                    if (rep_loc_code.value != "" || description.value != "") {
                        BindRepLoc();
                    }

                    rep_loc_code.value = "";
                    description.value = "";
                }

                function lnkRepShowHideFilter_OnClientClick(sender) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        return false;
                    }

                    if (sender.innerHTML == "Show Filter") {
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select Group");
                            return false;
                        }
                        else {
                            $find('<%= rgRepLoc.ClientID%>').get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgRepLoc.ClientID%>").get_element(), "lnkRepClearFilter").style.display = "";
                        }
                    }
                    else {
                        $find('<%= rgRepLoc.ClientID%>').get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgRepLoc.ClientID%>").get_element(), "lnkRepClearFilter").style.display = "none";
                        ClearRepFilter();
                    }
                    return false;
                }

                function imgRepRefresh_OnClientClick(sender) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        return false;
                    }

                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                    }
                    else {
                        BindRepLoc();
                    }
                    return false;
                }


                function rgFeeTypes_OnGridCreated(sender, args) {
                    ResizeWindow();
                    var otherCtrlHt = 200;
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 0.25;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 0 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgFeeTypes_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var HasChanges = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanRates.ClientID %>").get_masterTableView());
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        if (HasChanges == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else {
                            BindRteFeeGrid();
                        }
                    }
                }

                function rgFeeTypes_OnRowDataBound(sender, args) {

                    var lblAppPer = args.get_item().findElement("lblAppPer");
                    if (lblAppPer != null) {
                        if (args.get_dataItem()["apply_per"] == "E")
                            lblAppPer.innerHTML = "EMPLOYEE";
                        else if (args.get_dataItem()["apply_per"] == "P")
                            lblAppPer.innerHTML = "PLAN";
                        else if (args.get_dataItem()["apply_per"] == "M")
                            lblAppPer.innerHTML = "MEMBER";
                    }
                }

                function rgFeeTypes_OnRowSelected(sender, args) {
                    BindPlanRates();
                    return false;
                }

                function BindEmptyRteFeeGrid() {
                    var rgFeeTypes = $find("<%= rgFeeTypes.ClientID %>").get_masterTableView();
                    rgFeeTypes.set_virtualItemCount(0);
                    rgFeeTypes.set_dataSource(new Array());
                    rgFeeTypes.dataBind();
                    rgFeeTypes_OnGridCreated($find("<%= rgFeeTypes.ClientID %>"), '');
                }

                function BindRteFeeGrid() {
                    if (CurrentAjaxControl == "") {
                        $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "tblSetupBilling";
                    }
                    var rgPlan = $find("<%= rgPlan.ClientID%>").get_masterTableView();
                    var masterTableView = $find("<%= rgFeeTypes.ClientID%>").get_masterTableView();

                    if (rgPlan.get_dataItems().length > 0) {
                        PageMethods.GetRepFeeType(rgPlan.get_selectedItems()[0].getDataKeyValue("pln_id"), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetRepFeeTypeSuccess, GetRepFeeTypeFailure);
                    }
                    else {
                        BindEmptyRteFeeGrid();
                        BindEmptyPlanRates();
                        $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "";
                    }
                    return false;
                }

                function GetRepFeeTypeSuccess(RteFeeTypList) {
                    var rgFeeTypes = $find("<%= rgFeeTypes.ClientID%>").get_masterTableView();
                    if (RteFeeTypList.length > 0) {
                        if (RteFeeTypList[0].ErrMsg == "SUCCESS") {
                            rgFeeTypes.set_virtualItemCount(RteFeeTypList[0].rows_count);
                            rgFeeTypes.set_dataSource(RteFeeTypList);
                            rgFeeTypes.dataBind();
                            rgFeeTypes_OnGridCreated($find("<%= rgFeeTypes.ClientID %>"), '');
                            rgFeeTypes.selectItem(rgFeeTypes.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(RteFeeTypList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyRteFeeGrid();
                        BindEmptyPlanRates();
                    }
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                }
                function GetRepFeeTypeFailure(result) {
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                    alert(result.get_message());
                }

                function lnkRteFeeClearFilter_OnClientClick(sender) {
                    ClearRteFeeFilter();
                    return false;
                }

                function lnkRteFeeShowHideFilter_OnClientClick(sender) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        return false;
                    }

                    if (sender.innerHTML == "Show Filter") {
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select Group");
                            return false;
                        }
                        else {
                            $find('<%= rgFeeTypes.ClientID%>').get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgFeeTypes.ClientID%>").get_element(), "lnkRteFeeClearFilter").style.display = "";
                        }
                    }
                    else {
                        $find('<%= rgFeeTypes.ClientID%>').get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgFeeTypes.ClientID%>").get_element(), "lnkRteFeeClearFilter").style.display = "none";
                        ClearRteFeeFilter();
                    }
                    return false;
                }

                function ClearRteFeeFilter() {
                    var rgFeeTypes = $find("<%= rgFeeTypes.ClientID%>");
                    var filterRow = $telerik.$(rgFeeTypes.get_element()).find(".rgFilterRow");
                    var fee_code = $telerik.findElement(filterRow[0], "fee_code");
                    var description = $telerik.findElement(filterRow[0], "description");
                    var rcbLevel = $telerik.findControl(filterRow[0], "rcbLevel");

                    rgFeeTypes.get_masterTableView().get_filterExpressions().clear();

                    if (fee_code.value != "" || description.value != "" || rcbLevel.get_value() != "All") {
                        BindRteFeeGrid();
                    }

                    fee_code.value = "";
                    description.value = "";
                    if (rcbLevel.get_value() != "All")
                        rcbLevel.findItemByText("All").select();
                }

                function imgRteFeeRefresh_OnClientClick(sender) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        return false;
                    }

                    BindRteFeeGrid();
                    return false;
                }

                function rgPlanRates_OnGridCreated(sender, args) {
                    ResizeWindow();
                    var otherCtrlHt = 200;
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 0.4;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

                function cvTermDate_ClientValidationFunction(sender, args) {
                    var EffDate = $find(sender.id.replace("termination_date_cvTermDate", "effective_date_rdpEffDate")).get_selectedDate();
                    var TermDate = $find(sender.id.replace("termination_date_cvTermDate", "termination_date_rdpTermDate")).get_selectedDate();
                    if (EffDate <= TermDate) {
                        args.IsValid = true;
                    }
                    else {
                        args.IsValid = false;
                    }
                }

                
                function gridonkeyDown(sender, eve) {
                    var Newlyadded = "N";
                    var key = "";
                    if (eve.keyCode == 40 || eve.keyCode == 38 || eve.keyCode == 33 || eve.keyCode == 34) {
                        if ($find("<%=rgPlanRates.ClientID %>").get_masterTableView().get_dataItems().length == 0)
                            return false;
                    }
                    if (document.getElementById("<%= hfBillView.ClientID%>").value != "View") {
                        //F6 Option 
                        if (eve.keyCode == '<%=Resources.ShortCutKeys.AddNewRecord %>') {
                            eve.preventDefault();
                            $find("<%=rgPlanRates.ClientID %>").get_batchEditingManager().addNewRecord($find("<%=rgPlanRates.ClientID %>").get_masterTableView());
                            rgPlanRates_OnGridCreated($find("<%= rgPlanRates.ClientID%>"), '');
                            eve.preventDefault();
                        }
                      

                        // F4 Option 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                            eve.preventDefault();
                            if ($find("<%=rgPlanRates.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                                alert("No record to copy");
                                return false;
                            }
                            populateAllRec = "Y";
                            var rgPlanRates = $find("<%= rgPlanRates.ClientID %>");
                            $find("<%=rgPlanRates.ClientID %>").get_batchEditingManager().addNewRecord(rgPlanRates.get_masterTableView());
                            populateAllRec = "N";
                        }
                    }
                        var rgPlanRates = $find("<%=rgPlanRates.ClientID%>").get_masterTableView();

                        // keycode for down arrow
                        if (eve.keyCode == 40) {
                            key = "Down";
                            var Index = parseInt($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndexHierarchical());
                            var row = $find("<%= rgPlanRates.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                            var EditedCell = document.activeElement;
                            var dataItem;
                            var total = EditedCell.id.split("_").length;
                            var dataItemCount = rgPlanRates.get_dataItems().length;
                            for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {  
                                dataItem = rgPlanRates.get_dataItems()[itemIndex];
                             if (dataItem.get_itemIndexHierarchical() < 0) {
                                    Newlyadded = "Y";   // To restrict arrow keys if rows are newly added 
                                }
                            }
                            if(Newlyadded!="Y")
                           {
                            if (row != null) {
                                document.activeElement.blur();
                                setTimeout(function () {
                                    var AgeFrom = $telerik.findControl($find("rgPlanRates").get_batchEditingManager().get_currentlyEditedRow(), "rntbAgeFrom").get_value().toString();
                                    var AgeTo = $telerik.findControl($find("rgPlanRates").get_batchEditingManager().get_currentlyEditedRow(), "rntbAgeTo").get_value().toString();
                                    var CvgAmt = $telerik.findControl($find("rgPlanRates").get_batchEditingManager().get_currentlyEditedRow(), "rntbCvgAmt").get_value().toString();
                                    var EffDate = $telerik.findControl($find("rgPlanRates").get_batchEditingManager().get_currentlyEditedRow(), "rdpEffDate").get_selectedDate();
                                    var TermDate = $telerik.findControl($find("rgPlanRates").get_batchEditingManager().get_currentlyEditedRow(), "rdpTermDate").get_selectedDate();
                                    var Volume = $telerik.findControl($find("rgPlanRates").get_batchEditingManager().get_currentlyEditedRow(), "rcbVolumeComp").get_value();
                                    var DedAmt = $telerik.findControl($find("rgPlanRates").get_batchEditingManager().get_currentlyEditedRow(), "rntbDedAmt").get_value().toString();

                                    // Required Field Validation
                                        if (AgeFrom == "" || AgeTo == "" || CvgAmt == "" || Volume == "" || DedAmt == "" || EffDate == null) {
                                            rgPlanRates.get_dataItems()[Index].set_selected(true);
                                            $find("<%= rgPlanRates.ClientID%>").get_batchEditingManager()._tryCloseEdits(document.body);
                                            return false;
                                        }

                                        if (TermDate != null) {
                                            if (EffDate > TermDate) {
                                                rgPlanRates.get_dataItems()[Index].set_selected(true);
                                                $find("<%= rgPlanRates.ClientID%>").get_batchEditingManager()._tryCloseEdits(document.body);
                                                return false;
                                            }
                                        }
                                    
                                    rgPlanRates.get_dataItems()[Index].set_selected(false);
                                    if (rgPlanRates.get_dataItems()[(Index + 1)] != undefined) {
                                        rgPlanRates.get_dataItems()[(Index + 1)].set_selected(true);
                                        $find("<%= rgPlanRates.ClientID%>").get_batchEditingManager().openRowForEdit(row.nextSibling);
                                        setTimeout(function () {
                                            $telerik.findElement($find("rgPlanRates").get_batchEditingManager().get_currentlyEditedRow(), EditedCell.id).focus();
                                        }, 10);
                                    }
                                    else {
                                        rgPlanRates.get_dataItems()[Index].set_selected(true);
                                        return false;
                                    }
                                }, 200);
                            }
                            }
                         if (row == null) {
                                if (Newlyadded == "N") {
                                    if (rgPlanRates.get_dataItems()[(Index + 1)] != undefined) {
                                        rgPlanRates.get_dataItems()[Index].set_selected(false);
                                        rgPlanRates.get_dataItems()[(Index + 1)].set_selected(true);
                                    }
                                    else {
                                        rgPlanRates.get_dataItems()[Index].set_selected(true);
                                        return false;
                                    }
                                    Rates_Gridcreated(key);
                                        return false;
                                    }
                                    
                                }
                                else {
                                    return false;
                                }

                            }
                        //keycode for up arrow
                            if (eve.keyCode == 38) {
                                key = "Up";
                            var Index = parseInt($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndexHierarchical());
                            var row = $find("<%= rgPlanRates.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                            var EditedCell = document.activeElement;
                            var dataItem;
                            var total = EditedCell.id.split("_").length;
                            var dataItemCount = rgPlanRates.get_dataItems().length;
                            for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                                dataItem = rgPlanRates.get_dataItems()[itemIndex];
                                if (dataItem.get_itemIndexHierarchical() < 0) {
                                    Newlyadded = "Y";
                                }
                            }
                            if (Newlyadded != "Y") {
                                if (row != null) {
                                    document.activeElement.blur();
                                    setTimeout(function () {
                                        var AgeFrom = $telerik.findControl($find("rgPlanRates").get_batchEditingManager().get_currentlyEditedRow(), "rntbAgeFrom").get_value().toString();
                                        var AgeTo = $telerik.findControl($find("rgPlanRates").get_batchEditingManager().get_currentlyEditedRow(), "rntbAgeTo").get_value().toString();
                                        var CvgAmt = $telerik.findControl($find("rgPlanRates").get_batchEditingManager().get_currentlyEditedRow(), "rntbCvgAmt").get_value().toString();
                                        var EffDate = $telerik.findControl($find("rgPlanRates").get_batchEditingManager().get_currentlyEditedRow(), "rdpEffDate").get_selectedDate();
                                        var TermDate = $telerik.findControl($find("rgPlanRates").get_batchEditingManager().get_currentlyEditedRow(), "rdpTermDate").get_selectedDate();
                                        var Volume = $telerik.findControl($find("rgPlanRates").get_batchEditingManager().get_currentlyEditedRow(), "rcbVolumeComp").get_value();
                                        var DedAmt = $telerik.findControl($find("rgPlanRates").get_batchEditingManager().get_currentlyEditedRow(), "rntbDedAmt").get_value().toString();


                                        if (AgeFrom == "" || AgeTo == "" || CvgAmt == "" || Volume == "" || DedAmt == "" || EffDate == null) {
                                            rgPlanRates.get_dataItems()[Index].set_selected(true);
                                            $find("<%= rgPlanRates.ClientID%>").get_batchEditingManager()._tryCloseEdits(document.body);
                                            return false;
                                        }

                                        if (TermDate != null) {
                                            if (EffDate > TermDate) {
                                                rgPlanRates.get_dataItems()[Index].set_selected(true);
                                                $find("<%= rgPlanRates.ClientID%>").get_batchEditingManager()._tryCloseEdits(document.body);
                                                return false;
                                            }
                                        }
                                        rgPlanRates.get_dataItems()[Index].set_selected(false);
                                        if (rgPlanRates.get_dataItems()[(Index - 1)] != undefined) {
                                            rgPlanRates.get_dataItems()[(Index - 1)].set_selected(true);
                                            $find("<%= rgPlanRates.ClientID%>").get_batchEditingManager().openRowForEdit(row.previousSibling);
                                            setTimeout(function () {
                                                $telerik.findElement($find("rgPlanRates").get_batchEditingManager().get_currentlyEditedRow(), EditedCell.id).focus();
                                            }, 300);
                                        }
                                        else {
                                            rgPlanRates.get_dataItems()[Index].set_selected(true);
                                            return false;
                                        }
                                    }, 200);
                                    
                                }
                            }
                            if (row == null) {
                                if (Newlyadded == "N") {
                                    if (rgPlanRates.get_dataItems()[(Index - 1)] != undefined) {
                                        rgPlanRates.get_dataItems()[Index].set_selected(false);
                                        rgPlanRates.get_dataItems()[(Index - 1)].set_selected(true);
                                    }
                                    else {
                                        rgPlanRates.get_dataItems()[Index].set_selected(true);
                                        return false;
                                    }
                                    Rates_Gridcreated(key);
                                    return false;
                                }

                            }
                            else {
                                return false;
                            }

                        } 
                            // keycode for Page Down
                        if (eve.keyCode == 34) {
                            key = "PgDown";
                            var Index = parseInt($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndexHierarchical());
                            var dataItem;
                            var dataItemCount = rgPlanRates.get_dataItems().length;
                            for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                                dataItem = rgPlanRates.get_dataItems()[itemIndex];
                                if (dataItem.get_itemIndexHierarchical() < 0) {
                                    Newlyadded = "Y";   // To restrict arrow keys if rows are newly added 
                                }
                            }
                            if (Newlyadded == "N") {
                                rgPlanRates.get_dataItems()[Index].set_selected(false);
                                if (rgPlanRates.get_dataItems()[(Index + 5)] != undefined) {
                                    rgPlanRates.get_dataItems()[(Index + 5)].set_selected(true);
                                    Rates_Gridcreated(key);
                                    return false;
                                }
                                else {
                                    rgPlanRates.get_dataItems()[Index].set_selected(true);
                                    return false;
                                }
                            }
                            else
                                return false;
                        }

                        // keycode for Page Up
                        if (eve.keyCode == 33) {
                            key = "PgUp";
                            var Index = parseInt($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndexHierarchical());
                            var dataItem;
                            for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                                dataItem = rgPlanRates.get_dataItems()[itemIndex];
                                if (dataItem.get_itemIndexHierarchical() < 0) {
                                    Newlyadded = "Y";   // To restrict arrow keys if rows are newly added 
                                }
                            }
                            if (Newlyadded == "N") {
                                rgPlanRates.get_dataItems()[Index].set_selected(false);
                                if (rgPlanRates.get_dataItems()[(Index - 5)] != undefined) {
                                    rgPlanRates.get_dataItems()[(Index - 5)].set_selected(true);
                                    Rates_Gridcreated(key);
                                    return false;
                                }
                                else {
                                    rgPlanRates.get_dataItems()[Index].set_selected(true);
                                    return false;
                                }
                            }
                            else
                                return false;
                        }
                        // f10 option
                        if (eve.keyCode == 121) {
                            $find("<%= rgPlanRates.ClientID%>").get_batchEditingManager()._tryCloseEdits(document.body);                             
                            ibPlanRatesSaveChanges_OnClientClick();                            
                            return false;
                        }

                    }
                   

                     // For arrow keys
                    function Rates_Gridcreated(key) { 
                        var itemIndex;

                        var rgPlanRates = $find("<%=rgPlanRates.ClientID%>").get_masterTableView();
                        var selectedRecIndex = rgPlanRates.get_selectedItems()[0].get_itemIndexHierarchical();
                        if (key == "Down" || key == "PgDown") {
                            itemIndex = parseInt(selectedRecIndex) - parseInt(rgPlanRates.get_dataItems()[0].get_itemIndexHierarchical()) + 1;
                        }
                        else if (key == "Up" || key == "PgUp") {
                            itemIndex = parseInt(selectedRecIndex) - parseInt(rgPlanRates.get_dataItems()[0].get_itemIndexHierarchical()) - 1;
                        }
                        var scrollArea = document.getElementById($find("<%= rgPlanRates.ClientID%>").get_element().id + "_GridData");
                        var row = rgPlanRates.get_dataItems()[itemIndex];
                        if (row) {
                            if ((row.get_element().offsetTop - scrollArea.scrollTop) + row.get_element().offsetHeight + 20 > scrollArea.offsetHeight) {
                                //scroll down to selected row  
                                scrollArea.scrollTop = scrollArea.scrollTop + ((row.get_element().offsetTop - scrollArea.scrollTop) +
                                                           row.get_element().offsetHeight - scrollArea.offsetHeight) + row.get_element().offsetHeight;
                            }
                            //if the position of the the selected row is above the viewable grid area  
                            else if ((row.get_element().offsetTop - scrollArea.scrollTop) < 0) {
                                //scroll the selected row to the top  
                                scrollArea.scrollTop = row.get_element().offsetTop;
                            }
                        }
                        else {
                            scrollArea.scrollTop = $find("<%=rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                function agefrom_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called 
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                age_from = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "age_from").children[0].innerText.trim();
                                sender.control.set_value(age_from);
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var age_from = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblagefrom");
                                $find(sender.id.replace("rgPlanRates_age_from_rntbAgeFrom", "rntbAgeFrom")).set_value(age_from.innerText);

                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function ageto_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called 
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var age_to = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "age_to").children[0].innerText.trim();
                                sender.control.set_value(age_to);
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var age_to = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblAgeTo");
                                $find(sender.id.replace("rgPlanRates_age_to_rntbAgeTo", "rntbAgeTo")).set_value(age_to.innerText);

                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function rcbGender_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called
                                var gen_id = "";
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var gender = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "gender").children[0].innerText.trim();
                                if (gender == "Female")
                                    gen_id = "F";
                                else if (gender == "Male")
                                    gen_id = "M";
                                else
                                    gen_id = "";
                                if (gen_id != "") {
                                    sender.control.findItemByValue(gender).select();
                                    sender.control.findItemByText(gender).select();
                                }
                                else {
                                    sender.control.set_text("");
                                    sender.control.set_value("");
                                }
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var gen_id;
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var gender = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblRteGender");
                                $find(sender.id.replace("rgPlanRates_gender_rcbGender", "rcbGender")).set_value(gender.innerText);
                                sender.control.hideDropDown();
                                if (gender.innerText == "Female")
                                    gen_id = "F";
                                else if (gender.innerText == "Male")
                                    gen_id = "M";
                                else
                                    gen_id = "";

                                if (gen_id != "") {
                                    sender.control.findItemByValue(gender.innerText).select();
                                    sender.control.findItemByText(gender.innerText).select();

                                }
                                else {
                                    sender.control.set_text("");
                                    sender.control.set_value("");
                                }
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function CvgAmt_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called 
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var cvg_amt = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "coverage_amt").children[0].innerText.trim();
                                sender.control.set_value(cvg_amt);
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var cvg_amt = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblCvgAmt");
                                $find(sender.id.replace("rgPlanRates_coverage_amt_rntbCvgAmt", "rntbCvgAmt")).set_value(cvg_amt.innerText);

                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function diEffDate_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called 
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var Eff_date = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "effective_date").children[0].innerText.trim();
                                sender.control.set_value(Eff_date);
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = $find("rgPlanRates").get_masterTableView().get_selectedItems()[0]._itemIndexHierarchical;
                                var Eff_date = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 1].findElement("lblEffDate").innerText
                                $find(sender.id.replace("rgPlanRates_effective_date_diEffDate", "diEffDate")).set_value(Eff_date);

                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);

                }

                function diTermDate_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called 
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var Term_date = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "termination_date").children[0].innerText.trim();
                                sender.control.set_value(Term_date);
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = $find("rgPlanRates").get_masterTableView().get_selectedItems()[0]._itemIndexHierarchical
                                var Term_date = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 1].findElement("lblTermDate").innerText
                                $find(sender.id.replace("rgPlanRates_termination_date_diTermDate", "diTermDate")).set_value(Term_date);

                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function Benefitamt_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called 
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var ben_amt = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "benefit_amt").children[0].innerText.trim();
                                sender.control.set_value(ben_amt);
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var ben_amt = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblBenAmt");
                                $find(sender.id.replace("rgPlanRates_benefit_amt_rntbBenAmt", "rntbBenAmt")).set_value(ben_amt.innerText);

                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function IncPercent_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called 
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var IncPer = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "income_percentage").children[0].innerText.trim();
                                sender.control.set_value(IncPer);
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var IncPer = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblIncPercent");
                                $find(sender.id.replace("rgPlanRates_income_percentage_rntbIncPer", "rntbIncPer")).set_value(IncPer.innerText);

                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function MaxBenAmt_onkeydown(sender, eve) {

                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0 || selIndex == []) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called 
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var MaxBenAmt = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "max_benefit_amt").children[0].innerText.trim();
                                sender.control.set_value(MaxBenAmt);
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var MaxBenAmt = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblMaxBenAmt");
                                $find(sender.id.replace("rgPlanRates_max_benefit_amt_rntbMaxBen", "rntbMaxBen")).set_value(MaxBenAmt.innerText);

                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function MinBenAmt_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called 
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var MinBenAmt = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "min_benefit_amt").children[0].innerText.trim();
                                sender.control.set_value(MinBenAmt);
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var MinBenAmt = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblMinBenAmt");
                                $find(sender.id.replace("rgPlanRates_min_benefit_amt_rntbMinBen", "rntbMaxBen")).set_value(MinBenAmt.innerText);
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);

                }

                function VolComMethod_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called
                                var vol_id;
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var volume = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "volume_computation_method").children[0].innerText.trim();
                                if (volume == "AVG")
                                    vol_id = "A";
                                else if (volume == "SUM")
                                    vol_id = "S";
                                else if (volume == "NONE")
                                    vol_id = "N";
                                sender.control.findItemByValue(volume).select();
                                sender.control.findItemByText(volume).select();
                                // sender.control.set_text(volume);
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var vol_id;
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var volume = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblVolume");
                                $find(sender.id.replace("rgPlanRates_volume_computation_method_rcbVolumeComp", "rcbVolumeComp")).set_value(volume.innerText);

                                sender.control.hideDropDown();
                                if (volume.innerText == "AVG")
                                    vol_id = "A";
                                else if (volume.innerText == "SUM")
                                    vol_id = "S";
                                else if (volume.innerText == "NONE")
                                    vol_id = "N";
                                sender.control.findItemByValue(volume.innerText).select();
                                sender.control.findItemByText(volume.innerText).select();
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function roundingtype_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called
                                var rndtyp_id = "";
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var rndtyp = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "rounding_type").children[0].innerText.trim();
                                if (rndtyp == "Round To")
                                    rndtyp_id = "R";
                                else if (rndtyp == "Truncate To")
                                    rndtyp_id = "T";
                                else if (rndtyp == "Next To")
                                    rndtyp_id = "N";
                                else
                                    rndtyp_id = "";
                                if (rndtyp_id != "") {
                                    sender.control.findItemByValue(rndtyp).select();
                                    sender.control.findItemByText(rndtyp).select();

                                }
                                else {
                                    sender.control.set_text("");
                                    sender.control.set_value("");
                                }
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rndtyp_id = "";
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var rndtyp = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblRoundingTyp");
                                $find(sender.id.replace("rgPlanRates_rounding_type_rcbRoundType", "rcbRoundType")).set_value(rndtyp.innerText);

                                sender.control.hideDropDown();
                                if (rndtyp.innerText == "Round To")
                                    rndtyp_id = "R";
                                else if (rndtyp.innerText == "Truncate To")
                                    rndtyp_id = "T";
                                else if (rndtyp.innerText == "Next To")
                                    rndtyp_id = "N";
                                else
                                    rndtyp_id = "";
                                if (rndtyp_id != "") {
                                    sender.control.findItemByValue(rndtyp.innerText).select();
                                    sender.control.findItemByText(rndtyp.innerText).select();
                                }
                                else {
                                    sender.control.set_text("");
                                    sender.control.set_value("");
                                }

                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function RoundingFactor_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called 
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var rndfac = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "rounding_factor").children[0].innerText.trim()
                                sender.control.set_value(rndfac);
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var rndfac = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblrndFactor");
                                $find(sender.id.replace("rgPlanRates_rounding_factor_rntbRoundFac", "rntbRoundFac")).set_value(rndfac.innerText);

                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);

                }

                function AnnualSalDivFactor_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called 
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var Ann_sal_Div = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "annual_salary_divide_factor").children[0].innerText.trim()
                                sender.control.set_value(Ann_sal_Div);
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var Ann_sal_Div = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblSalDivFac");
                                $find(sender.id.replace("rgPlanRates_annual_salary_divide_factor_rntbAnnSalDiv", "rntbAnnSalDiv")).set_value(Ann_sal_Div.innerText);

                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);

                }

                function BenUnit_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called 
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var BenUnit = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "benefit_unit").children[0].innerText.trim()
                                sender.control.set_value(BenUnit);
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var BenUnit = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblBenUnit");
                                $find(sender.id.replace("rgPlanRates_benefit_unit_rntbBenUnit", "rntbBenUnit")).set_value(BenUnit.innerText);

                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function DedAmt_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called 
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var DedAmt = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "deductible_amount").children[0].innerText.trim()
                                sender.control.set_value(DedAmt);
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var DedAmt = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblDedAmt").innerText;
                                $find(sender.id.replace("rgPlanRates_deductible_amount_rntbDedAmt", "rntbDedAmt")).set_value(DedAmt);

                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function SalRoundFactor_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgPlanRates")._selectedIndexes;
                        var currentRecIndex = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 1 || selIndex == []) {
                                alert("No previous value to copy value from.");
                                return false;
                            }
                            if (selIndex >= 0) { //While inserting this event called 
                                var selectedItem = $find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_selectedItems()[0];
                                var SalRndFac = $find("rgPlanRates").get_masterTableView().getCellByColumnUniqueName(selectedItem, "salary_rounding_factor").children[0].innerText.trim()
                                sender.control.set_value(SalRndFac);
                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {  //while edit and use F3 
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgPlanRates").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var SalRndFac = $find("rgPlanRates").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblSalRndFac").innerText;
                                $find(sender.id.replace("rgPlanRates_salary_rounding_factor_rntbSalRoundFac", "rntbSalRoundFac")).set_value(SalRndFac);

                            }
                            else {
                                alert("No previous value to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }



                function rgPlanRates_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var rgPlanRates = $find("<%=rgPlanRates.ClientID %>");
                    var filterRow = $telerik.$(rgPlanRates.get_element()).find(".rgFilterRow");
                    var eff_date = $telerik.findElement(filterRow[0], "effective_date");
                    var term_date = $telerik.findElement(filterRow[0], "termination_date");
                    var HasChanges = $find("<%= rgPlanRates.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanRates.ClientID %>").get_masterTableView());
                    if (args.get_commandName() == "Sort" || args.get_commandName()=="Filter") {
                        if (HasChanges == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else {
                            if (eff_date.value.indexOf("%") < 0 && eff_date.value.indexOf("-") < 0) {
                                if (eff_date.value.length >= 6) {
                                    eff_date.value = eff_date.value.substring(0, 2) + "-" + eff_date.value.substring(2, 4) + "-" + eff_date.value.substring(4);
                                }
                            }
                            if (term_date.value.indexOf("%") < 0 && term_date.value.indexOf("-") < 0) {
                                if (term_date.value.length >= 6) {
                                    term_date.value = term_date.value.substring(0, 2) + "-" + term_date.value.substring(2, 4) + "-" + term_date.value.substring(4);
                                }
                            }
                            BindPlanRates();
                        }
                    } 
                }

                function lnkPlanRateClearFilter_OnClientClick(sender) {
                    ClearRateFilter();
                    return false;
                }

                function lnkPlanRateShowHideFilter_OnClientClick(sender) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        return false;
                    }

                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%= rgPlanRates.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Plan");
                            return false;
                        }
                        else {
                            $find('<%= rgPlanRates.ClientID%>').get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgPlanRates.ClientID%>").get_element(), "lnkPlanRateClearFilter").style.display = "";
                        }
                    }
                    else {
                        $find('<%= rgPlanRates.ClientID%>').get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPlanRates.ClientID%>").get_element(), "lnkPlanRateClearFilter").style.display = "none";
                        ClearRateFilter();
                    }
                    return false;
                }

                function ClearRateFilter() {
                    var rgPlanRates = $find("<%=rgPlanRates.ClientID %>");
                    var filterRow = $telerik.$(rgPlanRates.get_element()).find(".rgFilterRow");
                    var age_from = $telerik.findElement(filterRow[0], "age_from");
                    var age_to = $telerik.findElement(filterRow[0], "age_to");
                    var gender = $telerik.findControl(filterRow[0], "rcbGenderFilter");
                    var CvgAmt = $telerik.findElement(filterRow[0], "coverage_amt");
                    var smokerflag = $telerik.findControl(filterRow[0], "rcbSmokerFlag");
                    var effective_date = $telerik.findElement(filterRow[0], "effective_date");
                    var termination_date = $telerik.findElement(filterRow[0], "termination_date");
                    var benefit_amt = $telerik.findElement(filterRow[0], "benefit_amt");
                    var IncPercent = $telerik.findElement(filterRow[0], "income_percentage");
                    var MaxBenAmt = $telerik.findElement(filterRow[0], "max_benefit_amt");
                    var MinBenAmt = $telerik.findElement(filterRow[0], "min_benefit_amt");
                    var VolumeComp = $telerik.findControl(filterRow[0], "rcbVolComMethodFilter");
                    var RoundType = $telerik.findControl(filterRow[0], "rcbRndtypFilter");
                    var rounding_factor = $telerik.findElement(filterRow[0], "rounding_factor");
                    var AnnualSalDivFactor = $telerik.findElement(filterRow[0], "annual_salary_divide_factor");
                    var BenUnit = $telerik.findElement(filterRow[0], "benefit_unit");
                    var DedAmt = $telerik.findElement(filterRow[0], "deductible_amount");
                    var SalRoundFactor = $telerik.findElement(filterRow[0], "salary_rounding_factor");
                    rgPlanRates.get_masterTableView().get_filterExpressions().clear();
                    if (age_from.value != "" || age_to.value != "" || gender.value != "All" || CvgAmt.value != "" || smokerflag.value != "All" ||
                    effective_date.value != "" || termination_date.value != "" || benefit_amt.value != "" || IncPercent.value != "" || MaxBenAmt.value != "" ||
                        MinBenAmt.value != "" || VolumeComp.value != "All" || RoundType.value != "All" || rounding_factor.value != "" ||
                        AnnualSalDivFactor.value != "" || BenUnit.value != "" || DedAmt.value != "" || SalRoundFactor.value != "") {
                        BindPlanRates();
                    }
                    age_from.value = "";
                    age_to.value = "";
                    if (gender.get_value() != "All")
                        gender.findItemByText("All").select();
                    CvgAmt.value = "";
                    if (smokerflag.get_value != "All")
                        smokerflag.findItemByText("All").select();
                    effective_date.value = "";
                    termination_date.value = "";
                    benefit_amt.value = "";
                    IncPercent.value = "";
                    MaxBenAmt.value = "";
                    MinBenAmt.value = "";
                    if (VolumeComp.get_value() != "All")
                        VolumeComp.findItemByText("All").select();
                    if (RoundType.get_value() != "All")
                        RoundType.findItemByText("All").select();
                    rounding_factor.value = "";
                    AnnualSalDivFactor.value = "";
                    BenUnit.value = "";
                    DedAmt.value = "";
                    SalRoundFactor.value = "";
                }

                function ibPlanRateCancelChanges_OnClientClick(sender) {
                    var rgPlanRates = $find("<%=rgPlanRates.ClientID %>");
                    var GridHasChanges = rgPlanRates.get_batchEditingManager().hasChanges(rgPlanRates.get_masterTableView());
                    if (GridHasChanges == true) {
                        if (confirm("There are unsaved changes.Are you sure you want to continue?") == false) {
                            IsInsert = false;
                            return false;
                        }
                        else {
                            var rlbPlanRates = $find("<%=rlbPlanRates.ClientID %>").get_items();
                            rlbPlanRates.clear();
                            BindPlanRates();
                            return false;
                        }
                    }
                    else {
                        var rlbPlanRates = $find("<%=rlbPlanRates.ClientID %>").get_items();
                        rlbPlanRates.clear();
                        DeleteNegativeIndexItem(rgPlanRates);
                        BindPlanRates();
                        return false;
                    }
                }

                var PlanRateXML = "";
                function ibPlanRatesSaveChanges_OnClientClick(sender) {
                    $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                    var rgPlanRates = $find("<%=rgPlanRates.ClientID %>");
                    var masterTableView = $find("<%=rgPlanRates.ClientID %>").get_masterTableView();
                    rgPlanRates.get_batchEditingManager()._tryCloseEdits(document.body);
                    var result;
                    var GridHasChnages = rgPlanRates.get_batchEditingManager().hasChanges(masterTableView);
                    if (GridHasChnages == true) {
                        result = FormPlanRateXML();
                        if (result == false) {
                            return false;
                        }
                        PageMethods.ManagePlanRateXML("<pln_recs>" + PlanRateXML + "</pln_recs>", ManagePlanRateXMLSuccess, ManagePlanRateXMLFailure);
                    }

                    else {
                        $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                        alert("No changes to save");
                    }
                    return false;

                }

                function ManagePlanRateXMLSuccess(result) {
                    PlanRateXML = "";
                    if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    else {
                        var rlbPlanRates = $find("<%=rlbPlanRates.ClientID %>").get_items();
                        rlbPlanRates.clear();                        
                        BindPlanRates();
                    }
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                }

                function ManagePlanRateXMLFailure(result) {
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    alert(result.get_message());
                }

                function FormPlanRateXML() {
                    var result;
                    // Insert Items
                    var masterTableView = $find("<%= rgPlanRates.ClientID %>").get_masterTableView();
                    var rep_loc_id = $find("<%= rgRepLoc.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rep_loc_id");
                    var fee_typ_id = $find("<%= rgFeeTypes.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("fee_typ_id");
                    var pln_bil_id = document.getElementById("<%= hfPlnBillID.ClientID%>").value;
                    var rgPlanRates = $find("<%= rgPlanRates.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var age_from, age_to, gender, cvgamt, eff_date, term_date, smoker_flag, benefit_amt, IncPercent, MaxBenAmt, MinBenAmt, VolComMethod,
                                rounding_type, rounding_factor, AnnualSalDivFactor, BenUnit, DedAmt, SalRoundFactor;

                            age_from = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("age_from"));
                            age_to = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("age_to"));
                            gender = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("gender"));
                            if (gender == "Male")
                                gender = "M";
                            else if (gender == "Female")
                                gender = "F";
                            else
                                gender = "";
                            cvgamt = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("coverage_amt"));
                            eff_date = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("effective_date"));
                            term_date = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("termination_date"));
                            smoker_flag = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("smoker_flag"));
                            if (smoker_flag == true)
                                smoker_flag = "Y";
                            else
                                smoker_flag = "N";

                            benefit_amt = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("benefit_amt"));
                            IncPercent = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("income_percentage")).replace("%", "");
                            MaxBenAmt = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("max_benefit_amt"));
                            MinBenAmt = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("min_benefit_amt"));
                            VolComMethod = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("volume_computation_method"));
                            if (VolComMethod == "AVG")
                                VolComMethod = "A";
                            else if (VolComMethod == "SUM")
                                VolComMethod = "S";
                            else if (VolComMethod == "NONE")
                                VolComMethod = "N";
                            rounding_type = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("rounding_type"));
                            if (rounding_type == "Round To")
                                rounding_type = "R";
                            else if (rounding_type == "Truncate To")
                                rounding_type = "T";
                            else if (rounding_type == "Next To")
                                rounding_type = "N";
                            else
                                rounding_type = "";

                            rounding_factor = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("rounding_factor"));
                            AnnualSalDivFactor = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("annual_salary_divide_factor"));
                            BenUnit = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("benefit_unit"));
                            DedAmt = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("deductible_amount"));
                            SalRoundFactor = rgPlanRates.get_batchEditingManager().getCellValue(dataItem.get_cell("salary_rounding_factor"));
                            PlanRates_XMLForm("", rep_loc_id, fee_typ_id, pln_bil_id, age_from, age_to, gender, cvgamt, eff_date, term_date, smoker_flag, benefit_amt, IncPercent,
                                                MaxBenAmt, MinBenAmt, VolComMethod, rounding_type, rounding_factor, AnnualSalDivFactor, BenUnit, DedAmt,
                                                  SalRoundFactor, "INSERT");
                        }
                        else
                            break;
                    }
                    // Update Items
                    var rlbPlanRates = $find("<%= rlbPlanRates .ClientID %>");
                    var listBoxItemCnt = rlbPlanRates.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                        var item = rlbPlanRates.getItem(listItemIndex);
                        PlanRates_XMLForm(item.get_value(), rep_loc_id, fee_typ_id, pln_bil_id, item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2],
                                          item.get_text().split("|")[3], item.get_text().split("|")[4], item.get_text().split("|")[5], item.get_text().split("|")[6],
                                          item.get_text().split("|")[7], item.get_text().split("|")[8], item.get_text().split("|")[9], item.get_text().split("|")[10],
                                          item.get_text().split("|")[11], item.get_text().split("|")[12], item.get_text().split("|")[13], item.get_text().split("|")[14],
                                          item.get_text().split("|")[15], item.get_text().split("|")[16], item.get_text().split("|")[17], "UPDATE");
                    }
                }

                function PlanRates_XMLForm(pln_rte_id, rep_loc_id, fee_typ_id, pln_bil_id, age_from, age_to, gender, cvgamt, eff_date, term_date, smoker_flag, benefit_amt,
                                           IncPercent, MaxBenAmt, MinBenAmt, VolComMethod, rounding_type, rounding_factor, AnnualSalDivFactor, BenUnit, DedAmt,
                                           SalRoundFactor, Mode) {
                    if (eff_date != "")
                        eff_date = new Date(eff_date).format("dd-MMM-yyyy");
                    if (term_date != "")
                        term_date = new Date(term_date).format("dd-MMM-yyyy");
                    cvgamt = cvgamt.replace(/,/g, "");
                    benefit_amt = benefit_amt.replace(/,/g, "");
                    MaxBenAmt = MaxBenAmt.replace(/,/g, "");
                    MinBenAmt = MinBenAmt.replace(/,/g, "");
                    rounding_factor = rounding_factor.replace(/,/g, "");
                    AnnualSalDivFactor = AnnualSalDivFactor.replace(/,/g, "");
                    BenUnit = BenUnit.replace(/,/g, "");
                    DedAmt = DedAmt.replace(/,/g, "");
                    SalRoundFactor = SalRoundFactor.replace(/,/g, "");
                    PlanRateXML = PlanRateXML + "<pln_rec><pln_rte_id>" + pln_rte_id + "</pln_rte_id>";
                    PlanRateXML = PlanRateXML + "<rep_loc_id>" + rep_loc_id + "</rep_loc_id>";
                    PlanRateXML = PlanRateXML + "<fee_typ_id>" + fee_typ_id + "</fee_typ_id>";
                    PlanRateXML = PlanRateXML + "<pln_bil_id>" + pln_bil_id + "</pln_bil_id>";
                    PlanRateXML = PlanRateXML + "<age_from>" + age_from + "</age_from>";
                    PlanRateXML = PlanRateXML + "<age_to>" + age_to + "</age_to>";
                    PlanRateXML = PlanRateXML + "<gender>" + gender + "</gender>";
                    PlanRateXML = PlanRateXML + "<coverage_amt>" + cvgamt + "</coverage_amt>";
                    PlanRateXML = PlanRateXML + "<effective_date>" + eff_date + "</effective_date>";
                    PlanRateXML = PlanRateXML + "<termination_date>" + term_date + "</termination_date>";
                    PlanRateXML = PlanRateXML + "<smoker_flag>" + smoker_flag + "</smoker_flag>";
                    PlanRateXML = PlanRateXML + "<benefit_amt>" + benefit_amt + "</benefit_amt>";
                    PlanRateXML = PlanRateXML + "<income_percentage>" + IncPercent + "</income_percentage>";
                    PlanRateXML = PlanRateXML + "<max_benefit_amt>" + MaxBenAmt + "</max_benefit_amt>";
                    PlanRateXML = PlanRateXML + "<min_benefit_amt>" + MinBenAmt + "</min_benefit_amt>";
                    PlanRateXML = PlanRateXML + "<volume_computation_method>" + VolComMethod + "</volume_computation_method>";
                    PlanRateXML = PlanRateXML + "<rounding_type>" + rounding_type + "</rounding_type>";
                    PlanRateXML = PlanRateXML + "<rounding_factor>" + rounding_factor + "</rounding_factor>";
                    PlanRateXML = PlanRateXML + "<annual_salary_divide_factor>" + AnnualSalDivFactor + "</annual_salary_divide_factor>";
                    PlanRateXML = PlanRateXML + "<benefit_unit>" + BenUnit + "</benefit_unit>";
                    PlanRateXML = PlanRateXML + "<deductible_amount>" + DedAmt + "</deductible_amount>";
                    PlanRateXML = PlanRateXML + "<salary_rounding_factor>" + SalRoundFactor + "</salary_rounding_factor>";
                    PlanRateXML = PlanRateXML + "<mode>" + Mode + "</mode></pln_rec>";
                }

                function rgPlanRates_OnBatchEditOpening(sender, args) {
                    if (args.get_row().id.split("__")[1] >= 0) {
                        IsInsert = false;
                    }
                }

                function rgPlanRates_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "salary_rounding_factor") {

                        rgPlanRates_OnGridCreated($find("<%= rgPlanRates.ClientID%>"), '');
                    }

                }

                function rgPlanRates_OnBatchEditOpened(sender, args) {
                    if (args.get_row().id.split("__")[1] <= -1) {
                        IsInsert = true;
                    }
                    if (args.get_row().id.split("__")[1] < 0) {
                        if (args.get_columnUniqueName() == "coverage_amt") {
                            rntbCvgAmt = $telerik.findElement(args.get_cell(), "rntbCvgAmt");
                            if ($find(rntbCvgAmt.id).get_value() == "")
                                $find(rntbCvgAmt.id).set_value("0.0000");
                        }
                        if (args.get_columnUniqueName() == "effective_date") {
                            rdpEffDate = $telerik.findElement(args.get_cell(), "rdpEffDate");
                            if ($find(rdpEffDate.id).get_selectedDate() == null)
                                $find(rdpEffDate.id).set_selectedDate(new Date($find("<%= rgPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("effective_date")));
                        }
                        if (args.get_columnUniqueName() == "benefit_amt") {
                            rntbBenAmt = $telerik.findElement(args.get_cell(), "rntbBenAmt");
                            if ($find(rntbBenAmt.id).get_value() == "")
                                $find(rntbBenAmt.id).set_value("0");
                        }

                        if (args.get_columnUniqueName() == "min_benefit_amt") {
                            rntbMinBen = $telerik.findElement(args.get_cell(), "rntbMinBen");
                            if ($find(rntbMinBen.id).get_value() == "")
                                $find(rntbMinBen.id).set_value("0.00");
                        }

                        if (args.get_columnUniqueName() == "max_benefit_amt") {
                            rntbMaxBen = $telerik.findElement(args.get_cell(), "rntbMaxBen");
                            if ($find(rntbMaxBen.id).get_value() == "")
                                $find(rntbMaxBen.id).set_value("0.00");
                        }

                        if (args.get_columnUniqueName() == "volume_computation_method") {
                            var rcbVolumeComp = $telerik.findControl(args.get_cell(), "rcbVolumeComp");
                            if (rcbVolumeComp.get_text() == "") {
                                //rcbVolumeComp.set_text("AVG");
                                rcbVolumeComp.findItemByText("AVG").select();
                            }

                        }

                        if (args.get_columnUniqueName() == "rounding_factor") {
                            rntbRoundFac = $telerik.findElement(args.get_cell(), "rntbRoundFac");
                            if ($find(rntbRoundFac.id).get_value() == "")
                                $find(rntbRoundFac.id).set_value("0");
                        }

                        if (args.get_columnUniqueName() == "annual_salary_divide_factor") {
                            rntbAnnSalDiv = $telerik.findElement(args.get_cell(), "rntbAnnSalDiv");
                            if ($find(rntbAnnSalDiv.id).get_value() == "")
                                $find(rntbAnnSalDiv.id).set_value("0");
                        }

                        if (args.get_columnUniqueName() == "benefit_unit") {
                            rntbBenUnit = $telerik.findElement(args.get_cell(), "rntbBenUnit");
                            if ($find(rntbBenUnit.id).get_value() == "")
                                $find(rntbBenUnit.id).set_value("0");
                        }

                        if (args.get_columnUniqueName() == "deductible_amount") {
                            rntbDedAmt = $telerik.findElement(args.get_cell(), "rntbDedAmt");
                            if ($find(rntbDedAmt.id).get_value() == "")
                                $find(rntbDedAmt.id).set_value("0.00");
                        }

                        if (args.get_columnUniqueName() == "salary_rounding_factor") {
                            rntbSalRoundFac = $telerik.findElement(args.get_cell(), "rntbSalRoundFac");
                            if ($find(rntbSalRoundFac.id).get_value() == "")
                                $find(rntbSalRoundFac.id).set_value("1");
                        }
                        if (args.get_columnUniqueName() == "smoker_flag") {
                            if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                                var element = document.createElement("input");
                                element.setAttribute("type", "checkbox");
                                element.setAttribute("disabled", "true");
                                element.style.textAlign = "center";
                                args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                                args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                            }
                        }
                    }
                    if (populateAllRec == "Y") {
                        var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                        var masterTableView = sender.get_masterTableView();
                        if (args.get_columnUniqueName() == "age_from") {
                            var age_from;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                age_from = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "age_from").children[0].children[0].innerText; //Update
                            else
                                age_from = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "age_from").children[0].innerText; //Insert
                            $telerik.findControl(args.get_cell(), "rntbAgeFrom").set_value(age_from);
                        }
                        if (args.get_columnUniqueName() == "age_to") {
                            var age_to;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                age_to = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "age_to").children[0].children[0].innerText;
                            else
                                age_to = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "age_to").children[0].innerText;
                            $telerik.findControl(args.get_cell(), "rntbAgeTo").set_value(age_to);
                        }

                        if (args.get_columnUniqueName() == "smoker_flag") {
                            if (selectedItemToCopy.getDataKeyValue("smoker_flag") == "Y") {
                                $telerik.findElement(args.get_cell(), "cbSmokeFlag").checked = true;
                            }
                            else {
                                $telerik.findElement(args.get_cell(), "cbSmokeFlag").checked = false;
                            }
                        }

                        if (args.get_columnUniqueName() == "gender") {
                            var gender;
                            var gen_id = "";
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                gender = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "gender").children[0].children[0].innerText.trim();

                            else {
                                gender = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "gender").children[0].innerText.trim();
                            }
                            $telerik.findControl(args.get_cell(), "rcbGender").set_text(gender);
                            if (gender == "Male")
                                gen_id = "M";
                            else if (gender == "Female")
                                gen_id = "F";
                            else
                                gen_id = "";
                            if (gen_id != "") {
                                $telerik.findControl(args.get_cell(), "rcbGender").findItemByText(gender.trim()).select();
                                // $telerik.findControl(args.get_cell(), "rcbGender").findItemByValue(gen_id.trim()).select();
                            }
                            else {
                                $telerik.findControl(args.get_cell(), "rcbGender").set_text("");
                                $telerik.findControl(args.get_cell(), "rcbGender").set_value("");
                            }
                        }

                        if (args.get_columnUniqueName() == "coverage_amt") {
                            var CvgAmt;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                CvgAmt = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "coverage_amt").children[0].children[0].innerText;
                            else
                                CvgAmt = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "coverage_amt").children[0].innerText;
                            $telerik.findControl(args.get_cell(), "rntbCvgAmt").set_value(CvgAmt);
                        }
                        if (args.get_columnUniqueName() == "effective_date") {
                            var EffDate;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                EffDate = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "effective_date").children[0].children[0].innerText.trim();
                            else
                                EffDate = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "effective_date").children[0].innerText.trim();
                            $telerik.findControl(args.get_cell(), "rdpEffDate").set_selectedDate(new Date(EffDate));
                        }

                        if (args.get_columnUniqueName() == "termination_date") {
                            var TermDate;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                TermDate = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "termination_date").children[0].children[0].innerText.trim();
                            else
                                TermDate = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "termination_date").children[0].innerText.trim();
                            if (TermDate != "")
                                $telerik.findControl(args.get_cell(), "rdpTermDate").set_selectedDate(new Date(TermDate));
                            else
                                $telerik.findControl(args.get_cell(), "rdpTermDate").set_selectedDate(null);
                        }
                        if (args.get_columnUniqueName() == "benefit_amt") {
                            var benefit_amt
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                benefit_amt = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "benefit_amt").children[0].children[0].innerText;
                            else
                                benefit_amt = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "benefit_amt").children[0].innerText;
                            $telerik.findControl(args.get_cell(), "rntbBenAmt").set_value(benefit_amt);
                        }

                        if (args.get_columnUniqueName() == "income_percentage") {
                            var IncPercent
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                IncPercent = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "income_percentage").children[0].children[0].innerText;
                            else
                                IncPercent = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "income_percentage").children[0].innerText;
                            $telerik.findControl(args.get_cell(), "rntbIncPer").set_value(IncPercent);
                        }

                        if (args.get_columnUniqueName() == "max_benefit_amt") {
                            var MaxBenAmt;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                MaxBenAmt = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "max_benefit_amt").children[0].children[0].innerText;
                            else
                                MaxBenAmt = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "max_benefit_amt").children[0].innerText;
                            $telerik.findControl(args.get_cell(), "rntbMaxBen").set_value(MaxBenAmt);
                        }
                        if (args.get_columnUniqueName() == "min_benefit_amt") {
                            var MinBenAmt;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                MinBenAmt = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "min_benefit_amt").children[0].children[0].innerText;
                            else
                                MinBenAmt = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "min_benefit_amt").children[0].innerText;
                            $telerik.findControl(args.get_cell(), "rntbMinBen").set_value(MinBenAmt);
                        }


                        if (args.get_columnUniqueName() == "volume_computation_method") {
                            var Volume;
                            var vol_id = "";
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                Volume = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "volume_computation_method").children[0].children[0].innerText.trim();
                            else
                                Volume = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "volume_computation_method").children[0].innerText.trim();

                            $telerik.findControl(args.get_cell(), "rcbVolumeComp").set_text(Volume);
                            if (Volume == "AVG")
                                vol_id = "A";
                            else if (Volume == "SUM")
                                vol_id = "S";
                            else if (Volume == "NONE")
                                vol_id = "N";
                            else
                                vol_id = "";
                            if (vol_id != "") {
                                $telerik.findControl(args.get_cell(), "rcbVolumeComp").findItemByText(Volume.trim()).select();
                                //$telerik.findControl(args.get_cell(), "rcbVolumeComp").findItemByValue(vol_id.trim()).select();
                            }
                        }

                        if (args.get_columnUniqueName() == "rounding_type") {
                            var rnd_id = "";
                            var rounding_type;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                rounding_type = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "rounding_type").children[0].children[0].innerText.trim();
                            else
                                rounding_type = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "rounding_type").children[0].innerText.trim();
                            if (rounding_type == "Round To")
                                rnd_id = "R";
                            else if (rounding_type == "Truncate To")
                                rnd_id = "T";
                            else if (rounding_type == "Next To")
                                rnd_id = "N";
                            else
                                rnd_id = "";
                            if (rnd_id != "") {
                                $telerik.findControl(args.get_cell(), "rcbRoundType").findItemByText(rounding_type.trim()).select();
                                // $telerik.findControl(args.get_cell(), "rcbRoundType").findItemByValue(rnd_id.trim()).select();
                            }
                            else {
                                $telerik.findControl(args.get_cell(), "rcbRoundType").set_text("");
                                $telerik.findControl(args.get_cell(), "rcbRoundType").set_value("");
                            }
                        }

                        if (args.get_columnUniqueName() == "rounding_factor") {
                            var rounding_factor;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                rounding_factor = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "rounding_factor").children[0].children[0].innerText;
                            else
                                rounding_factor = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "rounding_factor").children[0].innerText;
                            $telerik.findControl(args.get_cell(), "rntbRoundFac").set_value(rounding_factor);
                        }

                        if (args.get_columnUniqueName() == "annual_salary_divide_factor") {
                            var SalDivFac;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                SalDivFac = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "annual_salary_divide_factor").children[0].children[0].innerText;
                            else
                                SalDivFac = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "annual_salary_divide_factor").children[0].innerText;
                            $telerik.findControl(args.get_cell(), "rntbAnnSalDiv").set_value(SalDivFac);
                        }

                        if (args.get_columnUniqueName() == "benefit_unit") {
                            var BenUnit;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                BenUnit = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "benefit_unit").children[0].children[0].innerText;
                            else
                                BenUnit = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "benefit_unit").children[0].innerText;
                            $telerik.findControl(args.get_cell(), "rntbBenUnit").set_value(BenUnit);
                        }

                        if (args.get_columnUniqueName() == "deductible_amount") {
                            var DedAmt;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                DedAmt = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "deductible_amount").children[0].children[0].innerText;
                            else
                                DedAmt = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "deductible_amount").children[0].innerText;
                            $telerik.findControl(args.get_cell(), "rntbDedAmt").set_value(DedAmt);
                        }

                        if (args.get_columnUniqueName() == "salary_rounding_factor") {
                            var SalRoundFactor;
                            if (selectedItemToCopy.get_itemIndexHierarchical() > 0)
                                SalRoundFactor = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "salary_rounding_factor").children[0].children[0].innerText;
                            else
                                SalRoundFactor = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "salary_rounding_factor").children[0].innerText;
                            $telerik.findControl(args.get_cell(), "rntbSalRoundFac").set_value(SalRoundFactor);
                        }
                    }
                    rgPlanRates_OnGridCreated($find("<%= rgPlanRates.ClientID %>"), '');
                }


                function rgPlanRates_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "age_from" || args.get_columnUniqueName() == "age_to" ||
                            args.get_columnUniqueName() == "gender" || args.get_columnUniqueName() == "coverage_amt" ||
                            args.get_columnUniqueName() == "effective_date" || args.get_columnUniqueName() == "termination_date" ||
                             args.get_columnUniqueName() == "smoker_flag" || args.get_columnUniqueName() == "benefit_amt" ||
                             args.get_columnUniqueName() == "income_percentage" || args.get_columnUniqueName() == "max_benefit_amt" ||
                             args.get_columnUniqueName() == "min_benefit_amt" || args.get_columnUniqueName() == "VolComMethod" ||
                             args.get_columnUniqueName() == "rounding_type" || args.get_columnUniqueName() == "rounding_factor" ||
                             args.get_columnUniqueName() == "annual_salary_divide_factor" || args.get_columnUniqueName() == "benefit_unit" ||
                             args.get_columnUniqueName() == "deductible_amount" || args.get_columnUniqueName() == "salary_rounding_factor") {
                            var dataItem = args.get_row().control;
                            var pln_rte_id = dataItem.getDataKeyValue("pln_rte_id");
                            var old_age_from = dataItem.getDataKeyValue("age_from");
                            var old_age_to = dataItem.getDataKeyValue("age_to");
                            var old_gender = dataItem.getDataKeyValue("gender");
                            var old_CvgAmt = dataItem.getDataKeyValue("coverage_amt");
                            var old_effective_date = dataItem.getDataKeyValue("effective_date");
                            var old_termination_date = dataItem.getDataKeyValue("termination_date");
                            var old_smoker_flag = dataItem.getDataKeyValue("smoker_flag");
                            var old_benefit_amt = dataItem.getDataKeyValue("benefit_amt");
                            var old_IncPercent = dataItem.getDataKeyValue("income_percentage");
                            var old_MaxBenAmt = dataItem.getDataKeyValue("max_benefit_amt");
                            var old_MinBenAmt = dataItem.getDataKeyValue("min_benefit_amt");
                            var old_VolComMethod = dataItem.getDataKeyValue("volume_computation_method");
                            var old_rounding_type = dataItem.getDataKeyValue("rounding_type");
                            var old_rounding_factor = dataItem.getDataKeyValue("rounding_factor");
                            var old_AnnualSalDivFactor = dataItem.getDataKeyValue("annual_salary_divide_factor");
                            var old_BenUnit = dataItem.getDataKeyValue("benefit_unit");
                            var old_DedAmt = dataItem.getDataKeyValue("deductible_amount");
                            var old_SalRoundFactor = dataItem.getDataKeyValue("salary_rounding_factor");

                            var age_to, gender, cvgamt, eff_date, term_date, smoker_flag, benefit_amt, IncPercent, MaxBenAmt, MinBenAmt, VolComMethod,
                                rounding_type, rounding_factor, AnnualSalDivFactor, BenUnit, DedAmt, SalRoundFactor;
                            //age _from 
                            if (args.get_columnUniqueName() == "age_from") {
                                age_from = args.get_editorValue();
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";
                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));
                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage")).replace("%", "").trim();
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));
                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));

                            }

                            if (args.get_columnUniqueName() == "age_to") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = args.get_editorValue();
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";
                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));
                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage")).replace("%", "").trim();
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));
                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));

                            }

                            if (args.get_columnUniqueName() == "gender") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = args.get_editorValue();
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";

                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));
                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage")).replace("%", "").trim()
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));
                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));
                            }

                            //CvgAmt
                            if (args.get_columnUniqueName() == "coverage_amt") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";
                                cvgamt = args.get_editorValue();
                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage")).replace("%", "").trim();
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));

                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));
                            }
                            //Effective Date

                            if (args.get_columnUniqueName() == "effective_date") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";
                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));
                                eff_date = args.get_editorValue();
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage")).replace("%", "").trim();
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));
                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));
                            }


                            //Term Date

                            if (args.get_columnUniqueName() == "termination_date") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";
                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));
                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = args.get_editorValue();
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage")).replace("%", "").trim();
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));
                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));
                            }

                            //Smoker flag 
                            if (args.get_columnUniqueName() == "smoker_flag") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";
                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));
                                if (args.get_editorValue() == true)
                                    smoker_flag = "Y";
                                else
                                    smoker_flag = "N";

                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage")).replace("%", "").trim();
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));
                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));
                            }

                            // Benefit Amount 
                            if (args.get_columnUniqueName() == "benefit_amt") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";

                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));
                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = args.get_editorValue();
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage")).replace("%", "").trim();
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));
                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));
                            }

                            // Income /Volume 
                            if (args.get_columnUniqueName() == "income_percentage") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";
                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));

                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = args.get_editorValue()
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));
                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));
                            }

                            // Max Benefit Amount 
                            if (args.get_columnUniqueName() == "max_benefit_amt") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";
                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));
                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage")).replace("%", "").trim();
                                MaxBenAmt = args.get_editorValue();
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));

                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));
                            }

                            // Min Ben Amount 
                            if (args.get_columnUniqueName() == "min_benefit_amt") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";
                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));
                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage")).replace("%", "").trim();
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = args.get_editorValue();
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));
                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));
                            }

                            // Volume

                            if (args.get_columnUniqueName() == "volume_computation_method") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";
                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));
                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage"));
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = args.get_editorValue();
                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));
                            }

                            //Rounding Type
                            if (args.get_columnUniqueName() == "rounding_type") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";
                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));
                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage"));
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));

                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = args.get_editorValue();
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));
                            }

                            // Rounding Factor
                            if (args.get_columnUniqueName() == "rounding_factor") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";
                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));
                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage"));
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));

                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = args.get_editorValue();
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));
                            }

                            //  Salary Div Factor 
                            if (args.get_columnUniqueName() == "annual_salary_divide_factor") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";
                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));
                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage"));
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));
                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = args.get_editorValue();
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));
                            }

                            // Benefit Amount 
                            if (args.get_columnUniqueName() == "benefit_unit") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";
                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));
                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage"));
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));

                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = args.get_editorValue();
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));
                            }


                            // Ded Amount 
                            if (args.get_columnUniqueName() == "deductible_amount") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";
                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));
                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage"));
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));
                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = args.get_editorValue();
                                SalRoundFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "salary_rounding_factor"));
                            }


                            // Salary Rounding
                            if (args.get_columnUniqueName() == "salary_rounding_factor") {
                                age_from = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_from"));
                                age_to = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "age_to"));
                                gender = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "gender"));
                                if (gender == "Male")
                                    gender = "M";
                                else if (gender == "Female")
                                    gender = "F";
                                else
                                    gender = "";
                                cvgamt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "coverage_amt"));
                                eff_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                term_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "smoker_flag")) == true) {
                                    smoker_flag = "Y";
                                }
                                else {
                                    smoker_flag = "N";
                                }
                                benefit_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_amt"));
                                IncPercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "income_percentage"));
                                MaxBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "max_benefit_amt"));
                                MinBenAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "min_benefit_amt"));
                                VolComMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "volume_computation_method"));
                                if (VolComMethod == "AVG")
                                    VolComMethod = "A";
                                else if (VolComMethod == "SUM")
                                    VolComMethod = "S";
                                else if (VolComMethod == "NONE")
                                    VolComMethod = "N";
                                rounding_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_type"));
                                if (rounding_type == "Round To")
                                    rounding_type = "R";
                                else if (rounding_type == "Truncate To")
                                    rounding_type = "T";
                                else if (rounding_type == "Next To")
                                    rounding_type = "N";
                                rounding_factor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "rounding_factor"));
                                AnnualSalDivFactor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "annual_salary_divide_factor"));
                                BenUnit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "benefit_unit"));
                                DedAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "deductible_amount"));
                                SalRoundFactor = args.get_editorValue();
                            }
                            var rlbPlanRates = $find("<%=rlbPlanRates.ClientID %>");
                            var matchItem = rlbPlanRates.findItemByValue(pln_rte_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(age_from + "|" + age_to + "|" + gender + "|" + cvgamt + "|" + eff_date + "|" + term_date + "|" + smoker_flag + "|" + benefit_amt +
                                              "|" + IncPercent.replace("%", "").trim() + "|" + MaxBenAmt + "|" + MinBenAmt + "|" + VolComMethod + "|" + rounding_type + "|" + rounding_factor + "|" + AnnualSalDivFactor + "|" + BenUnit +
                                              "|" + DedAmt + "|" + SalRoundFactor);
                                item.set_value(pln_rte_id);
                                rlbPlanRates.trackChanges();
                                rlbPlanRates.get_items().add(item);
                                rlbPlanRates.commitChanges();

                            }
                            else {
                                if (age_from != old_age_from || age_to != old_age_to || gender != old_gender || cvgamt != old_CvgAmt ||
                                    eff_date != old_effective_date || term_date != old_termination_date || smoker_flag != old_smoker_flag ||
                                    benefit_amt != old_benefit_amt || IncPercent != old_IncPercent || MaxBenAmt != old_MaxBenAmt || MinBenAmt != old_MinBenAmt ||
                                    VolComMethod != old_VolComMethod || rounding_type != old_rounding_type || rounding_factor != old_rounding_factor ||
                                    AnnualSalDivFactor != old_AnnualSalDivFactor || BenUnit != old_benefit_amt || DedAmt != old_DedAmt || SalRoundFactor != old_SalRoundFactor) {
                                    matchItem.set_text(age_from + "|" + age_to + "|" + gender + "|" + cvgamt + "|" + eff_date + "|" + term_date + "|" + smoker_flag + "|" + benefit_amt +
                                              "|" + IncPercent.replace("%", "").trim() + "|" + MaxBenAmt + "|" + MinBenAmt + "|" + VolComMethod + "|" + rounding_type + "|" + rounding_factor + "|" + AnnualSalDivFactor + "|" + BenUnit +
                                              "|" + DedAmt + "|" + SalRoundFactor);
                                }
                                else {
                                    rlbPlanRates.trackChanges();
                                    rlbPlanRates.get_items().remove(matchItem);
                                    rlbPlanRates.commitChanges();
                                }
                            }
                        }
                    }
                }

                function rgPlanRates_OnRowDataBound(sender, args) {
                    var lblagefrom = args.get_item().findElement("lblagefrom");
                    if (args.get_dataItem()["age_from"] != null)
                        lblagefrom.innerHTML = args.get_dataItem()["age_from"];
                    else
                        lblagefrom.innerHTML = "";

                    var lblAgeTo = args.get_item().findElement("lblAgeTo");
                    if (args.get_dataItem()["age_to"] != null)
                        lblAgeTo.innerHTML = args.get_dataItem()["age_to"];
                    else
                        lblAgeTo.innerHTML = "";

                    var lblCvgAmt = args.get_item().findElement("lblCvgAmt");
                    if (args.get_dataItem()["coverage_amt"] != null)
                        lblCvgAmt.innerHTML = args.get_dataItem()["coverage_amt"];
                    else
                        lblCvgAmt.innerHTML = "";

                    var lblSalRndFac = args.get_item().findElement("lblSalRndFac");
                    if (args.get_dataItem()["salary_rounding_factor"] != null)
                        lblSalRndFac.innerHTML = args.get_dataItem()["salary_rounding_factor"];
                    else
                        lblSalRndFac.innerHTML = "";

                    var lblRteGender = args.get_item().findElement("lblRteGender");
                    if (lblRteGender != null) {
                        if (args.get_dataItem()["gender"] == "M")
                            lblRteGender.innerHTML = "Male";
                        else if (args.get_dataItem()["gender"] == "F")
                            lblRteGender.innerHTML = "Female";
                        else if (args.get_dataItem()["gender"] == null)
                            lblRteGender.innerHTML = "";
                    }

                    var cbSmokerFlag = args.get_item().findElement("cbSmokerFlag");
                    if (cbSmokerFlag != null) {
                        if (args.get_dataItem()["smoker_flag"] == "Y")
                            cbSmokerFlag.checked = true;
                        else
                            cbSmokerFlag.checked = false;
                    }
                    var lblBenAmt = args.get_item().findElement("lblBenAmt");
                    if (args.get_dataItem()["benefit_amt"] != null)
                        lblBenAmt.innerHTML = args.get_dataItem()["benefit_amt"];
                    else
                        lblBenAmt.innerHTML = "";

                    var lblDedAmt = args.get_item().findElement("lblDedAmt");
                    if (args.get_dataItem()["deductible_amount"] != null)
                        lblDedAmt.innerHTML = args.get_dataItem()["deductible_amount"];
                    else
                        lblDedAmt.innerHTML = "";

                    var lblVolume = args.get_item().findElement("lblVolume");
                    if (lblVolume != null) {
                        if (args.get_dataItem()["volume_computation_method"] == "A")
                            lblVolume.innerHTML = "AVG";
                        else if (args.get_dataItem()["volume_computation_method"] == "S")
                            lblVolume.innerHTML = "SUM";
                        else if (args.get_dataItem()["volume_computation_method"] == "N")
                            lblVolume.innerHTML = "NONE";
                    }

                    var lblRoundingTyp = args.get_item().findElement("lblRoundingTyp");
                    if (lblRoundingTyp != null) {
                        if (args.get_dataItem()["rounding_type"] == "R")
                            lblRoundingTyp.innerHTML = "Round To";
                        else if (args.get_dataItem()["rounding_type"] == "T")
                            lblRoundingTyp.innerHTML = "Truncate To";
                        else if (args.get_dataItem()["rounding_type"] == "N")
                            lblRoundingTyp.innerHTML = "Next To";
                        else if (args.get_dataItem()["rounding_type"] == null)
                            lblRoundingTyp.innerHTML = "";
                    }

                    var lblEffDate = args.get_item().findElement("lblEffDate");
                    if (args.get_dataItem()["effective_date"] != null)
                        lblEffDate.innerHTML = args.get_dataItem()["effective_date"];
                    else
                        lblEffDate.innerHTML = "";

                    var lblTermDate = args.get_item().findElement("lblTermDate");
                    if (args.get_dataItem()["termination_date"] != null)
                        lblTermDate.innerHTML = args.get_dataItem()["termination_date"];
                    else
                        lblTermDate.innerHTML = "";

                    var lblIncPercent = args.get_item().findElement("lblIncPercent");
                    if (args.get_dataItem()["income_percentage"] != null) {
                        lblIncPercent.innerHTML = args.get_dataItem()["income_percentage"];
                    }
                    else {
                        lblIncPercent.innerHTML = "";
                    }

                    var lblMaxBenAmt = args.get_item().findElement("lblMaxBenAmt");
                    if (args.get_dataItem()["max_benefit_amt"] != null)
                        lblMaxBenAmt.innerHTML = args.get_dataItem()["max_benefit_amt"];
                    else
                        lblMaxBenAmt.innerHTML = "";

                    var lblMinBenAmt = args.get_item().findElement("lblMinBenAmt");
                    if (args.get_dataItem()["min_benefit_amt"] != null)
                        lblMinBenAmt.innerHTML = args.get_dataItem()["min_benefit_amt"];
                    else
                        lblMinBenAmt.innerHTML = "";

                    var lblrndFactor = args.get_item().findElement("lblrndFactor");
                    if (args.get_dataItem()["rounding_factor"] != null)
                        lblrndFactor.innerHTML = args.get_dataItem()["rounding_factor"];
                    else
                        lblrndFactor.innerHTML = "";

                    var lblSalDivFac = args.get_item().findElement("lblSalDivFac");
                    if (args.get_dataItem()["annual_salary_divide_factor"] != null)
                        lblSalDivFac.innerHTML = args.get_dataItem()["annual_salary_divide_factor"];
                    else
                        lblSalDivFac.innerHTML = "";

                    var lblBenUnit = args.get_item().findElement("lblBenUnit");
                    if (args.get_dataItem()["benefit_unit"] != null)
                        lblBenUnit.innerHTML = args.get_dataItem()["benefit_unit"];
                    else
                        lblBenUnit.innerHTML = "";

                    if (args.get_item().findElement("DeleteColumn") != null) {
                        args.get_item().findElement("DeleteColumn").setAttribute("pln_rte_id", args.get_dataItem()["pln_rte_id"]);
                        args.get_item().findElement("DeleteColumn").setAttribute("age_from", args.get_dataItem()["age_from"]);
                        args.get_item().findElement("DeleteColumn").setAttribute("onclick", "javascript:return DeletePlanRates(this);");
                    }
                }

                function DeletePlanRates(sender, args) {
                    var pln_rte_id = sender.getAttribute("pln_rte_id");
                    var age_from = sender.getAttribute("age_from");
                    rgPlanRates = $find("<%= rgPlanRates.ClientID%>");
                    if (confirm("Are you sure you want to delete the Rate - " + age_from + "?")) {
                        if (rgPlanRates.get_batchEditingManager().hasChanges(rgPlanRates.get_masterTableView()) == false) {
                            PlanRateXML = "";
                            PlanRates_XMLForm(pln_rte_id, "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", 'DELETE');
                            PageMethods.ManagePlanRateXML("<pln_recs>" + PlanRateXML + "</pln_recs>", ManagePlanRateXMLSuccess, ManagePlanRateXMLFailure);
                        }

                        else {
                            alert("Please save or cancel the Changes");
                        }
                    }
                    return false;
                }

                function lnkPlnRteAddBtn_OnClientClick(sender) {
                    var rgFeeTypes = $find("<%= rgFeeTypes.ClientID%>").get_masterTableView();
                    if (document.getElementById("<%= hfPlnBillID.ClientID%>").value != "" && rgFeeTypes.get_dataItems().length > 0 && $find("<%= rgRepLoc.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                        var rgPlanRates = $find("<%= rgPlanRates.ClientID%>");
                        rgPlanRates.get_batchEditingManager().addNewRecord(rgPlanRates.get_masterTableView());
                        // IsInsert = true;
                    }
                    else {
                        alert("Please save Billing Info,Fee Type and Reporting Location");
                    }
                    return false;
                }

                function BindEmptyPlanRates() {
                    var rgPlanRates = $find("<%= rgPlanRates.ClientID %>").get_masterTableView();
                    rgPlanRates.set_virtualItemCount(0);
                    rgPlanRates.set_dataSource(new Array());
                    rgPlanRates.dataBind();
                    rgPlanRates_OnGridCreated($find("<%= rgPlanRates.ClientID %>"), '');
                }

                function BindPlanRates() {
                    if (CurrentAjaxControl == "") {
                        $find("<%= ralpSetupBill.ClientID %>").show("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "tblSetupBilling";
                    }
                    var rgRepLoc = $find("<%= rgRepLoc.ClientID%>").get_masterTableView();
                    var rgFeeTypes = $find("<%= rgFeeTypes.ClientID%>").get_masterTableView();
                    var masterTableView = $find("<%= rgPlanRates.ClientID%>").get_masterTableView();
                    var PlanRates_HasChanges = $find("<%=rgPlanRates.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgPlanRates.ClientID %>").get_masterTableView());
                    if (PlanRates_HasChanges == true) {
                        ClearBatchEditingChanges($find("<%= rgPlanRates.ClientID%>"));
                        DeleteNegativeIndexItem($find("<%= rgPlanRates.ClientID%>"));
                    }
                    if (document.getElementById("<%= hfPlnBillID.ClientID%>").value != "" && rgRepLoc.get_dataItems().length > 0 && rgFeeTypes.get_selectedItems().length > 0) {
                        PageMethods.GetPlanRates(document.getElementById("<%= hfPlnBillID.ClientID%>").value, rgRepLoc.get_selectedItems()[0].getDataKeyValue("rep_loc_id"), rgFeeTypes.get_selectedItems()[0].getDataKeyValue("fee_typ_id"), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetPlanRatesSuccess, GetPlanRatesFailure);
                    }
                    else {
                        $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                        CurrentAjaxControl = "";
                        BindEmptyPlanRates();
                    }
                    return false;
                }

                function imgPlnRteRefresh_OnClientClick(sender) {
                    BatchEditChanges();
                    if (IsEdit == "Y") {
                        IsEdit = "N";
                        return false;
                    }

                    var rgRepLoc = $find("<%= rgRepLoc.ClientID%>").get_masterTableView();
                    var rgFeeTypes = $find("<%= rgFeeTypes.ClientID%>").get_masterTableView();
                    var masterTableView = $find("<%= rgPlanRates.ClientID%>").get_masterTableView();
                    if (document.getElementById("<%= hfPlnBillID.ClientID%>").value != "" && rgRepLoc.get_dataItems().length > 0 && rgFeeTypes.get_selectedItems().length > 0)
                        BindPlanRates();
                    return false;
                }

                function GetPlanRatesSuccess(PlanRatesList) {
                    var rgPlanRates = $find("<%= rgPlanRates.ClientID%>").get_masterTableView();
                    if (PlanRatesList.length > 0) {
                        if (PlanRatesList[0].ErrMsg == "SUCCESS") {
                            rgPlanRates.set_virtualItemCount(PlanRatesList[0].rows_count);
                            rgPlanRates.set_dataSource(PlanRatesList);
                            rgPlanRates.dataBind();
                            rgPlanRates_OnGridCreated($find("<%= rgPlanRates.ClientID %>"), '');
                            rgPlanRates.selectItem(rgPlanRates.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(PlanRatesList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPlanRates();
                    }
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                }
                function GetPlanRatesFailure(result) {
                    $find("<%= ralpSetupBill.ClientID %>").hide("<%= tblSetupBilling.ClientID%>");
                    CurrentAjaxControl = "";
                    alert(result.get_message());
                }


                function rgPlnFeeCaption_onkeydown(sender, eve) {
                    if (document.getElementById("<%= hfBillView.ClientID%>").value != "View") {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyAllField%>') {
                            eve.preventDefault();
                            if ($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            else {
                                $find("<%=rwPlnFeeCap.ClientID%>").show();
                                $find("<%= rwPlnFeeCap.ClientID%>").set_title("Add Plan Fee Caption ");
                                $find("<%= rcbFeeCaption.ClientID %>").get_inputDomElement().focus();
                                document.getElementById("<%= hfPlnFeeCapID.ClientID%>").value = "";
                                $telerik.findControl(document, "rcbFeeCaption").set_text($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("fee_code"));
                                $telerik.findControl(document, "rcbFeeCaption").set_value($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("fee_typ_id"));
                                $telerik.findControl(document, "rtbSummCap").set_value($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("summary_caption"));
                                $telerik.findControl(document, "rtbSummOrder").set_value($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("summary_order"));
                                $telerik.findControl(document, "rtbBreakCaption").set_value($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("breakup_caption"));
                                $telerik.findControl(document, "rtbBreakupOrder").set_value($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("breakup_order"));
                                $telerik.findControl(document, "rtbVolumeCaption").set_value($find("<%= rgPlnFeeCaption.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("volume_caption"));
                                $telerik.findControl(document, "rtbVolumeOrder").set_value($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("volume_order"));
                            }
                        }
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.AddNewRecord %>') {
                            eve.preventDefault();
                            document.getElementById("<%= hfPlnFeeCapID.ClientID%>").value = "";
                            ValidatorEnable(document.getElementById("<%= rfvPlnFeeCap.ClientID %>"), true);
                            $telerik.findControl(document, "rcbFeeCaption").enable();
                            $telerik.findControl(document, "rcbFeeCaption").set_text("");
                            $telerik.findControl(document, "rcbFeeCaption").set_value("");
                            $telerik.findControl(document, "rcbFeeCaption").clearItems();
                            $telerik.findControl(document, "rtbSummCap").set_value("");
                            $telerik.findControl(document, "rtbSummOrder").set_value("0");
                            $telerik.findControl(document, "rtbBreakCaption").set_value("");
                            $telerik.findControl(document, "rtbBreakupOrder").set_value("0");
                            $telerik.findControl(document, "rtbVolumeCaption").set_value("");
                            $telerik.findControl(document, "rtbVolumeOrder").set_value("0");
                            $find("<%= rwPlnFeeCap.ClientID%>").set_title("Add Plan Fee Caption");
                            $find("<%= rwPlnFeeCap.ClientID%>").show();
                            $telerik.findControl(document, "rcbFeeCaption").get_inputDomElement().focus();


                        }
                    }
                }
                // For F3 Option -- Begin 
                function rcbFeeCaption_onkeydown(sender, eve) {
                    if (eve.keyCode == '<%=Resources.ShortCutKeys.CopyField %>') {
                        if ($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems()[0] == undefined) {
                            alert("No selected record to copy value from");
                            return false;
                        }
                        sender.control.clearSelection();
                        sender.control.get_items().clear();
                        if ($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("fee_typ_id") != null) {
                            sender.control.set_text($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("fee_code"));
                            sender.control.set_value($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("fee_typ_id"));
                            $find(sender.id.replace("rcbFeeCaption", "rtbSummCap")).set_value($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("summary_caption"));
                            $find(sender.id.replace("rcbFeeCaption", "rtbBreakCaption")).set_value($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("breakup_caption"));
                            $find(sender.id.replace("rcbFeeCaption", "rtbVolumeCaption")).set_value($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("volume_caption"));

                        }
                        else {
                            $find(sender.id.replace("rcbFeeCaption", "rtbSummCap")).set_value("");
                            $find(sender.id.replace("rcbFeeCaption", "rtbBreakCaption")).set_value("");
                            $find(sender.id.replace("rcbFeeCaption", "rtbVolumeCaption")).set_value("");


                        }
                        eve.preventDefault();
                    }

                }

                function rtbBreakupOrder_onkeydown(sender, eve) {
                    if (eve.keyCode == '<%=Resources.ShortCutKeys.CopyField %>') {
                        sender.control.set_value($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("breakup_order"));
                        eve.preventDefault();
                    }

                }

                function rtbVolumeOrder_onkeydown(sender, eve) {
                    if (eve.keyCode == '<%=Resources.ShortCutKeys.CopyField %>') {
                        sender.control.set_value($find("<%=rgPlnFeeCaption.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("volume_order"));
                        eve.preventDefault();
                    }
                }
                //---F3 Option - End

                function rpbPlan_OnClientItemCollapse(sender, args) {
                    var rgPlanMasterTableView = $find("rpbPlan_i0_rgPlan").get_masterTableView();
                    if (rgPlanMasterTableView.get_selectedItems().length != 0) {
                        var Type = rgPlanMasterTableView.getCellByColumnUniqueName(rgPlanMasterTableView.get_selectedItems()[0], "pln_typ_code").innerText.toString().trim();
                        var PlanNum = rgPlanMasterTableView.getCellByColumnUniqueName(rgPlanMasterTableView.get_selectedItems()[0], "pln_num").innerText.toString().trim();
                        var FundType = rgPlanMasterTableView.getCellByColumnUniqueName(rgPlanMasterTableView.get_selectedItems()[0], "pln_fnd_typ_code").innerText.toString().trim();
                        var EffDate = rgPlanMasterTableView.getCellByColumnUniqueName(rgPlanMasterTableView.get_selectedItems()[0], "effective_date").innerText.toString().trim();
                        var TermDate = rgPlanMasterTableView.getCellByColumnUniqueName(rgPlanMasterTableView.get_selectedItems()[0], "termination_date").innerText.toString().trim();
                        args.get_item().set_text("Plan - Type: " + Type + ", PlanNum: " + PlanNum + ", FundType: " + FundType + ", Eff Date - Term Date: " + EffDate + " - " + TermDate);
                    }
                    document.getElementById("<%= rpbPlan.ClientID %>").getElementsByTagName("a")[0].style.display = "";
                }


                function rpbPlan_OnClientItemExpand(sender, args) {
                    document.getElementById("<%= hfPlanPanelIsExpand.ClientID %>").value = "Y";
                    document.getElementById("<%= rpbPlan.ClientID %>").getElementsByTagName("a")[0].style.display = "none";
                }

                function rpbPlan_OnClientItemAnimationEnd(sender, args) {
                    if (sender.get_items().getItem(0)._expanded == true) {
                        rgPlan_OnGridCreated($find("<%= rgPlan.ClientID %>"), '');
                    }
                }
                function rpbPlan_OnClientLoad(sender, args) {
                    if (document.getElementById("<%=hfPlanPanelIsExpand.ClientID%>").value = "Y") {
                        document.getElementById("<%= rpbPlan.ClientID %>").getElementsByTagName("a")[0].style.display = "none";
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <asp:HiddenField ID="hfGroupId" runat="server" />
        <asp:HiddenField ID="hfPlnBillID" runat="server" />
        <asp:HiddenField ID="hfPlnFeeID" runat="server" />
        <asp:HiddenField ID="hfPlnRteID" runat="server" />
        <asp:HiddenField ID="hfPlnFeeCapID" runat="server" />
        <asp:HiddenField ID="hfRteID" runat="server" />
        <asp:HiddenField ID="hfPlnCvgID" runat="server" />
        <asp:HiddenField ID="hfplnfeeIdDEL" runat="server" />
        <asp:HiddenField ID="hfPlanPanelIsExpand" runat="server" />
        <asp:HiddenField ID="hfBillView" runat="server" />
        <table id="tblSetupBilling" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="padding-left: 12px" valign="top">
                                <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Groups" OnClientClick="return rbFind_OnClientClicked(this);" />
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                            </td>
                            <td valign="top" width="160px">
                                <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                    TabIndex="1" Width="150px" DropDownWidth="400px" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="rcbCombo_OnClientKeyPressing" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcb_OnClientItemsRequested" EnableTextSelection="true" OnClientDropDownOpening ="rcbGroup_OnClientDropDownOpening"
                                    OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" AutoPostBack="false"
                                    EnableLoadOnDemand="true" HighlightTemplatedItems="true" MarkFirstMatch="true"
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
                            <td valign="top" width="43px">
                                <asp:Label ID="lblGrpName" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" Width="300px" ReadOnly="true"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbCopyPlan" runat="server" ToolTip="Enter value for Copy Plan"
                                    OnClientClicking="rbCopyPlan_OnClientClicking" OnClientClicked="rbCopyPlan_OnClientClicked"
                                    AutoPostBack="false" Text="Copy Plan">
                                </telerik:RadButton>
                            </td>
                            <td>
                                <uc:ucsearchgroup id="ucSearchGroup" runat="server" />
                            </td>
                        </tr>
                    </table>
                    <table width="100%">
                        <tr>
                            <td>
                                <telerik:RadPanelBar ID="rpbPlan" runat="server" OnClientItemCollapse="rpbPlan_OnClientItemCollapse"
                                    Width="100%" ExpandMode="SingleExpandedItem" OnClientItemExpand="rpbPlan_OnClientItemExpand"
                                    OnClientItemAnimationEnd="rpbPlan_OnClientItemAnimationEnd" OnClientLoad="rpbPlan_OnClientLoad">
                                    <Items>
                                        <telerik:RadPanelItem runat="server" Expanded="true" Value="PLAN" ToolTip="Expand"
                                            PostBack="false" Text="Plan" Font-Bold="true">
                                            <ContentTemplate>
                                                <table id="tbPlan" runat="server" width="100%" style="table-layout: fixed;">
                                                    <tr>
                                                        <td>
                                                            <telerik:RadGrid ID="rgPlan" runat="server" GroupPanelPosition="Top" AllowPaging="true"
                                                                PagerStyle-AlwaysVisible="true" PageSize="50" ResolvedRenderMode="Classic" AllowSorting="True"
                                                                Width="100%" AllowFilteringByColumn="true">
                                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                                <KeyboardNavigationSettings EnableKeyboardShortcuts="true"  />
                                                                    <ClientEvents OnGridCreated="rgPlan_OnGridCreated" OnCommand="rgPlan_OnCommand" OnRowSelected="rgPlan_OnRowSelected"
                                                                        OnRowSelecting="OnRowSelecting" OnRowDeselecting="OnRowSelecting" />
                                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                                    <Selecting AllowRowSelect="true" />
                                                                </ClientSettings>
                                                                <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="Top" AutoGenerateColumns="False"
                                                                    ClientDataKeyNames="pln_id,effective_date" ItemStyle-VerticalAlign="Top" Width="100%">
                                                                    <CommandItemSettings AddNewRecordText="" />
                                                                    <CommandItemTemplate>
                                                                        <table width="100%">
                                                                            <tr>
                                                                                <td style="width: 100px">
                                                                                    <asp:Label ID="lblPlnTit" runat="server" Text="Plans" SkinID="NoBold"></asp:Label>
                                                                                </td>
                                                                                <td align="right" style="white-space: nowrap">
                                                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                                        CommandName="ClearFilter" OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                                                    </asp:LinkButton>
                                                                                </td>
                                                                                <td align="right" style="white-space: nowrap; width: 63px">
                                                                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                                        CommandName="ShowFilter" OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                                                                    </asp:LinkButton>
                                                                                </td>
                                                                                <td align="right" style="white-space: nowrap; width: 25px">
                                                                                    <asp:ImageButton ID="imgCollapse" runat="server" ToolTip="Collapse" ImageUrl="~/Picture/Collapse.gif"
                                                                                        OnClientClick="return LnkCollapse_OnClientClick(this)" Width="15px" Height="15px" />
                                                                                </td>
                                                                                <td align="right" width="25px" style="white-space: nowrap">
                                                                                    <asp:ImageButton ID="imgPlnRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgPlnRefresh_OnClientClick(this);" />
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </CommandItemTemplate>
                                                                    <Columns>
                                                                        <telerik:GridBoundColumn DataField="pln_typ_code" FilterControlAltText="Filter pln_typ_code column"
                                                                            HeaderText="Type" SortExpression="pln_typ_code" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                                            UniqueName="pln_typ_code">
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                                Width="70px" />
                                                                        </telerik:GridBoundColumn>
                                                                        <telerik:GridBoundColumn DataField="pln_num" FilterControlAltText="Filter pln_num column"
                                                                            FilterControlWidth="70%" HeaderText="Plan Num" SortExpression="pln_num" UniqueName="pln_num"
                                                                            AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top">
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70px" />
                                                                        </telerik:GridBoundColumn>
                                                                        <telerik:GridBoundColumn DataField="pln_fnd_typ_code" FilterControlAltText="Filter pln_fnd_typ_code column"
                                                                            HeaderText="Fund Type" AutoPostBackOnFilter="true" SortExpression="pln_fnd_typ_code"
                                                                            FilterControlWidth="70%" UniqueName="pln_fnd_typ_code" ItemStyle-VerticalAlign="Top">
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                                Width="70px" />
                                                                        </telerik:GridBoundColumn>
                                                                        <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                                            FilterControlWidth="70%" HeaderText="Description" SortExpression="description"
                                                                            UniqueName="description" AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top">
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="140px" />
                                                                        </telerik:GridBoundColumn>
                                                                        <telerik:GridDateTimeColumn DataField="effective_date" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                            FilterControlWidth="70%" HeaderStyle-Width="70px" DataType="System.DateTime"
                                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                                            SortExpression="effective_date" FilterDateFormat="MM-dd-yyyy" UniqueName="effective_date"
                                                                            ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="70px"
                                                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                                            ItemStyle-Wrap="false">
                                                                        </telerik:GridDateTimeColumn>
                                                                        <telerik:GridDateTimeColumn DataField="termination_date" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                            FilterControlWidth="70%" HeaderStyle-Width="70px" DataType="System.DateTime"
                                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                                            SortExpression="termination_date" FilterDateFormat="MM-dd-yyyy" UniqueName="termination_date"
                                                                            ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="70px"
                                                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                                            ItemStyle-Wrap="false">
                                                                        </telerik:GridDateTimeColumn>
                                                                    </Columns>
                                                                </MasterTableView>
                                                            </telerik:RadGrid>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ContentTemplate>
                                        </telerik:RadPanelItem>
                                    </Items>
                                </telerik:RadPanelBar>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top">
                                <telerik:RadTabStrip ID="rtsSetupBill" runat="server" MultiPageID="rmpSetupBill"
                                    SelectedIndex="0" AutoPostBack="false" OnClientTabSelected="rtsSetupBill_OnClientTabSelected"
                                    OnClientTabSelecting="rtsSetupBill_OnClientTabSelecting">
                                    <Tabs>
                                        <telerik:RadTab Text="Billing Info" runat="server" PageViewID="rpvBillingInfo" Value="BILLINGINFO"
                                            Selected="true">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Fee Types" runat="server" PageViewID="rpvFeeTypes" Value="FEETYPE">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Rates" runat="server" PageViewID="rpvRates" Value="RATES">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Coverages" runat="server" PageViewID="rpvCoverage" Value="COVERAGE">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Plan Fee Captions" runat="server" PageViewID="rpvPlanFeeCaptions"
                                            Value="PLANFEECAPTIONS">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Coverage Fee Captions" runat="server" PageViewID="rpvCvgFeeCaptions"
                                            Value="COVERAGEFEECAPTIONS">
                                        </telerik:RadTab>
                                    </Tabs>
                                </telerik:RadTabStrip>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadMultiPage ID="rmpSetupBill" runat="server" SelectedIndex="0">
                                    <telerik:RadPageView ID="rpvBillingInfo" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <fieldset>
                                                        <legend>
                                                            <asp:Label ID="lblBillingInfoTit" runat="server"></asp:Label>
                                                        </legend>
                                                        <table>
                                                            <tr>
                                                                <td style="padding-left: 10px; padding-top: 15px;" valign="top">
                                                                    <asp:Label ID="lblDOBilling" runat="server" Text="Day Of Billing"  Width="120px"></asp:Label>
                                                                    <telerik:RadNumericTextBox ID="rntbDOBilling" runat="server" Width="50px" TabIndex="50"
                                                                        NumberFormat-DecimalDigits="0" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="2">
                                                                    </telerik:RadNumericTextBox>
                                                                    <asp:Label ID="lblDOBStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </td>
                                                                <td style="padding-left: 50px; padding-top: 15px;" valign="top">
                                                                    <asp:Label ID="lblInvoiceDay" runat="server" Text="Invoice Day" Width="120px"></asp:Label>
                                                                    <telerik:RadNumericTextBox ID="rtbInvoiceDay" runat="server" Width="50px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                        TabIndex="51" NumberFormat-DecimalDigits="0" MaxLength="2">
                                                                    </telerik:RadNumericTextBox>
                                                                    <asp:Label ID="lblInvoiceStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td style="padding-left: 133px;" valign="top">
                                                                    <asp:RequiredFieldValidator ID="rfvDOBill" ControlToValidate="rntbDOBilling" runat="server"
                                                                        Display="Dynamic" ErrorMessage="Please enter Day of Billing" ValidationGroup="validateBillInfo"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </td>
                                                                <td style="padding-left: 173px;" valign="top">
                                                                    <asp:RequiredFieldValidator ID="rfvInvoiceDay" ControlToValidate="rtbInvoiceDay"
                                                                        runat="server" Display="Dynamic" ErrorMessage="Please enter Invoice Day" ValidationGroup="validateBillInfo"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td style="padding-left: 10px; padding-top: 10px;" valign="top">
                                                                    <asp:Label ID="lblBillCycle" runat="server" Text="Bill Cycle" Width="120px"></asp:Label>
                                                                    <telerik:RadComboBox ID="rcbBillCyle" runat="server" AutoPostBack="false" MarkFirstMatch="true"
                                                                        DataTextField="bil_cyl_type" DataValueField="bil_cyl_id" EnableLoadOnDemand="true"
                                                                        HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select"
                                                                        OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientKeyPressing="rcbCombo_OnClientKeyPressing"
                                                                        TabIndex="52">
                                                                        <WebServiceSettings Path="SetupBilling.aspx" Method="GetBillCycle">
                                                                        </WebServiceSettings>
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblBillCycleStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </td>
                                                                <td style="padding-left: 50px; padding-top: 10px;" valign="top">
                                                                    <asp:Label ID="lblAgeDetAt" runat="server" Text="Age Determine at" Width="120px"></asp:Label>
                                                                    <telerik:RadComboBox ID="rcbAgeDetAt" runat="server" AutoPostBack="false" TabIndex="53"
                                                                        MarkFirstMatch="true" Filter="StartsWith" OnClientKeyPressing="rcbCombo_OnClientKeyPressing"
                                                                        EmptyMessage=" ">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem Text="Plan Renewal Date" Value="P" />
                                                                            <telerik:RadComboBoxItem Text="Billing Date" Value="B" />
                                                                            <telerik:RadComboBoxItem Text="Age During Plan Year" Value="Y" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblAgeDetStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td style="padding-left: 133px;" valign="top">
                                                                    <asp:RequiredFieldValidator ID="rfvBillCycle" ControlToValidate="rcbBillCyle" runat="server"
                                                                        ValidationGroup="validateBillInfo" Display="Dynamic" ErrorMessage="Please select Bill Cycle"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </td>
                                                                <td style="padding-left: 173px;" valign="top">
                                                                    <asp:RequiredFieldValidator ID="rfvAgeDetAt" ControlToValidate="rcbAgeDetAt" runat="server"
                                                                        ValidationGroup="validateBillInfo" Display="Dynamic" ErrorMessage="Please select Age Determine at"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td style="padding-left: 10px; padding-top: 10px;" valign="top">
                                                                    <asp:Label ID="lblOrigRenDate" runat="server" Text="Orig Renewal Date" Width="120px"></asp:Label>
                                                                    <telerik:RadDatePicker ID="rdpOrigRenDate" runat="server" Width="120px">
                                                                        <DateInput ID="diOrigRenDate" runat="server" TabIndex="54" DateFormat="MM-dd-yyyy">
                                                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                        </DateInput>
                                                                    </telerik:RadDatePicker>
                                                                </td>
                                                                <td style="padding-left: 50px; padding-top: 10px;" valign="top">
                                                                    <asp:Label ID="lblPayTerm" runat="server" Text="Payment Term" Width="120px"></asp:Label>
                                                                    <telerik:RadComboBox ID="rcbPayTerm" runat="server" AutoPostBack="false" OnClientKeyPressing="rcbCombo_OnClientKeyPressing"
                                                                        MarkFirstMatch="true" DataTextField="pay_trm_code" DataValueField="pay_trm_id"
                                                                        EmptyMessage="Select" TabIndex="55" EnableLoadOnDemand="true" HighlightTemplatedItems="true"
                                                                        OnClientItemsRequested="rcb_OnClientItemsRequested" ChangeTextOnKeyBoardNavigation="true">
                                                                        <WebServiceSettings Path="SetupBilling.aspx" Method="GetPayTerm">
                                                                        </WebServiceSettings>
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblPayTermStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td style="padding-left: 133px;">
                                                                </td>
                                                                <td style="padding-left: 173px;" valign="top">
                                                                    <asp:RequiredFieldValidator ID="rfvPayTerm" ControlToValidate="rcbPayTerm" runat="server"
                                                                        ValidationGroup="validateBillInfo" Display="Dynamic" ErrorMessage="Please select Payment Term"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td colspan="2" style="padding-left: 6px; padding-top: 10px;" valign="top">
                                                                    <asp:CheckBox ID="cbProrate" runat="server" Text="Prorate for New Employees?" TabIndex="56" />
                                                                </td>
                                                            </tr>
                                                            <tr align="center">
                                                                <td valign="top" colspan="2" style="padding-left: 6px; padding-top: 20px;">
                                                                    <asp:ImageButton ID="imgBtnSave" runat="server" CommandName="Update" ToolTip="Save"
                                                                        OnClientClick="return imgBtnSave_OnClientClick(this);" ImageUrl="~/Picture/Update.gif"
                                                                        TabIndex="70" />
                                                                    <asp:ImageButton ID="imgBtnCancel" runat="server" OnClientClick="return imgBtnCancel_OnClientClick(this);"
                                                                        ToolTip="Cancel" ImageUrl="~/Picture/Cancel.gif" TabIndex="71" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </fieldset>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvFeeTypes" runat="server">
                                        <table id="tblFeeTypes" runat="server" width="100%" style="table-layout: fixed;">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgPlanFeeTypes" runat="server" AllowSorting="True" GroupPanelPosition="Top"
                                                        onkeydown="rgPlanFeeTypes_onkeydown(this,event);" ResolvedRenderMode="Classic" PageSize="200"
                                                        AllowFilteringByColumn="true">
                                                        <ClientSettings EnablePostBackOnRowClick="false" >
                                                            <ClientEvents OnGridCreated="rgPlanFeeTypes_OnGridCreated" OnRowDataBound="rgPlanFeeTypes_OnRowDataBound"
                                                                OnBatchEditClosed="rgPlanFeeTypes_OnBatchEditClosed" OnBatchEditCellValueChanged="rgPlanFeeTypes_OnBatchEditCellValueChanged"
                                                                OnBatchEditOpening="rgPlanFeeTypes_OnBatchEditOpening" OnBatchEditOpened="rgPlanFeeTypes_OnBatchEditOpened"
                                                                OnCommand="rgPlanFeeTypes_OnCommand" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                            <Selecting AllowRowSelect="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" EditMode="Batch" CommandItemDisplay="Top"
                                                            AllowSorting="true" ClientDataKeyNames="pln_fee_id,fee_typ_id,fee_code,description,receivable_flag,collect_clm_rsv_flag,claim_reserve_flag,payable_to_carrier_flag,exclude_cobra_participant_flag"
                                                            AllowMultiColumnSorting="true">
                                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                                            <CommandItemTemplate>
                                                                <table id="tblCIT" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Fee Types" CommandName="InitInsert" OnClientClick="return NewFeeType_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="width: 57px; white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Fee Types" CommandName="InitInsert"
                                                                                ToolTip="Add Fee Types" SkinID="NoBold" OnClientClick="return NewFeeType_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="ibFeeTypeSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                                OnClientClick="return ibFeeTypeSaveChanges_OnClientClick(this);" ToolTip="Save Changes" />
                                                                        </td>
                                                                        <td style="width: 75px; white-space: nowrap">
                                                                            <asp:LinkButton ID="lbFeeTypeSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibFeeTypeSaveChanges_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="ibFeeTypeCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                                OnClientClick=" return ibFeeTypeCancelChanges_OnClientClick(this);" ToolTip="Cancel changes" />
                                                                        </td>
                                                                        <td align="left" style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lbFeeTypeCancelChanges" runat="server" Text="Cancel Changes"
                                                                                OnClientClick="return ibFeeTypeCancelChanges_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px">
                                                                            <asp:LinkButton ID="lnkFeeClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                                CommandName="ClearFilter" OnClientClick="return lnkFeeClearFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px">
                                                                            <asp:LinkButton ID="lnkFeeShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                                CommandName="ShowFilter" OnClientClick="return lnkFeeShowHideFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 25px">
                                                                            <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                                                ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                                        </td>
                                                                        <td align="right" width="30px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridTemplateColumn DataField="fee_code" FilterControlAltText="Filter fee_code column"
                                                                    CurrentFilterFunction="StartsWith" HeaderText="Code" SortExpression="fee_code"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="fee_code" ItemStyle-VerticalAlign="Top">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbFeeTypes" runat="server" Width="100px" EmptyMessage=""
                                                                            AppendDataBoundItems="true" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                                            onkeydown="rcbFeeTypes_onkeydown(this,event);" DropDownWidth="600px" EnableLoadOnDemand="true"
                                                                            MarkFirstMatch="true" OnClientItemsRequesting="rcbFeeTypes_OnClientItemsRequesting"
                                                                            Filter="StartsWith" OnClientKeyPressing="rcbCombo_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                                            OnClientDropDownClosed="rcbFeeTypes_OnClientDropDownClosed" TabIndex="162" HighlightTemplatedItems="true">
                                                                            <HeaderTemplate>
                                                                                <table width="420px">
                                                                                    <tr>
                                                                                        <td align="left" width="100px">
                                                                                            <asp:Label ID="lblCodeHdr" runat="server" Text="Code"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left">
                                                                                            <asp:Label ID="lblDescHdr" runat="server" Text="Description"></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </HeaderTemplate>
                                                                            <ClientItemTemplate>
                                                                    <table width="420px">
                                                                        <tr>
                                                                            <td align="left" width="100px">
                                                                                #= Text#
                                                                            </td>
                                                                            <td align="left" >
                                                                                #= Attributes.description#
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                            </ClientItemTemplate>
                                                                            <WebServiceSettings Path="SetupBilling.aspx" Method="GetFeeTypes">
                                                                            </WebServiceSettings>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblFeeTypeStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvFeeType" runat="server" ControlToValidate="rcbFeeTypes"
                                                                            Font-Size="Smaller" ErrorMessage="Please select Code" ForeColor="Red" ValidationGroup="ValidatePlanFeeType"
                                                                            Font-Bold="false" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblfeecode" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="fee_typ_id" FilterControlAltText="Filter fee_typ_id column"
                                                                    HeaderText="" UniqueName="fee_typ_id">
                                                                    <EditItemTemplate>
                                                                        <asp:HiddenField ID="hfFeeTypID" runat="server" />
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblfeetypID" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="description" FilterControlAltText="Filter description column"
                                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%" HeaderText="Description"
                                                                    SortExpression="description" UniqueName="description" AutoPostBackOnFilter="true"
                                                                    ItemStyle-VerticalAlign="Top">
                                                                    <EditItemTemplate>
                                                                        <asp:Label SkinID="NoBold" ID="lblFeeTypeDesc" runat="server" Width="80%">
                                                                        </asp:Label>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblFeeTypeDesc" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="250px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="receivable_flag" FilterControlAltText="Filter receivable_flag column"
                                                                    HeaderText="Receivable?" SortExpression="receivable_flag" UniqueName="receivable_flag"
                                                                    AutoPostBackOnFilter="true">
                                                                    <EditItemTemplate>
                                                                        <asp:CheckBox ID="cbReceivable" runat="server" CssClass="SmallCheckbox" TabIndex="163"/>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbReceivable" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                                    </ItemTemplate>
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbReceFlag" runat="server" Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("receivable_flag").CurrentFilterValue %>'
                                                                             Filter ="StartsWith" MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbReceFlag_OnClientSelectedIndexChanged">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbReceFlag" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbReceFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("receivable_flag", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("receivable_flag", args.get_item().get_value(), "EqualTo");
                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="collect_clm_rsv_flag" FilterControlAltText="Filter collect_clm_rsv_flag column"
                                                                    HeaderText="Collect & Deposit?" SortExpression="collect_clm_rsv_flag" UniqueName="collect_clm_rsv_flag"
                                                                    AutoPostBackOnFilter="true">
                                                                    <EditItemTemplate>
                                                                        <asp:CheckBox ID="cbCollectDep" runat="server" CssClass="SmallCheckbox" TabIndex="164"  />
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbCollectDep" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                                    </ItemTemplate>
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbCollDepFlag" runat="server" Width="60px" MarkFirstMatch="true" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("collect_clm_rsv_flag").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbCollDepFlag_OnClientSelectedIndexChanged">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbCollDepFlag" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbCollDepFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("collect_clm_rsv_flag", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("collect_clm_rsv_flag", args.get_item().get_value(), "EqualTo");
                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="claim_reserve_flag" FilterControlAltText="Filter claim_reserve_flag column"
                                                                    AutoPostBackOnFilter="true" HeaderText="Claim Reserve?" SortExpression="claim_reserve_flag"
                                                                    UniqueName="claim_reserve_flag">
                                                                    <EditItemTemplate>
                                                                        <asp:CheckBox ID="cbClaimReserve" runat="server" CssClass="SmallCheckbox" TabIndex="165" />
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbClaimReserve" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                                    </ItemTemplate>
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbClmResFlag" runat="server" Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("claim_reserve_flag").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbClmResFlag_OnClientSelectedIndexChanged">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbClmResFlag" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbClmResFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("claim_reserve_flag", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("claim_reserve_flag", args.get_item().get_value(), "EqualTo");
                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="payable_to_carrier_flag" FilterControlAltText="Filter payable_to_carrier_flag column"
                                                                    AutoPostBackOnFilter="true" HeaderText="Pay to Carrier?" SortExpression="payable_to_carrier_flag"
                                                                    UniqueName="payable_to_carrier_flag">
                                                                    <EditItemTemplate>
                                                                        <asp:CheckBox ID="cbPayToCarrier" runat="server" TabIndex="166" CssClass="SmallCheckbox" />
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbPayToCarrier" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                                    </ItemTemplate>
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbPayCarFlag" runat="server" Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("payable_to_carrier_flag").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbPayCarFlag_OnClientSelectedIndexChanged">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbPayCarFlag" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbPayCarFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("payable_to_carrier_flag", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("payable_to_carrier_flag", args.get_item().get_value(), "EqualTo");
                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="exclude_cobra_participant_flag" FilterControlAltText="Filter exclude_cobra_participant_flag column"
                                                                    HeaderText="Excl COBRA Members?" SortExpression="exclude_cobra_participant_flag"
                                                                    UniqueName="exclude_cobra_participant_flag">
                                                                    <EditItemTemplate>
                                                                        <asp:CheckBox ID="cbExcCobra" runat="server" TabIndex="167" CssClass="SmallCheckbox" />
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbExcCobra" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                                    </ItemTemplate>
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbExcCobraFlag" runat="server" Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("exclude_cobra_participant_flag").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbExcCobraFlag_OnClientSelectedIndexChanged">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbExcCobraFlag" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbExcCobraFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("exclude_cobra_participant_flag", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("exclude_cobra_participant_flag", args.get_item().get_value(), "EqualTo");
                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                    UniqueName="DeleteColumn">
                                                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="45px" VerticalAlign="Top" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <telerik:RadListBox ID="rlbPlanFeeTypes" runat="server" Style="display: none;">
                                                    </telerik:RadListBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvRates" runat="server">
                                        <table id="tblRates" runat="server" style="table-layout: fixed; width: 100%">
                                            <tr>
                                                <td valign="top" style="width: 50%">
                                                    <telerik:RadGrid ID="rgRepLoc" runat="server" AllowFilteringByColumn="True" AllowSorting="True"
                                                        GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                                        <ClientSettings EnablePostBackOnRowClick="false">
                                                            <ClientEvents OnGridCreated="rgRepLoc_OnGridCreated" OnCommand="rgRepLoc_OnCommand"
                                                                OnRowSelecting="OnRowSelecting" OnRowDeselecting="OnRowSelecting" OnRowSelected="rgFeeTypes_OnRowSelected" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                            <Selecting AllowRowSelect="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AllowFilteringByColumn="true" AllowMultiColumnSorting="true" AutoGenerateColumns="False"
                                                            ClientDataKeyNames="rep_loc_id" AllowSorting="true" CommandItemDisplay="Top">
                                                            <CommandItemTemplate>
                                                                <table id="tblRepLocCIT" runat="server" width="100%">
                                                                    <tr>
                                                                        <td align="right" style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkRepClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                                CommandName="ClearFilter" OnClientClick="return lnkRepClearFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="65px" style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkRepShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                                CommandName="ShowFilter" OnClientClick="return lnkRepShowHideFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="30px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRepRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRepRefresh_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridBoundColumn DataField="rep_loc_code" FilterControlAltText="Filter rep_loc_code column"
                                                                    HeaderText="Location" SortExpression="rep_loc_code" UniqueName="rep_loc_code"
                                                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                                    FilterControlWidth="70%">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="22%" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="22%" Wrap="True" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                                    HeaderText="Description" SortExpression="description" UniqueName="description"
                                                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                                    FilterControlWidth="70%">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="78%" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="78%" Wrap="True" />
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                                <td valign="top" style="width: 50%">
                                                    <telerik:RadGrid ID="rgFeeTypes" runat="server" AllowSorting="True" GroupPanelPosition="Top"
                                                        AllowFilteringByColumn="true" ResolvedRenderMode="Classic">
                                                        <ClientSettings EnablePostBackOnRowClick="false">
                                                            <ClientEvents OnGridCreated="rgFeeTypes_OnGridCreated" OnCommand="rgFeeTypes_OnCommand"
                                                                OnRowSelecting="OnRowSelecting" OnRowDeselecting="OnRowSelecting" OnRowDataBound="rgFeeTypes_OnRowDataBound"
                                                                OnRowSelected="rgFeeTypes_OnRowSelected" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                            <Selecting AllowRowSelect="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                            ClientDataKeyNames="fee_typ_id" AllowFilteringByColumn="true" DataKeyNames="fee_typ_id">
                                                            <CommandItemTemplate>
                                                                <table id="tblFeeTypeCIT" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="white-space: nowrap" align="right">
                                                                            <asp:LinkButton ID="lnkRteFeeClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                                CommandName="ClearFilter" OnClientClick="return lnkRteFeeClearFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="left" width="60px" style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkRteFeeShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                                CommandName="ShowFilter" OnClientClick="return lnkRteFeeShowHideFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="30px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRteFeeRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRteFeeRefresh_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridBoundColumn DataField="fee_code" FilterControlAltText="Filter fee_code column"
                                                                    HeaderText="Fee Type" SortExpression="fee_code" UniqueName="fee_code" AllowFiltering="true"
                                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="20%" Wrap="True" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                                    HeaderText="Description" SortExpression="description" UniqueName="description"
                                                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                                    FilterControlWidth="70%">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="59%" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="59%" Wrap="True" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridTemplateColumn DataField="apply_per" FilterControlAltText="Filter apply_per column"
                                                                    HeaderText="Level" SortExpression="apply_per" UniqueName="apply_per" FilterControlWidth="70%"
                                                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblAppPer" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbLevel" runat="server" Width="90px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("apply_per").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbLevel_OnClientSelectedIndexChanged">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="EMPLOYEE " Value="E" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="PLAN" Value="P" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="MEMBER" Value="M" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbLevel" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbLevel_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("apply_per", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("apply_per", args.get_item().get_value(), "EqualTo");
                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="100px" />
                                                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="True" Width="100px" Font-Bold="false" />
                                                                </telerik:GridTemplateColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td colspan="2">
                                                    <telerik:RadGrid ID="rgPlanRates" runat="server"  AllowFilteringByColumn="true" onkeyDown="return gridonkeyDown(this,event);" 
                                                        AllowSorting="True"  GroupPanelPosition="Top" ResolvedRenderMode="Classic" PageSize="200" Width="100%" AutoGenerateColumns="false" >
                                                        <ValidationSettings ValidationGroup="ValidatePlanRate" EnableValidation="true" />
                                                        <ClientSettings  EnablePostBackOnRowClick="false" >
                                                            <ClientEvents OnGridCreated="rgPlanRates_OnGridCreated" OnCommand="rgPlanRates_OnCommand"
                                                                OnBatchEditCellValueChanged="rgPlanRates_OnBatchEditCellValueChanged" OnBatchEditOpening="rgPlanRates_OnBatchEditOpening" 
                                                                OnBatchEditOpened="rgPlanRates_OnBatchEditOpened" OnRowDataBound="rgPlanRates_OnRowDataBound"
                                                                OnBatchEditClosed="rgPlanRates_OnBatchEditClosed" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True"/>
                                                            <Selecting AllowRowSelect="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top"  
                                                            EditMode="Batch" ClientDataKeyNames="age_from,age_to,gender,coverage_amt,effective_date,termination_date,smoker_flag,benefit_amt,income_percentage,max_benefit_amt,min_benefit_amt,volume_computation_method,rounding_type,rounding_factor,annual_salary_divide_factor,benefit_unit,deductible_amount,salary_rounding_factor,fee_typ_id,pln_bil_id,pln_rte_id,rep_loc_id">
                                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="Click"/>
                                                            <CommandItemTemplate>
                                                                <table id="tblCIT" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                CommandName="InitInsert" OnClientClick="return lnkPlnRteAddBtn_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="width: 57px; white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkPlnRteAddBtn" runat="server" Text="Add Rate" CommandName="InitInsert"
                                                                                OnClientClick="return lnkPlnRteAddBtn_OnClientClick(this);" SkinID="NoBold"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="ibPlanRatesSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                                OnClientClick="return ibPlanRatesSaveChanges_OnClientClick(this);" ToolTip="Save Changes" />
                                                                        </td>
                                                                        <td style="width: 75px; white-space: nowrap">
                                                                            <asp:LinkButton ID="lbPlanRateSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibPlanRatesSaveChanges_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="ibPlanRateCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                                OnClientClick=" return ibPlanRateCancelChanges_OnClientClick(this);" ToolTip="Cancel changes" />
                                                                        </td>
                                                                        <td align="left" style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lbPlanRateCancelChanges" runat="server" Text="Cancel Changes"
                                                                                OnClientClick="return ibPlanRateCancelChanges_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px">
                                                                            <asp:LinkButton ID="lnkPlanRateClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                                CommandName="ClearFilter" OnClientClick="return lnkPlanRateClearFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px">
                                                                            <asp:LinkButton ID="lnkPlanRateShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                                CommandName="ShowFilter" OnClientClick="return lnkPlanRateShowHideFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 25px">
                                                                            <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                                                ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                                        </td>
                                                                        <td align="right" width="30px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgPlnRteRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgPlnRteRefresh_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridTemplateColumn DataField="age_from" FilterControlAltText="Filter age_from column"
                                                                    HeaderText="Age From" SortExpression="age_from" UniqueName="age_from" AllowFiltering="true"
                                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbAgeFrom" MaxLength="3" runat="server" NumberFormat-DecimalDigits="0" IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                                            onkeydown="return agefrom_onkeydown(this,event);" Width="80px" Style="text-align: right;"
                                                                            TabIndex="300">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblAgeFrm" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <asp:RequiredFieldValidator ID="rfvAgeFrom" ControlToValidate="rntbAgeFrom" runat="server"
                                                                            Display="Dynamic" ErrorMessage="Please enter<br> Age From" ValidationGroup="ValidatePlanRate"
                                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                                            
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblagefrom" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="140px" Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="age_to" FilterControlAltText="Filter age_to column"
                                                                    HeaderText="Age To" SortExpression="age_to" UniqueName="age_to" AllowFiltering="true"
                                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblAgeTo" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbAgeTo" runat="server" MaxLength="3" NumberFormat-DecimalDigits="0" IncrementSettings-InterceptMouseWheel="false" IncrementSettings-InterceptArrowKeys="false"
                                                                            onkeydown="return ageto_onkeydown(this,event);" Width="80px" Style="text-align: right;"
                                                                            TabIndex="301" ClientEvents-OnKeyPress="RestrictEnterKey" />
                                                                        <asp:Label ID="lblage_to" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <asp:RequiredFieldValidator ID="rfvAgeTo" ControlToValidate="rntbAgeTo" runat="server"
                                                                            Display="Dynamic" ErrorMessage="<br>Please enter Age To" ValidationGroup="ValidatePlanRate"
                                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="140px" Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="gender" FilterControlAltText="Filter gender column" 
                                                                    HeaderText="Gender" SortExpression="gender" UniqueName="gender" AllowFiltering="true"
                                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRteGender" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <FilterTemplate>
                                                                    <telerik:RadComboBox ID="rcbGenderFilter" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("gender").CurrentFilterValue %>' runat="server" Width="90px"
                                                                     OnClientSelectedIndexChanged="rcbGenderFilter_OnClientSelectedIndexChanged" MarkFirstMatch="true" 
                                                                     Filter="StartsWith">
                                                                    <Items>
                                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="Male" Value="M" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="Female" Value="F" />
                                                                    
                                                                    </Items>
                                                                    </telerik:RadComboBox>
                                                                    <telerik:RadScriptBlock ID="rsbGender" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbGenderFilter_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("gender", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("gender", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                    </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbGender" runat="server" TabIndex="302" MarkFirstMatch="true"
                                                                            ChangeTextOnKeyBoardNavigation="true" onkeydown="return rcbGender_onkeydown(this,event);"
                                                                            OnClientKeyPressing="rcbCombo_OnClientKeyPressing" Filter="StartsWith" Width="90px">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="" Value="" />
                                                                                <telerik:RadComboBoxItem Text="Male" Value="Male" />
                                                                                <telerik:RadComboBoxItem Text="Female" Value="Female" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </EditItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="coverage_amt" FilterControlAltText="Filter coverage_amt column"
                                                                    HeaderText="Cvg Amt" SortExpression="coverage_amt" UniqueName="coverage_amt" AllowFiltering="true"
                                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbCvgAmt" runat="server" NumberFormat-GroupSeparator="" IncrementSettings-InterceptMouseWheel="false" IncrementSettings-InterceptArrowKeys="false"
                                                                            onkeydown="return CvgAmt_onkeydown(this,event);" NumberFormat-DecimalDigits="4"
                                                                            MaxLength="10" Width="80px" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            TabIndex="303">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblCvgAmtErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <asp:RequiredFieldValidator ID="rfvCvgAmt" ControlToValidate="rntbCvgAmt" runat="server"
                                                                            Display="Dynamic" ErrorMessage="<br>Please enter Cvg Amt" ValidationGroup="ValidatePlanRate"
                                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblCvgAmt" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="effective_date"  DataType="System.DateTime"
                                                                    FilterControlWidth="75%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                                    FilterControlAltText="Filter effective_date column" HeaderText="Eff Date" SortExpression="effective_date"
                                                                    UniqueName="effective_date">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadDatePicker ID="rdpEffDate" runat="server" Width="100px">
                                                                            <DateInput ID="diEffDate" runat="server" TabIndex="304" onkeydown="return diEffDate_onkeydown(this,event);" IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false" 
                                                                                DateFormat="MM-dd-yyyy">
                                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <asp:Label ID="lblEff_Date" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <asp:RequiredFieldValidator ID="rfvEffDate" ControlToValidate="rdpEffDate" runat="server"
                                                                            Display="Dynamic" ErrorMessage="<br>Please select Eff Date" ValidationGroup="ValidatePlanRate"
                                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="termination_date" DataType="System.DateTime"
                                                                    FilterControlWidth="75%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                                    FilterControlAltText="Filter termination_date column" HeaderText="Term Date"
                                                                    SortExpression="termination_date" UniqueName="termination_date">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="100px">
                                                                            <DateInput ID="diTermDate" runat="server" IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false" TabIndex="305" onkeydown="return diTermDate_onkeydown(this,event);"
                                                                                DateFormat="MM-dd-yyyy">
                                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <asp:CustomValidator ID="cvTermDate" runat="server" ClientValidationFunction="cvTermDate_ClientValidationFunction"
                                                                            ErrorMessage="<br>Term Date should not <br>be less than Eff Date." ControlToValidate="rdpTermDate"
                                                                            Display="Dynamic" ForeColor="Red" ValidationGroup="ValidatePlanRate"></asp:CustomValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="smoker_flag" FilterControlAltText="Filter smoker_flag column"
                                                                    CurrentFilterFunction="StartsWith" HeaderText="Smoker?" SortExpression="smoker_flag"
                                                                    UniqueName="smoker_flag" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbSmokerFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                                    </ItemTemplate>
                                                                    <FilterTemplate>
                                                                     <telerik:RadComboBox ID="rcbSmokerFlag" runat="server" Width="60px" MarkFirstMatch="true" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("smoker_flag").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbSmokerFlag_OnClientSelectedIndexChanged">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbSmokerFlag" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbSmokerFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("smoker_flag", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("smoker_flag", args.get_item().get_value(), "EqualTo");
                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <asp:CheckBox ID="cbSmokeFlag" CssClass="SmallCheckbox" runat="server" SkinID="NoBold"
                                                                            TabIndex="306" />
                                                                    </EditItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="100px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="100px"
                                                                        CssClass="SmallCheckbox" Font-Bold="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="benefit_amt" FilterControlAltText="Filter benefit_amt column"
                                                                    HeaderText="Benefit Amt" SortExpression="benefit_amt" UniqueName="benefit_amt"
                                                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                                    FilterControlWidth="70%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbBenAmt" runat="server" IncrementSettings-InterceptMouseWheel="false" NumberFormat-DecimalDigits="0" IncrementSettings-InterceptArrowKeys="false"
                                                                            onkeydown="return Benefitamt_onkeydown(this,event);" MaxLength="9" Width="80px"
                                                                            Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="307">
                                                                        </telerik:RadNumericTextBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblBenAmt" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="income_percentage" FilterControlAltText="Filter income_percentage column"
                                                                    HeaderText="Income/Volume %" SortExpression="income_percentage" UniqueName="income_percentage"
                                                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                                    FilterControlWidth="70%">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblIncPercent" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbIncPer" runat="server" MaxLength="7" IncrementSettings-InterceptMouseWheel="false" NumberFormat-DecimalDigits="3"
                                                                            onkeydown="return IncPercent_onkeydown(this,event);" NumberFormat-GroupSeparator="" IncrementSettings-InterceptArrowKeys="false"
                                                                            Type="Percent" Width="90px" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            TabIndex="308">
                                                                        </telerik:RadNumericTextBox>
                                                                    </EditItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="max_benefit_amt" FilterControlAltText="Filter max_benefit_amt column"
                                                                    HeaderText="Max Benefit Amt" SortExpression="max_benefit_amt" UniqueName="max_benefit_amt"
                                                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                                    FilterControlWidth="70%">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblMaxBenAmt" runat="server" SkinID="NoBold">
                                                                        </asp:Label>
                                                                    </ItemTemplate>
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbMaxBen" runat="server" MaxLength="10" IncrementSettings-InterceptMouseWheel="false" NumberFormat-DecimalDigits="2" IncrementSettings-InterceptArrowKeys="false"
                                                                            onkeydown="return MaxBenAmt_onkeydown(this,event);" Width="80px" Style="text-align: right;" 
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="309">
                                                                        </telerik:RadNumericTextBox>
                                                                    </EditItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="min_benefit_amt" FilterControlAltText="Filter min_benefit_amt column"
                                                                    HeaderText="Min Benefit Amt" SortExpression="min_benefit_amt" UniqueName="min_benefit_amt"
                                                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                                    FilterControlWidth="70%">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblMinBenAmt" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbMinBen" runat="server" MaxLength="10" IncrementSettings-InterceptMouseWheel="false" NumberFormat-DecimalDigits="2" IncrementSettings-InterceptArrowKeys="false"
                                                                            onkeydown="return MinBenAmt_onkeydown(this,event);" Width="90px" Style="text-align: right;"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="310">
                                                                        </telerik:RadNumericTextBox>
                                                                    </EditItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="volume_computation_method" FilterControlAltText="Filter volume_computation_method column"
                                                                    HeaderText="Volume?" SortExpression="volume_computation_method" UniqueName="volume_computation_method"
                                                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                                    FilterControlWidth="70%">
                                                                      <FilterTemplate>
                                                                    <telerik:RadComboBox ID="rcbVolComMethodFilter" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("volume_computation_method").CurrentFilterValue %>' runat="server" Width="90px"
                                                                     OnClientSelectedIndexChanged="rcbVolComMethodFilter_OnClientSelectedIndexChanged" MarkFirstMatch="true" 
                                                                     Filter="StartsWith">
                                                                    <Items>
                                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="AVG" Value="A" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="SUM" Value="S" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="NONE" Value="N" /> 
                                                                    
                                                                    </Items>
                                                                    </telerik:RadComboBox>
                                                                    <telerik:RadScriptBlock ID="rsbVolComMethod" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbVolComMethodFilter_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("volume_computation_method", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("volume_computation_method", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                    </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbVolumeComp" runat="server" EmptyMessage="" Width="100px"
                                                                            AppendDataBoundItems="true" EnableLoadOnDemand="true" onkeydown="return VolComMethod_onkeydown(this,event);"
                                                                            OnClientKeyPressing="rcbCombo_OnClientKeyPressing" MarkFirstMatch="true" Filter="StartsWith"
                                                                            TabIndex="311">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="AVG" Value="AVG" />
                                                                                <telerik:RadComboBoxItem Text="SUM" Value="SUM" />
                                                                                <telerik:RadComboBoxItem Text="NONE" Value="NONE" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblVolComp" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <asp:RequiredFieldValidator ID="rfvVolume" ControlToValidate="rcbVolumeComp" runat="server"
                                                                            Display="Dynamic" ErrorMessage="<br>Please select Volume" ValidationGroup="ValidatePlanRate"
                                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblVolume" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="rounding_type" FilterControlAltText="Filter rounding_type column"
                                                                    HeaderText="Rounding Type" SortExpression="rounding_type" UniqueName="rounding_type"
                                                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                                    FilterControlWidth="70%">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRoundingTyp" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>

                                                                      <FilterTemplate>
                                                                    <telerik:RadComboBox ID="rcbRndtypFilter" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("rounding_type").CurrentFilterValue %>' runat="server" Width="90px"
                                                                     OnClientSelectedIndexChanged="rcbRndtypFilter_OnClientSelectedIndexChanged" MarkFirstMatch="true" 
                                                                     Filter="StartsWith">
                                                                    <Items>
                                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="Round To" Value="R" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="Truncate To" Value="T" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="Next To" Value="N" /> 
                                                                    
                                                                    </Items>
                                                                    </telerik:RadComboBox>
                                                                    <telerik:RadScriptBlock ID="rsbRndTyp" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbRndtypFilter_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("rounding_type", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("rounding_type", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                    </telerik:RadScriptBlock>
                                                                    </FilterTemplate>

                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbRoundType" runat="server" EmptyMessage="" Width="110px"
                                                                            onkeydown="return roundingtype_onkeydown(this,event);" OnClientKeyPressing="rcbCombo_OnClientKeyPressing"
                                                                            MarkFirstMatch="true" Filter="StartsWith" TabIndex="312">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="" Value="" />
                                                                                <telerik:RadComboBoxItem Text="Round To" Value="Round To" />
                                                                                <telerik:RadComboBoxItem Text="Truncate To" Value="Truncate To" />
                                                                                <telerik:RadComboBoxItem Text="Next To" Value="Next To" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </EditItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="rounding_factor" FilterControlAltText="Filter rounding_factor column"
                                                                    HeaderText="Rounding Factor" SortExpression="rounding_factor" UniqueName="rounding_factor"
                                                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                                    FilterControlWidth="70%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbRoundFac" runat="server" NumberFormat-DecimalDigits="2" IncrementSettings-InterceptMouseWheel="false" IncrementSettings-InterceptArrowKeys="false"
                                                                            onkeydown="return RoundingFactor_onkeydown(this,event);" MaxLength="10" Width="80px"
                                                                            Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="313">
                                                                        </telerik:RadNumericTextBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblrndFactor" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="annual_salary_divide_factor" FilterControlAltText="Filter annual_salary_divide_factor column"
                                                                    HeaderText="Salary Div Factor" SortExpression="annual_salary_divide_factor" UniqueName="annual_salary_divide_factor"
                                                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                                    FilterControlWidth="70%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbAnnSalDiv" runat="server" NumberFormat-DecimalDigits="2" IncrementSettings-InterceptMouseWheel="false" IncrementSettings-InterceptArrowKeys="false"
                                                                            onkeydown="return AnnualSalDivFactor_onkeydown(this,event);" MaxLength="10" Width="90px"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="314" Style="text-align: right;">
                                                                        </telerik:RadNumericTextBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblSalDivFac" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="benefit_unit" FilterControlAltText="Filter benefit_unit column"
                                                                    HeaderText="Benefit Unit" SortExpression="benefit_unit" UniqueName="benefit_unit" AllowFiltering="true"
                                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblBenUnit" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbBenUnit" runat="server" NumberFormat-DecimalDigits="0" IncrementSettings-InterceptMouseWheel="false" IncrementSettings-InterceptArrowKeys="false"
                                                                            onkeydown="return BenUnit_onkeydown(this,event);" MaxLength="6" Width="80px"
                                                                            Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="315">
                                                                        </telerik:RadNumericTextBox>
                                                                    </EditItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="deductible_amount" FilterControlAltText="Filter deductible_amount column"
                                                                    HeaderText="Ded Amt" SortExpression="deductible_amount" UniqueName="deductible_amount" AllowFiltering="true"
                                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblDedAmt" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbDedAmt" runat="server" NumberFormat-DecimalDigits="2" IncrementSettings-InterceptMouseWheel="false" IncrementSettings-InterceptArrowKeys="false"
                                                                            onkeydown="return DedAmt_onkeydown(this,event);" NumberFormat-GroupSeparator=""
                                                                            MaxLength="10" Width="90px" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            TabIndex="316">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblDetamt" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <asp:RequiredFieldValidator ID="rfvDetAmt" ControlToValidate="rntbDedAmt" runat="server"
                                                                            Display="Dynamic" ErrorMessage="<br>Please enter Ded Amt" ValidationGroup="ValidatePlanRate"
                                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="salary_rounding_factor" FilterControlAltText="Filter salary_rounding_factor column"
                                                                    HeaderText="Salary Rounding" SortExpression="salary_rounding_factor" UniqueName="salary_rounding_factor"
                                                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                                    FilterControlWidth="70%">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblSalRndFac" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbSalRoundFac" runat="server" NumberFormat-DecimalDigits="2" IncrementSettings-InterceptMouseWheel="false" IncrementSettings-InterceptArrowKeys="false"
                                                                            onkeydown="return SalRoundFactor_onkeydown(this,event);" MaxLength="10" Width="80px"
                                                                            Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="317">
                                                                        </telerik:RadNumericTextBox>
                                                                    </EditItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                                        Wrap="True" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                    UniqueName="DeleteColumn">
                                                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="45px" VerticalAlign="Top" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <telerik:RadListBox ID="rlbPlanRates" runat="server" Style="display: none;">
                                                    </telerik:RadListBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvCoverage" runat="server">
                                        <table id="tblCoverage" width="100%" runat="server" style="table-layout: fixed;">
                                            <tr>
                                                <td valign="top" style="width: 50%">
                                                    <telerik:RadGrid ID="rgPlanCvg" runat="server" AllowFilteringByColumn="true" AllowSorting="True"
                                                        GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                                        <ClientSettings EnablePostBackOnRowClick="false">
                                                            <ClientEvents OnGridCreated="rgPlanCvg_OnGridCreated" OnCommand="rgPlanCvg_OnCommand"
                                                                OnRowSelected="rgPlanCvg_OnRowSelected" OnRowSelecting="OnRowSelecting" OnRowDeselecting="OnRowSelecting" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                            <Selecting AllowRowSelect="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                            ClientDataKeyNames="pln_cvg_id">
                                                            <CommandItemTemplate>
                                                                <table id="tblCIT" runat="server" width="100%">
                                                                    <tr>
                                                                        <td align="left">
                                                                            <asp:Label ID="lblTitCoverages" runat="server" Text="Coverages" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px">
                                                                            <asp:LinkButton ID="lnkCvgClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                                CommandName="ClearFilter" OnClientClick="return lnkCvgClearFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px">
                                                                            <asp:LinkButton ID="lnkCvgShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                                CommandName="ShowFilter" OnClientClick="return lnkCvgShowHideFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="30px" style="white-space: nowrap">
                                                                            <asp:ImageButton ID="imgCvgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgCvgRefresh_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridBoundColumn DataField="cvg_typ_code" FilterControlAltText="Filter cvg_typ_code column"
                                                                    HeaderText="Code" SortExpression="cvg_typ_code" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                                    UniqueName="cvg_typ_code" CurrentFilterFunction="StartsWith">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="120px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                                    HeaderText="Description" SortExpression="description" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="70%" UniqueName="description" CurrentFilterFunction="StartsWith">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="300px" />
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                                <td style="width: 50%; vertical-align: top">
                                                    <telerik:RadGrid ID="rgPlanRateSummation" runat="server" AllowFilteringByColumn="true" PageSize="200"
                                                        onkeydown="return rgPlanRateSummation_onkeydown(this, event);" AutoGenerateColumns="false" 
                                                        AllowSorting="True" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                                        <ValidationSettings ValidationGroup="VgPlanRteFeeType" />
                                                        <ClientSettings EnablePostBackOnRowClick="false">
                                                            <ClientEvents OnGridCreated="rgPlanRateSummation_OnGridCreated" OnCommand="rgPlanRateSummation_OnCommand"
                                                                OnBatchEditClosed="rgPlanRateSummation_OnBatchEditClosed" OnRowDataBound="rgPlanRateSummation_OnRowDataBound"
                                                                OnBatchEditOpened="rgPlanRateSummation_OnBatchEditOpened" OnBatchEditOpening="rgPlanRateSummation_OnBatchEditOpening"
                                                                OnBatchEditCellValueChanged="rgPlanRateSummation_OnBatchEditCellValueChanged" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                            <Selecting AllowRowSelect="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                            EditMode="Batch" CommandItemSettings-AddNewRecordText="Made of Fee Types" ClientDataKeyNames="rte_sum_id,fee_typ_id,fee_code, description">
                                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                                            <CommandItemTemplate>
                                                                <table id="tblCIT" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif" 
                                                                                Visible="true" CommandName="InitInsert" OnClientClick="return lnkAddBtn_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="width: 57px; white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Fee Type" CommandName="InitInsert" 
                                                                                Visible="true" SkinID="NoBold" OnClientClick="return lnkAddBtn_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="RateSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif" 
                                                                                ToolTip="Save Changes" OnClientClick="return ibRateSaveChanges_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="width: 75px; white-space: nowrap">
                                                                            <asp:LinkButton ID="lbRateSaveChanges" runat="server" Text="Save Changes"   OnClientClick="return ibRateSaveChanges_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="RateCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif" 
                                                                                OnClientClick="return ibRateCancelChanges_OnClientClick(this);" ToolTip="Cancel changes" />
                                                                        </td>
                                                                        <td align="left" style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lbRateCancelChanges" runat="server" Text="Cancel Changes"   OnClientClick="return ibRateCancelChanges_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="lnkRateClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter" 
                                                                                CommandName="ClearFilter" OnClientClick="return lnkRateClearFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="lnkRateShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                                CommandName="ShowFilter" OnClientClick="return lnkRateShowHideFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 25px">
                                                                            <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                                                ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                                        </td>
                                                                        <td align="right" width="30px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgSumRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgSumRefresh_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <NoRecordsTemplate>
                                                                No records to display.
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridTemplateColumn DataField="fee_code" FilterControlAltText="Filter fee_code column"
                                                                    HeaderText="Code" SortExpression="fee_code" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                                    UniqueName="fee_code" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbPlnRteFeeTyp" runat="server" AutoPostBack="false" MarkFirstMatch="true"
                                                                            Width="120px" DropDownWidth="450px" Filter="StartsWith" EnableLoadOnDemand="true"
                                                                            TabIndex="1" AppendDataBoundItems="true" DataTextField="fee_code" DataValueField="fee_typ_id"
                                                                            HighlightTemplatedItems="true" OnClientDropDownClosed="rcbPlnRteFeeTyp_OnClientDropDownClosed"
                                                                            ChangeTextOnKeyBoardNavigation="true" EmptyMessage="" OnClientItemsRequesting="rcbPlnRteFeeTyp_OnClientItemsRequesting"
                                                                            onkeydown="return rcbPlnRteFeeTyp_onkeydown(this,event);" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                                            OnClientKeyPressing="rcbCombo_OnClientKeyPressing" >
                                                                            <WebServiceSettings Path="SetupBilling.aspx" Method="GetPlanRateFeeTypes">
                                                                            </WebServiceSettings>
                                                                            <HeaderTemplate>
                                                                                <table width="420px">
                                                                                    <tr>
                                                                                        <td align="left" width="100px">
                                                                                            <asp:Label ID="lblCodeHdr" runat="server" Text="Code"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left">
                                                                                            <asp:Label ID="lblDescHdr" runat="server" Text="Description"></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </HeaderTemplate>
                                                                            <ClientItemTemplate>
                                                                    <table width="420px">
                                                                        <tr>
                                                                            <td align="left" width="100px">
                                                                                #= Text#
                                                                            </td>
                                                                            <td align="left" >
                                                                                #= Attributes.description#
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                            </ClientItemTemplate>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblPlnRteErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <asp:CustomValidator ID="cvPlnFeeTypes" runat="server" ControlToValidate="rcbPlnRteFeeTyp"
                                                                            Display="Dynamic" ValidateEmptyText="true" ErrorMessage="<br>Please select code"
                                                                            ValidationGroup="VgPlanRteFeeType" Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvPlnFeeTypes_ClientValidationFunction"></asp:CustomValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblPlnRteFeeTyp" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="150px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="fee_typ_id" FilterControlAltText="Filter fee_typ_id column"
                                                                    HeaderText="" UniqueName="fee_typ_id">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbfeetypd" runat="server" />
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblfeetypID" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="description" FilterControlAltText="Filter description column"
                                                                    HeaderText="Description" SortExpression="description" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="70%" UniqueName="description" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <asp:Label SkinID="NoBold" ID="lblPlnRteDesc" runat="server" Width="80%">
                                                                        </asp:Label>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblPlnRteDesc" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="300px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                    UniqueName="DeleteCommandColumn">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="50px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <telerik:RadListBox ID="rlbPlanRateSummation" runat="server" Style="display: none;">
                                                    </telerik:RadListBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvPlanFeeCaptions" runat="server">
                                        <table id="tblPlanFeeCaptions" runat="server" width="100%" style="table-layout: fixed;">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgPlnFeeCaption" runat="server" AllowFilteringByColumn="true"
                                                        onkeydown="rgPlnFeeCaption_onkeydown(this,event);" AllowSorting="True" GroupPanelPosition="Top"
                                                        ResolvedRenderMode="Classic">
                                                        <ClientSettings EnablePostBackOnRowClick="false">
                                                            <ClientEvents OnGridCreated="rgPlnFeeCaption_OnGridCreated" OnCommand="rgPlnFeeCaption_OnCommand" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                            <Selecting AllowRowSelect="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                            AllowSorting="true" EditMode="InPlace" ClientDataKeyNames="fee_cap_id,summary_caption,summary_order,pln_id,fee_typ_id,breakup_caption,breakup_order,volume_caption,volume_order,fee_code">
                                                            <CommandItemTemplate>
                                                                <table id="tblCIT" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                OnClientClick="return AddPlanFeeRecordButton_OnClientClick(this); " CommandName="InitInsert" />
                                                                        </td>
                                                                        <td style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Plan Fee Caption" CommandName="InitInsert"
                                                                                OnClientClick="return AddPlanFeeRecordButton_OnClientClick(this); " SkinID="NoBold"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px">
                                                                            <asp:LinkButton ID="lnkPlnCapClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                                CommandName="ClearFilter" OnClientClick="return lnkPlnCapClearFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px">
                                                                            <asp:LinkButton ID="lnkPlnCapShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                                CommandName="ShowFilter" OnClientClick="return lnkPlnCapShowHideFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 25px">
                                                                            <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                                                ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                                        </td>
                                                                        <td align="right" width="30px" style="white-space: nowrap">
                                                                            <asp:ImageButton ID="imgPlnCapRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgPlnCapRefresh_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="40px" VerticalAlign="Top" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridBoundColumn DataField="fee_code" FilterControlAltText="Filter fee_code column"
                                                                    CurrentFilterFunction="StartsWith" HeaderText="Code" SortExpression="fee_code"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="fee_code">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="120px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="summary_caption" FilterControlAltText="Filter summary_caption column"
                                                                    CurrentFilterFunction="StartsWith" HeaderText="Summary Caption" SortExpression="summary_caption"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="summary_caption">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="150px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="summary_order" FilterControlAltText="Filter summary_order column"
                                                                    CurrentFilterFunction="EqualTo" HeaderText="Summary Order" SortExpression="summary_order"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="summary_order">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Right" Width="120px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="breakup_caption" FilterControlAltText="Filter breakup_caption column"
                                                                    CurrentFilterFunction="StartsWith" HeaderText="Breakup Caption" SortExpression="breakup_caption"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="breakup_caption">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="150px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="breakup_order" FilterControlAltText="Filter breakup_order column"
                                                                    CurrentFilterFunction="EqualTo" HeaderText="Breakup Order" SortExpression="breakup_order"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="breakup_order">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Right" Width="120px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="volume_caption" FilterControlAltText="Filter volume_caption column"
                                                                    CurrentFilterFunction="StartsWith" HeaderText="Volume Caption" SortExpression="volume_caption"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="volume_caption">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="150px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="volume_order" FilterControlAltText="Filter volume_order column"
                                                                    CurrentFilterFunction="EqualTo" HeaderText="Volume Order" SortExpression="volume_order"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="volume_order">
                                                                    <ItemStyle HorizontalAlign="Right" Width="120px" />
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="120px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                    UniqueName="DeleteColumn">
                                                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="45px" VerticalAlign="Top" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvCvgFeeCaptions" runat="server">
                                        <table id="tblCvgFeeCaptions" runat="server" width="100%" style="table-layout: fixed;">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgPlnCvgCaptions" runat="server" AllowFilteringByColumn="true"
                                                        AllowSorting="True" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                                        <ClientSettings EnablePostBackOnRowClick="false">
                                                            <ClientEvents OnGridCreated="rgPlnCvgCaptions_OnGridCreated" OnCommand="rgPlnCvgCaptions_OnCommand" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                            <Selecting AllowRowSelect="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                            ClientDataKeyNames="fee_cap_id,cvg_typ_code,cvg_typ_id,fee_code,fee_typ_id,summary_caption,summary_order,breakup_caption,breakup_order,volume_caption,volume_order"
                                                            AllowFilteringByColumn="true" EditMode="InPlace">
                                                            <CommandItemTemplate>
                                                                <table id="tblCIT" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                OnClientClick="return AddPlnCvgCaptionsRecordButton_OnClientClick(this); " CommandName="InitInsert" />
                                                                        </td>
                                                                        <td style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Coverage Fee Caption" CommandName="InitInsert"
                                                                                OnClientClick="return AddPlnCvgCaptionsRecordButton_OnClientClick(this); " SkinID="NoBold"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px">
                                                                            <asp:LinkButton ID="lnkCvgCapClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                                CommandName="ClearFilter" OnClientClick="return lnkCvgCapClearFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px">
                                                                            <asp:LinkButton ID="lnkCvgCapShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                                CommandName="ShowFilter" OnClientClick="return lnkCvgCapShowHideFilter_OnClientClick(this);">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="30px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgCvgCapRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgCvgCapRefresh_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="40px" VerticalAlign="Top" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridBoundColumn DataField="cvg_typ_code" FilterControlAltText="Filter cvg_typ_code column"
                                                                    CurrentFilterFunction="StartsWith" HeaderText="Coverage Code" SortExpression="cvg_typ_code"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="cvg_typ_code">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="120px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="fee_code" FilterControlAltText="Filter fee_code column"
                                                                    CurrentFilterFunction="StartsWith" HeaderText="Fee Code" SortExpression="fee_code"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="fee_code">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="120px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="summary_caption" FilterControlAltText="Filter summary_caption column"
                                                                    CurrentFilterFunction="StartsWith" HeaderText="Summary Caption" SortExpression="summary_caption"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="summary_caption">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="150px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="summary_order" FilterControlAltText="Filter summary_order column"
                                                                    CurrentFilterFunction="EqualTo" HeaderText="Summary Order" SortExpression="summary_order"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="summary_order">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Right" Width="120px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="breakup_caption" FilterControlAltText="Filter breakup_caption column"
                                                                    CurrentFilterFunction="StartsWith" HeaderText="Breakup Caption" SortExpression="breakup_caption"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="breakup_caption">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="150px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="breakup_order" FilterControlAltText="Filter breakup_order column"
                                                                    CurrentFilterFunction="EqualTo" HeaderText="Breakup Order" SortExpression="breakup_order"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="breakup_order">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Right" Width="120px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="volume_caption" FilterControlAltText="Filter volume_caption column"
                                                                    CurrentFilterFunction="StartsWith" HeaderText="Volume Caption" SortExpression="volume_caption"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="volume_caption">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="150px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="volume_order" FilterControlAltText="Filter volume_order column"
                                                                    CurrentFilterFunction="EqualTo" HeaderText="Volume Order" SortExpression="volume_order"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="volume_order">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Right" Width="120px" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                    UniqueName="DeleteColumn">
                                                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="45px" VerticalAlign="Top" />
                                                                </telerik:GridButtonColumn>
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
                    <uc:ucHotKeys ID="ucHotKeys" runat="server" />
                </td>
            </tr>
        </table>
        <telerik:RadWindow runat="server" ID="rwkey" Title="" Modal="false" Opacity="0">
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwPlnFeeCap" runat="server" Modal="true" VisibleStatusbar="false"
            CenterIfModal="true" Behaviors="Resize,move,Close" Width="640px" Height="250px"
            KeepInScreenBounds="true">
            <ContentTemplate>
                <table width="620px" style="table-layout: fixed">
                    <tr>
                        <td>
                            <table>
                                <tr>
                                    <td valign="top" width="120px">
                                        <asp:Label ID="lblPlnFeeCode" runat="server" Text="Code"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadComboBox ID="rcbFeeCaption" runat="server" AutoPostBack="false" MarkFirstMatch="true"
                                            HighlightTemplatedItems="true" EmptyMessage="" AppendDataBoundItems="true" onkeydown="return rcbFeeCaption_onkeydown(this,event);"
                                            TabIndex="501" Filter="StartsWith" EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true"
                                            DropDownWidth="500px" OnClientItemsRequesting="rcbFeeCaption_OnClientItemsRequesting"
                                            OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientKeyPressing="rcbCombo_OnClientKeyPressing"
                                            Width="90%" OnClientSelectedIndexChanged="rcbFeeCaption_OnClientSelectedIndexChanged">
                                            <WebServiceSettings Path="SetupBilling.aspx" Method="GetPlnFeeTypesCap">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px">
                                                            <asp:Label ID="lblCodeHdr" runat="server" Text="Code"></asp:Label>
                                                        </td>
                                                        <td style="width: 500px">
                                                            <asp:Label ID="lblDescHdr" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td id="tdFeeCode" runat="server" style="width: 100px">
                                                            #= Text#
                                                        </td>
                                                        <td style="width: 500px" runat="server">
                                                            #= Attributes.description#
                                                        </td>
                                                        <td style="display: none">
                                                            #= Attributes.SummCapt#
                                                        </td>
                                                        <td style="display: none">
                                                            #= Attributes.BrkCapt#
                                                        </td>
                                                        <td style="display: none">
                                                            #= Attributes.VolCapt#
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblFeeTypeErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvPlnFeeCap" runat="server" ControlToValidate="rcbFeeCaption"
                                            Display="Dynamic" ErrorMessage="<br/>Please Select Fee Type" ValidationGroup="ValidatePlanFeeCaption"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td valign="top" width="120px">
                                        <asp:Label ID="lblPlnSumcap" runat="server" Text="Summary Caption"></asp:Label>
                                    </td>
                                    <td valign="top" width="190px">
                                        <telerik:RadTextBox ID="rtbSummCap" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Style="text-transform: uppercase" Width="180px" TabIndex="502" MaxLength="40">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td valign="top" width="100px">
                                        <asp:Label ID="lblSummaryOrder" runat="server" Text="Summary Order"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadNumericTextBox ID="rtbSummOrder" NumberFormat-DecimalDigits="0" MaxLength="3"
                                            Width="70px" runat="server" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="503">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblSummOrderStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvSummOrder" runat="server" ControlToValidate="rtbSummOrder"
                                            Display="Dynamic" ErrorMessage="<br/>Please enter Summary Order" ValidationGroup="ValidatePlanFeeCaption"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td valign="top" width="120px">
                                        <asp:Label ID="lblBrkCap" runat="server" Text="Breakup Caption"></asp:Label>
                                    </td>
                                    <td valign="top" width="190px">
                                        <telerik:RadTextBox ID="rtbBreakCaption" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Style="text-transform: uppercase" Width="180px" TabIndex="504" MaxLength="40">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td valign="top" width="100px">
                                        <asp:Label ID="lblBrkOrd" runat="server" Text="Breakup Order"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadNumericTextBox ID="rtbBreakupOrder" NumberFormat-DecimalDigits="0" MaxLength="3"
                                            onkeydown="return rtbBreakupOrder_onkeydown(this,event);" Width="70px" runat="server"
                                            Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="505">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblBrkOrder" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvBreakupOrder" runat="server" ControlToValidate="rtbBreakupOrder"
                                            Display="Dynamic" ErrorMessage="<br/>Please enter Breakup Order" ValidationGroup="ValidatePlanFeeCaption"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td valign="top" width="120px">
                                        <asp:Label ID="lblVolCap" runat="server" Text="Volume Caption"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbVolumeCaption" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Style="text-transform: uppercase" Width="180px" TabIndex="506" MaxLength="40">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblVolCaptStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvVolumeCaption" runat="server" ControlToValidate="rtbVolumeCaption"
                                            Display="Dynamic" ErrorMessage="<br/>Please enter Volume Caption" ValidationGroup="ValidatePlanFeeCaption"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top" width="100px">
                                        <asp:Label ID="lblVolOrder" runat="server" Text="Volume Order"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadNumericTextBox ID="rtbVolumeOrder" NumberFormat-DecimalDigits="0" MaxLength="3"
                                            onkeydown="return rtbVolumeOrder_onkeydown(this,event);" Width="70px" runat="server"
                                            Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="507">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblVolumeOrderstar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvVolumeOrder" runat="server" ControlToValidate="rtbVolumeOrder"
                                            Display="Dynamic" ErrorMessage="<br/>Please enter Volume Order" ValidationGroup="ValidatePlanFeeCaption"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr align="center">
                                    <td width="220px">
                                    </td>
                                    <td>
                                        <telerik:RadButton ID="rbPlnFeeSave" runat="server" Text="Save" ValidationGroup="ValidatePlanFeeCaption"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="508" AutoPostBack="false"
                                            OnClientClicked="rbPlnFeeSave_OnClientClicked">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbPlnFeeCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                            TabIndex="509" OnClientClicked="rbPlnFeeCancel_OnClientClicked">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwCvgCap" runat="server" Modal="true" VisibleStatusbar="false"
            CenterIfModal="true" Behaviors="Resize,move,Close" Width="640px" Height="250px"
            KeepInScreenBounds="true">
            <ContentTemplate>
                <table width="620px" style="table-layout: fixed">
                    <tr>
                        <td>
                            <table>
                                <tr>
                                    <td valign="top" width="120px">
                                        <asp:Label ID="lblCvgCode" runat="server" Text="Coverage Code"></asp:Label>
                                    </td>
                                    <td valign="top" width="190px">
                                        <telerik:RadComboBox ID="rcbCvgCaption" runat="server" AutoPostBack="false" MarkFirstMatch="true"
                                            HighlightTemplatedItems="true" EmptyMessage="Select" AppendDataBoundItems="true"
                                            TabIndex="601" Filter="StartsWith" EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true"
                                            OnClientItemsRequesting="rcbCvgCaption_OnClientItemsRequesting" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                            OnClientKeyPressing="rcbCombo_OnClientKeyPressing" Width="180px">
                                            <WebServiceSettings Path="SetupBilling.aspx" Method="GetPlnCvgTypesCap">
                                            </WebServiceSettings>
                                            <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td id="tdCvgCode" runat="server" style="width: 100px">
                                                            #= Text#
                                                        </td>                                                        
                                                    </tr>
                                                </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblCvgTypeStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvCvgType" runat="server" ControlToValidate="rcbCvgCaption"
                                            Display="Dynamic" ErrorMessage="<br/>Please Select Coverage Type" ValidationGroup="ValidatePlanCvgCaption"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top" width="100px">
                                        <asp:Label ID="lblFeeCode" runat="server" Text="Fee Code"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadComboBox ID="rcbCvgFeeCaption" runat="server" AutoPostBack="false" MarkFirstMatch="true"
                                            HighlightTemplatedItems="true" EmptyMessage="Select" AppendDataBoundItems="true"
                                            TabIndex="602" Filter="StartsWith" EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true"
                                            DropDownWidth="500px" OnClientItemsRequesting="rcbCvgFeeCaption_OnClientItemsRequesting"
                                            OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientKeyPressing="rcbCombo_OnClientKeyPressing"
                                            Width="90%" OnClientSelectedIndexChanged="rcbCvgFeeCaption_OnClientSelectedIndexChanged">
                                            <WebServiceSettings Path="SetupBilling.aspx" Method="GetCvgFeeTypesCap">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px">
                                                            <asp:Label ID="lblCodeHdr" runat="server" Text="Code"></asp:Label>
                                                        </td>
                                                        <td style="width: 500px">
                                                            <asp:Label ID="lblDescHdr" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td id="tdFeeCode" runat="server" style="width: 100px">
                                                            #= Text#
                                                        </td>  
                                                        <td style="width: 500px" runat="server">
                                                            #= Attributes.description#
                                                        </td>
                                                        <td style="display: none">
                                                            #= Attributes.SummCapt#
                                                        </td>
                                                        <td style="display: none">
                                                            #= Attributes.BrkCapt#
                                                        </td>
                                                        <td style="display: none">
                                                            #= Attributes.VolCapt#
                                                        </td>                                                      
                                                    </tr>
                                                </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblCvgFeeTypeStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvCvgFeeType" runat="server" ControlToValidate="rcbCvgFeeCaption"
                                            Display="Dynamic" ErrorMessage="<br/>Please select Fee Type" ValidationGroup="ValidatePlanCvgCaption"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td valign="top" width="120px">
                                        <asp:Label ID="lblCvgSumCap" runat="server" Text="Summary Caption"></asp:Label>
                                    </td>
                                    <td valign="top" width="190px">
                                        <telerik:RadTextBox ID="rtbCvgSumCap" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Style="text-transform: uppercase;" Width="180px" TabIndex="603" MaxLength="40">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td valign="top" width="100px">
                                        <asp:Label ID="lblCvgSumOrd" runat="server" Text="Summary Order"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadNumericTextBox ID="rtbCvgSumOrd" NumberFormat-DecimalDigits="0" MaxLength="3"
                                            Width="70px" runat="server" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="604">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblCvgSummOrderStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvCvgSummOrder" runat="server" ControlToValidate="rtbCvgSumOrd"
                                            Display="Dynamic" ErrorMessage="<br/>Please enter Summary Order" ValidationGroup="ValidatePlanCvgCaption"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td valign="top" width="120px">
                                        <asp:Label ID="lblCvgBrkCap" runat="server" Text="Breakup Caption"></asp:Label>
                                    </td>
                                    <td valign="top" width="190px">
                                        <telerik:RadTextBox ID="rtbCvgBrkCap" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Style="text-transform: uppercase;" Width="180px" TabIndex="605" MaxLength="40">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td valign="top" width="100px">
                                        <asp:Label ID="lblCvgBrkOrd" runat="server" Text="Breakup Order"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadNumericTextBox ID="rtbCvgBrkOrd" NumberFormat-DecimalDigits="0" MaxLength="3"
                                            Width="70px" runat="server" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="606">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblCvgBrkErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvCvgBrk" runat="server" ControlToValidate="rtbCvgBrkOrd"
                                            Display="Dynamic" ErrorMessage="<br/>Please enter Breakup Order" ValidationGroup="ValidatePlanCvgCaption"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr>
                                    <td valign="top" width="120px">
                                        <asp:Label ID="lblCvgVolCap" runat="server" Text="Volume Caption"></asp:Label>
                                    </td>
                                    <td valign="top" width="190px">
                                        <telerik:RadTextBox ID="rtbCvgVolCap" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Style="text-transform: uppercase;" Width="180px" TabIndex="607" MaxLength="40">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblCvgVolErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvCvgVolCap" runat="server" ControlToValidate="rtbCvgVolCap"
                                            Display="Dynamic" ErrorMessage="<br/>Please enter Volume Caption" ValidationGroup="ValidatePlanCvgCaption"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top" width="100px">
                                        <asp:Label ID="lblCvgVolOrd" runat="server" Text="Volume Order"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadNumericTextBox ID="rtbCvgVolOrd" NumberFormat-DecimalDigits="0" MaxLength="3"
                                            Width="70px" runat="server" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="608">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblCvgVolOrdErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvCvgVolOrd" runat="server" ControlToValidate="rtbCvgVolOrd"
                                            Display="Dynamic" ErrorMessage="<br/>Please enter Volume Order" ValidationGroup="ValidatePlanCvgCaption"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                            <table>
                                <tr align="center">
                                    <td width="220px">
                                    </td>
                                    <td>
                                        <telerik:RadButton ID="rbCvgCapSave" runat="server" Text="Save" ValidationGroup="ValidatePlanCvgCaption"
                                            TabIndex="609" AutoPostBack="false" OnClientClicked="rbCvgCapSave_OnClientClicked">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbCvgCapCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                            TabIndex="610" OnClientClicked="rbCvgCapCancel_OnClientClicked">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwCpyBill" runat="server" VisibleStatusbar="false" Width="1100px"
            Title="Copy Billing/Rates" Height="450px" Modal="true" EnableShadow="true" Opacity="100"
            DestroyOnClose="true" Behaviors="Move,Close" KeepInScreenBounds="true">
            <ContentTemplate>
                <table id="tblCpyPlan" runat="server">
                    <tr>
                        <td>
                            <div id="divCopy" runat="server">
                                <uc:CopyBillingRate ID="ucCopyBillingRate" runat="server" />
                            </div>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
