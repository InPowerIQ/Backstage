<%@ Page Language="VB" AutoEventWireup="false" CodeFile="WidgetItems.aspx.vb" Inherits="Admin_WidgetItems" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .rbDecorated {
            padding-left: 0px !important;
        }

        .lblContainerImagesInfo {
            color: Red;
            font-family: segoe ui;
            font-size: 12px;
            font-weight: normal !important;
            vertical-align: top !important;
        }

        #rgWidgetItem_FrozenScroll {
            height: 17px;
            width: 2000px !important;
        }
    </style>
</head>
<body>
    <form id="formWidgetItems" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmWidgetItem" runat="server" EnablePageMethods="True">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpWidgetItem" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbWidgetItem" runat="server">
                <script language="javascript" type="text/javascript">
                    var mode = "";
                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        if ($find("<%= rgWidgetItem.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgWidgetItem.ClientID %>").get_element(), "lnkWidgetItemShwFiltr").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgWidgetItem.ClientID %>").get_element(), "lnkWidgetItemShwFiltr").click();
                            }
                        }
                        if ($find("<%= rgWidgetRole.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgWidgetRole.ClientID %>").get_element(), "lnkWidgetRoleShwFiltr").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgWidgetRole.ClientID %>").get_element(), "lnkWidgetRoleShwFiltr").click();
                            }
                        }
                        if ($find("<%= rgWidgetService.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgWidgetService.ClientID %>").get_element(), "lnkWidgetServiceShwFiltr").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgWidgetService.ClientID %>").get_element(), "lnkWidgetServiceShwFiltr").click();
                            }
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
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                            args.set_cancel(true);
                        }
                    }

                    function CheckBox_OnKeyDown(sender, args) {
                        return !((args.keyCode == 10) || (args.keyCode == 13) || (args.keyCode == 8));
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function GridCreated(sender, args) {
                        var browserWinHeight;
                        if (typeof (window.innerWidth) == 'number') {
                            browserWinHeight = window.innerHeight;
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;
                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;
                        }
                        if (sender.get_id() == "rgWidgetItem") {
                            if ($find("<%= rgWidgetItem.ClientID %>") != null) {
                                var rgWidgetItem = $find("<%= rgWidgetItem.ClientID %>");
                                var scrollArea = rgWidgetItem.GridDataDiv;
                                var provdecidedHt = browserWinHeight - 450;
                                if (scrollArea != null) {
                                    var dataHeight = rgWidgetItem.get_masterTableView().get_element().clientHeight;
                                    if (provdecidedHt > dataHeight) {
                                        scrollArea.style.height = dataHeight + 17 + "px";
                                        rgWidgetItem.GridHeaderDiv.style.marginRight = "0px";
                                        rgWidgetItem.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        scrollArea.style.height = provdecidedHt + "px";
                                        rgWidgetItem.GridHeaderDiv.style.marginRight = "17px";
                                        rgWidgetItem.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                }
                            }
                        }
                        if (sender.get_id() == "rgWidgetRole") {
                            if ($find("<%= rgWidgetRole.ClientID %>") != null) {
                                var rgWidgetRole = $find("<%= rgWidgetRole.ClientID %>");
                                var scrollArea = rgWidgetRole.GridDataDiv;
                                var provdecidedHt = browserWinHeight - 530;
                                if (scrollArea != null) {
                                    var dataHeight = rgWidgetRole.get_masterTableView().get_element().clientHeight;
                                    if (provdecidedHt > dataHeight) {
                                        scrollArea.style.height = dataHeight + 17 + "px";
                                        rgWidgetRole.GridHeaderDiv.style.marginRight = "0px";
                                        rgWidgetRole.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        scrollArea.style.height = provdecidedHt + "px";
                                        rgWidgetRole.GridHeaderDiv.style.marginRight = "17px";
                                        rgWidgetRole.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                }
                            }
                        }
                        if (sender.get_id() == "rgWidgetService") {
                            if ($find("<%= rgWidgetService.ClientID %>") != null) {
                                var rgWidgetService = $find("<%= rgWidgetService.ClientID %>");
                                var scrollArea = rgWidgetService.GridDataDiv;
                                var provdecidedHt = browserWinHeight - 530;
                                if (scrollArea != null) {
                                    var dataHeight = rgWidgetService.get_masterTableView().get_element().clientHeight;
                                    if (provdecidedHt > dataHeight) {
                                        scrollArea.style.height = dataHeight + 17 + "px";
                                        rgWidgetService.GridHeaderDiv.style.marginRight = "0px";
                                        rgWidgetService.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        scrollArea.style.height = provdecidedHt + "px";
                                        rgWidgetService.GridHeaderDiv.style.marginRight = "17px";
                                        rgWidgetService.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                }
                            }
                        }
                    }

                    ///// Widget Items /////

                    function BindEmptyWidgetItem() {
                        var rgWidgetItem = $find("<%= rgWidgetItem.ClientID%>").get_masterTableView();
                        rgWidgetItem.clearSelectedItems();
                        rgWidgetItem.set_virtualItemCount(0);
                        rgWidgetItem.set_dataSource(new Array());
                        rgWidgetItem.dataBind();
                        $find("<%= rgWidgetItem.ClientID%>").GridDataDiv.style.height = "25px";
                        return false;
                    }

                    function BindWidgetItem() {
                        $find("<%= ralpWidgetItem.ClientID%>").show("<%= tblMenuItems.ClientID%>");
                        var rgWidgetItem = $find("<%= rgWidgetItem.ClientID %>").get_masterTableView();
                        PageMethods.GetWidgetItems(rgWidgetItem.get_currentPageIndex().toString(), rgWidgetItem.get_pageSize().toString(), rgWidgetItem.get_sortExpressions().toString(), rgWidgetItem.get_filterExpressions().toList(), GetWidgetItemsSuccess, GetWidgetFailure);
                        return false;
                    }

                    function GetWidgetItemsSuccess(result) {
                        var rgWidgetItem = $find("<%= rgWidgetItem.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgWidgetItem.set_virtualItemCount(result[0].RowCount);
                                rgWidgetItem.set_dataSource(result);
                                rgWidgetItem.clearSelectedItems();
                                rgWidgetItem.dataBind();
                                rgWidgetItem.get_dataItems()[0].set_selected(true);
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyWidgetItem();
                            BindEmptyWidgetRole();
                            BindEmptyWidgetService();
                        }
                        GridCreated($find("<%= rgWidgetItem.ClientID %>"), '');
                        $find("<%= ralpWidgetItem.ClientID%>").hide("<%= tblMenuItems.ClientID%>");
                        return false;
                    }

                    function GetWidgetFailure(result) {
                        $find("<%= ralpWidgetItem.ClientID%>").hide("<%= tblMenuItems.ClientID%>");
                        alert(result.get_message());
                        return false;
                    }

                    function rgWidgetItem_OnCommand(sender, args) {
                        var applicationName = "";
                        args.set_cancel(true);
                        var editedIndex = args.get_commandArgument();
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindWidgetItem();
                        }
                        else if (args.get_commandName() == "Edit") {
                            sender.clearSelectedItems();
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[editedIndex].get_element());
                            var rgWidgetItemValue = $find("<%= rgWidgetItem.ClientID%>").get_masterTableView().get_dataItems()[editedIndex];
                            document.getElementById("<%= hfWidItemId.ClientID %>").value = rgWidgetItemValue.getDataKeyValue("Wid_Item_Id");
                            document.getElementById("<%= hfActId.ClientID %>").value = rgWidgetItemValue.getDataKeyValue("act_id");
                            var type = rgWidgetItemValue.getDataKeyValue("Type");
                            if ($find("<%= rcbType.ClientID%>").findItemByValue(type) != null) {
                                $find("<%= rcbType.ClientID%>").findItemByValue(type).select();
                            }
                            var menuname = rgWidgetItemValue.getDataKeyValue("Wid_Item_Code");
                            var description = rgWidgetItemValue.getDataKeyValue("Description");
                            var code = rgWidgetItemValue.getDataKeyValue("Menu_Action");
                            applicationName = rgWidgetItemValue.getDataKeyValue("ApplicationName");
                            var controllerName = rgWidgetItemValue.getDataKeyValue("ControllerName");
                            var methodName = rgWidgetItemValue.getDataKeyValue("MethodName");
                            var defaultflag = rgWidgetItemValue.getDataKeyValue("Default_Flag");
                            if (defaultflag == "Y") {
                                document.getElementById("<%= cbDefault.ClientID %>").checked = true;
                            }
                            else {
                                document.getElementById("<%= cbDefault.ClientID %>").checked = false;
                            }
                            var allowcustomizationflag = rgWidgetItemValue.getDataKeyValue("Allow_Customization_Flag");
                            if (allowcustomizationflag == "Y") {
                                document.getElementById("<%= cbAllowCustomization.ClientID %>").checked = true;
                            }
                            else {
                                document.getElementById("<%= cbAllowCustomization.ClientID %>").checked = false;
                            }
                            var BOCoreflag = rgWidgetItemValue.getDataKeyValue("Bo_Core_Flag");
                            if (BOCoreflag == "Y") {
                                document.getElementById("<%= cbBOCore.ClientID %>").checked = true;
                            }
                            else {
                                document.getElementById("<%= cbBOCore.ClientID %>").checked = false;
                            }
                            var ShowTermedEmp = rgWidgetItemValue.getDataKeyValue("Show_Term_Emp");
                            if (ShowTermedEmp == "Y") {
                                document.getElementById("<%= cbShowTermEmp.ClientID %>").checked = true;
                            }
                            else {
                                document.getElementById("<%= cbShowTermEmp.ClientID %>").checked = false;
                            }

                            var ShowInDashboard = rgWidgetItemValue.getDataKeyValue("Show_In_Dashboard");
                            if (ShowInDashboard == "Y") {
                                document.getElementById("<%= cbshowDashboard.ClientID %>").checked = true;
                            }
                            else {
                                document.getElementById("<%= cbshowDashboard.ClientID %>").checked = false;
                            }

                            if (!Page_ClientValidate("vgWidgetItem")) {
                                args.set_cancel(true);
                            }
                            var rcpLegendColor = rgWidgetItemValue.get_dataItem()["Legend_Color"];
                            $find("<%= rcpLegendColor.ClientID%>").set_selectedColor(rcpLegendColor);
                            var allowcustomization = rgWidgetItemValue.getDataKeyValue("Allow_Customization_Flag");
                            if (allowcustomization == "Y")
                                document.getElementById("<%= cbAllowCustomization.ClientID %>").checked = true;
                            else
                                document.getElementById("<%= cbAllowCustomization.ClientID %>").checked = false;
                            var Icon_File_Name = rgWidgetItemValue.getDataKeyValue("Icon_File_Name");
                            $find("<%= rtbCode.ClientID %>").set_value(menuname);
                            $find("<%= rtbDescription.ClientID %>").set_value(description);
                            $find("<%= rtbMenuAction.ClientID %>").set_value(code);
                            if (applicationName != null) {
                                $find("<%= rcbMVCUsages.ClientID %>").set_text(applicationName);
                                $find("<%= rtbControllerName.ClientID %>").set_value(controllerName);
                                $find("<%= rtbMethodName.ClientID %>").set_value(methodName);
                            }
                            $find("<%= rtbItemIcon.ClientID%>").set_value(Icon_File_Name);
                            $find("<%= rwAddWidgetItem.ClientID%>").set_title("Edit Item - " + description);
                            $find("<%= rwAddWidgetItem.ClientID%>").set_height(document.getElementById("<%= tblAddWidgetItem.ClientID%>").clientHeight + 530);
                            $find("<%= rwAddWidgetItem.ClientID%>").show();
                        }

                        else if (args.get_commandName() == "Delete") {
                            var wid_item_id = $find("<%= rgWidgetItem.ClientID %>").get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("Wid_Item_Id");
                            if (confirm("Are you sure want to delete the description - " + sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("Description") + "?")) {
                                PageMethods.WidgetItemSave("DELETE","", "", "", "", "", "", "", "", "", "", "", "","", wid_item_id, WidgetItemSaveSuccess, GetWidgetFailure);
                                return false;
                            }
                        }
                        return false;
                    }

                    function rgWidgetItem_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfWidItemId.ClientID%>").value == args.get_dataItem()["Wid_Item_Id"]) {
                            if (mode == "UPDATE") {
                                sender.get_masterTableView().selectItem(args.get_item().get_element());
                            }
                            document.getElementById("<%= hfWidItemId.ClientID%>").value = "";
                        }
                        var lblLegendColor = "";
                        var Default_Flag = args.get_dataItem()["Default_Flag"];
                        var chkDefaultFlag = args.get_item().findElement("chkDefaultFlag");
                        if (chkDefaultFlag != null) {
                            if (Default_Flag == "Y") {
                                chkDefaultFlag.checked = true;
                            }
                            else {
                                chkDefaultFlag.checked = false;
                            }
                        }
                        var Allow_Customization_Flag = args.get_dataItem()["Allow_Customization_Flag"];
                        var chkAllowCustomizationFlag = args.get_item().findElement("chkAllowCustomizationFlag");
                        if (chkAllowCustomizationFlag != null) {
                            if (Allow_Customization_Flag == "Y") {
                                chkAllowCustomizationFlag.checked = true;
                            }
                            else {
                                chkAllowCustomizationFlag.checked = false;
                            }
                        }
                        var Bo_Core_Flag = args.get_dataItem()["Bo_Core_Flag"];
                        var chkBOCoreFlag = args.get_item().findElement("chkBOCoreFlag");
                        if (chkBOCoreFlag != null) {
                            if (Bo_Core_Flag == "Y") {
                                chkBOCoreFlag.checked = true;
                            }
                            else {
                                chkBOCoreFlag.checked = false;
                            }
                        }

                        var ShowTermedEmp = args.get_dataItem()["Show_Term_Emp"];
                        var chkShowTermedEmp = args.get_item().findElement("chkShowTermedEmp");
                        if (chkShowTermedEmp != null) {
                            if (ShowTermedEmp == "Y") {
                                chkShowTermedEmp.checked = true;
                            }
                            else {
                                chkShowTermedEmp.checked = false;
                            }
                        }

                        var ShowInDashboard = args.get_dataItem()["Show_In_Dashboard"];
                        var chkShowInDashboard = args.get_item().findElement("chkShowInDashboard");
                        if (chkShowInDashboard != null) {
                            if (ShowInDashboard == "Y") {
                                chkShowInDashboard.checked = true;
                            }
                            else {
                                chkShowInDashboard.checked = false;
                            }
                        }
                        var rcbType = args.get_dataItem()["Type"];
                        var legend_color = args.get_dataItem()["Legend_Color"];
                        lblLegendColor = args.get_item().findElement("lblLegendColor");
                        if (lblLegendColor != null) {
                            if (rcbType == "CALENDAR") {
                                lblLegendColor.style.backgroundColor = legend_color;
                            }
                            else {
                                lblLegendColor.style.backgroundColor = "";
                            }
                        }
                    }

                    function rgWidgetItem_OnRowSelected() {
                        BindWidgetRole();
                        BindWidgetService();
                    }

                    function lnkWidgetItemShwFiltr_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgWidgetItem.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgWidgetItem.ClientID%>").get_element(), "lnkWidgetItemClrFiltr").style.display = "";
                        }
                        else {
                            $find("<%= rgWidgetItem.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgWidgetItem.ClientID%>").get_element(), "lnkWidgetItemClrFiltr").style.display = "none";
                            clearFilterWidgetItems();
                        }
                        return false;
                    }

                    function lnkWidgetItemClrFiltr_OnClientClick() {
                        clearFilterWidgetItems();
                        return false;
                    }

                    function clearFilterWidgetItems() {
                        var rgWidgetItem = $find("<%= rgWidgetItem.ClientID %>");
                        var filterRow = $telerik.$(rgWidgetItem.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "Description").value = "";
                        $telerik.findElement(filterRow[0], "Wid_Item_Code").value = "";
                        $telerik.findElement(filterRow[0], "Type").value = "";
                        $telerik.findElement(filterRow[0], "Menu_Action").value = "";
                        $telerik.findElement(filterRow[0], "ApplicationName").value = "";
                        $telerik.findElement(filterRow[0], "ControllerName").value = "";
                        $telerik.findElement(filterRow[0], "MethodName").value = "";
                        $telerik.findElement(filterRow[0], "Icon_File_Name").value = "";
                        var defaultflag = $telerik.findControl(filterRow[0], "rcbDefault_Flag");
                        if (defaultflag.get_value() != "All")
                            defaultflag.findItemByText("All").select();
                        var allowcustomization = $telerik.findControl(filterRow[0], "rcbAllow_Customization");
                        if (allowcustomization.get_value() != "All")
                            allowcustomization.findItemByText("All").select();
                        var BOCore = $telerik.findControl(filterRow[0], "rcbBOCore");
                        if (BOCore.get_value() != "All")
                            BOCore.findItemByText("All").select();
                        var ShowDashboard = $telerik.findControl(filterRow[0], "rcbShowDashboard");
                        if (ShowDashboard.get_value() != "All")
                            ShowDashboard.findItemByText("All").select();
                        rgWidgetItem.get_masterTableView().get_filterExpressions().clear();
                        BindWidgetItem();
                        return false;
                    }

                    function imgRefresh_OnClientClick() {
                        BindWidgetItem();
                        return false;
                    }

                    function ibAddWidgetItem_OnClientClick() {
                        $find("<%= rwAddWidgetItem.ClientID%>").show();
                        $find("<%= rwAddWidgetItem.ClientID%>").set_title("Add Widget Item");
                        $find("<%= rwAddWidgetItem.ClientID%>").set_height(document.getElementById("<%= tblAddWidgetItem.ClientID%>").clientHeight + 200);
                        $find("<%= rtbCode.ClientID%>").set_value("");
                        $find("<%= rtbDescription.ClientID%>").set_value("");
                        $find("<%= rtbMenuAction.ClientID%>").set_value("");
                        $find("<%= rcbMVCUsages.ClientID%>").set_value("");
                        $find("<%= rtbControllerName.ClientID%>").set_value("");
                        $find("<%= rtbMethodName.ClientID%>").set_value("");
                        $find("<%= rcbType.ClientID %>").clearSelection();
                        $find("<%= rcbType.ClientID %>").set_value("");
                        document.getElementById("<%= cbDefault.ClientID %>").disabled = false;
                        document.getElementById("<%= cbDefault.ClientID %>").checked = true;
                        document.getElementById("<%= cbAllowCustomization.ClientID %>").checked = true;
                        document.getElementById("<%= cbBOCore.ClientID%>").checked = false;
                        document.getElementById("<%= tdlblUpload.ClientID%>").style.display = "none";
                        document.getElementById("<%= tdIconUpload.ClientID%>").style.display = "none";
                        document.getElementById("<%= trMenuAction.ClientID%>").style.display = "";
                        ValidatorEnable(document.getElementById("<%= rfvType.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvDescription.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvMenuAction.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvIcon.ClientID %>"), false);
                        document.getElementById("<%= hfWidItemId.ClientID%>").value = "";
                        document.getElementById("<%= hfActId.ClientID%>").value = "";
                        document.getElementById("<%= rtbItemIcon.ClientID%>").value = "";
                        return false;
                    }

                    function rcbType_OnClientSelectedIndexChanged(sender, args) {
                        document.getElementById("<%= lblrfMenuAction.ClientID%>").style.display = "";
                        ValidatorEnable(document.getElementById("<%= rfvType.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvMenuAction.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvDescription.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvIcon.ClientID %>"), false);
                        $find("<%= rcbMenu.ClientID %>").clearSelection();
                        $find("<%= rcbMenu.ClientID %>").clearItems();
                        $find("<%= rtbCode.ClientID%>").set_value("");
                        $find("<%= rtbDescription.ClientID%>").set_value("");
                        $find("<%= rtbMenuAction.ClientID%>").set_value("");
                        $find("<%= rcbMVCUsages.ClientID %>").clearSelection();
                        $find("<%= rcbMVCUsages.ClientID %>").clearItems();
                        $find("<%= rtbControllerName.ClientID%>").set_value("");
                        $find("<%= rtbMethodName.ClientID%>").set_value("");
                        $find("<%= rcpLegendColor.ClientID%>").set_selectedColor("000000");
                        $find("<%= rtbItemIcon.ClientID%>").set_value("");
                        document.getElementById("<%= cbDefault.ClientID%>").disabled = false;
                        document.getElementById("<%= cbDefault.ClientID %>").checked = true;
                        document.getElementById("<%= cbAllowCustomization.ClientID %>").checked = true;
                        document.getElementById("<%= cbBOCore.ClientID %>").checked = false;
                        document.getElementById("<%= trMenu.ClientID%>").style.display = "none";
                        document.getElementById("<%= trMenuAction.ClientID%>").style.display = "";
                        document.getElementById("<%= trLegendColor.ClientID%>").style.display = "none";
                        document.getElementById("<%= trIcon.ClientID%>").style.display = "none";
                        var rtbMenuAction = $find("<%= rtbMenuAction.ClientID%>");
                        var rcbtype = sender.get_text();
                        if (rcbtype == "LINK") {
                            document.getElementById("<%= trMenu.ClientID%>").style.display = "block";
                        }
                        else if (rcbtype == "CHART") {
                            document.getElementById("<%= trMenuAction.ClientID%>").style.display = "none";
                        }
                        else if (rcbtype == "CALENDAR") {
                            document.getElementById("<%= trLegendColor.ClientID%>").style.display = "block";
                            document.getElementById("<%= trMenuAction.ClientID%>").style.display = "none";
                        }
                        else if (rcbtype == "TABLE_CHART") {
                            document.getElementById("<%= trMenuAction.ClientID%>").style.display = "none";
                        }
                        else if (rcbtype == "SHORTCUT") {
                            document.getElementById("<%= trMenu.ClientID%>").style.display = "block";
                            document.getElementById("<%= cbDefault.ClientID%>").disabled = true;
                            document.getElementById("<%= cbDefault.ClientID%>").checked = false;
                            document.getElementById("<%= trIcon.ClientID%>").style.display = "";
                            document.getElementById("<%= tdlblUpload.ClientID%>").style.display = "";
                            document.getElementById("<%= tdIconUpload.ClientID%>").style.display = "";
                        }
                    }

                    function rcbMenu_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                        sender.trackChanges();
                        return false;
                    }

                    function rcbMenu_OnClientSelectedIndexChanged(sender, args) {
                        $find("<%= rcbMVCUsages.ClientID %>").clearSelection();
                        $find("<%= rcbMVCUsages.ClientID %>").clearItems();
                        $find("<%= rtbControllerName.ClientID %>").set_value("");
                        $find("<%= rtbMethodName.ClientID %>").set_value("");
                        if ($find("<%= rcbMenu.ClientID%>").get_value() != "") {
                            var description = sender.get_selectedItem().get_attributes().getAttribute("description");
                            var code = sender.get_selectedItem().get_attributes().getAttribute("menu_action");
                            $find("<%= rtbDescription.ClientID%>").set_value(description);
                            $find("<%= rtbMenuAction.ClientID%>").set_value(code);
                            $find("<%= rtbCode.ClientID%>").set_value(sender.get_text());
                        }
                        else {
                            $find("<%= rtbDescription.ClientID%>").set_value("");
                            $find("<%= rtbMenuAction.ClientID%>").set_value("");
                            $find("<%= rtbCode.ClientID%>").set_value("");
                        }
                    }

                    function rcbMenu_OnClientTextChange(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbCode.ClientID %>").set_value("");
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                            $find("<%= rtbMenuAction.ClientID %>").set_value("");
                        }
                    }

                    function rbItemSave_OnClientClicking(sender, args) {
                        var rcbType = $find("<%= rcbType.ClientID %>").get_value();
                        ValidatorEnable(document.getElementById("<%= rfvType.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvMenuAction.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvCode.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvDescription.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvIcon.ClientID %>"), false);
                      
                        if (rcbType == "SHORTCUT") {
                            ValidatorEnable(document.getElementById("<%= rfvIcon.ClientID %>"), true);
                            var rtbItemIcon = $find("<%= rtbItemIcon.ClientID%>").get_value();
                            if (rtbItemIcon != "") {
                                var validFilesTypes = ["png", "jpg", "jpeg", "gif", "bmp", "ico"];
                                var extension = rtbItemIcon.substr(rtbItemIcon.lastIndexOf(".") + 1, rtbItemIcon.length).toLowerCase();
                                var isValidFile = validFilesTypes.indexOf(extension);
                                if (isValidFile < 0) {
                                    alert("Please enter valid extension");
                                    return false;
                                }
                            }
                        }
                        if (rcbType == "CHART" || rcbType == "TABLE_CHART" || rcbType == "CALENDAR") {
                            ValidatorEnable(document.getElementById("<%= rfvMenuAction.ClientID %>"), false);
                        }
                        if (!Page_ClientValidate("vgWidgetItem")) {
                            args.set_cancel(true);
                        }
                        else {
                            var wid_item_id = document.getElementById("<%= hfWidItemId.ClientID %>").value;
                            var rtbCode = $find("<%= rtbCode.ClientID%>").get_value().trim();
                            var rtbDescription = $find("<%= rtbDescription.ClientID%>").get_value().trim();
                            var rtbMenuAction = $find("<%= rtbMenuAction.ClientID%>").get_value();
                            var rcpLegendColor = "";
                            var rcbMenu = "";
                            var icon_file_name = document.getElementById("<%= rtbItemIcon.ClientID%>").value;
                            var rcbType = $find("<%= rcbType.ClientID %>").get_value();
                            if (rcbType == "LINK" || rcbType == "SHORTCUT") {
                                rcbMenu = $find("<%= rcbMenu.ClientID %>").get_value();
                            }
                            else if (rcbType == "CALENDAR") {
                                rcpLegendColor = $find("<%= rcpLegendColor.ClientID%>").get_selectedColor();
                            }
                            var cbDefault = (document.getElementById("<%= cbDefault.ClientID %>").checked == true) ? "Y" : "N";
                            var cbAllowCustomization = (document.getElementById("<%= cbAllowCustomization.ClientID %>").checked == true) ? "Y" : "N";
                            var cbBOCore = (document.getElementById("<%= cbBOCore.ClientID%>").checked == true) ? "Y" : "N";
                            var cbShowTermEmp = (document.getElementById("<%= cbShowTermEmp.ClientID%>").checked == true) ? "Y" : "N";
                            var cbshowDashboard = (document.getElementById("<%= cbshowDashboard.ClientID%>").checked == true) ? "Y" : "N";
                            var actID = document.getElementById("<%= hfActId.ClientID %>").value;
                            var rtbApplicationName = $find("<%= rcbMVCUsages.ClientID%>").get_text();
                            var rtbControllerName = $find("<%= rtbControllerName.ClientID%>").get_value();
                            var rtbMethodName = $find("<%= rtbMethodName.ClientID%>").get_value();
                            $find("<%= ralpWidgetItem.ClientID%>").show("<%= tblMenuItems.ClientID%>");
                            if (wid_item_id == "")
                                mode = "INSERT";
                            else
                                mode = "UPDATE";
                            PageMethods.WidgetItemSave(mode, rtbCode, rcbType, rtbDescription, rcbMenu, rtbMenuAction, cbDefault, rcpLegendColor, cbAllowCustomization, cbBOCore, cbShowTermEmp, cbshowDashboard, icon_file_name, actID, wid_item_id, WidgetItemSaveSuccess, GetWidgetFailure);
                            return false;
                        }
                    }

                    function WidgetItemSaveSuccess(result) {
                        $find("<%= ralpWidgetItem.ClientID%>").hide("<%= tblMenuItems.ClientID%>");
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfWidItemId.ClientID%>").value = result.split("|")[1];
                            $find("<%= rwAddWidgetItem.ClientID%>").close();
                            BindWidgetItem();
                        }
                        else {
                            alert(result);
                        }
                        return false;
                    }

                    function rbItemCancel_OnClientClicked() {
                        $find("<%= rwAddWidgetItem.ClientID%>").close();
                    }

                    function rwAddWidgetItem_OnClientClose() {
                        $find("<%= rtbCode.ClientID%>").set_value("");
                        $find("<%= rtbDescription.ClientID%>").set_value("");
                        $find("<%= rtbMenuAction.ClientID%>").set_value("");
                        $find("<%= rcbMVCUsages.ClientID %>").clearSelection();
                        $find("<%= rcbMVCUsages.ClientID %>").clearItems();
                        $find("<%= rtbControllerName.ClientID%>").set_value("");
                        $find("<%= rtbMethodName.ClientID%>").set_value("");
                        $find("<%= rcbType.ClientID %>").clearSelection();
                        $find("<%= rcbType.ClientID %>").set_value("");
                        $find("<%= rcbMenu.ClientID %>").clearSelection();
                        $find("<%= rcbMenu.ClientID %>").clearItems();
                        $find("<%= rcbType.ClientID %>").hideDropDown();
                        $find("<%= rcbMenu.ClientID %>").hideDropDown();
                        $find("<%= rcbMVCUsages.ClientID %>").hideDropDown();
                        $find("<%= rtbItemIcon.ClientID%>").set_value("");
                        document.getElementById("<%= cbDefault.ClientID %>").checked = false;
                        document.getElementById("<%= cbAllowCustomization.ClientID %>").checked = false;
                        document.getElementById("<%= cbBOCore.ClientID %>").checked = false;
                        ValidatorEnable(document.getElementById("<%= rfvType.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvMenuAction.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvDescription.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvIcon.ClientID %>"), false);
                        $find("<%= rwAddWidgetItem.ClientID %>").close();
                        document.getElementById("<%= trLegendColor.ClientID%>").style.display = "none";
                        document.getElementById("<%= trMenu.ClientID%>").style.display = "none";
                        document.getElementById("<%= trIcon.ClientID%>").style.display = "none";
                        document.getElementById("<%= tdIconUpload.ClientID%>").style.display = "";
                    }

                    function rcbMVCUsages_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            document.getElementById('<%=hfActId.ClientID %>').value = sender.get_value();
                            var mvcApplName = sender.get_value();
                            var mvcControlName = sender.get_selectedItem().get_attributes().getAttribute("controller_name");
                            var mvcActionName = sender.get_selectedItem().get_attributes().getAttribute("action_name");
                            $find("<%= rcbMVCUsages.ClientID %>").set_value(mvcApplName);
                            $find("<%= rtbControllerName.ClientID %>").set_value(mvcControlName);
                            $find("<%= rtbMethodName.ClientID %>").set_value(mvcActionName);
                        }
                    }

                    function rcbMVCUsages_OnClientItemsRequesting(sender, args) {
                        document.getElementById("<%= hfActId.ClientID %>").value = "";
                        $find("<%= rtbControllerName.ClientID %>").set_value("");
                        $find("<%= rtbMethodName.ClientID %>").set_value("");
                    }

                    ///// Widget Roles /////

                    function BindEmptyWidgetRole() {
                        var rgWidgetRole = $find("<%= rgWidgetRole.ClientID%>").get_masterTableView();
                        rgWidgetRole.set_virtualItemCount(0);
                        rgWidgetRole.set_dataSource(new Array());
                        rgWidgetRole.dataBind();
                        $find("<%= rgWidgetRole.ClientID %>").GridDataDiv.style.height = "25px";
                        return false;
                    }

                    function BindWidgetRole() {
                        $find("<%= ralpWidgetItem.ClientID%>").show("<%= tblMenuItems.ClientID%>");
                        var Wid_Item_ID = "";
                        var rgWidgetRole = $find("<%= rgWidgetRole.ClientID%>").get_masterTableView();
                        var rgWidgetItem = $find("<%= rgWidgetItem.ClientID%>").get_masterTableView();
                        if (rgWidgetItem.get_dataItems().length > 0) {
                            Wid_Item_ID = rgWidgetItem.get_selectedItems()[0].getDataKeyValue("Wid_Item_Id");
                        }
                        PageMethods.GetWidgetRoles(Wid_Item_ID, rgWidgetRole.get_currentPageIndex().toString(), rgWidgetRole.get_pageSize().toString(), rgWidgetRole.get_sortExpressions().toString(), rgWidgetRole.get_filterExpressions().toList(), GetWidgetRolesSuccess, GetWidgetFailure);
                        return false;
                    }

                    function GetWidgetRolesSuccess(result) {
                        var rgWidgetRole = $find("<%= rgWidgetRole.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgWidgetRole.set_virtualItemCount(result[0].RowCount);
                                rgWidgetRole.set_dataSource(result);
                                rgWidgetRole.clearSelectedItems();
                                rgWidgetRole.dataBind();
                                rgWidgetRole.get_dataItems()[0].set_selected(true);
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyWidgetRole();
                        }
                        GridCreated($find("<%= rgWidgetRole.ClientID %>"), '');
                        $find("<%= ralpWidgetItem.ClientID%>").hide("<%= tblMenuItems.ClientID%>");
                        return false;
                    }

                    function rgWidgetRole_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindWidgetRole();
                        }
                        else if (args.get_commandName() == "Delete") {
                            var Wid_Item_Role_Id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Wid_Item_Role_Id");
                            if (confirm("Are you sure want to delete the role - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Port_Role") + "?")) {
                                PageMethods.WidgetRoleSave("DELETE", "", "", Wid_Item_Role_Id, WidgetRoleSaveSuccess, GetWidgetFailure);
                            }
                        }
                        return false;
                    }

                    function rgWidgetRole_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfWidRoleId.ClientID%>").value == args.get_dataItem()["Wid_Item_Role_Id"]) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                            document.getElementById("<%= hfWidRoleId.ClientID%>").value = "";
                        }
                    }

                    function lnkWidgetRoleShwFiltr_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            if ($find("<%= rgWidgetItem.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                                alert("Please select an item");
                                return false;
                            }
                            $find("<%=rgWidgetRole.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgWidgetRole.ClientID%>").get_element(), "lnkWidgetRoleClrFiltr").style.display = "";
                        }
                        else {
                            $find("<%= rgWidgetRole.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgWidgetRole.ClientID%>").get_element(), "lnkWidgetRoleClrFiltr").style.display = "none";
                            clearFilterWidgetRole();
                        }
                        return false;
                    }

                    function lnkWidgetRoleClrFiltr_OnClientClick() {
                        clearFilterWidgetRole();
                        return false;
                    }

                    function clearFilterWidgetRole() {
                        var rgWidgetRole = $find("<%= rgWidgetRole.ClientID %>");
                        var filterRow = $telerik.$(rgWidgetRole.get_element()).find(".rgFilterRow");
                        var portrole = $telerik.findElement(filterRow[0], "Port_Role");
                        var description = $telerik.findElement(filterRow[0], "Description");
                        rgWidgetRole.get_masterTableView().get_filterExpressions().clear();
                        if (portrole.value != "" || description.value != "") {
                            BindWidgetRole();
                        }
                        portrole.value = "";
                        description.value = "";
                        return false;
                    }

                    function imgRefreshRole_OnClientClick() {
                        if ($find("<%= rgWidgetItem.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select an item");
                            return false;
                        }
                        else {
                            BindWidgetRole();
                        }
                        return false;
                    }

                    function ibAddRole_OnClientClick() {
                        if ($find("<%= rgWidgetItem.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select an item");
                            return false;
                        }
                        else {
                            $find("<%= rwAddRole.ClientID%>").show();
                            $find("<%= rwAddRole.ClientID%>").set_title("Add Role");
                            ValidatorEnable(document.getElementById("<%= rfvPortRole.ClientID %>"), false);
                        }
                        return false;
                    }

                    function rcbPortRole_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                        return false;
                    }

                    function rcbPortRole_OnClientSelectedIndexChanged(sender, args) {
                        if ($find("<%= rcbPortRole.ClientID%>").get_value() != "") {
                            $find("<%= rtbPortDescription.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        }
                        else {
                            $find("<%= rtbPortDescription.ClientID %>").set_value("");
                        }
                    }

                    function rcbPortRole_OnClientTextChange(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbPortDescription.ClientID %>").set_value("");
                        }
                    }

                    function rbRoleSave_OnClientClicked() {
                        ValidatorEnable(document.getElementById("<%= rfvPortRole.ClientID %>"), true);
                        if (!Page_ClientValidate("vgRole")) {
                            Page_BlockSubmit = false;
                        }
                        else {
                            $find("<%= ralpWidgetItem.ClientID%>").show("<%= tblMenuItems.ClientID%>");
                            var Widget_Item_Id = $find("<%= rgWidgetItem.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("Wid_Item_Id");
                            var rcbPortRole = $find("<%= rcbPortRole.ClientID%>").get_value();
                            PageMethods.WidgetRoleSave("INSERT", rcbPortRole, Widget_Item_Id, "", WidgetRoleSaveSuccess, GetWidgetFailure);
                        }
                    }

                    function WidgetRoleSaveSuccess(result) {
                        $find("<%= ralpWidgetItem.ClientID%>").hide("<%= tblMenuItems.ClientID%>");
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfWidRoleId.ClientID%>").value = result.split("|")[1];
                            $find("<%= rwAddRole.ClientID%>").close();
                            BindWidgetRole();
                        }
                        else {
                            alert(result);
                        }
                        return false;
                    }

                    function rbRoleCancel_OnClientClicked() {
                        $find("<%= rwAddRole.ClientID%>").close();
                    }

                    function rwAddRole_OnClientClose() {
                        $find("<%= rcbPortRole.ClientID %>").hideDropDown();
                        $find("<%= rcbPortRole.ClientID %>").clearSelection();
                        $find("<%= rcbPortRole.ClientID %>").clearItems();
                        $find("<%= rtbPortDescription.ClientID%>").set_value("");
                        ValidatorEnable(document.getElementById("<%= rfvPortRole.ClientID %>"), false);
                    }

                    ///// Widget Service /////

                    function BindEmptyWidgetService() {
                        var rgWidgetService = $find("<%= rgWidgetService.ClientID%>").get_masterTableView();
                        rgWidgetService.set_virtualItemCount(0);
                        rgWidgetService.set_dataSource(new Array());
                        rgWidgetService.dataBind();
                        $find("<%= rgWidgetService.ClientID %>").GridDataDiv.style.height = "25px";
                        return false;
                    }

                    function BindWidgetService() {
                        $find("<%= ralpWidgetItem.ClientID%>").show("<%= tblMenuItems.ClientID%>");
                        var Wid_Item_ID = "";
                        var rgWidgetService = $find("<%= rgWidgetService.ClientID %>").get_masterTableView();
                        var rgWidgetItem = $find("<%= rgWidgetItem.ClientID%>").get_masterTableView();
                        if (rgWidgetItem.get_dataItems().length > 0) {
                            Wid_Item_ID = rgWidgetItem.get_selectedItems()[0].getDataKeyValue("Wid_Item_Id");
                        }
                        PageMethods.GetWidgetService(Wid_Item_ID, rgWidgetService.get_currentPageIndex().toString(), rgWidgetService.get_pageSize().toString(), rgWidgetService.get_sortExpressions().toString(), rgWidgetService.get_filterExpressions().toList(), GetWidgetServiceSuccess, GetWidgetFailure);
                        return false;
                    }

                    function GetWidgetServiceSuccess(result) {
                        var rgWidgetService = $find("<%= rgWidgetService.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgWidgetService.set_dataSource(result);
                                rgWidgetService.set_virtualItemCount(result[0].RowCount);
                                rgWidgetService.clearSelectedItems();
                                rgWidgetService.dataBind();
                                rgWidgetService.get_dataItems()[0].set_selected(true);
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyWidgetService();
                        }
                        GridCreated($find("<%= rgWidgetService.ClientID %>"), '');
                        $find("<%= ralpWidgetItem.ClientID%>").hide("<%= tblMenuItems.ClientID%>");
                        return false;
                    }

                    function rgWidgetService_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindWidgetService();
                        }
                        else if (args.get_commandName() == "Delete") {
                            var Wid_Item_Ser_Id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Wid_Item_Ser_Id");
                            if (confirm("Are you sure want to delete the service - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Adm_Serv_Code") + "?")) {
                                PageMethods.WidgetServiceSave("DELETE", "", "", Wid_Item_Ser_Id, WidgetServiceSaveSuccess, GetWidgetFailure);
                            }
                        }
                        return false;
                    }

                    function rgWidgetService_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfWidServiceId.ClientID%>").value == args.get_dataItem()["Wid_Item_Ser_Id"]) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                            document.getElementById("<%= hfWidServiceId.ClientID%>").value = "";
                        }
                    }

                    function imgRefreshService_OnClientClick() {
                        if ($find("<%= rgWidgetItem.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select an item");
                            return false;
                        }
                        else {
                            BindWidgetService();
                        }
                        return false;
                    }

                    function lnkWidgetServiceShwFiltr_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            if ($find("<%= rgWidgetItem.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                                alert("Please select an item");
                                return false;
                            }
                            $find("<%= rgWidgetService.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgWidgetService.ClientID%>").get_element(), "lnkWidgetServiceClrFiltr").style.display = "";
                        }
                        else {
                            $find("<%= rgWidgetService.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgWidgetService.ClientID%>").get_element(), "lnkWidgetServiceClrFiltr").style.display = "none";
                            clearFilterWidgetService();
                        }
                        return false;
                    }

                    function lnkWidgetServiceClrFiltr_OnClientClick() {
                        clearFilterWidgetService();
                        return false;
                    }

                    function clearFilterWidgetService() {
                        var rgWidgetService = $find("<%= rgWidgetService.ClientID %>");
                        var filterRow = $telerik.$(rgWidgetService.get_element()).find(".rgFilterRow");
                        var servicecode = $telerik.findElement(filterRow[0], "Adm_Serv_Code");
                        var description = $telerik.findElement(filterRow[0], "Description");
                        rgWidgetService.get_masterTableView().get_filterExpressions().clear();
                        if (servicecode.value != "" || description.value != "") {
                            BindWidgetService();
                        }
                        servicecode.value = "";
                        description.value = "";
                        return false;
                    }

                    function ibAddService_OnClientClick() {
                        if ($find("<%= rgWidgetItem.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select an item");
                            return false;
                        }
                        else {
                            $find("<%= rwAddService.ClientID%>").show();
                            $find("<%= rwAddService.ClientID%>").set_title("Add Service");
                            ValidatorEnable(document.getElementById("<%= rfvService.ClientID %>"), false);
                        }
                        return false;
                    }

                    function rcbPortService_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                        return false;
                    }

                    function rcbPortService_OnClientSelectedIndexChanged(sender, args) {
                        if ($find("<%= rcbPortService.ClientID%>").get_value() != "") {
                            $find("<%= rtbServiceDescription.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        }
                        else {
                            $find("<%= rtbServiceDescription.ClientID %>").set_value("");
                        }
                    }

                    function rcbPortService_OnClientTextChange(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbServiceDescription.ClientID %>").set_value("");
                        }
                    }

                    function rbServiceSave_OnClientClicked() {
                        ValidatorEnable(document.getElementById("<%= rfvService.ClientID %>"), true);
                        if (!Page_ClientValidate("vgService")) {
                            Page_BlockSubmit = false;
                        }
                        else {
                            $find("<%= ralpWidgetItem.ClientID%>").show("<%= tblMenuItems.ClientID%>");
                            var rcbPortService = $find("<%= rcbPortService.ClientID%>").get_value();
                            var Widget_Item_Id = $find("<%= rgWidgetItem.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("Wid_Item_Id");
                            PageMethods.WidgetServiceSave("INSERT", rcbPortService, Widget_Item_Id, "", WidgetServiceSaveSuccess, GetWidgetFailure);
                        }
                    }

                    function WidgetServiceSaveSuccess(result) {
                        $find("<%= ralpWidgetItem.ClientID%>").hide("<%= tblMenuItems.ClientID%>");
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfWidServiceId.ClientID%>").value = result.split("|")[1];
                            $find("<%= rwAddService.ClientID%>").close();
                            BindWidgetService();
                        }
                        else {
                            alert(result);
                        }
                        return false;
                    }

                    function rbServiceCancel_OnClientClicked() {
                        $find("<%= rwAddService.ClientID%>").close();
                    }

                    function rwAddService_OnClientClose() {
                        $find("<%= rcbPortService.ClientID %>").hideDropDown();
                        $find("<%= rcbPortService.ClientID%>").clearSelection();
                        $find("<%= rcbPortService.ClientID %>").clearItems();
                        $find("<%= rtbServiceDescription.ClientID%>").set_value("");
                        ValidatorEnable(document.getElementById("<%= rfvService.ClientID %>"), false);
                    }
                </script>
            </telerik:RadScriptBlock>
        </div>
        <table id="tblMenuItems" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td colspan="2">
                    <div>
                        <telerik:RadGrid ID="rgWidgetItem" runat="server" PagerStyle-AlwaysVisible="True" AllowSorting="True"
                            AllowFilteringByColumn="true" AllowPaging="true" PageSize="50" GridLines="None">
                            <ClientSettings EnablePostBackOnRowClick="false">
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" FrozenColumnsCount="3" UseStaticHeaders="True" />
                                <ClientEvents OnGridCreated="GridCreated" OnCommand="rgWidgetItem_OnCommand"
                                    OnRowDataBound="rgWidgetItem_OnRowDataBound" OnRowSelected="rgWidgetItem_OnRowSelected" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="Wid_Item_Id, Wid_Item_Code, Description, 
                                        Type, Menu_Action, ApplicationName, ControllerName, MethodName, Default_Flag, Legend_Color, Icon_File_Name, Allow_Customization_Flag, Bo_Core_Flag,Show_Term_Emp, Port_Menu_Id, act_id,Show_In_Dashboard"
                                CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                <NoRecordsTemplate>
                                    <center>
                                        No records to display
                                    </center>
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table id="tblMenuDetails" runat="server" width="100%">
                                        <tr>
                                            <td runat="server" style="width: 20px">
                                                <asp:ImageButton ID="ibAddWidgetItem" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Widget Item" OnClientClick="return ibAddWidgetItem_OnClientClick (this)" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lbAddWidgetItem" runat="server"
                                                    Text="Add Widget Item" OnClientClick="return ibAddWidgetItem_OnClientClick (this)"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkWidgetItemClrFiltr" runat="server" Text="Clear Filter"
                                                    OnClientClick="return lnkWidgetItemClrFiltr_OnClientClick(this)"
                                                    CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkWidgetItemShwFiltr" runat="server" Text="Hide Filter"
                                                    OnClientClick="return lnkWidgetItemShwFiltr_OnClientClick(this)"
                                                    CommandName="ShowFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefresh_OnClientClick (this)" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton">
                                        <HeaderStyle VerticalAlign="Top" Width="50px" Wrap="False" HorizontalAlign="Center" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px"></ItemStyle>
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridBoundColumn DataField="Wid_Item_Code"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                        HeaderText="Code" SortExpression="Wid_Item_Code"
                                        UniqueName="Wid_Item_Code">
                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="Description"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                        HeaderText="Description" SortExpression="Description"
                                        UniqueName="Description">
                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="Type"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                        HeaderText="Type" SortExpression="Type"
                                        UniqueName="Type">
                                        <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="Menu_Action" SortExpression="Menu_Action"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                        HeaderText="Menu Action" UniqueName="Menu_Action">
                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="ApplicationName" SortExpression="ApplicationName"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                        HeaderText="Application Name" UniqueName="ApplicationName">
                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="ControllerName" SortExpression="ControllerName"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                        HeaderText="Controller Name" UniqueName="ControllerName">
                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="MethodName" SortExpression="MethodName"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                        HeaderText="Method Name" UniqueName="MethodName">
                                        <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="Default_Flag"
                                        HeaderText="Default?" SortExpression="Default_Flag" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="50%" UniqueName="Default_Flag">
                                        <HeaderStyle Width="65px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle Width="65px" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkDefaultFlag" runat="server" Enabled="false" />
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbDefault_Flag" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("Default_Flag").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbDefault_Flag_OnClientSelectedIndexChanged" Width="100%" OnClientKeyPressing="OnClientKeyPressing"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbDefault_Flag" runat="server">
                                                <script type="text/javascript">
                                                    function rcbDefault_Flag_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("Default_Flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("Default_Flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="Allow_Customization_Flag" HeaderText="Allow Customization?"
                                        AutoPostBackOnFilter="true" FilterControlWidth="50%"
                                        SortExpression="Allow_Customization_Flag" UniqueName="Allow_Customization_Flag">
                                        <HeaderStyle Width="97px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle Width="97px" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkAllowCustomizationFlag" runat="server" Enabled="false" />
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbAllow_Customization" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("Allow_Customization_Flag").CurrentFilterValue %>'
                                                Width="80%" OnClientSelectedIndexChanged="rcbAllow_Customization_OnClientSelectedIndexChanged"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbAllow_Customization" runat="server">
                                                <script type="text/javascript">
                                                    function rcbAllow_Customization_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("Allow_Customization_Flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("Allow_Customization_Flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="Bo_Core_Flag" HeaderText="BO Core?"
                                        AutoPostBackOnFilter="true" FilterControlWidth="50%"
                                        SortExpression="Bo_Core_Flag" UniqueName="Bo_Core_Flag">
                                        <HeaderStyle Width="65px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle Width="65px" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkBOCoreFlag" runat="server" Enabled="false" />
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbBOCore" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("Bo_Core_Flag").CurrentFilterValue %>'
                                                Width="100%" OnClientSelectedIndexChanged="rcbBOCore_OnClientSelectedIndexChanged"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbBOCore" runat="server">
                                                <script type="text/javascript">
                                                    function rcbBOCore_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("Bo_Core_Flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("Bo_Core_Flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                    </telerik:GridTemplateColumn>

                                    <telerik:GridTemplateColumn HeaderText="Show to Termed Emp?" DataField="Show_Term_Emp"
                                                SortExpression="Show_Term_Emp" AutoPostBackOnFilter="true" UniqueName="Show_Term_Emp"
                                                FilterControlAltText="Filter Show_Term_Emp column">
                                        <HeaderStyle Width="85px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle Width="85px" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkShowTermedEmp" runat="server" Enabled="false" />
                                        </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox runat="server" ID="rcbShowTermedEmp" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SHOW_TERM_EMP").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbShowTermedEmp_SelectedIndexChanged" Width="80%"
                                                        Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbShowTermedEmp" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbShowTermedEmp_SelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("Show_Term_Emp", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("Show_Term_Emp", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                            </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="Show_In_Dashboard" HeaderText="Show in Dashboard?"
                                        AutoPostBackOnFilter="true" FilterControlWidth="50%"
                                        SortExpression="Show_In_Dashboard" UniqueName="Show_In_Dashboard">
                                        <HeaderStyle Width="65px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle Width="65px" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkShowInDashboard" runat="server" Enabled="false" />
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbShowDashboard" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("Show_In_Dashboard").CurrentFilterValue %>'
                                                Width="100%" OnClientSelectedIndexChanged="rcbShowDashboard_OnClientSelectedIndexChanged"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbShowDashboard" runat="server">
                                                <script type="text/javascript">
                                                    function rcbShowDashboard_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("Show_In_Dashboard", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("Show_In_Dashboard", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="Icon_File_Name"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                        HeaderText="Shortcut Icon" SortExpression="Icon_File_Name"
                                        UniqueName="Icon_File_Name">
                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="Legend_Color" SortExpression="Legend_Color"
                                        HeaderText="Legend Color" AllowFiltering="false"
                                        UniqueName="Legend_Color">
                                        <HeaderStyle Width="50px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemTemplate>
                                            <asp:Label ID="lblLegendColor" runat="server" Text="&nbsp;" Width="15px" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle Width="50px" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn CommandName="Delete" ButtonType="ImageButton">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>

                    </div>
                </td>
            </tr>
            <tr align="left">
                <td valign="top" id="tdrgRole">
                    <asp:Label ID="lblRole" runat="server" Text="Roles"></asp:Label>
                    <telerik:RadGrid ID="rgWidgetRole" runat="server" PagerStyle-AlwaysVisible="True" AllowSorting="True" GridLines="None"
                        AllowFilteringByColumn="true" Width="100%" AllowPaging="true" PageSize="50">
                        <ClientSettings EnablePostBackOnRowClick="false">
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="GridCreated" OnCommand="rgWidgetRole_OnCommand" OnRowDataBound="rgWidgetRole_OnRowDataBound" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="Wid_Item_Id" ClientDataKeyNames="Wid_Item_Id, Port_Role, Description,Wid_Item_Role_Id"
                            CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display
                                </center>
                            </NoRecordsTemplate>
                            <CommandItemTemplate>
                                <table id="tblWidgetRoles" runat="server" width="100%">
                                    <tr>
                                        <td runat="server" style="width: 20px">
                                            <asp:ImageButton ID="ibAddRole" runat="server" ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return ibAddRole_OnClientClick(this)"
                                                ToolTip="Add Role" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lbAddRole" runat="server"
                                                Text="Add Role" OnClientClick="return ibAddRole_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkWidgetRoleClrFiltr" runat="server" Text="Clear Filter"
                                                OnClientClick="return lnkWidgetRoleClrFiltr_OnClientClick(this)"
                                                CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkWidgetRoleShwFiltr" runat="server" Text="Hide Filter"
                                                OnClientClick="return lnkWidgetRoleShwFiltr_OnClientClick(this)"
                                                CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefreshRole" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefreshRole_OnClientClick (this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="Port_Role" SortExpression="Port_Role"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="40%"
                                    HeaderText="Port Role" FilterControlAltText="Filter Port_Role column "
                                    UniqueName="Port_Role">
                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Description" FilterControlWidth="40%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    HeaderText="Description" SortExpression="Description"
                                    UniqueName="Description">
                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
                <td valign="top">
                    <asp:Label ID="lblService" runat="server" Text="Allowed Administrative Services"></asp:Label>
                    <telerik:RadGrid ID="rgWidgetService" runat="server" GridLines="None"
                        PagerStyle-AlwaysVisible="true" PageSize="50" AllowSorting="True" AllowFilteringByColumn="true"
                        GroupPanelPosition="Top" Width="100%" AllowPaging="true">
                        <ClientSettings EnablePostBackOnRowClick="false">
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="GridCreated" OnCommand="rgWidgetService_OnCommand" OnRowDataBound="rgWidgetService_OnRowDataBound" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="Wid_Item_Id" ClientDataKeyNames="Wid_Item_Id, Adm_Serv_Code, Description, Wid_Item_Ser_Id"
                            CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display
                                </center>
                            </NoRecordsTemplate>
                            <CommandItemTemplate>
                                <table id="tblWidgetService" runat="server" width="100%">
                                    <tr>
                                        <td runat="server" style="width: 20px">
                                            <asp:ImageButton ID="ibAddService" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Service" OnClientClick="return ibAddService_OnClientClick (this)" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lbAddService" runat="server"
                                                Text="Add Service" OnClientClick="return ibAddService_OnClientClick (this)"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkWidgetServiceClrFiltr" runat="server" Text="Clear Filter"
                                                OnClientClick="return lnkWidgetServiceClrFiltr_OnClientClick(this)"
                                                CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkWidgetServiceShwFiltr" runat="server" Text="Hide Filter"
                                                OnClientClick="return lnkWidgetServiceShwFiltr_OnClientClick(this)"
                                                CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefreshService" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefreshService_OnClientClick (this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="Adm_Serv_Code" SortExpression="Adm_Serv_Code"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    HeaderText="Service" FilterControlWidth="40%"
                                    UniqueName="Adm_Serv_Code">
                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Description"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    HeaderText="Description" SortExpression="Description" FilterControlWidth="40%"
                                    UniqueName="Description">
                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="left" VerticalAlign="top" Wrap="true" />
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
        <telerik:RadWindow ID="rwAddWidgetItem" runat="server" Behaviors="Move,close" Modal="true"
            VisibleStatusbar="false" Width="450px" Height="408px" KeepInScreenBounds="true" OnClientClose="rwAddWidgetItem_OnClientClose">
            <ContentTemplate>
                <table id="tblAddWidgetItem" runat="server" style="padding-top: 5px; padding-left: 13px">
                    <tr>
                        <td>
                            <table id="tblType" runat="server">
                                <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblType" runat="server" Text="Type:"></asp:Label>
                                    </td>
                                    <td valign="top" style="padding-left: 98px">
                                        <telerik:RadComboBox ID="rcbType" runat="server" Width="251px" EmptyMessage="Select Type" OnClientSelectedIndexChanged="rcbType_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="LINK" Value="LINK" />
                                                <telerik:RadComboBoxItem Text="CONDITIONAL_LINK" Value="CONDITIONAL_LINK" />
                                                <telerik:RadComboBoxItem Text="SHORTCUT" Value="SHORTCUT" />
                                                <telerik:RadComboBoxItem Text="CHART" Value="CHART" />
                                                <telerik:RadComboBoxItem Text="CALENDAR" Value="CALENDAR" />
                                                <telerik:RadComboBoxItem Text="TABLE_CHART" Value="TABLE_CHART" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvType" runat="server" ControlToValidate="rcbType" EnableClientScript="true"
                                            ErrorMessage="Please select type" ForeColor="Red" Display="Dynamic" ValidationGroup="vgWidgetItem"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table id="trMenu" runat="server" style="display: none">
                                <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblMenu" runat="server" Text="Menu:"></asp:Label>
                                    </td>
                                    <td valign="top" style="padding-left: 93px">
                                        <telerik:RadComboBox ID="rcbMenu" runat="server" Width="250px"
                                            DropDownWidth="1000px" EnableLoadOnDemand="true" HighlightTemplatedItems="true"
                                            DataTextField="menu_name" DataValueField="port_menu_id" AppendDataBoundItems="true"
                                            OnClientItemsRequesting="rcbMenu_OnClientItemsRequesting" OnClientTextChange="rcbMenu_OnClientTextChange"
                                            OnClientSelectedIndexChanged="rcbMenu_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing">
                                            <WebServiceSettings Method="GetItemsMenu" Path="WidgetItems.aspx">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" width="250px">
                                                            <asp:Label ID="lblrcbMenu" runat="server" Text="Code"></asp:Label>
                                                        </td>
                                                        <td valign="top" width="300px">
                                                            <asp:Label ID="lblrcbDescription" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                        <td valign="top" width="350px">
                                                            <asp:Label ID="lblrcbAction" runat="server" Text="Action"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" width="250px">
                                                                #= Text# 
                                                        </td>
                                                        <td valign="top" width="300px">
                                                             #= Attributes.description #
                                                        </td>
                                                        <td valign="top" width="400px">
                                                            #= Attributes.menu_action #
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table id="tblCodeDesAction" runat="server">
                                <tr>
                                    <td valign="top" style="padding-left: 2px; width: 104px">
                                        <asp:Label ID="lblCode" runat="server" Text="Code:"></asp:Label>
                                    </td>
                                    <td valign="top" style="padding-left: 25px">
                                        <telerik:RadTextBox ID="rtbCode" runat="server" Width="250px" MaxLength="40"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase;">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode" EnableClientScript="true"
                                            ErrorMessage="Please enter the code" ForeColor="Red" Display="Dynamic" ValidationGroup="vgWidgetItem"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr>
                                    <td valign="top" style="padding-left: 2px; width: 104px">
                                        <asp:Label ID="lblDescription" runat="server" Text="Description:"></asp:Label>
                                    </td>
                                    <td valign="top" style="padding-left: 25px">
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Width="250px" MaxLength="60"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Wrap="true">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfDescription" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription" EnableClientScript="true"
                                            ErrorMessage="Please enter the description" ForeColor="Red" Display="Dynamic" ValidationGroup="vgWidgetItem"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr id="trMenuAction" runat="server">
                                    <td valign="top" style="padding-left: 2px">
                                        <asp:Label ID="lblMenuAction" runat="server" Text="Action:"></asp:Label>
                                    </td>
                                    <td valign="top" style="padding-left: 25px">
                                        <telerik:RadTextBox ID="rtbMenuAction" runat="server" Width="250px" MaxLength="128"
                                            Style="display: inline" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfMenuAction" runat="server" Text="*" ForeColor="Red" Style="display: block"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvMenuAction" runat="server" ControlToValidate="rtbMenuAction" EnableClientScript="true"
                                            ErrorMessage="Please enter the action" ForeColor="Red" Display="Dynamic" ValidationGroup="vgWidgetItem" Style="display: block"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr id="trMVCUsages" runat="server">
                                    <td valign="top" style="padding-left: 2px">
                                        <asp:Label ID="lblMVCUsages" runat="server" Text="MVC Usages:"></asp:Label>
                                    </td>
                                    <td valign="top" style="padding-left: 25px">
                                        <telerik:RadComboBox ID="rcbMVCUsages" runat="server" AppendDataBoundItems="true" EmptyMessage="" OnClientKeyPressing="OnClientKeyPressing"
                                            Width="250px" DropDownWidth="690px" EnableLoadOnDemand="true" MarkFirstMatch="true" Filter="Contains"
                                            DataTextField="application_name" OnClientSelectedIndexChanged="rcbMVCUsages_OnClientSelectedIndexChanged"
                                            AutoPostBack="false" OnClientItemsRequesting="rcbMVCUsages_OnClientItemsRequesting">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 110px;">
                                                            <asp:Label ID="lblAppName" runat="server" Text="Application Name">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 250px; padding-left: 5px;">
                                                            <asp:Label ID="lblCntrlName" runat="server" Text="Controller Name">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left" style="padding-left: 5px;">
                                                            <asp:Label ID="lblActName" runat="server" Text="Action Name">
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
                                              <td align="left" style="width: 250px;padding-left:5px;">
                                                    #= Attributes.controller_name #     
                                               </td>
                                               <td align="left" style="padding-left:5px;">
                                                    #= Attributes.action_name #     
                                               </td>
                                       </tr>
                                 </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Method="GetMvcUsages" Path="~/Admin/WidgetItems.aspx">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                    </td>
                                </tr>
                                <tr id="trCntlName" runat="server">
                                    <td valign="top" style="padding-left: 2px">
                                        <asp:Label ID="lblCntlName" runat="server" Text="Controller Name:"></asp:Label>
                                    </td>
                                    <td valign="top" style="padding-left: 25px">
                                        <telerik:RadTextBox ID="rtbControllerName" runat="server" Width="250px" MaxLength="128" ReadOnly="true"
                                            Style="display: inline" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr id="trActName" runat="server">
                                    <td valign="top" style="padding-left: 2px">
                                        <asp:Label ID="lblMethodName" runat="server" Text="Action Name:"></asp:Label>
                                    </td>
                                    <td valign="top" style="padding-left: 25px">
                                        <telerik:RadTextBox ID="rtbMethodName" runat="server" Width="250px" MaxLength="128" ReadOnly="true"
                                            Style="display: inline" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table id="tblFlag" runat="server">
                                <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblDefault" runat="server" Text="Default?:" Style="padding-right: 5px"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:CheckBox ID="cbDefault" Checked="true" runat="server" onkeydown="return CheckBox_OnKeyDown(this, event);" Style="vertical-align: top"></asp:CheckBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblAllowCustomization" runat="server" Text="Allow Customization?:" Style="padding-right: 5px"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:CheckBox ID="cbAllowCustomization" runat="server" Checked="true" onkeydown="return CheckBox_OnKeyDown(this, event);" Style="vertical-align: top"></asp:CheckBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblBOCore" runat="server" Text="BO Core?:" Style="padding-right: 5px"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:CheckBox ID="cbBOCore" runat="server" Checked="true" onkeydown="return CheckBox_OnKeyDown(this, event);" Style="vertical-align: top"></asp:CheckBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblShowTermEmp" runat="server" Text="Show to Termed Emp?:" Style="padding-right: 15px"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:CheckBox ID="cbShowTermEmp" runat="server" Checked="false"  onkeydown="return CheckBox_OnKeyDown(this, event);" Style="vertical-align: top"></asp:CheckBox>
                                    </td>
                                </tr>
                                 <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblShowDashboard" runat="server" Text="Show in Dashboard?:" Style="padding-right: 5px"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:CheckBox ID="cbshowDashboard" Checked="true" runat="server" onkeydown="return CheckBox_OnKeyDown(this, event);" Style="vertical-align: top"></asp:CheckBox>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table id="trIcon" runat="server" style="display: none">
                                <tr>
                                    <td id="tdlblUpload" runat="server" style="display: none; width: 125px">
                                        <asp:Label ID="lblIcon" runat="server" Text="Icon:"></asp:Label>
                                    </td>
                                    <td id="tdIconUpload" valign="top" style="display: none; padding-left: 5px">
                                        <telerik:RadTextBox ID="rtbItemIcon" runat="server" Width="250px"></telerik:RadTextBox>
                                        <asp:Label ID="lblrfvIcon" runat="server" Text="*" ForeColor="Red" Style="display: block"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvIcon" runat="server" ControlToValidate="rtbItemIcon" EnableClientScript="true"
                                            ErrorMessage="Please enter the icon/Please specify Default.png" ForeColor="Red" Display="Dynamic" ValidationGroup="vgWidgetItem" Style="display: block"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 80px;">
                                        <span style="width: 100%"></span>
                                    </td>
                                    <td colspan="2" style="position: relative; bottom: 10px; padding-top: 12px; padding-left: 5px">
                                        <asp:Label ID="lblContainerImagesInfo" CssClass="lblContainerImagesInfo" runat="server" ForeColor="Blue"
                                            Text="Please add the image into the Blueocean\Picture\ShortcutImages">
                                        </asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table id="trLegendColor" runat="server" style="display: none">
                                <tr>
                                    <td>
                                        <asp:Label ID="lblrcpLegendColor" runat="server" Text="Legend Color:"></asp:Label>
                                    </td>
                                    <td style="padding-left: 51px">
                                        <telerik:RadColorPicker ID="rcpLegendColor" Width="200" Height="80" runat="server" PaletteModes="All" ShowEmptyColor="false"
                                            ShowIcon="true" SelectedColor="Black" RenderMode="Lightweight" AutoPostBack="false">
                                        </telerik:RadColorPicker>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td style="padding-left: 145px; padding-top: 3px">
                            <telerik:RadButton ID="rbItemSave" runat="server" Text="Save" ToolTip="Save" Style="text-align: center; padding-left: 1px!important" Width="50px" AutoPostBack="false" OnClientClicked="rbItemSave_OnClientClicking"></telerik:RadButton>
                            <telerik:RadButton ID="rbItemCancel" runat="server" Text="Cancel" ToolTip="Cancel" Style="text-align: center; padding-left: 1px!important" Width="50px" AutoPostBack="false" OnClientClicked="rbItemCancel_OnClientClicked"></telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwAddRole" runat="server" Modal="true" VisibleStatusbar="false"
            Behaviors="Move,Close" KeepInScreenBounds="true" Width="650" Height="150px" OnClientClose="rwAddRole_OnClientClose">
            <ContentTemplate>
                <table id="tblAddRole" runat="server">
                    <tr>
                        <td>
                            <asp:Label ID="lblAddRole" runat="server" Text="Role:"></asp:Label>
                        </td>
                        <td style="padding-left: 5px; padding-top: 10px">
                            <telerik:RadComboBox ID="rcbPortRole" Width="280px" runat="server" AppendDataBoundItems="true"
                                EnableLoadOnDemand="true" OnClientTextChange="rcbPortRole_OnClientTextChange" OnClientItemsRequesting="rcbPortRole_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbPortRole_OnClientSelectedIndexChanged"
                                AutoPostBack="false" DropDownWidth="700px" HighlightTemplatedItems="true" DataTextField="description" DataValueField="port_role_id">
                                <WebServiceSettings Method="GetPortRole" Path="WidgetItems.aspx">
                                </WebServiceSettings>
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td align="left" style="width: 200px">
                                                <asp:Label ID="lblPortRole" runat="server" Text="Port Role"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 400px">
                                                <asp:Label ID="lblPortDescription" runat="server" Text="Description"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                    <table>
                                        <tr>
                                            <td align="left" width="200px">
                                                #= Text#
                                            </td>
                                            <td align="left" width="400px" style="word-break:break-all;">
                                                #= Attributes.description #
                                            </td>
                                        </tr>
                                    </table>
                                </ClientItemTemplate>
                            </telerik:RadComboBox>
                            <asp:Label ID="lblrfvPortRole" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        </td>
                        <td style="padding-top: 10px; width: 30px; padding-left: 12px">
                            <telerik:RadTextBox ID="rtbPortDescription" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" runat="server" Width="270px" ClientEvents-OnKeyPress="RestrictEnterKey"></telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top"></td>
                        <td>
                            <asp:RequiredFieldValidator ID="rfvPortRole" runat="server" Display="Dynamic" ControlToValidate="rcbPortRole"
                                ErrorMessage="Please select role" ForeColor="Red" ValidationGroup="vgRole" Style="padding-left: 5px"></asp:RequiredFieldValidator>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="3" align="center" style="width: 500px; padding-top: 10px; padding-left: 25px;">
                            <telerik:RadButton ID="rbRoleSave" runat="server" Text="Save" AutoPostBack="false" ToolTip="Save" Width="80px" OnClientClicked="rbRoleSave_OnClientClicked">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbRoleCancel" runat="server" Text="Cancel" AutoPostBack="false" ToolTip="Cancel" Width="80px" OnClientClicked="rbRoleCancel_OnClientClicked">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwAddService" runat="server" Modal="true" VisibleStatusbar="false"
            Behaviors="Move,Close" KeepInScreenBounds="true" Width="650" Height="150px" OnClientClose="rwAddService_OnClientClose">
            <ContentTemplate>
                <table id="tblAddService" runat="server">
                    <tr>
                        <td>
                            <asp:Label ID="lblAddService" runat="server" Text="Service:"></asp:Label>
                        </td>
                        <td style="padding-left: 5px; padding-top: 10px">
                            <telerik:RadComboBox ID="rcbPortService" Width="280px" runat="server" AppendDataBoundItems="true"
                                EnableLoadOnDemand="true" AutoPostBack="false" DropDownWidth="700px"
                                HighlightTemplatedItems="true" DataTextField="description" DataValueField="adm_serv_id"
                                OnClientTextChange="rcbPortService_OnClientTextChange"
                                OnClientItemsRequesting="rcbPortService_OnClientItemsRequesting"
                                OnClientSelectedIndexChanged="rcbPortService_OnClientSelectedIndexChanged">
                                <WebServiceSettings Method="GetPortService" Path="WidgetItems.aspx">
                                </WebServiceSettings>
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td align="left" style="width: 200px">
                                                <asp:Label ID="lblPortService" runat="server" Text="Port Service"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 400px">
                                                <asp:Label ID="lblPortDescription" runat="server" Text="Description"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                    <table>
                                        <tr>
                                            <td align="left" width="200px">
                                                #= Text#
                                            </td>
                                            <td align="left" width="400px" style="word-break:break-all;">
                                                #= Attributes.description #
                                            </td>
                                        </tr>
                                    </table>
                                </ClientItemTemplate>
                            </telerik:RadComboBox>
                            <asp:Label ID="lblrfvService" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        </td>
                        <td style="padding-top: 10px; width: 30px; padding-left: 12px">
                            <telerik:RadTextBox ID="rtbServiceDescription" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" runat="server" Width="270px" ClientEvents-OnKeyPress="RestrictEnterKey"></telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top"></td>
                        <td>
                            <asp:RequiredFieldValidator ID="rfvService" runat="server" Display="Dynamic" ControlToValidate="rcbPortService"
                                ErrorMessage="Please select service" ForeColor="Red" ValidationGroup="vgService" Style="padding-left: 5px"></asp:RequiredFieldValidator>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="3" align="center" style="width: 500px; padding-top: 10px; padding-left: 25px;">
                            <telerik:RadButton ID="rbServiceSave" runat="server" Text="Save" AutoPostBack="false" ToolTip="Save" Width="80px" OnClientClicked="rbServiceSave_OnClientClicked">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbServiceCancel" runat="server" Text="Cancel" AutoPostBack="false" ToolTip="Cancel" Width="80px" OnClientClicked="rbServiceCancel_OnClientClicked">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <asp:HiddenField ID="hfWidItemId" runat="server" />
        <asp:HiddenField ID="hfWidRoleId" runat="server" />
        <asp:HiddenField ID="hfWidServiceId" runat="server" />
        <asp:HiddenField ID="hfActId" runat="server" />
    </form>
</body>
</html>
