<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ManagePreAuth.aspx.vb" Inherits="PM_ManagePreAuth" %>

<%@ Register Src="~/Tools/ucPreAuthCueCard.ascx" TagName="ucPreAuthCueCard" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucInsuranceInfo.ascx" TagName="ucInsuranceInfo" TagPrefix="UC" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmManagePreAuth" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmMngPreAuth" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralMngPreAuth" runat="server"></telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramMngPreAuth" runat="server" ClientEvents-OnRequestStart="onRequestStart">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="divInsurance">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="divInsurance" LoadingPanelID="ralMngPreAuth" />
                             <telerik:AjaxUpdatedControl ControlID="hfBind" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbGenInvoice" runat="server">
                <script type="text/javascript" language="javascript">
                    var alertFlag = "YES";
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    function pageLoad() {
                        if (!$find("<%= rwMngInsurance.ClientID%>").isVisible()) {
                            $find("<%= rcbSchoolNum.ClientID %>").get_inputDomElement().focus();
                            var rgMngPreAuth = $find("<%= rgMngPreAuth.ClientID %>");
                            rgMngPreAuth.get_masterTableView().hideFilterItem();
                            $telerik.findElement(rgMngPreAuth.get_element(), "lnkClearFilter").style.display = "none";
                            BindEmpPreAuths();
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
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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

                    function onRequestStart(sender, args) {
                        if ((args.get_eventTarget().indexOf("lnkFrontImg") >= 0)
                            || (args.get_eventTarget().indexOf("lnkBackImg") >= 0)
                            || (args.get_eventTarget().indexOf("lnkViewImage") >= 0)) {
                            args.set_enableAjax(false);
                        }
                    }

                    function rgMngPreAuth_OnGridCreated(sender, args) {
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
                    var lnkShowHideFilter = $telerik.findElement($find("<% =rgMngPreAuth.ClientID %>").get_element(), "lnkShowHideFilter")
                    var otherCtrlHt = 200;
                    var usableHt = browserWinHeight - otherCtrlHt;
                    if ($find("<%= rgMngPreAuth.ClientID %>") != null) {
                        var rgMngPreAuth = $find("<%= rgMngPreAuth.ClientID %>").GridDataDiv;
                        var dhMngPreAuth = $find("<%= rgMngPreAuth.ClientID %>").get_masterTableView().get_element().clientHeight;
                        var ImagesDecidedHt = usableHt * 1.00;

                        if (ImagesDecidedHt > dhMngPreAuth) {
                            rgMngPreAuth.style.height = dhMngPreAuth + "px";
                        }
                        else {
                            if (lnkShowHideFilter.innerHTML == "Hide Filter") {
                                rgMngPreAuth.style.height = (ImagesDecidedHt - 34) + "px";
                            }
                            else {

                                rgMngPreAuth.style.height = ImagesDecidedHt + "px";
                            }
                        }
                    }
                    if (sender.get_id() == "rgMngPreAuth") {
                        if (sender != undefined) {

                            var frozenScroll = $get(sender.get_id() + "_Frozen");
                            var allColumns = sender.get_masterTableView().get_columns();
                            var scrollLeftOffset = 0;
                            var allColumnsWidth = new Array;

                            for (var i = 0; i < allColumns.length; i++) {
                                allColumnsWidth[i] = allColumns[i].get_element().offsetWidth;
                            }

                            $get(sender.get_id() + "_GridData").onscroll = function (e) {
                                for (var i = 0; i < allColumns.length; i++) {
                                    if (!allColumns[i].get_visible()) {
                                        scrollLeftOffset += allColumnsWidth[i];
                                    }
                                }
                                var thisScrollLeft = this.scrollLeft;
                                this.scrollLeft = 0;
                                if (thisScrollLeft > 0) {
                                    if ($find("rgMngPreAuth").GridDataDiv.clientWidth > 1000) {
                                        frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 200;
                                    }
                                    else {
                                        frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 330;
                                    }
                                }
                                scrollLeftOffset = 0;
                            }
                        }
                    }
                        if ($find("<%= rwMngInsurance.ClientID%>") != null) {
                            $find("<%= rwMngInsurance.ClientID%>").set_width(browserWinWidth - 75);
                            $find("<%= rwMngInsurance.ClientID%>").set_height(browserWinHeight - 50);
                        }
                    }

                    function rgMngPreAuth_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if ($find("<%= rtbHdrInjuryID.ClientID%>").get_value() == "" && $find("<%= rcbSearchStud.ClientID%>").get_value() == "") {
                            alert("Please select Student or Injury ID.");
                            return false;
                        }
                        if (args.get_commandName() == "Page" || args.get_commandName() == "PageSize" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                            $find("<%= rgMngPreAuth.ClientID%>").get_masterTableView().clearSelectedItems();
                            BindMngPreAuths();
                            return false;
                        }

                        if (args.get_commandName() == "Edit") {
                            var injuryId = "";
                            var RowIndex = args.get_commandArgument();
                            var rgMngPreAuth = $find("<%=rgMngPreAuth.ClientID %>").get_masterTableView();
                            rgMngPreAuth.clearSelectedItems();
                            rgMngPreAuth.get_dataItems()[RowIndex].set_selected(true);
                            var priinsId = rgMngPreAuth.get_selectedItems()[0].getDataKeyValue("priinsid");
                            var policyNumber = rgMngPreAuth.get_selectedItems()[0].getDataKeyValue("policy_number");
                            var pminscarId = rgMngPreAuth.get_selectedItems()[0].getDataKeyValue("pri_pm_ins_car_id");
                            var stuId = rgMngPreAuth.get_selectedItems()[0].getDataKeyValue("stu_id");
                            var adsPreAuthId = rgMngPreAuth.get_selectedItems()[0].getDataKeyValue("ads_pre_auth_id");
                            var grpId = rgMngPreAuth.get_selectedItems()[0].getDataKeyValue("grp_id");
                            ucPreAuthCueCard("", priinsId, injuryId, policyNumber, pminscarId, stuId, adsPreAuthId, grpId, "Edit");
                            return false;
                        }
                    }

                    function BindEmpPreAuths() {
                        var masterTableView = $find("<%= rgMngPreAuth.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgMngPreAuth_OnGridCreated($find("<%= rgMngPreAuth.ClientID %>"), '');
                        return false;
                    }

                    function lnkShowHideFilter_OnClientClick(sender, args) {
                        if ($find("<%= rtbHdrInjuryID.ClientID%>").get_value() == "" && $find("<%= rcbSearchStud.ClientID%>").get_value() == "") {
                            alert("Please select Student or Injury ID.");
                            return false;
                        }
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgMngPreAuth.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgMngPreAuth.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                        }
                        else {
                            $find("<%= rgMngPreAuth.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgMngPreAuth.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                            clearFilter();
                        }
                        rgMngPreAuth_OnGridCreated($find("<%= rgMngPreAuth.ClientID%>"), "");
                        return false;
                    }

                    function lnkClearFilter_OnClientClick(sender, args) {
                        clearFilter();
                        return false;
                    }

                    function clearFilter() {
                        var grid = $find("<%= rgMngPreAuth.ClientID%>");
                        var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "PriCarrierName").value = "";
                        $telerik.findElement(filterRow[0], "policy_number").value = "";
                        $telerik.findElement(filterRow[0], "authorization_number").value = "";
                        $telerik.findElement(filterRow[0], "effective_date").value = "";
                        $telerik.findElement(filterRow[0], "termination_date").value = "";
                        $telerik.findElement(filterRow[0], "car_address_1").value = "";
                        $telerik.findElement(filterRow[0], "car_address_2").value = "";
                        $telerik.findElement(filterRow[0], "car_city").value = "";
                        $telerik.findElement(filterRow[0], "car_state").value = "";
                        $telerik.findElement(filterRow[0], "car_zip").value = "";

                        grid.get_masterTableView().get_filterExpressions().clear();
                        BindMngPreAuths();
                        return false;
                    }

                    function imgRefresh_OnClientClick(sender, args) {
                        if ($find("<%= rtbHdrInjuryID.ClientID%>").get_value() == "" && $find("<%= rcbSearchStud.ClientID%>").get_value() == "") {
                            alert("Please select Student or Injury ID.");
                            return false;
                        }
                        BindMngPreAuths();
                        return false;
                    }

                    function ibAddNewPreAuth_OnClientClick(sender) {
                        if ($find("<%= rtbHdrInjuryID.ClientID%>").get_value() == "" && $find("<%= rcbSearchStud.ClientID%>").get_value() == "") {
                            alert("Please select Student or Injury ID");
                            return false;
                        }
                        else if ($find("<%= rtbHdrInjuryID.ClientID%>").get_value() == "") {
                            alert("Please select Injury ID");
                            return false;
                        }
                        else if ($find("<%= rcbSearchStud.ClientID%>").get_value() == "") {
                            alert("Please select Student");
                            return false;
                        }
                        else {
                            document.getElementById("<%= ucPreAuthCueCard.ClientID %>" + "_hfStudName").value = $find("<%= rcbSearchStud.ClientID%>").get_text().trim();
                            var injuryId = $find("<%= rtbHdrInjuryID.ClientID %>").get_value();
                            ucPreAuthCueCard("", "", injuryId, "", "", $find("<%= rcbSearchStud.ClientID %>").get_value(), "", $find("<%= rcbSchoolNum.ClientID%>").get_value(), "New");
                            return false;
                        }
                    }                  

                    function BindMngPreAuths() {
                        $find("<%= ralMngPreAuth.ClientID %>").show("<%= tblPreAuth.ClientID %>");
                        var masterTableView = $find("<%= rgMngPreAuth.ClientID %>").get_masterTableView();
                        PageMethods.BindMngPreAuths($find("<%= rtbHdrInjuryID.ClientID%>").get_value(), $find("<%= rcbSearchStud.ClientID%>").get_value(), $find("<%= rcbSchoolNum.ClientID%>").get_value(), masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(),
                            masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(),
                            BindMngPreAuthsSuccess, BindMngPreAuthsFailure);
                        return false;
                    }

                    function BindMngPreAuthsSuccess(result) {
                        var rgMngPreAuth = $find("<%= rgMngPreAuth.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgMngPreAuth.set_virtualItemCount(result[0].RowCount);
                                rgMngPreAuth.set_dataSource(result);
                                rgMngPreAuth.clearSelectedItems();
                                rgMngPreAuth.dataBind();
                                rgMngPreAuth_OnGridCreated($find("<%= rgMngPreAuth.ClientID%>"), '');
                                if (rgMngPreAuth.get_selectedItems().length == 0)
                                    rgMngPreAuth.selectItem(rgMngPreAuth.get_dataItems()[0].get_element());
                            }
                            else {
                                $find("<%= ralMngPreAuth.ClientID%>").hide("<%= tblPreAuth.ClientID%>");
                                alert(result[0].ErrMsg);
                                return false;
                            }
                        }
                        else {
                            BindEmpPreAuths();
                        }
                        rgMngPreAuth_OnGridCreated($find("<%= rgMngPreAuth.ClientID%>"), '');
                        $find("<%= ralMngPreAuth.ClientID%>").hide("<%= tblPreAuth.ClientID%>");
                        return false;
                    }

                    function BindMngPreAuthsFailure(result) {
                        $find("<%=ralMngPreAuth.ClientID %>").hide("<%=tblPreAuth.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function EnterKeyRestrict(sender, args) {
                        if (sender.get_id().split("_C_")[1] == "rtbStudentID" || sender.get_id().split("_C_")[1] == "rtbLastName" || sender.get_id().split("_C_")[1] == "rtbFirstName") {
                            if ($find("<%=rcbFindGrp.ClientID%>").get_value() == "") {
                                alert("Please select Group.");
                                args.set_cancel(true);
                            }
                        }
                        else {
                            if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                                sender.set_value(sender.get_textBoxValue());
                                BindInjuryDetails();
                                args.set_cancel(true);
                            }
                        }
                    }

                    function imgSearchInj_OnClientClick(sender) {
                        ClearInjuryDtls();
                        InjuryDtlsEmptyGrid();
                        return false;
                    }

                    function rgSearInjuryDtls_OnGridCreated(sender, args) {
                        var browserWinHeight;
                        if (typeof (window.innerWidth) == 'number') {
                            //Non-IE                  
                            browserWinHeight = window.innerHeight;
                            browserWinWidth = window.innerWidth;
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            //IE 6+ in 'standards compliant mode'                   
                            browserWinHeight = document.documentElement.clientHeight;
                            browserWinWidth = document.documentElement.clientHeight;
                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            //IE 4 compatible                  
                            browserWinHeight = document.body.clientHeight;
                            browserWinWidth = document.body.clientHeight;
                        }
                        if ($find("<%= rgSearInjuryDtls.ClientID %>") != null) {
                            var rgSearInjuryDtls = $find("<%= rgSearInjuryDtls.ClientID %>");
                            var scrollArea = rgMngPreAuth.GridDataDiv;
                            var provdecidedHt = browserWinHeight - 240;

                            if (scrollArea != null) {
                                var dataHeight = rgMngPreAuth.get_masterTableView().get_element().clientHeight;
                                if (provdecidedHt > dataHeight) {
                                    scrollArea.style.height = dataHeight + 17 + "px";
                                    rgSearInjuryDtls.GridHeaderDiv.style.marginRight = "0px";
                                    rgSearInjuryDtls.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    scrollArea.style.height = provdecidedHt + "px";
                                    rgSearInjuryDtls.GridHeaderDiv.style.marginRight = "17px";
                                    rgSearInjuryDtls.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                            }
                        }
                    }

                    function rcbFindGrp_OnClientKeyPressing(sender, args) {
                        if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                            sender.showDropDown();
                        }
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                                sender.get_highlightedItem().select();
                                BindInjuryDetails();
                            }
                        }
                    }

                    function rcbFindGrp_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbFindGrp_OnClientItemsRequested(sender, args) {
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

                    function rbClearSearch_OnClientClicked(sender, args) {
                        ClearInjuryDtls();
                        InjuryDtlsEmptyGrid();
                    }


                    function rbFind_OnClientClicked(sender, args) {
                        if ($find("<%= rcbFindGrp.ClientID%>").get_value() != "" || $find("<%= rtbInjuryId.ClientID%>").get_value() != "" || $find("<%= rdpInjuryDate.ClientID %>").get_selectedDate() != null) {
                            BindInjuryDetails();
                        }
                    }

                    function rgSearInjuryDtls_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Page" || args.get_commandName() == "Sort") {
                            BindInjuryDetails();
                        }
                    }

                    function rgSearInjuryDtls_OnRowSelecting(sender, args) {
                        var dataItem = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()];
                        $find("<%= rcbSchoolNum.ClientID%>").set_text(dataItem.getDataKeyValue("GrpNum"));
                        $find("<%= rcbSchoolNum.ClientID%>").set_value(dataItem.getDataKeyValue("GrpID"));
                        $find("<%= rtbHdrSclName.ClientID%>").set_value(dataItem.getDataKeyValue("GrpName"));
                        $find("<%= rtbHdrInjuryID.ClientID%>").set_value(dataItem.getDataKeyValue("InjuryID"));
                        $find("<%= rcbSearchStud.ClientID%>").set_text(dataItem.getDataKeyValue("StudentName"));
                        $find("<%= rcbSearchStud.ClientID%>").set_value(dataItem.getDataKeyValue("StuID"));
                        $find("<%= rwMngSearInjuryDtls.ClientID%>").close();
                        BindMngPreAuths();
                        return false;
                    }


                    function ClearInjuryDtls() {
                        $find("<%= rcbFindGrp.ClientID %>").clearSelection();
                        $find("<%= rcbFindGrp.ClientID %>").clearItems();
                        $find("<%= rtbStudentID.ClientID %>").set_value("");
                        $find("<%= rtbFirstName.ClientID %>").set_value("");
                        $find("<%= rtbLastName.ClientID %>").set_value("");
                        $find("<%= rtbInjuryId.ClientID %>").set_value("");
                        $find("<%= rdpInjuryDate.ClientID %>").set_selectedDate(null);
                        $find("<%= rwMngSearInjuryDtls.ClientID%>").show();
                        return false;
                    }

                    function InjuryDtlsEmptyGrid() {
                        var rgSearInjuryDtls = $find("<%= rgSearInjuryDtls.ClientID %>").get_masterTableView();
                        rgSearInjuryDtls.set_dataSource(new Array());
                        rgSearInjuryDtls.set_virtualItemCount(0);
                        rgSearInjuryDtls.dataBind();
                        $find("<%= rwMngSearInjuryDtls.ClientID %>").set_height(document.getElementById("<%= tblMngSearInjuryDtls.ClientID %>").clientHeight + 50);
                        $find("<%= rcbFindGrp.ClientID %>").get_inputDomElement().focus();
                        return false;
                    }

                    function BindInjuryDetails() {
                        $find("<%= ralMngPreAuth.ClientID%>").show("<%= tblMngSearInjuryDtls.ClientID%>");
                        var filterCond = "";
                        var masterTableView = $find("<%=rgSearInjuryDtls.ClientID %>").get_masterTableView();
                        if ($find("<%= rcbFindGrp.ClientID %>").get_value() != "") {
                            filterCond = filterCond + "AND grp_id = " + $find("<%= rcbFindGrp.ClientID %>").get_value();
                        }
                        if ($find("<%= rtbStudentID.ClientID %>").get_value() != "") {
                            filterCond = filterCond + "AND student_id LIKE '" + $find("<%= rtbStudentID.ClientID%>").get_value().trim() + "%'";
                        }
                        if ($find("<%= rtbFirstName.ClientID %>").get_value() != "") {
                            filterCond = filterCond + " AND FirstName LIKE '" + $find("<%= rtbFirstName.ClientID %>").get_value().replace("'", "''").toUpperCase().trim() + "%'";
                        }
                        if ($find("<%= rtbLastName.ClientID %>").get_value() != "") {
                            filterCond = filterCond + " AND LastName LIKE '" + $find("<%= rtbLastName.ClientID %>").get_value().replace("'", "''").toUpperCase().trim() + "%'";
                        }
                        if ($find("<%= rtbInjuryId.ClientID %>").get_value() != "") {
                            filterCond = filterCond + "AND InjuryID = " + $find("<%= rtbInjuryId.ClientID%>").get_value().trim();
                        }
                        if ($find("<%= rdpInjuryDate.ClientID %>").get_selectedDate() != null) {
                            filterCond = filterCond + " AND InjuryDate = '" + $find("<%= rdpInjuryDate.ClientID %>").get_selectedDate().format("dd-MMM-yy").trim() + "'";
                        }
                        PageMethods.GetInjuries(masterTableView.get_currentPageIndex(), masterTableView.get_sortExpressions().toString(), filterCond, GetInjuriesSuccess, GetInjuriesFailure)
                    }

                    function GetInjuriesSuccess(result) {
                        var rgSearInjuryDtls = $find("<%= rgSearInjuryDtls.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgSearInjuryDtls.set_virtualItemCount(result[0].RowCount);
                                rgSearInjuryDtls.set_dataSource(result);
                                rgSearInjuryDtls.clearSelectedItems();
                                rgSearInjuryDtls.dataBind();
                                rgSearInjuryDtls_OnGridCreated($find("<%= rgSearInjuryDtls.ClientID%>"), '');
                                $find("<%= ralMngPreAuth.ClientID%>").hide("<%= tblMngSearInjuryDtls.ClientID%>");
                            }
                            else {
                                alert(result[0].ErrMsg);
                                $find("<%=ralMngPreAuth.ClientID%>").hide("<%=tblMngSearInjuryDtls.ClientID%>");
                            }
                        }
                        else {
                            $find("<%=ralMngPreAuth.ClientID%>").hide("<%=tblMngSearInjuryDtls.ClientID%>");
                            InjuryDtlsEmptyGrid();
                        }
                    }

                    function GetInjuriesFailure(result) {
                        $find("<%=ralMngPreAuth.ClientID%>").hide("<%=tblMngSearInjuryDtls.ClientID%>");
                        alert(result.get_message());
                    }

                    function imgInsurance_OnClientClick(sender) {
                        if ($find("<%= rcbSearchStud.ClientID%>").get_value() == "") {
                            alert("Please select Student.");
                            return false;
                        }
                        else {
                            document.getElementById("<%= ucInsuranceInfo.ClientID%>_hfShowExternal").value = "No";
                            document.getElementById("<%= ucInsuranceInfo.ClientID%>_hfClaimSource").value = "ADS";
                            document.getElementById("<%= ucInsuranceInfo.ClientID%>_hfStudentid").value = $find("<%= rcbSearchStud.ClientID%>").get_value();
                            document.getElementById("<%= ucInsuranceInfo.ClientID%>_hfSelectedGrpID").value = $find("<%= rcbSchoolNum.ClientID%>").get_value();
                            document.getElementById("<%= ucInsuranceInfo.ClientID%>_hfAddInsurance").value = "Yes";
                            $find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance").get_masterTableView().rebind();
                            $find("<%= rwMngInsurance.ClientID%>").set_title("Insurance -" + $find("<%= rcbSearchStud.ClientID%>").get_text() + "(" + $find("<%= rtbHdrSclName.ClientID%>").get_value() + ")");
                            $find("<%= rwMngInsurance.ClientID%>").show();
                        }
                        return false;
                    }

                    window.onresize = function () {
                        rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance"), '');
                    }

                    function rwMngInsurance_OnClientShow(sender, args) {
                        $find('<%= ralMngPreAuth.ClientID %>').show('<%= divInsurance.ClientID %>');
                        rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance"), '');
                    }

                    function rwMngInsurance_OnClientClose(sender, args) {
                        if (document.getElementById("<%= hfBind.ClientID%>").value == "Y") {
                            document.getElementById("<%= hfBind.ClientID%>").value == "N";
                            BindMngPreAuths();
                        }
                            
                        document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfStudentid").value = "";
                    }

                    function rgMngInjDetails_OnGridCreated(sender, args) {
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
                        var decideHeight = 130;
                        if (decideHeight > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHeight + "px";
                        }
                    }

                    function ucPreAuthReturn() {
                        gridSelectedItem = true;
                        BindMngPreAuths();
                        return false;
                    }

                    function rbGetDetails_OnClientClicked(sender, args) {
                        if ($find("<%= rtbHdrInjuryID.ClientID%>").get_value() == "" && $find("<%= rcbSearchStud.ClientID%>").get_value() == "") {
                            alert("Please select Student or Injury ID");
                            return false;
                        }
                        else {
                            gridSelectedItem = true;
                            BindMngPreAuths();
                        }
                    }

                    function rcbSchoolNum_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            $find("<%= rtbHdrSclName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        }
                    }

                    function rcbSchoolNum_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            sender.clearSelection();
                            sender.clearItems();
                            $find("<%= rtbHdrSclName.ClientID%>").set_value("");
                        }
                        $find("<%= rcbSearchStud.ClientID%>").clearSelection();
                        $find("<%= rcbSearchStud.ClientID%>").clearItems();
                    }

                    function rcbSearchStud_OnClientItemsRequesting(sender, args) {
                        if ($find("<%= rcbSchoolNum.ClientID%>").get_value() != "") {
                            sender.trackChanges();
                            args.get_context()["matchStr"] = sender.get_text();
                            args.get_context()["GrpID"] = $find("<%= rcbSchoolNum.ClientID%>").get_value();
                        }
                        else {
                            args.get_context()["matchStr"] = "";
                            args.get_context()["GrpID"] = "";
                            alert("Please select School #");
                            return false;
                        }
                    }

                    function rcbSearchStud_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value == "") {
                            sender.clearSelection();
                            sender.clearItems();
                        }
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblPreAuth" runat="server" style="table-layout: fixed; width: 100%">
                <tr>
                    <td>
                        <table id="tblFilters" runat="server" width="100%" style="table-layout: fixed">
                            <tr>
                                <td style="width: 25px;">
                                    <asp:ImageButton ID="imgSearchInj" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                        ToolTip="Search" OnClientClick="return imgSearchInj_OnClientClick(this);" />
                                </td>
                                <td style="width: 60px;">
                                    <asp:Label ID="lblSchlNum" runat="server" Text="School #:"></asp:Label>
                                </td>
                                <td style="width: 250px">
                                    <telerik:RadComboBox ID="rcbSchoolNum" runat="server" AppendDataBoundItems="true" TabIndex="1" DropDownWidth="330px"
                                        EmptyMessage="" Width="240px" EnableLoadOnDemand="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                        EnableTextSelection="true" HighlightTemplatedItems="true" Filter="StartsWith" AutoPostBack="false"
                                        OnClientKeyPressing="rcbFindGrp_OnClientKeyPressing" OnClientItemsRequested="rcbFindGrp_OnClientItemsRequested"
                                        OnClientItemsRequesting="rcbFindGrp_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbSchoolNum_OnClientSelectedIndexChanged"
                                        OnClientDropDownClosed="rcbSchoolNum_OnClientDropDownClosed">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 85px;">
                                                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                        </asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblName" runat="server" Text="Name">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                        <table>
                                              <tr>
                                                  <td  align="left" style="width: 80px;">
                                                    #= Text #
                                                </td>
                                                <td align="left">
                                                     #= Attributes.name # 
                                                </td>
                                              </tr>
                                        </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="ManagePreAuth.aspx" Method="GetGroups">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td style="width: 85px; padding-left: 5px">
                                    <asp:Label ID="lblHdrSclName" Text="School Name: " runat="server" />
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbHdrSclName" runat="server" ReadOnly="true" Width="290px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:ImageButton ID="imgInsurance" runat="server" Height="20px" Width="20px" ImageUrl="../Picture/InsuranceIcon.png"
                                        ToolTip="Inusrance" OnClientClick="return imgInsurance_OnClientClick(this);" />
                                </td>
                                <td>
                                    <asp:Label ID="lblHdrStudName" runat="server" Text="Student:"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbSearchStud" runat="server" AppendDataBoundItems="true" TabIndex="2" DropDownWidth="330px"
                                        EmptyMessage="" Width="240px" EnableLoadOnDemand="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                        EnableTextSelection="true" HighlightTemplatedItems="true" AutoPostBack="false" Filter="Contains"
                                        OnClientKeyPressing="rcbFindGrp_OnClientKeyPressing" OnClientItemsRequesting="rcbSearchStud_OnClientItemsRequesting"
                                        OnClientItemsRequested="rcbFindGrp_OnClientItemsRequested"
                                        OnClientDropDownClosed="rcbSearchStud_OnClientDropDownClosed" DataTextField="name" DataValueField="stu_id">
                                        <WebServiceSettings Path="ManagePreAuth.aspx" Method="GetStudents">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td style="padding-left: 5px">
                                    <asp:Label ID="lblHdrInjuryId" runat="server" Text="Injury ID:"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbHdrInjuryID" TabIndex="3" runat="server" onkeydown="PreventBackSpaceTemp(this,event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                    <telerik:RadButton ID="rbGetDetails" runat="server" TabIndex="4" Text="Get Details" AutoPostBack="false" OnClientClicked="rbGetDetails_OnClientClicked"></telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                        <table id="tblMngPreAuth" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td colspan="5">
                                    <telerik:RadGrid ID="rgMngPreAuth" runat="server" AllowFilteringByColumn="true" AllowSorting="true"
                                        GroupPanelPosition="Top" GridLines="None" ResolvedRenderMode="Classic" Width="100%"
                                        AutoGenerateColumns="false" AllowPaging="true" PagerStyle-AlwaysVisible="true" PageSize="100"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true">
                                        <ClientSettings EnablePostBackOnRowClick="false">
                                            <ClientEvents OnGridCreated="rgMngPreAuth_OnGridCreated" OnCommand="rgMngPreAuth_OnCommand" />
                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="6" />
                                            <Selecting AllowRowSelect="true" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" Width="100%" AllowMultiColumnSorting="true" CommandItemDisplay="Top" EditMode="InPlace"
                                            ClientDataKeyNames="priinsid,injuryid,stu_id,pri_pm_ins_car_id,policy_number,ads_pre_auth_id,grp_id">
                                            <NoRecordsTemplate>
                                                No records to display.                                              
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblCmdItem" runat="server" style="width: 100%">
                                                    <tr>
                                                        <td align="left" style="width: 20px">
                                                            <asp:ImageButton ID="ibAddNewPreAuth" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                                ToolTip="Add Injury PreAuth" OnClientClick="return ibAddNewPreAuth_OnClientClick(this)" />
                                                        </td>
                                                        <td style="white-space: nowrap">
                                                            <asp:LinkButton ID="lbAddNewPreAuth" runat="server" Text="Add Injury PreAuth"
                                                                CommandName="InitInsert" OnClientClick="return ibAddNewPreAuth_OnClientClick(this)"></asp:LinkButton>
                                                        </td>
                                                        <td style="width: 70px; white-space: nowrap" align="right">
                                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkClearFilter_OnClientClick(this);">                                                                
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px">
                                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkShowHideFilter_OnClientClick(this);">                                                               
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 30px">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="true" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="true" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridBoundColumn HeaderText="Carrier Name" DataField="PriCarrierName" UniqueName="PriCarrierName" FilterControlWidth="220px"
                                                    SortExpression="PriCarrierName" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter PriCarrierName column"
                                                    AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="280px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="280px" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="policy_number" FilterControlAltText="Filter policy_number column"
                                                    HeaderText="Policy Number" SortExpression="policy_number" UniqueName="policy_number"
                                                    ReadOnly="true" FilterControlWidth="150px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Authorization #" DataField="authorization_number" UniqueName="authorization_number"
                                                    FilterControlWidth="120px" SortExpression="authorization_number" CurrentFilterFunction="StartsWith"
                                                    FilterControlAltText="Filter authorization_number column" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridDateTimeColumn FilterControlWidth="85px" FilterControlAltText="Filter effective_date  column"
                                                    DataField="effective_date" AutoPostBackOnFilter="true" HeaderText="Eff Date"
                                                    UniqueName="effective_date" CurrentFilterFunction="EqualTo" SortExpression="effective_date"
                                                    DataFormatString="{0:MM-dd-yyyy}" FilterDateFormat="MM-dd-yyyy"
                                                    PickerType="None" DataType="System.DateTime">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                                    <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Center" Width="140px" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridDateTimeColumn FilterControlWidth="85px" FilterControlAltText="Filter  termination_date column"
                                                    DataField="termination_date" AutoPostBackOnFilter="true" HeaderText="Term Date"
                                                    UniqueName="termination_date" CurrentFilterFunction="EqualTo" SortExpression="termination_date"
                                                    DataFormatString="{0:MM-dd-yyyy}" FilterDateFormat="MM-dd-yyyy"
                                                    PickerType="None" DataType="System.DateTime">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                                    <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Center" Width="140px" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridBoundColumn DataField="car_address_1" FilterControlAltText="Filter car_address_1 column"
                                                    HeaderText="Carrier Address 1" SortExpression="car_address_1" UniqueName="car_address_1"
                                                    FilterControlWidth="200px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="car_address_2" FilterControlAltText="Filter car_address_2 column"
                                                    HeaderText="Carrier Address 2" SortExpression="car_address_2" UniqueName="car_address_2"
                                                    FilterControlWidth="200px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="car_city" FilterControlAltText="Filter car_city column"
                                                    HeaderText="Carrier City" SortExpression="car_city" UniqueName="car_city"
                                                    FilterControlWidth="140px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="car_state" FilterControlAltText="Filter car_state column"
                                                    HeaderText="Carrier State" SortExpression="car_state" UniqueName="car_state"
                                                    FilterControlWidth="50px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="car_zip" FilterControlAltText="Filter car_zip column"
                                                    HeaderText="Carrier Zip" SortExpression="car_zip" UniqueName="car_zip"
                                                    FilterControlWidth="50px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" Wrap="true" />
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
                    <td style="width: 100%;">
                        <telerik:RadWindow ID="rwMngInsurance" runat="server" Modal="true" Height="750px" KeepInScreenBounds="true"
                            Behaviors="Close, Move" Width="900px" VisibleStatusbar="false" OnClientShow="rwMngInsurance_OnClientShow"
                            OnClientClose="rwMngInsurance_OnClientClose">
                            <ContentTemplate>
                                <div id="divInsurance" runat="server">
                                    <UC:ucInsuranceInfo ID="ucInsuranceInfo" runat="server" />
                                </div>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwMngSearInjuryDtls" runat="server" Modal="true" CenterIfModal="true" VisibleStatusbar="false"
                Width="980px" Height="300px" Behaviors="Move,close" KeepInScreenBounds="true" Title="Injury Details">
                <ContentTemplate>
                    <table id="tblMngSearInjuryDtls" runat="server">
                        <tr>
                            <td>
                                <asp:Label ID="lblFindGrp" runat="server" Text="Group Num:"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbFindGrp" runat="server" AppendDataBoundItems="true" TabIndex="1" DropDownWidth="330px"
                                    EmptyMessage="" Width="200px" EnableLoadOnDemand="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                    EnableTextSelection="true" HighlightTemplatedItems="true" Filter="StartsWith" AutoPostBack="false"
                                    OnClientKeyPressing="rcbFindGrp_OnClientKeyPressing" OnClientItemsRequested="rcbFindGrp_OnClientItemsRequested"
                                    OnClientItemsRequesting="rcbFindGrp_OnClientItemsRequesting">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                    </asp:Label>
                                                </td>
                                                <td align="left">
                                                    <asp:Label ID="lblName" runat="server" Text="Name">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                              <tr>
                                                  <td  align="left" style="width: 80px;">
                                                    #= Text #
                                                </td>
                                                <td align="left">
                                                     #= Attributes.name # 
                                                </td>
                                              </tr>
                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="ManagePreAuth.aspx" Method="GetGroups">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <asp:Label ID="lblStuID" runat="server" Text="Student ID: "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbStudentID" runat="server" Width="145px"
                                    MaxLength="20" TabIndex="2"  ClientEvents-OnKeyPress="EnterKeyRestrict">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblFirstName" runat="server" Text="First Name: "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="145px" MaxLength="40"
                                    TabIndex="3" ClientEvents-OnKeyPress="EnterKeyRestrict">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:Label ID="lblLastName" runat="server" Text="Last Name: "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbLastName" runat="server" Width="145px" MaxLength="40"
                                    TabIndex="4" ClientEvents-OnKeyPress="EnterKeyRestrict">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblInjury" runat="server" Text="Injury ID:"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbInjuryId" runat="server" Width="145px" TabIndex="5"
                                    onkeydown="PreventBackSpaceTemp(this,event);" ClientEvents-OnKeyPress="EnterKeyRestrict">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:Label ID="lblInjuryDate" runat="server" Text="Injury Date:"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpInjuryDate" runat="server" Width="140px" MaxDate="01-01-3000"
                                    MinDate="01-01-1800">
                                    <DateInput ID="diInjuryDate" runat="server" TabIndex="6" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        ClientEvents-OnKeyPress="EnterKeyRestrict">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4" align="center">
                                <telerik:RadButton ID="rbFind" runat="server" Text="Find" AutoPostBack="false" TabIndex="7" OnClientClicked="rbFind_OnClientClicked">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbClearSearch" runat="server" Text="Clear" AutoPostBack="false" TabIndex="8" OnClientClicked="rbClearSearch_OnClientClicked"></telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                                <telerik:RadGrid ID="rgSearInjuryDtls" runat="server" AllowSorting="true" AllowPaging="true"
                                    Width="950px" Font-Size="8pt" EnableViewState="false" PagerStyle-AlwaysVisible="true"
                                    PageSize="50" PagerStyle-Mode="NumericPages">
                                    <ClientSettings>
                                        <ClientEvents OnCommand="rgSearInjuryDtls_OnCommand" OnGridCreated="rgSearInjuryDtls_OnGridCreated" OnRowSelected="rgSearInjuryDtls_OnRowSelecting" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        AllowMultiColumnSorting="true" CommandItemDisplay="None" ClientDataKeyNames="InjuryID,GrpName,InjuryDate,StudentID,StudentName,StuID,GrpID,GrpNum">
                                        <NoRecordsTemplate>
                                            <center> No records to display.</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn HeaderText="Injury ID" DataField="InjuryID" SortExpression="InjuryID" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="60px" ItemStyle-Width="60px" UniqueName="InjuryID">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Student Name" DataField="StudentName" SortExpression="StudentName" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="100px" ItemStyle-Width="100px" UniqueName="StudentName">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Sport" DataField="Sport" SortExpression="Sport" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="80px" ItemStyle-Width="80px" UniqueName="Sport">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Body Area" DataField="BodyArea" SortExpression="BodyArea" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="90px" ItemStyle-Width="90px" UniqueName="BodyArea">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Body Part" DataField="BodyPart" SortExpression="BodyPart" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="90px" ItemStyle-Width="90px" UniqueName="BodyPart">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Side" DataField="InjurySide" SortExpression="InjurySide" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="60px" ItemStyle-Width="60px" UniqueName="InjurySide">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Play Status" DataField="PlayStatus" SortExpression="PlayStatus" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="90px" ItemStyle-Width="90px" UniqueName="PlayStatus">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <UC:ucPreAuthCueCard ID="ucPreAuthCueCard" runat="server" />
            <asp:HiddenField ID="hfBind" runat="server" Value="N" />
        </div>
    </form>
</body>
</html>
