<%@ Page Language="VB" AutoEventWireup="false" CodeFile="WebActionConfiguration.aspx.vb" Inherits="Admin_WebActionConfiguration" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmWebActionConf" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmWebActionConf" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpWebActionConf" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramWebActionConf" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblWebActionConf">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblWebActionConf" LoadingPanelID="ralpWebActionConf" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="rgApplication">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="rgApplication" LoadingPanelID="ralpWebActionConf" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="rgController">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="rgController" LoadingPanelID="ralpWebActionConf" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="rgControllerUsages">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="rgControllerUsages" LoadingPanelID="ralpWebActionConf" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="divControlAccess">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="divControlAccess" LoadingPanelID="ralpWebActionConf" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="rgAction">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="rgAction" LoadingPanelID="ralpWebActionConf" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="divActionAccess">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="divActionAccess" LoadingPanelID="ralpWebActionConf" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="rgAPI">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="rgAPI" LoadingPanelID="ralpWebActionConf" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbWebActionConf" runat="server">
                <script language="javascript" type="text/javascript"> 
                    var contID = "";
                    var rgActID = "";
                    var applicationName;
                    var controllerName;
                    var actionName;
                    var fldMsg;
                    var titMsg;
                    var title;
                    var appType;
                    var APIXML = "";
                    var removeSelAPI = true;

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        if ($find("<%= rgApplication.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgApplication.ClientID %>").get_element(), "lnkApplicationFilter").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgApplication.ClientID %>").get_element(), "lnkApplicationFilter").click();
                            }
                        }
                        if ($find("<%= rgController.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgController.ClientID %>").get_element(), "lnkCntrlFilter").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgController.ClientID %>").get_element(), "lnkCntrlFilter").click();
                            }
                        }
                        if ($find("<%= rgControllerUsages.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgControllerUsages.ClientID %>").get_element(), "lnkCntrlUsgFilter").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgControllerUsages.ClientID %>").get_element(), "lnkCntrlUsgFilter").click();
                            }
                        }
                        if ($find("<%= rgAction.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgAction.ClientID %>").get_element(), "lnkActionFilter").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgAction.ClientID %>").get_element(), "lnkActionFilter").click();
                            }
                            if ($find("<%= rgAPI.ClientID %>") != null) {
                                if ($telerik.findElement($find("<%= rgAPI.ClientID %>").get_element(), "lnkAPIFilter").innerHTML == "Hide Filter") {
                                    $telerik.findElement($find("<%= rgAPI.ClientID %>").get_element(), "lnkAPIFilter").click();
                                }
                            }
                            if ($find("<%= rgAPIUsages.ClientID %>") != null) {
                                if ($telerik.findElement($find("<%= rgAPIUsages.ClientID %>").get_element(), "lnkAPIUsagesFilter").innerHTML == "Hide Filter") {
                                    $telerik.findElement($find("<%= rgAPIUsages.ClientID %>").get_element(), "lnkAPIUsagesFilter").click();
                                }
                            }
                        }
                        BindApplicationGrid();
                    }

                    function RedirectToWelcomeScreen() {
                        var url = location.href;
                        var urlParts = url.split("/");
                        var refLoc = '';
                        if (urlParts[2].substr(9, 1) == ":") {
                            refLoc = "/" + urlParts[3];
                        }
                        window.top.location.href = urlParts[0] + "//" + urlParts[2] + refLoc + "/WelcomeScreen.aspx";
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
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

                    function GridCreated(sender, args) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        var scrollArea = sender.GridDataDiv;
                        var window = args;
                        if ((sender.get_id() == "rgApplication") || (sender.get_id() == "rgControllerUsages") || (sender.get_id() == "rgAPI")) {
                            if (scrollArea != null) {
                                scrollArea.style.height = "75" + "px";
                            }
                        }
                        if ((sender.get_id() == "rgController") || (sender.get_id() == "rgAction")) {
                            if (scrollArea != null) {
                                scrollArea.style.height = "300" + "px";
                            }
                        }
                        else if ((sender.get_id() == "rgAPIUsages")) {
                            SetHeight();
                            if (window != null) {
                                window.set_height(document.getElementById("<%= tblActionConfig.ClientID %>").clientHeight + 70 + "px");
                            }
                        }
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function SetHeight(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        if (scrollArea != null) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                        }
                        else {
                            scrollArea.style.height = (150 * 0.67) + "px";
                        }
                    }

                    //=============================================================== Application Grid - START ===============================================================

                    function BindEmptyApplicationGrid() {
                        var rgApplication = $find("<%= rgApplication.ClientID %>").get_masterTableView();
                        rgApplication.clearSelectedItems();
                        rgApplication.set_virtualItemCount(0);
                        rgApplication.set_dataSource(new Array());
                        rgApplication.dataBind();
                        BindEmptyControllerGrid();
                        GridCreated($find("<%= rgApplication.ClientID%>"), '');
                        $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgApplication.ClientID %>");
                        return false;
                    }

                    function BindApplicationGrid(sender, args) {
                        var masterTableView = $find("<%= rgApplication.ClientID %>").get_masterTableView();
                        $find("<%=ralpWebActionConf.ClientID %>").show("<%= rgApplication.ClientID %>");
                        PageMethods.GetApplicationName(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetApplicationNameSuccess, GetApplicationNameFailure);
                    }

                    function GetApplicationNameSuccess(result) {
                        var rgApplication = $find("<%= rgApplication.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgApplication.set_dataSource(result);
                                rgApplication.set_virtualItemCount(result[0].RowCount);
                                rgApplication.clearSelectedItems();
                                rgApplication.dataBind();
                                GridCreated($find("<%= rgApplication.ClientID%>"), '');
                                rgApplication.get_dataItems()[0].set_selected(true);
                            }
                            else {
                                $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgApplication.ClientID %>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyApplicationGrid();
                            $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgApplication.ClientID %>");
                            return false;
                        }
                        $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgApplication.ClientID %>");
                    }

                    function GetApplicationNameFailure(result) {
                        $find("<%=ralpWebActionConf.ClientID %>").hide("<%= tblWebActionConf.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function lnkApplicationFilter_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgApplication.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgApplication.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                        }
                        else {
                            $find("<%= rgApplication.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgApplication.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                            clearFilterApplicationConfig();
                        }
                        return false;
                    }

                    function lnkClearFilter_OnClientClick(sender) {
                        clearFilterApplicationConfig();
                        return false;
                    }

                    function clearFilterApplicationConfig() {
                        var rgApplication = $find("<%= rgApplication.ClientID %>");
                        var filterRow = $telerik.$(rgApplication.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "application_name").value = "";
                        $telerik.findElement(filterRow[0], "type").value = "";
                        rgApplication.get_masterTableView().get_filterExpressions().clear();
                        BindApplicationGrid();
                        return false;
                    }

                    function imgRefAppGrid_OnClientClick(sender) {
                        BindApplicationGrid();
                        return false;
                    }

                    function ibAddNewApplication_OnClientClick(sender) {
                        document.getElementById("<%= hfActionMode.ClientID %>").value = "";
                        $find("<%= rtbApplicationName.ClientID %>").set_value("");
                        $find("<%= rcbAppType.ClientID %>").clearSelection();
                        $find("<%= rcbAppType.ClientID %>").set_value("");
                        ValidatorEnable(document.getElementById("<%= rfvApplicationName.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvAppType.ClientID %>"), false);

                        $find("<%= rwApplication.ClientID %>").set_title("Add Application");
                        $find("<%= rwApplication.ClientID %>").show();
                        return false;
                    }

                    function rgApplication_OnCommand(sender, args) {
                        var rgApplication = $find("<%= rgApplication.ClientID %>").get_masterTableView();
                        args.set_cancel(true);

                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindApplicationGrid();
                        }
                        if (args.get_commandName() == "Edit") {
                            $find("<%= rwApplication.ClientID %>").set_title("Edit Application");
                            var editedIndex = args.get_commandArgument();
                            sender.clearSelectedItems();
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[editedIndex].get_element());
                            var appName = $find("rgApplication").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["application_name"];
                            var rcbAppType = $find("<%=rcbAppType.ClientID %>");
                            rcbAppType.set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("type"));
                            rcbAppType.set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("type"));

                            if (appName != null) {
                                $find("<%= rtbApplicationName.ClientID %>").set_value(appName);
                            }
                            else {
                                $find("<%= rtbApplicationName.ClientID %>").set_value("");
                            }
                            $find("<%= rwApplication.ClientID %>").show();
                            document.getElementById("<%= hfActionMode.ClientID %>").value = $find("rgApplication").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["app_id"];
                        }
                        if (args.get_commandName() == "Delete") {
                            if (confirm("Are you sure you want to delete this Application - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("application_name") + "?")) {
                                var res = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("app_id");
                                PageMethods.InsertUpdDelApplication("", "", res, "DELETE", InsertUpdDelApplicationSuccess, GetApplicationNameFailure);
                            }
                        }
                    }

                    function rbApplicationSave_OnClientClick(sender, args) {
                        var mode = "";
                        var appID;

                        ValidatorEnable(document.getElementById("<%= rfvApplicationName.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvAppType.ClientID %>"), true);
                        if (!Page_ClientValidate("vgApplication")) {
                            return false;
                        }
                        else {
                            if (document.getElementById("<%= hfActionMode.ClientID %>").value == "") {
                                mode = "INSERT";
                                appID = "";
                            }
                            else {
                                mode = "UPDATE";
                                appID = document.getElementById("<%= hfActionMode.ClientID %>").value;
                            }
                            var rcbAppType = $find("<%= rcbAppType.ClientID %>").get_value();
                            var rtbApplicationName = $find("<%= rtbApplicationName.ClientID %>").get_value();
                            PageMethods.InsertUpdDelApplication(rtbApplicationName, rcbAppType, appID, mode, InsertUpdDelApplicationSuccess, GetApplicationNameFailure);
                            $find("<%= ralpWebActionConf.ClientID %>").show("<%=rgApplication.ClientID %>");
                            return false;
                        }
                    }

                    function InsertUpdDelApplicationSuccess(result) {
                        $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgApplication.ClientID %>");
                        if (result.split("|")[0] == "SUCCESS") {
                            $find("<%= rwApplication.ClientID %>").close();
                            BindApplicationGrid();
                            return false;
                        }
                        else {
                            alert(result);
                        }
                    }

                    function rbApplicationCancel_OnClientClick() {
                        $find("<%= rwApplication.ClientID %>").close();
                    }

                    function rgApplication_OnRowSelected(sender, args, Index) {
                        applicationName = args.getDataKeyValue("application_name");
                        $('#rgAPI_ctl00_ctl02_ctl00_lbAddNewAPI').text("API Usages");
                        appType = args.getDataKeyValue("type");
                        if (appType == "API") {
                            $('#rgAPI_ctl00_ctl02_ctl00_ibAddNewAPI').css('display', 'none');
                            $('#rgAPI_ctl00_ctl02_ctl00_lbAddNewAPI').addClass('cursordisable');
                        }
                        else {
                            $('#rgAPI_ctl00_ctl02_ctl00_ibAddNewAPI').css('display', '');
                            $('#rgAPI_ctl00_ctl02_ctl00_lbAddNewAPI').removeClass('cursordisable');
                        }
                        BindControllerGrid();

                    }

                    function rgApplication_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfAppID.ClientID%>").value == args.get_item()["app_id"]) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                        }
                    }

                    function rwApplication_OnClientClose(sender, args) {
                        $find("<%= rtbApplicationName.ClientID %>").set_value("");
                        $find("<%= rcbAppType.ClientID %>").set_value("");
                        ValidatorEnable(document.getElementById("<%= rfvApplicationName.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvAppType.ClientID %>"), false);
                    }

                    //=============================================================== Application Grid - END ===============================================================

                    //=============================================================== Controller Grid - START ===============================================================

                    function BindEmptyControllerGrid() {
                        var rgController = $find("<%= rgController.ClientID %>").get_masterTableView();
                        rgController.set_virtualItemCount(0);
                        rgController.set_dataSource(new Array());
                        rgController.dataBind();
                        BindEmptyControllerUsagesGrid();
                        BindEmptyActionGrid();
                        GridCreated($find("<%= rgController.ClientID%>"), '');
                        return false;
                    }

                    function BindControllerGrid(sender, args) {
                        var masterTableView = $find("<%= rgController.ClientID %>").get_masterTableView();
                        $find("<%= ralpWebActionConf.ClientID %>").show("<%= rgController.ClientID %>");
                        var rgApplication = $find("<%= rgApplication.ClientID%>").get_masterTableView();
                        if (rgApplication.get_dataItems().length > 0) {
                            var appId = rgApplication.get_selectedItems()[0].getDataKeyValue("app_id");
                            document.getElementById("<%=hfAppID.ClientID %>").value = appId;
                        }
                        PageMethods.GetControllerName(appId, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetControllerNameSuccess, GetApplicationNameFailure);
                        return false;
                    }

                    function GetControllerNameSuccess(result) {
                        var rgController = $find("<%= rgController.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgController.set_dataSource(result);
                                rgController.set_virtualItemCount(result[0].RowCount);
                                rgController.clearSelectedItems();
                                rgController.dataBind();
                                GridCreated($find("<%= rgController.ClientID%>"), '');
                                rgController.get_dataItems()[0].set_selected(true);
                            }
                            else {
                                $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgController.ClientID %>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyControllerGrid();
                            $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgController.ClientID %>");
                            return false;
                        }
                        $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgController.ClientID %>");
                    }

                    function lnkCntrlFilter_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgController.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgController.ClientID%>").get_element(), "lnkClearFilterCtlr").style.display = "";
                        }
                        else {
                            $find("<%= rgController.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgController.ClientID%>").get_element(), "lnkClearFilterCtlr").style.display = "none";
                            clearFilterCntrlr();
                        }
                        return false;
                    }

                    function lnkClearFilterCtlr_OnClientClick(sender) {
                        clearFilterCntrlr();
                        return false;
                    }

                    function clearFilterCntrlr() {
                        var rgController = $find("<%= rgController.ClientID %>");
                        var filterRow = $telerik.$(rgController.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "controller_name").value = "";
                        rgController.get_masterTableView().get_filterExpressions().clear();
                        if (document.getElementById("<%= hfAppID.ClientID %>").value != "") {
                            BindControllerGrid();
                        }
                        return false;
                    }

                    function imgRefCntrlrGrid_OnClientClick(sender) {
                        BindControllerGrid();
                        return false;
                    }

                    function ibAddNewController_OnClientClick(sender) {
                        document.getElementById("<%= hfActionMode.ClientID %>").value = "";
                        $find("<%= rtbControllerName.ClientID %>").set_value("");
                        ValidatorEnable(document.getElementById("<%= rfvControllerName.ClientID %>"), false);
                        $find("<%= rtbContComments.ClientID %>").set_value("");
                        $find("<%= rwController.ClientID %>").set_title("Add Controller");
                        $find("<%= rwController.ClientID %>").show();
                        return false;
                    }

                    function rgController_OnCommand(sender, args) {
                        var rgController = $find("<%= rgController.ClientID %>").get_masterTableView();
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindControllerGrid();
                        }
                        if (args.get_commandName() == "Edit") {
                            $find("<%= rwController.ClientID %>").set_title("Edit Controller")
                            var editedIndex = args.get_commandArgument();
                            sender.clearSelectedItems();
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[editedIndex].get_element());
                            var cntrlName = $find("rgController").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["controller_name"];
                            var comments = $find("rgController").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["comments"];

                            if (cntrlName != null) {
                                $find("<%= rtbControllerName.ClientID %>").set_value(cntrlName);
                            }
                            else {
                                $find("<%= rtbControllerName.ClientID %>").set_value("");
                            }
                            if (comments != null) {
                                $find("<%= rtbContComments.ClientID %>").set_value(comments);
                            }
                            else {
                                $find("<%= rtbContComments.ClientID %>").set_value("");
                            }
                            $find("<%= rwController.ClientID %>").show();
                            document.getElementById("<%= hfActionMode.ClientID %>").value = $find("rgController").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["cont_id"];
                        }
                        if (args.get_commandName() == "Delete") {
                            if (confirm("Are you sure you want to delete this Controller - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("controller_name") + "?")) {
                                PageMethods.InsertUpdDelController("", "", "", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("cont_id"), "DELETE", InsertUpdDelControllerSuccess, GetApplicationNameFailure);
                            }
                        }
                    }

                    function rbControllerSave_OnClientClick(sender, args) {
                        var mode = "";
                        var cntrlID;
                        var applID = document.getElementById("<%= hfAppID.ClientID%>").value;

                        ValidatorEnable(document.getElementById("<%= rfvControllerName.ClientID %>"), true);
                        if (!Page_ClientValidate("vgCntrl")) {
                            return false;
                        }
                        else {
                            if (document.getElementById("<%= hfActionMode.ClientID %>").value == "") {
                                mode = "INSERT";
                                cntrlID = "";
                            }
                            else {
                                mode = "UPDATE";
                                cntrlID = document.getElementById("<%= hfActionMode.ClientID %>").value;
                            }
                            var rtbControllerName = $find("<%= rtbControllerName.ClientID %>").get_value();
                            var rtbContComments = $find("<%= rtbContComments.ClientID %>").get_value();
                            PageMethods.InsertUpdDelController(applID, rtbControllerName, rtbContComments, cntrlID, mode, InsertUpdDelControllerSuccess, GetApplicationNameFailure);
                            $find("<%= ralpWebActionConf.ClientID %>").show("<%=rgController.ClientID %>");
                            return false;
                        }
                    }

                    function InsertUpdDelControllerSuccess(result) {
                        $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgController.ClientID %>");
                        if (result.split("|")[0] == "SUCCESS") {
                            $find("<%= rwController.ClientID %>").close();
                            BindControllerGrid();
                            return false;
                        }
                        else {
                            alert(result);
                        }
                    }

                    function rbControllerCancel_OnClientClick() {
                        $find("<%= rwController.ClientID %>").close();
                    }

                    function rgController_OnRowSelected(sender, args, Index) {
                        controllerName = args.getDataKeyValue("controller_name");
                        $('#rgAPI_ctl00_ctl02_ctl00_lbAddNewAPI').text("API Usages");
                        BindControllerUsagesGrid();
                        BindActionGrid();
                        BindEmptyAPIGrid();
                        if (args.getDataKeyValue("comments") != null) {
                            document.getElementById("<%= hfContComments.ClientID%>").value = args.getDataKeyValue("comments");
                        }
                        else {
                            document.getElementById("<%= hfContComments.ClientID%>").value = "";
                        }
                        return false;
                    }

                    function rgController_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfControllerId.ClientID%>").value == args.get_item()["cont_id"]) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                        }
                        var row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                        var cntrlCommentString = sender.get_masterTableView().getCellByColumnUniqueName(row, "COMMENTSBUTTON");

                        if (args.get_dataItem()["comments"] == null) {
                            cntrlCommentString.innerHTML = "";
                            cntrlCommentString.onclick = "";
                        }
                        else {
                            cntrlCommentString.onclick = function () { imgContComments_OnClientClick(args.get_item().get_itemIndexHierarchical()) };
                        }
                        return false;
                    }

                    function imgContComments_OnClientClick(index) {
                        var rgController = $find("<%= rgController.ClientID %>").get_masterTableView();
                        rgController.clearSelectedItems();
                        rgController.get_dataItems()[index].set_selected(true);
                        $find("<%= rwComments.ClientID %>").show();
                        return false;
                    }

                    function rwComments_OnClientShow(sender, args) {
                        var rgController = $find("<%= rgController.ClientID %>").get_masterTableView();
                        var controlComments = document.getElementById("<%= hfContComments.ClientID%>").value;
                        if (controlComments == "") {
                            $find("<%= rtbComments.ClientID %>").set_value("");
                        }
                        else {
                            $find("<%= rtbComments.ClientID %>").set_value(controlComments);
                        }
                        return false;
                    }

                    function rwComments_OnClientClose() {
                        return false;
                    }

                    function rwController_OnClientClose() {
                        ValidatorEnable(document.getElementById("<%= rfvControllerName.ClientID %>"), false);
                    }

                    //=============================================================== Controller Grid - END ===============================================================

                    //=============================================================== Controller Usages Grid - START ===============================================================

                    function BindEmptyControllerUsagesGrid() {
                        var rgControllerUsages = $find("<%= rgControllerUsages.ClientID %>").get_masterTableView();
                        rgControllerUsages.clearSelectedItems();
                        rgControllerUsages.set_virtualItemCount(0);
                        rgControllerUsages.set_dataSource(new Array());
                        rgControllerUsages.dataBind();
                        GridCreated($find("<%= rgControllerUsages.ClientID%>"), '');
                        return false;
                    }

                    function BindControllerUsagesGrid(sender, args) {
                        var masterTableView = $find("<%= rgControllerUsages.ClientID %>").get_masterTableView();
                        $find("<%=ralpWebActionConf.ClientID %>").show("<%= rgControllerUsages.ClientID %>");
                        var rgController = $find("<%= rgController.ClientID%>").get_masterTableView();
                        if (rgController.get_dataItems().length > 0) {
                            contID = rgController.get_selectedItems(0)[0].getDataKeyValue("cont_id");
                            document.getElementById("<%=hfControllerId.ClientID %>").value = contID;
                        }
                        PageMethods.GetControllerUsagesName(contID, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetControllerUsgesNameSuccess, GetApplicationNameFailure);
                        return false;
                    }

                    function GetControllerUsgesNameSuccess(result) {
                        var rgControllerUsages = $find("<%= rgControllerUsages.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgControllerUsages.set_dataSource(result);
                                rgControllerUsages.set_virtualItemCount(result[0].RowCount);
                                rgControllerUsages.clearSelectedItems();
                                rgControllerUsages.dataBind();
                                GridCreated($find("<%= rgControllerUsages.ClientID%>"), '');
                                rgControllerUsages.get_dataItems()[0].set_selected(true);
                            }
                            else {
                                $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgControllerUsages.ClientID %>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyControllerUsagesGrid();
                            $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgControllerUsages.ClientID %>");
                            return false;
                        }
                        $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgControllerUsages.ClientID %>");
                        return false;
                    }

                    function lnkCntrlUsgFilter_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgControllerUsages.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgControllerUsages.ClientID%>").get_element(), "lnkClearCntrlUsgFilter").style.display = "";
                        }
                        else {
                            $find("<%= rgControllerUsages.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgControllerUsages.ClientID%>").get_element(), "lnkClearCntrlUsgFilter").style.display = "none";
                            clearFilterCntrlrUsg();
                        }
                        return false;
                    }

                    function lnkClearCntrlUsgFilter_OnClientClick(sender) {
                        clearFilterCntrlrUsg();
                        return false;
                    }

                    function clearFilterCntrlrUsg() {
                        var rgControllerUsages = $find("<%= rgControllerUsages.ClientID %>");
                        var filterRow = $telerik.$(rgControllerUsages.get_element()).find(".rgFilterRow");
                        var rolespecifiedflagCntUsage = $telerik.findControl(filterRow[0], "rcbCntUsageRolesSpecified");
                        if (rolespecifiedflagCntUsage.get_value() != "All")
                            rolespecifiedflagCntUsage.findItemByText("All").select();
                        $telerik.findElement(filterRow[0], "controller_name").value = "";
                        $telerik.findElement(filterRow[0], "widget_description").value = "";
                        rgControllerUsages.get_masterTableView().get_filterExpressions().clear();
                        if (document.getElementById("<%= hfControllerId.ClientID %>").value != "") {
                            BindControllerUsagesGrid();
                        }
                        return false;
                    }

                    function imgRefCntrlUsgGrid_OnClientClick(sender) {
                        BindControllerUsagesGrid();
                        return false;
                    }

                    function rgControllerUsages_OnCommand(sender, args) {
                        var rgControllerUsages = $find("<%= rgControllerUsages.ClientID %>").get_masterTableView();
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindControllerUsagesGrid();
                        }

                        if (args.get_commandName() == "Edit") {
                            $find("<%= rwControllerUsage.ClientID %>").set_title("Edit Controller Usage")
                            var editedIndex = args.get_commandArgument();
                            sender.clearSelectedItems();
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[editedIndex].get_element());
                            var cntrlUsgName = $find("rgControllerUsages").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["controller_name"];
                            var widgetDesc = $find("rgControllerUsages").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["widget_description"];
                            var rolesSpecifiedFlag = $find("rgControllerUsages").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["role_specified_flag"];
                            if (rolesSpecifiedFlag == "Y") {
                                document.getElementById("<%= cbCntUsageRoleSpecific.ClientID %>").checked = true;
                                document.getElementById("<%= trCntUsageWidgetDesc.ClientID%>").style.display = "";
                                ValidatorEnable(document.getElementById("<%= rfvCntUsageWidgetDesc.ClientID %>"), true);
                                $find("<%= rtbCntUsageWidgetDesc.ClientID %>").set_value(widgetDesc);
                            }
                            else {
                                document.getElementById("<%= cbCntUsageRoleSpecific.ClientID %>").checked = false;
                                document.getElementById("<%= trCntUsageWidgetDesc.ClientID%>").style.display = "none";
                                ValidatorEnable(document.getElementById("<%= rfvCntUsageWidgetDesc.ClientID %>"), false);
                                $find("<%= rtbCntUsageWidgetDesc.ClientID %>").set_value("");
                            }
                            if (cntrlUsgName != null) {
                                var rcbControllerUsageName = $find("<%=rcbControllerUsageName.ClientID %>");
                                rcbControllerUsageName.set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("controller_name"));
                                rcbControllerUsageName.set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("cont_id"));
                            } else {
                                var rcbControllerUsageName = $find("<%=rcbControllerUsageName.ClientID %>");
                                rcbControllerUsageName.set_text("");
                                rcbControllerUsageName.set_value("");
                            }

                            $find("<%= rwControllerUsage.ClientID %>").show();
                            document.getElementById("<%= hfActionMode.ClientID %>").value = $find("rgControllerUsages").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["cont_usg_id"];
                        }

                        if (args.get_commandName() == "Delete") {
                            if (confirm("Are you sure you want to delete this Controller Usage- " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("controller_name") + "?")) {
                                PageMethods.InsertUpdDelControllerUsage(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("cont_usg_id"), "", "", "", "", "DELETE", InsertUpdDelControllerUsageSuccess, GetApplicationNameFailure);
                            }
                        }
                    }

                    function rgControllerUsages_OnRowDataBound(sender, args) {
                        var role_specified_flag = args.get_dataItem()["role_specified_flag"];
                        var chkCntUsageRolesSpecifiedFlag = args.get_item().findElement("chkCntUsageRolesSpecifiedFlag");
                        if (chkCntUsageRolesSpecifiedFlag != null) {
                            if (role_specified_flag == "Y") {
                                chkCntUsageRolesSpecifiedFlag.checked = true;
                            }
                            else {
                                chkCntUsageRolesSpecifiedFlag.checked = false;
                            }
                        }
                    }

                    function InsertUpdDelControllerUsageSuccess(result) {
                        $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgControllerUsages.ClientID %>");
                        if (result.split("|")[0] == "SUCCESS") {
                            $find("<%= rwControllerUsage.ClientID %>").close();
                            BindControllerUsagesGrid();
                            return false;
                        }
                        else {
                            alert(result);
                        }

                    }

                    function ibAddNewControllerUsages_OnClientClick(sender) {
                        document.getElementById("<%= hfActionMode.ClientID %>").value = "";
                        $find("<%= rcbControllerUsageName.ClientID %>").set_value("");
                        $find("<%= rcbControllerUsageName.ClientID %>").clearSelection();
                        $find("<%= rtbCntUsageWidgetDesc.ClientID %>").set_value("");
                        document.getElementById("<%= cbCntUsageRoleSpecific.ClientID%>").checked = false;
                        document.getElementById("<%= trCntUsageWidgetDesc.ClientID%>").style.display = "none";
                        ValidatorEnable(document.getElementById("<%= rfvControllerUsageName.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvCntUsageWidgetDesc.ClientID %>"), false);
                        $find("<%= rwControllerUsage.ClientID %>").set_title("Add Controller Usage");
                        $find("<%= rwControllerUsage.ClientID %>").show();
                        return false;
                    }

                    function rcbControllerUsageName_OnClientItemsRequesting(sender, args) {
                        document.getElementById("<%= hfCntrlUsgID.ClientID %>").value = "";
                        args.get_context()["ApptID"] = document.getElementById("<%= hfAppID.ClientID%>").value;
                        args.get_context()["ContID"] = document.getElementById("<%= hfControllerId.ClientID%>").value;
                        return false;
                    }

                    function rcbControllerUsageName_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            document.getElementById("<%= hfCntrlUsgID.ClientID %>").value = sender.get_value();
                            var cntrlUsg = sender.get_value();
                          <%--  $find("<%= rcbItemDesc.ClientID %>").set_value(cntrlUsg);--%>
                        }
                    }

                    function rbCntrlUsgSave_OnClientClick() {
                        var mode = "";
                        var contUsgId;
                        var applID = document.getElementById("<%= hfAppID.ClientID%>").value;
                        var calledContid = $find("<%= rcbControllerUsageName.ClientID %>").get_value();
                        var rgController = $find("<%= rgController.ClientID%>").get_masterTableView();
                        var callingContId = rgController.get_selectedItems(0)[0].getDataKeyValue("cont_id");

                        ValidatorEnable(document.getElementById("<%= rfvControllerUsageName.ClientID %>"), true);
                        if (!Page_ClientValidate("vgCntrlUsg")) {
                            return false;
                        }
                        else {
                            if (document.getElementById("<%= hfActionMode.ClientID %>").value == "") {
                                mode = "INSERT";
                                contUsgId = "";
                            }
                            else {
                                mode = "UPDATE";
                                contUsgId = document.getElementById("<%= hfActionMode.ClientID %>").value;
                            }
                            var rtbCntUsageWidgetDesc = $find("<%= rtbCntUsageWidgetDesc.ClientID %>").get_value();
                            var cbCntUsageRoleSpecific = (document.getElementById("<%= cbCntUsageRoleSpecific.ClientID%>").checked == true) ? "Y" : "N";
                            PageMethods.InsertUpdDelControllerUsage(contUsgId, callingContId, calledContid, cbCntUsageRoleSpecific, rtbCntUsageWidgetDesc, mode, InsertUpdDelControllerUsageSuccess, GetApplicationNameFailure);
                            $find("<%= ralpWebActionConf.ClientID %>").show("<%=rgControllerUsages.ClientID %>");
                            return false;
                        }
                    }

                    function rbCntrlUsgCancel_OnClientClick() {
                        $find("<%= rwControllerUsage.ClientID %>").close();
                    }

                    function rwControllerUsage_OnClientClose() {
                        $find("<%= rcbControllerUsageName.ClientID%>").clearSelection();
                        $find("<%= rcbControllerUsageName.ClientID%>").clearItems();
                        document.getElementById("<%= cbCntUsageRoleSpecific.ClientID%>").checked = false;
                        ValidatorEnable(document.getElementById("<%= rfvControllerUsageName.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvCntUsageWidgetDesc.ClientID %>"), false);
                    }

                    //=============================================================== Controller Usages Grid - END ===============================================================

                    //=============================================================== Action Grid - START ===============================================================

                    function BindEmptyActionGrid() {
                        var rgAction = $find("<%= rgAction.ClientID %>").get_masterTableView();
                        rgAction.clearSelectedItems();
                        rgAction.set_virtualItemCount(0);
                        rgAction.set_dataSource(new Array());
                        rgAction.dataBind();
                        BindEmptyAPIGrid();
                        GridCreated($find("<%= rgAction.ClientID%>"), '');
                        return false;
                    }

                    function BindActionGrid(sender, args) {
                        var masterTableView = $find("<%= rgAction.ClientID %>").get_masterTableView();
                        $find("<%=ralpWebActionConf.ClientID %>").show("<%= rgAction.ClientID %>");
                        var rgController = $find("<%= rgController.ClientID%>").get_masterTableView();
                        if (rgController.get_dataItems().length > 0) {
                            contID = rgController.get_selectedItems()[0].getDataKeyValue("cont_id");
                        } else {
                            contID = "";
                        }
                        PageMethods.GetAction(contID, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetActionSuccess, GetApplicationNameFailure);
                        return false;
                    }

                    function GetActionSuccess(result) {
                        var rgAction = $find("<%= rgAction.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgAction.set_dataSource(result);
                                rgAction.set_virtualItemCount(result[0].RowCount);
                                rgAction.clearSelectedItems();
                                rgAction.dataBind();
                                GridCreated($find("<%= rgAction.ClientID%>"), '');
                                rgAction.get_dataItems()[0].set_selected(true);
                            }
                            else {
                                $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgAction.ClientID %>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyActionGrid();
                            $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgAction.ClientID %>");
                            return false;
                        }
                        $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgAction.ClientID %>");
                    }

                    function lnkActionFilter_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgAction.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgAction.ClientID%>").get_element(), "lnkClearFilterAction").style.display = "";
                        }
                        else {
                            $find("<%= rgAction.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgAction.ClientID%>").get_element(), "lnkClearFilterAction").style.display = "none";
                            clearFilterAction();
                        }
                        return false;
                    }

                    function lnkClearFilterAction_OnClientClick(sender) {
                        clearFilterAction();
                        return false;
                    }

                    function clearFilterAction() {
                        var rgAction = $find("<%= rgAction.ClientID %>");
                        var filterRow = $telerik.$(rgAction.get_element()).find(".rgFilterRow");
                        var actName = $telerik.findElement(filterRow[0], "action_name");
                        var pkgName = $telerik.findElement(filterRow[0], "pkg_name");
                        var procName = $telerik.findElement(filterRow[0], "procedure_name");
                        var timedOut = $telerik.findElement(filterRow[0], "timed_out");
                        /*var widget_description = $telerik.findElement(filterRow[0], "widget_description");*/
                        var widget_item_description = $telerik.findElement(filterRow[0], "widget_item_description");
                        var rolespecifiedflag = $telerik.findControl(filterRow[0], "rcbRolesSpecified");
                        if (rolespecifiedflag.get_value() != "All")
                            rolespecifiedflag.findItemByText("All").select();
                        rgAction.get_masterTableView().get_filterExpressions().clear();
                        if (actName.value != "" || pkgName.value != "" || procName.value != "" || timedOut.value != "" || widget_item_description.value != "") {
                            BindActionGrid();
                        }
                        actName.value = "";
                        pkgName.value = "";
                        procName.value = "";
                        timedOut.value = "";
                        widget_item_description.value = "";
                        return false;
                    }

                    function imgRefActionGrid_OnClientClick(sender) {
                        BindActionGrid();
                        return false;
                    }

                    function cbRolesSpecifiedFlag_onclick(sender) {
                        if (sender.checked) {
                            /* document.getElementById(sender.id.replace("cbRolesSpecifiedFlag", "trWidgetDesc")).style.display = "";*/
                            document.getElementById(sender.id.replace("cbRolesSpecifiedFlag", "trWidgetItem")).style.display = "";
                            $find("<%= rwAction.ClientID %>").set_height(300);
                            ValidatorEnable(document.getElementById("<%= rfvWidgetItem.ClientID %>"), true);
                        }
                        else {
                            /*document.getElementById(sender.id.replace("cbRolesSpecifiedFlag", "trWidgetDesc")).style.display = "none";*/
                            document.getElementById(sender.id.replace("cbRolesSpecifiedFlag", "trWidgetItem")).style.display = "none";
                            $find("<%= rwAction.ClientID %>").set_height(285);
                            <%--$find("<%= rtbWidgetDesc.ClientID %>").set_value("");--%>
                            $find("<%= rcbWidgetItem.ClientID %>").set_text("");
                         ValidatorEnable(document.getElementById("<%= rfvWidgetItem.ClientID %>"), false);
                        }
                    }

                    function cbCntUsageRoleSpecific_onclick(sender) {
                        if (sender.checked) {
                            document.getElementById(sender.id.replace("cbCntUsageRoleSpecific", "trCntUsageWidgetDesc")).style.display = "";
                            ValidatorEnable(document.getElementById("<%= rfvCntUsageWidgetDesc.ClientID %>"), true);
                        }
                        else {
                            document.getElementById(sender.id.replace("cbCntUsageRoleSpecific", "trCntUsageWidgetDesc")).style.display = "none";
                            $find("<%= rtbCntUsageWidgetDesc.ClientID %>").set_value("");
                            ValidatorEnable(document.getElementById("<%= rfvCntUsageWidgetDesc.ClientID %>"), false);
                        }
                    }

                    function CheckBox_OnKeyDown(sender, args) {
                        return !((args.keyCode == 10) || (args.keyCode == 13) || (args.keyCode == 8));
                    }

                    function ibAddNewAction_OnClientClick(sender, args) {
                        var actGridLen = $find("<%= rgController.ClientID %>").get_masterTableView().get_dataItems().length;
                        if (actGridLen == 0) {
                            alert("Please Add Controller.");
                            return false;
                        }
                        else {
                            document.getElementById("<%= hfActionMode.ClientID %>").value = "";
                            $find("<%= rtbAction.ClientID %>").set_value("");
                            $find("<%= rtbProcedureName.ClientID %>").set_value("");
                            $find("<%= rtbPackageName.ClientID %>").set_value("");
                            $find("<%= rtbTimedOut.ClientID %>").set_value("");
                            $find("<%= rtbActionComments.ClientID %>").set_value("");
                           <%-- $find("<%= rtbWidgetDesc.ClientID %>").set_value("");--%>
                            $find("<%= rcbWidgetItem.ClientID %>").set_value("");
                            $find("<%= rcbWidgetItem.ClientID %>").clearSelection();

                            document.getElementById("<%= cbRolesSpecifiedFlag.ClientID%>").checked = false;
                            ValidatorEnable(document.getElementById("<%= rfvAction.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvProcedureName.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvPackageName.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvTimedOut.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvWidgetItem.ClientID %>"), false);
                            $find("<%= rwAction.ClientID %>").set_title("Add Action ");
                            $find("<%= rwAction.ClientID %>").show();
                            if (appType == "MVC") {
                                $find("<%= rwAction.ClientID %>").set_height(285);
                                document.getElementById("<%= trRolesSpecifiedFlag.ClientID%>").style.display = "";
                                <%--document.getElementById("<%= trWidgetDesc.ClientID%>").style.display = "none";--%>
                                document.getElementById("<%= trWidgetItem.ClientID%>").style.display = "none";
                                document.getElementById("<%= trProcedureName.ClientID%>").style.display = "none";
                                document.getElementById("<%= trPackageName.ClientID%>").style.display = "none";
                                document.getElementById("<%= trTimedOut.ClientID%>").style.display = "none";
                            }
                            else {
                                $find("<%= rwAction.ClientID %>").set_height(390);
                                document.getElementById("<%= trRolesSpecifiedFlag.ClientID%>").style.display = "none";
                               <%-- document.getElementById("<%= trWidgetDesc.ClientID%>").style.display = "none";--%>
                                document.getElementById("<%= trWidgetItem.ClientID%>").style.display = "none";
                                document.getElementById("<%= trProcedureName.ClientID%>").style.display = "";
                                document.getElementById("<%= trPackageName.ClientID%>").style.display = "";
                                document.getElementById("<%= trTimedOut.ClientID%>").style.display = "";
                            }
                            return false;
                        }
                    }

                    function rgAction_OnCommand(sender, args) {
                        var rgAction = $find("<%= rgAction.ClientID %>").get_masterTableView();
                        args.set_cancel(true);

                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindActionGrid();
                        }
                        if (args.get_commandName() == "Edit") {
                            $find("<%= rwAction.ClientID %>").set_title("Edit Action ")
                            var editedIndex = args.get_commandArgument();
                            sender.clearSelectedItems();
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[editedIndex].get_element());
                            var actnName = $find("rgAction").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["action_name"];
                            var packageName = $find("rgAction").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["pkg_name"];
                            var procedureName = $find("rgAction").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["procedure_name"];
                            var timeOut = $find("rgAction").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["timed_out"];
                            var actComm = $find("rgAction").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["comments"];
                            /* var widgetDesc = $find("rgAction").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["widget_description"];*/
                            var widget_item_description = $find("rgAction").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["widget_item_description"];
                            var widItemId = $find("rgAction").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["wid_item_id"];
                            var rolesSpecifiedFlag = $find("rgAction").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["role_specified_flag"];
                            if (rolesSpecifiedFlag == "Y") {
                                document.getElementById("<%= cbRolesSpecifiedFlag.ClientID %>").checked = true;
                               <%-- document.getElementById("<%= trWidgetDesc.ClientID%>").style.display = "";--%>
                                document.getElementById("<%= trWidgetItem.ClientID%>").style.display = "";
                                ValidatorEnable(document.getElementById("<%= rfvWidgetItem.ClientID %>"), true);
                                <%--$find("<%= rtbWidgetDesc.ClientID %>").set_value(widgetDesc);--%>
                                if (widget_item_description != null) {
                                    $find("<%= rcbWidgetItem.ClientID %>").set_text(widget_item_description);
                                    $find("<%= rcbWidgetItem.ClientID %>").set_value(widItemId);
                                }
                                else {
                                    $find("<%= rcbWidgetItem.ClientID %>").set_value("");
                                    $find("<%= rcbWidgetItem.ClientID %>").set_text("");
                                }
                            }
                            else {
                                document.getElementById("<%= cbRolesSpecifiedFlag.ClientID %>").checked = false;
                               <%-- document.getElementById("<%= trWidgetDesc.ClientID%>").style.display = "none";--%>
                                document.getElementById("<%= trWidgetItem.ClientID%>").style.display = "none";
                                ValidatorEnable(document.getElementById("<%= rfvWidgetItem.ClientID %>"), false);
                                <%--  $find("<%= rtbWidgetDesc.ClientID %>").set_value("");--%>
                                $find("<%= rcbWidgetItem.ClientID %>").set_value("");
                                $find("<%= rcbWidgetItem.ClientID %>").set_text("");
                            }
                            if (actnName != null) {
                                $find("<%= rtbAction.ClientID %>").set_value(actnName);
                            }
                            else {
                                $find("<%= rtbAction.ClientID %>").set_text("");
                            }
                            if (packageName != null) {
                                $find("<%= rtbPackageName.ClientID %>").set_value(packageName);
                            }
                            else {
                                $find("<%= rtbPackageName.ClientID %>").set_value("");
                            }
                            if (procedureName != null) {
                                $find("<%= rtbProcedureName.ClientID %>").set_value(procedureName);
                            }
                            else {
                                $find("<%= rtbProcedureName.ClientID %>").set_value("");
                            }

                            if (timeOut != null) {
                                $find("<%= rtbTimedOut.ClientID %>").set_value(timeOut);
                            }
                            else {
                                $find("<%= rtbTimedOut.ClientID %>").set_value("");
                            }
                            if (actComm != null) {
                                $find("<%= rtbActionComments.ClientID %>").set_value(actComm);
                            }
                            else {
                                $find("<%= rtbActionComments.ClientID %>").set_value("");
                            }
                           <%-- if (widgetDesc != null) {
                                $find("<%= rtbWidgetDesc.ClientID %>").set_value(widgetDesc);
                            }
                            else {
                                $find("<%= rtbWidgetDesc.ClientID %>").set_value("");
                            }--%>
                            $find("<%= rwAction.ClientID %>").show();
                            if (appType == "MVC") {
                                $find("<%= rwAction.ClientID %>").set_height(285);
                                document.getElementById("<%= trProcedureName.ClientID%>").style.display = "none";
                                document.getElementById("<%= trPackageName.ClientID%>").style.display = "none";
                                document.getElementById("<%= trTimedOut.ClientID%>").style.display = "none";
                                document.getElementById("<%= trRolesSpecifiedFlag.ClientID%>").style.display = "";
                                <%--document.getElementById("<%= trWidgetDesc.ClientID%>").style.display = "none";--%>
                            }
                            else {
                                $find("<%= rwAction.ClientID %>").set_height(375);
                                document.getElementById("<%= trProcedureName.ClientID%>").style.display = "";
                                document.getElementById("<%= trPackageName.ClientID%>").style.display = "";
                                document.getElementById("<%= trTimedOut.ClientID%>").style.display = "";
                                document.getElementById("<%= trRolesSpecifiedFlag.ClientID%>").style.display = "none";
                                <%--document.getElementById("<%= trWidgetDesc.ClientID%>").style.display = "none";--%>
                                document.getElementById("<%= trWidgetItem.ClientID%>").style.display = "none";
                            }
                            document.getElementById("<%= hfActionMode.ClientID %>").value = $find("rgAction").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["act_id"];
                        }
                        if (args.get_commandName() == "Delete") {
                            if (confirm("Are you sure you want to delete this Action - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("action_name") + "?")) {
                                PageMethods.InsertUpdDelAction("", "", "", "", "", "", "", "", "", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("act_id"), "DELETE", InsertUpdDelActionSuccess, GetApplicationNameFailure);
                            }
                        }
                    }

                    function rbActionSave_OnClientClick(sender, args) {
                        var mode = "";
                        var actID;

                        if (appType == "API") {
                            ValidatorEnable(document.getElementById("<%= rfvAction.ClientID %>"), true);
                            ValidatorEnable(document.getElementById("<%= rfvProcedureName.ClientID %>"), true);
                            ValidatorEnable(document.getElementById("<%= rfvPackageName.ClientID %>"), true);
                            ValidatorEnable(document.getElementById("<%= rfvTimedOut.ClientID %>"), true);
                        }
                        else {
                            ValidatorEnable(document.getElementById("<%= rfvAction.ClientID %>"), true);
                            ValidatorEnable(document.getElementById("<%= rfvProcedureName.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvPackageName.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvTimedOut.ClientID %>"), false);
                        }

                        if (!Page_ClientValidate("vgAction")) {
                            return false;
                        }
                        else {
                            var rgController = $find("<%= rgController.ClientID %>").get_masterTableView();
                            if (document.getElementById("<%= hfActionMode.ClientID %>").value == "") {
                                mode = "INSERT";
                                actID = "";
                            }
                            else {
                                mode = "UPDATE";
                                actID = document.getElementById("<%= hfActionMode.ClientID %>").value;
                            }
                            if (rgController.get_dataItems().length > 0) {
                                controllerID = rgController.get_selectedItems()[0].getDataKeyValue("cont_id");
                            } else {
                                controllerID = "";
                            }
                            var actionId = document.getElementById('<%=hfActionID.ClientID %>').value;
                            var rtbAction = $find("<%= rtbAction.ClientID %>").get_value();
                            var rtbProcedureName = $find("<%= rtbProcedureName.ClientID %>").get_value();
                            var rtbPackageName = $find("<%= rtbPackageName.ClientID %>").get_value();
                            var rtbTimedOut = $find("<%= rtbTimedOut.ClientID %>").get_value();
                            var rtbWidgetDesc = "";
                            var rcbWidgetID = $find("<%= rcbWidgetItem.ClientID %>").get_value();
                            var rtbActionComments = $find("<%= rtbActionComments.ClientID %>").get_value();
                            var cbRolesSpecifiedFlag = (document.getElementById("<%= cbRolesSpecifiedFlag.ClientID%>").checked == true) ? "Y" : "N";
                            PageMethods.InsertUpdDelAction(controllerID, rtbAction, rtbPackageName, rtbProcedureName, rtbTimedOut, rcbWidgetID, rtbActionComments, cbRolesSpecifiedFlag, rtbWidgetDesc, actionId, mode, InsertUpdDelActionSuccess, GetApplicationNameFailure);
                            $find("<%= ralpWebActionConf.ClientID %>").show("<%=rgAction.ClientID %>");
                            return false;
                        }
                    }

                    function InsertUpdDelActionSuccess(result) {
                        $find("<%= ralpWebActionConf.ClientID %>").hide("<%=rgAction.ClientID %>");
                        if (result.split("|")[0] == "SUCCESS") {
                            $find("<%= rwAction.ClientID %>").close();
                            BindActionGrid();
                            return false;
                        }
                        else {
                            alert(result);
                        }
                    }

                    function rbActionCancel_OnClientClick() {
                        $find("<%= rwAction.ClientID %>").close();
                    }

                    function rgAction_OnRowSelected(sender, args, Index) {
                        actionName = args.getDataKeyValue("action_name");
                        $('#rgAPI_ctl00_ctl02_ctl00_lbAddNewAPI').text("API Usages - " + applicationName + " / " + controllerName + " / " + actionName);
                        BindAPIGrid();

                        if (args.getDataKeyValue("comments") != null) {
                            document.getElementById("<%= hfActComments.ClientID%>").value = args.getDataKeyValue("comments");
                        }
                        else {
                            document.getElementById("<%= hfActComments.ClientID%>").value = "";
                        }
                        return false;
                    }

                    function rgAction_OnRowDataBound(sender, args) {
                        var role_specified_flag = args.get_dataItem()["role_specified_flag"];
                        var chkRolesSpecifiedFlag = args.get_item().findElement("chkRolesSpecifiedFlag");
                        if (chkRolesSpecifiedFlag != null) {
                            if (role_specified_flag == "Y") {
                                chkRolesSpecifiedFlag.checked = true;
                            }
                            else {
                                chkRolesSpecifiedFlag.checked = false;
                            }
                        }

                        if (document.getElementById("<%= hfActionID.ClientID%>").value == args.get_item()["act_id"]) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                        }
                        var rows = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                        var actCommentString = sender.get_masterTableView().getCellByColumnUniqueName(rows, "ACTIONCOMMENTS");

                        if (args.get_dataItem()["comments"] == null) {
                            actCommentString.innerHTML = "";
                            actCommentString.onclick = "";
                        }
                        else {
                            actCommentString.onclick = function () { imgActComments_OnClientClick(args.get_item().get_itemIndexHierarchical()) };
                        }
                        return false;
                    }

                    function imgActComments_OnClientClick(index) {
                        var rgAction = $find("<%= rgAction.ClientID %>").get_masterTableView();
                        rgAction.clearSelectedItems();
                        rgAction.get_dataItems()[index].set_selected(true);
                        $find("<%= rwActComments.ClientID %>").show();
                        return false;
                    }

                    function rwActComments_OnClientShow(sender, args) {
                        var rgAction = $find("<%= rgAction.ClientID %>").get_masterTableView();
                        var actComm = document.getElementById("<%= hfActComments.ClientID%>").value;
                        if (actComm == "") {
                            $find("<%= rtbActComments.ClientID %>").set_value("");
                        }
                        else {
                            $find("<%= rtbActComments.ClientID %>").set_value(actComm);
                        }
                        return false;
                    }

                    function rwActComments_OnClientClose() {
                        return false;
                    }

                    function rwAction_OnClientClose() {
                        $find("<%= rtbAction.ClientID %>").set_value("");
                        $find("<%= rtbProcedureName.ClientID %>").set_value("");
                        $find("<%= rtbPackageName.ClientID %>").set_value("");
                        $find("<%= rtbTimedOut.ClientID %>").set_value("");
                        $find("<%= rtbActionComments.ClientID %>").set_value("");
                       <%-- $find("<%= rtbWidgetDesc.ClientID %>").set_value("");--%>
                        $find("<%= rcbWidgetItem.ClientID %>").set_value("");
                        $find("<%= rcbWidgetItem.ClientID%>").clearItems();
                        ValidatorEnable(document.getElementById("<%= rfvAction.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvProcedureName.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvPackageName.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvTimedOut.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvWidgetItem.ClientID %>"), false);
                        document.getElementById("<%= cbRolesSpecifiedFlag.ClientID%>").checked = false;
                    }

                    function rcbWidgetItem_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                    }

                    //=============================================================== Action Grid - END ===============================================================

                    //=============================================================== API Grid - START ===============================================================

                    function BindEmptyAPIGrid() {
                        var rgAPI = $find("<%= rgAPI.ClientID %>").get_masterTableView();
                        rgAPI.set_virtualItemCount(0);
                        rgAPI.set_dataSource(new Array());
                        rgAPI.dataBind();
                        GridCreated($find("<%= rgAPI.ClientID%>"), '');
                        return false;
                    }

                    function BindAPIGrid(sender, args) {
                        var masterTableView = $find("<%= rgAPI.ClientID %>").get_masterTableView();
                        $find("<%=ralpWebActionConf.ClientID %>").show("<%= rgAPI.ClientID %>");
                        var rgAction = $find("<%= rgAction.ClientID%>").get_masterTableView();
                        if (rgAction.get_dataItems().length > 0) {
                            rgActID = rgAction.get_selectedItems(0)[0].getDataKeyValue("act_id");
                            document.getElementById("<%=hfActionID.ClientID %>").value = rgActID;
                        }
                        PageMethods.GetAPIDtls(rgActID, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetApiDtlsSuccess, GetApplicationNameFailure);
                        return false;
                    }

                    function GetApiDtlsSuccess(result) {
                        var rgAPI = $find("<%= rgAPI.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgAPI.set_dataSource(result);
                                rgAPI.set_virtualItemCount(result[0].RowCount);
                                rgAPI.clearSelectedItems();
                                rgAPI.dataBind();
                                GridCreated($find("<%= rgAPI.ClientID%>"), '');
                                rgAPI.get_dataItems()[0].set_selected(true);
                            }
                            else {
                                $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgAPI.ClientID %>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyAPIGrid();
                            $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgAPI.ClientID %>");
                            return false;
                        }
                        $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgAPI.ClientID %>");
                    }

                    function rgAPI_OnCommand(sender, args) {
                        rgAPI = $find("<%= rgAPI.ClientID %>").get_masterTableView();
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindAPIGrid();
                        }
                        if (args.get_commandName() == "Delete") {
                            if (confirm("Are you sure you want to delete this API Usage - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("application_name") + "/" + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("controller_name") + "/" + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("action_name") + "?")) {
                                var Result = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("api_usg_id");
                                PageMethods.ManageAPIUsages("", "DELETE", Result, ManageAPIUsagesSuccess, GetApplicationNameFailure);
                            }
                        }
                    }

                    function lnkAPIFilter_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgAPI.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgAPI.ClientID%>").get_element(), "lnkClearFilterAPI").style.display = "";
                        }
                        else {
                            $find("<%= rgAPI.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgAPI.ClientID%>").get_element(), "lnkClearFilterAPI").style.display = "none";
                            clearFilterAPI();
                        }
                        return false;
                    }

                    function lnkClearFilterAPI_OnClientClick() {
                        clearFilterAPI();
                        return false;
                    }

                    function clearFilterAPI() {
                        var rgAPI = $find("<%= rgAPI.ClientID %>");
                        var filterRow = $telerik.$(rgAPI.get_element()).find(".rgFilterRow");
                        var applName = $telerik.findElement(filterRow[0], "application_name");
                        var cntrlerName = $telerik.findElement(filterRow[0], "controller_name");
                        var apiName = $telerik.findElement(filterRow[0], "action_name");
                        rgAPI.get_masterTableView().get_filterExpressions().clear();
                        if (applName.value != "" || cntrlerName.value != "" || apiName.value != "") {
                            BindAPIGrid();
                        }
                        applName.value = "";
                        cntrlerName.value = "";
                        apiName.value = "";
                        return false;
                    }

                    function imgRefAPIGrid_OnClientClick() {
                        BindAPIGrid();
                        return false;
                    }

                    function ibAddNewAPI_OnClientClick(sender, args) {
                        var rgAPIUsages = $find("<%= rgAPIUsages.ClientID %>").get_masterTableView();
                        rgAPIUsages.clearSelectedItems();
                        APIXML = "";
                        $find("<%= rlbApi.ClientID%>").get_items().clear();
                        var getlen = $find("<%= rgAction.ClientID %>").get_masterTableView().get_dataItems().length;
                        if (getlen == 0) {
                            alert("Please Add Action.");
                            return false;
                        }
                        else {
                            $find("<%= rwAPI.ClientID %>").set_title("Add API Usage - " + applicationName + " / " + controllerName + " / " + actionName)
                            $find("<%= rwAPI.ClientID %>").show();
                            BindAPIUsagesGrid();
                            return false;
                        }
                    }

                    function rgAPIUsages_OnCommand(sender, args) {
                        rgAPIUsages = $find("<%= rgAPIUsages.ClientID %>").get_masterTableView();
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindAPIUsagesGrid();
                        }
                    }

                    //==================================================== API Usages Radwindow ====================================================

                    function BindEmptyAPIUsagesGrid() {
                        var rgAPIUsages = $find("<%= rgAPIUsages.ClientID %>").get_masterTableView();
                        rgAPIUsages.set_virtualItemCount(0);
                        rgAPIUsages.set_dataSource(new Array());
                        rgAPIUsages.dataBind();
                        GridCreated($find("<%= rgAPIUsages.ClientID%>"), '');
                        return false;
                    }

                    function BindAPIUsagesGrid(sender) {
                        var masterTableView = $find("<%= rgAPIUsages.ClientID %>").get_masterTableView();
                        removeSelAPI = false;
                        $find("<%=ralpWebActionConf.ClientID %>").show("<%= tblWebActionConf.ClientID %>");
                        var rgAction = $find("<%= rgAction.ClientID%>").get_masterTableView();
                        if (rgAction.get_dataItems().length > 0) {
                            rgActID = rgAction.get_selectedItems(0)[0].getDataKeyValue("act_id");
                            document.getElementById("<%=hfActionID.ClientID %>").value = rgActID;
                        }
                        PageMethods.GetAPI(rgActID, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetApiSuccess, GetApplicationNameFailure);
                        return false;
                    }

                    function GetApiSuccess(result) {
                        var rgAPIUsages = $find("<%= rgAPiUsages.ClientID %>").get_masterTableView();
                        $find("<%=ralpWebActionConf.ClientID %>").hide("<%= tblWebActionConf.ClientID %>");
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgAPIUsages.set_dataSource(result);
                                rgAPIUsages.set_virtualItemCount(result[0].RowCount);
                                rgAPIUsages.dataBind();
                                GridCreated($find("<%= rgAPIUsages.ClientID%>"), 'rwAPI');
                                var rlbApi = $find("<%= rlbApi.ClientID %>");
                                if (rlbApi.get_items().get_count() != 0) {
                                    removeSelAPI = false;
                                    rgAPIUsages.clearSelectedItems();
                                    for (var dataItem = 0; dataItem < rgAPIUsages.get_dataItems().length; dataItem++) {
                                        if (rlbApi.findItemByValue(rgAPIUsages.get_dataItems()[dataItem].get_dataItem().act_id) != null) {
                                            rgAPIUsages.get_dataItems()[dataItem].set_selected(true);
                                        }
                                    }
                                }
                                removeSelAPI = true;
                            }
                            else {
                                alert(result[0].ErrMsg);
                                return false;
                            }
                        }
                        else {
                            rgAPIUsages.set_virtualItemCount(0);
                            rgAPIUsages.set_dataSource(new Array());
                            rgAPIUsages.dataBind();
                            GridCreated($find("<%= rgAPIUsages.ClientID%>"), 'rwAPI');
                        }
                    }

                    function lnkAPIUsagesFilter_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgAPIUsages.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgAPIUsages.ClientID%>").get_element(), "lnkAPIUsagesClearFilter").style.display = "";
                        }
                        else {
                            $find("<%= rgAPIUsages.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgAPIUsages.ClientID%>").get_element(), "lnkAPIUsagesClearFilter").style.display = "none";
                            ClearAPIUsages();
                        }
                        return false;
                    }

                    function lnkAPIUsagesClearFilter_OnClientClick(sender, args) {
                        ClearAPIUsages();
                        return false;
                    }

                    function ClearAPIUsages() {
                        var rgAPIUsages = $find("<%= rgAPIUsages.ClientID%>");
                        var filterRow = $telerik.$(rgAPIUsages.get_element()).find(".rgFilterRow");
                        var applcName = $telerik.findElement(filterRow[0], "application_name");
                        var conName = $telerik.findElement(filterRow[0], "controller_name");
                        var actiName = $telerik.findElement(filterRow[0], "action_name");
                        rgAPIUsages.get_masterTableView().get_filterExpressions().clear();
                        if (applcName.value != "" || conName.value != "" || actiName.value != "") {
                            BindAPIUsagesGrid();
                        }
                        applcName.value = "";
                        conName.value = "";
                        actiName.value = "";
                        return false;
                    }

                    function imgRefAPIUsageGrid_OnClientClick(sender) {
                        BindAPIUsagesGrid();
                        return false;
                    }

                    function rgAPIUsages_OnRowSelected(sender, args) {
                        if (removeSelAPI) {
                            var rlbApi = $find("<%= rlbApi.ClientID %>");
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text("");
                            item.set_value(args._dataKeyValues.act_id);
                            rlbApi.trackChanges();
                            rlbApi.get_items().add(item);
                            rlbApi.commitChanges();
                        }
                    }

                    function rgAPIUsages_OnRowDeselected(sender, args) {
                        if (removeSelAPI) {
                            var rlbApi = $find("<%= rlbApi.ClientID %>");
                            var removeItem = rlbApi.findItemByValue(args._dataKeyValues.act_id);
                            if (removeItem != null) {
                                rlbApi.trackChanges();
                                rlbApi.get_items().remove(removeItem);
                                rlbApi.commitChanges();
                            }
                        }
                    }

                    function rbAPISave_OnClientClick() {
                        var selAPIcount = $find("<%= rgAPIUsages.ClientID %>").get_masterTableView().get_selectedItems().length;
                        if (selAPIcount == 0) {
                            alert("Please select API Usages.");
                            return false;
                        }
                        else {
                            $find('<%= ralpWebActionConf.ClientID %>').show('<%= rgAPI.ClientID %>');
                            var rlbApi = $find("<%= rlbApi.ClientID %>");
                            var rlbApiCount = rlbApi.get_items().get_count();
                            for (listItemIndex = 0; listItemIndex < rlbApiCount; listItemIndex++) {
                                var item = rlbApi.getItem(listItemIndex);
                                ApiXMLForm(item.get_value(), document.getElementById("<%= hfActionID.ClientID%>").value);
                            }
                            PageMethods.ManageAPIUsages("<Apiusages>" + APIXML + "</Apiusages>", "INSERT", "", ManageAPIUsagesSuccess, GetApplicationNameFailure);
                        }
                    }

                    function ApiXMLForm(api_act_id, api_mvc_id) {
                        APIXML = APIXML + "<ApiUsg> <ApiUsgID></ApiUsgID>";
                        APIXML = APIXML + "<ApiUsgApiactID>" + api_act_id + "</ApiUsgApiactID>";
                        APIXML = APIXML + "<ApiUsgMvcActID>" + api_mvc_id + "</ApiUsgMvcActID></ApiUsg>";
                    }

                    function ManageAPIUsagesSuccess(result) {
                        var rgAPI = $find("<%= rgAPI.ClientID %>").get_masterTableView();
                        if (result == "SUCCESS") {
                            $find("<%= rwAPI.ClientID %>").close();
                            BindAPIGrid();
                        }
                        else {
                            alert(result);
                        }
                        GridCreated($find("<%= rgAPI.ClientID%>"), '');
                        $find("<%=ralpWebActionConf.ClientID %>").hide("<%= rgAPI.ClientID %>");
                        return false;
                    }

                    function rbAPICancel_OnClientClick() {
                        $find("<%= rwAPI.ClientID %>").close();
                    }

                    function rwAPI_OnClientClose() {
                        if ($find("<%= rgAPIUsages.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgAPIUsages.ClientID %>").get_element(), "lnkAPIUsagesFilter").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgAPIUsages.ClientID %>").get_element(), "lnkAPIUsagesFilter").click();
                            }
                        }
                    }

                    //=============================================================== API Grid - END ===============================================================

                </script>

                <style>
                    .rgWrap.rgInfoPart {
                        padding: 0;
                        padding-right: 3px;
                    }

                    .rgWrap.rgAdvPart {
                        padding: 0;
                    }

                    .main_grid {
                        display: flex;
                        width: auto !important;
                        padding: 6px;
                    }

                    .controll_grid {
                        display: flex;
                        border: solid 1px #000;
                        padding: 12px 5px 5px 5px;
                    }

                    .add_grid {
                        border: solid 1px #000;
                        padding: 5px;
                        position: relative;
                    }

                    .d-flex {
                        display: flex;
                    }

                    .grp_title {
                        position: absolute;
                        left: 20px;
                        right: 0;
                        top: -11px;
                        background: #bfbfbf;
                        width: fit-content;
                    }

                    .action_title {
                        position: absolute;
                        left: 15px;
                        right: 0;
                        top: -11px;
                        background: #bfbfbf;
                        width: fit-content;
                    }

                    .sd_grd {
                        margin-top: 6px;
                    }

                    .first_grd {
                        margin-top: 19px;
                    }

                    .cursordisable {
                        pointer-events: none !important;
                    }
                </style>
            </telerik:RadScriptBlock>
            <div id="tblWebActionConf" runat="server">
                <div id="WebActionConf" style="padding-right: 5px; padding-top: 5px;table-layout: fixed; width: 100%" runat="server">
                    <div >
                        <asp:Label ID="lblAppName" runat="server"></asp:Label>
                        <telerik:RadGrid ID="rgApplication" runat="server" AllowMultiColumnSorting="true" GridLines="None" AutoGenerateColumns="false"
                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true" Width="100%" AllowSorting="true" PageSize="3" AllowPaging="true">
                            <PagerStyle AlwaysVisible="true" />
                            <ValidationSettings ValidationGroup="ValidateMenu"></ValidationSettings>
                            <ClientSettings Selecting-AllowRowSelect="true">
                                <ClientEvents OnGridCreated="GridCreated" OnCommand="rgApplication_OnCommand" OnRowSelected="rgApplication_OnRowSelected" OnRowDataBound="rgApplication_OnRowDataBound" />
                                <Scrolling AllowScroll="true" SaveScrollPosition="true" UseStaticHeaders="True" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                ClientDataKeyNames="app_id, application_name, type" DataKeyNames="app_id, application_name, type" TableLayout="Fixed">
                                <NoRecordsTemplate>
                                    <center>
                                        No Records to Display
                                    </center>
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table id="tblWebAction" runat="server" width="100%">
                                        <tr>
                                            <td runat="server" style="width: 20px">
                                                <asp:ImageButton ID="ibAddNewApplication" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add New Application" OnClientClick="return ibAddNewApplication_OnClientClick(this);"
                                                    CommandName="InitInsert" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lbAddNewApplication" runat="server" Text="Add Application" ToolTip="Add New Application"
                                                    SkinID="NoBold" OnClientClick="return ibAddNewApplication_OnClientClick(this)"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkApplicationFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkApplicationFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 20px">
                                                <asp:ImageButton ID="imgRefAppGrid" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    OnClientClick="return imgRefAppGrid_OnClientClick(this);" Width="18px" Height="18px" ToolTip="Refresh" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                        CancelText="Cancel" UniqueName="EditCommandColumn">
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="10%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridBoundColumn HeaderText="Application Name" DataField="application_name" UniqueName="application_name"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="60%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="70%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Application Type" DataField="type" UniqueName="type"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="60%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="70%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Wrap="True" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Wrap="True" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </div>
        </div>
                    <div  id="tblCntrlActionConfig" class="main_grid" runat="server" style="table-layout: fixed; width: 100%; padding-top: 5px;">
                        <div runat="server" valign="top" style="padding-right: 5px; padding-top: 5px; table-layout: fixed">
                            <asp:Label ID="lblCntrlName" runat="server"></asp:Label>
                            <telerik:RadGrid ID="rgController" runat="server" GridLines="None" AutoGenerateColumns="false"
                                GroupPanelPosition="Top" Width="100%" AllowFilteringByColumn="true" AllowSorting="true" PageSize="10" AllowPaging="true">
                                <PagerStyle AlwaysVisible="true" />
                                <ValidationSettings ValidationGroup="ValidateMenu"></ValidationSettings>
                                <ClientSettings Selecting-AllowRowSelect="true">
                                    <ClientEvents OnGridCreated="GridCreated" OnCommand="rgController_OnCommand" OnRowSelected="rgController_OnRowSelected" OnRowDataBound="rgController_OnRowDataBound" />
                                    <Scrolling AllowScroll="true" SaveScrollPosition="true" UseStaticHeaders="True" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                    ClientDataKeyNames="cont_id, app_id, controller_name, comments" DataKeyNames="cont_id, app_id, controller_name, comments" TableLayout="Fixed">
                                    <NoRecordsTemplate>
                                        <center>
                                            No Records to Display
                                        </center>
                                    </NoRecordsTemplate>
                                    <CommandItemTemplate>
                                        <table id="tblController" runat="server" width="100%">
                                            <tr>
                                                <td runat="server" style="width: 20px">
                                                    <asp:ImageButton ID="ibAddNewController" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        ToolTip="Add New Controller" OnClientClick="return ibAddNewController_OnClientClick(this);"
                                                        CommandName="InitInsert" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lbAddNewController" runat="server" Text="Add Controller" ToolTip="Add New Controller"
                                                        SkinID="NoBold" OnClientClick="return ibAddNewController_OnClientClick(this)"></asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                    <asp:LinkButton ID="lnkClearFilterCtlr" runat="server" Text="Clear Filter" OnClientClick="return lnkClearFilterCtlr_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                    <asp:LinkButton ID="lnkCntrlFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkCntrlFilter_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 20px">
                                                    <asp:ImageButton ID="imgRefCntrlrGrid" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        OnClientClick="return imgRefCntrlrGrid_OnClientClick(this);" Width="18px" Height="18px" ToolTip="Refresh" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="15%" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Wrap="false" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridBoundColumn HeaderText="Controller Name" DataField="controller_name" UniqueName="controller_name"
                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                            FilterControlWidth="70%">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="80%" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="80%" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridTemplateColumn HeaderText="Comments" AutoPostBackOnFilter="true" DataField="comments" UniqueName="COMMENTSBUTTON" AllowFiltering="false" Display="true">
                                            <ClientItemTemplate>
                                                <img ID="imgContComments" runat="server" ToolTip="View Comments" src="../Picture/view.jpg" Width="18px" Height="18px" />
                                            </ClientItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Wrap="True" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Wrap="True" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </div>

                         <div valign="top" style="padding-right: 5px; padding-top: 5px; table-layout: fixed">
                    <asp:Label ID="lblActionName" runat="server"></asp:Label>
                    <telerik:RadGrid ID="rgAction" runat="server" AllowMultiColumnSorting="true" GridLines="None" AutoGenerateColumns="false" PageSize="10"
                        GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true" Width="100%" AllowSorting="true" AllowPaging="true">
                        <PagerStyle AlwaysVisible="true" />
                        <ValidationSettings ValidationGroup="ValidateMenu"></ValidationSettings>
                        <ClientSettings Selecting-AllowRowSelect="true">
                            <ClientEvents OnGridCreated="GridCreated" OnCommand="rgAction_OnCommand" OnRowSelected="rgAction_OnRowSelected" OnRowDataBound="rgAction_OnRowDataBound" />
                            <Scrolling AllowScroll="true" SaveScrollPosition="true" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                            ClientDataKeyNames="act_id, cont_id, action_name, pkg_name, procedure_name, timed_out, role_specified_flag, comments, widget_item_description, wid_item_id" DataKeyNames="act_id, cont_id, action_name, pkg_name, procedure_name, timed_out, role_specified_flag, comments, widget_item_description, wid_item_id"
                            TableLayout="Fixed">
                            <NoRecordsTemplate>
                                <center>
                                            No Records to Display
                                        </center>
                            </NoRecordsTemplate>
                            <CommandItemTemplate>
                                <table id="tblAction" runat="server" width="100%">
                                    <tr>
                                        <td runat="server" style="width: 20px">
                                            <asp:ImageButton ID="ibAddNewAction" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add New Action" OnClientClick="return ibAddNewAction_OnClientClick(this);"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lbAddNewAction" runat="server"
                                                Text="Add Action" ToolTip="Add New Action" SkinID="NoBold" OnClientClick="return ibAddNewAction_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilterAction" runat="server" Text="Clear Filter" OnClientClick="return lnkClearFilterAction_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkActionFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkActionFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 20px">
                                            <asp:ImageButton ID="imgRefActionGrid" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                OnClientClick="return imgRefActionGrid_OnClientClick(this);" Width="18px" Height="18px" ToolTip="Refresh" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                    CancelText="Cancel" UniqueName="EditCommandColumn">
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="15%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridBoundColumn HeaderText="Action Name" DataField="action_name" UniqueName="action_name"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="60%">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="90%" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Package Name" DataField="pkg_name" UniqueName="pkg_name"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="60%">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="75%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="75%" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Procedure Name" DataField="procedure_name" UniqueName="procedure_name"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="60%">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="85%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="85%" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Time Out" DataField="timed_out" UniqueName="timed_out"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="45%">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="35%" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="35%" />
                                </telerik:GridBoundColumn>

                                 <telerik:GridTemplateColumn DataField="role_specified_flag" HeaderText="Roles Specific?"
                                        AutoPostBackOnFilter="true" FilterControlWidth="50%" SortExpression="role_specified_flag" UniqueName="role_specified_flag">
                                        <HeaderStyle Width="65px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle Width="65px" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkRolesSpecifiedFlag" runat="server" Enabled="false" />
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbRolesSpecified" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("role_specified_flag").CurrentFilterValue %>'
                                                Width="100%" OnClientSelectedIndexChanged="rcbRolesSpecified_OnClientSelectedIndexChanged"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbRolesSpecified" runat="server">
                                                <script type="text/javascript">
                                                    function rcbRolesSpecified_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("role_specified_flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("role_specified_flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                    </telerik:GridTemplateColumn>

                                <%-- <telerik:GridBoundColumn HeaderText="Widget Description" DataField="widget_description" UniqueName="widget_description"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="60%">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="85%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="85%" />
                                </telerik:GridBoundColumn>--%>
                                 <telerik:GridBoundColumn HeaderText="Widget Item" DataField="widget_item_description" UniqueName="widget_item_description"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="60%">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="85%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="85%" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn HeaderText="Comments" DataField="comments" AutoPostBackOnFilter="true" UniqueName="ACTIONCOMMENTS" AllowFiltering="false" Display="true">
                                    <ClientItemTemplate>
                                                <img ID="imgActComments" runat="server" ToolTip="View Comments" src="../Picture/view.jpg" Width="18px" Height="18px" />
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Wrap="True" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </div>
                </div>
            </div>
        <table id="tblActionDtls" runat="server" style="display: none;">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwApplication" runat="server" Behaviors="Move,Close"
                        Modal="true" Width="450px" Height="200px" OnClientClose="rwApplication_OnClientClose" VisibleStatusbar="false">
                        <ContentTemplate>
                            <table style="padding: 1% 12%;">
                                <tr style="vertical-align: top;">
                                    <td style="padding-top: 10px; width: 110px;">
                                        <asp:Label ID="lblApplicationName" runat="server" Text="Application Name : "></asp:Label>
                                    </td>
                                    <td style="padding-top: 10px;">
                                        <telerik:RadTextBox ID="rtbApplicationName" runat="server" LabelWidth="60%" MaxLength="40"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1" Width="180px">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="Label1" runat="server" Text="*" ForeColor="Red">
                                        </asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvApplicationName" runat="server" ControlToValidate="rtbApplicationName"
                                            ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please enter Application Name"
                                            ValidationGroup="vgApplication"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr style="vertical-align: top;">
                                    <td style="padding-top: 10px; width: 110px;">
                                        <asp:Label ID="lblApplicationType" runat="server" Text="Application Type : "></asp:Label>
                                    </td>
                                    <td style="padding-top: 10px;">
                                        <telerik:RadComboBox ID="rcbAppType" runat="server" EmptyMessage="Select"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2" Width="180px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="MVC" Value="MVC" runat="server" />
                                                <telerik:RadComboBoxItem Text="API" Value="API" runat="server" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblAppType" runat="server" Text="*" ForeColor="Red">
                                        </asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvAppType" runat="server" ControlToValidate="rcbAppType"
                                            ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please enter Application Type"
                                            ValidationGroup="vgApplication"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="3" align="center" style="width: 500px; padding-top: 12px; padding-left: 20px;">
                                        <telerik:RadButton ID="rbApplicationSave" runat="server" Text="Save" OnClientClicked="rbApplicationSave_OnClientClick"
                                            Width="80px" AutoPostBack="false" TabIndex="5">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbApplicationCancel" runat="server" Text="Cancel" TabIndex="6" AutoPostBack="false"
                                            Width="80px" OnClientClicked="rbApplicationCancel_OnClientClick">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <table id="tblCntrlr" runat="server" style="display: none;">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwController" runat="server" Behaviors="Move,Close"
                        Modal="true" Width="450px" Height="210px" OnClientClose="rwController_OnClientClose" VisibleStatusbar="false">
                        <ContentTemplate>
                            <table style="padding: 1%;">
                                <tr style="vertical-align: top;">
                                    <td style="padding-top: 10px; width: 110px;">
                                        <asp:Label ID="lblControllerName" runat="server" Text="Controller Name : "></asp:Label>
                                    </td>
                                    <td style="padding-top: 10px;">
                                        <telerik:RadTextBox ID="rtbControllerName" runat="server" LabelWidth="60%" MaxLength="40"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1" Width="180px">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="Label3" runat="server" Text="*" ForeColor="Red">
                                        </asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvControllerName" runat="server" ControlToValidate="rtbControllerName"
                                            ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please enter Controller Name"
                                            ValidationGroup="vgCntrl"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                
                                <tr style="vertical-align: top;">
                                    <td style="padding-top: 10px; width: 110px;">
                                        <asp:Label ID="lblContComments" runat="server" Text="Comments : "></asp:Label>
                                    </td>
                                    <td style="padding-top: 10px;">
                                        <telerik:RadTextBox ID="rtbContComments" runat="server" LabelWidth="60%" MaxLength="4000" TextMode="MultiLine" Rows="3"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3" Width="300px">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="3" align="center" style="width: 500px; padding-top: 12px; padding-left: 20px;">
                                        <telerik:RadButton ID="rbControllerSave" runat="server" Text="Save" OnClientClicked="rbControllerSave_OnClientClick"
                                            Width="80px" AutoPostBack="false" TabIndex="5">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbControllerCancel" runat="server" Text="Cancel" TabIndex="6" AutoPostBack="false"
                                            Width="80px" OnClientClicked="rbControllerCancel_OnClientClick">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
      <table id="tblCntrlUsg" runat="server" style="display: none;">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwControllerUsage" runat="server" Behaviors="Move,Close"
                        Modal="true" Width="450px" Height="200px" OnClientClose="rwControllerUsage_OnClientClose" VisibleStatusbar="false">
                        <ContentTemplate>
                            <table style="padding: 1%;">
                                <tr style="vertical-align: top;">
                                    <td style="padding-top: 10px; width: 110px;">
                                        <asp:Label ID="lblControllerUsageName" runat="server" Text="Controller Name : "></asp:Label>
                                    </td>
                                    <td style="padding-top: 10px;">
                                        <telerik:RadComboBox ID="rcbControllerUsageName" runat="server" AppendDataBoundItems="true" EmptyMessage="" OnClientKeyPressing="OnClientKeyPressing"
                                            Width="250px" DropDownWidth="250px" EnableLoadOnDemand="true" MarkFirstMatch="true" Filter="Contains" DataValueField="called_cont_id"
                                            DataTextField="controller_name" OnClientSelectedIndexChanged="rcbControllerUsageName_OnClientSelectedIndexChanged"
                                            AutoPostBack="false" OnClientItemsRequesting="rcbControllerUsageName_OnClientItemsRequesting">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 110px;">
                                                            <asp:Label ID="lblCntrlUsgName" runat="server" Text="Controller Name">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                <table>
                                      <tr>
                                            <td align="left" style="width: 110px;">
                                                #= Text #
                                              </td>
                                       </tr>
                                 </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Method="GetControllerUsage" Path="WebActionConfiguration.aspx">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                         <asp:Label ID="lblManCntrlUsg" runat="server" Text="*" ForeColor="Red">
                                        </asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvControllerUsageName" runat="server" ControlToValidate="rcbControllerUsageName"
                                            ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please select Controller Name"
                                            ValidationGroup="vgCntrlUsg"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                   <tr id="tr1" runat="server" style="vertical-align: top;">
                                        <td style="padding-top: 10px; width: 115px;">
                                            <asp:Label ID="lblCntUsageRoleSpecific" runat="server" Text="Roles Specific? :"></asp:Label>
                                        </td>
                                        <td style="padding-top: 10px;">
                                            <asp:CheckBox ID="cbCntUsageRoleSpecific" Checked="true" onclick="cbCntUsageRoleSpecific_onclick(this)" onkeydown="return CheckBox_OnKeyDown(this, event);" runat="server"   Style="vertical-align: top"></asp:CheckBox>
                                        </td>
                                   </tr>
                                   <tr id="trCntUsageWidgetDesc" runat="server" style="vertical-align: top;">
                                        <td style="padding-top: 10px; width: 115px;">
                                                <asp:Label ID="lblCntUsageWidgetDesc" runat="server" Text="Widget Description:"></asp:Label>
                                        </td>
                                        <td style="padding-top: 10px;">
                                            <telerik:RadTextBox ID="rtbCntUsageWidgetDesc" runat="server" LabelWidth="60%" MaxLength="40"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3" Width="180px">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblCntUsageRequired" runat="server" Text="*" ForeColor="Red">
                                            </asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvCntUsageWidgetDesc" runat="server" ControlToValidate="rtbCntUsageWidgetDesc"
                                                ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please enter Widget Description"
                                                ValidationGroup="vgCntrlUsg"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                    <td colspan="3" align="center" style="width: 500px; padding-top: 12px; padding-left: 20px;">
                                        <telerik:RadButton ID="rbCntrlUsgSave" runat="server" Text="Save" OnClientClicked="rbCntrlUsgSave_OnClientClick"
                                            Width="80px" AutoPostBack="false" TabIndex="2">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbCntrlUsgCancel" runat="server" Text="Cancel" TabIndex="3" AutoPostBack="false"
                                            Width="80px" OnClientClicked="rbCntrlUsgCancel_OnClientClick">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwComments" runat="server" Title="Comments" Behaviors="Move,Close" OnClientShow="rwComments_OnClientShow"
            Modal="true" Width="680px" Height="165px" VisibleStatusbar="false" OnClientClose="rwComments_OnClientClose" KeepInScreenBounds="true">
            <ContentTemplate>
                <table id="tblComments" runat="server">
                    <tr>
                        <td id="tdCommentsText" valign="top" style="width: 400px" colspan="3" runat="server">
                            <telerik:RadTextBox ID="rtbComments" runat="server" TextMode="MultiLine" ReadOnly="true"
                                Width="650px" Height="105px" onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="4000">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwActComments" runat="server" Title="Comments" Behaviors="Move,Close" OnClientShow="rwActComments_OnClientShow"
            Modal="true" Width="680px" Height="165px" VisibleStatusbar="false" OnClientClose="rwActComments_OnClientClose" KeepInScreenBounds="true">
            <ContentTemplate>
                <table id="tblActComments" runat="server">
                    <tr>
                        <td id="tdActionComm" valign="top" style="width: 400px" colspan="3" runat="server">
                            <telerik:RadTextBox ID="rtbActComments" runat="server" TextMode="MultiLine" ReadOnly="true"
                                Width="650px" Height="105px" onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="4000">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
      
        <div>
            <div id="tblActionConfig" class="main_grid" runat="server" style="table-layout: fixed; width: 100%; padding-top: 5px;">
               
                  <div style="padding-right: 5px; padding-top: 5px; table-layout: fixed"">
                                    <asp:Label ID="lblControllerUsages" runat="server"></asp:Label>
                                    <telerik:RadGrid ID="rgControllerUsages" runat="server" AllowMultiColumnSorting="true" GridLines="None" AutoGenerateColumns="false"
                                        GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true" Width="100%" AllowSorting="true" PageSize="3" AllowPaging="true">
                                        <PagerStyle AlwaysVisible="true" />
                                        <ValidationSettings ValidationGroup="ValidateMenu"></ValidationSettings>
                                        <ClientSettings Selecting-AllowRowSelect="true">
                                            <ClientEvents OnGridCreated="GridCreated" OnCommand="rgControllerUsages_OnCommand" OnRowDataBound="rgControllerUsages_OnRowDataBound"   />
                                            <Scrolling AllowScroll="true" SaveScrollPosition="true" UseStaticHeaders="True" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                            ClientDataKeyNames="cont_usg_id, controller_name, role_specified_flag, widget_description,cont_id" DataKeyNames="cont_usg_id, controller_name, role_specified_flag, widget_description,cont_id" TableLayout="Fixed">
                                            <NoRecordsTemplate>
                                                <center>
                                                    No Records to Display
                                                </center>
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblCntrlUsg" runat="server" width="100%">
                                                    <tr>
                                                        <td runat="server" style="width: 20px">
                                                            <asp:ImageButton ID="ibAddNewControllerUsages" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                ToolTip="Add New Controller Usages" OnClientClick="return ibAddNewControllerUsages_OnClientClick(this);"
                                                                CommandName="InitInsert" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lbAddNewControllerUsages" runat="server" Text="Add Controller Usages" ToolTip="Add New Controller Usages"
                                                                SkinID="NoBold" OnClientClick="return ibAddNewControllerUsages_OnClientClick(this)"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                            <asp:LinkButton ID="lnkClearCntrlUsgFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkClearCntrlUsgFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                            <asp:LinkButton ID="lnkCntrlUsgFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkCntrlUsgFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 20px">
                                                            <asp:ImageButton ID="imgRefCntrlUsgGrid" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                OnClientClick="return imgRefCntrlUsgGrid_OnClientClick(this);" Width="18px" Height="18px" ToolTip="Refresh" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                    CancelText="Cancel" UniqueName="EditCommandColumn">
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="10%" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridBoundColumn HeaderText="Controller Name" DataField="controller_name" UniqueName="controller_name"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                    FilterControlWidth="60%">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="70%" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn DataField="role_specified_flag" HeaderText="Roles Specific?"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="50%" SortExpression="role_specified_flag" UniqueName="role_specified_flag">
                                                    <HeaderStyle Width="65px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                                    <ItemStyle Width="65px" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="chkCntUsageRolesSpecifiedFlag" runat="server" Enabled="false" />
                                                    </ItemTemplate>
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbCntUsageRolesSpecified" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("role_specified_flag").CurrentFilterValue %>'
                                                            Width="100%" OnClientSelectedIndexChanged="rcbCntUsageRolesSpecified_OnClientSelectedIndexChanged"
                                                            MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbCntUsageRolesSpecified" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbCntUsageRolesSpecified_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("role_specified_flag", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("role_specified_flag", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn HeaderText="Widget Description" DataField="widget_description" UniqueName="widget_description"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                    FilterControlWidth="60%">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="85%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="85%" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Wrap="True" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Wrap="True" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </div> 

                <div runat="server" style="padding-right: 5px; padding-top: 5px; table-layout: fixed">
                    <td valign="top" style="padding-right: 5px; width: 50%; padding-top: 5px; table-layout: fixed">
                        <telerik:RadGrid ID="rgAPI" runat="server" AllowMultiColumnSorting="true" GridLines="None" AutoGenerateColumns="false"
                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true" Width="100%" AllowSorting="true" PageSize="3" AllowPaging="true">
                            <PagerStyle AlwaysVisible="true" />
                            <ValidationSettings ValidationGroup="ValidateMenu"></ValidationSettings>
                            <ClientSettings Selecting-AllowRowSelect="true">
                                <ClientEvents OnGridCreated="GridCreated" OnCommand="rgAPI_OnCommand" />
                                <Scrolling AllowScroll="true" SaveScrollPosition="true" UseStaticHeaders="True" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                ClientDataKeyNames="application_name, controller_name, action_name, api_usg_id, mvc_act_id, api_act_id" DataKeyNames="application_name, controller_name, action_name, api_usg_id, mvc_act_id, api_act_id"
                                TableLayout="Fixed">
                                <NoRecordsTemplate>
                                    <center>
                                                No Records to Display
                                            </center>
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table id="tblAPI" runat="server" width="100%">
                                        <tr>
                                            <td runat="server" style="width: 20px">
                                                <asp:ImageButton ID="ibAddNewAPI" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add New API" OnClientClick="return ibAddNewAPI_OnClientClick(this);"
                                                    CommandName="InitInsert" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lbAddNewAPI" runat="server"
                                                    Text="API Usages" ToolTip="Add New API" SkinID="NoBold" OnClientClick="return ibAddNewAPI_OnClientClick(this)"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkClearFilterAPI" runat="server" Text="Clear Filter" OnClientClick="return lnkClearFilterAPI_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkAPIFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkAPIFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 20px">
                                                <asp:ImageButton ID="imgRefAPIGrid" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    OnClientClick="return imgRefAPIGrid_OnClientClick(this);" Width="18px" Height="18px" ToolTip="Refresh" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridBoundColumn HeaderText="API Name" DataField="application_name" UniqueName="application_name"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="80%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="80%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Controller Name" DataField="controller_name" UniqueName="controller_name"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="80%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="80%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Action Name" DataField="action_name" UniqueName="action_name"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="80%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="80%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="True" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="True" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                </div>             
            </div>
        
            <table id="tblActionConfigDtls" runat="server" style="display: none;">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwAction" runat="server" Behaviors="Move,Close" Modal="true" Width="470px" Height="390px"
                            OnClientClose="rwAction_OnClientClose" VisibleStatusbar="false">
                            <ContentTemplate>
                                <table id="tblActionDtl" runat="server" >
                                    <tr style="vertical-align: top;">
                                        <td style="padding-top: 10px; width: 115px;">
                                            <asp:Label ID="lblAction" runat="server" Text="Action Name : "></asp:Label>
                                        </td>
                                        <td style="padding-top: 10px;">
                                            <telerik:RadTextBox ID="rtbAction" runat="server" LabelWidth="60%" MaxLength="60"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1" Width="180px">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="Label4" runat="server" Text="*" ForeColor="Red">
                                            </asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvAction" runat="server" ControlToValidate="rtbAction"
                                                ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please enter Action Name"
                                                ValidationGroup="vgAction"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>

                                    <tr id="trRolesSpecifiedFlag" runat="server" style="vertical-align: top;">
                                        <td style="padding-top: 10px; width: 115px;">
                                            <asp:Label ID="lblRolesSpecifiedFlag" runat="server" Text="Roles Specific? :"></asp:Label>
                                        </td>
                                        <td style="padding-top: 10px;">
                                            <asp:CheckBox ID="cbRolesSpecifiedFlag" Checked="true" runat="server" onclick="cbRolesSpecifiedFlag_onclick(this)" onkeydown="return CheckBox_OnKeyDown(this, event);" Style="vertical-align: top"></asp:CheckBox>
                                    </td>
                                    </tr>

                                   <%--  <tr id="trWidgetDesc" runat="server" style="vertical-align: top;">
                                        <td style="padding-top: 10px; width: 115px;">
                                             <asp:Label ID="lblWidgetDesc" runat="server" Text="Widget Description:"></asp:Label>
                                    </td>
                                        <td style="padding-top: 10px;">
                                            <telerik:RadTextBox ID="rtbWidgetDesc" runat="server" LabelWidth="60%" MaxLength="40"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3" Width="180px">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="Label2" runat="server" Text="*" ForeColor="Red">
                                            </asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvWidgetDesc" runat="server" ControlToValidate="rtbWidgetDesc"
                                                ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please enter Widget Description"
                                                ValidationGroup="vgAction"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>--%>
                                     <tr id="trWidgetItem" runat="server" style="vertical-align: top;">
                                        <td style="padding-top: 10px; width: 115px;">
                                             <asp:Label ID="lblWidItem" runat="server" Text="Widget Item:"></asp:Label>
                                        </td>
                                        <td style="padding-top: 10px;">
                                             <telerik:RadComboBox ID="rcbWidgetItem" runat="server" EmptyMessage="" DataTextField="description" AppendDataBoundItems="true" EnableLoadOnDemand="true"
                                                 DataValueField="wid_item_id" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2" Width="180px" OnClientItemsRequesting="rcbWidgetItem_OnClientItemsRequesting">
                                                 <WebServiceSettings Method="GetWidgetItem" Path="WebActionConfiguration.aspx">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblWidgetItem" runat="server" Text="*" ForeColor="Red">
                                            </asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvWidgetItem" runat="server" ControlToValidate="rcbWidgetItem"
                                                ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please select Widget Item"
                                                ValidationGroup="vgAction"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>

                                    <tr id="trPackageName" runat="server" style="vertical-align: top;">
                                        <td style="padding-top: 10px; width: 110px;">
                                            <asp:Label ID="lblPackageName" runat="server" Text="Package Name : "></asp:Label>
                                        </td>
                                        <td style="padding-top: 10px;">
                                            <telerik:RadTextBox ID="rtbPackageName" runat="server" LabelWidth="60%" MaxLength="60"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2" Width="180px">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManPackageName" runat="server" Text="*" ForeColor="Red">
                                            </asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvPackageName" runat="server" ControlToValidate="rtbPackageName"
                                                ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please enter Package Name"
                                                ValidationGroup="vgAction"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr id="trProcedureName" runat="server" style="vertical-align: top;">
                                        <td style="padding-top: 10px; width: 110px;">
                                            <asp:Label ID="lblProcedureName" runat="server" Text="Procedure Name : "></asp:Label>
                                        </td>
                                        <td style="padding-top: 10px;">
                                            <telerik:RadTextBox ID="rtbProcedureName" runat="server" LabelWidth="60%" MaxLength="60"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3" Width="180px">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManProcedureName" runat="server" Text="*" ForeColor="Red">
                                            </asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvProcedureName" runat="server" ControlToValidate="rtbProcedureName"
                                                ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please enter Procedure Name"
                                                ValidationGroup="vgAction"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr id="trTimedOut" runat="server" style="vertical-align: top;">
                                        <td style="padding-top: 10px; width: 110px;">
                                            <asp:Label ID="lblTimedOut" runat="server" Text="Time Out : "></asp:Label>
                                        </td>
                                        <td style="padding-top: 10px;">
                                            <telerik:RadTextBox ID="rtbTimedOut" runat="server" LabelWidth="60%" MaxLength="10"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4" Width="180px">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManTimedOut" runat="server" Text="*" ForeColor="Red">
                                            </asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvTimedOut" runat="server" ControlToValidate="rtbTimedOut"
                                                ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please enter Time Out value"
                                                ValidationGroup="vgAction"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr style="vertical-align: top;">
                                        <td style="padding-top: 10px; width: 110px;">
                                            <asp:Label ID="lblActComments" runat="server" Text="Comments : "></asp:Label>
                                        </td>
                                        <td style="padding-top: 10px;">
                                            <telerik:RadTextBox ID="rtbActionComments" runat="server" LabelWidth="60%" MaxLength="4000" TextMode="MultiLine" Rows="3"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="6" Width="300px">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="3" align="center" style="width: 500px; padding-top: 12px; padding-left: 20px;">
                                            <telerik:RadButton ID="rbActionSave" runat="server" Text="Save" OnClientClicked="rbActionSave_OnClientClick"
                                                Width="80px" AutoPostBack="false" TabIndex="5">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbActionCancel" runat="server" Text="Cancel" TabIndex="6" AutoPostBack="false"
                                                Width="80px" OnClientClicked="rbActionCancel_OnClientClick">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table id="tblAPI" runat="server" style="display: none;">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwAPI" runat="server" Behaviors="Move,Close"
                            Modal="true" Width="725px" Height="525px" OnClientClose="rwAPI_OnClientClose" VisibleStatusbar="false">
                            <ContentTemplate>
                                <table>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgAPIUsages" runat="server" GridLines="None" AutoGenerateColumns="false" AllowMultiRowSelection="true"
                                                GroupPanelPosition="Top" Width="100%" AllowFilteringByColumn="true" AllowSorting="true" PageSize="10" AllowPaging="true">
                                                <PagerStyle AlwaysVisible="true" />
                                                <ClientSettings Selecting-AllowRowSelect="true">
                                                    <Selecting UseClientSelectColumnOnly="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnCommand="rgAPIUsages_OnCommand" OnRowSelected="rgAPIUsages_OnRowSelected" OnRowDeselected="rgAPIUsages_OnRowDeselected" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true" DataKeyNames="application_name, controller_name, action_name, act_id"
                                                    ClientDataKeyNames="application_name, controller_name, action_name, act_id">
                                                    <NoRecordsTemplate>
                                                        <center>
                                                                    No Records to Display
                                                                </center>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblapiTmplte" runat="server" width="100%">
                                                            <tr>
                                                                <td style="white-space: nowrap">
                                                                    <label id="lblAddAPIUsages" runat="server" title="Add API Usages" skinid="NoBold">Add API Usages</label>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkAPIUsagesClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkAPIUsagesClearFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkAPIUsagesFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkAPIUsagesFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 20px">
                                                                    <asp:ImageButton ID="imgRefAPIUsageGrid" runat="server" ImageUrl="~/Picture/Refresh.png" OnClientClick="return imgRefAPIUsageGrid_OnClientClick(this);"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn UniqueName="SelectColumn">
                                                            <ItemStyle Width="30px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                            <HeaderStyle Width="30px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridBoundColumn HeaderText="API Name" DataField="application_name" UniqueName="application_name"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="85%">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="40%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="40%" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Controller Name" DataField="controller_name" UniqueName="controller_name"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="85%">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="40%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="40%" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Action Name" DataField="action_name" UniqueName="action_name"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="85%">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="40%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="40%" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <telerik:RadListBox ID="rlbApi" runat="server" Style="display: none;">
                                            </telerik:RadListBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="3" align="center" style="width: 500px; padding-top: 20px; padding-left: 20px;">
                                            <telerik:RadButton ID="rbAPISave" runat="server" Text="Save" OnClientClicked="rbAPISave_OnClientClick"
                                                Width="80px" AutoPostBack="false" TabIndex="5">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbAPICancel" runat="server" Text="Cancel" TabIndex="6" AutoPostBack="false"
                                                Width="80px" OnClientClicked="rbAPICancel_OnClientClick">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
        </div>
        </div>
        <asp:HiddenField ID="hfActionMode" runat="server" />
        <asp:HiddenField ID="hfAppID" runat="server" />
        <asp:HiddenField ID="hfWidgetItemID" runat="server" />
        <asp:HiddenField ID="hfControllerId" runat="server" />
        <asp:HiddenField ID="hfServID" runat="server" />
        <asp:HiddenField ID="hfCntrlUsgID" runat="server" />
        <asp:HiddenField ID="hfActionID" runat="server" />
        <asp:HiddenField ID="hfContComments" runat="server" />
        <asp:HiddenField ID="hfActComments" runat="server" />       
    </form>
</body>
</html>
