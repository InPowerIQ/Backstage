<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupCountiesandCities.aspx.vb" Inherits="ADS_SetupCountiesandCities" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
        <telerik:RadScriptManager ID="rsmSetupCountiesandCities" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCounties" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbSetupCounties" runat="server">
            <script type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    var tabStrip = $find("<%= rtsSetupCountiesandCities.ClientID %>");
                    if (tabStrip != null) {
                        if (tabStrip.get_selectedTab().get_text() == "Counties") {
                            BindCounties();
                        }
                    }
                    //Counties
                    $telerik.findElement($find("<%= rgCounties.ClientID %>").get_element(), "lnkCountiesClearFilter").style.display = "none";
                    $find("<%= rgCounties.ClientID %>").get_masterTableView().hideFilterItem();

                    $telerik.findElement($find("<%= rgCountyCities.ClientID %>").get_element(), "lnkCountyCitiesClearFilter").style.display = "none";
                    $find("<%= rgCountyCities.ClientID %>").get_masterTableView().hideFilterItem();
                    //Cities
                    $telerik.findElement($find("<%= rgCityCounties.ClientID %>").get_element(), "lnkCityCountiesClearFilter").style.display = "none";
                    $find("<%= rgCityCounties.ClientID %>").get_masterTableView().hideFilterItem();

                    $telerik.findElement($find("<%= rgCities.ClientID %>").get_element(), "lnkCitiesClearFilter").style.display = "none";
                    $find("<%= rgCities.ClientID %>").get_masterTableView().hideFilterItem();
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

                function rcbStates_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbStates_OnClientItemsRequested(sender, args) {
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

                function rcbStates_OnSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbStateName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("state_name"));                        
                    }
                }

                function rcbStates_OnClientDropDownClosed(sender, args) {
                    if ($find("<%= rcbState.ClientID%>").get_value() == "") {
                        $find("<%= rcbState.ClientID%>").clearSelection();
                        $find("<%= rcbState.ClientID%>").clearItems();
                        $find("<%= rtbStateName.ClientID %>").set_value("");
                    }
                    BindCounties();
                    BindCities();
                    return false;
                }

                function rcbCombo_OnClientKeyPressing(sender, args) {
                    if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                        sender.showDropDown();
                    }
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "10") || (args.get_domEvent().keyCode == "13")) {
                            sender.get_highlightedItem().select();
                        }
                    }
                }

                function rtsSetupCountiesandCities_OnClientTabSelected(sender, args) {
                    var SelTab = sender.get_selectedTab().get_value();
                    if (SelTab == "Counties") {
                        BindCounties();
                    }
                    else if (SelTab == "Cities") {
                        BindCities();
                    }
                }

                function setupCountiesandCities_OnGridCreated(sender, args) {
                    var browserWinHeight, browserWinWidth;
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
                    if (sender.get_id() == "rgCounties") {
                        if ($find("<%= rgCounties.ClientID %>") != null) {
                            var rgCounties = $find("<%= rgCounties.ClientID %>");
                            var scrollArea = rgCounties.GridDataDiv;
                            var provdecidedHt = browserWinHeight - 150;
                            provdecidedHt = provdecidedHt * 0.34;
                            if (scrollArea != null) {
                                var dataHeight = rgCounties.get_masterTableView().get_element().clientHeight;
                                if (provdecidedHt > dataHeight) {
                                    scrollArea.style.height = dataHeight + 17 + "px";
                                    rgCounties.GridHeaderDiv.style.marginRight = "0px";
                                    rgCounties.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    scrollArea.style.height = provdecidedHt + "px";
                                    rgCounties.GridHeaderDiv.style.marginRight = "17px";
                                    rgCounties.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                            }
                        }
                    }
                    if (sender.get_id() == "rgCountyCities") {
                        if ($find("<%= rgCountyCities.ClientID %>") != null) {
                            var rgCountyCities = $find("<%= rgCountyCities.ClientID %>");
                            var scrollArea = rgCountyCities.GridDataDiv;
                            var provdecidedHt = browserWinHeight - 150;
                            provdecidedHt = provdecidedHt * 0.24;
                            if (scrollArea != null) {
                                var dataHeight = rgCountyCities.get_masterTableView().get_element().clientHeight;
                                if (provdecidedHt > dataHeight) {
                                    scrollArea.style.height = dataHeight + 17 + "px";
                                    rgCountyCities.GridHeaderDiv.style.marginRight = "0px";
                                    rgCountyCities.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    scrollArea.style.height = provdecidedHt + "px";
                                    rgCountyCities.GridHeaderDiv.style.marginRight = "17px";
                                    rgCountyCities.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                            }
                        }
                    }
                    if (sender.get_id() == "rgCities") {
                        if ($find("<%= rgCities.ClientID %>") != null) {
                            var rgCities = $find("<%= rgCities.ClientID %>");
                            var scrollArea = rgCities.GridDataDiv;
                            var provdecidedHt = browserWinHeight - 150;
                            provdecidedHt = provdecidedHt * 0.34;
                            if (scrollArea != null) {
                                var dataHeight = rgCities.get_masterTableView().get_element().clientHeight;
                                if (provdecidedHt > dataHeight) {
                                    scrollArea.style.height = dataHeight + 17 + "px";
                                    rgCities.GridHeaderDiv.style.marginRight = "0px";
                                    rgCities.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    scrollArea.style.height = provdecidedHt + "px";
                                    rgCities.GridHeaderDiv.style.marginRight = "17px";
                                    rgCities.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                            }
                        }
                    }
                    if (sender.get_id() == "rgCityCounties") {
                        if ($find("<%= rgCityCounties.ClientID %>") != null) {
                            var rgCityCounties = $find("<%= rgCityCounties.ClientID %>");
                            var scrollArea = rgCityCounties.GridDataDiv;
                            var provdecidedHt = browserWinHeight - 150;
                            provdecidedHt = provdecidedHt * 0.24;
                            if (scrollArea != null) {
                                var dataHeight = rgCityCounties.get_masterTableView().get_element().clientHeight;
                                if (provdecidedHt > dataHeight) {
                                    scrollArea.style.height = dataHeight + 17 + "px";
                                    rgCityCounties.GridHeaderDiv.style.marginRight = "0px";
                                    rgCityCounties.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    scrollArea.style.height = provdecidedHt + "px";
                                    rgCityCounties.GridHeaderDiv.style.marginRight = "17px";
                                    rgCityCounties.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                            }
                        }
                    }
                }

                //County - rgCounties

                function lnkAddCounties_OnClientClick(sender, args) {                    
                    ValidatorEnable(document.getElementById("<%= rfvRcbCountyState.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvRtbCounties.ClientID %>"), false);
                    document.getElementById("<%= hfStaCounId.ClientID%>").value = "";
                    if ($find("<%= rcbState.ClientID%>").get_value() != "") {                        
                        $find("<%= rwRcbCountyState.ClientID%>").set_text($find("<%= rcbState.ClientID%>").get_text());
                        $find("<%= rwRcbCountyState.ClientID%>").set_value($find("<%= rcbState.ClientID%>").get_value());
                        $find("<%= rtbCountyStateName.ClientID %>").set_value($find("<%= rcbState.ClientID%>").get_selectedItem().get_attributes().getAttribute("state_name"));
                        $find("<%= rtbCounties.ClientID %>").set_value("");
                        $find("<%= rwRcbCountyState.ClientID%>").disable();
                        $find("<%= rwCounties.ClientID%>").show();
                        $find("<%= rtbCounties.ClientID %>").focus();
                    }
                    else {
                        $find("<%= rwRcbCountyState.ClientID%>").clearSelection();
                        $find("<%= rwRcbCountyState.ClientID%>").clearItems();
                        $find("<%= rtbCountyStateName.ClientID %>").set_value("");
                        $find("<%= rtbCounties.ClientID %>").set_value("");
                        $find("<%= rwRcbCountyState.ClientID%>").enable();
                        $find("<%= rwCounties.ClientID%>").show();
                        $find("<%= rwRcbCountyState.ClientID%>").get_inputDomElement().focus();
                    }
                    $find("<%= rwCounties.ClientID%>").set_title("Add County");
                    return false;
                }

                function BindCounties() {
                    $find("<%=ralpCounties.ClientID %>").show("<%= tblSetupCountiesandCities.ClientID %>");
                    var masterTableView = $find("<%= rgCounties.ClientID%>").get_masterTableView();
                    PageMethods.GetCountiesRecords(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), $find("<%= rcbState.ClientID%>").get_value(), GetCountiesRecordsSuccess, GetCountiesRecordsFailure);
                    return false;
                }

                function GetCountiesRecordsSuccess(result) {
                    var rgCounties = $find("<%= rgCounties.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgCounties.set_virtualItemCount(result[0].RowCount);
                            rgCounties.set_dataSource(result);
                            rgCounties.clearSelectedItems();
                            rgCounties.dataBind();
                            if (rgCounties.get_selectedItems().length == 0) {
                                rgCounties.selectItem(rgCounties.get_dataItems()[0].get_element());
                            }
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyCounties();
                    }
                    setupCountiesandCities_OnGridCreated($find("<%= rgCounties.ClientID%>"), '');
                    $find("<%=ralpCounties.ClientID %>").hide("<%= tblSetupCountiesandCities.ClientID %>");
                    return false;
                }

                function GetCountiesRecordsFailure(result) {
                    $find("<%=ralpCounties.ClientID %>").hide("<%= tblSetupCountiesandCities.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function BindEmptyCounties() {
                    var masterTableView = $find("<%= rgCounties.ClientID%>").get_masterTableView();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    BindEmptyCountyCities();
                    setupCountiesandCities_OnGridCreated($find("<%= rgCounties.ClientID%>"), '');
                    return false;
                }

                function lnkCountiesShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgCounties.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgCounties.ClientID%>").get_element(), "lnkCountiesClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgCounties.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgCounties.ClientID%>").get_element(), "lnkCountiesClearFilter").style.display = "none";
                        clearFilterCounties();
                    }
                    return false;
                }

                function lnkCountiesClearFilter_OnClientClick(sender) {
                    clearFilterCounties();
                    return false;
                }

                function clearFilterCounties() {
                    var rgCounties = $find("<%= rgCounties.ClientID%>");
                    rgCounties.get_masterTableView().get_filterExpressions().clear();
                    var filterRow = $telerik.$(rgCounties.get_element()).find(".rgFilterRow");
                    var county = $telerik.findElement(filterRow[0], "county");
                    var state_code = $telerik.findElement(filterRow[0], "state_code");
                    var state_name = $telerik.findElement(filterRow[0], "state_name");
                    if (county.value != "" || state_code.value != "" || state_name.value != "") {
                        BindCounties();
                    }
                    county.value = "";
                    state_code.value = "";
                    state_name.value = "";
                    return false;
                }

                function imgCountiesRefresh_OnClientClick(sender) {
                    BindCounties();
                    return false;
                }

                function rgCounties_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfStaCounId.ClientID%>").value == args.get_dataItem()["state_id"]) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }             
                }

                function rgCounties_OnCommand(sender, args) {                    
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        BindCounties();
                    }
                    if (args.get_commandName() == "Edit") {
                        var rgCounties = $find("<%= rgCounties.ClientID %>").get_masterTableView();
                        var editedIndex = args.get_commandArgument();
                        document.getElementById("<%= hfStaCounId.ClientID %>").value = rgCounties.get_dataItems()[editedIndex].getDataKeyValue("state_id");
                        rgCounties.clearSelectedItems();
                        rgCounties.get_dataItems()[editedIndex].set_selected(true);
                        $find("<%= rwRcbCountyState.ClientID %>").clearSelection();
                        $find("<%= rwRcbCountyState.ClientID %>").clearItems();
                        $find("<%= rtbCounties.ClientID %>").set_value(rgCounties.get_dataItems()[editedIndex].getDataKeyValue("county"));                        
                        $find("<%= rwRcbCountyState.ClientID %>").set_text(rgCounties.get_dataItems()[editedIndex].getDataKeyValue("state_code"));
                        $find("<%= rwRcbCountyState.ClientID %>").set_value(rgCounties.get_dataItems()[editedIndex].getDataKeyValue("state_id"));
                        $find("<%= rtbCountyStateName.ClientID %>").set_value(rgCounties.get_dataItems()[editedIndex].getDataKeyValue("state_name"));
                        if ($find("<%= rcbState.ClientID%>").get_value() != "") {
                            $find("<%= rwRcbCountyState.ClientID%>").disable();
                        }
                        else {
                            $find("<%= rwRcbCountyState.ClientID%>").enable();
                        }
                        $find("<%= rwCounties.ClientID %>").set_title("Edit - " + rgCounties.get_selectedItems()[0].getDataKeyValue("county"));
                        $find("<%= rwCounties.ClientID %>").show();
                    }
                    if (args.get_commandName() == "Delete") {
                        var state_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("state_id");
                        var county = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("county");
                        if (confirm(" Are you sure you want to delete this county - " + county + "?")) {
                            PageMethods.ManageCounties("DELETE", "",  "", state_id,GetAddCountyRecordsSuccess, GetAddCountyRecordsFailure);
                        }
                    }
                    return false;
                }

                function rgCounties_OnRowSelected(sender, args) {
                    BindCountyCities();
                }

                //County - rgCountyCities  

                function lnkAddCountyCity_OnClientClick(sender, args) {
                    if ($find("<%= rgCounties.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select County");
                        return false;
                    }
                    ValidatorEnable(document.getElementById("<%= rfvCountyCity.ClientID %>"), false);
                    document.getElementById("<%= hfStaCounId.ClientID%>").value = "";
                    document.getElementById("<%= lblCountyCityStateCode.ClientID%>").innerHTML = $find("<%= rgCounties.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("state_code");
                    document.getElementById("<%= lblCountyCityStateName.ClientID%>").innerHTML = $find("<%= rgCounties.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("state_name");
                    document.getElementById("<%= lblCountyCity1.ClientID%>").innerHTML = $find("<%= rgCounties.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("county");
                    $find("<%= rcbCountyCity.ClientID%>").clearSelection();
                    $find("<%= rcbCountyCity.ClientID%>").clearItems();
                    $find("<%= rwCountyCity.ClientID%>").set_title("Add City");
                    $find("<%= rwCountyCity.ClientID%>").show();
                    $find("<%= rcbCountyCity.ClientID%>").get_inputDomElement().focus();
                    return false;
                }

                function BindEmptyCountyCities() {
                    var masterTableView = $find("<%= rgCountyCities.ClientID%>").get_masterTableView();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    $find("<%= rgCountyCities.ClientID %>").GridDataDiv.style.height = "25px";
                }

                function BindCountyCities() {
                    $find("<%=ralpCounties.ClientID %>").show("<%= tblSetupCountiesandCities.ClientID %>");
                    var masterTableView = $find("<%= rgCountyCities.ClientID%>").get_masterTableView();
                    PageMethods.GetCountyCitiesRecords($find("<%= rgCounties.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("state_id"), masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetCountyCitiesRecordsSuccess, GetCountyCitiesRecordsFailure);
                    return false;
                }

                function GetCountyCitiesRecordsSuccess(result) {
                    var rgCountyCities = $find("<%= rgCountyCities.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgCountyCities.set_virtualItemCount(result[0].RowCount);
                            rgCountyCities.set_dataSource(result);
                            rgCountyCities.clearSelectedItems();
                            rgCountyCities.dataBind();
                            if (rgCountyCities.get_selectedItems().length == 0) {
                                rgCountyCities.selectItem(rgCountyCities.get_dataItems()[0].get_element());
                            }
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyCountyCities();
                    }
                    setupCountiesandCities_OnGridCreated($find("<%= rgCountyCities.ClientID%>"), '');
                    $find("<%=ralpCounties.ClientID %>").hide("<%= tblSetupCountiesandCities.ClientID %>");
                    return false;
                }

                function GetCountyCitiesRecordsFailure(result) {
                    $find("<%=ralpCounties.ClientID %>").hide("<%= tblSetupCountiesandCities.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function lnkCountyCitiesShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%= rgCounties.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select county");
                            return false;
                        }
                        $find("<%= rgCountyCities.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgCountyCities.ClientID%>").get_element(), "lnkCountyCitiesClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgCountyCities.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgCountyCities.ClientID%>").get_element(), "lnkCountyCitiesClearFilter").style.display = "none";
                        clearFilterCountyCities();
                    }
                    return false;
                }

                function lnkCountyCitiesClearFilter_OnClientClick(sender) {
                    clearFilterCountyCities();
                    return false;
                }

                function clearFilterCountyCities() {
                    var rgCountyCities = $find("<%= rgCountyCities.ClientID%>");
                    rgCountyCities.get_masterTableView().get_filterExpressions().clear();
                    var filterRow = $telerik.$(rgCountyCities.get_element()).find(".rgFilterRow");
                    var city = $telerik.findElement(filterRow[0], "city");
                    var sta_city_code = $telerik.findElement(filterRow[0], "sta_city_code");
                    var sta_city_name = $telerik.findElement(filterRow[0], "sta_city_name");
                    if (city.value != "" || sta_city_code.value != "" || sta_city_name.value != "") {
                        BindCountyCities();
                    }
                    city.value = "";
                    sta_city_code.value = "";
                    sta_city_name.value = "";
                    return false;
                }

                function imgCountyCitiesRefresh_OnClientClick(sender, args) {
                    if ($find("<%= rgCounties.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select County");
                        return false;
                    }
                    BindCountyCities();
                    return false;
                }

                function rgCountyCities_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfStaCounId.ClientID%>").value == args.get_dataItem()["sta_city_id"]) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function rgCountyCities_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        if ($find("<%= rgCounties.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            args.set_cancel(true);
                        }
                        else {
                            BindCountyCities();
                        }
                    }
                    if (args.get_commandName() == "Edit") {
                        var rgCountyCities = $find("<%= rgCountyCities.ClientID %>").get_masterTableView();
                        var editedIndex = args.get_commandArgument();
                        document.getElementById("<%= hfStaCounId.ClientID %>").value = rgCountyCities.get_dataItems()[editedIndex].get_dataItem()["sta_city_id"];
                        rgCountyCities.clearSelectedItems();
                        rgCountyCities.get_dataItems()[editedIndex].set_selected(true);
                        $find("<%= rcbCountyCity.ClientID %>").clearSelection();
                        $find("<%= rcbCountyCity.ClientID %>").clearItems();
                        $find("<%= rcbCountyCity.ClientID %>").set_text(rgCountyCities.get_dataItems()[editedIndex].get_dataItem()["city"]);
                        document.getElementById("<%= lblCountyCityStateCode.ClientID%>").innerHTML = $find("<%= rgCounties.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("state_code");
                        document.getElementById("<%= lblCountyCityStateName.ClientID%>").innerHTML = $find("<%= rgCounties.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("state_name");
                        document.getElementById("<%= lblCountyCity1.ClientID%>").innerHTML = $find("<%= rgCounties.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("county");
                        $find("<%= rwCountyCity.ClientID %>").set_title("Edit - " + rgCountyCities.get_selectedItems()[0].getDataKeyValue("city"));
                        $find("<%= rwCountyCity.ClientID %>").show();
                    }
                    if (args.get_commandName() == "Delete") {
                        var sta_city_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("sta_city_id");
                        var city = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("city");
                        if (confirm(" Are you sure you want to delete this city - " + city + "?")) {
                            PageMethods.ManageCityCounties("DELETE", sta_city_id, "", ""
                                , GetAddCountyCityRecordsSuccess, GetAddCountyCityRecordsSuccess);
                        }
                    }
                    return false;
                }

                //Cities Tab - rgCities 

                function lnkAddCities_OnClientClick(sender, args) {
                    document.getElementById("<%= hfStaCityId.ClientID%>").value = "";
                    if ($find("<%= rcbState.ClientID%>").get_value() != "") {                        
                        $find("<%= rcbCityState.ClientID%>").set_text($find("<%= rcbState.ClientID%>").get_text());
                        $find("<%= rcbCityState.ClientID%>").set_value($find("<%= rcbState.ClientID%>").get_value());
                        $find("<%= rtbCityStateName.ClientID %>").set_value($find("<%= rcbState.ClientID%>").get_selectedItem().get_attributes().getAttribute("state_name"));
                        $find("<%= rtbCity.ClientID %>").set_value("");
                        $find("<%= rcbCityState.ClientID%>").disable();
                        $find("<%= rwCities.ClientID%>").show();
                        $find("<%= rtbCity.ClientID %>").focus();
                    }
                    else {
                        $find("<%= rcbCityState.ClientID%>").clearSelection();
                        $find("<%= rcbCityState.ClientID%>").clearItems();
                        $find("<%= rtbCityStateName.ClientID %>").set_value("");
                        $find("<%= rtbCity.ClientID %>").set_value("");
                        $find("<%= rcbCityState.ClientID%>").enable();
                        $find("<%= rwCities.ClientID%>").show();
                        $find("<%= rcbCityState.ClientID%>").get_inputDomElement().focus();
                    }
                    ValidatorEnable(document.getElementById("<%= rfvRcbCityState.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvRtbCity.ClientID %>"), false);
                    $find("<%= rwCities.ClientID%>").set_title("Add City");
                    return false;
                }

                function BindEmptyCities() {
                    var masterTableView = $find("<%= rgCities.ClientID%>").get_masterTableView();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    BindEmptyCityCounties();
                }

                function BindCities() {
                    $find("<%=ralpCounties.ClientID %>").show("<%= tblSetupCountiesandCities.ClientID %>");
                    var masterTableView = $find("<%= rgCities.ClientID%>").get_masterTableView();
                    PageMethods.GetCitiesRecords(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(),
                        masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), $find("<%= rcbState.ClientID%>").get_value()
                        , GetCitiesRecordsSuccess, GetCitiesRecordsFailure);
                    return false;
                }

                function GetCitiesRecordsSuccess(result) {
                    var rgCities = $find("<%= rgCities.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgCities.set_virtualItemCount(result[0].RowCount);
                            rgCities.set_dataSource(result);
                            rgCities.clearSelectedItems();
                            rgCities.dataBind();
                            if (rgCities.get_selectedItems().length == 0) {
                                rgCities.selectItem(rgCities.get_dataItems()[0].get_element());
                            }
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyCities();
                    }
                    setupCountiesandCities_OnGridCreated($find("<%= rgCities.ClientID %>"), '');
                    $find("<%=ralpCounties.ClientID %>").hide("<%= tblSetupCountiesandCities.ClientID %>");
                    return false;
                }

                function GetCitiesRecordsFailure(result) {
                    $find("<%=ralpCounties.ClientID %>").hide("<%= tblSetupCountiesandCities.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function imgCitiesRefresh_OnClientClick() {
                    BindCities();
                    return false;
                }

                function lnkCitiesShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgCities.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgCities.ClientID%>").get_element(), "lnkCitiesClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgCities.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgCities.ClientID%>").get_element(), "lnkCitiesClearFilter").style.display = "none";
                        clearFilterCities();
                    }
                    return false;
                }

                function lnkCitiesClearFilter_OnClientClick(sender) {
                    clearFilterCities();
                    return false;
                }

                function clearFilterCities() {
                    var rgCities = $find("<%= rgCities.ClientID%>");
                    rgCities.get_masterTableView().get_filterExpressions().clear();
                    var filterRow = $telerik.$(rgCities.get_element()).find(".rgFilterRow");
                    var city = $telerik.findElement(filterRow[0], "city");
                    var sta_city_code = $telerik.findElement(filterRow[0], "sta_city_code");
                    var sta_city_name = $telerik.findElement(filterRow[0], "sta_city_name");
                    if (city.value != "" || sta_city_code.value != "" || sta_city_name.value != "") {
                        BindCities();
                    }
                    city.value = "";
                    sta_city_code.value = "";
                    sta_city_name.value = "";
                    return false;
                }

                function rgCities_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfStaCityId.ClientID%>").value == args.get_dataItem()["sta_city_id"]) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function rgCities_OnRowSelected(sender, args) {
                    BindCityCounties();
                }

                function rgCities_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        BindCities();
                    }
                    if (args.get_commandName() == "Edit") {
                        var rgCities = $find("<%= rgCities.ClientID %>").get_masterTableView();
                        var editedIndex = args.get_commandArgument();
                        document.getElementById("<%= hfStaCityId.ClientID %>").value = rgCities.get_dataItems()[editedIndex].getDataKeyValue("sta_city_id");
                        rgCities.clearSelectedItems();
                        rgCities.get_dataItems()[editedIndex].set_selected(true);
                        $find("<%= rcbCityState.ClientID %>").clearSelection();
                        $find("<%= rcbCityState.ClientID %>").clearItems();
                        $find("<%= rtbCity.ClientID %>").set_value(rgCities.get_dataItems()[editedIndex].getDataKeyValue("city"));                        
                        $find("<%= rcbCityState.ClientID %>").set_text(rgCities.get_dataItems()[editedIndex].getDataKeyValue("sta_city_code"));
                        $find("<%= rcbCityState.ClientID %>").set_value(rgCities.get_dataItems()[editedIndex].getDataKeyValue("sta_city_id"));
                        $find("<%= rtbCityStateName.ClientID %>").set_value(rgCities.get_dataItems()[editedIndex].getDataKeyValue("sta_city_name"));
                        if ($find("<%= rcbState.ClientID%>").get_value() != "") {
                            $find("<%= rcbCityState.ClientID%>").disable();
                        }
                        else {
                            $find("<%= rcbCityState.ClientID%>").enable();
                        }
                        $find("<%= rwCities.ClientID %>").set_title("Edit - " + rgCities.get_selectedItems()[0].getDataKeyValue("city"));
                        $find("<%= rwCities.ClientID %>").show();
                        return false;
                    }
                    if (args.get_commandName() == "Delete") {
                        var sta_city_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("sta_city_id");
                        var city = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("city");
                        if (confirm(" Are you sure you want to delete this city - " + city + "?")) {
                            PageMethods.ManageCities("DELETE", "", "", sta_city_id
                                , GetAddCitiesRecordsSuccess, GetAddCitiesRecordsFailure);
                        }
                    }
                    return false;
                }

                //Cities - rgCityCounties

                function lnkAddCityCounty_OnClientClick(sender, args) {
                    if ($find("<%= rgCities.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select city");
                        return false;
                    }
                    ValidatorEnable(document.getElementById("<%= rfvRcbCityCounty.ClientID %>"), false);
                    document.getElementById("<%= hfStaCityId.ClientID%>").value = "";
                    document.getElementById("<%= lblCityCountyStateCode.ClientID%>").innerHTML = $find("<%= rgCities.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("sta_city_code");
                    document.getElementById("<%= lblCityCountyStateName.ClientID%>").innerHTML = $find("<%= rgCities.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("sta_city_name");
                    document.getElementById("<%= lblCityCountyCity1.ClientID%>").innerHTML = $find("<%= rgCities.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("city");
                    $find("<%= rcbCityCounty.ClientID%>").clearSelection();
                    $find("<%= rcbCityCounty.ClientID%>").clearItems();
                    $find("<%= rwCityCounty.ClientID%>").set_title("Add County");
                    $find("<%= rwCityCounty.ClientID%>").show();
                    $find("<%= rcbCityCounty.ClientID%>").get_inputDomElement().focus();
                    return false;
                }

                function BindCityCounties() {
                    $find("<%=ralpCounties.ClientID %>").show("<%= tblSetupCountiesandCities.ClientID %>");
                    var masterTableView = $find("<%= rgCityCounties.ClientID%>").get_masterTableView();
                    PageMethods.GetCityCountiesRecords($find("<%= rgCities.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("sta_city_id"),
                        masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList()
                        , GetCityCountiesRecordsSuccess, GetCityCountiesRecordsFailure);
                    return false;
                }

                function GetCityCountiesRecordsSuccess(result) {
                    var rgCityCounties = $find("<%= rgCityCounties.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgCityCounties.set_virtualItemCount(result[0].RowCount);
                            rgCityCounties.set_dataSource(result);
                            rgCityCounties.clearSelectedItems();
                            rgCityCounties.dataBind();
                            if (rgCityCounties.get_selectedItems().length == 0) {
                                rgCityCounties.selectItem(rgCityCounties.get_dataItems()[0].get_element());
                            }
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyCityCounties();
                    }
                    setupCountiesandCities_OnGridCreated($find("<%= rgCityCounties.ClientID%>"), '');
                    $find("<%=ralpCounties.ClientID %>").hide("<%= tblSetupCountiesandCities.ClientID %>");
                    return false;
                }

                function GetCityCountiesRecordsFailure(result) {
                    $find("<%=ralpCounties.ClientID %>").hide("<%= tblSetupCountiesandCities.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function BindEmptyCityCounties() {
                    var masterTableView = $find("<%= rgCityCounties.ClientID%>").get_masterTableView();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    $find("<%= rgCityCounties.ClientID %>").GridDataDiv.style.height = "25px";
                }

                function lnkCityCountiesShowHideFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%= rgCities.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select city");
                            return false;
                        }
                        $find("<%= rgCityCounties.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgCityCounties.ClientID%>").get_element(), "lnkCityCountiesClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgCityCounties.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgCityCounties.ClientID%>").get_element(), "lnkCityCountiesClearFilter").style.display = "none";
                        clearFilterCityCounties();
                    }
                    return false;
                }


                function lnkCityCountiesClearFilter_OnClientClick(sender) {
                    clearFilterCityCounties();
                    return false;
                }

                function clearFilterCityCounties() {
                    var rgCityCounties = $find("<%= rgCityCounties.ClientID%>");
                    rgCityCounties.get_masterTableView().get_filterExpressions().clear();
                    var filterRow = $telerik.$(rgCityCounties.get_element()).find(".rgFilterRow");
                    var county = $telerik.findElement(filterRow[0], "county");
                    var state_code = $telerik.findElement(filterRow[0], "state_code");
                    var state_name = $telerik.findElement(filterRow[0], "state_name");
                    if (county.value != "" || state_code.value != "" || state_name.value != "") {
                        BindCityCounties();
                    }
                    county.value = "";
                    state_code.value = "";
                    state_name.value = "";
                    return false;
                }

                function imgCityCountiesRefresh_OnClientClick(sender) {
                    if ($find("<%= rgCities.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select city");
                        return false;
                    }
                    BindCityCounties();
                    return false;
                }

                function rgCityCounties_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfStaCityId.ClientID%>").value == args.get_dataItem()["state_id"]) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function rgCityCounties_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        if ($find("<%= rgCities.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            args.set_cancel(true);
                        }
                        else {
                            BindCityCounties();
                        }
                    }
                    if (args.get_commandName() == "Edit") {
                        var rgCityCounties = $find("<%= rgCityCounties.ClientID %>").get_masterTableView();
                        var editedIndex = args.get_commandArgument();
                        document.getElementById("<%= hfStaCityId.ClientID %>").value = rgCityCounties.get_dataItems()[editedIndex].get_dataItem()["state_id"];
                        rgCityCounties.clearSelectedItems();
                        rgCityCounties.get_dataItems()[editedIndex].set_selected(true);
                        $find("<%= rcbCityCounty.ClientID %>").clearSelection();
                        $find("<%= rcbCityCounty.ClientID %>").clearItems();
                        $find("<%= rcbCityCounty.ClientID %>").set_text(rgCityCounties.get_dataItems()[editedIndex].get_dataItem()["county"]);
                        document.getElementById("<%= lblCityCountyStateCode.ClientID%>").innerHTML = $find("<%= rgCities.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("sta_city_code");
                        document.getElementById("<%= lblCityCountyStateName.ClientID%>").innerHTML = $find("<%= rgCities.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("sta_city_name");
                        document.getElementById("<%= lblCityCountyCity1.ClientID%>").innerHTML = $find("<%= rgCities.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("city");
                        $find("<%= rwCityCounty.ClientID %>").set_title("Edit - " + rgCityCounties.get_selectedItems()[0].getDataKeyValue("county"));
                        $find("<%= rwCityCounty.ClientID %>").show();
                    }
                    if (args.get_commandName() == "Delete") {
                        var state_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("state_id");
                        var county = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("county");
                        if (confirm(" Are you sure you want to delete this county - " + county + "?")) {
                            PageMethods.ManageCityCounties("DELETE", state_id, "", ""
                                , GetAddCityCountyRecordsSuccess, GetAddCityCountyRecordsFailure);
                        }
                    }
                    return false;
                }

                //Rad Window - Counties                

                function rwRcbCountyState_OnSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbCountyStateName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("state_name"));
                    }
                }

                function rbCountySave_OnClientClicking(sender, args) {
                    ValidatorEnable(document.getElementById("<%= rfvRcbCountyState.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvRtbCounties.ClientID %>"), true);
                    if (!Page_ClientValidate("vgCounty")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpCounties.ClientID %>").show("<%= tblSetupCountiesandCities.ClientID %>");
                        var payroll_state_id = $find("<%= rwRcbCountyState.ClientID%>").get_value();
                        var county = $find("<%= rtbCounties.ClientID%>").get_value();
                        if (document.getElementById("<%= hfStaCounId.ClientID%>").value == "") {
                            PageMethods.ManageCounties("INSERT", county, payroll_state_id, ""
                                , GetAddCountyRecordsSuccess, GetAddCountyRecordsFailure);
                        }
                        else {
                            PageMethods.ManageCounties("UPDATE", county, payroll_state_id, document.getElementById("<%= hfStaCounId.ClientID%>").value
                                , GetAddCountyRecordsSuccess, GetAddCountyRecordsFailure);
                        }
                        return false;
                    }
                }

                function GetAddCountyRecordsSuccess(result) {
                    $find("<%= ralpCounties.ClientID %>").hide("<%= tblSetupCountiesandCities.ClientID %>");
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfStaCounId.ClientID%>").value = result.split("|")[1];
                        $find("<%= rwCounties.ClientID%>").close();
                        BindCounties();
                        return false;
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                }

                function GetAddCountyRecordsFailure(result) {
                    $find("<%= ralpCounties.ClientID %>").hide("<%= tblSetupCountiesandCities.ClientID %>");
                    alert(result.get_message());
                }

                function rbCountyCancel_OnClientClicked() {
                    $find("<%= rwCounties.ClientID %>").close();
                    return false;
                }

                /// Rad Window - City

                function rwRcbCityState_OnSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbCityStateName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("state_name"));
                    }
                }

                function rbCitySave_OnClientClicking(sender, args) {
                    ValidatorEnable(document.getElementById("<%= rfvRcbCityState.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvRtbCity.ClientID %>"), true);
                    if (!Page_ClientValidate("vgCity")) {
                        args.set_cancel(true);                       
                    }
                    $find("<%= ralpCounties.ClientID %>").show("<%= tblSetupCountiesandCities.ClientID %>");                    
                    var payrol_state_id = $find("<%= rcbCityState.ClientID%>").get_value();
                    var city = $find("<%= rtbCity.ClientID%>").get_value();
                    if (document.getElementById("<%= hfStaCityId.ClientID%>").value == "") {
                        PageMethods.ManageCities("INSERT", city, payrol_state_id, ""
                            , GetAddCitiesRecordsSuccess, GetAddCitiesRecordsFailure);
                    }
                    else {
                        PageMethods.ManageCities("UPDATE", city, payrol_state_id, document.getElementById("<%= hfStaCityId.ClientID%>").value
                            , GetAddCitiesRecordsSuccess, GetAddCitiesRecordsFailure);
                    }
                    return false;
                }

                function GetAddCitiesRecordsSuccess(result) {

                    $find("<%= ralpCounties.ClientID %>").hide("<%= tblSetupCountiesandCities.ClientID %>");
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfStaCityId.ClientID%>").value = result.split("|")[1];
                        $find("<%= rwCities.ClientID%>").close();
                        BindCities();
                        return false;
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                }

                function GetAddCitiesRecordsFailure(result) {
                    $find("<%= ralpCounties.ClientID %>").hide("<%= tblSetupCountiesandCities.ClientID %>");
                    alert(result.get_message());
                }

                function rbCityCancel_OnClientClicked() {
                    $find("<%= rwCities.ClientID %>").close();
                    return false;
                }

                //County - City

                function rbCountyCitySave_OnClientClicking(sender, args) {
                    ValidatorEnable(document.getElementById("<%= rfvCountyCity.ClientID %>"), true);
                    if (!Page_ClientValidate("vgCountyCity")) {
                        args.set_cancel(true);                        
                    }
                    $find("<%= ralpCounties.ClientID %>").show("<%= tblSetupCountiesandCities.ClientID %>");
                    var sta_city_id = $find("<%= rcbCountyCity.ClientID%>").get_value();
                    var sta_count_id = $find("<%= rgCounties.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("state_id");
                    if (document.getElementById("<%= hfStaCounId.ClientID%>").value == "") {
                        PageMethods.ManageCityCounties("INSERT", "", sta_count_id, sta_city_id
                            , GetAddCountyCityRecordsSuccess, GetAddCountyCityRecordsFailure);
                    }
                    else {
                        PageMethods.ManageCityCounties("UPDATE", document.getElementById("<%= hfStaCounId.ClientID%>").value, sta_count_id, sta_city_id
                            , GetAddCountyCityRecordsSuccess, GetAddCountyCityRecordsFailure);
                    }
                    return false;
                }

                function GetAddCountyCityRecordsSuccess(result) {
                    $find("<%= ralpCounties.ClientID %>").hide("<%= tblSetupCountiesandCities.ClientID %>");
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfStaCounId.ClientID%>").value = result.split("|")[1];
                        $find("<%= rwCountyCity.ClientID%>").close();
                        BindCountyCities();
                        return false;
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                }

                function GetAddCountyCityRecordsFailure(result) {
                    $find("<%= ralpCounties.ClientID %>").hide("<%= tblSetupCountiesandCities.ClientID %>");
                    alert(result.get_message());
                }

                function rbCountyCityCancel_OnClientClicked(sender, args) {
                    $find("<%= rwCountyCity.ClientID%>").close();
                    return false;
                }

                function rcbCountyCity_OnClientItemsRequesting(sender, args) {
                    args.get_context()["state_id"] = $find("<%= rgCounties.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("state_id");
                    args.get_context()["payrol_sta_id"] = $find("<%= rgCounties.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("payrol_sta_id");
                    args.get_context()["matchStr"] = sender.get_text();
                }

                //City - County

                function rbCityCountySave_OnClientClicking(sender, args) {
                    ValidatorEnable(document.getElementById("<%= rfvRcbCityCounty.ClientID %>"), true);
                    if (!Page_ClientValidate("vgCityCounty")) {
                        args.set_cancel(true);                        
                    }
                    $find("<%= ralpCounties.ClientID %>").show("<%= tblSetupCountiesandCities.ClientID %>");
                    var sta_count_id = $find("<%= rcbCityCounty.ClientID%>").get_value();
                    var sta_city_id = $find("<%= rgCities.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("sta_city_id");
                    if (document.getElementById("<%= hfStaCityId.ClientID%>").value == "") {
                        PageMethods.ManageCityCounties("INSERT", "", sta_count_id, sta_city_id
                            , GetAddCityCountyRecordsSuccess, GetAddCityCountyRecordsFailure);
                    }
                    else {
                        PageMethods.ManageCityCounties("UPDATE", document.getElementById("<%= hfStaCityId.ClientID%>").value, sta_count_id, sta_city_id
                            , GetAddCityCountyRecordsSuccess, GetAddCityCountyRecordsFailure);
                    }
                    return false;
                }

                function GetAddCityCountyRecordsSuccess(result) {
                    $find("<%= ralpCounties.ClientID %>").hide("<%= tblSetupCountiesandCities.ClientID %>");
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfStaCityId.ClientID%>").value = result.split("|")[1];
                        $find("<%= rwCityCounty.ClientID%>").close();
                        BindCityCounties();
                        return false;
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                }

                function GetAddCityCountyRecordsFailure(result) {
                    $find("<%= ralpCounties.ClientID %>").hide("<%= tblSetupCountiesandCities.ClientID %>");
                    alert(result.get_message());
                }

                function rbCityCountyCancel_OnClientClicked(sender, args) {
                    $find("<%= rwCityCounty.ClientID%>").close();
                    return false;
                }

                function rcbCityCounty_OnClientItemsRequesting(sender, args) {
                    args.get_context()["sta_city_id"] = $find("<%= rgCities.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("sta_city_id");
                    args.get_context()["payrol_sta_id"] = $find("<%= rgCities.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("payrol_sta_id");
                    args.get_context()["matchStr"] = sender.get_text();
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblSetupCountiesandCities" runat="server" width="100%">
                <tr>
                    <td>
                        <asp:Label ID="lblState" runat="server" Text="State: "></asp:Label>
                        <telerik:RadComboBox ID="rcbState" runat="server" Width="250px" MarkFirstMatch="true" DropDownWidth="250px" DataValueField="payroll_state_id" DataTextField="state_code"
                            AppendDataBoundItems="true" EnableLoadOnDemand="true" AutoPostBack="false" HighlightTemplatedItems="true" Filter="StartsWith" OnClientItemsRequested="rcbStates_OnClientItemsRequested"
                            TabIndex="1" ChangeTextOnKeyBoardNavigation="true" OnClientDropDownClosed="rcbStates_OnClientDropDownClosed" OnClientSelectedIndexChanged="rcbStates_OnSelectedIndexChanged"
                            OnClientItemsRequesting="rcbStates_OnClientItemsRequesting" EmptyMessage="All States" Height="400px" OnClientKeyPressing="rcbCombo_OnClientKeyPressing">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td style="width: 200px; vertical-align: top" align="left">
                                            <asp:Label ID="lblHdrStateCode" runat="server" Text="State Code">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 200px; vertical-align: top" align="left">
                                            <asp:Label ID="lblHdrStateName" runat="server" Text="State Name">
                                            </asp:Label>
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
                                 <td>
                                      #= Attributes.state_name #
                                   </td>
                                    </tr>
                                    </table>
                            </ClientItemTemplate>
                            <WebServiceSettings Path="SetupCountiesandCities.aspx" Method="StateCombo"></WebServiceSettings>
                        </telerik:RadComboBox>
                        &nbsp;                         
                        <asp:Label ID="lblStatename" Text="Name:" runat="server" />
                        <telerik:RadTextBox ID="rtbStateName" runat="server" ReadOnly="true" Width="200px" MaxLength="40"
                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td></td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadTabStrip ID="rtsSetupCountiesandCities" runat="server" resolvedrendermode="Classic" OnClientTabSelected="rtsSetupCountiesandCities_OnClientTabSelected"
                            MultiPageID="rmpSetupCountiesandCities"
                            Width="100%" SelectedIndex="0">
                            <Tabs>
                                <telerik:RadTab Text="Counties" Value="Counties" Selected="true" PageViewID="rpvSetupCounties">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Cities" Value="Cities" PageViewID="rpvSetupCities">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadMultiPage ID="rmpSetupCountiesandCities" runat="server" SelectedIndex="0">
                            <telerik:RadPageView ID="rpvSetupCounties" runat="server">
                                <table id="tblCounties" runat="server" style="table-layout: fixed;">
                                    <tr>
                                        <td style="vertical-align: top;">
                                            <telerik:RadGrid ID="rgCounties" runat="server" Width="700px"
                                                AllowMultiColumnSorting="true" GridLines="None"
                                                GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                                                AllowSorting="true" PageSize="50" AllowPaging="true">
                                                <PagerStyle AlwaysVisible="true" />
                                                <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="setupCountiesandCities_OnGridCreated" OnRowSelected="rgCounties_OnRowSelected"
                                                        OnRowDataBound="rgCounties_OnRowDataBound" OnCommand="rgCounties_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                    ClientDataKeyNames="state_id,county,state_code,state_name,payrol_sta_id"
                                                    TableLayout="Fixed">
                                                    <NoRecordsTemplate>
                                                        <center>
                                                        No Records to Display
                                                    </center>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table width="100%" runat="server">
                                                            <tr>
                                                                <td style="width: 1px">
                                                                    <asp:ImageButton ID="ibAddNewRecordsCounties" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add County" OnClientClick="return lnkAddCounties_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lbAddNewRecordsCounties" runat="server" OnClientClick="return lnkAddCounties_OnClientClick(this);"
                                                                        Text="Add County" ToolTip="Add County" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 10px;">
                                                                    <asp:LinkButton ID="lnkCountiesClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkCountiesClearFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkCountiesShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkCountiesShowHideFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 20px;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgCountiesRefresh_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton"
                                                            UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="center" VerticalAlign="Top" Width="15px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridBoundColumn HeaderText="State Code" AllowSorting="true" FilterControlWidth="65%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="state_code">
                                                            <HeaderStyle Width="40px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="State Name" AllowSorting="true" FilterControlWidth="85%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="state_name">
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="County" AllowSorting="true" FilterControlWidth="85%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="county">
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgCountyCities" runat="server" Width="700px"
                                                AllowMultiColumnSorting="true" GridLines="None"
                                                GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                                                AllowSorting="true" PageSize="50" AllowPaging="true">
                                                <PagerStyle AlwaysVisible="true" />
                                                <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="setupCountiesandCities_OnGridCreated" OnRowDataBound="rgCountyCities_OnRowDataBound" OnCommand="rgCountyCities_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                    ClientDataKeyNames="sta_city_id,city,sta_city_code,sta_city_name"
                                                    TableLayout="Fixed">
                                                    <NoRecordsTemplate>
                                                        <center>
                                                        No Records to Display
                                                    </center>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table width="100%" runat="server">
                                                            <tr>
                                                                <td style="width: 1px">
                                                                    <asp:ImageButton ID="ibAddNewRecordsCountyCities" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add City" OnClientClick="return lnkAddCountyCity_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkAddNewRecordsCountyCities" runat="server" OnClientClick="return lnkAddCountyCity_OnClientClick(this);"
                                                                        Text="Add City" ToolTip="Add City" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 10px;">
                                                                    <asp:LinkButton ID="lnkCountyCitiesClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkCountyCitiesClearFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkCountyCitiesShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkCountyCitiesShowHideFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 20px;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgCountyCitiesRefresh_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton"
                                                            UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="center" VerticalAlign="Top" Width="15px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridBoundColumn HeaderText="State Code" AllowSorting="true" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="sta_city_code">
                                                            <HeaderStyle Width="40px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="State Name" AllowSorting="true" FilterControlWidth="85%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="sta_city_name">
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="City" AllowSorting="true" FilterControlWidth="85%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="city">
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvCities" runat="server">
                                <table id="tblCities" runat="server" style="table-layout: fixed;">
                                    <tr>
                                        <td style="vertical-align: top;">
                                            <telerik:RadGrid ID="rgCities" runat="server" Width="700px"
                                                AllowMultiColumnSorting="true" GridLines="None"
                                                GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                                                AllowSorting="true" PageSize="50" AllowPaging="true">
                                                <PagerStyle AlwaysVisible="true" />
                                                <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="setupCountiesandCities_OnGridCreated" OnRowDataBound="rgCities_OnRowDataBound" OnCommand="rgCities_OnCommand"
                                                        OnRowSelected="rgCities_OnRowSelected" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                    ClientDataKeyNames="sta_city_id,city,sta_city_code,sta_city_name,payrol_sta_id"
                                                    TableLayout="Fixed">
                                                    <NoRecordsTemplate>
                                                        <center>
                                                        No Records to Display
                                                    </center>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table width="100%" runat="server">
                                                            <tr>
                                                                <td style="width: 1px">
                                                                    <asp:ImageButton ID="ibAddNewRecordsCities" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add City" OnClientClick="return lnkAddCities_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lbAddNewRecordsCities" runat="server" OnClientClick="return lnkAddCities_OnClientClick(this);"
                                                                        Text="Add City" ToolTip="Add City" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 10px;">
                                                                    <asp:LinkButton ID="lnkCitiesClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkCitiesClearFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkCitiesShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkCitiesShowHideFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 20px;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgCitiesRefresh_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton"
                                                            UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="center" VerticalAlign="Top" Width="15px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridBoundColumn HeaderText="State Code" AllowSorting="true" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="sta_city_code">
                                                            <HeaderStyle Width="40px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="State Name" AllowSorting="true" FilterControlWidth="85%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="sta_city_name">
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="City" AllowSorting="true" FilterControlWidth="85%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="city">
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgCityCounties" runat="server" Width="700px"
                                                AllowMultiColumnSorting="true" GridLines="None"
                                                GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                                                AllowSorting="true" PageSize="50" AllowPaging="true">
                                                <PagerStyle AlwaysVisible="true" />
                                                <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="setupCountiesandCities_OnGridCreated" OnRowDataBound="rgCityCounties_OnRowDataBound" OnCommand="rgCityCounties_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                    ClientDataKeyNames="state_id,county,state_code,state_name"
                                                    TableLayout="Fixed">
                                                    <NoRecordsTemplate>
                                                        <center>
                                                        No Records to Display
                                                    </center>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table width="100%" runat="server">
                                                            <tr>
                                                                <td style="width: 1px">
                                                                    <asp:ImageButton ID="ibAddNewRecordsCityCounties" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add County" OnClientClick="return lnkAddCityCounty_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lbAddNewRecordsCityCounties" runat="server" OnClientClick="return lnkAddCityCounty_OnClientClick(this);"
                                                                        Text="Add County" ToolTip="Add County" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 10px;">
                                                                    <asp:LinkButton ID="lnkCityCountiesClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkCityCountiesClearFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkCityCountiesShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkCityCountiesShowHideFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 20px;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgCityCountiesRefresh_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton"
                                                            UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="center" VerticalAlign="Top" Width="15px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridBoundColumn HeaderText="State Code" AllowSorting="true" FilterControlWidth="60%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="state_code">
                                                            <HeaderStyle Width="40px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="State Name" AllowSorting="true" FilterControlWidth="85%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="state_name">
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="County" AllowSorting="true" FilterControlWidth="85%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="county">
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" />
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
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwCounties" runat="server" Modal="true" VisibleStatusbar="false" Behaviors="Move,Close"
                            KeepInScreenBounds="true" Width="530px" Height="180px">
                            <ContentTemplate>
                                <table>
                                    <tr>
                                        <td style="width: 55px;" align="left" valign="top">
                                            <asp:Label ID="lblrwState" runat="server" Text="State :"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="width: 220px;">
                                            <telerik:RadComboBox ID="rwRcbCountyState" runat="server" Width="200px" MarkFirstMatch="true" DropDownWidth="200px" DataValueField="payroll_state_id" DataTextField="state_code"
                                                AppendDataBoundItems="true" EnableLoadOnDemand="true" AutoPostBack="false" HighlightTemplatedItems="true" Filter="StartsWith"
                                                TabIndex="1" ChangeTextOnKeyBoardNavigation="true" OnClientSelectedIndexChanged="rwRcbCountyState_OnSelectedIndexChanged" OnClientItemsRequested="rcbStates_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbStates_OnClientItemsRequesting" EmptyMessage="Select" Height="250px" OnClientKeyPressing="rcbCombo_OnClientKeyPressing">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px; vertical-align: top" align="left">
                                                                <asp:Label ID="lblHdrCounStateCode" runat="server" Text="State Code">
                                                                </asp:Label>
                                                            </td>
                                                            <td style="width: 200px; vertical-align: top" align="left">
                                                                <asp:Label ID="lblHdrCounStateName" runat="server" Text="State Name">
                                                                </asp:Label>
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
                                 <td align="left" style="width: 200px;">
                                      #= Attributes.state_name #
                                   </td>
                                    </tr>
                                    </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="SetupCountiesandCities.aspx" Method="StateCombo"></WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblRcbCountyState" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td style="width: 55px" align="left" valign="top">
                                            <asp:Label ID="lblrwStateName" runat="server" Text="Name :"></asp:Label>
                                        </td>
                                        <td style="width: 200px" align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbCountyStateName" runat="server" Width="150px" ReadOnly="true" MaxLength="40"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top"></td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvRcbCountyState" runat="server" Display="Dynamic" ControlToValidate="rwRcbCountyState"
                                                ErrorMessage="Please select State " ForeColor="Red" ValidationGroup="vgCounty"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 55px" align="left" valign="top">
                                            <asp:Label ID="lblrwCounties" runat="server" Text="County :"></asp:Label>
                                        </td>
                                        <td style="width: 104px" align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbCounties" runat="server" TabIndex="2" Width="200px" MaxLength="40"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblRtbCounty" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top"></td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvRtbCounties" runat="server" Display="Dynamic" ControlToValidate="rtbCounties"
                                                ErrorMessage="Please enter county " ForeColor="Red" ValidationGroup="vgCounty"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="4" align="center" style="padding-top: 10px">
                                            <telerik:RadButton ID="rbCountySave" runat="server" Text="Save" AutoPostBack="false" ToolTip=" Save " Width="80px" TabIndex="3"
                                                OnClientClicking="rbCountySave_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCountyCancel" runat="server" Text="Cancel" AutoPostBack="false" ToolTip="Cancel" Width="80px" TabIndex="4"
                                                OnClientClicked="rbCountyCancel_OnClientClicked">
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
                        <telerik:RadWindow ID="rwCities" runat="server" Modal="true" VisibleStatusbar="false" Behaviors="Move,Close"
                            KeepInScreenBounds="true" Width="530px" Height="180px">
                            <ContentTemplate>
                                <table>
                                    <tr>
                                        <td style="width: 55px;" align="left" valign="top">
                                            <asp:Label ID="lblCityState" runat="server" Text="State :"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="width: 220px;">
                                            <telerik:RadComboBox ID="rcbCityState" runat="server" Width="200px" MarkFirstMatch="true" DropDownWidth="200px" DataValueField="payroll_state_id" DataTextField="state_code"
                                                AppendDataBoundItems="true" EnableLoadOnDemand="true" AutoPostBack="false" HighlightTemplatedItems="true" Filter="StartsWith"
                                                TabIndex="1" ChangeTextOnKeyBoardNavigation="true" OnClientSelectedIndexChanged="rwRcbCityState_OnSelectedIndexChanged" OnClientItemsRequested="rcbStates_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbStates_OnClientItemsRequesting" EmptyMessage="Select" Height="250px" OnClientKeyPressing="rcbCombo_OnClientKeyPressing">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px; vertical-align: top" align="left">
                                                                <asp:Label ID="lblHdrCityStateCode" runat="server" Text="State Code">
                                                                </asp:Label>
                                                            </td>
                                                            <td style="width: 200px; vertical-align: top" align="left">
                                                                <asp:Label ID="lblHdrCityStateName" runat="server" Text="State Name">
                                                                </asp:Label>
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
                                   <td align="left" style="width: 200px;">
                                      #= Attributes.state_name #
                                   </td>
                                    </tr>
                                    </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="SetupCountiesandCities.aspx" Method="StateCombo"></WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblRcbCityState" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="width: 55px;">
                                            <asp:Label ID="lblCityName" runat="server" Text="Name :"></asp:Label>
                                        </td>
                                        <td style="width: 220px" align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbCityStateName" runat="server" Width="150px" ReadOnly="true" MaxLength="40"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top"></td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvRcbCityState" runat="server" Display="Dynamic" ControlToValidate="rcbCityState"
                                                ErrorMessage="Please select State " ForeColor="Red" ValidationGroup="vgCity"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 55px" align="left" valign="top">
                                            <asp:Label ID="lblCity" runat="server" Text="City :"></asp:Label>
                                        </td>
                                        <td style="width: 104px" align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbCity" runat="server" TabIndex="2" Width="200px" MaxLength="40"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblRtbCity" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top"></td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvRtbCity" runat="server" Display="Dynamic" ControlToValidate="rtbCity"
                                                ErrorMessage="Please enter city " ForeColor="Red" ValidationGroup="vgCity"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="4" align="center" style="padding-top: 10px">
                                            <telerik:RadButton ID="rbCitySave" runat="server" Text="Save" AutoPostBack="false" ToolTip=" Save " Width="80px" TabIndex="3"
                                                OnClientClicking="rbCitySave_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCityCancel" runat="server" Text="Cancel" AutoPostBack="false" ToolTip="Cancel" Width="80px" TabIndex="4"
                                                OnClientClicked="rbCityCancel_OnClientClicked">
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
                        <telerik:RadWindow ID="rwCityCounty" runat="server" Modal="true" VisibleStatusbar="false" Behaviors="Move,Close"
                            KeepInScreenBounds="true" Width="450px" Height="180px">
                            <ContentTemplate>
                                <table>
                                    <tr>
                                        <td align="left" valign="top" style="width: 50px">
                                            <asp:Label ID="lblCityCountyState" runat="server" Text="State :"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="width: 50px">
                                            <asp:Label ID="lblCityCountyStateCode" runat="server" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="width: 50px">
                                            <asp:Label ID="lblCityCountyName" runat="server" Text="Name :"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="width: 50px">
                                            <asp:Label ID="lblCityCountyStateName" runat="server" SkinID="NoBold" Width="150px"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td style="width: 50px" align="left" valign="top">
                                            <asp:Label ID="lblCityCountyCity" runat="server" Text="City :"></asp:Label>
                                        </td>
                                        <td style="width: 104px" align="left" valign="top">
                                            <asp:Label ID="lblCityCountyCity1" runat="server" SkinID="NoBold" Width="150px"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td style="width: 55px" align="left" valign="top">
                                            <asp:Label ID="lblCityCounty" runat="server" Text="County :" Width="55px"></asp:Label>
                                        </td>
                                        <td style="width: 220px" align="left" valign="top" colspan="4">
                                            <telerik:RadComboBox ID="rcbCityCounty" runat="server" Width="200px" MarkFirstMatch="true" DropDownWidth="200px" DataValueField="sta_coun_id" DataTextField="county"
                                                AppendDataBoundItems="true" EnableLoadOnDemand="true" AutoPostBack="false" HighlightTemplatedItems="true" Filter="StartsWith"
                                                TabIndex="1" ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequested="rcbStates_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbCityCounty_OnClientItemsRequesting" EmptyMessage="Select" Height="225px" OnClientKeyPressing="rcbCombo_OnClientKeyPressing">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 200px; vertical-align: top" align="left">
                                                                <asp:Label ID="lblHdrCityCounty" runat="server" Text="County">
                                                                </asp:Label>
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
                                    </tr>
                                    </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="SetupCountiesandCities.aspx" Method="CountyCombo"></WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblRcbCityCounty" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top"></td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvRcbCityCounty" runat="server" Display="Dynamic" ControlToValidate="rcbCityCounty"
                                                ErrorMessage="Please select County " ForeColor="Red" ValidationGroup="vgCityCounty"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="center" style="padding-top: 10px; padding-left: 95px;" colspan="4">
                                            <telerik:RadButton ID="rbCityCountySave" runat="server" Text="Save" AutoPostBack="false" ToolTip=" Save " Width="80px" TabIndex="2"
                                                OnClientClicking="rbCityCountySave_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCityCountyCancel" runat="server" Text="Cancel" AutoPostBack="false" ToolTip="Cancel" Width="80px" TabIndex="3"
                                                OnClientClicked="rbCityCountyCancel_OnClientClicked">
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
                        <telerik:RadWindow ID="rwCountyCity" runat="server" Modal="true" VisibleStatusbar="false" Behaviors="Move,Close"
                            KeepInScreenBounds="true" Width="450px" Height="180px">
                            <ContentTemplate>
                                <table>
                                    <tr>
                                        <td align="left" valign="top" style="width: 50px;">
                                            <asp:Label ID="lblCountyCityState" runat="server" Text="State :"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="width: 50px;">
                                            <asp:Label ID="lblCountyCityStateCode" runat="server" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td style="width: 50px;" align="left" valign="top">
                                            <asp:Label ID="lblCountyCityName" runat="server" Text="Name :"></asp:Label>
                                        </td>
                                        <td style="width: 50px;" align="left" valign="top">
                                            <asp:Label ID="lblCountyCityStateName" runat="server" SkinID="NoBold" Width="150px"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td style="width: 50px;" align="left" valign="top">
                                            <asp:Label ID="lblCountyCity" runat="server" Text="County :"></asp:Label>
                                        </td>
                                        <td style="width: 50px;" align="left" valign="top">
                                            <asp:Label ID="lblCountyCity1" runat="server" SkinID="NoBold" Width="150px"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td style="width: 50px;" align="left" valign="top">
                                            <asp:Label ID="lblCounty" runat="server" Text="City :" Width="45px"></asp:Label>
                                        </td>
                                        <td style="width: 220px" align="left" valign="top" colspan="4">
                                            <telerik:RadComboBox ID="rcbCountyCity" runat="server" Width="200px" MarkFirstMatch="true" DropDownWidth="200px" DataValueField="sta_city_id" DataTextField="city"
                                                AppendDataBoundItems="true" EnableLoadOnDemand="true" AutoPostBack="false" HighlightTemplatedItems="true" Filter="StartsWith"
                                                TabIndex="1" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbCombo_OnClientKeyPressing" OnClientItemsRequested="rcbStates_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbCountyCity_OnClientItemsRequesting" EmptyMessage="Select" Height="225px">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 200px; vertical-align: top" align="left">
                                                                <asp:Label ID="lblHdrCountyCity" runat="server" Text="City">
                                                                </asp:Label>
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
                                    </tr>
                                    </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="SetupCountiesandCities.aspx" Method="CityCombo"></WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblRcbCountyCity" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top"></td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvCountyCity" runat="server" Display="Dynamic" ControlToValidate="rcbCountyCity"
                                                ErrorMessage="Please select City " ForeColor="Red" ValidationGroup="vgCountyCity"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="padding-top: 10px; padding-left: 95px;" align="center" colspan="4">
                                            <telerik:RadButton ID="rbCountyCitySave" runat="server" Text="Save" AutoPostBack="false" ToolTip=" Save " Width="80px" TabIndex="2"
                                                OnClientClicking="rbCountyCitySave_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCountyCityCancel" runat="server" Text="Cancel" AutoPostBack="false" ToolTip="Cancel" Width="80px" TabIndex="3"
                                                OnClientClicked="rbCountyCityCancel_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfStaCounId" runat="server" />
            <asp:HiddenField ID="hfStaCityId" runat="server" />
        </div>
    </form>
</body>
</html>
