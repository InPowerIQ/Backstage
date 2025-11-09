<%@ Page Language="VB" AutoEventWireup="false" CodeFile="WidgetContainers.aspx.vb" Inherits="Admin_WidgetContainers" %>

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

        #rwWidgetContainerItems_C_tblWidgetContainerItems tr {
            height: 18px;
        }

        #rwWidgetContainerItems_C_tblWidgetContainerItems td {
            width: 280px;
        }

        #rwWidgetContainers_C_tblRwWidgetContainers tr {
            height: 20px;
        }
    </style>
</head>
<body>
    <form id="fmWidgetContainers" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmWidgetContainers" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpWidgetContainers" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbWidgetContainers" runat="server">
                <script type="text/javascript">

                    var reqFlag = "N";
                    var widget_cont_id = "";
                    var contentItemType = "";
                    var mode = "";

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
                        $(document).ready(function () {
                            $("input").attr("autocomplete", "off");
                        });
                        if ($find("<%= rgWidgetContainers.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgWidgetContainers.ClientID %>").get_element(), "lnkWidgetContainerShowHideFilter").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgWidgetContainers.ClientID %>").get_element(), "lnkWidgetContainerShowHideFilter").click();
                            }
                        }
                        if ($find("<%= rgWidgetContainerItems.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgWidgetContainerItems.ClientID %>").get_element(), "lnkWidgetContainerItemsHideFilter").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgWidgetContainerItems.ClientID %>").get_element(), "lnkWidgetContainerItemsHideFilter").click();
                            }
                        }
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

                    function rgWidgetContainers_OnGridCreated(sender, args) {
                        var browserWinHeight;
                        if (typeof (window.innerWidth) == 'number') {
                            browserWinHeight = window.innerHeight;
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;
                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;
                        }
                        if (sender.get_id() == "rgWidgetContainers") {
                            if ($find("<%= rgWidgetContainers.ClientID %>") != null) {
                                var rgWidgetContainers = $find("<%= rgWidgetContainers.ClientID %>");
                                var scrollArea = rgWidgetContainers.GridDataDiv;
                                var provdecidedHt = browserWinHeight - 440;
                                if (scrollArea != null) {
                                    var dataHeight = rgWidgetContainers.get_masterTableView().get_element().clientHeight;
                                    if (provdecidedHt > dataHeight) {
                                        scrollArea.style.height = dataHeight + 17 + "px";
                                        rgWidgetContainers.GridHeaderDiv.style.marginRight = "0px";
                                        rgWidgetContainers.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        scrollArea.style.height = provdecidedHt + "px";
                                        rgWidgetContainers.GridHeaderDiv.style.marginRight = "17px";
                                        rgWidgetContainers.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                }
                            }
                        }
                        if (sender.get_id() == "rgWidgetContainerItems") {
                            if ($find("<%= rgWidgetContainerItems.ClientID %>") != null) {
                                var rgWidgetContainerItems = $find("<%= rgWidgetContainerItems.ClientID %>");
                                var scrollArea = rgWidgetContainerItems.GridDataDiv;
                                var provdecidedHt = browserWinHeight - 515;
                                if (scrollArea != null) {
                                    var dataHeight = rgWidgetContainerItems.get_masterTableView().get_element().clientHeight;
                                    if (provdecidedHt > dataHeight) {
                                        scrollArea.style.height = dataHeight + 17 + "px";
                                        rgWidgetContainerItems.GridHeaderDiv.style.marginRight = "0px";
                                        rgWidgetContainerItems.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        scrollArea.style.height = provdecidedHt + "px";
                                        rgWidgetContainerItems.GridHeaderDiv.style.marginRight = "17px";
                                        rgWidgetContainerItems.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                }
                            }
                        }
                    }

                    function rgWidgetContainers_OnCommand(sender, args) {
                        args.set_cancel(true);
                        var editedIndex = args.get_commandArgument();
                        if (args.get_commandName() == "Sort" || (args.get_commandName() == "Filter" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page")) {
                            BindWidgetContainers();
                            args.set_cancel(true);
                        }
                        if (args.get_commandName() == "Edit") {
                            sender.clearSelectedItems();
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[editedIndex].get_element());
                            $find("<%= rtbCode.ClientID%>").set_value(sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("wid_con_code"));
                            $find("<%= rtbDescription.ClientID%>").set_value(sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("description"));
                            $find("<%= rtbIconFileName.ClientID%>").set_value(sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("icon_file_name"));
                            $find("<%= rntbDisplaysequence.ClientID%>").set_value(sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("display_seq"));
                            document.getElementById("<%=hfWidCondID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("wid_con_id");
                            var allow_customization_flag = sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("allow_customization_flag");
                            if (allow_customization_flag == "Y") {
                                document.getElementById("<%= cbAllowCustomization.ClientID%>").checked = true;
                            }
                            else {
                                document.getElementById("<%= cbAllowCustomization.ClientID%>").checked = false;
                            }
                            $find("<%= rwWidgetContainers.ClientID%>").set_title("Edit Container - " + sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("description"));
                            $find("<%= rwWidgetContainers.ClientID%>").set_height(document.getElementById("<%= tblRwWidgetContainers.ClientID%>").clientHeight + 360);
                            $find("<%= rwWidgetContainers.ClientID %>").show();
                            args.set_cancel(true);
                        }
                        else if (args.get_commandName() == "Delete") {
                            var wid_con_id = sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("wid_con_id");
                            if (confirm("Are you sure want to delete the container - " + sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("description") + "?")) {
                                PageMethods.ManageWidgetContainer("DELETE", "", "", "", "", "", wid_con_id, ManageWidgetContainerSuccess, GetWidgetContainersFailure);
                                args.set_cancel(true);
                            }
                        }
                        $("#rwWidgetContainers_C_rbContainerSave_input").css("padding-right", "7px", "!important");
                        $("#rwWidgetContainers_C_rbContainerCancel_input").css("padding-right", "9px", "!important");
                    }

                    function BindWidgetContainers() {
                        $find("<%= ralpWidgetContainers.ClientID %>").show("<%= tblWidgetContainers.ClientID %>");
                        var rgWidget = $find("<%=rgWidgetContainers.ClientID %>").get_masterTableView();
                        PageMethods.GetWidgetContainers(rgWidget.get_currentPageIndex(), rgWidget.get_pageSize(), rgWidget.get_sortExpressions().toString(), rgWidget.get_filterExpressions().toList(), GetWidgetContainersSuccess, GetWidgetContainersFailure);
                        return false;
                    }

                    function GetWidgetContainersSuccess(result) {
                        var rgwidgetContainers = $find("<%=rgWidgetContainers.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgwidgetContainers.set_virtualItemCount(result[0].RowCount);
                                rgwidgetContainers.set_dataSource(result);
                                rgwidgetContainers.clearSelectedItems();
                                rgwidgetContainers.dataBind();
                                rgwidgetContainers.get_dataItems()[0].set_selected(true);
                                rgWidgetContainers_OnGridCreated($find("<%= rgWidgetContainers.ClientID%>"), '');
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyWidgetContainers();
                        }
                        $find("<%= ralpWidgetContainers.ClientID %>").hide("<%= tblWidgetContainers.ClientID %>");
                        return false;
                    }

                    function GetWidgetContainersFailure(result) {
                        $find("<%= ralpWidgetContainers.ClientID%>").hide("<%=rgWidgetContainers.ClientID%>");
                        alert(result.get_message());
                        return false;
                    }

                    function BindEmptyWidgetContainers() {
                        var rgWidgetContainers = $find("<%= rgWidgetContainers.ClientID%>").get_masterTableView();
                        rgWidgetContainers.set_virtualItemCount(0);
                        rgWidgetContainers.set_dataSource(new Array());
                        rgWidgetContainers.dataBind();
                        $find("<%= rgWidgetContainers.ClientID %>").GridDataDiv.style.height = "25px";
                        BindEmptyWidContainerItems();
                        return false;
                    }

                    function rgWidgetContainers_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfWidCondID.ClientID%>").value == args.get_dataItem()["wid_con_id"]) {
                            if (mode == "UPDATE") {
                                sender.get_masterTableView().selectItem(args.get_item().get_element());
                            }
                            document.getElementById("<%= hfWidCondID.ClientID%>").value = "";
                        }
                        var cbAllowCustomizationFlg = args.get_item().findElement("cbAllowCustomizationFlg");
                        if (cbAllowCustomizationFlg != null) {
                            var allow_customization_flag = args.get_dataItem()["allow_customization_flag"];
                            if (allow_customization_flag == "Y") {
                                cbAllowCustomizationFlg.checked = true;
                            }
                            else {
                                cbAllowCustomizationFlg.checked = false;
                            }
                        }
                    }

                    function rgWidgetContainers_OnRowSelected() {
                        contentItemType = "";
                        BindWidContainerItems();
                    }

                    function imgAddWidgetContainers_OnClientClick() {
                        document.getElementById("<%= hfWidCondID.ClientID%>").value = "";
                        $find("<%=rtbCode.ClientID %>").set_value("");
                        $find("<%=rtbDescription.ClientID %>").set_value("");
                        $find("<%=rtbIconFileName.ClientID %>").set_value("");
                        $find("<%=rntbDisplaysequence.ClientID %>").set_value("");
                        document.getElementById("<%= cbAllowCustomization.ClientID %>").checked = true;
                        ValidatorEnable(document.getElementById("<%= rfvCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvContainerDescription.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvContainerDisplaySequence.ClientID %>"), false);
                        $find("<%= rwWidgetContainers.ClientID%>").set_title("Add Container");
                        $find("<%= rwWidgetContainers.ClientID%>").set_height(document.getElementById("<%= tblRwWidgetContainers.ClientID%>").clientHeight + 350);
                        $find("<%= rwWidgetContainers.ClientID%>").show();
                        $("#rwWidgetContainers_C_rbContainerSave_input").css("padding-right", "7px", "!important");
                        $("#rwWidgetContainers_C_rbContainerCancel_input").css("padding-right", "9px", "!important");
                        return false;
                    }

                    function lnkWidgetContainerClearFilter_OnClientClick() {
                        clearFilterWidgetContainers();
                        return false;
                    }

                    function clearFilterWidgetContainers() {
                        var rgWidgetContainers = $find("<%= rgWidgetContainers.ClientID %>");
                        var filterRow = $telerik.$(rgWidgetContainers.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "wid_con_code").value = "";
                        $telerik.findElement(filterRow[0], "description").value = "";
                        $telerik.findElement(filterRow[0], "icon_file_name").value = "";
                        $telerik.findElement(filterRow[0], "display_seq").value = "";
                        var flagcol = $telerik.findControl(filterRow[0], "rcbAllowCustomizationFlg");
                        if (flagcol.get_value() != "All")
                            flagcol.findItemByText("All").select();
                        rgWidgetContainers.get_masterTableView().get_filterExpressions().clear();
                        BindWidgetContainers();
                    }

                    function lnkWidgetContainerShowHideFilter_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgWidgetContainers.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgWidgetContainers.ClientID%>").get_element(), "lnkWidgetContainerClearFilter").style.display = "";
                        }
                        else {
                            $find("<%=rgWidgetContainers.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%=rgWidgetContainers.ClientID%>").get_element(), "lnkWidgetContainerClearFilter").style.display = "none";
                            clearFilterWidgetContainers();
                        }
                        return false;
                    }

                    function imgWidgetContainerRefresh_OnClientClick() {
                        BindWidgetContainers();
                        return false;
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rwWidgetContainers_OnClientClose() {
                        $find("<%=rtbCode.ClientID %>").set_value("");
                        $find("<%=rtbDescription.ClientID %>").set_value("");
                        $find("<%=rtbIconFileName.ClientID %>").set_value("");
                        $find("<%=rntbDisplaysequence.ClientID %>").set_value("");
                        document.getElementById("<%= cbAllowCustomization.ClientID %>").checked = true;
                        ValidatorEnable(document.getElementById("<%= rfvCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvContainerDescription.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvContainerDisplaySequence.ClientID %>"), false);
                    }

                    function rbContainerSave_OnClientClicking(sender, args) {
                        ValidatorEnable(document.getElementById("<%= rfvCode.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvContainerDescription.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvContainerDisplaySequence.ClientID %>"), true);
                        if (!Page_ClientValidate("vgWidgetContainers")) {
                            args.set_cancel(true);
                            return false;
                        }
                        var rtbCode = $find("<%= rtbCode.ClientID%>").get_value().trim();
                        var rtbDescription = $find("<%= rtbDescription.ClientID%>").get_value().trim();
                        var icon_file_name = $find("<%= rtbIconFileName.ClientID%>").get_value().trim();
                        var rntbDisplaysequence = $find("<%= rntbDisplaysequence.ClientID %>").get_value();
                        var cbAllowCustomization = (document.getElementById("<%=cbAllowCustomization.ClientID %>").checked == true) ? "Y" : "N";
                        var wid_con_id = document.getElementById("<%=hfWidCondID.ClientID %>").value;
                        $find("<%= ralpWidgetContainers.ClientID %>").show("<%= tblWidgetContainers.ClientID %>");
                        if (wid_con_id == "") {
                            mode = "INSERT";
                        }
                        else {
                            mode = "UPDATE";
                        }
                        PageMethods.ManageWidgetContainer(mode, rtbCode, rtbDescription, icon_file_name, rntbDisplaysequence, cbAllowCustomization, wid_con_id, ManageWidgetContainerSuccess, GetWidgetContainersFailure);
                    }

                    function ManageWidgetContainerSuccess(result) {
                        $find("<%= ralpWidgetContainers.ClientID %>").hide("<%=tblWidgetContainers.ClientID %>");
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfWidCondID.ClientID%>").value = result.split("|")[1];
                            $find("<%= rwWidgetContainers.ClientID%>").close();
                            BindWidgetContainers();
                        }
                        else {
                            alert(result);
                        }
                        return false;
                    }

                    function rbContainerCancel_OnClientClicking() {
                        $find("<%= rwWidgetContainers.ClientID %>").close();
                    }

                    function rgWidgetContainerItems_OnCommand(sender, args) {
                        args.set_cancel(true);
                        var editedIndex = args.get_commandArgument();
                        if (args.get_commandName() == "Sort" || (args.get_commandName() == "Filter" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page")) {
                            BindWidContainerItems();
                            args.set_cancel(true);
                        }
                        if (args.get_commandName() == "Edit") {
                            $("#rwWidgetContainerItems_C_tdlblcontaineritem").css('display', 'inline');
                            $("#rwWidgetContainerItems_C_tdlbltype").css('display', 'inline');
                            reqFlag = "Y";
                            document.getElementById("<%= tdrcbType.ClientID %>").style.display = "none";
                            document.getElementById("<%= tdContainerItem.ClientID %>").style.display = "none";
                            document.getElementById("<%= lbltdType.ClientID %>").style.display = "";
                            document.getElementById("<%= lblrwContaineritems.ClientID %>").style.display = "";
                            sender.clearSelectedItems();
                            widget_cont_id = $find("<%=rgWidgetContainers.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wid_con_id");
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[editedIndex].get_element());
                            document.getElementById("<%=hfWidConItemID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("wid_con_item_id");
                            document.getElementById("<%=hfWidItemId.ClientID %>").value = sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("wid_item_id");
                            var rgWidgetContainerItems = $find("<%= rgWidgetContainerItems.ClientID%>").get_masterTableView().get_dataItems()[editedIndex];
                            var type = rgWidgetContainerItems.getDataKeyValue("type");
                            if ($find("<%= rcbType.ClientID%>").findItemByText(type) != null) {
                                document.getElementById("<%= lbltdType.ClientID %>").innerHTML = type;
                            }
                            var Description = rgWidgetContainerItems.getDataKeyValue("Description");
                            document.getElementById("<%= lblrwContaineritems.ClientID %>").innerHTML = Description;
                            $find("<%= rntbConItemDisplaySequence.ClientID%>").set_value(sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("display_seq"));
                            $find("<%= rwWidgetContainerItems.ClientID%>").set_title("Edit Container Items - " + sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("Description"));
                            $find("<%= rwWidgetContainerItems.ClientID%>").set_height(document.getElementById("<%= tblWidgetContainerItems.ClientID%>").clientHeight + 235);
                            $find("<%= rwWidgetContainerItems.ClientID %>").show();
                            args.set_cancel(true);
                        }
                        else if (args.get_commandName() == "Delete") {
                            document.getElementById("<%=hfWidConItemID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("wid_con_item_id");
                            if (confirm("Are you sure want to delete the item - " + sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("Description") + "?")) {
                                PageMethods.ManageWidgetContainerItems("DELETE", "", "", "", document.getElementById("<%=hfWidConItemID.ClientID %>").value, ManageWidgetContainerItemsSuccess, GetWidgetContainersFailure);
                                args.set_cancel(true);
                            }
                        }
                        $("#rwWidgetContainerItems_C_rbContainerItemSave_input").css("padding-right", "7px", "!important");
                        $("#rwWidgetContainerItems_C_rbContainerItemCancel_input").css("padding-right", "9px", "!important");
                    }

                    function BindWidContainerItems() {
                        $find("<%= ralpWidgetContainers.ClientID%>").show("<%= tblWidgetContainers.ClientID %>");
                        var rgWidgetContainerItems = $find("<%=rgWidgetContainerItems.ClientID%>").get_masterTableView();
                        var rgWidgetContainers = $find("<%=rgWidgetContainers.ClientID%>").get_masterTableView();
                        widget_cont_id = "";
                        if (rgWidgetContainers.get_dataItems().length > 0) {
                            widget_cont_id = $find("<%=rgWidgetContainers.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wid_con_id");
                        }
                        PageMethods.GetWidContainerItems(widget_cont_id, rgWidgetContainerItems.get_currentPageIndex(), rgWidgetContainerItems.get_pageSize(), rgWidgetContainerItems.get_sortExpressions().toString(), rgWidgetContainerItems.get_filterExpressions().toList(), GetWidContainerItemsSuccess, GetWidgetContainersFailure);
                        return false;
                    }

                    function GetWidContainerItemsSuccess(result) {
                        var rgWidgetContainerItems = $find("<%=rgWidgetContainerItems.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgWidgetContainerItems.set_virtualItemCount(result[0].RowCount);
                                rgWidgetContainerItems.set_dataSource(result);
                                rgWidgetContainerItems.clearSelectedItems();
                                rgWidgetContainerItems.dataBind();
                                rgWidgetContainers_OnGridCreated($find("<%= rgWidgetContainerItems.ClientID%>"), '');
                                rgWidgetContainerItems.get_dataItems()[0].set_selected(true);
                                contentItemType = rgWidgetContainerItems.get_dataItems()[0].getDataKeyValue("type");
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyWidContainerItems();
                        }
                        $find("<%= ralpWidgetContainers.ClientID %>").hide("<%= tblWidgetContainers.ClientID %>");
                        return false;
                    }

                    function BindEmptyWidContainerItems() {
                        var rgWidgetContainerItems = $find("<%= rgWidgetContainerItems.ClientID %>").get_masterTableView();
                        rgWidgetContainerItems.set_virtualItemCount(0);
                        rgWidgetContainerItems.set_dataSource(new Array());
                        rgWidgetContainerItems.dataBind();
                        $find("<%= rgWidgetContainerItems.ClientID %>").GridDataDiv.style.height = "25px";
                        return false;
                    }

                    function rgWidgetContainerItems_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfWidConItemID.ClientID%>").value == args.get_dataItem()["wid_con_item_id"]) {
                            if (mode == "UPDATE") {
                                sender.get_masterTableView().selectItem(args.get_item().get_element());
                            }
                            document.getElementById("<%= hfWidConItemID.ClientID %>").value = "";
                        }
                    }

                    function imgAddWidgetContainerItems_OnClientClick() {
                        if ($find("<%= rgWidgetContainers.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select container");
                        }
                        else {
                            document.getElementById("<%=hfWidConItemID.ClientID%>").value = "";
                            document.getElementById("<%= lbltdType.ClientID %>").style.display = "none";
                            document.getElementById("<%= lblrwContaineritems.ClientID %>").style.display = "none";
                            ValidatorEnable(document.getElementById("<%= rfvType.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvContainerItem.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvConItemDispseq.ClientID %>"), false);
                            $find("<%= rwWidgetContainerItems.ClientID%>").set_title("Add Container Items");
                            $find("<%= rwWidgetContainerItems.ClientID%>").set_height(document.getElementById("<%= tblWidgetContainerItems.ClientID%>").clientHeight + 240);
                            $find("<%= rwWidgetContainerItems.ClientID%>").show();
                            widget_cont_id = $find("<%=rgWidgetContainers.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wid_con_id");
                            reqFlag = "N";
                            $("#rwWidgetContainerItems_C_rbContainerItemSave_input").css("padding-right", "7px", "!important");
                            $("#rwWidgetContainerItems_C_rbContainerItemCancel_input").css("padding-right", "9px", "!important");
                            if ($('#rwWidgetContainerItems_C_lblrwContaineritems').css("display") == 'none') {
                                $("#rwWidgetContainerItems_C_tdlblcontaineritem").css('display', 'none');
                                $("#rwWidgetContainerItems_C_tdlbltype").css('display', 'none');
                                return false;
                            }

                        }
                        return false;
                    }

                    function lnkWidgetContainerItemsClearFilter_OnClientClick() {
                        ClearFilterWidContainerItems();
                        return false;
                    }

                    function ClearFilterWidContainerItems() {
                        var rgWidgetContainerItems = $find("<%= rgWidgetContainerItems.ClientID %>");
                        var filterRow = $telerik.$(rgWidgetContainerItems.get_element()).find(".rgFilterRow");
                        var wid_item_code = $telerik.findElement(filterRow[0], "wid_item_code");
                        var Description = $telerik.findElement(filterRow[0], "Description");
                        var typeValue = $telerik.findElement(filterRow[0], "type");
                        var menu_action = $telerik.findElement(filterRow[0], "menu_action");
                        var display_seq = $telerik.findElement(filterRow[0], "display_seq");
                        rgWidgetContainerItems.get_masterTableView().get_filterExpressions().clear();
                        if (wid_item_code.value != "" || Description.value != "" || typeValue.value != "" || menu_action.value != "" || display_seq.value != "") {
                            BindWidContainerItems();
                        }
                        wid_item_code.value = "";
                        Description.value = "";
                        typeValue.value = "";
                        menu_action.value = "";
                        display_seq.value = "";
                        return false;
                    }

                    function lnkWidgetContainerItemsHideFilter_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            if ($find("<%= rgWidgetContainers.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                                alert("Please select container");
                            }
                            else {
                                $find("<%= rgWidgetContainerItems.ClientID%>").get_masterTableView().showFilterItem();
                                sender.innerHTML = "Hide Filter";
                                $telerik.findElement($find("<%= rgWidgetContainerItems.ClientID%>").get_element(), "lnkWidgetContainerItemsClearFilter").style.display = "";
                            }
                        }
                        else {
                            $find("<%= rgWidgetContainerItems.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgWidgetContainerItems.ClientID%>").get_element(), "lnkWidgetContainerItemsClearFilter").style.display = "none";
                            ClearFilterWidContainerItems();
                        }
                        return false;
                    }

                    function imgWidgetContainerItemsRefresh_OnClientClick() {
                        if ($find("<%= rgWidgetContainers.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select container");
                        }
                        else {
                            BindWidContainerItems();
                        }
                        return false;
                    }

                    function rwWidgetContainerItems_OnClientClose() {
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
                        $find("<%= rcbContainerItem.ClientID %>").clearItems();
                        $find("<%= rcbContainerItem.ClientID %>").clearSelection();
                        $find("<%= rntbConItemDisplaySequence.ClientID %>").set_value("");
                        return false;
                    }

                    function rcbContainerItem_OnClientDropDownOpening(sender, args) {
                        var itemType = document.getElementById("<%= hfType.ClientID%>").value;
                        if (itemType == "") {
                            alert("Please select type");
                            args.set_cancel(true);
                        }
                        return false;
                    }

                    function rcbContainerItem_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                        var itemType = document.getElementById("<%= hfType.ClientID%>").value;
                        if (itemType != "") {
                            sender.trackChanges();
                            args.get_context()["type"] = itemType;
                            args.get_context()["widget_cont_id"] = widget_cont_id;
                        }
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
                        var wid_item_id;
                        var rntbConItemDisplaySequence = $find("<%= rntbConItemDisplaySequence.ClientID%>").get_value();
                        $find("<%= ralpWidgetContainers.ClientID %>").show("<%= tblWidgetContainers.ClientID %>");
                        if (document.getElementById("<%=hfWidConItemID.ClientID %>").value == "") {
                            mode = "INSERT";
                            wid_item_id = $find("<%= rcbContainerItem.ClientID%>").get_value();
                        }
                        else {
                            mode = "UPDATE";
                            wid_item_id = document.getElementById("<%=hfWidItemId.ClientID %>").value;
                        }
                        PageMethods.ManageWidgetContainerItems(mode, wid_item_id, rntbConItemDisplaySequence, widget_cont_id, document.getElementById("<%=hfWidConItemID.ClientID %>").value, ManageWidgetContainerItemsSuccess, GetWidgetContainersFailure);
                        return false;
                    }

                    function ManageWidgetContainerItemsSuccess(result) {
                        $find("<%= ralpWidgetContainers.ClientID %>").hide("<%=tblWidgetContainers.ClientID %>");
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfWidConItemID.ClientID%>").value = result.split("|")[1];
                            document.getElementById("<%=hfWidItemId.ClientID %>").value = "";
                            $find("<%= rwWidgetContainerItems.ClientID%>").close();
                            BindWidContainerItems();
                            return false;
                        }
                        else {
                            alert(result);
                        }
                    }

                    function rbContainerItemCancel_OnClientClicking() {
                        $find("<%= rwWidgetContainerItems.ClientID %>").close();
                    }

                    function CheckBox_OnKeyDown(sender, args) {
                        return !((args.keyCode == 10) || (args.keyCode == 13) || (args.keyCode == 8));
                    }
                </script>
            </telerik:RadScriptBlock>

            <table id="tblWidgetContainers" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgWidgetContainers" runat="server" AutoGenerateColumns="false"
                            Width="100%" AllowFilteringByColumn="true" AllowSorting="true" PageSize="50" AllowPaging="true">
                            <PagerStyle AlwaysVisible="true" />
                            <ClientSettings>
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <ClientEvents OnGridCreated="rgWidgetContainers_OnGridCreated" OnCommand="rgWidgetContainers_OnCommand"
                                    OnRowDataBound="rgWidgetContainers_OnRowDataBound" OnRowSelected="rgWidgetContainers_OnRowSelected" />
                            </ClientSettings>
                            <MasterTableView CommandItemDisplay="Top" AllowFilteringByColumn="true" AutoGenerateColumns="false" AllowMultiColumnSorting="true" TableLayout="Fixed"
                                ClientDataKeyNames="wid_con_id,wid_con_code,description,icon,icon_file_name,display_seq,allow_customization_flag" DataKeyNames="wid_con_id">
                                <CommandItemTemplate>
                                    <table width="100%" runat="server">
                                        <tr>
                                            <td style="width: 1px;">
                                                <asp:ImageButton ID="imgAddWidgetContainers" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Container" OnClientClick="return imgAddWidgetContainers_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap; vertical-align: top">
                                                <asp:LinkButton ID="lnkAddWidgetContainers" runat="server"
                                                    Text="Add Container" ToolTip="Add Container" SkinID="NoBold"
                                                    OnClientClick="return imgAddWidgetContainers_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 10px; vertical-align: top">
                                                <asp:LinkButton ID="lnkWidgetContainerClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkWidgetContainerClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 58px; vertical-align: top">
                                                <asp:LinkButton ID="lnkWidgetContainerShowHideFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkWidgetContainerShowHideFilter_OnClientClick(this);">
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
                                        No Records to display
                                    </div>
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton">
                                        <HeaderStyle HorizontalAlign="Center" Width="5%" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Center" Width="5%" VerticalAlign="Top" Wrap="true" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridBoundColumn HeaderText="Code" DataField="wid_con_code" UniqueName="wid_con_code" SortExpression="wid_con_code"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right" FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="8%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="8%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Description" DataField="description" UniqueName="description" SortExpression="description"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="15%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="15%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Icon File Name" DataField="icon_file_name" UniqueName="icon_file_name" SortExpression="icon_file_name"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="15%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="15%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Display Sequence" DataField="display_seq" UniqueName="display_seq" SortExpression="display_seq"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="5%" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="5%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn HeaderText="Allow Customization?" FilterControlWidth="80px" DataField="allow_customization_flag" UniqueName="allow_customization_flag"
                                        SortExpression="allow_customization_flag" CurrentFilterFunction="StartsWith" AllowFiltering="true" AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="8%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbAllowCustomizationFlg" runat="server" Width="8%" Enabled="false" />
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbAllowCustomizationFlg" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("allow_customization_flag").CurrentFilterValue %>'
                                                Width="80%" OnClientSelectedIndexChanged="rcbAllowCustomizationFlg_OnClientSelectedIndexChanged"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbAllowCustomizationFlg" runat="server">
                                                <script type="text/javascript">
                                                    function rcbAllowCustomizationFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("allow_customization_flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("allow_customization_flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                    </telerik:GridTemplateColumn>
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
                    <td>
                        <telerik:RadGrid ID="rgWidgetContainerItems" runat="server" AutoGenerateColumns="false" HeaderStyle-Font-Bold="true" Width="100%"
                            AllowSorting="true" AllowPaging="true" PageSize="50" AllowFilteringByColumn="true">
                            <PagerStyle AlwaysVisible="true" />
                            <ClientSettings>
                                <ClientEvents OnGridCreated="rgWidgetContainers_OnGridCreated" OnCommand="rgWidgetContainerItems_OnCommand"
                                    OnRowDataBound="rgWidgetContainerItems_OnRowDataBound" />
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            </ClientSettings>
                            <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" AllowMultiColumnSorting="true" AllowFilteringByColumn="true"
                                ClientDataKeyNames="wid_con_id,wid_con_item_id,wid_item_id,wid_item_code,Description,type,menu_action,display_seq,cont_item_cnt" DataKeyNames="wid_con_id">
                                <CommandItemTemplate>
                                    <table width="100%" runat="server">
                                        <tr>
                                            <td style="width: 1px">
                                                <asp:ImageButton ID="imgAddWidgetContainerItems" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Container Items" OnClientClick="return imgAddWidgetContainerItems_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap; vertical-align: top">
                                                <asp:LinkButton ID="lnkAddWidgetContainerItems" runat="server"
                                                    Text="Add Container Items" ToolTip="Add Container Items" SkinID="NoBold"
                                                    OnClientClick="return imgAddWidgetContainerItems_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 10px; vertical-align: top">
                                                <asp:LinkButton ID="lnkWidgetContainerItemsClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkWidgetContainerItemsClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 58px; vertical-align: top">
                                                <asp:LinkButton ID="lnkWidgetContainerItemsHideFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkWidgetContainerItemsHideFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 20px;">
                                                <asp:ImageButton ID="imgWidgetContainerItemsRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" OnClientClick="return imgWidgetContainerItemsRefresh_OnClientClick(this);"
                                                    Width="18px" Height="18px" ToolTip="Refresh" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <NoRecordsTemplate>
                                    <div align="center">
                                        No Records to display
                                    </div>
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton">
                                        <HeaderStyle VerticalAlign="Top" Width="5%" Wrap="False" HorizontalAlign="Center" />
                                        <ItemStyle VerticalAlign="Top" Wrap="False" Width="5%" HorizontalAlign="Center"></ItemStyle>
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridBoundColumn HeaderText="Code" DataField="wid_item_code" UniqueName="wid_item_code" SortExpression="wid_item_code" FilterControlWidth="80%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="8%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="8%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Description" DataField="Description" UniqueName="Description" SortExpression="Description"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right" FilterControlWidth="80%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="8%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="8%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Type" DataField="type" UniqueName="type" SortExpression="type" FilterControlWidth="80%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="8%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="8%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Menu Action" DataField="menu_action" UniqueName="menu_action" SortExpression="menu_action"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right" FilterControlWidth="80%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="11%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="11%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Display Sequence" DataField="display_seq" UniqueName="display_seq" SortExpression="display_seq"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right" FilterControlWidth="80%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="5%" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="5%" />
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
            <telerik:RadWindow ID="rwWidgetContainers" runat="server" Behaviors="Move,close" Modal="true" VisibleStatusbar="false"
                KeepInScreenBounds="true" Width="435px" OnClientClose="rwWidgetContainers_OnClientClose" Height="900px">
                <ContentTemplate>
                    <table id="tblRwWidgetContainers" runat="server" style="margin-top: 10px; margin-left: 20px">
                        <tr>
                            <td valign="top" style="width: 80px;">
                                <asp:Label ID="lblCode" runat="server" Text="Code : ">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 245px; padding-left: 3.5px">
                                <telerik:RadTextBox ID="rtbCode" runat="server" Width="230px" MaxLength="20" TabIndex="1" Style="text-transform: uppercase;"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblCodeMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td></td>
                            <td style="padding-left: 4px">
                                <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode" Display="Dynamic"
                                    ErrorMessage="Please enter the code" ForeColor="Red" ValidationGroup="vgWidgetContainers"></asp:RequiredFieldValidator>

                            </td>
                        </tr>
                        <tr>
                            <td valign="top" style="width: 80px; padding-top: 5px"> 
                                <asp:Label ID="lblDescription" runat="server" Text="Description : ">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 190px; padding-left: 3.5px; padding-top: 5px">
                                <telerik:RadTextBox ID="rtbDescription" runat="server" Width="230px" MaxLength="25" TabIndex="2" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblDescriptionMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td></td>
                            <td style="padding-left: 4px">
                                <asp:RequiredFieldValidator ID="rfvContainerDescription" runat="server" ControlToValidate="rtbDescription" Display="Dynamic"
                                    ErrorMessage="Please enter the description" ForeColor="Red" ValidationGroup="vgWidgetContainers"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" style="width: 80px;">
                                <asp:Label ID="lblIconFileName" runat="server" Text="IconFileName : " Style="width: 80px">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 190px; padding-left: 3.5px; padding-top: 5px">
                                <telerik:RadTextBox ID="rtbIconFileName" runat="server" Width="230px" MaxLength="60" TabIndex="3" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 80px;">
                                <span style="width: 100%"></span>
                            </td>
                            <td colspan="2" style="position: relative; bottom: 10px; padding-top: 13px; padding-left: 4px">
                                <asp:Label ID="lblContainerImagesInfo" CssClass="lblContainerImagesInfo" runat="server" ForeColor="Blue"
                                    Text="Please add the image into the Blueocean\Picture\ContainerImages">
                                </asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" style="width: 120px">
                                <asp:Label ID="lblDisplaySequence" runat="server" Text="Display Sequence : " Style="width: 50px">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 120px; padding-left: 3.5px">
                                <telerik:RadNumericTextBox ID="rntbDisplaysequence" runat="server" MaxLength="5" NumberFormat-DecimalDigits="0" Width="230px" TabIndex="4" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"></telerik:RadNumericTextBox>
                                <asp:Label ID="lblDisplaySequenceMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td></td>
                            <td valign="top" style="width: 120px; padding-left: 4px">
                                <asp:RequiredFieldValidator ID="rfvContainerDisplaySequence" runat="server" ControlToValidate="rntbDisplaysequence" Display="Dynamic"
                                    ErrorMessage="Please enter the display sequence" ForeColor="Red" ValidationGroup="vgWidgetContainers"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 130px">
                                <asp:Label ID="lblAllowCustomization" runat="server" Text="Allow Customization? : " Style="width: 80px"> 
                                </asp:Label>
                            </td>
                            <td>
                                <asp:CheckBox ID="cbAllowCustomization" runat="server" Width="8%" TabIndex="5" onkeydown="return CheckBox_OnKeyDown(this, event);" />
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2" align="center" valign="top" style="padding-top: 15px;">
                                <telerik:RadButton ID="rbContainerSave" runat="server" Text="Save" TabIndex="6"
                                    text-align="center" AutoPostBack="false" ToolTip="Save" Width="70px"
                                    OnClientClicking="rbContainerSave_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbContainerCancel" runat="server" Text="Cancel" AutoPostBack="false" TabIndex="7"
                                     Width="70px" text-align="center" ToolTip="Cancel" OnClientClicking="rbContainerCancel_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwWidgetContainerItems" runat="server" Behaviors="Move,close" Modal="true" VisibleStatusbar="false"
                KeepInScreenBounds="true" Width="345px" Height="260px" OnClientClose="rwWidgetContainerItems_OnClientClose">
                <ContentTemplate>
                    <table id="tblWidgetContainerItems" runat="server" style="padding-top: 14px; margin-left: 14px">
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblType" runat="server" Text="Type : ">
                                </asp:Label>
                            </td>
                            <td id="tdlbltype">
                                <asp:Label ID="lbltdType" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                            <td id="tdrcbType" runat="server">
                                <telerik:RadComboBox ID="rcbType" runat="server" TabIndex="2" MarkFirstMatch="true" AppendDataBoundItems="true"
                                    OnClientKeyPressing="OnClientKeyPressing" ClientEvents-OnKeyPress="RestrictEnterKey" EmptyMessage=" "
                                    OnClientSelectedIndexChanging="rcbType_OnClientSelectedIndexChanging"
                                    OnClientDropDownClosing="rcbtype_OnClientDropDownClosing">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="LINK" Value="LINK" />
                                        <telerik:RadComboBoxItem Text="CHART" Value="CHART" />
                                        <telerik:RadComboBoxItem Text="CONDITIONAL_LINK" Value="CONDITIONAL_LINK" />
                                        <telerik:RadComboBoxItem Text="TABLE_CHART" Value="TABLE_CHART" />
                                        <telerik:RadComboBoxItem Text="SHORTCUT" Value="SHORTCUT" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblTypeMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td></td>
                            <td>

                                <asp:RequiredFieldValidator ID="rfvType" runat="server" ControlToValidate="rcbType" Display="Dynamic"
                                    ErrorMessage="Please select type" ForeColor="Red" ValidationGroup="vgContainerItems"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 120px;">
                                <asp:Label ID="lblContainerItem" runat="server" Text="Container Item : ">
                                </asp:Label>
                            </td>
                            <td id="tdlblcontaineritem">
                                <asp:Label ID="lblrwContaineritems" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                            <td id="tdContainerItem" runat="server">
                                <telerik:RadComboBox ID="rcbContainerItem" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true" TabIndex="3"
                                    AppendDataBoundItems="true" EnableLoadOnDemand="true" AutoPostBack="false" DropDownWidth="550px" DataTextField="description"
                                    OnClientItemsRequesting="rcbContainerItem_OnClientItemsRequesting" OnClientDropDownOpening="rcbContainerItem_OnClientDropDownOpening"
                                    DataValueField="wid_item_id" OnClientKeyPressing="OnClientKeyPressing" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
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
                                    <WebServiceSettings Path="WidgetContainers.aspx" Method="GetMenuName">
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
                            <td valign="top" style="width: 120px">
                                <asp:Label ID="lblConItemDispseq" runat="server" Text="Display Sequence : ">
                                </asp:Label>
                            </td>
                            <td>
                                <telerik:RadNumericTextBox ID="rntbConItemDisplaySequence" runat="server" MaxLength="5" NumberFormat-DecimalDigits="0" onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey">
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
                                    <telerik:RadButton ID="rbContainerItemSave" runat="server" Text="Save" TabIndex="6"
                                        text-align="center" AutoPostBack="false" ToolTip="Save" Width="70px" OnClientClicking="rbContainerItemSave_OnClientClicking">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbContainerItemCancel" runat="server" Text="Cancel" AutoPostBack="false" TabIndex="7"
                                        Width="70px" text-align="center" ToolTip="Cancel" OnClientClicking="rbContainerItemCancel_OnClientClicking" Style="padding-right: 7px">
                                    </telerik:RadButton>
                                </div>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <asp:HiddenField ID="hfType" runat="server" />
            <asp:HiddenField ID="hfWidItemId" runat="server" />
            <asp:HiddenField ID="hfWidConItemID" runat="server" />
            <asp:HiddenField ID="hfWidCondID" runat="server" />
        </div>
    </form>
</body>
</html>
