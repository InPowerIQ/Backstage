<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AppWidgetItems.aspx.vb" Inherits="Admin_AppWidgetItems" %>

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

        #rgAppWidgetItem_Frozen {
            display: none;
        }

        #rwAddAppWidgetItem_C, .rwTable, #rwAddRole_C, #rwAddService_C {
            height: auto !important;
        }
    </style>
</head>
<body>
    <form id="fmAppWidgetItems" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmAppWidgetItem" runat="server" EnablePageMethods="True">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpAppWidgetItem" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramWebActionConf" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="rgAPI">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="rgAPI" LoadingPanelID="ralpAppWidgetItem" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="rgItemUsages">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="rgItemUsages" LoadingPanelID="ralpAppWidgetItem" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbAppWidgetItem" runat="server">
                <script type="text/javascript">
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

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        if ($find("<%= rgAppWidgetItem.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgAppWidgetItem.ClientID %>").get_element(), "lnkAppWidgetItemShwFiltr").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgAppWidgetItem.ClientID %>").get_element(), "lnkAppWidgetItemShwFiltr").click();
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
                        if ($find("<%= rgItemUsages.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgItemUsages.ClientID %>").get_element(), "lnkItemUsgFilter").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgItemUsages.ClientID %>").get_element(), "lnkItemUsgFilter").click();
                            }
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
                        else {
                            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                                if (sender.get_text() != "" && sender.get_value() == "") {
                                    sender.requestItems("", true);
                                }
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
                        if (sender.get_id() == "rgAppWidgetItem") {
                            if ($find("<%= rgAppWidgetItem.ClientID %>") != null) {
                                var rgAppWidgetItem = $find("<%= rgAppWidgetItem.ClientID %>");
                                var scrollArea = rgAppWidgetItem.GridDataDiv;
                                var provdecidedHt = browserWinHeight - 450;
                                if (scrollArea != null) {
                                    var dataHeight = rgAppWidgetItem.get_masterTableView().get_element().clientHeight;
                                    if (provdecidedHt > dataHeight) {
                                        scrollArea.style.height = "285px";
                                        rgAppWidgetItem.GridHeaderDiv.style.marginRight = "0px";
                                        rgAppWidgetItem.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        scrollArea.style.height = "285px";
                                        rgAppWidgetItem.GridHeaderDiv.style.marginRight = "17px";
                                        rgAppWidgetItem.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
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
                                        scrollArea.style.height = "100px";
                                        rgWidgetRole.GridHeaderDiv.style.marginRight = "0px";
                                        rgWidgetRole.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        scrollArea.style.height = "100px";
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
                                        scrollArea.style.height = "100px";
                                        rgWidgetService.GridHeaderDiv.style.marginRight = "0px";
                                        rgWidgetService.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        scrollArea.style.height = "100px";
                                        rgWidgetService.GridHeaderDiv.style.marginRight = "17px";
                                        rgWidgetService.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                }
                            }
                        }
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        var scrollArea = sender.GridDataDiv;
                        if (sender.get_id() == "rgAPI" || (sender.get_id() == "rgItemUsages")) {
                            if (scrollArea != null) {
                                scrollArea.style.height = "100" + "px";
                            }
                        }
                        else if ((sender.get_id() == "rgAPIUsages")) {
                            var scrollArea = sender.GridDataDiv;
                            if (scrollArea != null) {
                                scrollArea.style.height = '100' + "px";
                            }
                        }

                    }

                    ///// Widget Items /////

                    function BindEmptyAppWidgetItem() {
                        var rgAppWidgetItem = $find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView();
                        rgAppWidgetItem.clearSelectedItems();
                        rgAppWidgetItem.set_virtualItemCount(0);
                        rgAppWidgetItem.set_dataSource(new Array());
                        rgAppWidgetItem.dataBind();
                        $find("<%= rgAppWidgetItem.ClientID%>").GridDataDiv.style.height = "25px";
                        return false;
                    }

                    function BindAppWidgetItem() {
                        $find("<%= ralpAppWidgetItem.ClientID%>").show("<%= tblMenuItems.ClientID%>");
                        var rgAppWidgetItem = $find("<%= rgAppWidgetItem.ClientID %>").get_masterTableView();
                        PageMethods.GetAppWidgetItems(rgAppWidgetItem.get_currentPageIndex().toString(), rgAppWidgetItem.get_pageSize().toString(), rgAppWidgetItem.get_sortExpressions().toString(), rgAppWidgetItem.get_filterExpressions().toList(), GetAppWidgetItemsSuccess, GetWidgetFailure);
                        return false;
                    }

                    function GetAppWidgetItemsSuccess(result) {
                        var rgAppWidgetItem = $find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgAppWidgetItem.set_virtualItemCount(result[0].RowCount);
                                rgAppWidgetItem.set_dataSource(result);
                                rgAppWidgetItem.clearSelectedItems();
                                rgAppWidgetItem.dataBind();
                                rgAppWidgetItem.get_dataItems()[0].set_selected(true);
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyAppWidgetItem();
                            BindEmptyWidgetRole();
                            BindEmptyWidgetService();
                        }
                        GridCreated($find("<%= rgAppWidgetItem.ClientID %>"), '');
                        $find("<%= ralpAppWidgetItem.ClientID%>").hide("<%= tblMenuItems.ClientID%>");
                        return false;
                    }

                    function GetWidgetFailure(result) {
                        $find("<%= ralpAppWidgetItem.ClientID%>").hide("<%= tblMenuItems.ClientID%>");
                        alert(result.get_message());
                        return false;
                    }

                    function rgAppWidgetItem_OnCommand(sender, args) {
                        var applicationName = "";
                        args.set_cancel(true);
                        var editedIndex = args.get_commandArgument();
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindAppWidgetItem();
                        }
                        else if (args.get_commandName() == "Edit") {
                            sender.clearSelectedItems();
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[editedIndex].get_element());
                            var rgAppWidgetItemValue = $find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView().get_dataItems()[editedIndex];

                            document.getElementById("<%= hfWidItemId.ClientID %>").value = rgAppWidgetItemValue.getDataKeyValue("Mob_Wid_Item_Id");
                            //var type = rgAppWidgetItemValue.getDataKeyValue("Type");
                 <%--           if ($find("<%= rcbType.ClientID%>").findItemByValue(type) != null) {
                                $find("<%= rcbType.ClientID%>").findItemByValue(type).select();
                            }--%>

                            var appname = rgAppWidgetItemValue.getDataKeyValue("App_Name");
                            if ($find("<%= rcbAppName.ClientID%>").findItemByValue(appname) != null) {
                                $find("<%= rcbAppName.ClientID%>").findItemByValue(appname).select();
                            }

                            var menuname = rgAppWidgetItemValue.getDataKeyValue("Wid_Item_Code");
                            var description = rgAppWidgetItemValue.getDataKeyValue("Description");
                            var Icon_File_Name = rgAppWidgetItemValue.getDataKeyValue("Icon_File_Name");
                            var reactAct = rgAppWidgetItemValue.getDataKeyValue("React_Native_Action");

                            var rcpTintCol = rgAppWidgetItemValue.get_dataItem()["Tint_Color"];
                            $find("<%= rcpTintCol.ClientID%>").set_selectedColor(rcpTintCol);

                            var ShowTermedEmp = rgAppWidgetItemValue.getDataKeyValue("Show_Term_Emp");
                            if (ShowTermedEmp == "Y") {
                                document.getElementById("<%= cbShowTermEmp.ClientID %>").checked = true;
                            }
                            else {
                                document.getElementById("<%= cbShowTermEmp.ClientID %>").checked = false;
                            }

                            var ShowCobraFlag = rgAppWidgetItemValue.getDataKeyValue("Show_Cobra_Flag");
                            if (ShowCobraFlag == "Y") {
                                document.getElementById("<%= cbShowCobraEmp.ClientID %>").checked = true;
                            }
                            else {
                                document.getElementById("<%= cbShowCobraEmp.ClientID %>").checked = false;
                            }

                            var RoleSpecFlag = rgAppWidgetItemValue.getDataKeyValue("Role_Specific_Flag");
                            if (RoleSpecFlag == "Y") {
                                document.getElementById("<%= cbRoleSpecific.ClientID %>").checked = true;
                            }
                            else {
                                document.getElementById("<%= cbRoleSpecific.ClientID %>").checked = false;
                            }

                            if (!Page_ClientValidate("vgAppWidgetItem")) {
                                args.set_cancel(true);
                            }

                            $find("<%= rtbCode.ClientID %>").set_value(menuname);
                            $find("<%= rtbDescription.ClientID %>").set_value(description);
                            $find("<%= rtbIconFileName.ClientID %>").set_value(Icon_File_Name);
                            $find("<%= rtbReactNativeAction.ClientID %>").set_value(reactAct);
                            $find("<%= rwAddAppWidgetItem.ClientID%>").set_title("Edit Item - " + description);
                            <%--$find("<%= rwAddAppWidgetItem.ClientID%>").set_height(document.getElementById("<%= tblAddAppWidgetItem.ClientID%>").clientHeight + 400);--%>
                            $find("<%= rwAddAppWidgetItem.ClientID%>").show();
                        }

                        else if (args.get_commandName() == "Delete") {
                            var Mob_Wid_Item_Id = $find("<%= rgAppWidgetItem.ClientID %>").get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("Mob_Wid_Item_Id");
                            if (confirm("Are you sure want to delete the description - " + sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("Description") + "?")) {
                                PageMethods.AppWidgetItemSave("DELETE", "", "", "", "", "", "", "", "", "", Mob_Wid_Item_Id, AppWidgetItemSaveSuccess, GetWidgetFailure);
                                return false;
                            }
                        }
                        return false;
                    }


                    function rgAppWidgetItem_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfWidItemId.ClientID%>").value == args.get_dataItem()["Mob_Wid_Item_Id"]) {
                            if (mode == "UPDATE") {
                                sender.get_masterTableView().selectItem(args.get_item().get_element());
                            }
                            document.getElementById("<%= hfWidItemId.ClientID%>").value = "";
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

                        var ShowCobraFlag = args.get_dataItem()["Show_Cobra_Flag"];
                        var chkShowCobraFlag = args.get_item().findElement("chkShowCobraFlag");
                        if (chkShowCobraFlag != null) {
                            if (ShowCobraFlag == "Y") {
                                chkShowCobraFlag.checked = true;
                            }
                            else {
                                chkShowCobraFlag.checked = false;
                            }
                        }

                        var RoleSpecFlag = args.get_dataItem()["Role_Specific_Flag"];
                        var chkRoleSpecFlag = args.get_item().findElement("chkRoleSpecFlag");
                        if (chkRoleSpecFlag != null) {
                            if (RoleSpecFlag == "Y") {
                                chkRoleSpecFlag.checked = true;
                            }
                            else {
                                chkRoleSpecFlag.checked = false;
                            }
                        }

                        var tint_color = args.get_dataItem()["Tint_Color"];
                        lblTintColor = args.get_item().findElement("lblTintColor");
                        if (lblTintColor != null) {
                            lblTintColor.style.backgroundColor = tint_color;

                        }

                    }

                    function rgAppWidgetItem_OnRowSelected() {
                        BindWidgetRole();
                        BindWidgetService();
                        BindAPIGrid();
                        BindItemUsagesGrid();
                    }

                    function lnkAppWidgetItemShwFiltr_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgAppWidgetItem.ClientID%>").get_element(), "lnkAppWidgetItemClrFiltr").style.display = "";
                        }
                        else {
                            $find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgAppWidgetItem.ClientID%>").get_element(), "lnkAppWidgetItemClrFiltr").style.display = "none";
                            clearFilterAppWidgetItems();
                        }
                        return false;
                    }

                    function lnkAppWidgetItemClrFiltr_OnClientClick() {
                        clearFilterAppWidgetItems();
                        return false;
                    }

                    function clearFilterAppWidgetItems() {
                        var rgAppWidgetItem = $find("<%= rgAppWidgetItem.ClientID %>");
                        var filterRow = $telerik.$(rgAppWidgetItem.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "Description").value = "";
                        $telerik.findElement(filterRow[0], "Wid_Item_Code").value = "";
                        //$telerik.findElement(filterRow[0], "Type").value = "";
                        $telerik.findElement(filterRow[0], "React_Native_Action").value = "";
                        $telerik.findElement(filterRow[0], "Icon_File_Name").value = "";
                        $telerik.findElement(filterRow[0], "App_Name").value = "";

                        var ShowTermedEmp = $telerik.findControl(filterRow[0], "rcbShowTermedEmp");
                        if (ShowTermedEmp.get_value() != "All")
                            ShowTermedEmp.findItemByText("All").select();
                        var ShowCobraFlag = $telerik.findControl(filterRow[0], "rcbShowCobraFlag");
                        if (ShowCobraFlag.get_value() != "All")
                            ShowCobraFlag.findItemByText("All").select();
                        var RoleSpecFlag = $telerik.findControl(filterRow[0], "rcbRoleSpecFlag");
                        if (RoleSpecFlag.get_value() != "All")
                            RoleSpecFlag.findItemByText("All").select();
                        rgAppWidgetItem.get_masterTableView().get_filterExpressions().clear();
                        BindAppWidgetItem();
                        return false;
                    }

                    function imgRefresh_OnClientClick() {
                        BindAppWidgetItem();
                        return false;
                    }

                    function ibAddAppWidgetItem_OnClientClick() {
                        $find("<%= rwAddAppWidgetItem.ClientID%>").show();
                        $find("<%= rwAddAppWidgetItem.ClientID%>").set_title("Add Widget Item");
                        $find("<%= rwAddAppWidgetItem.ClientID%>").set_height(document.getElementById("<%= tblAddAppWidgetItem.ClientID%>").clientHeight + 50);
                        $find("<%= rtbCode.ClientID%>").set_value("");
                        $find("<%= rtbDescription.ClientID%>").set_value("");
                        $find("<%= rtbReactNativeAction.ClientID%>").set_value("");
                        $find("<%= rtbIconFileName.ClientID%>").set_value("");
                  <%--      $find("<%= rcbType.ClientID %>").clearSelection();
                        $find("<%= rcbType.ClientID %>").set_value("");--%>
                        $find("<%= rcbAppName.ClientID %>").clearSelection();
                        $find("<%= rcbAppName.ClientID %>").set_value("");
                        $find("<%= rcpTintCol.ClientID%>").set_selectedColor("000000");
                        document.getElementById("<%= cbShowCobraEmp.ClientID %>").checked = false;
                        document.getElementById("<%= cbShowTermEmp.ClientID %>").checked = false;
                        document.getElementById("<%= cbRoleSpecific.ClientID %>").checked = false;
                        ValidatorEnable(document.getElementById("<%= rfvAppName.ClientID %>"), false);
                 <%--     ValidatorEnable(document.getElementById("<%= rfvType.ClientID %>"), false);--%>
                        ValidatorEnable(document.getElementById("<%= rfvCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvDescription.ClientID %>"), false);
                        document.getElementById("<%= hfWidItemId.ClientID%>").value = "";
                        return false;
                    }

                    <%--function rcbType_OnClientSelectedIndexChanged(sender, args) {
                        ValidatorEnable(document.getElementById("<%= rfvAppName.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvType.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvDescription.ClientID %>"), false);
                        $find("<%= rtbCode.ClientID%>").set_value("");
                        $find("<%= rtbDescription.ClientID%>").set_value("");
                        $find("<%= rtbReactNativeAction.ClientID%>").set_value("");
                        $find("<%= rtbIconFileName.ClientID%>").set_value("");
                        var rcbtype = sender.get_text();                      
                    }--%>

                    function rbItemSave_OnClientClicking(sender, args) {
                      <%--  var rcbType = $find("<%= rcbType.ClientID %>").get_value();--%>
                        var rcbAppName = $find("<%= rcbAppName.ClientID %>").get_value();
                        ValidatorEnable(document.getElementById("<%= rfvAppName.ClientID %>"), true);
                    <%--    ValidatorEnable(document.getElementById("<%= rfvType.ClientID %>"), true);--%>
                        ValidatorEnable(document.getElementById("<%= rfvCode.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvDescription.ClientID %>"), true);

                        if (!Page_ClientValidate("vgAppWidgetItem")) {
                            args.set_cancel(true);
                        }
                        else {
                            var Mob_Wid_Item_Id = document.getElementById("<%= hfWidItemId.ClientID %>").value;
                            var rtbCode = $find("<%= rtbCode.ClientID%>").get_value().trim();
                            var rtbDescription = $find("<%= rtbDescription.ClientID%>").get_value().trim();
                            var rtbReactNativeAction = $find("<%= rtbReactNativeAction.ClientID%>").get_value();
                            var rtbIconFileName = $find("<%= rtbIconFileName.ClientID%>").get_value();
                            var rcpTintCol = $find("<%= rcpTintCol.ClientID%>").get_selectedColor();
                            var cbShowCobraEmp = (document.getElementById("<%= cbShowCobraEmp.ClientID%>").checked == true) ? "Y" : "N";
                            var cbShowTermEmp = (document.getElementById("<%= cbShowTermEmp.ClientID%>").checked == true) ? "Y" : "N";
                            var cbRoleSpecific = (document.getElementById("<%= cbRoleSpecific.ClientID%>").checked == true) ? "Y" : "N";
                            $find("<%= ralpAppWidgetItem.ClientID%>").show("<%= tblMenuItems.ClientID%>");
                            if (Mob_Wid_Item_Id == "")
                                mode = "INSERT";
                            else
                                mode = "UPDATE";
                            PageMethods.AppWidgetItemSave(mode, rcbAppName, rtbCode, rtbDescription, rtbIconFileName, rtbReactNativeAction,
                                cbShowCobraEmp, cbShowTermEmp, rcpTintCol, cbRoleSpecific, Mob_Wid_Item_Id, AppWidgetItemSaveSuccess, GetWidgetFailure);
                            return false;
                        }
                    }

                    function AppWidgetItemSaveSuccess(result) {
                        $find("<%= ralpAppWidgetItem.ClientID%>").hide("<%= tblMenuItems.ClientID%>");
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfWidItemId.ClientID%>").value = result.split("|")[1];
                            $find("<%= rwAddAppWidgetItem.ClientID%>").close();
                            BindAppWidgetItem();
                        }
                        else {
                            alert(result);
                        }
                        return false;
                    }

                    function rbItemCancel_OnClientClicked() {
                        $find("<%= rwAddAppWidgetItem.ClientID%>").close();
                    }

                    function rwAddAppWidgetItem_OnClientClose() {
                        $find("<%= rtbCode.ClientID%>").set_value("");
                        $find("<%= rtbDescription.ClientID%>").set_value("");
                        $find("<%= rtbReactNativeAction.ClientID%>").set_value("");
                        $find("<%= rtbIconFileName.ClientID%>").set_value("");
                      <%--  $find("<%= rcbType.ClientID %>").clearSelection();
                        $find("<%= rcbType.ClientID %>").set_value("");
                        $find("<%= rcbType.ClientID %>").hideDropDown();--%>
                        document.getElementById("<%= cbShowCobraEmp.ClientID %>").checked = false;
                        document.getElementById("<%= cbShowTermEmp.ClientID %>").checked = false;
                        document.getElementById("<%= cbRoleSpecific.ClientID %>").checked = false;
                        ValidatorEnable(document.getElementById("<%= rfvAppName.ClientID %>"), false);
                 <%--       ValidatorEnable(document.getElementById("<%= rfvType.ClientID %>"), false);--%>
                        ValidatorEnable(document.getElementById("<%= rfvCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvDescription.ClientID %>"), false);
                        $find("<%= rwAddAppWidgetItem.ClientID %>").close();
                    }

                    function rcbApp_OnClientSelectedIndexChanging(sender, args) {
                        document.getElementById("<%=hfAppName.ClientID%>").value = args.get_item().get_value();
                        return false;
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
                        $find("<%= ralpAppWidgetItem.ClientID%>").show("<%= tblMenuItems.ClientID%>");
                        var Mob_Wid_Item_ID = "";
                        var rgWidgetRole = $find("<%= rgWidgetRole.ClientID%>").get_masterTableView();
                        var rgAppWidgetItem = $find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView();
                        if (rgAppWidgetItem.get_dataItems().length > 0) {
                            Mob_Wid_Item_ID = rgAppWidgetItem.get_selectedItems()[0].getDataKeyValue("Mob_Wid_Item_Id");
                        }
                        PageMethods.GetWidgetRoles(Mob_Wid_Item_ID, rgWidgetRole.get_currentPageIndex().toString(), rgWidgetRole.get_pageSize().toString(), rgWidgetRole.get_sortExpressions().toString(), rgWidgetRole.get_filterExpressions().toList(), GetWidgetRolesSuccess, GetWidgetFailure);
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
                        $find("<%= ralpAppWidgetItem.ClientID%>").hide("<%= tblMenuItems.ClientID%>");
                        return false;
                    }

                    function rgWidgetRole_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindWidgetRole();
                        }
                        else if (args.get_commandName() == "Delete") {
                            var Mob_Wid_Item_Role_Id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Mob_Wid_Item_Role_Id");
                            if (confirm("Are you sure want to delete the role - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Port_Role") + "?")) {
                                PageMethods.WidgetRoleSave("DELETE", "", "", Mob_Wid_Item_Role_Id, WidgetRoleSaveSuccess, GetWidgetFailure);
                            }
                        }
                        return false;
                    }

                    function rgWidgetRole_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfWidRoleId.ClientID%>").value == args.get_dataItem()["Mob_Wid_Item_Role_Id"]) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                            document.getElementById("<%= hfWidRoleId.ClientID%>").value = "";
                        }
                    }

                    function lnkWidgetRoleShwFiltr_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            if ($find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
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
                        if ($find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select an item");
                            return false;
                        }
                        else {
                            BindWidgetRole();
                        }
                        return false;
                    }

                    function ibAddRole_OnClientClick() {
                        if ($find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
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
                            $find("<%= ralpAppWidgetItem.ClientID%>").show("<%= tblMenuItems.ClientID%>");
                            var Mob_Widget_Item_Id = $find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("Mob_Wid_Item_Id");
                            var rcbPortRole = $find("<%= rcbPortRole.ClientID%>").get_value();
                            PageMethods.WidgetRoleSave("INSERT", rcbPortRole, Mob_Widget_Item_Id, "", WidgetRoleSaveSuccess, GetWidgetFailure);
                        }
                    }

                    function WidgetRoleSaveSuccess(result) {
                        $find("<%= ralpAppWidgetItem.ClientID%>").hide("<%= tblMenuItems.ClientID%>");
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
                        $find("<%= ralpAppWidgetItem.ClientID%>").show("<%= tblMenuItems.ClientID%>");
                        var Mob_Wid_Item_ID = "";
                        var rgWidgetService = $find("<%= rgWidgetService.ClientID %>").get_masterTableView();
                        var rgAppWidgetItem = $find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView();
                        if (rgAppWidgetItem.get_dataItems().length > 0) {
                            Mob_Wid_Item_ID = rgAppWidgetItem.get_selectedItems()[0].getDataKeyValue("Mob_Wid_Item_Id");
                        }
                        PageMethods.GetWidgetService(Mob_Wid_Item_ID, rgWidgetService.get_currentPageIndex().toString(), rgWidgetService.get_pageSize().toString(), rgWidgetService.get_sortExpressions().toString(), rgWidgetService.get_filterExpressions().toList(), GetWidgetServiceSuccess, GetWidgetFailure);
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
                        $find("<%= ralpAppWidgetItem.ClientID%>").hide("<%= tblMenuItems.ClientID%>");
                        return false;
                    }

                    function rgWidgetService_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindWidgetService();
                        }
                        else if (args.get_commandName() == "Delete") {
                            var Mob_Wid_Item_Ser_Id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Mob_Wid_Item_Ser_Id");
                            if (confirm("Are you sure want to delete the service - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Adm_Serv_Code") + "?")) {
                                PageMethods.WidgetServiceSave("DELETE", "", "", Mob_Wid_Item_Ser_Id, WidgetServiceSaveSuccess, GetWidgetFailure);
                            }
                        }
                        return false;
                    }

                    function rgWidgetService_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfWidServiceId.ClientID%>").value == args.get_dataItem()["Mob_Wid_Item_Ser_Id"]) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                            document.getElementById("<%= hfWidServiceId.ClientID%>").value = "";
                        }
                    }

                    function imgRefreshService_OnClientClick() {
                        if ($find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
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
                            if ($find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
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
                        if ($find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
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
                            $find("<%= ralpAppWidgetItem.ClientID%>").show("<%= tblMenuItems.ClientID%>");
                            var rcbPortService = $find("<%= rcbPortService.ClientID%>").get_value();
                            var Mob_Widget_Item_Id = $find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("Mob_Wid_Item_Id");
                            PageMethods.WidgetServiceSave("INSERT", rcbPortService, Mob_Widget_Item_Id, "", WidgetServiceSaveSuccess, GetWidgetFailure);
                        }
                    }

                    function WidgetServiceSaveSuccess(result) {
                        $find("<%= ralpAppWidgetItem.ClientID%>").hide("<%= tblMenuItems.ClientID%>");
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

                    ///// Widget API usage /////
                    function BindEmptyAPIGrid() {
                        var rgAPI = $find("<%= rgAPI.ClientID %>").get_masterTableView();
                        rgAPI.set_virtualItemCount(0);
                        rgAPI.set_dataSource(new Array());
                        rgAPI.dataBind();
                        GridCreated($find("<%= rgAPI.ClientID%>"), '');
                        return false;
                    }

                    function BindAPIGrid() {
                        var masterTableView = $find("<%= rgAPI.ClientID %>").get_masterTableView();
                        $find("<%=ralpAppWidgetItem.ClientID %>").show("<%= rgAPI.ClientID %>");
                        var rgItems = $find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView();
                        if (rgItems.get_dataItems().length > 0) {
                            rgWidItemID = rgItems.get_selectedItems(0)[0].getDataKeyValue("Mob_Wid_Item_Id");
                            document.getElementById("<%=hfWidItemId.ClientID %>").value = rgWidItemID;
                        }
                        PageMethods.GetAPIDtls(rgWidItemID, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetApiDtlsSuccess, GetWidgetFailure);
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
                                $find("<%=ralpAppWidgetItem.ClientID %>").hide("<%= rgAPI.ClientID %>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyAPIGrid();
                            $find("<%=ralpAppWidgetItem.ClientID %>").hide("<%= rgAPI.ClientID %>");
                            return false;
                        }
                        $find("<%=ralpAppWidgetItem.ClientID %>").hide("<%= rgAPI.ClientID %>");
                    }

                    function rgAPI_OnCommand(sender, args) {
                        rgAPI = $find("<%= rgAPI.ClientID %>").get_masterTableView();

                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindAPIGrid();
                        }
                        if (args.get_commandName() == "Delete") {
                            if (confirm("Are you sure you want to delete this API Usage - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("application_name") + "/" + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("controller_name") + "/" + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("action_name") + "?")) {
                                var Result = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("mob_api_usg_id");
                                PageMethods.ManageAPIUsages("", "DELETE", Result, ManageAPIUsagesSuccess, GetWidgetFailure);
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
                        <%--var getlen = $find("<%= rgAppWidgetItem.ClientID %>").get_masterTableView().get_dataItems().length;
                        if (getlen == 0) {
                            alert("Please Add Action.");
                            return false;
                        }
                        else {
                            $find("<%= rwAPI.ClientID %>").set_title("Add API - " + applicationName + " / " + ItemName + " / " + actionName)
                            $find("<%= rwAPI.ClientID %>").show();
                            BindAPIUsagesGrid();
                            return false;
                        }--%>
                        $find("<%= rwAPI.ClientID %>").set_title("Add API");
                        $find("<%= rwAPI.ClientID %>").show();
                        BindAPIUsagesGrid();
                        return false;
                    }

                    function rgAPIUsages_OnCommand(sender, args) {
                        rgAPIUsages = $find("<%= rgAPIUsages.ClientID %>").get_masterTableView();
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindAPIUsagesGrid();
                        }
                    }

                    ///API usage Rad Window
                    function BindEmptyAPIUsagesGrid() {
                        var rgAPIUsages = $find("<%= rgAPIUsages.ClientID %>").get_masterTableView();
                        rgAPIUsages.set_virtualItemCount(0);
                        rgAPIUsages.set_dataSource(new Array());
                        rgAPIUsages.dataBind();
                        GridCreated($find("<%= rgAPIUsages.ClientID%>"), '');
                        console.log('test');
                        return false;
                    }

                    function BindAPIUsagesGrid(sender) {
                        var masterTableView = $find("<%= rgAPIUsages.ClientID %>").get_masterTableView();
                        removeSelAPI = false;
                        $find("<%= ralpAppWidgetItem.ClientID%>").show("<%= tblMenuItems.ClientID%>");
                        var rgAppWidgetItem = $find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView();
                        if (rgAppWidgetItem.get_dataItems().length > 0) {
                            rgWidItemID = rgAppWidgetItem.get_selectedItems(0)[0].getDataKeyValue("Mob_Wid_Item_Id");
                            document.getElementById("<%=hfWidItemId.ClientID %>").value = rgWidItemID;
                        }
                        PageMethods.GetAPI(rgWidItemID, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetApiSuccess, GetWidgetFailure);
                        return false;
                    }

                    function GetApiSuccess(result) {
                        var rgAPIUsages = $find("<%= rgAPiUsages.ClientID %>").get_masterTableView();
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
                                        if (rlbApi.findItemByValue(rgAPIUsages.get_dataItems()[dataItem].get_dataItem().Mob_Wid_Item_Id) != null) {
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
                        $find("<%= ralpAppWidgetItem.ClientID%>").hide("<%= tblMenuItems.ClientID%>");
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
                            var rlbApi = $find("<%= rlbApi.ClientID %>");
                            var rlbApiCount = rlbApi.get_items().get_count();
                            for (listItemIndex = 0; listItemIndex < rlbApiCount; listItemIndex++) {
                                var item = rlbApi.getItem(listItemIndex);
                                ApiXMLForm(item.get_value(), document.getElementById("<%= hfWidItemId.ClientID%>").value);
                            }
                            PageMethods.ManageAPIUsages("<MobApiusages>" + APIXML + "</MobApiusages>", "INSERT", "", ManageAPIUsagesSuccess, GetWidgetFailure);
                        }
                    }

                    function ApiXMLForm(api_act_id, Mob_Wid_Item_Id) {
                        APIXML = APIXML + "<MobApiUsg> <MobApiUsgID></MobApiUsgID>";
                        APIXML = APIXML + "<MobApiUsgApiactID>" + api_act_id + "</MobApiUsgApiactID>";
                        APIXML = APIXML + "<MobApiUsgMobWidItemID>" + Mob_Wid_Item_Id + "</MobApiUsgMobWidItemID></MobApiUsg>";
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
                       <%-- $find("<%=ralpAppWidgetItem.ClientID %>").hide("<%= rgAPI.ClientID %>");--%>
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

                    //Item Usage
                    function BindEmptyItemUsagesGrid() {
                        var rgItemUsages = $find("<%= rgItemUsages.ClientID %>").get_masterTableView();
                        rgItemUsages.clearSelectedItems();
                        rgItemUsages.set_virtualItemCount(0);
                        rgItemUsages.set_dataSource(new Array());
                        rgItemUsages.dataBind();
                        GridCreated($find("<%= rgItemUsages.ClientID%>"), '');
                        return false;
                    }

                    function BindItemUsagesGrid(sender, args) {
                        var masterTableView = $find("<%= rgItemUsages.ClientID %>").get_masterTableView();
                        //need to update when query binded(.show)
                        $find("<%=ralpAppWidgetItem.ClientID %>").hide("<%= rgItemUsages.ClientID %>");
                        var rgAppWidgetItem = $find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView();
                        if (rgAppWidgetItem.get_dataItems().length > 0) {
                            contID = rgAppWidgetItem.get_selectedItems(0)[0].getDataKeyValue("Mob_Wid_Item_Id");
                            document.getElementById("<%=hfWidItemId.ClientID %>").value = contID;
                        }
                        PageMethods.GetItemUsages(contID, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetItemUsgesNameSuccess, GetWidgetFailure);
                        return false;
                    }

                    function GetItemUsgesNameSuccess(result) {
                        var rgItemUsages = $find("<%= rgItemUsages.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgItemUsages.set_dataSource(result);
                                rgItemUsages.set_virtualItemCount(result[0].RowCount);
                                rgItemUsages.clearSelectedItems();
                                rgItemUsages.dataBind();
                                GridCreated($find("<%= rgItemUsages.ClientID%>"), '');
                                rgItemUsages.get_dataItems()[0].set_selected(true);
                            }
                            else {
                                $find("<%=ralpAppWidgetItem.ClientID %>").hide("<%= rgItemUsages.ClientID %>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyItemUsagesGrid();
                            $find("<%=ralpAppWidgetItem.ClientID %>").hide("<%= rgItemUsages.ClientID %>");
                            return false;
                        }
                        $find("<%=ralpAppWidgetItem.ClientID %>").hide("<%= rgItemUsages.ClientID %>");
                        return false;
                    }

                    function lnkItemUsgFilter_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgItemUsages.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgItemUsages.ClientID%>").get_element(), "lnkClearItemUsgFilter").style.display = "";
                        }
                        else {
                            $find("<%= rgItemUsages.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgItemUsages.ClientID%>").get_element(), "lnkClearItemUsgFilter").style.display = "none";
                            clearFilterCntrlrUsg();
                        }
                        return false;
                    }

                    function lnkClearItemUsgFilter_OnClientClick(sender) {
                        clearFilterCntrlrUsg();
                        return false;
                    }

                    function clearFilterCntrlrUsg() {
                        var rgItemUsages = $find("<%= rgItemUsages.ClientID %>");
                        var filterRow = $telerik.$(rgItemUsages.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "wid_item_code").value = "";
                        rgItemUsages.get_masterTableView().get_filterExpressions().clear();
                        if (document.getElementById("<%= hfWidItemId.ClientID %>").value != "") {
                            BindItemUsagesGrid();
                        }
                        return false;
                    }

                    function imgRefItemUsgGrid_OnClientClick(sender) {
                        BindItemUsagesGrid();
                        return false;
                    }

                    function rgItemUsages_OnCommand(sender, args) {
                        var rgItemUsages = $find("<%= rgItemUsages.ClientID %>").get_masterTableView();
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindItemUsagesGrid();
                        }

                        if (args.get_commandName() == "Edit") {
                            $find("<%= rwItemUsage.ClientID %>").set_title("Edit Item Usage")
                            var editedIndex = args.get_commandArgument();
                            sender.clearSelectedItems();
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[editedIndex].get_element());
                            var ItemUsgName = $find("rgItemUsages").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["wid_item_code"];
                            if (ItemUsgName != null) {
                                var rcbItemUsageName = $find("<%=rcbItemUsageName.ClientID %>");
                                rcbItemUsageName.set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wid_item_code"));
                            } else {
                                var rcbItemUsageName = $find("<%=rcbItemUsageName.ClientID %>");
                                rcbItemUsageName.set_text("");
                                rcbItemUsageName.set_value("");
                            }

                            $find("<%= rwItemUsage.ClientID %>").show();
                            document.getElementById("<%= hfActionMode.ClientID %>").value = $find("rgItemUsages").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["mob_wid_usg_id"];
                        }

                        if (args.get_commandName() == "Delete") {
                            if (confirm("Are you sure you want to delete this Item Usage- " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wid_item_code") + "?")) {
                                PageMethods.InsertUpdDelControllerUsage(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("mob_wid_usg_id"), "", "", "DELETE", InsertUpdDelItemUsageSuccess, GetWidgetFailure);
                            }
                        }
                    }

                    function InsertUpdDelItemUsageSuccess(result) {
                        $find("<%=ralpAppWidgetItem.ClientID %>").hide("<%= rgItemUsages.ClientID %>");
                        if (result.split("|")[0] == "SUCCESS") {
                            $find("<%= rwItemUsage.ClientID %>").close();
                            BindItemUsagesGrid();
                            return false;
                        }
                        else {
                            alert(result);
                        }

                    }

                    function ibAddNewItemUsages_OnClientClick(sender) {
                        document.getElementById("<%= hfActionMode.ClientID %>").value = "";
                        $find("<%= rcbItemUsageName.ClientID %>").set_value("");
                        $find("<%= rcbItemUsageName.ClientID %>").clearSelection();
                        ValidatorEnable(document.getElementById("<%= rfvItemUsageName.ClientID %>"), false);
                        $find("<%= rwItemUsage.ClientID %>").set_title("Add Item Usage");
                        $find("<%= rwItemUsage.ClientID %>").show();
                        return false;
                    }

                    function rcbItemUsageName_OnClientItemsRequesting(sender, args) {
                        document.getElementById("<%= hfItemUsgID.ClientID %>").value = "";
                        <%--args.get_context()["ApptID"] = document.getElementById("<%= hfAppID.ClientID%>").value;--%>
                        args.get_context()["Mob_Wid_Item_Id"] = document.getElementById("<%= hfWidItemId.ClientID%>").value;
                        console.log(document.getElementById("<%= hfWidItemId.ClientID%>").value)
                        return false;
                    }

                    function rcbItemUsageName_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            document.getElementById("<%= hfItemUsgID.ClientID %>").value = sender.get_value();
                            var ItemUsg = sender.get_value();
                           <%-- $find("<%= rcbItemDesc.ClientID %>").set_value(ItemUsg);--%>
                        }
                    }

                    function rbItemUsgSave_OnClientClick() {
                        var mode = "";
                        var ItemUsgId;
                       <%-- var applID = document.getElementById("<%= hfAppID.ClientID%>").value;--%>
                        var calledContid = $find("<%= rcbItemUsageName.ClientID %>").get_value();
                        var rgAppWidgetItem = $find("<%= rgAppWidgetItem.ClientID%>").get_masterTableView();
                        var callingContId = rgAppWidgetItem.get_selectedItems(0)[0].getDataKeyValue("Mob_Wid_Item_Id");

                        ValidatorEnable(document.getElementById("<%= rfvItemUsageName.ClientID %>"), true);
                        if (!Page_ClientValidate("vgItemUsg")) {
                            return false;
                        }
                        else {
                            if (document.getElementById("<%= hfActionMode.ClientID %>").value == "") {
                                mode = "INSERT";
                                ItemUsgId = "";
                            }
                            else {
                                mode = "UPDATE";
                                ItemUsgId = document.getElementById("<%= hfActionMode.ClientID %>").value;
                            }
                            PageMethods.InsertUpdDelControllerUsage(ItemUsgId, callingContId, calledContid, mode, InsertUpdDelItemUsageSuccess, GetWidgetFailure);
                            $find("<%= ralpAppWidgetItem.ClientID %>").show("<%=rgItemUsages.ClientID %>");
                            return false;
                        }
                    }

                    function rbItemUsgCancel_OnClientClick() {
                        $find("<%= rwItemUsage.ClientID %>").close();
                    }

                    function rwItemUsage_OnClientClose() {
                        $find("<%= rcbItemUsageName.ClientID%>").clearSelection();
                        $find("<%= rcbItemUsageName.ClientID%>").clearItems();
                        ValidatorEnable(document.getElementById("<%= rfvItemUsageName.ClientID %>"), false);

                    }

                </script>
            </telerik:RadScriptBlock>
        </div>
        <table id="tblMenuItems" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td colspan="2">
                    <div>
                        <telerik:RadGrid ID="rgAppWidgetItem" runat="server" PagerStyle-AlwaysVisible="True" AllowSorting="True"
                            AllowFilteringByColumn="true" AllowPaging="true" PageSize="50" GridLines="None">
                            <ClientSettings EnablePostBackOnRowClick="false">
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" FrozenColumnsCount="3" UseStaticHeaders="True" />
                                <ClientEvents OnGridCreated="GridCreated" OnCommand="rgAppWidgetItem_OnCommand"
                                    OnRowDataBound="rgAppWidgetItem_OnRowDataBound" OnRowSelected="rgAppWidgetItem_OnRowSelected" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="Mob_Wid_Item_Id, Wid_Item_Code, Description, 
                                       React_Native_Action,Show_Cobra_Flag, Role_Specific_Flag, Show_Term_Emp, Icon_File_Name,
                                        Tint_Color,App_Name,act_id"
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
                                                <asp:ImageButton ID="ibAddAppWidgetItem" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Widget Item" OnClientClick="return ibAddAppWidgetItem_OnClientClick (this)" />
                                            </td>
                                            <td style="white-space: nowrap; vertical-align: top;">
                                                <asp:LinkButton ID="lbAddAppWidgetItem" runat="server"
                                                    Text="Add Widget Item" OnClientClick="return ibAddAppWidgetItem_OnClientClick (this)"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; vertical-align: top; width: 70px;">
                                                <asp:LinkButton ID="lnkAppWidgetItemClrFiltr" runat="server" Text="Clear Filter"
                                                    OnClientClick="return lnkAppWidgetItemClrFiltr_OnClientClick(this)"
                                                    CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; vertical-align: top; width: 63px;">
                                                <asp:LinkButton ID="lnkAppWidgetItemShwFiltr" runat="server" Text="Hide Filter"
                                                    OnClientClick="return lnkAppWidgetItemShwFiltr_OnClientClick(this)"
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
                                    <telerik:GridBoundColumn DataField="App_Name"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                        HeaderText="App Name" SortExpression="App_Name" UniqueName="App_Name">
                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="Wid_Item_Code"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                        HeaderText="Code" SortExpression="Wid_Item_Code" UniqueName="Wid_Item_Code">
                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="Description"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                        HeaderText="Description" SortExpression="Description"
                                        UniqueName="Description">
                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <%--     <telerik:GridBoundColumn DataField="Type"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                        HeaderText="Type" SortExpression="Type"
                                        UniqueName="Type">
                                        <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>--%>
                                    <telerik:GridBoundColumn DataField="React_Native_Action" SortExpression="React_Native_Action"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                        HeaderText="Menu Action" UniqueName="React_Native_Action">
                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="Icon_File_Name"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                        HeaderText="Icon Name" SortExpression="Icon_File_Name"
                                        UniqueName="Icon_File_Name">
                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="Tint_Color" SortExpression="Tint_Color"
                                        HeaderText="Tint Color" AllowFiltering="false"
                                        UniqueName="Tint_Color">
                                        <HeaderStyle Width="50px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemTemplate>
                                            <asp:Label ID="lblTintColor" runat="server" Text="&nbsp;" Width="15px" SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle Width="50px" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="Show to Termed Emp?" DataField="Show_Term_Emp"
                                        SortExpression="Show_Term_Emp" AutoPostBackOnFilter="true" UniqueName="Show_Term_Emp"
                                        FilterControlAltText="Filter Show_Term_Emp column">
                                        <HeaderStyle Width="85px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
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

                                    <telerik:GridTemplateColumn HeaderText="Show to Cobra?" DataField="Show_Cobra_Flag"
                                        SortExpression="Show_Cobra_Flag" AutoPostBackOnFilter="true" UniqueName="Show_Cobra_Flag"
                                        FilterControlAltText="Filter Show_Cobra_Flag column">
                                        <HeaderStyle Width="85px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemStyle Width="85px" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkShowCobraFlag" runat="server" Enabled="false" />
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox runat="server" ID="rcbShowCobraFlag" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Show_Cobra_Flag").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbShow_Cobra_Flag_SelectedIndexChanged" Width="80%"
                                                Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbShowCobraFlag" runat="server">
                                                <script type="text/javascript">
                                                    function rcbShow_Cobra_Flag_SelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("Show_Cobra_Flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("Show_Cobra_Flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                    </telerik:GridTemplateColumn>

                                    <telerik:GridTemplateColumn HeaderText="Role Specified?" DataField="Role_Specific_Flag"
                                        SortExpression="Role_Specific_Flag" AutoPostBackOnFilter="true" UniqueName="Role_Specific_Flag"
                                        FilterControlAltText="Filter Role_Specific_Flag column">
                                        <HeaderStyle Width="85px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemStyle Width="85px" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkRoleSpecFlag" runat="server" Enabled="false" />
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox runat="server" ID="rcbRoleSpecFlag" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Role_Specific_Flag").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbRole_Specific_Flag_SelectedIndexChanged" Width="80%"
                                                Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbRoleSpecFlag" runat="server">
                                                <script type="text/javascript">
                                                    function rcbRole_Specific_Flag_SelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("Role_Specific_Flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("Role_Specific_Flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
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
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="Mob_Wid_Item_Id" ClientDataKeyNames="Mob_Wid_Item_Id, Port_Role, Description,Mob_Wid_Item_Role_Id"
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
                                        <td style="white-space: nowrap; vertical-align: top;">
                                            <asp:LinkButton ID="lbAddRole" runat="server"
                                                Text="Add Role" OnClientClick="return ibAddRole_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; vertical-align: top; width: 70px;">
                                            <asp:LinkButton ID="lnkWidgetRoleClrFiltr" runat="server" Text="Clear Filter"
                                                OnClientClick="return lnkWidgetRoleClrFiltr_OnClientClick(this)"
                                                CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; vertical-align: top; width: 63px;">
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
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="90%"
                                    HeaderText="Port Role" FilterControlAltText="Filter Port_Role column "
                                    UniqueName="Port_Role">
                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Description" FilterControlWidth="90%"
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
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="Mob_Wid_Item_Id" ClientDataKeyNames="Mob_Wid_Item_Id, Adm_Serv_Code, Description, Mob_Wid_Item_Ser_Id"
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
                                        <td style="white-space: nowrap; vertical-align: top;">
                                            <asp:LinkButton ID="lbAddService" runat="server"
                                                Text="Add Service" OnClientClick="return ibAddService_OnClientClick (this)"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; vertical-align: top; width: 70px;">
                                            <asp:LinkButton ID="lnkWidgetServiceClrFiltr" runat="server" Text="Clear Filter"
                                                OnClientClick="return lnkWidgetServiceClrFiltr_OnClientClick(this)"
                                                CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; vertical-align: top; width: 63px;">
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
                                    HeaderText="Service" FilterControlWidth="90%"
                                    UniqueName="Adm_Serv_Code">
                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Description"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    HeaderText="Description" SortExpression="Description" FilterControlWidth="90%"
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
            <tr align="left">

                <td>
                    <asp:Label ID="Label1" runat="server" Text="Item Usages"></asp:Label>
                    <telerik:RadGrid ID="rgItemUsages" runat="server" AllowMultiColumnSorting="true" GridLines="None" AutoGenerateColumns="false"
                        GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true" Width="100%" AllowSorting="true" PageSize="3" AllowPaging="true">
                        <PagerStyle AlwaysVisible="true" />
                        <ValidationSettings ValidationGroup="ValidateMenu"></ValidationSettings>
                        <ClientSettings Selecting-AllowRowSelect="true">
                            <ClientEvents OnGridCreated="GridCreated" OnCommand="rgItemUsages_OnCommand" />
                            <Scrolling AllowScroll="true" SaveScrollPosition="true" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                            ClientDataKeyNames="mob_wid_usg_id, wid_item_code" DataKeyNames="mob_wid_usg_id, wid_item_code" TableLayout="Fixed">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display
                                </center>
                            </NoRecordsTemplate>
                            <CommandItemTemplate>
                                <table id="tblItemUsg" runat="server" width="100%">
                                    <tr>
                                        <td runat="server" style="width: 20px">
                                            <asp:ImageButton ID="ibAddNewItemUsage" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add New Item Usage" OnClientClick="return ibAddNewItemUsages_OnClientClick(this);"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lbAddNewItemUsage" runat="server" Text="Add Item Usage" ToolTip="Add New Item Usage"
                                                SkinID="NoBold" OnClientClick="return ibAddNewItemUsages_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearItemUsgFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkClearItemUsgFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkItemUsgFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkItemUsgFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 20px">
                                            <asp:ImageButton ID="imgRefItemUsgGrid" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                OnClientClick="return imgRefItemUsgGrid_OnClientClick(this);" Width="18px" Height="18px" ToolTip="Refresh" />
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
                                <telerik:GridBoundColumn HeaderText="Item Name" DataField="wid_item_code" UniqueName="wid_item_code"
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
                </td>

                <td>
                    <asp:Label ID="lblAPIUsage" runat="server" Text="API Usages"></asp:Label>
                    <telerik:RadGrid ID="rgAPI" runat="server" AllowMultiColumnSorting="true" GridLines="None" AutoGenerateColumns="false"
                        GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true" Width="100%" AllowSorting="true" PageSize="3" AllowPaging="true">
                        <PagerStyle AlwaysVisible="true" />
                        <ValidationSettings ValidationGroup="ValidateMenu"></ValidationSettings>
                        <ClientSettings Selecting-AllowRowSelect="true">
                            <ClientEvents OnGridCreated="GridCreated" OnCommand="rgAPI_OnCommand" />
                            <Scrolling AllowScroll="true" SaveScrollPosition="true" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                            ClientDataKeyNames="application_name, controller_name, action_name, mob_api_usg_id, mvc_act_id, api_act_id" DataKeyNames="application_name, controller_name, action_name, mob_api_usg_id, mvc_act_id, api_act_id"
                            TableLayout="Fixed">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display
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
                                                Text="Add API Usages" ToolTip="Add New API" SkinID="NoBold" OnClientClick="return ibAddNewAPI_OnClientClick(this)"></asp:LinkButton>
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
                </td>

            </tr>
        </table>
        <telerik:RadWindow ID="rwAddAppWidgetItem" runat="server" Behaviors="Move,close" Modal="true"
            VisibleStatusbar="false" Width="450px" Height="350px" KeepInScreenBounds="true" OnClientClose="rwAddAppWidgetItem_OnClientClose">
            <ContentTemplate>
                <table id="tblAddAppWidgetItem" runat="server" style="padding-top: 5px; padding-left: 13px; padding-bottom: 5px">
                    <tr>
                        <td>
                            <table id="tblCodeDesAction" runat="server">
                                <tr>
                                    <td valign="top" style="width: 104px;">
                                        <asp:Label ID="lblAppName" runat="server" Text="App Name : ">
                                        </asp:Label>
                                    </td>
                                    <td valign="top" style="padding-left: 25px;">
                                        <telerik:RadComboBox ID="rcbAppName" runat="server" Width="250px" TabIndex="1" EmptyMessage="Select App Name"
                                            OnClientKeyPressing="OnClientKeyPressing" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            OnClientSelectedIndexChanging="rcbApp_OnClientSelectedIndexChanging">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="KONGIQ" Value="KONGIQ" />
                                                <telerik:RadComboBoxItem Text="KONGIQ_ADMIN" Value="KONGIQ_ADMIN" />
                                                <telerik:RadComboBoxItem Text="MyORCHR" Value="MYORCHR" />
                                                <telerik:RadComboBoxItem Text="ORCHR_ADMIN" Value="ORCHR_ADMIN" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblAppNameMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAppName" runat="server" ControlToValidate="rcbAppName" EnableClientScript="true"
                                            ErrorMessage="Please select the app name" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAppWidgetItem"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <%-- <tr>
                                    <td valign="top" style="padding-left: 2px; width: 104px">
                                        <asp:Label ID="lblType" runat="server" Text="Type:"></asp:Label>
                                    </td>
                                    <td valign="top" style="padding-left: 25px;">
                                        <telerik:RadComboBox ID="rcbType" runat="server" Width="250px" TabIndex="2" EmptyMessage="Select Type" 
                                            OnClientSelectedIndexChanged="rcbType_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="LINK" Value="LINK" />
                                                <telerik:RadComboBoxItem Text="CONDITIONAL_LINK" Value="CONDITIONAL_LINK" />
                                                 <telerik:RadComboBoxItem Text="STATIC" Value="STATIC" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvType" runat="server" ControlToValidate="rcbType" EnableClientScript="true"
                                            ErrorMessage="Please select type" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAppWidgetItem"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>--%>
                                <tr>
                                    <td valign="top" style="padding-left: 2px; width: 104px">
                                        <asp:Label ID="lblCode" runat="server" Text="Code:"></asp:Label>
                                    </td>
                                    <td valign="top" style="padding-left: 25px;">
                                        <telerik:RadTextBox ID="rtbCode" runat="server" Width="250px" MaxLength="40" TabIndex="3"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase;">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode" EnableClientScript="true"
                                            ErrorMessage="Please enter the code" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAppWidgetItem"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr>
                                    <td valign="top" style="padding-left: 2px; width: 104px">
                                        <asp:Label ID="lblDescription" runat="server" Text="Description:"></asp:Label>
                                    </td>
                                    <td valign="top" style="padding-left: 25px;">
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Width="250px" MaxLength="60" TabIndex="4"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Wrap="true">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfDescription" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription" EnableClientScript="true"
                                            ErrorMessage="Please enter the description" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAppWidgetItem"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr id="trReactNativeAction" runat="server">
                                    <td valign="top" style="padding-left: 2px">
                                        <asp:Label ID="lblReactNativeAction" runat="server" Text="Menu Action:"></asp:Label>
                                    </td>
                                    <td valign="top" style="padding-left: 25px;">
                                        <telerik:RadTextBox ID="rtbReactNativeAction" runat="server" Width="250px" MaxLength="128" TabIndex="5"
                                            Style="display: inline" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        </br>
                                    </td>
                                </tr>
                                <tr>
                                    <td valign="top" style="width: 104px;">
                                        <asp:Label ID="lblIconFileName" runat="server" Text="Icon Name : ">
                                        </asp:Label>
                                    </td>
                                    <td valign="top" style="padding-left: 25px;">
                                        <telerik:RadTextBox ID="rtbIconFileName" runat="server" Width="250px" MaxLength="60"
                                            TabIndex="6" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr id="tr1" runat="server">
                                    <td valign="top" style="padding-left: 2px">
                                        <asp:Label runat="server" Text="Tint Color:"></asp:Label>
                                    </td>
                                    <td valign="top" style="padding-left: 25px;">
                                        <telerik:RadColorPicker ID="rcpTintCol" RenderMode="Lightweight" runat="server"
                                            ShowIcon="true" PaletteModes="All" CssClass="ColorPickerPreview" TabIndex="7"
                                            KeepInScreenBounds="true">
                                        </telerik:RadColorPicker>
                                        </br>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table id="tblFlag" runat="server">
                                <tr>
                                    <td>
                                        <asp:Label runat="server" Text="Show to Termed Emp?:" Style="padding-right: 15px"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:CheckBox ID="cbShowTermEmp" runat="server" TabIndex="8" Checked="false" onkeydown="return CheckBox_OnKeyDown(this, event);" Style="vertical-align: top"></asp:CheckBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label runat="server" Text="Show to Cobra?:" Style="padding-right: 5px"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:CheckBox ID="cbShowCobraEmp" runat="server" TabIndex="9" Checked="false" onkeydown="return CheckBox_OnKeyDown(this, event);" Style="vertical-align: top"></asp:CheckBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label runat="server" Text="Role Specified?:" Style="padding-right: 5px"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:CheckBox ID="cbRoleSpecific" runat="server" TabIndex="10" Checked="false" onkeydown="return CheckBox_OnKeyDown(this, event);" Style="vertical-align: top"></asp:CheckBox>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td style="padding-left: 145px; padding-top: 3px">
                            <telerik:RadButton ID="rbItemSave" runat="server" Text="Save" TabIndex="11" ToolTip="Save" Style="text-align: center; padding-left: 1px!important" Width="80px" AutoPostBack="false" OnClientClicked="rbItemSave_OnClientClicking"></telerik:RadButton>
                            <telerik:RadButton ID="rbItemCancel" runat="server" Text="Cancel" TabIndex="12" ToolTip="Cancel" Style="text-align: center; padding-left: 1px!important" Width="80px" AutoPostBack="false" OnClientClicked="rbItemCancel_OnClientClicked"></telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwAddRole" runat="server" Modal="true" VisibleStatusbar="false"
            Behaviors="Move,Close" KeepInScreenBounds="true" Width="650" Height="150" OnClientClose="rwAddRole_OnClientClose">
            <ContentTemplate>
                <table id="tblAddRole" runat="server">
                    <tr>
                        <td>
                            <asp:Label ID="lblAddRole" runat="server" Text="Role:"></asp:Label>
                        </td>
                        <td style="padding-left: 5px; padding-top: 10px">
                            <telerik:RadComboBox ID="rcbPortRole" Width="280px" runat="server" AppendDataBoundItems="true" TabIndex="1"
                                EnableLoadOnDemand="true" OnClientTextChange="rcbPortRole_OnClientTextChange" OnClientItemsRequesting="rcbPortRole_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbPortRole_OnClientSelectedIndexChanged"
                                AutoPostBack="false" DropDownWidth="700px" HighlightTemplatedItems="true" DataTextField="description" DataValueField="port_role_id">
                                <WebServiceSettings Method="GetPortRole" Path="AppWidgetItems.aspx">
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
                            <telerik:RadTextBox ID="rtbPortDescription" TabIndex="2" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" runat="server" Width="270px" ClientEvents-OnKeyPress="RestrictEnterKey"></telerik:RadTextBox>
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
                        <td colspan="3" align="center" style="width: 500px; padding-top: 10px; padding-left: 25px; padding-bottom: 10px">
                            <telerik:RadButton ID="rbRoleSave" runat="server" Text="Save" TabIndex="3" AutoPostBack="false" ToolTip="Save" Width="70px" OnClientClicked="rbRoleSave_OnClientClicked">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbRoleCancel" runat="server" Text="Cancel" TabIndex="4" AutoPostBack="false" ToolTip="Cancel" Width="70px" OnClientClicked="rbRoleCancel_OnClientClicked">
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
                                EnableLoadOnDemand="true" AutoPostBack="false" DropDownWidth="700px" TabIndex="1"
                                HighlightTemplatedItems="true" DataTextField="description" DataValueField="adm_serv_id"
                                OnClientTextChange="rcbPortService_OnClientTextChange"
                                OnClientItemsRequesting="rcbPortService_OnClientItemsRequesting"
                                OnClientSelectedIndexChanged="rcbPortService_OnClientSelectedIndexChanged">
                                <WebServiceSettings Method="GetPortService" Path="AppWidgetItems.aspx">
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
                            <telerik:RadTextBox ID="rtbServiceDescription" TabIndex="2" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" runat="server" Width="270px" ClientEvents-OnKeyPress="RestrictEnterKey"></telerik:RadTextBox>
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
                        <td colspan="3" align="center" style="width: 500px; padding-top: 10px; padding-left: 25px; padding-bottom: 10px">
                            <telerik:RadButton ID="rbServiceSave" runat="server" TabIndex="3" Text="Save" AutoPostBack="false" ToolTip="Save" Width="80px" OnClientClicked="rbServiceSave_OnClientClicked">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbServiceCancel" runat="server" TabIndex="4" Text="Cancel" AutoPostBack="false" ToolTip="Cancel" Width="80px" OnClientClicked="rbServiceCancel_OnClientClicked">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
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
                                            No records to display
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
        <telerik:RadWindow ID="rwItemUsage" runat="server" Behaviors="Move,Close"
            Modal="true" Width="450px" Height="125px" OnClientClose="rwItemUsage_OnClientClose" VisibleStatusbar="false">
            <ContentTemplate>
                <table style="padding: 1%;">
                    <tr style="vertical-align: top;">
                        <td style="padding-top: 10px; width: 110px;">
                            <asp:Label ID="lblItemUsageName" runat="server" Text="Item Name : "></asp:Label>
                        </td>
                        <td style="padding-top: 10px;">
                            <telerik:RadComboBox ID="rcbItemUsageName" runat="server" AppendDataBoundItems="true" EmptyMessage="" OnClientKeyPressing="OnClientKeyPressing"
                                Width="250px" DropDownWidth="250px" EnableLoadOnDemand="true" MarkFirstMatch="true" Filter="Contains"
                                DataTextField="Item_name" OnClientSelectedIndexChanged="rcbItemUsageName_OnClientSelectedIndexChanged"
                                AutoPostBack="false" OnClientItemsRequesting="rcbItemUsageName_OnClientItemsRequesting">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td align="left" style="width: 110px;">
                                                <asp:Label ID="Label2" runat="server" Text="Item Name">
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
                                <WebServiceSettings Method="GetItemUsagesName" Path="AppWidgetItems.aspx">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                            <asp:Label ID="Label3" runat="server" Text="*" ForeColor="Red">
                            </asp:Label>
                            <asp:RequiredFieldValidator ID="rfvItemUsageName" runat="server" ControlToValidate="rcbItemUsageName"
                                ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please select Item Name"
                                ValidationGroup="vgItemUsg"></asp:RequiredFieldValidator>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="3" align="center" style="width: 500px; padding-top: 12px; padding-left: 20px;">
                            <telerik:RadButton ID="RadButton1" runat="server" Text="Save" OnClientClicked="rbItemUsgSave_OnClientClick"
                                Width="80px" AutoPostBack="false" TabIndex="2">
                            </telerik:RadButton>
                            <telerik:RadButton ID="RadButton2" runat="server" Text="Cancel" TabIndex="3" AutoPostBack="false"
                                Width="80px" OnClientClicked="rbItemUsgCancel_OnClientClick">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <asp:HiddenField ID="hfAppName" runat="server" />
        <asp:HiddenField ID="hfWidItemId" runat="server" />
        <asp:HiddenField ID="hfWidRoleId" runat="server" />
        <asp:HiddenField ID="hfWidServiceId" runat="server" />
        <asp:HiddenField ID="hfItemUsgID" runat="server" />
        <asp:HiddenField ID="hfActionMode" runat="server" />
    </form>
</body>
</html>
