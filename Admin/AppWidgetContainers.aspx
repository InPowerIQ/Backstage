<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AppWidgetContainers.aspx.vb" Inherits="Admin_AppWidgetContainers" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .lblContainerImagesInfo {
            color: Red;
            font-family: segoe ui;
            font-size: 12px;
            font-weight: normal !important;
            vertical-align: top !important;
        }

        .rwContainerItemClass {
            margin-top: 5px;
            padding-left: 5px;
            padding-right: 5px;
        }

        #rwAppWidgetContainers_C, #RadWindowWrapper_rwAppWidgetContainers, #rwAppWidgetContainerItems_C, .rwTable, #rgAPI_GridData {
            height: auto !important;
        }
    </style>
</head>
<body>
    <form id="fmAppAppWidgetContainers" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmAppWidgetContainers" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpAppWidgetContainers" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramWebActionConf" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="rgAPI">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="rgAPI" LoadingPanelID="ralpAppWidgetContainers" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbAppWidgetContainers" runat="server">
                <script type="text/javascript">
                    var reqFlag = "N";
                    var widget_cont_id = "";
                    var contentItemType = "";
                    var mode = "";
                    var rgWidItemID = "";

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

                    function CheckBox_OnKeyDown(sender, args) {
                        return !((args.keyCode == 10) || (args.keyCode == 13) || (args.keyCode == 8));
                    }


                    function pageLoad() {
                        $(document).ready(function () {
                            $("input").attr("autocomplete", "off");
                        });
                        if ($find("<%= rgAppWidgetContainers.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgAppWidgetContainers.ClientID %>").get_element(), "lnkAppWidgetContainershowHideFilter").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgAppWidgetContainers.ClientID %>").get_element(), "lnkAppWidgetContainershowHideFilter").click();
                            }
                        }
                        if ($find("<%= rgAppWidgetContainerItems.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgAppWidgetContainerItems.ClientID %>").get_element(), "lnkAppWidgetContainerItemsHideFilter").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgAppWidgetContainerItems.ClientID %>").get_element(), "lnkAppWidgetContainerItemsHideFilter").click();
                            }
                        }

                    }

                    function rgAppWidgetContainers_OnGridCreated(sender, args) {
                        var browserWinHeight;
                        if (typeof (window.innerWidth) == 'number') {
                            browserWinHeight = window.innerHeight;
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;

                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;
                        }
                        if (sender.get_id() == "rgAppWidgetContainers") {
                            if ($find("<%= rgAppWidgetContainers.ClientID %>") != null) {
                                var rgAppWidgetContainers = $find("<%= rgAppWidgetContainers.ClientID %>");
                                var scrollArea = rgAppWidgetContainers.GridDataDiv;
                                var provdecidedHt = browserWinHeight - 425;
                                if (scrollArea != null) {
                                    var dataHeight = rgAppWidgetContainers.get_masterTableView().get_element().clientHeight;
                                    if (provdecidedHt > dataHeight) {
                                        scrollArea.style.height = "125px";//dataHeight + 17 + "px";
                                        rgAppWidgetContainers.GridHeaderDiv.style.marginRight = "0px";
                                        rgAppWidgetContainers.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        scrollArea.style.height = "125px";//provdecidedHt + "px";
                                        rgAppWidgetContainers.GridHeaderDiv.style.marginRight = "17px";
                                        rgAppWidgetContainers.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                }
                            }
                        }
                        if (sender.get_id() == "rgAppWidgetContainerItems") {
                            if ($find("<%= rgAppWidgetContainerItems.ClientID %>") != null) {
                                var rgAppWidgetContainerItems = $find("<%= rgAppWidgetContainerItems.ClientID %>");
                                var scrollArea = rgAppWidgetContainerItems.GridDataDiv;
                                var provdecidedHt = browserWinHeight - 515;
                                if (scrollArea != null) {
                                    var dataHeight = rgAppWidgetContainerItems.get_masterTableView().get_element().clientHeight;
                                    if (provdecidedHt > dataHeight) {
                                        scrollArea.style.height = "245px";//dataHeight + 17 + "px";
                                        rgAppWidgetContainerItems.GridHeaderDiv.style.marginRight = "0px";
                                        rgAppWidgetContainerItems.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        scrollArea.style.height = "245px";// provdecidedHt + "px";
                                        rgAppWidgetContainerItems.GridHeaderDiv.style.marginRight = "17px";
                                        rgAppWidgetContainerItems.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                }
                            }
                        }

                    }

                    function rgAppWidgetContainers_OnCommand(sender, args) {
                        args.set_cancel(true);
                        var editedIndex = args.get_commandArgument();
                        if (args.get_commandName() == "Sort" || (args.get_commandName() == "Filter" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page")) {
                            BindAppWidgetContainers();
                            args.set_cancel(true);
                        }
                        if (args.get_commandName() == "Edit") {
                            sender.clearSelectedItems();
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[editedIndex].get_element());
                            $find("<%= rtbCode.ClientID%>").set_value(sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("wid_con_code"));
                            $find("<%= rtbDescription.ClientID%>").set_value(sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("description"));
                            $find("<%= rtbIconFileName.ClientID%>").set_value(sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("icon_file_name"));
                            $find("<%= rntbDisplaysequence.ClientID%>").set_value(sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("display_seq"));
                            document.getElementById("<%=hfWidCondID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("mob_wid_con_id");

                            var rgAppWidgetConValue = $find("<%= rgAppWidgetContainers.ClientID%>").get_masterTableView().get_dataItems()[editedIndex];

                            var reactAct = rgAppWidgetConValue.getDataKeyValue("React_Native_Action");

                            $find("<%= rtbReactNativeAction.ClientID %>").set_value(reactAct);
                            $find("<%= rtblandingPage.ClientID %>").set_value(rgAppWidgetConValue.getDataKeyValue("landing_page"))

                            var rgAppWidgetContainersValue = $find("<%= rgAppWidgetContainers.ClientID%>").get_masterTableView().get_dataItems()[editedIndex];
                            var appname = rgAppWidgetContainersValue.getDataKeyValue("app_name");
                            if ($find("<%= rcbAppName.ClientID%>").findItemByValue(appname) != null) {
                                $find("<%= rcbAppName.ClientID%>").findItemByValue(appname).select();
                            }
                            $find("<%= rwAppWidgetContainers.ClientID%>").set_title("Edit Container - " + sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("description"));
                            $find("<%= rwAppWidgetContainers.ClientID%>").set_height(document.getElementById("<%= tblRwAppWidgetContainers.ClientID%>").clientHeight + 350);
                            $find("<%= rwAppWidgetContainers.ClientID %>").show();
                            args.set_cancel(true);
                        }
                        else if (args.get_commandName() == "Delete") {
                            var mob_wid_con_id = sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("mob_wid_con_id");
                            if (confirm("Are you sure want to delete the container - " + sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("description") + "?")) {
                                PageMethods.ManageAppWidgetContainer("DELETE", "", "", "", "", "", "", "", mob_wid_con_id, ManageAppWidgetContainersuccess, GetAppWidgetContainersFailure);
                                args.set_cancel(true);
                            }
                        }
                        $("#rwAppWidgetContainers_C_rbContainerSave_input").css("padding-right", "7px", "!important");
                        $("#rwAppWidgetContainers_C_rbContainerCancel_input").css("padding-right", "9px", "!important");
                    }

                    function BindAppWidgetContainers() {
                        $find("<%= ralpAppWidgetContainers.ClientID %>").show("<%= tblAppWidgetContainers.ClientID %>");
                        var rgWidget = $find("<%=rgAppWidgetContainers.ClientID %>").get_masterTableView();
                        PageMethods.GetAppWidgetContainers(rgWidget.get_currentPageIndex(), rgWidget.get_pageSize(), rgWidget.get_sortExpressions().toString(), rgWidget.get_filterExpressions().toList(), GetAppWidgetContainersSuccess, GetAppWidgetContainersFailure);
                        return false;
                    }

                    function GetAppWidgetContainersSuccess(result) {
                        var rgAppWidgetContainers = $find("<%=rgAppWidgetContainers.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgAppWidgetContainers.set_virtualItemCount(result[0].RowCount);
                                rgAppWidgetContainers.set_dataSource(result);
                                rgAppWidgetContainers.clearSelectedItems();
                                rgAppWidgetContainers.dataBind();
                                rgAppWidgetContainers.get_dataItems()[0].set_selected(true);
                                rgAppWidgetContainers_OnGridCreated($find("<%= rgAppWidgetContainers.ClientID%>"), '');
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyAppWidgetContainers();
                        }
                        $find("<%= ralpAppWidgetContainers.ClientID %>").hide("<%= tblAppWidgetContainers.ClientID %>");
                        return false;
                    }

                    function GetAppWidgetContainersFailure(result) {
                        $find("<%= ralpAppWidgetContainers.ClientID%>").hide("<%=rgAppWidgetContainers.ClientID%>");
                        alert(result.get_message());
                        return false;
                    }

                    function BindEmptyAppWidgetContainers() {
                        var rgAppWidgetContainers = $find("<%= rgAppWidgetContainers.ClientID%>").get_masterTableView();
                        rgAppWidgetContainers.set_virtualItemCount(0);
                        rgAppWidgetContainers.set_dataSource(new Array());
                        rgAppWidgetContainers.dataBind();
                        $find("<%= rgAppWidgetContainers.ClientID %>").GridDataDiv.style.height = "50px";
                        BindEmptyWidContainerItems();
                        return false;
                    }

                    function rgAppWidgetContainers_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfWidCondID.ClientID%>").value == args.get_dataItem()["mob_wid_con_id"]) {
                            if (mode == "UPDATE") {
                                sender.get_masterTableView().selectItem(args.get_item().get_element());
                            }
                            document.getElementById("<%= hfWidCondID.ClientID%>").value = "";
                        }

                    }

                    function rgAppWidgetContainers_OnRowSelected() {
                        contentItemType = "";
                        BindAppWidContainerItems();
                    }

                    function imgAddAppWidgetContainers_OnClientClick() {
                        document.getElementById("<%= hfWidCondID.ClientID%>").value = "";
                        $find("<%=rtbCode.ClientID %>").set_value("");
                        $find("<%=rtbDescription.ClientID %>").set_value("");
                        $find("<%=rtbIconFileName.ClientID %>").set_value("");
                        $find("<%=rntbDisplaysequence.ClientID %>").set_value("");
                        $find("<%= rcbAppName.ClientID %>").clearSelection();
                        $find("<%= rcbAppName.ClientID %>").hideDropDown();
                        $find("<%= rtbReactNativeAction.ClientID%>").set_value("");
                        $find("<%= rtblandingPage.ClientID%>").set_value("");
                        ValidatorEnable(document.getElementById("<%= rfvCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvContainerDescription.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvContainerDisplaySequence.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvAppName.ClientID %>"), false);
                        $find("<%= rwAppWidgetContainers.ClientID%>").set_title("Add Container");
                        <%--$find("<%= rwAppWidgetContainers.ClientID%>").set_height(document.getElementById("<%= tblRwAppWidgetContainers.ClientID%>").clientHeight + 300);--%>
                        $find("<%= rwAppWidgetContainers.ClientID%>").show();
                        $("#rwAppWidgetContainers_C_rbContainerSave_input").css("padding-right", "7px", "!important");
                        $("#rwAppWidgetContainers_C_rbContainerCancel_input").css("padding-right", "9px", "!important");
                        return false;
                    }

                    function lnkWidgetContainerClearFilter_OnClientClick() {
                        clearFilterAppWidgetContainers();
                        return false;
                    }

                    function clearFilterAppWidgetContainers() {
                        var rgAppWidgetContainers = $find("<%= rgAppWidgetContainers.ClientID %>");
                        var filterRow = $telerik.$(rgAppWidgetContainers.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "wid_con_code").value = "";
                        $telerik.findElement(filterRow[0], "description").value = "";
                        $telerik.findElement(filterRow[0], "icon_file_name").value = "";
                        $telerik.findElement(filterRow[0], "display_seq").value = "";
                        $telerik.findElement(filterRow[0], "app_name").value = "";
                        $telerik.findElement(filterRow[0], "React_Native_Action").value = "";
                        $telerik.findElement(filterRow[0], "landing_page").value = "";

                        rgAppWidgetContainers.get_masterTableView().get_filterExpressions().clear();
                        BindAppWidgetContainers();
                    }

                    function lnkAppWidgetContainershowHideFilter_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgAppWidgetContainers.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgAppWidgetContainers.ClientID%>").get_element(), "lnkWidgetContainerClearFilter").style.display = "";
                        }
                        else {
                            $find("<%=rgAppWidgetContainers.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%=rgAppWidgetContainers.ClientID%>").get_element(), "lnkWidgetContainerClearFilter").style.display = "none";
                            clearFilterAppWidgetContainers();
                        }
                        return false;
                    }

                    function imgWidgetContainerRefresh_OnClientClick() {
                        BindAppWidgetContainers();
                        return false;
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rwAppWidgetContainers_OnClientClose() {
                        $find("<%=rtbCode.ClientID %>").set_value("");
                        $find("<%=rtbDescription.ClientID %>").set_value("");
                        $find("<%=rtbIconFileName.ClientID %>").set_value("");
                        $find("<%=rntbDisplaysequence.ClientID %>").set_value("");
                        $find("<%= rcbAppName.ClientID %>").clearSelection();
                        $find("<%= rcbAppName.ClientID %>").hideDropDown();
                        $find("<%= rtbReactNativeAction.ClientID%>").set_value("");
                        $find("<%= rtblandingPage.ClientID%>").set_value("");
                        ValidatorEnable(document.getElementById("<%= rfvCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvContainerDescription.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvContainerDisplaySequence.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvAppName.ClientID %>"), false);
                    }

                    function rbContainerSave_OnClientClicking(sender, args) {
                        ValidatorEnable(document.getElementById("<%= rfvCode.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvContainerDescription.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvContainerDisplaySequence.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvAppName.ClientID %>"), true);

                        if (!Page_ClientValidate("vgAppWidgetContainers")) {
                            args.set_cancel(true);
                            return false;
                        }
                        var rtbCode = $find("<%= rtbCode.ClientID%>").get_value().trim();
                        var rtbDescription = $find("<%= rtbDescription.ClientID%>").get_value().trim();
                        var icon_file_name = $find("<%= rtbIconFileName.ClientID%>").get_value().trim();
                        var rntbDisplaysequence = $find("<%= rntbDisplaysequence.ClientID %>").get_value();
                        var rcbAppName = $find("<%= rcbAppName.ClientID%>").get_value().trim();
                        var rtbReactNativeAction = $find("<%= rtbReactNativeAction.ClientID%>").get_value();
                        var rtblandingPage = $find("<%= rtblandingPage.ClientID%>").get_value();
                        var mob_wid_con_id = document.getElementById("<%=hfWidCondID.ClientID %>").value;
                        $find("<%= ralpAppWidgetContainers.ClientID %>").show("<%= tblAppWidgetContainers.ClientID %>");
                        if (mob_wid_con_id == "") {
                            mode = "INSERT";
                        }
                        else {
                            mode = "UPDATE";
                        }
                        PageMethods.ManageAppWidgetContainer(mode, rtbCode, rtbDescription, icon_file_name, rntbDisplaysequence, rcbAppName,
                            rtbReactNativeAction, rtblandingPage, mob_wid_con_id, ManageAppWidgetContainersuccess, GetAppWidgetContainersFailure);
                    }

                    function ManageAppWidgetContainersuccess(result) {
                        $find("<%= ralpAppWidgetContainers.ClientID %>").hide("<%=tblAppWidgetContainers.ClientID %>");
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfWidCondID.ClientID%>").value = result.split("|")[1];
                            $find("<%= rwAppWidgetContainers.ClientID%>").close();
                            BindAppWidgetContainers();
                        }
                        else {
                            alert(result);
                        }
                        return false;
                    }

                    function rbContainerCancel_OnClientClicking() {
                        $find("<%= rwAppWidgetContainers.ClientID %>").close();
                    }

                    //App Widget Container Items
                    function rgAppWidgetContainerItems_OnCommand(sender, args) {
                        args.set_cancel(true);
                        var editedIndex = args.get_commandArgument();
                        if (args.get_commandName() == "Sort" || (args.get_commandName() == "Filter" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page")) {
                            BindAppWidContainerItems();
                            args.set_cancel(true);
                        }
                        if (args.get_commandName() == "Edit") {
                            $("#rwAppWidgetContainerItems_C_tdlblcontaineritem").css('display', 'inline');
                            $("#rwAppWidgetContainerItems_C_tdlbltype").css('display', 'inline');
                            reqFlag = "Y";
                            document.getElementById("<%= tdrcbType.ClientID %>").style.display = "";
                            document.getElementById("<%= tdContainerItem.ClientID %>").style.display = "none";
                           <%-- document.getElementById("<%= lbltdType.ClientID %>").style.display = "";--%>
                            document.getElementById("<%= lblrwContaineritems.ClientID %>").style.display = "";
                            sender.clearSelectedItems();
                            widget_cont_id = $find("<%=rgAppWidgetContainers.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("mob_wid_con_id");
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[editedIndex].get_element());
                            document.getElementById("<%=hfWidConItemID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("mob_wid_con_item_id");
                            document.getElementById("<%=hfWidItemId.ClientID %>").value = sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("mob_wid_item_id");
                            var rgAppWidgetContainerItems = $find("<%= rgAppWidgetContainerItems.ClientID%>").get_masterTableView().get_dataItems()[editedIndex];

                            var type = rgAppWidgetContainerItems.getDataKeyValue("type");
                            if ($find("<%= rcbType.ClientID%>").findItemByValue(type) != null) {
                                $find("<%= rcbType.ClientID%>").findItemByValue(type).select();
                            }
                            var Description = rgAppWidgetContainerItems.getDataKeyValue("Description");
                            document.getElementById("<%= lblrwContaineritems.ClientID %>").innerHTML = Description;
                            $find("<%= rntbConItemDisplaySequence.ClientID%>").set_value(sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("display_seq"));
                            $find("<%= rwAppWidgetContainerItems.ClientID%>").set_title("Edit Container Item - " + sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("Description"));
                            <%--$find("<%= rwAppWidgetContainerItems.ClientID%>").set_height(document.getElementById("<%= tblAppWidgetContainerItems.ClientID%>").clientHeight + 235);--%>
                            $find("<%= rwAppWidgetContainerItems.ClientID %>").show();
                            args.set_cancel(true);
                        }
                        else if (args.get_commandName() == "Delete") {
                            document.getElementById("<%=hfWidConItemID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("mob_wid_con_item_id");
                            if (confirm("Are you sure want to delete the item - " + sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("Description") + "?")) {
                                PageMethods.ManageAppWidgetContainerItems("DELETE", "", "", "", "", document.getElementById("<%=hfWidConItemID.ClientID %>").value, ManageAppWidgetContainerItemsSuccess, GetAppWidgetContainersFailure);
                                args.set_cancel(true);
                            }
                        }
                        $("#rwAppWidgetContainerItems_C_rbContainerItemSave_input").css("padding-right", "7px", "!important");
                        $("#rwAppWidgetContainerItems_C_rbContainerItemCancel_input").css("padding-right", "9px", "!important");
                    }

                    function BindAppWidContainerItems() {
                        $find("<%= ralpAppWidgetContainers.ClientID%>").show("<%= tblAppWidgetContainers.ClientID %>");
                        var rgAppWidgetContainerItems = $find("<%=rgAppWidgetContainerItems.ClientID%>").get_masterTableView();
                        var rgAppWidgetContainers = $find("<%=rgAppWidgetContainers.ClientID%>").get_masterTableView();
                        widget_cont_id = "";
                        if (rgAppWidgetContainers.get_dataItems().length > 0) {
                            widget_cont_id = $find("<%=rgAppWidgetContainers.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("mob_wid_con_id");
                        }
                        PageMethods.GetAppWidContainerItems(widget_cont_id, rgAppWidgetContainerItems.get_currentPageIndex(), rgAppWidgetContainerItems.get_pageSize(), rgAppWidgetContainerItems.get_sortExpressions().toString(), rgAppWidgetContainerItems.get_filterExpressions().toList(), GetWidContainerItemsSuccess, GetAppWidgetContainersFailure);
                        return false;
                    }

                    function rgAppWidgetContainerItems_OnRowSelected() {
                        // BindAPIGrid();
                    }

                    function GetWidContainerItemsSuccess(result) {
                        var rgAppWidgetContainerItems = $find("<%=rgAppWidgetContainerItems.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgAppWidgetContainerItems.set_virtualItemCount(result[0].RowCount);
                                rgAppWidgetContainerItems.set_dataSource(result);
                                rgAppWidgetContainerItems.clearSelectedItems();
                                rgAppWidgetContainerItems.dataBind();
                                rgAppWidgetContainers_OnGridCreated($find("<%= rgAppWidgetContainerItems.ClientID%>"), '');
                                rgAppWidgetContainerItems.get_dataItems()[0].set_selected(true);
                                contentItemType = rgAppWidgetContainerItems.get_dataItems()[0].getDataKeyValue("type");
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyWidContainerItems();
                        }
                        $find("<%= ralpAppWidgetContainers.ClientID %>").hide("<%= tblAppWidgetContainers.ClientID %>");
                        return false;
                    }

                    function BindEmptyWidContainerItems() {
                        var rgAppWidgetContainerItems = $find("<%= rgAppWidgetContainerItems.ClientID %>").get_masterTableView();
                        rgAppWidgetContainerItems.set_virtualItemCount(0);
                        rgAppWidgetContainerItems.set_dataSource(new Array());
                        rgAppWidgetContainerItems.dataBind();
                        $find("<%= rgAppWidgetContainerItems.ClientID %>").GridDataDiv.style.height = "50px";
                        return false;
                    }

                    function rgAppWidgetContainerItems_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfWidConItemID.ClientID%>").value == args.get_dataItem()["mob_wid_con_item_id"]) {
                            if (mode == "UPDATE") {
                                sender.get_masterTableView().selectItem(args.get_item().get_element());
                            }
                            document.getElementById("<%= hfWidConItemID.ClientID %>").value = "";
                        }
                    }

                    function imgAddAppWidgetContainerItems_OnClientClick() {
                        if ($find("<%= rgAppWidgetContainers.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select container");
                        }
                        else {
                            document.getElementById("<%=hfWidConItemID.ClientID%>").value = "";
                            <%-- document.getElementById("<%= lbltdType.ClientID %>").style.display = "none";--%>
                            document.getElementById("<%= lblrwContaineritems.ClientID %>").style.display = "none";
                            ValidatorEnable(document.getElementById("<%= rfvType.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvContainerItem.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvConItemDispseq.ClientID %>"), false);
                            $find("<%= rwAppWidgetContainerItems.ClientID%>").set_title("Add Container Item");
                            <%--$find("<%= rwAppWidgetContainerItems.ClientID%>").set_height(document.getElementById("<%= tblAppWidgetContainerItems.ClientID%>").clientHeight + 240);--%>
                            $find("<%= rwAppWidgetContainerItems.ClientID%>").show();
                            widget_cont_id = $find("<%=rgAppWidgetContainers.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("mob_wid_con_id");
                            reqFlag = "N";
                            $("#rwAppWidgetContainerItems_C_rbContainerItemSave_input").css("padding-right", "7px", "!important");
                            $("#rwAppWidgetContainerItems_C_rbContainerItemCancel_input").css("padding-right", "9px", "!important");
                            if ($('#rwAppWidgetContainerItems_C_lblrwContaineritems').css("display") == 'none') {
                                $("#rwAppWidgetContainerItems_C_tdlblcontaineritem").css('display', 'none');
                                $("#rwAppWidgetContainerItems_C_tdlbltype").css('display', 'none');
                                return false;
                            }
                        }
                        return false;
                    }

                    function lnkAppWidgetContainerItemsClearFilter_OnClientClick() {
                        ClearFilterWidContainerItems();
                        return false;
                    }

                    function ClearFilterWidContainerItems() {
                        var rgAppWidgetContainerItems = $find("<%= rgAppWidgetContainerItems.ClientID %>");
                        var filterRow = $telerik.$(rgAppWidgetContainerItems.get_element()).find(".rgFilterRow");
                        var wid_item_code = $telerik.findElement(filterRow[0], "wid_item_code");
                        var Description = $telerik.findElement(filterRow[0], "Description");
                        var typeValue = $telerik.findElement(filterRow[0], "type");
                        var react_native_action = $telerik.findElement(filterRow[0], "react_native_action");
                        var display_seq = $telerik.findElement(filterRow[0], "display_seq");
                        rgAppWidgetContainerItems.get_masterTableView().get_filterExpressions().clear();
                        if (wid_item_code.value != "" || Description.value != "" || typeValue.value != "" || react_native_action.value != "" || display_seq.value != "") {
                            BindAppWidContainerItems();
                        }
                        wid_item_code.value = "";
                        Description.value = "";
                        typeValue.value = "";
                        react_native_action.value = "";
                        display_seq.value = "";
                        return false;
                    }

                    function lnkAppWidgetContainerItemsHideFilter_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            if ($find("<%= rgAppWidgetContainers.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                                alert("Please select container");
                            }
                            else {
                                $find("<%= rgAppWidgetContainerItems.ClientID%>").get_masterTableView().showFilterItem();
                                sender.innerHTML = "Hide Filter";
                                $telerik.findElement($find("<%= rgAppWidgetContainerItems.ClientID%>").get_element(), "lnkAppWidgetContainerItemsClearFilter").style.display = "";
                            }
                        }
                        else {
                            $find("<%= rgAppWidgetContainerItems.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgAppWidgetContainerItems.ClientID%>").get_element(), "lnkAppWidgetContainerItemsClearFilter").style.display = "none";
                            ClearFilterWidContainerItems();
                        }
                        return false;
                    }

                    function imgAppWidgetContainerItemsRefresh_OnClientClick() {
                        if ($find("<%= rgAppWidgetContainers.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select container");
                        }
                        else {
                            BindAppWidContainerItems();
                        }
                        return false;
                    }

                    function rwAppWidgetContainerItems_OnClientClose() {
                        widget_cont_id = "";
                        reqFlag = "N";
                        $find("<%= rcbContainerItem.ClientID %>").clearSelection();
                        $find("<%= rcbContainerItem.ClientID %>").clearItems();
                        $find("<%= rcbContainerItem.ClientID %>").hideDropDown();
                        $find("<%= rcbType.ClientID %>").clearSelection();
                        $find("<%= rcbType.ClientID %>").hideDropDown();
                        $find("<%= rntbConItemDisplaySequence.ClientID %>").set_value("");
                        ValidatorEnable(document.getElementById("<%= rfvType.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvContainerItem.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvConItemDispseq.ClientID %>"), false);
                        document.getElementById("<%= tdrcbType.ClientID %>").style.display = "";
                        document.getElementById("<%= tdContainerItem.ClientID %>").style.display = "";
                        document.getElementById("<%= hfType.ClientID%>").value = "";
                        return false;
                    }

                    function rcbtype_OnClientDropDownClosing() {
                        if ($find("<%= rcbType.ClientID %>").get_value() == "") {
                            $find("<%= rcbType.ClientID %>").clearSelection();
                        }
                    }

                    function rcbType_OnClientSelectedIndexChanging(sender, args) {
                        document.getElementById("<%=hfType.ClientID%>").value = args.get_item().get_value();
                 <%--   find("<%= rcbContainerItem.ClientID %>").clearItems();
                        $find("<%= rcbContainerItem.ClientID %>").clearSelection();
                        $find("<%= rntbConItemDisplaySequence.ClientID %>").set_value("");--%>
                        return false;
                    }

                    function rcbApp_OnClientDropDownClosing() {
                        if ($find("<%= rcbAppName.ClientID %>").get_value() == "") {
                            $find("<%= rcbAppName.ClientID %>").clearSelection();
                        }
                    }

                    function rcbApp_OnClientSelectedIndexChanging(sender, args) {
                        document.getElementById("<%=hfAppName.ClientID%>").value = args.get_item().get_value();
                        return false;
                    }

                    function rcbContainerItem_OnClientDropDownOpening(sender, args) {
                        var itemType = document.getElementById("<%= hfType.ClientID%>").value;
                        if (itemType == "") {
                            alert("Please select display type");
                            args.set_cancel(true);
                        }
                        return false;
                    }

                    function rcbContainerItem_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                       // var itemType = document.getElementById("<%= hfType.ClientID%>").value;
                        // if (itemType != "") {
                        sender.trackChanges();
                        //  args.get_context()["type"] = itemType;
                        args.get_context()["widget_cont_id"] = widget_cont_id;
                        //  }
                    }

                    function rbContainerItemSave_OnClientClicking(sender, args) {
                        if (reqFlag == "Y") {
                            ValidatorEnable(document.getElementById("<%= rfvConItemDispseq.ClientID %>"), true);
                            ValidatorEnable(document.getElementById("<%= rfvType.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvContainerItem.ClientID %>"), false);
                        }
                        if (reqFlag == "N") {
                            ValidatorEnable(document.getElementById("<%= rfvConItemDispseq.ClientID %>"), true);
                            ValidatorEnable(document.getElementById("<%= rfvType.ClientID %>"), true);
                            ValidatorEnable(document.getElementById("<%= rfvContainerItem.ClientID %>"), true);
                        }
                        if (!Page_ClientValidate("vgContainerItems")) {
                            args.set_cancel(true);
                            return false;
                        }
                        var mob_wid_item_id;
                        var rntbConItemDisplaySequence = $find("<%= rntbConItemDisplaySequence.ClientID%>").get_value();
                        var rntbConItemDisplayType = $find("<%= rcbType.ClientID%>").get_value();
                        $find("<%= ralpAppWidgetContainers.ClientID %>").show("<%= tblAppWidgetContainers.ClientID %>");
                        if (document.getElementById("<%=hfWidConItemID.ClientID %>").value == "") {
                            mode = "INSERT";
                            mob_wid_item_id = $find("<%= rcbContainerItem.ClientID%>").get_value();
                        }
                        else {
                            mode = "UPDATE";
                            mob_wid_item_id = document.getElementById("<%=hfWidItemId.ClientID %>").value;
                        }
                        PageMethods.ManageAppWidgetContainerItems(mode, mob_wid_item_id, rntbConItemDisplaySequence, rntbConItemDisplayType, widget_cont_id, document.getElementById("<%=hfWidConItemID.ClientID %>").value, ManageAppWidgetContainerItemsSuccess, GetAppWidgetContainersFailure);
                        return false;
                    }

                    function ManageAppWidgetContainerItemsSuccess(result) {
                        $find("<%= ralpAppWidgetContainers.ClientID %>").hide("<%=tblAppWidgetContainers.ClientID %>");
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfWidConItemID.ClientID%>").value = result.split("|")[1];
                            document.getElementById("<%=hfWidItemId.ClientID %>").value = "";
                            $find("<%= rwAppWidgetContainerItems.ClientID%>").close();
                            BindAppWidContainerItems();
                            return false;
                        }
                        else {
                            alert(result);
                        }
                    }
                    function rbContainerItemCancel_OnClientClicking() {
                        $find("<%= rwAppWidgetContainerItems.ClientID %>").close();
                    }
                </script>
            </telerik:RadScriptBlock>

            <table id="tblAppWidgetContainers" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td colspan="2">
                        <telerik:RadGrid ID="rgAppWidgetContainers" runat="server" AutoGenerateColumns="false"
                            Width="100%" AllowFilteringByColumn="true" AllowSorting="true" PageSize="50" AllowPaging="true">
                            <PagerStyle AlwaysVisible="true" />
                            <ClientSettings>
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <ClientEvents OnGridCreated="rgAppWidgetContainers_OnGridCreated" OnCommand="rgAppWidgetContainers_OnCommand"
                                    OnRowDataBound="rgAppWidgetContainers_OnRowDataBound" OnRowSelected="rgAppWidgetContainers_OnRowSelected" />
                            </ClientSettings>
                            <MasterTableView CommandItemDisplay="Top" AllowFilteringByColumn="true" AutoGenerateColumns="false" AllowMultiColumnSorting="true" TableLayout="Fixed"
                                ClientDataKeyNames="mob_wid_con_id,wid_con_code,description,icon,icon_file_name,
                                                    display_seq,app_name,React_Native_Action,landing_page"
                                DataKeyNames="mob_wid_con_id">
                                <CommandItemTemplate>
                                    <table width="100%" runat="server">
                                        <tr>
                                            <td style="width: 1px;">
                                                <asp:ImageButton ID="imgAddAppWidgetContainers" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Container" OnClientClick="return imgAddAppWidgetContainers_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap; vertical-align: top">
                                                <asp:LinkButton ID="lnkAddAppWidgetContainers" runat="server"
                                                    Text="Add Container" ToolTip="Add Container" SkinID="NoBold"
                                                    OnClientClick="return imgAddAppWidgetContainers_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 10px; vertical-align: top">
                                                <asp:LinkButton ID="lnkWidgetContainerClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkWidgetContainerClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 58px; vertical-align: top">
                                                <asp:LinkButton ID="lnkAppWidgetContainershowHideFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkAppWidgetContainershowHideFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 20px;">
                                                <asp:ImageButton ID="imgWidgetContainerRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" OnClientClick="return imgWidgetContainerRefresh_OnClientClick(this);"
                                                    Width="18px" Height="18px" ToolTip="Refresh" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <NoRecordsTemplate>
                                    <div align="center">
                                        No records to display
                                    </div>
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton">
                                        <HeaderStyle HorizontalAlign="Center" Width="5%" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Center" Width="5%" VerticalAlign="Top" Wrap="true" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridBoundColumn HeaderText="App Name" DataField="app_name" UniqueName="app_name" SortExpression="app_name"
                                        CurrentFilterFunction="StartsWith" AllowFiltering="true" AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="80%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="15%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="15%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Code" DataField="wid_con_code" UniqueName="wid_con_code" SortExpression="wid_con_code"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right" FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="8%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="8%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Description" DataField="description" UniqueName="description" SortExpression="description"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="80%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="15%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="15%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Icon Name" DataField="icon_file_name" UniqueName="icon_file_name" SortExpression="icon_file_name"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="80%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="15%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="15%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="React_Native_Action" SortExpression="React_Native_Action"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="90%" AutoPostBackOnFilter="true"
                                        HeaderText="Menu Action" UniqueName="React_Native_Action">
                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="landing_page" SortExpression="landing_page"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="90%" AutoPostBackOnFilter="true"
                                        HeaderText="Landing Page" UniqueName="landing_page">
                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Display Sequence" DataField="display_seq" UniqueName="display_seq" SortExpression="display_seq"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="10%" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="10%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td colspan="2">
                        <telerik:RadGrid ID="rgAppWidgetContainerItems" runat="server" AutoGenerateColumns="false" HeaderStyle-Font-Bold="true" Width="100%"
                            AllowSorting="true" AllowPaging="true" PageSize="50" AllowFilteringByColumn="true">
                            <PagerStyle AlwaysVisible="true" />
                            <ClientSettings>
                                <ClientEvents OnGridCreated="rgAppWidgetContainers_OnGridCreated" OnCommand="rgAppWidgetContainerItems_OnCommand"
                                    OnRowDataBound="rgAppWidgetContainerItems_OnRowDataBound" OnRowSelected="rgAppWidgetContainerItems_OnRowSelected" />
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            </ClientSettings>
                            <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" AllowMultiColumnSorting="true" AllowFilteringByColumn="true"
                                ClientDataKeyNames="mob_wid_con_id,mob_wid_con_item_id,mob_wid_item_id,wid_item_code,Description,type,react_native_action,display_seq,cont_item_cnt" DataKeyNames="mob_wid_con_id">
                                <CommandItemTemplate>
                                    <table width="100%" runat="server">
                                        <tr>
                                            <td style="width: 1px">
                                                <asp:ImageButton ID="imgAddAppWidgetContainerItems" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Container Item" OnClientClick="return imgAddAppWidgetContainerItems_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap; vertical-align: top">
                                                <asp:LinkButton ID="lnkAddAppWidgetContainerItems" runat="server"
                                                    Text="Add Container Item" ToolTip="Add Container Item" SkinID="NoBold"
                                                    OnClientClick="return imgAddAppWidgetContainerItems_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 10px; vertical-align: top">
                                                <asp:LinkButton ID="lnkAppWidgetContainerItemsClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkAppWidgetContainerItemsClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 58px; vertical-align: top">
                                                <asp:LinkButton ID="lnkAppWidgetContainerItemsHideFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkAppWidgetContainerItemsHideFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 20px;">
                                                <asp:ImageButton ID="imgAppWidgetContainerItemsRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" OnClientClick="return imgAppWidgetContainerItemsRefresh_OnClientClick(this);"
                                                    Width="18px" Height="18px" ToolTip="Refresh" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <NoRecordsTemplate>
                                    <div align="center">
                                        No records to display
                                    </div>
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton">
                                        <HeaderStyle VerticalAlign="Top" Width="5%" Wrap="False" HorizontalAlign="Center" />
                                        <ItemStyle VerticalAlign="Top" Wrap="False" Width="5%" HorizontalAlign="Center"></ItemStyle>
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridBoundColumn HeaderText="Code" DataField="wid_item_code" UniqueName="wid_item_code" SortExpression="wid_item_code" FilterControlWidth="80%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="15%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="15%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Description" DataField="Description" UniqueName="Description" SortExpression="Description"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right" FilterControlWidth="80%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="15%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="15%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Display Type" DataField="type" UniqueName="type" SortExpression="type" FilterControlWidth="80%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="15%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="15%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Menu Action" DataField="react_native_action" UniqueName="react_native_action" SortExpression="react_native_action"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right" FilterControlWidth="90%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="35%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="35%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Display Sequence" DataField="display_seq" UniqueName="display_seq" SortExpression="display_seq"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right" FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="10%" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="10%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>

            </table>
            <telerik:RadWindow ID="rwAppWidgetContainers" runat="server" Behaviors="Move,close" Modal="true" VisibleStatusbar="false"
                KeepInScreenBounds="true" Width="435px" OnClientClose="rwAppWidgetContainers_OnClientClose">
                <ContentTemplate>
                    <table id="tblRwAppWidgetContainers" runat="server" style="margin-top: 10px; margin-left: 20px; margin-bottom: 10px">
                        <tr>
                            <td valign="top" style="width: 80px;">
                                <asp:Label ID="lblAppName" runat="server" Text="App Name : ">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 245px; padding-left: 3.5px; padding-top: 5px;">
                                <telerik:RadComboBox ID="rcbAppName" runat="server" TabIndex="1" MarkFirstMatch="true" AppendDataBoundItems="true"
                                    OnClientKeyPressing="OnClientKeyPressing" ClientEvents-OnKeyPress="RestrictEnterKey" EmptyMessage=" "
                                    OnClientSelectedIndexChanging="rcbApp_OnClientSelectedIndexChanging" Width="230px"
                                    OnClientDropDownClosing="rcbApp_OnClientDropDownClosing">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="KONGIQ" Value="KONGIQ" />
                                        <telerik:RadComboBoxItem Text="KONGIQ_ADMIN" Value="KONGIQ_ADMIN" />
                                        <telerik:RadComboBoxItem Text="MyORCHR" Value="MYORCHR" />
                                        <telerik:RadComboBoxItem Text="ORCHR_ADMIN" Value="ORCHR_ADMIN" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblAppNameMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvAppName" runat="server" ControlToValidate="rcbAppName" Display="Dynamic"
                                    ErrorMessage="Please select the app name" ForeColor="Red" ValidationGroup="vgAppWidgetContainers"></asp:RequiredFieldValidator>
                            </td>
                        </tr>

                        <tr>
                            <td valign="top" style="width: 80px;">
                                <asp:Label ID="lblCode" runat="server" Text="Code : ">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 190px; padding-left: 3.5px;">
                                <telerik:RadTextBox ID="rtbCode" runat="server" Width="230px" MaxLength="20" TabIndex="2" Style="text-transform: uppercase;"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblCodeMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode" Display="Dynamic"
                                    ErrorMessage="Please enter the code" ForeColor="Red" ValidationGroup="vgAppWidgetContainers"></asp:RequiredFieldValidator>

                            </td>
                        </tr>
                        <tr>
                            <td valign="top" style="width: 80px; padding-top: 5px">
                                <asp:Label ID="lblDescription" runat="server" Text="Description : ">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 190px; padding-left: 3.5px; padding-top: 5px;">
                                <telerik:RadTextBox ID="rtbDescription" runat="server" Width="230px" MaxLength="25" TabIndex="3" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblDescriptionMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvContainerDescription" runat="server" ControlToValidate="rtbDescription" Display="Dynamic"
                                    ErrorMessage="Please enter the description" ForeColor="Red" ValidationGroup="vgAppWidgetContainers"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" style="width: 80px;">
                                <asp:Label ID="lblIconFileName" runat="server" Text="Icon Name : " Style="width: 80px">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 190px; padding-left: 3.5px; padding-top: 5px;">
                                <telerik:RadTextBox ID="rtbIconFileName" runat="server" Width="230px" MaxLength="60" TabIndex="4" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <br />
                            </td>
                        </tr>

                        <tr id="trReactNativeAction" runat="server">
                            <td valign="top" style="padding-left: 2px">
                                <asp:Label ID="lblReactNativeAction" runat="server" Text="Menu Action:"></asp:Label>
                            </td>
                            <td valign="top" style="width: 245px; padding-left: 3.5px; padding-top: 5px;">
                                <telerik:RadTextBox ID="rtbReactNativeAction" runat="server" Width="230px" MaxLength="128" TabIndex="5"
                                    Style="display: inline" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <br />
                            </td>
                        </tr>

                        <tr id="trLandingPage" runat="server">
                            <td valign="top" style="padding-left: 2px">
                                <asp:Label ID="lblLandingPage" runat="server" Text="Landing Page:"></asp:Label>
                            </td>
                            <td valign="top" style="width: 245px; padding-left: 3.5px; padding-top: 5px;">
                                <telerik:RadTextBox ID="rtblandingPage" runat="server" Width="230px" MaxLength="128" TabIndex="5"
                                    Style="display: inline" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <br />
                            </td>
                        </tr>

                        <tr>
                            <td valign="top" style="width: 120px">
                                <asp:Label ID="lblDisplaySequence" runat="server" Text="Display Sequence : " Style="width: 50px">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 120px; padding-left: 3.5px; padding-top: 5px;">
                                <telerik:RadNumericTextBox ID="rntbDisplaysequence" runat="server" MaxLength="5" NumberFormat-DecimalDigits="0" Width="230px" TabIndex="6" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"></telerik:RadNumericTextBox>
                                <asp:Label ID="lblDisplaySequenceMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvContainerDisplaySequence" runat="server" ControlToValidate="rntbDisplaysequence" Display="Dynamic"
                                    ErrorMessage="Please enter the display sequence" ForeColor="Red" ValidationGroup="vgAppWidgetContainers"></asp:RequiredFieldValidator>
                            </td>
                        </tr>

                        <tr>
                            <td colspan="2" align="center" valign="top" style="padding-top: 15px;">
                                <telerik:RadButton ID="rbContainerSave" runat="server" Text="Save" TabIndex="7"
                                    text-align="center" AutoPostBack="false" ToolTip="Save" Width="70px"
                                    OnClientClicking="rbContainerSave_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbContainerCancel" runat="server" Text="Cancel" AutoPostBack="false" TabIndex="8"
                                    Width="70px" text-align="center" ToolTip="Cancel" OnClientClicking="rbContainerCancel_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwAppWidgetContainerItems" runat="server" Behaviors="Move,close" Modal="true" VisibleStatusbar="false"
                KeepInScreenBounds="true" Width="345px" Height="260px" OnClientClose="rwAppWidgetContainerItems_OnClientClose">
                <ContentTemplate>
                    <table id="tblAppWidgetContainerItems" runat="server" style="padding-top: 14px; margin-left: 14px; padding-bottom: 14px">
                        <tr>
                            <td style="width: 120px;">
                                <asp:Label ID="lblContainerItem" runat="server" Text="Container Item : ">
                                </asp:Label>
                            </td>
                            <td id="tdlblcontaineritem">
                                <asp:Label ID="lblrwContaineritems" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                            <td id="tdContainerItem" runat="server">
                                <telerik:RadComboBox ID="rcbContainerItem" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true" TabIndex="2"
                                    AppendDataBoundItems="true" EnableLoadOnDemand="true" AutoPostBack="false" DropDownWidth="550px" DataTextField="description"
                                    OnClientItemsRequesting="rcbContainerItem_OnClientItemsRequesting"
                                    DataValueField="mob_wid_item_id" OnClientKeyPressing="OnClientKeyPressing" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 300px; text-align: center">
                                                    <asp:Label ID="lblCode" runat="server" Text="Code"></asp:Label>
                                                </td>
                                                <td style="width: 200px; text-align: center">
                                                    <asp:Label ID="lblContainerItemDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                             <tr>
                                                 <td align="left" style="width:300px; ">
                                                        #= Attributes.wid_item_code #
                                                 </td>   
                                                 <td align="left" style="width:200px">
                                                        #= Text #   
                                                 </td>   
                                              </tr>
                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="AppWidgetContainers.aspx" Method="GetMenuName">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblContainerItemMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td></td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvContainerItem" runat="server" ControlToValidate="rcbContainerItem" Display="Dynamic" TabIndex="4" clientevents-onkeypress="RestrictEnterKey"
                                    ErrorMessage="Please select container item" ForeColor="Red" ValidationGroup="vgContainerItems"></asp:RequiredFieldValidator>
                            </td>
                        </tr>

                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblType" runat="server" Text="Display Type : ">
                                </asp:Label>
                            </td>
                            <%--<td id="tdlbltype">
                                <asp:Label ID="lbltdType" runat="server" SkinID="NoBold"></asp:Label>
                            </td>--%>
                            <td id="tdrcbType" runat="server">
                                <telerik:RadComboBox ID="rcbType" runat="server" TabIndex="1" MarkFirstMatch="true" AppendDataBoundItems="true"
                                    OnClientKeyPressing="OnClientKeyPressing" ClientEvents-OnKeyPress="RestrictEnterKey" EmptyMessage=" "
                                    OnClientSelectedIndexChanging="rcbType_OnClientSelectedIndexChanging"
                                    OnClientDropDownClosing="rcbtype_OnClientDropDownClosing">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="CARD" Value="CARD" />
                                        <telerik:RadComboBoxItem Text="ROUNDED_CARD" Value="ROUNDED_CARD" />
                                        <telerik:RadComboBoxItem Text="LIST" Value="LIST" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblTypeMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td></td>
                            <td>

                                <asp:RequiredFieldValidator ID="rfvType" runat="server" ControlToValidate="rcbType" Display="Dynamic"
                                    ErrorMessage="Please select display type" ForeColor="Red" ValidationGroup="vgContainerItems"></asp:RequiredFieldValidator>
                            </td>
                        </tr>

                        <tr>
                            <td valign="top" style="width: 120px">
                                <asp:Label ID="lblConItemDispseq" runat="server" Text="Display Sequence : ">
                                </asp:Label>
                            </td>
                            <td>
                                <telerik:RadNumericTextBox ID="rntbConItemDisplaySequence" runat="server" MaxLength="5" NumberFormat-DecimalDigits="0" onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblConItemDispseqMand" runat="server" Text="*" ForeColor="Red"></asp:Label>

                            </td>
                        </tr>
                        <tr>
                            <td></td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvConItemDispseq" runat="server" ControlToValidate="rntbConItemDisplaySequence" Display="Dynamic"
                                    ErrorMessage="Please enter display sequence" ForeColor="Red" ValidationGroup="vgContainerItems"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        </tr>
                        <tr>
                            <td colspan="2" align="center" valign="top" style="padding-top: 7px">
                                <div style="margin-left: -16px">
                                    <telerik:RadButton ID="rbContainerItemSave" runat="server" Text="Save" TabIndex="4"
                                        text-align="center" AutoPostBack="false" ToolTip="Save" Width="70px" OnClientClicking="rbContainerItemSave_OnClientClicking">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbContainerItemCancel" runat="server" Text="Cancel" AutoPostBack="false" TabIndex="5"
                                        Width="70px" text-align="center" ToolTip="Cancel" OnClientClicking="rbContainerItemCancel_OnClientClicking" Style="padding-right: 7px">
                                    </telerik:RadButton>
                                </div>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>


            <asp:HiddenField ID="hfType" runat="server" />
            <asp:HiddenField ID="hfAppName" runat="server" />
            <asp:HiddenField ID="hfWidItemId" runat="server" />
            <asp:HiddenField ID="hfWidConItemID" runat="server" />
            <asp:HiddenField ID="hfWidCondID" runat="server" />
        </div>
    </form>
</body>
</html>
