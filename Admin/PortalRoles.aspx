<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PortalRoles.aspx.vb" Inherits="Admin_PortalRoles" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style runat="server" type="text/css">
        .tblborder {
            padding: 5px;
            border-style: solid;
            border-width: thin;
            border-radius: 6px;
        }

        .column2 {
            float: left;
            width: 230px;
            margin: 0;
            padding: 0 5px 0 0;
        }

        .rcbItem ul, .rcbHovered ul, .rcbDisabled ul {
            width: 100%;
            display: inline;
            margin: 0;
            padding: 0;
            list-style-type: none;
        }

        .rcbHeader ul, .rcbFooter ul {
            width: 100%;
            margin: 0;
            padding: 0;
            list-style-type: none;
            min-height: 0;
            _zoom: 1;
        }

            .rcbHeader ul:after, .rcbFooter ul:after {
                content: "";
                clear: both;
                display: block;
            }

        div.RadComboBoxDropDown .rcbCheckBox, div.RadComboBoxDropDown .rcbCheckAllItemsCheckBox {
            vertical-align: middle;
            float: left;
            margin: 0;
            padding: 0 5px 0 0;
            line-height: 14px;
        }
    </style>
</head>

<body>
    <form id="frmPortalRoles" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmPortalRole" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpPortalRole" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="rampPortalRole" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="rgRoles">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="rgRoles" LoadingPanelID="ralpPortalRole" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbPortalRole" runat="server">
                <script language="javascript" type="text/javascript">
                    var selectedPortRolesIDs = "";
                    var selectedWidgetIDs = "";
                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        if ($find("<%= rgMenu.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgMenu.ClientID%>").get_element(), "lnkPortalMenuFiltr").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgMenu.ClientID%>").get_element(), "lnkPortalMenuFiltr").click();
                            }
                        }
                        if ($find("<%= rgWidget.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgWidget.ClientID%>").get_element(), "lnkWidgetShwFiltr").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgWidget.ClientID%>").get_element(), "lnkWidgetShwFiltr").click();
                            }
                        }
                    }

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

                    function rgRoles_OnRowSelected(sender, args) {
                        BindPortMenuGrid();
                        BindWidgetGrid();

                    }
                    
                    function rgOnGridCreated(sender, args) {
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
                        var otherCtrlHt = 490;
                        var decideHt = browserWinHeight - otherCtrlHt;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        
                        if (sender.get_id() == "rgRoles") {
                            if (decideHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = decideHt + "px";
                            }
                        }
                        if (sender.get_id() == "rgMenu") {
                            if (decideHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = decideHt + "px";
                            }
                        }
                        if (sender.get_id() == "rgWidget") {
                            if (decideHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = decideHt + "px";
                            }
                        }

                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgMenu_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {

                            if ($find("<%= rgMenu.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                                args.set_cancel(true);
                            }
                            else {
                                BindPortMenuGrid();
                            }
                            return false;
                        }

                        if (args.get_commandName() == "Delete") {
                            if (confirm("Are you sure you want to delete this Portal Menu - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("menu_name") + "?")) {
                                var portmenuID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("port_role_menu_id");
                                <%--$find("<%=ralpPortalRole.ClientID %>").show("<%= rwPortalMenu.ClientID %>");--%>
                                PageMethods.InsertDelPortalMenu("", "", portmenuID, "DELETE", InsertDelPortalMenuSuccess, InsertDelPortalMenuFailure);
                                return false;
                            }
                        }
                    }

                    function BindPortMenuGrid() {
                        var masterTableView = $find("<%= rgMenu.ClientID %>").get_masterTableView();
                        $find("<%= ralpPortalRole.ClientID %>").show("<%= rgMenu.ClientID %>");
                            var rgRoles = $find("<%= rgRoles.ClientID%>").get_masterTableView();
                            if (rgRoles.get_dataItems().length > 0) {
                                var portroleID = rgRoles.get_selectedItems()[0].getDataKeyValue("PORT_ROLE_ID");
                                document.getElementById("<%=hfPortRoleID.ClientID %>").value = portroleID;
                            }
                        PageMethods.GetPortalMenu(portroleID, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetPortalMenuSuccess, GetPortalMenuFailure);
                        return false;
                    }

                    function GetPortalMenuSuccess(result) {
                        var rgPortMenu = $find("<%= rgMenu.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgPortMenu.set_dataSource(result);
                                rgPortMenu.set_virtualItemCount(result[0].RowCount);
                                rgPortMenu.clearSelectedItems();
                                rgPortMenu.dataBind();
                                rgOnGridCreated($find("<%= rgMenu.ClientID%>"), '');
                            }
                            else {
                               $find("<%=ralpPortalRole.ClientID %>").hide("<%= rgMenu.ClientID %>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyPortMenuGrid();
                         $find("<%=ralpPortalRole.ClientID %>").hide("<%= rgMenu.ClientID %>");
                            return false;
                        }
                      $find("<%=ralpPortalRole.ClientID %>").hide("<%= rgMenu.ClientID %>");
                    }

                    function GetPortalMenuFailure(result) {
                       $find("<%=ralpPortalRole.ClientID %>").hide("<%= rgMenu.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function BindEmptyPortMenuGrid() {
                        var rgMenu = $find("<%= rgMenu.ClientID %>").get_masterTableView();
                        rgMenu.set_virtualItemCount(0);
                        rgMenu.set_dataSource(new Array());
                        rgMenu.dataBind();
                        rgOnGridCreated($find("<%= rgMenu.ClientID%>"), '');
                        return false;
                    }

                    function rgWidget_OnGridCreated(sender, args) {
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
                        var otherCtrlHt = 210;
                        var decideHt = browserWinHeight - otherCtrlHt;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                        if ($find("rgWidget").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgWidget").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgWidget_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            if ($find("<%= rgWidget.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                                args.set_cancel(true);
                            }
                            else {
                                BindWidgetGrid();
                            }
                            return false;
                        }
                        if (args.get_commandName() == "Delete") {
                            if (confirm("Are you sure you want to delete this Widget - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wid_item_code") + "?")) {
                                var widgetroleID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wid_item_role_id");
                                $find("<%=ralpPortalRole.ClientID %>").show("<%= rwPortalMenu.ClientID %>");
                                PageMethods.InsertDelWidget("DELETE", "", "", widgetroleID, InsertDelWidgetSuccess, InsertDelWidgetFailure);
                                return false;
                            }
                        }
                    }

                    function BindWidgetGrid(sender, args) {
                        var masterTableView = $find("<%= rgWidget.ClientID %>").get_masterTableView();
                        $find("<%= ralpPortalRole.ClientID %>").show("<%= rgWidget.ClientID %>");
                        var rgRoles = $find("<%= rgRoles.ClientID%>").get_masterTableView();
                        if (rgRoles.get_dataItems().length > 0) {
                            var portroleID = rgRoles.get_selectedItems()[0].getDataKeyValue("PORT_ROLE_ID");
                            document.getElementById("<%=hfPortRoleID.ClientID %>").value = portroleID;
                        }
                        PageMethods.GetWidget(portroleID, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetWidgetSuccess, GetWidgetFailure);
                        return false;
                    }

                    function GetWidgetSuccess(result) {
                        var rgWidget = $find("<%= rgWidget.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgWidget.set_dataSource(result);
                                rgWidget.set_virtualItemCount(result[0].RowCount);
                                rgWidget.clearSelectedItems();
                                rgWidget.dataBind();
                                rgOnGridCreated($find("<%= rgWidget.ClientID%>"), '');
                            }
                            else {
                                $find("<%=ralpPortalRole.ClientID %>").hide("<%= rgWidget.ClientID %>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyWidgetGrid();
                            $find("<%=ralpPortalRole.ClientID %>").hide("<%= rgWidget.ClientID %>");
                            return false;
                        }
                        $find("<%=ralpPortalRole.ClientID %>").hide("<%= rgWidget.ClientID %>");
                    }

                    function GetWidgetFailure(result) {
                        $find("<%=ralpPortalRole.ClientID %>").hide("<%= tblRoles.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function BindEmptyWidgetGrid() {
                        var rgWidget = $find("<%= rgWidget.ClientID %>").get_masterTableView();
                        rgWidget.set_virtualItemCount(0);
                        rgWidget.set_dataSource(new Array());
                        rgWidget.dataBind();
                        rgWidget_OnGridCreated($find("<%= rgWidget.ClientID%>"), '');
                        return false;
                    }

                    function imgAddPortalMenuRecord_OnClientClick(sender, args) {
                        
                        $find("<%=ralpPortalRole.ClientID %>").show("<%= tblRoles.ClientID %>");
                        var rgRoles = $find("<%= rgRoles.ClientID%>").get_masterTableView();
                        var PORT_ROLE = rgRoles.get_selectedItems()[0].getDataKeyValue("PORT_ROLE");
                        $find("<%= rwPortalMenu.ClientID %>").set_title("Add Portal Menu for - " + PORT_ROLE);
                        var portRoleID = document.getElementById('<%= hfPortRoleID.ClientID %>').value;
                        PageMethods.GetPortalMenuTreeList(portRoleID, onGetPortalMenuListTreeSuccess, onGetPortalMenuListTreeFailure);
                        return false;
                    }

                    function onGetPortalMenuListTreeSuccess(dataList) {
                        var treeView = $find("<%= rtvPortalMenuListTree.ClientID %>");
                        treeView.get_nodes().clear();
                        var nodeDictionary = {};
                        for (var i = 0; i < dataList.length; i++) {
                            var currentNode = new Telerik.Web.UI.RadTreeNode();
                            currentNode.set_text(dataList[i].description);
                            currentNode.set_value(dataList[i].port_menu_id);
                            currentNode.set_checked(false); // Set the checkbox to be unchecked by default
                            nodeDictionary[dataList[i].port_menu_id] = currentNode;
                        }
                        for (var i = 0; i < dataList.length; i++) {
                            var currentNode = nodeDictionary[dataList[i].port_menu_id];
                            var parentID = dataList[i].parent_port_menu_id;

                            if (parentID && nodeDictionary[parentID]) {
                                var parentNode = nodeDictionary[parentID];
                                parentNode.get_nodes().add(currentNode);
                                parentNode.expand();
                            } else {
                                treeView.get_nodes().add(currentNode);
                            }
                        }
                        $find("<%=ralpPortalRole.ClientID %>").hide("<%= tblRoles.ClientID %>");
                        $find("<%= rwPortalMenu.ClientID %>").show();
                        $('#dvAddPortal').scrollTop(0);
                        return false;
                    }

                    function onGetPortalMenuListTreeFailure(dataList) {
                        $find("<%=ralpPortalRole.ClientID %>").hide("<%= tblRoles.ClientID %>");
                        alert(dataList.get_message());
                        return false;
                    }

                    function rbtnPortalMenuSave_OnClientClicked(sender, args) {
                        var treeView = $find("<%= rtvPortalMenuListTree.ClientID %>");
                        var checkedNode = treeView.get_checkedNodes().length;
                        if (checkedNode == 0) {
                            alert("Please check at least one node");
                            args.set_cancel(true);
                        }
                        else {
                            var checkedNodesValue = new Array();
                            var tree = $find("<%= rtvPortalMenuListTree.ClientID %>");
                            for (var i = 0; i < tree.get_allNodes().length; i++) {
                                var node = tree.get_allNodes()[i];
                                if (node.get_checked()) {
                                    checkedNodesValue.push(node.get_value());
                                }
                            }

                            var portroleID = document.getElementById("<%=hfPortRoleID.ClientID %>").value;
                            var mode = "INSERT";
                            var values = checkedNodesValue.join(',');
                            PageMethods.InsertDelPortalMenu(values, portroleID, "", mode, InsertDelPortalMenuSuccess, InsertDelPortalMenuFailure);
                            <%--$find("<%= ralpPortalRole.ClientID %>").show("<%=tblPortalMenuWind.ClientID %>");--%>
                            return false;
                        }
                    }

                    function InsertDelPortalMenuSuccess(result) {
                        if (result == "SUCCESS") {
                            $find("<%= rwPortalMenu.ClientID %>").close();
                            BindPortMenuGrid();
                            return false;
                        }
                        else {
                            alert(result);
                        }

                        <%--$find("<%=ralpPortalRole.ClientID %>").hide("<%= tblPortalMenuWind.ClientID %>");--%>
                    }

                    function InsertDelPortalMenuFailure(result) {
                       <%-- $find("<%=ralpPortalRole.ClientID %>").hide("<%= tblPortalMenuWind.ClientID %>");--%>
                        alert(result.get_message());
                        return false;
                    }

                    function rwPortalMenu_OnClientClose(sender, args) {
                        $find("<%= rwPortalMenu.ClientID %>").close();
                    }

                    function imgAddWidgetRecord_OnClientClick(sender, args) {
                        $find("<%=ralpPortalRole.ClientID %>").show("<%= tblRoles.ClientID %>");
                        var rgRoles = $find("<%= rgRoles.ClientID%>").get_masterTableView();
                        var PORT_ROLE = rgRoles.get_selectedItems()[0].getDataKeyValue("PORT_ROLE");
                        var APPLICATION_NAME = rgRoles.get_selectedItems()[0].getDataKeyValue("APPLICATION_NAME");
                        $find("<%= rwWidget.ClientID %>").set_title("Add Widget for - " + PORT_ROLE);
                        var portRoleID = document.getElementById('<%= hfPortRoleID.ClientID %>').value;
                        PageMethods.GetWidgetTreeList(portRoleID, APPLICATION_NAME, onGetWidgetListTreeSuccess, onGetWidgetListTreeFailure);
                        return false;
                    }

                    function onGetWidgetListTreeSuccess(dataList) {
                        var treeView = $find("<%= rtvWidgetListTree.ClientID %>");
                        treeView.get_nodes().clear();
                        var nodeDictionary = {};
                        var nodeParentDictionary = {};
                        for (var i = 0; i < dataList.length; i++) {
                            var currentNode = new Telerik.Web.UI.RadTreeNode();
                            currentNode.set_text(dataList[i].item_desc);
                            currentNode.set_value(dataList[i].wid_item_id);
                            nodeDictionary[dataList[i].wid_item_id] = currentNode;
                            nodeParentDictionary[dataList[i].wid_con_id] = currentNode;
                        }
                        for (var i = 0; i < dataList.length; i++) {
                            var currentNode = nodeDictionary[dataList[i].wid_item_id];
                            var parentID = dataList[i].wid_con_id;
                            var parent = treeView.findNodeByValue(parentID);
                            if (parent && nodeParentDictionary[parentID]) {
                                parent.get_nodes().add(currentNode);
                            } else {
                                var parentNode = new Telerik.Web.UI.RadTreeNode();
                                parentNode.set_text(dataList[i].cont_desc);
                                parentNode.set_value(dataList[i].wid_con_id);
                                nodeDictionary[dataList[i].wid_con_id] = parentNode;
                                var parentNode = nodeDictionary[parentID];
                                parentNode.get_nodes().add(currentNode);
                                treeView.get_nodes().add(parentNode);
                            }
                            parentNode.expand();
                        }
                        $find("<%=ralpPortalRole.ClientID %>").hide("<%= tblRoles.ClientID %>");
                        $find("<%= rwWidget.ClientID %>").show();
                        $('#dvAddWidget').scrollTop(0);
                        return false;
                    }

                    function onGetWidgetListTreeFailure(dataList) {
                        $find("<%=ralpPortalRole.ClientID %>").hide("<%= tblRoles.ClientID %>");
                        alert(dataList.get_message());
                        return false;
                    }

                    function rbtnWidgetSave_OnClientClicked(sender, args) {
                        var treeView = $find("<%= rtvWidgetListTree.ClientID %>");
                        var checkedNode = treeView.get_checkedNodes().length;
                        if (checkedNode == 0) {
                            alert("Please check at least one node");
                            args.set_cancel(true);
                        }
                        else {
                            var checkedNodesValue = new Array();
                            var tree = $find("<%= rtvWidgetListTree.ClientID %>");
                            for (var i = 0; i < tree.get_allNodes().length; i++) {
                                var node = tree.get_allNodes()[i];
                                if (node.get_checked() && node.get_nodes().get_count() > 0) {
                                    // Check if the node has child nodes
                                    var children = node.get_nodes();
                                    for (var j = 0; j < children.get_count(); j++) {
                                        if (children.getNode(j).get_checked()) {
                                            // Add the value of the checked child node to the array
                                            checkedNodesValue.push(children.getNode(j).get_value());
                                        }
                                    }
                                }
                            }

                            var portroleID = document.getElementById("<%=hfPortRoleID.ClientID %>").value;
                            var mode = "INSERT";
                            var values = checkedNodesValue.join(',');
                            PageMethods.InsertDelWidget(mode, values, portroleID, "", InsertDelWidgetSuccess, InsertDelWidgetFailure);
                        <%--$find("<%= ralpPortalRole.ClientID %>").show("<%=rwPortalMenu.ClientID %>");--%>
                            return false;
                        }
                    }

                    function InsertDelWidgetSuccess(result) {
                        if (result == "SUCCESS") {
                            $find("<%= rwWidget.ClientID %>").close();
                            BindWidgetGrid();
                            return false;
                        }
                        else {
                            alert(result);
                        }

                     <%--$find("<%=ralpPortalRole.ClientID %>").hide("<%= rwPortalMenu.ClientID %>");--%>
                    }

                    function InsertDelWidgetFailure(result) {
                        $find("<%=ralpPortalRole.ClientID %>").hide("<%= rwPortalMenu.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function rwWidget_OnClientClose(sender, args) {
                        $find("<%= rwWidget.ClientID %>").close();
                    }

                    function lnkPortalMenuTreeView_OnClientClick(sender, args) {
                        var portRoleID = document.getElementById('<%= hfPortRoleID.ClientID %>').value;
                        $find("<%=ralpPortalRole.ClientID %>").show("<%= tblRoles.ClientID %>");
                        PageMethods.GetPrvPortalMenuTree(portRoleID, onGetPrvPortalMenuTreeSuccess, onGetPrvPortalMenuTreeFailure);
                        return false;
                    }

                    function onGetPrvPortalMenuTreeSuccess(dataList) {
                        var treeView = $find("<%= rtvPortalMenuTree.ClientID %>");
                        treeView.get_nodes().clear();
                        var nodeDictionary = {};
                        for (var i = 0; i < dataList.length; i++) {
                            var currentNode = new Telerik.Web.UI.RadTreeNode();
                            currentNode.set_text(dataList[i].description);
                            nodeDictionary[dataList[i].port_menu_id] = currentNode;
                        }
                        for (var i = 0; i < dataList.length; i++) {
                            var currentNode = nodeDictionary[dataList[i].port_menu_id];
                            var parentID = dataList[i].parent_port_menu_id;

                            if (parentID && nodeDictionary[parentID]) {
                                var parentNode = nodeDictionary[parentID];
                                parentNode.get_nodes().add(currentNode);
                                parentNode.expand();
                            } else {
                                treeView.get_nodes().add(currentNode);
                            }
                        }
                        $find("<%=ralpPortalRole.ClientID %>").hide("<%= tblRoles.ClientID %>");
                        var rgRoles = $find("<%= rgRoles.ClientID%>").get_masterTableView();
                        var PORT_ROLE = rgRoles.get_selectedItems()[0].getDataKeyValue("PORT_ROLE");
                        $find("<%= rwPortalMenuTree.ClientID %>").set_title("Preview Portal Menu for - " + PORT_ROLE);
                        $find("<%= rwPortalMenuTree.ClientID %>").show();
                        return false;
                    }

                    function onGetPrvPortalMenuTreeFailure(dataList) {
                        $find("<%=ralpPortalRole.ClientID %>").hide("<%= tblRoles.ClientID %>");
                        alert(dataList.get_message());
                        return false;
                    }

                    function lnkWidgetTreeView_onClientClick(sender, args) {
                        var portRoleID = document.getElementById('<%= hfPortRoleID.ClientID %>').value;
                        $find("<%=ralpPortalRole.ClientID %>").show("<%= tblRoles.ClientID %>");
                        PageMethods.GetPrvWidgetTree(portRoleID, onGetPrvWidgetTreeSuccess, onGetPrvWidgetTreeFailure);
                        return false;
                    }

                    function onGetPrvWidgetTreeSuccess(dataList) {
                        var treeView = $find("<%= rtvWidgetTree.ClientID %>");
                        treeView.get_nodes().clear();
                        var nodeDictionary = {};
                        var nodeParentDictionary = {};
                        for (var i = 0; i < dataList.length; i++) {
                            var currentNode = new Telerik.Web.UI.RadTreeNode();
                            currentNode.set_text(dataList[i].item_desc);
                            currentNode.set_value(dataList[i].wid_item_id);
                            nodeDictionary[dataList[i].wid_item_id] = currentNode;
                            nodeParentDictionary[dataList[i].wid_con_id] = currentNode;
                        }
                        for (var i = 0; i < dataList.length; i++) {
                            var currentNode = nodeDictionary[dataList[i].wid_item_id];
                            var parentID = dataList[i].wid_con_id;
                            var parent = treeView.findNodeByValue(parentID);
                            if (parent && nodeParentDictionary[parentID]) {
                                parent.get_nodes().add(currentNode);
                            } else {
                                var parentNode = new Telerik.Web.UI.RadTreeNode();
                                parentNode.set_text(dataList[i].cont_desc);
                                parentNode.set_value(dataList[i].wid_con_id);
                                nodeDictionary[dataList[i].wid_con_id] = parentNode;
                                var parentNode = nodeDictionary[parentID];
                                parentNode.get_nodes().add(currentNode);
                                treeView.get_nodes().add(parentNode);
                            }
                            parentNode.expand();
                        }
                        $find("<%=ralpPortalRole.ClientID %>").hide("<%= tblRoles.ClientID %>");
                        var rgRoles = $find("<%= rgRoles.ClientID%>").get_masterTableView();
                        var PORT_ROLE = rgRoles.get_selectedItems()[0].getDataKeyValue("PORT_ROLE");
                        $find("<%= rwWidgetTree.ClientID %>").set_title("Preview Widget for - " + PORT_ROLE);
                        $find("<%= rwWidgetTree.ClientID %>").show();
                        return false;
                    }

                    function onGetPrvWidgetTreeFailure(dataList) {
                        $find("<%=ralpPortalRole.ClientID %>").hide("<%= tblRoles.ClientID %>");
                        alert(dataList.get_message());
                        return false;
                    }

                    window.onresize = function () {
                        rgOnGridCreated($find("<%= rgRoles.ClientID %>"), '');
                        rgOnGridCreated($find("<%= rgMenu.ClientID %>"), '');
                        rgOnGridCreated($find("<%= rgWidget.ClientID %>"), '');
                    }

                    function lnkPortalMenuFiltr_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgMenu.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgMenu.ClientID%>").get_element(), "lnkPortalMenuClrFiltr").style.display = "";
                        }
                        else {
                            $find("<%= rgMenu.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgMenu.ClientID%>").get_element(), "lnkPortalMenuClrFiltr").style.display = "none";
                            clearFilterCntrlr();
                        }
                        return false;
                    }

                    function lnkPortalMenuClrFiltr_OnClientClick(sender) {
                        clearFilterCntrlr();
                        return false;
                    }

                    function clearFilterCntrlr() {
                        var rgMenu = $find("<%= rgMenu.ClientID %>");
                        var filterRow = $telerik.$(rgMenu.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "menu_name").value = "";
                        $telerik.findElement(filterRow[0], "menu_desc").value = "";
                        $telerik.findElement(filterRow[0], "disp_seq").value = "";
                        rgMenu.get_masterTableView().get_filterExpressions().clear();
                        BindPortMenuGrid();
                        return false;
                    }

                    function imgPortalMenuRefresh_OnClientClick(sender) {
                        BindPortMenuGrid();
                        return false
                    }

                    function lnkWidgetShwFiltr_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgWidget.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgWidget.ClientID%>").get_element(), "lnkWidgetClrFiltr").style.display = "";
                        }
                        else {
                            $find("<%= rgWidget.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgWidget.ClientID%>").get_element(), "lnkWidgetClrFiltr").style.display = "none";
                            clearFilterWidgetItem();
                        }
                        return false;
                    }

                    function lnkWidgetClrFiltr_OnClientClick(sender) {
                        clearFilterWidgetItem();
                        return false;
                    }

                    function clearFilterWidgetItem() {
                        var rgWidget = $find("<%= rgWidget.ClientID %>");
                        var filterRow = $telerik.$(rgWidget.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "wid_item_code").value = "";
                        $telerik.findElement(filterRow[0], "item_desc").value = "";
                        $telerik.findElement(filterRow[0], "con_desc").value = "";
                        $telerik.findElement(filterRow[0], "display_seq").value = "";
                        rgWidget.get_masterTableView().get_filterExpressions().clear();
                        BindWidgetGrid();
                        return false;
                    }

                    function imgWidgetRefresh_OnClientClick(sender) {
                        BindWidgetGrid();
                        return false
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                            args.set_cancel(true);
                        }
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_text(sender.get_highlightedItem().get_text());
                            }
                        }
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblRoles" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td></td>
                </tr>
                <tr>
                    <td align="center" colspan="2">
                        <span class="tblborder">
                            <label style="font-weight: bold;">Level 0 - </label>
                            <label style="padding-right: 8px;">System Admin ,</label>
                            <label style="font-weight: bold;">Level 1 - </label>
                            <label style="padding-right: 8px;">Internal Superadmin ,</label>
                            <label style="font-weight: bold;">Level 2 - </label>
                            <label style="padding-right: 8px;">Internal Admin ,</label>
                            <label style="font-weight: bold;">Level 3 - </label>
                            <label style="padding-right: 8px;">Client Superadmin</label>
                        </span>
                    </td>
                </tr>
                <tr>
                    <td></td>
                </tr>

                <tr>
                    <td colspan="2">
                        <table id="tblRolesName" runat="server" width="100%" style="table-layout: fixed">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgRoles" runat="server" DataSourceID="edsRole" AllowAutomaticDeletes="True"
                                        AllowSorting="true" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                        Width="100%" AutoGenerateColumns="true" AllowFilteringByColumn="false" ResolvedRenderMode="Classic">
                                        <ValidationSettings ValidationGroup="vgRole" />
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                            <ClientEvents OnGridCreated="rgOnGridCreated" OnRowSelected="rgRoles_OnRowSelected" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PORT_ROLE_ID,PORT_ROLE,APPLICATION_NAME" ClientDataKeyNames="PORT_ROLE_ID,PORT_ROLE,APPLICATION_NAME" DataSourceID="edsRole"
                                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                                            <CommandItemSettings AddNewRecordText="Add Role" RefreshText="" />
                                            <CommandItemTemplate>
                                                <table id="tblAdminPortalRoleTmplte" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 20px;">
                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                ToolTip="Add Role" CommandName="InitInsert" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Role"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                            <asp:LinkButton ID="lnkAdmRoleClrFiltr" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                            <asp:LinkButton ID="lnkAdmRoleShwFiltr" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn UniqueName="MenuEditCommandColumn" ButtonType="ImageButton"
                                                    InsertText="Save" UpdateText="Update">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5%" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="5%"></ItemStyle>
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                                    DataField="PORT_ROLE" FilterControlAltText="Filter PORT_ROLE column" FilterControlWidth="75%"
                                                    AllowFiltering="true" HeaderText="Role" UniqueName="PORT_ROLE" SortExpression="PORT_ROLE">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbRole" runat="server" Text='<%# Bind("PORT_ROLE") %>' MaxLength="60"
                                                            Width="75%" TabIndex="1" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblImptRole" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvRole" runat="server" ControlToValidate="rtbRole"
                                                            ErrorMessage="Please enter the Role" ForeColor="Red" ValidationGroup="vgRole"
                                                            Display="Dynamic">
                                                        </asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPortRole" runat="server" Text='<%# Eval("PORT_ROLE") %>' SkinID="NoBold">
                                                        </asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="15%"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn AndCurrentFilterFunction="EqualTo" AutoPostBackOnFilter="True"
                                                    CurrentFilterFunction="EqualTo" DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                    FilterControlWidth="90%" HeaderText="Description" UniqueName="DESCRIPTION" SortExpression="DESCRIPTION">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                            MaxLength="60" Width="90%" TabIndex="2" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblImptDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:Label ID="lblDescErr" runat="server" Text="" ForeColor="Red"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDescription"
                                                            ErrorMessage="Please enter the Description" ForeColor="Red" ValidationGroup="vgRole"
                                                            Display="Dynamic">
                                                        </asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold">
                                                        </asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="25%"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                                    DataField="APPLICATION_NAME" FilterControlAltText="Filter APPLICATION_NAME column"
                                                    FilterControlWidth="60%" HeaderText="Application" SortExpression="APPLICATION_NAME"
                                                    UniqueName="APPLICATION_NAME">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbFtApplicationName" Width="70%" MarkFirstMatch="true"
                                                            runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("APPLICATION_NAME").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbApplicationName_OnClientSelectedIndexChanged">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Corporate" Value="CORP" />
                                                                <telerik:RadComboBoxItem Text="Athletic" Value="ADS" />
                                                                <telerik:RadComboBoxItem Text="Health Center" Value="PM" />
                                                                <telerik:RadComboBoxItem Text="Counseling" Value="COUNSEL" />
                                                                <telerik:RadComboBoxItem Text="Member" Value="MEMBER" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbApplicationName" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbApplicationName_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("APPLICATION_NAME", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("APPLICATION_NAME", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblAppName" runat="server" SkinID="NoBold" Text='<%#IIf(Eval("APPLICATION_NAME") = "CORP", "Corporate", IIf(Eval("APPLICATION_NAME") = "ADS", "Athletic", IIf(Eval("APPLICATION_NAME") = "PM", "Health Center", IIf(Eval("APPLICATION_NAME") = "COUNSEL", "Counseling", "Member"))))%>'></asp:Label>
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <telerik:RadComboBox ID="rcbApps" runat="server" ValidationGroup="vgRole" SelectedValue='<%# Bind("APPLICATION_NAME") %>'
                                                            MarkFirstMatch="true" AppendDataBoundItems="true" TabIndex="3" Width="60%" DropDownWidth="150px"
                                                            EmptyMessage="Select" HighlightTemplatedItems="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                            OnClientKeyPressing="OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="Corporate" Value="CORP" />
                                                                <telerik:RadComboBoxItem Text="Athletic" Value="ADS" />
                                                                <telerik:RadComboBoxItem Text="Health Center" Value="PM" />
                                                                <telerik:RadComboBoxItem Text="Counseling" Value="COUNSEL" />
                                                                <telerik:RadComboBoxItem Text="Member" Value="MEMBER" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblImptApp" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:Label ID="lblAppErr" runat="server" ForeColor="Red" Font-Bold="true"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvAppName" runat="server" ValidationGroup="vgRole"
                                                            ForeColor="Red" Display="Dynamic" ControlToValidate="rcbApps" ErrorMessage="Please select Application"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="10%"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="SHOW_IN_BO_FLAG" FilterControlAltText="Filter SHOW_IN_BO_FLAG column"
                                                    HeaderText="Show In BO?" SortExpression="SHOW_IN_BO_FLAG" UniqueName="SHOW_IN_BO_FLAG" FilterControlWidth="50%">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbShowInBOFlag" runat="server" MaxLength="10" Filter="StartsWith"
                                                            MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                            SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("SHOW_IN_BO_FLAG").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbShowInBOFlag_OnClientSelectedIndexChanged" Width="80%">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="YES" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="NO" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbShowInBOFlag" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbShowInBOFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("SHOW_IN_BO_FLAG", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("SHOW_IN_BO_FLAG", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbShowInBOFlag" runat="server" Enabled="false" Checked='<%# If(Eval("SHOW_IN_BO_FLAG") Is DBNull.Value, "True", If(Eval("SHOW_IN_BO_FLAG") = "Y", "True", "False")) %>' />
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbShowInBOFlag" runat="server" Checked='<%# If(Eval("SHOW_IN_BO_FLAG") Is DBNull.Value, "True", If(Eval("SHOW_IN_BO_FLAG") = "Y", "True", "False")) %>' />
                                                    </EditItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="5%" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="APPLICABLE_LEVEL00" FilterControlAltText="Filter APPLICABLE_LEVEL00 column"
                                                    HeaderText="Applicable for Level 0 ?" SortExpression="APPLICABLE_LEVEL00" UniqueName="APPLICABLE_LEVEL00" FilterControlWidth="50%">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbApplicableLevel0" runat="server" MaxLength="10" Filter="StartsWith"
                                                            MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                            SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("APPLICABLE_LEVEL00").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbApplicableLevel0_OnClientSelectedIndexChanged" Width="80%">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="YES" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="NO" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbApplicableLevel0" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbApplicableLevel0_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("APPLICABLE_LEVEL00", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("APPLICABLE_LEVEL00", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbApplicableLevel0" runat="server" Enabled="false" Checked='<%# If(Eval("APPLICABLE_LEVEL00") Is DBNull.Value, "True", If(Eval("APPLICABLE_LEVEL00") = "Y", "True", "False")) %>' />
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbApplicableLevel0" runat="server" Checked='<%# If(Eval("APPLICABLE_LEVEL00") Is DBNull.Value, "True", If(Eval("APPLICABLE_LEVEL00") = "Y", "True", "False")) %>' />
                                                    </EditItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="5%" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="APPLICABLE_LEVEL01" FilterControlAltText="Filter APPLICABLE_LEVEL01 column"
                                                    HeaderText="Applicable for Level 1 ?" SortExpression="APPLICABLE_LEVEL01" UniqueName="APPLICABLE_LEVEL01" FilterControlWidth="50%">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbApplicableLevel1" runat="server" MaxLength="10" Filter="StartsWith"
                                                            MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                            SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("APPLICABLE_LEVEL01").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbApplicableLevel1_OnClientSelectedIndexChanged" Width="80%">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="YES" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="NO" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbApplicableLevel1" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbApplicableLevel1_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("APPLICABLE_LEVEL01", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("APPLICABLE_LEVEL01", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbApplicableLevel1" runat="server" Enabled="false" Checked='<%# If(Eval("APPLICABLE_LEVEL01") Is DBNull.Value, "True", If(Eval("APPLICABLE_LEVEL01") = "Y", "True", "False")) %>' />
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbApplicableLevel1" runat="server" Checked='<%# If(Eval("APPLICABLE_LEVEL01") Is DBNull.Value, "True", If(Eval("APPLICABLE_LEVEL01") = "Y", "True", "False")) %>' />
                                                    </EditItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="5%" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="APPLICABLE_LEVEL02" FilterControlAltText="Filter APPLICABLE_LEVEL02 column"
                                                    HeaderText="Applicable for Level 2 ?" SortExpression="APPLICABLE_LEVEL02" UniqueName="APPLICABLE_LEVEL02" FilterControlWidth="50%">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbApplicableLevel2" runat="server" MaxLength="10" Filter="StartsWith"
                                                            MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                            SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("APPLICABLE_LEVEL02").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbApplicableLevel2_OnClientSelectedIndexChanged" Width="80%">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="YES" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="NO" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbApplicableLevel2" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbApplicableLevel2_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("APPLICABLE_LEVEL02", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("APPLICABLE_LEVEL02", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbApplicableLevel2" runat="server" Enabled="false" Checked='<%# If(Eval("APPLICABLE_LEVEL02") Is DBNull.Value, "True", If(Eval("APPLICABLE_LEVEL02") = "Y", "True", "False")) %>' />
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbApplicableLevel2" runat="server" Checked='<%# If(Eval("APPLICABLE_LEVEL02") Is DBNull.Value, "True", If(Eval("APPLICABLE_LEVEL02") = "Y", "True", "False")) %>' />
                                                    </EditItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="5%" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="APPLICABLE_LEVEL03" FilterControlAltText="Filter APPLICABLE_LEVEL03 column"
                                                    HeaderText="Applicable for Level 3 ?" SortExpression="APPLICABLE_LEVEL03" UniqueName="APPLICABLE_LEVEL03" FilterControlWidth="50%">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbApplicableLevel3" runat="server" MaxLength="10" Filter="StartsWith"
                                                            MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                            SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("APPLICABLE_LEVEL03").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbApplicableLevel3_OnClientSelectedIndexChanged" Width="80%">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="YES" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="NO" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbApplicableLevel3" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbApplicableLevel3_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("APPLICABLE_LEVEL03", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("APPLICABLE_LEVEL03", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbApplicableLevel3" runat="server" Enabled="false" Checked='<%# If(Eval("APPLICABLE_LEVEL03") Is DBNull.Value, "True", If(Eval("APPLICABLE_LEVEL03") = "Y", "True", "False")) %>' />
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbApplicableLevel3" runat="server" Checked='<%# If(Eval("APPLICABLE_LEVEL03") Is DBNull.Value, "True", If(Eval("APPLICABLE_LEVEL03") = "Y", "True", "False")) %>' />
                                                    </EditItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="5%" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                </telerik:GridTemplateColumn>

                                                <telerik:GridButtonColumn Text="Delete" CommandName="Delete" ButtonType="ImageButton"
                                                    UniqueName="MenuDeleteColumn" ConfirmTextFields="PORT_ROLE" ConfirmTextFormatString="Are you sure you want to delete the Role - {0}?">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false"></HeaderStyle>
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false"></ItemStyle>
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                            <FilterItemStyle HorizontalAlign="Left" VerticalAlign="Top"></FilterItemStyle>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>

                        </table>
                        <asp:EntityDataSource ID="edsRole" runat="server" DefaultContainerName="AdminPortalEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="PORTAL_ROLES" OrderBy="it.PORT_ROLE">
                            <InsertParameters>
                                <asp:Parameter Name="SHOW_IN_BO_FLAG" DbType="String" />
                                <asp:Parameter Name="APPLICABLE_LEVEL00" DbType="String" />
                                <asp:Parameter Name="APPLICABLE_LEVEL01" DbType="String" />
                                <asp:Parameter Name="APPLICABLE_LEVEL02" DbType="String" />
                                <asp:Parameter Name="APPLICABLE_LEVEL03" DbType="String" />
                                <asp:Parameter Name="APPLICABLE_LEVEL04" DbType="String" DefaultValue="N" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:Parameter Name="SHOW_IN_BO_FLAG" DbType="String" />
                                <asp:Parameter Name="APPLICABLE_LEVEL00" DbType="String" />
                                <asp:Parameter Name="APPLICABLE_LEVEL01" DbType="String" />
                                <asp:Parameter Name="APPLICABLE_LEVEL02" DbType="String" />
                                <asp:Parameter Name="APPLICABLE_LEVEL03" DbType="String" />
                                <asp:Parameter Name="APPLICABLE_LEVEL04" DbType="String" DefaultValue="N" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                    </td>
                </tr>

                <tr align="left">
                    <td valign="top" style="padding-right: 10px; padding-top: 10px; table-layout: fixed">
                        <div style="padding: 5px; border-style: solid; border-width: 1.5px; border-radius: 5px;">
                            <div style="text-align: center; padding-bottom: 6px;">
                                <asp:Label ID="lblVwPortalMenu" runat="server" Text="Portal Menu"></asp:Label>
                            </div>
                            <telerik:RadGrid ID="rgMenu" runat="server" AllowSorting="true" GridLines="None"
                                Width="100%" AutoGenerateColumns="false" AllowFilteringByColumn="true" ResolvedRenderMode="Classic">
                                <ValidationSettings ValidationGroup="vgMenu" />
                                <ClientSettings>
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                    <ClientEvents OnGridCreated="rgOnGridCreated" OnCommand="rgMenu_OnCommand" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" AllowFilteringByColumn="true"
                                    CommandItemDisplay="Top" AllowMultiColumnSorting="true" ClientDataKeyNames="menu_name,port_role_menu_id" DataKeyNames="menu_name,port_role_menu_id">
                                    <NoRecordsTemplate>
                                        <center>
                                            No Records to Display
                                        </center>
                                    </NoRecordsTemplate>
                                    <CommandItemSettings AddNewRecordText="Add Menu" RefreshText="" />
                                    <CommandItemTemplate>
                                        <table id="tblPotalMenu" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px;">
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgAddPortalMenuRecord_OnClientClick(this);"
                                                        ToolTip="Add Menu" CommandName="InitInsert" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddPortalMenuRecord_OnClientClick(this);" CommandName="InitInsert" Text="Add Menu"></asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                    <asp:LinkButton ID="lnkPortalMenuTreeView" runat="server" Text="Preview" OnClientClick="return lnkPortalMenuTreeView_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                    <asp:LinkButton ID="lnkPortalMenuClrFiltr" runat="server" Text="Clear Filter" OnClientClick="return lnkPortalMenuClrFiltr_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                    <asp:LinkButton ID="lnkPortalMenuFiltr" runat="server" Text="Hide Filter" OnClientClick="return lnkPortalMenuFiltr_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgPortalMenuRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgPortalMenuRefresh_OnClientClick(this);" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridBoundColumn HeaderText="Menu Code" DataField="menu_name" UniqueName="menu_name" FilterControlAltText="Filter menu_name column"
                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" SortExpression="menu_name"
                                            FilterControlWidth="60%">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70%" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="70%" />
                                        </telerik:GridBoundColumn>

                                        <telerik:GridBoundColumn HeaderText="Description" DataField="menu_desc" UniqueName="menu_desc"
                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" SortExpression="menu_desc" FilterControlAltText="Filter menu_desc column"
                                            FilterControlWidth="60%">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70%" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="70%" />
                                        </telerik:GridBoundColumn>

                                        <telerik:GridBoundColumn HeaderText="Parent Menu" DataField="parent_desc" UniqueName="parent_desc"
                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                            FilterControlWidth="60%">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70%" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="70%" />
                                        </telerik:GridBoundColumn>

                                        <telerik:GridBoundColumn HeaderText="Seq" DataField="disp_seq" UniqueName="disp_seq"
                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" SortExpression="disp_seq" FilterControlAltText="Filter disp_seq column"
                                            FilterControlWidth="60%">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70%" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="70%" />
                                        </telerik:GridBoundColumn>

                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="PortalMenuDeleteColumn"
                                            ConfirmTextFormatString="?" ConfirmTextFields="">
                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="15%" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="15%" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                    <FilterItemStyle HorizontalAlign="Left" VerticalAlign="Top"></FilterItemStyle>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </div>
                    </td>

                    <td valign="top" style="padding-top: 10px">
                        <div style="padding: 5px; border-style: solid; border-width: 1.5px; border-radius: 5px;">
                            <div style="text-align: center; padding-bottom: 6px;">
                                <asp:Label ID="lblVwWidget" runat="server" Text="Widget"></asp:Label>
                            </div>
                            <telerik:RadGrid ID="rgWidget" runat="server" AllowAutomaticDeletes="True"
                                AllowSorting="true" AllowAutomaticInserts="True" AllowAutomaticUpdates="True" GridLines="None"
                                Width="100%" AutoGenerateColumns="false" AllowFilteringByColumn="true" ResolvedRenderMode="Classic">
                                <ValidationSettings ValidationGroup="vgwidget" />
                                <ClientSettings>
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                    <ClientEvents OnGridCreated="rgOnGridCreated" OnCommand="rgWidget_OnCommand" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" AllowFilteringByColumn="true" ClientDataKeyNames="wid_item_code,wid_item_role_id" DataKeyNames="wid_item_code,wid_item_role_id"
                                    CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                    <NoRecordsTemplate>
                                        <center>
                                            No Records to Display
                                        </center>
                                    </NoRecordsTemplate>
                                    <CommandItemSettings AddNewRecordText="Add Widget" RefreshText="" />
                                    <CommandItemTemplate>
                                        <table id="tblwidget" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px;">
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        ToolTip="Add Widget" CommandName="InitInsert" OnClientClick="return imgAddWidgetRecord_OnClientClick(this);" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Widget" OnClientClick="return imgAddWidgetRecord_OnClientClick(this);"></asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                    <asp:LinkButton ID="lnkWidgetTreeView" runat="server" Text="Preview" CommandName="WidgetTreeView" OnClientClick="return lnkWidgetTreeView_onClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                    <asp:LinkButton ID="lnkWidgetClrFiltr" runat="server" Text="Clear Filter" OnClientClick="return lnkWidgetClrFiltr_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                    <asp:LinkButton ID="lnkWidgetShwFiltr" runat="server" Text="Hide Filter" OnClientClick="return lnkWidgetShwFiltr_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgWidgetRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgWidgetRefresh_OnClientClick(this);" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>

                                        <telerik:GridBoundColumn HeaderText="Widget Code" DataField="wid_item_code" UniqueName="wid_item_code"
                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                            FilterControlWidth="60%">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="50%" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="50%" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Widget Description" DataField="item_desc" UniqueName="item_desc"
                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                            FilterControlWidth="60%">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="50%" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="50%" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Widget Container" DataField="con_desc" UniqueName="con_desc"
                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                            FilterControlWidth="60%">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="50%" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="50%" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Seq" DataField="display_seq" UniqueName="display_seq"
                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                            FilterControlWidth="60%">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="25%" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="25%" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="WidgetDeleteColumn"
                                            ConfirmTextFormatString="?" ConfirmTextFields="">
                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="15%" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="15%" />
                                        </telerik:GridButtonColumn>

                                    </Columns>
                                    <FilterItemStyle HorizontalAlign="Left" VerticalAlign="Top"></FilterItemStyle>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </div>
                    </td>
                </tr>
            </table>
            <table id="tblPortalMenuWind" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwPortalMenu" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move, Close" Width="550px" Height="600px" OnClientClose="rwPortalMenu_OnClientClose" Style="justify-content: center; display: flex">
                            <ContentTemplate>
                                <div id="dvAddPortal" style="height: 500px; overflow: auto; border-style: ridge; margin: 5px;">
                                    <table width="100%" style="padding-left: 1%; margin-top: 2%;">
                                        <tr>
                                            <td valign="top" style="padding-left: 15px;">
                                                <telerik:RadTreeView RenderMode="Lightweight" runat="server" ID="rtvPortalMenuListTree" SingleExpandPath="true"
                                                    DataFieldID="port_menu_id" DataTextField="description" DataFieldParentID="parent_port_menu_id" DataValueField="port_menu_id" CheckBoxes="true" CheckChildNodes="true" TriStateCheckBoxes="true">
                                                    <DataBindings>
                                                        <telerik:RadTreeNodeBinding TextField="description" Value="port_menu_id"></telerik:RadTreeNodeBinding>
                                                        <telerik:RadTreeNodeBinding Depth="0" Checkable="true" TextField="description" Expanded="true" Value="port_menu_id"
                                                            CssClass="rootNode"></telerik:RadTreeNodeBinding>
                                                    </DataBindings>
                                                </telerik:RadTreeView>
                                            </td>
                                        </tr>
                                    </table>
                                </div>
                                <table width="70%" style="margin-left: 13%; margin-top: 2%">
                                    <tr align="center">
                                        <td colspan="4" align="center" valign="top">
                                            <telerik:RadButton ID="rbtnPortalMenuSave" runat="server" Text="Save" TabIndex="16"
                                                Width="100px" AutoPostBack="false" OnClientClicked="rbtnPortalMenuSave_OnClientClicked">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbtnPortalMenuCancel" runat="server" TabIndex="17" Text="Cancel"
                                                Width="100px" OnClientClicked="rwPortalMenu_OnClientClose" AutoPostBack="false"
                                                CausesValidation="false">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>

            <table id="tblWidgetWind" runat="server" width="100%" style="display: none;">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwWidget" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move, Close" Width="550px" Height="500px" OnClientClose="rwWidget_OnClientClose" Style="justify-content: center; display: flex">
                            <ContentTemplate>
                                <div id="dvAddWidget" style="height: 404px; overflow: auto; border-style: ridge; margin: 5px;">
                                    <table width="100%" style="padding-left: 1%; margin-top: 2%;">
                                        <tr>
                                            <td valign="top" style="padding-left: 15px;">
                                                <telerik:RadTreeView RenderMode="Lightweight" runat="server" ID="rtvWidgetListTree" SingleExpandPath="true"
                                                    DataFieldID="wid_item_id" DataTextField="item_desc" DataFieldParentID="wid_con_id" CheckBoxes="true" CheckChildNodes="true" TriStateCheckBoxes="true">
                                                    <DataBindings>
                                                        <telerik:RadTreeNodeBinding TextField="item_desc"></telerik:RadTreeNodeBinding>
                                                        <telerik:RadTreeNodeBinding Depth="0" Checkable="true" TextField="item_desc" Expanded="true"
                                                            CssClass="rootNode"></telerik:RadTreeNodeBinding>
                                                    </DataBindings>
                                                </telerik:RadTreeView>
                                            </td>
                                        </tr>
                                    </table>
                                </div>

                                <table width="70%" style="margin-left: 13%; margin-top: 2%">
                                    <tr align="center">
                                        <td colspan="4" align="center" valign="top">
                                            <telerik:RadButton ID="rbtnWidgetSave" runat="server" Text="Save" TabIndex="16"
                                                Width="100px" AutoPostBack="false" OnClientClicked="rbtnWidgetSave_OnClientClicked">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbtnWidgetCancel" runat="server" TabIndex="17" Text="Cancel"
                                                Width="100px" OnClientClicked="rwWidget_OnClientClose" AutoPostBack="false"
                                                CausesValidation="false">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>

            <telerik:RadWindow ID="rwPortalMenuTree" runat="server" Modal="true" VisibleStatusbar="false" Title="Portal Menu"
                Behaviors="Move, Close" Width="450px" Height="600px" Style="justify-content: center; display: flex">
                <ContentTemplate>

                    <telerik:RadTreeView RenderMode="Lightweight" runat="server" ID="rtvPortalMenuTree"
                        DataFieldID="port_menu_id" DataTextField="description" DataFieldParentID="parent_port_menu_id" CheckBoxes="false">
                        <DataBindings>
                            <telerik:RadTreeNodeBinding TextField="description"></telerik:RadTreeNodeBinding>
                            <telerik:RadTreeNodeBinding Depth="0" Checkable="false" TextField="description" Expanded="true"
                                CssClass="rootNode"></telerik:RadTreeNodeBinding>
                        </DataBindings>
                    </telerik:RadTreeView>
                </ContentTemplate>
            </telerik:RadWindow>

            <telerik:RadWindow ID="rwWidgetTree" runat="server" Modal="true" VisibleStatusbar="false" Title="Widget"
                Behaviors="Move, Close" Width="450px" Height="600px" Style="justify-content: center; display: flex">
                <ContentTemplate>
                    <telerik:RadTreeView RenderMode="Lightweight" runat="server" ID="rtvWidgetTree"
                        DataFieldID="wid_item_id" DataTextField="item_desc" DataFieldParentID="wid_con_id" CheckBoxes="false">
                        <DataBindings>
                            <telerik:RadTreeNodeBinding TextField="item_desc"></telerik:RadTreeNodeBinding>
                            <telerik:RadTreeNodeBinding Depth="0" Checkable="false" TextField="item_desc" Expanded="true"
                                CssClass="rootNode"></telerik:RadTreeNodeBinding>
                        </DataBindings>
                    </telerik:RadTreeView>
                </ContentTemplate>
            </telerik:RadWindow>

        </div>
        <asp:HiddenField ID="hfPortRoleID" runat="server" />
    </form>
</body>
</html>
